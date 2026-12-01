extends RefCounted
## Explicit authoring capture for BL-011.05. No Game, target search, trajectory
## binding or global catalog writes. Valid geometry is not artistic approval.
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Work=preload("res://scripts/work_intent.gd")
const DURATION_SECONDS:=0.475
const CONTACT_SECONDS:=0.140
const KEY_STARTS:=[0.0,0.100,0.140,0.180,0.400]
const KEY_DURATIONS:=[0.100,0.040,0.040,0.220,0.075]
const BODY_HEIGHT:=47.0
const CLOCK_EPSILON_SECONDS:=0.000000001
const CLOCK_BOUNDARIES:=[0.0,0.100,0.140,0.180,0.400,0.475]

var _configured:=false
var _pilot_id:=""
var _intent: Dictionary={}
var _clip: Dictionary={}
var _views: Dictionary={}
var _textures: Dictionary={}
var _hashes: Dictionary={}

static func validate_profile(raw: Dictionary, texture_resolver: Callable) -> Dictionary:
	var read:=_read_profile(raw,texture_resolver,Vector2.ZERO)
	return {"valid":read.valid,"reason_code":read.reason_code}

func configure(raw: Dictionary, intent: Dictionary, texture_resolver: Callable) -> Dictionary:
	if _configured: return _invalid("already_configured")
	if not Work.validate(intent) or intent.family!="pickaxe" or intent.heading!=Vector2.RIGHT:
		return _invalid("wrong_work_intent")
	var read:=_read_profile(raw,texture_resolver,intent.origin)
	if not read.valid: return _invalid(str(read.reason_code))
	var tier_name: String=Semantic.TIERS[int(intent.tier)] if int(intent.tier)<Semantic.TIERS.size() else ""
	if not read.tiers.has(tier_name): return _invalid("unavailable_pilot_tier")
	_pilot_id=raw.pilot_id
	_intent=intent.duplicate(true)
	_clip=read.clip.duplicate(true)
	_views=read.tiers[tier_name].duplicate(true)
	_textures=read.textures.duplicate()
	_hashes=raw.source_hashes.duplicate(true)
	_configured=true
	return {"valid":true,"reason_code":"","pilot_id":_pilot_id,"duration_seconds":DURATION_SECONDS,"contact_seconds":CONTACT_SECONDS}

func duration_seconds() -> float: return DURATION_SECONDS
func contact_seconds() -> float: return CONTACT_SECONDS

static func snap_elapsed(elapsed: float) -> float:
	# duration-timer subtraction can land a few ulps below a nominal key. Snap
	# only numerical noise within1ns, never ordinary pre-contact/windup samples.
	if not is_finite(elapsed): return elapsed
	for boundary: float in CLOCK_BOUNDARIES:
		if absf(elapsed-boundary)<=CLOCK_EPSILON_SECONDS: return boundary
	return elapsed

static func phase_for_elapsed(elapsed: float) -> float:
	return clampf(snap_elapsed(elapsed)/DURATION_SECONDS,0.0,1.0) if is_finite(elapsed) else INF

static func key_for_elapsed(elapsed: float) -> int:
	if not is_finite(elapsed): return -1
	var normalized:=snap_elapsed(elapsed)
	var index:=0
	for next: int in range(1,KEY_STARTS.size()):
		if normalized>=float(KEY_STARTS[next]): index=next
	return index

func resolve(phase: float, feet: Vector2, height: float, direction: String, tier: int, region: String) -> Dictionary:
	if not _configured: return _invalid("unconfigured_capture")
	if not is_finite(phase) or phase<0.0 or phase>1.0: return _invalid("invalid_visual_phase")
	if height!=BODY_HEIGHT: return _invalid("density_mismatch")
	if direction!="right": return _invalid("direction_mismatch")
	if tier!=int(_intent.tier): return _invalid("tier_mismatch")
	var work:=Work.revalidate(_intent,feet,region)
	if not work.allowed: return _invalid(str(work.reason_code))
	var sample:=Semantic.decode_sample("hero","pickaxe","right",phase,_clip)
	if sample.is_empty(): return _invalid("unavailable_body_sample")
	var equipment: Dictionary=_views.get(str(sample.tool.view_id),{})
	if equipment.is_empty(): return _invalid("unavailable_equipment_view")
	var prepared:=Renderer.prepare(sample,equipment,feet,height)
	if not prepared.valid: return _invalid(str(prepared.reason_code))
	return {"valid":true,"reason_code":"","sample":sample,"equipment":equipment.duplicate(true),
		"source_mode":"east_reference_pilot","pilot_id":_pilot_id,"prepared":prepared}

func texture(path: String) -> Texture2D:
	return _textures.get(path) as Texture2D

func snapshot() -> Dictionary:
	if not _configured: return {}
	return {"pilot_id":_pilot_id,"intent":_intent.duplicate(true),"clip":_clip.duplicate(true),
		"views":_views.duplicate(true),"source_hashes":_hashes.duplicate(true),
		"duration_seconds":DURATION_SECONDS,"contact_seconds":CONTACT_SECONDS,
		"key_starts_seconds":KEY_STARTS.duplicate(),"key_durations_seconds":KEY_DURATIONS.duplicate()}

