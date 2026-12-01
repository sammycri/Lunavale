class_name SemanticMotion
extends RefCounted
## Dedicated gestures and rigid, replaceable equipment. Never reads Game, target
## position, actor position or facing vectors; authored geometry is immutable.
const MANIFEST_PATH := "res://assets/art/action_v5/manifest.json"
const DIRECTIONS := ["down","down_right","right","up_right","up","up_left","left","down_left"]
const TIERS := ["starter","copper","iron","lunar"]
# Equivalent elapsed/duration and 1-remaining/duration may differ by a few
# double-precision ulps. This phase-only allowance is 1e-14 (4.2fs for420ms),
# far below the independently tested1us-before boundaries. It never changes
# the reported phase, clock, authored start phases, contact or duration.
const FRAME_BOUNDARY_ROUNDOFF: float=0.00000000000001
static var _manifest: Dictionary = {}
static var _loaded := false

static func reload() -> void:
	_manifest.clear()
	_loaded=false
	_load()

static func _load() -> void:
	if _loaded: return
	_loaded=true
	if not FileAccess.file_exists(MANIFEST_PATH): return
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if raw is Dictionary and int(raw.get("schema_version",0))==1: _manifest=raw

static func has_clip(actor: String, family: String, direction: String) -> bool:
	var clip:=_clip(actor,family,direction)
	return not clip.is_empty() and clip.get("review_status","")!="rejected" and not clip.get("frames",[]).is_empty()

static func is_selected(actor: String, family: String, direction: String, allow_pending: bool = false) -> bool:
	# Selection must survive invalid sampled geometry: an assigned dataset must
	# report its error rather than silently drawing an unrelated legacy rig.
	var clip:=_clip(actor,family,direction)
	if clip.is_empty() or clip.get("review_status","")=="rejected": return false
	return clip.get("review_status","")=="approved" or allow_pending

static func _clip(actor: String, family: String, direction: String) -> Dictionary:
	_load()
	if direction not in DIRECTIONS: return {}
	return _manifest.get("actors",{}).get(actor,{}).get("families",{}).get(family,{}).get("directions",{}).get(direction,{})

static func paths(actor: String) -> PackedStringArray:
	_load()
	var unique: Dictionary={}
	for family: String in _manifest.get("actors",{}).get(actor,{}).get("families",{}):
		for direction: String in _manifest.actors[actor].families[family].get("directions",{}):
			if not has_clip(actor,family,direction): continue
			var clip:=_clip(actor,family,direction)
			for frame: Dictionary in clip.frames:
				for layer: Dictionary in frame.get("layers",[]): unique[str(layer.path)]=true
			for tier: Dictionary in _manifest.get("equipment",{}).get(family,{}).values():
				for view: Dictionary in tier.values():
					if view.get("dataset_id","")==clip.get("dataset_id",""): unique[str(view.path)]=true
	var result:=PackedStringArray()
	for path: String in unique: result.append(path)
	result.sort()
	return result

static func sample(actor: String, family: String, direction: String, phase: float) -> Dictionary:
	if not is_finite(phase) or not has_clip(actor,family,direction): return {}
	return decode_sample(actor,family,direction,phase,_clip(actor,family,direction))

static func decode_sample(actor: String, family: String, direction: String, phase: float, clip: Dictionary) -> Dictionary:
	# The captured path shares this decoder with the live catalog. No catalog
	# lookup, reload or alternate sampling rules belong in the raw decoder.
	if not is_finite(phase) or clip.is_empty() or clip.get("review_status","")=="rejected" or clip.get("frames",[]).is_empty(): return {}
	var registration:=_registration(clip.get("registration_offset",[0,0]))
	if not registration.is_finite(): return {}
	var trajectory: Variant=clip.get("rigid_trajectory","")
	if not trajectory is String: return {}
	var frames: Array=clip.frames
	var normalized:=clampf(phase,0.0,1.0)
	var index:=0
	# Explicit half-open frame intervals: the contact pose STARTS at phase .5.
	# This is a one-shot gesture; phase1 remains the last frame, never wraps.
	for candidate: int in range(1,frames.size()):
		if normalized+FRAME_BOUNDARY_ROUNDOFF>=float(frames[candidate].start_phase): index=candidate
		else: break
	var frame: Dictionary=frames[index]
	var layers: Array[Dictionary]=[]
	for layer: Dictionary in frame.get("layers",[]):
		layers.append({"path":str(layer.path),"rect":_rect(layer.rect),"depth":int(layer.depth)})
	var sockets: Dictionary=frame.sockets
	var tool: Dictionary=frame.tool
	return {
		"valid":true,"revision":int(clip.revision),"dataset_id":str(clip.dataset_id),
		"review_status":str(clip.get("review_status","pending")),
		"rigid_trajectory":trajectory,
		"actor":actor,"family":family,"direction":direction,"frame":index,
		"frame_count":frames.size(),"phase":normalized,"contact_phase":float(clip.contact_phase),
		"contact_frame":int(clip.contact_frame),"canvas":_v2(clip.canvas),
		"pivot":_v2(clip.pivot),"registration_offset":registration,"scale_height":float(clip.scale_height),"layers":layers,
		"sockets":{"primary_hand":_v2(sockets.primary_hand),"secondary_hand":_v2(sockets.secondary_hand),"secondary_active":bool(sockets.secondary_active)},
		"tool":{"view_id":str(tool.view_id),"visible":bool(tool.visible),"origin":_v2(tool.origin),"rotation":float(tool.rotation),"depth":int(tool.depth)},
		"contact_native":_v2(clip.contact_native),
	}