static func _read_profile(raw: Dictionary, texture_resolver: Callable, feet: Vector2) -> Dictionary:
	if not feet.is_finite() or not texture_resolver.is_valid(): return _invalid("invalid_capture_context")
	if not _values_only(raw): return _invalid("non_value_profile")
	if not _integer(raw.get("schema_version")) or int(raw.schema_version)!=1: return _invalid("invalid_schema")
	if not _nonempty(raw.get("pilot_id")): return _invalid("invalid_pilot_id")
	if not _number(raw.get("duration_seconds")) or float(raw.duration_seconds)!=DURATION_SECONDS:
		return _invalid("invalid_pilot_duration")
	if not _number(raw.get("contact_seconds")) or float(raw.contact_seconds)!=CONTACT_SECONDS:
		return _invalid("invalid_pilot_contact")
	if not raw.get("clip") is Dictionary or not _clip_shape(raw.clip): return _invalid("invalid_clip_shape")
	var clip: Dictionary=raw.clip.duplicate(true)
	# Only remove JSON decimal serialization noise from this fixed schedule.
	# No authored transform, palm, registration or world position is changed.
	clip.contact_phase=CONTACT_SECONDS/DURATION_SECONDS
	for index: int in range(KEY_STARTS.size()): clip.frames[index].start_phase=float(KEY_STARTS[index])/DURATION_SECONDS
	if not raw.get("equipment") is Dictionary or raw.equipment.is_empty() or not raw.equipment.has("starter"):
		return _invalid("missing_starter_equipment")
	if not raw.get("source_hashes") is Dictionary: return _invalid("missing_source_hashes")
	var required: Dictionary={}
	var views_by_tier: Dictionary={}
	for tier: Variant in raw.equipment:
		if not tier is String or tier not in Semantic.TIERS or not raw.equipment[tier] is Dictionary or raw.equipment[tier].is_empty():
			return _invalid("invalid_tier_views")
		var raw_views: Dictionary=raw.equipment[tier]
		var decoded_views: Dictionary={}
		for frame: Dictionary in clip.frames:
			var view_id: String=frame.tool.view_id
			if not raw_views.get(view_id) is Dictionary: return _invalid("missing_equipment_view")
			if decoded_views.has(view_id): continue
			var view: Dictionary=raw_views[view_id]
			if not _view_shape(view) or view.dataset_id!=clip.dataset_id: return _invalid("invalid_equipment_metadata")
			if not _same_numbers(view.rect,[0,0,40,56]) or not _same_numbers(view.grip_primary,[14,32]) or not _same_numbers(view.grip_secondary,[14,24]) or not _same_numbers(view.working_edge,[24,9]):
				return _invalid("short_east_anchor_mismatch")
			required[str(view.path)]=true
			decoded_views[view_id]=Semantic.decode_equipment(view)
		views_by_tier[tier]=decoded_views
	for frame: Dictionary in clip.frames:
		for layer: Dictionary in frame.layers: required[str(layer.path)]=true
	if required.size()!=raw.source_hashes.size(): return _invalid("source_index_mismatch")
	for path: String in required:
		if not _sha(raw.source_hashes.get(path)) or not FileAccess.file_exists(path): return _invalid("missing_source")
		if FileAccess.get_sha256(path)!=str(raw.source_hashes[path]).to_lower(): return _invalid("source_hash_mismatch")
	var textures: Dictionary={}
	for views: Dictionary in views_by_tier.values():
		for view: Dictionary in views.values():
			if not _load_region(view.path,view.rect,texture_resolver,textures): return _invalid("unavailable_equipment_source")
	for frame: Dictionary in clip.frames:
		var sample:=Semantic.decode_sample("hero","pickaxe","right",float(frame.start_phase),clip)
		for layer: Dictionary in sample.layers:
			if not _load_region(layer.path,layer.rect,texture_resolver,textures): return _invalid("unavailable_body_source")
		for views: Dictionary in views_by_tier.values():
			var prepared:=Renderer.prepare(sample,views[str(sample.tool.view_id)],feet,BODY_HEIGHT)
			if not prepared.valid: return _invalid("invalid_key_"+str(prepared.reason_code))
	return {"valid":true,"reason_code":"","clip":clip,"tiers":views_by_tier,"textures":textures}

static func _clip_shape(clip: Dictionary) -> bool:
	if not _integer(clip.get("revision")) or int(clip.revision)<1 or not _nonempty(clip.get("dataset_id")): return false
	if clip.get("review_status") not in ["pending","approved"] or clip.get("rigid_trajectory")!="": return false
	if not _phase_number(clip.get("contact_phase"),CONTACT_SECONDS/DURATION_SECONDS) or not _integer(clip.get("contact_frame")) or int(clip.contact_frame)!=2: return false
	if not _same_numbers(clip.get("canvas"),[64,64]) or not _same_numbers(clip.get("pivot"),[32,60]) or not _same_numbers(clip.get("registration_offset"),[0,0]): return false
	if not _number(clip.get("scale_height")) or float(clip.scale_height)!=56.0 or not _pair(clip.get("contact_native")): return false
	if not clip.get("frames") is Array or clip.frames.size()!=5: return false
	for index: int in range(5):
		var raw: Variant=clip.frames[index]
		if not raw is Dictionary: return false
		var frame: Dictionary=raw
		if not _phase_number(frame.get("start_phase"),float(KEY_STARTS[index])/DURATION_SECONDS): return false
		if not frame.get("layers") is Array or frame.layers.is_empty() or frame.layers.size()>8: return false
		for raw_layer: Variant in frame.layers:
			if not raw_layer is Dictionary: return false
			var layer: Dictionary=raw_layer
			if not _source_path(layer.get("path")) or not _rect_array(layer.get("rect")) or not _integer(layer.get("depth")): return false
			if float(layer.rect[2])!=64.0 or float(layer.rect[3])!=64.0: return false
		if not frame.get("sockets") is Dictionary or not frame.get("tool") is Dictionary: return false
		var sockets: Dictionary=frame.sockets
		var tool: Dictionary=frame.tool
		if not _pair(sockets.get("primary_hand")) or not _pair(sockets.get("secondary_hand")) or not sockets.get("secondary_active") is bool: return false
		if not _nonempty(tool.get("view_id")) or not _pair(tool.get("origin")) or not _number(tool.get("rotation")) or not _integer(tool.get("depth")) or tool.get("visible")!=true or not tool.get("visible") is bool: return false
	return true

static func _view_shape(view: Dictionary) -> bool:
	if not _nonempty(view.get("id")) or not _nonempty(view.get("dataset_id")) or not _source_path(view.get("path")) or not _rect_array(view.get("rect")): return false
	if not _pair(view.get("grip_primary")) or not _pair(view.get("grip_secondary")) or not _pair(view.get("working_edge")): return false
	if not _number(view.get("scale_height")) or float(view.scale_height)!=56.0: return false
	if view.has("working_polygon"):
		if not view.working_polygon is Array: return false
		for point: Variant in view.working_polygon:
			if not _pair(point): return false
	if view.has("segments"):
		if not view.segments is Array or view.segments.is_empty(): return false
		for segment: Variant in view.segments:
			if not segment is Dictionary or not _rect_array(segment.get("rect")) or not _integer(segment.get("depth_offset")): return false
	return true

static func _load_region(path: String, rect: Rect2, resolver: Callable, textures: Dictionary) -> bool:
	if not textures.has(path):
		var texture_value: Variant=resolver.call(path)
		if not texture_value is Texture2D: return false
		textures[path]=texture_value
	return Rect2(Vector2.ZERO,(textures[path] as Texture2D).get_size()).encloses(rect)

static func _source_path(value: Variant) -> bool:
	return value is String and str(value).begins_with("res://assets/art/") and str(value).ends_with(".png") and ".." not in str(value)

static func _sha(value: Variant) -> bool:
	if not value is String or str(value).length()!=64: return false
	for character: String in str(value).to_lower():
		if character not in "0123456789abcdef": return false
	return true

static func _nonempty(value: Variant) -> bool:
	return value is String and not str(value).strip_edges().is_empty()

static func _number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))

static func _integer(value: Variant) -> bool:
	# JSON numbers become floats; accept exact integral values, never truncation.
	return value is int or (value is float and is_finite(value) and value>=-9223372036854775808.0 and value<9223372036854775808.0 and value==floor(value))

static func _phase_number(value: Variant, expected: float) -> bool:
	return _number(value) and absf(float(value)-expected)<=0.000000000001

static func _same_numbers(value: Variant, expected: Array) -> bool:
	if not value is Array or value.size()!=expected.size(): return false
	for index: int in range(expected.size()):
		if not _number(value[index]) or float(value[index])!=float(expected[index]): return false
	return true

static func _pair(value: Variant) -> bool:
	return value is Array and value.size()==2 and _number(value[0]) and _number(value[1])

static func _rect_array(value: Variant) -> bool:
	if not value is Array or value.size()!=4: return false
	for component: Variant in value:
		if not _number(component) or float(component)!=floorf(float(component)) or float(component)<0: return false
	return float(value[2])>0 and float(value[3])>0

static func _values_only(value: Variant, depth: int=0) -> bool:
	if depth>16 or typeof(value) in [TYPE_OBJECT,TYPE_CALLABLE,TYPE_SIGNAL]: return false
	if value is Dictionary:
		for key: Variant in value:
			if not _values_only(key,depth+1) or not _values_only(value[key],depth+1): return false
	elif value is Array:
		for item: Variant in value:
			if not _values_only(item,depth+1): return false
	return true

static func _invalid(reason: String) -> Dictionary:
	return {"valid":false,"reason_code":reason}