static func equipment(family: String, tier: int, view_id: String) -> Dictionary:
	_load()
	if tier<0 or tier>=TIERS.size(): return {}
	var raw: Dictionary=_manifest.get("equipment",{}).get(family,{}).get(TIERS[tier],{}).get(view_id,{})
	return decode_equipment(raw)

static func decode_equipment(raw: Dictionary) -> Dictionary:
	if raw.is_empty(): return {}
	var polygon:=PackedVector2Array()
	for point: Array in raw.get("working_polygon",[]): polygon.append(_v2(point))
	var segments: Array[Dictionary]=[]
	for segment: Dictionary in raw.get("segments",[]):
		segments.append({"rect":_rect(segment.rect),"depth_offset":int(segment.depth_offset)})
	var result: Dictionary={"valid":true,"id":str(raw.id),"dataset_id":str(raw.dataset_id),
		"path":str(raw.path),"rect":_rect(raw.rect),
		"grip_primary":_v2(raw.grip_primary),"grip_secondary":_v2(raw.grip_secondary),
		"working_edge":_v2(raw.working_edge),"working_polygon":polygon,
		"scale_height":float(raw.scale_height)}
	if raw.has("segments"): result.segments=segments
	return result

static func capture_sources(actor: String, family: String, direction: String, tier: int, allow_pending: bool = false) -> Dictionary:
	# Absence/false preserves the existing live path. Only the explicit opt-in
	# owns a private copy of its clip and the referenced views of this tier.
	var clip:=_clip(actor,family,direction)
	if clip.is_empty() or clip.get("review_status","")=="rejected" or (clip.get("review_status","")!="approved" and not allow_pending):
		return {"valid":true,"enabled":false,"reason_code":""}
	var enabled: Variant=clip.get("authored_inert_preparation",false)
	if not enabled is bool: return {"valid":false,"enabled":false,"reason_code":"invalid_preparation_flag"}
	if not enabled: return {"valid":true,"enabled":false,"reason_code":""}
	if tier<0 or tier>=TIERS.size(): return {"valid":false,"enabled":true,"reason_code":"invalid_tier"}
	var raw_views: Variant=_manifest.get("equipment",{}).get(family,{}).get(TIERS[tier],{})
	if not raw_views is Dictionary or raw_views.is_empty(): return {"valid":false,"enabled":true,"reason_code":"missing_tier_views"}
	var frames: Variant=clip.get("frames")
	if not frames is Array or frames.is_empty(): return {"valid":false,"enabled":true,"reason_code":"missing_body_frames"}
	var views: Dictionary={}
	for frame: Variant in frames:
		if not frame is Dictionary or not frame.get("tool") is Dictionary or not frame.tool.get("view_id") is String:
			return {"valid":false,"enabled":true,"reason_code":"invalid_frame_view"}
		var view_id: String=frame.tool.view_id
		var view: Variant=raw_views.get(view_id)
		if not view is Dictionary or view.is_empty(): return {"valid":false,"enabled":true,"reason_code":"missing_equipment_view"}
		views[view_id]=view.duplicate(true)
	return {"valid":true,"enabled":true,"reason_code":"","actor":actor,"family":family,"direction":direction,"tier":tier,"clip":clip.duplicate(true),"views":views}

static func _v2(value: Array) -> Vector2: return Vector2(float(value[0]),float(value[1]))
static func _rect(value: Array) -> Rect2: return Rect2(float(value[0]),float(value[1]),float(value[2]),float(value[3]))

static func _registration(value: Variant) -> Vector2:
	if not value is Array or value.size()!=2: return Vector2.INF
	for coordinate: Variant in value:
		if typeof(coordinate) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(coordinate)): return Vector2.INF
	return _v2(value)
