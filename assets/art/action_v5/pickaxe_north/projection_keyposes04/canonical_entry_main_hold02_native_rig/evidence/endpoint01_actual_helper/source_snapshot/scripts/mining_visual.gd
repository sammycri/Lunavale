extends RefCounted
## One action's value-only visual sources. A catalog reload cannot replace a
## body, tier or view after configure commits. Resource pixel hot reload is not
## part of this contract; the resolver validates source regions at capture.
const Semantic=preload("res://scripts/semantic_motion.gd")
const Pose=preload("res://scripts/mining_pose.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")

var _ready:=false
var _actor:=""
var _family:=""
var _direction:=""
var _tier:=-1
var _clip: Dictionary={}
var _views: Dictionary={}
var _canonical: Dictionary={}
var _stroke: Dictionary={}

func configure(sources: Dictionary, stroke: Dictionary, feet: Vector2, texture_resolver: Callable) -> Dictionary:
	if _ready: return _invalid("already_configured")
	_reset()
	if not feet.is_finite() or not texture_resolver.is_valid(): return _invalid("invalid_capture_context")
	if sources.get("valid")!=true or not sources.get("valid") is bool or sources.get("enabled")!=true or not sources.get("enabled") is bool: return _invalid("disabled_capture")
	if sources.get("actor")!="hero" or sources.get("family")!="pickaxe": return _invalid("wrong_actor_or_family")
	if not sources.get("direction") is String or sources.direction not in Semantic.DIRECTIONS: return _invalid("invalid_direction")
	if not sources.get("tier") is int or sources.tier<0 or sources.tier>=Semantic.TIERS.size(): return _invalid("invalid_tier")
	if not sources.get("clip") is Dictionary or not sources.get("views") is Dictionary: return _invalid("invalid_sources")
	if not _stroke_shape(stroke): return _invalid("invalid_stroke")
	var clip: Dictionary=sources.clip.duplicate(true)
	if not _clip_shape(clip): return _invalid("invalid_clip_metadata")
	if clip.rigid_trajectory!=stroke.revision: return _invalid("trajectory_mismatch")
	var views: Dictionary={}
	var textures: Dictionary={}
	for frame: Dictionary in clip.frames:
		var view_id: String=frame.tool.view_id
		if not sources.views.has(view_id) or not sources.views[view_id] is Dictionary: return _invalid("missing_equipment_view")
		if views.has(view_id): continue
		var raw: Dictionary=sources.views[view_id]
		if not _view_shape(raw) or raw.dataset_id!=clip.dataset_id: return _invalid("invalid_equipment_metadata")
		var view:=Semantic.decode_equipment(raw)
		if not _load_region(view.path,view.rect,texture_resolver,textures): return _invalid("unavailable_equipment_source")
		views[view_id]=view
	var boundary:=-1
	for index: int in range(clip.frames.size()):
		if float(clip.frames[index].start_phase)==float(stroke.active_from): boundary=index
	if boundary<=0: return _invalid("missing_boundary_or_bridge")
	if float(clip.frames[0].start_phase)>float(stroke.keys[0].phase): return _invalid("uncovered_preparation")
	var boundary_frame: Dictionary=clip.frames[boundary]
	var canonical: Dictionary=views[boundary_frame.tool.view_id]
	if canonical.rect.position!=Vector2.ZERO or canonical.rect.size!=stroke.tool.canvas: return _invalid("canonical_canvas_mismatch")
	if textures[canonical.path].get_size()!=canonical.rect.size: return _invalid("canonical_source_not_full_png")
	for anchor: String in ["grip_primary","grip_secondary","working_edge"]:
		if canonical[anchor]!=stroke.tool[anchor]: return _invalid("canonical_anchor_mismatch")
	for frame: Dictionary in clip.frames:
		if float(frame.start_phase)>=float(stroke.active_from) and float(frame.start_phase)<=float(stroke.active_to):
			if frame.tool.view_id!=boundary_frame.tool.view_id or not frame.tool.visible: return _invalid("noncanonical_active_view")
	# Retain the representative profile path as provenance, never as fallback.
	var bound_stroke:=stroke.duplicate(true)
	bound_stroke.profile_tool_path=stroke.tool.path
	bound_stroke.tool.path=canonical.path
	var body:=Semantic.decode_sample(sources.actor,sources.family,sources.direction,float(stroke.active_from),clip)
	# Authoring owns one local native origin, independent of the world capture.
	# A coincident raster at a convenient feet cannot hide a different native
	# representation that would jump at another rounding threshold.
	var native_boundary:=Pose.bind(body,canonical,bound_stroke,float(stroke.active_from),bound_stroke.origin)
	if not native_boundary.valid: return _invalid(str(native_boundary.reason_code))
	if body.tool.origin!=native_boundary.sample.tool.origin: return _invalid("canonical_native_origin_mismatch")
	var bound:=Pose.bind(body,canonical,bound_stroke,float(stroke.active_from),feet)
	if not bound.valid: return _invalid(str(bound.reason_code))
	var bridge:=Semantic.decode_sample(sources.actor,sources.family,sources.direction,float(clip.frames[boundary-1].start_phase),clip)
	if not _same_authored_pose(bridge,body): return _invalid("bridge_pose_mismatch")
	var boundary_draw:=Renderer.prepare(bound.sample,canonical,feet,47.0)
	var authored_draw:=Renderer.prepare(_compensate_authored(body,bound_stroke,feet),canonical,feet,47.0)
	if not boundary_draw.valid or not authored_draw.valid: return _invalid("invalid_boundary_draw")
	if not _same_draw_commands(authored_draw.commands,boundary_draw.commands): return _invalid("bridge_transform_mismatch")
	# Validate every declared raster layer/view before committing anything. The
	# runtime compositor still measures real palms again at the actual phase.
	for index: int in range(clip.frames.size()):
		var frame: Dictionary=clip.frames[index]
		var decoded:=Semantic.decode_sample(sources.actor,sources.family,sources.direction,float(frame.start_phase),clip)
		# Even unreachable phases declare real raster sources; validate their
		# regions without pretending their pose is a legal physical sample.
		for layer: Dictionary in decoded.layers:
			if not _load_region(layer.path,layer.rect,texture_resolver,textures): return _invalid("unavailable_draw_source")
		var phase:=maxf(float(frame.start_phase),float(bound_stroke.keys[0].phase))
		var next: float=float(clip.frames[index+1].start_phase) if index+1<clip.frames.size() else INF
		if phase>float(bound_stroke.active_to) or phase>=next: continue
		decoded=Semantic.decode_sample(sources.actor,sources.family,sources.direction,phase,clip)
		var resolved:=_resolve_pose(decoded,canonical,views,bound_stroke,phase,feet)
		if not resolved.valid: return _invalid(str(resolved.reason_code))
		for command: Dictionary in resolved.prepared.commands:
			if not _load_region(command.path,command.source,texture_resolver,textures): return _invalid("unavailable_draw_source")
	_actor=sources.actor; _family=sources.family; _direction=sources.direction; _tier=sources.tier
	_clip=clip; _views=views; _canonical=canonical.duplicate(true); _stroke=bound_stroke
	_ready=true
	return {"valid":true,"reason_code":""}

func stroke_snapshot() -> Dictionary:
	return _stroke.duplicate(true) if _ready else {}

func resolve(phase: float, feet: Vector2, height: float, direction: String, tier: int) -> Dictionary:
	if not _ready: return _invalid("unconfigured_capture")
	if not is_finite(height) or height!=47.0: return _invalid("density_mismatch")
	if direction!=_direction: return _invalid("direction_mismatch")
	if tier!=_tier: return _invalid("tier_mismatch")
	if not is_finite(phase) or phase<float(_stroke.keys[0].phase) or phase>float(_stroke.active_to): return _invalid("invalid_visual_phase")
	var body:=Semantic.decode_sample(_actor,_family,_direction,phase,_clip)
	var resolved:=_resolve_pose(body,_canonical,_views,_stroke,phase,feet)
	if not resolved.valid: return _invalid(str(resolved.reason_code))
	return {"valid":true,"reason_code":"","sample":resolved.sample,"equipment":resolved.equipment,
		"source_mode":resolved.source_mode,"visual_edge":resolved.prepared.working_edge}

static func _resolve_pose(body: Dictionary, canonical: Dictionary, views: Dictionary, stroke: Dictionary, phase: float, feet: Vector2) -> Dictionary:
	# Guard the SAME physical capture in both branches. The inert branch discards
	# the canonical transform; it never discards origin/revision/phase guards.
	var bound:=Pose.bind(body,canonical,stroke,phase,feet)
	if not bound.valid: return _invalid(str(bound.reason_code))
	var inert:=phase<float(stroke.active_from)
	var sample: Dictionary=_compensate_authored(body,stroke,feet) if inert else bound.sample
	var equipment: Dictionary=views[body.tool.view_id].duplicate(true) if inert else canonical.duplicate(true)
	var prepared:=Renderer.prepare(sample,equipment,feet,47.0)
	if not prepared.valid: return _invalid(str(prepared.reason_code))
	return {"valid":true,"reason_code":"","sample":sample,"equipment":equipment,
		"source_mode":"authored_preparation" if inert else "canonical_stroke","prepared":prepared}

static func _compensate_authored(body: Dictionary, stroke: Dictionary, feet: Vector2) -> Dictionary:
	var sample:=body.duplicate(true)
	# Same final Vector2 addition as MiningPose. Do not change drawn palms or
	# apply the correction to the canonical result, which is already anchored.
	sample.tool.origin+=(Vector2(stroke.origin)-feet)/Stroke.SCALE
	return sample

func _reset() -> void:
	_ready=false; _actor=""; _family=""; _direction=""; _tier=-1
	_clip={}; _views={}; _canonical={}; _stroke={}

static func _same_authored_pose(a: Dictionary, b: Dictionary) -> bool:
	for key: String in ["revision","dataset_id","rigid_trajectory","canvas","pivot","registration_offset","scale_height","layers","sockets","tool","contact_native"]:
		if a.get(key)!=b.get(key): return false
	return true

static func _same_draw_commands(a: Array, b: Array) -> bool:
	if a.size()!=b.size(): return false
	for index: int in range(a.size()):
		var left: Dictionary=a[index].duplicate()
		var right: Dictionary=b[index].duplicate()
		if left.get("kind")=="equipment" and right.get("kind")=="equipment":
			# JSON can change the last bits of a double angle while CanvasItem
			# receives exactly the same float Transform2D. Compare that actual
			# matrix without epsilon; all other fields, including origin/factor,
			# source regions, depths and paths, still require literal equality.
			var left_transform:=Transform2D(left.rotation,Vector2.ONE*left.factor,0.0,left.origin)
			var right_transform:=Transform2D(right.rotation,Vector2.ONE*right.factor,0.0,right.origin)
			if left_transform!=right_transform: return false
			left.erase("rotation");right.erase("rotation")
		if left!=right: return false
	return true

static func _number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))

static func _integer(value: Variant) -> bool:
	# JSON.parse_string represents raw numbers as floats. Accept exact integral
	# values representable by the decoder's int64, never bools or numeric text.
	if value is int: return true
	return value is float and is_finite(value) and value>=-9223372036854775808.0 and value<9223372036854775808.0 and value==floor(value)

static func _pair(value: Variant) -> bool:
	return value is Array and value.size()==2 and _number(value[0]) and _number(value[1])

static func _rectangle(value: Variant) -> bool:
	if not value is Array or value.size()!=4: return false
	for coordinate: Variant in value:
		if not _number(coordinate) or float(coordinate)!=roundf(float(coordinate)): return false
	return value[0]>=0 and value[1]>=0 and value[2]>0 and value[3]>0

static func _path(value: Variant) -> bool:
	return value is String and value.begins_with("res://") and value.length()>6 and not ".." in value

static func _vector(value: Variant) -> bool:
	return value is Vector2 and value.is_finite()

static func _stroke_shape(value: Dictionary) -> bool:
	if not value.get("revision") is String or value.revision.is_empty() or not value.get("duration") is float or not _number(value.duration) or value.duration<=0: return false
	if not _vector(value.get("origin")) or not _vector(value.get("heading")): return false
	if not _number(value.get("active_from")) or not _number(value.get("active_to")): return false
	if not value.get("keys") is Array or value.keys.size()<2 or not value.get("tool") is Dictionary: return false
	for key: Variant in value.keys:
		if not key is Dictionary or not _number(key.get("phase")) or not _number(key.get("rotation")) or not _vector(key.get("tip")): return false
	if not _path(value.tool.get("path")) or not _vector(value.tool.get("canvas")): return false
	for anchor: String in ["grip_primary","grip_secondary","working_edge"]:
		if not _vector(value.tool.get(anchor)): return false
	return true

static func _clip_shape(clip: Dictionary) -> bool:
	if not clip.get("authored_inert_preparation") is bool or not clip.authored_inert_preparation: return false
	if not _integer(clip.get("revision")) or clip.revision<1: return false
	if not clip.get("dataset_id") is String or clip.dataset_id.is_empty() or not clip.get("rigid_trajectory") is String or clip.rigid_trajectory.is_empty(): return false
	if not clip.get("review_status") is String or clip.review_status not in ["approved","pending"]: return false
	if not _pair(clip.get("canvas")) or not _pair(clip.get("pivot")) or not _pair(clip.get("registration_offset",[0,0])) or not _pair(clip.get("contact_native")): return false
	if not _number(clip.get("scale_height")) or float(clip.scale_height)!=56.0: return false
	if not _number(clip.get("contact_phase")) or clip.contact_phase<0 or clip.contact_phase>1 or not _integer(clip.get("contact_frame")): return false
	if not clip.get("frames") is Array or clip.frames.is_empty() or clip.contact_frame<0 or clip.contact_frame>=clip.frames.size(): return false
	var previous:=-1.0
	for frame: Variant in clip.frames:
		if not frame is Dictionary or not _number(frame.get("start_phase")): return false
		if frame.start_phase<=previous or frame.start_phase<0 or frame.start_phase>1: return false
		previous=float(frame.start_phase)
		if not frame.get("layers") is Array or frame.layers.is_empty(): return false
		for layer: Variant in frame.layers:
			if not layer is Dictionary or not _path(layer.get("path")) or not _rectangle(layer.get("rect")) or not _integer(layer.get("depth")): return false
		if not frame.get("sockets") is Dictionary or not frame.get("tool") is Dictionary: return false
		var sockets: Dictionary=frame.sockets
		if not _pair(sockets.get("primary_hand")) or not _pair(sockets.get("secondary_hand")) or not sockets.get("secondary_active") is bool: return false
		var tool: Dictionary=frame.tool
		if not tool.get("view_id") is String or tool.view_id.is_empty() or not tool.get("visible") is bool or not _pair(tool.get("origin")) or not _number(tool.get("rotation")) or not _integer(tool.get("depth")): return false
	return true

static func _view_shape(view: Dictionary) -> bool:
	if not view.get("id") is String or view.id.is_empty() or not view.get("dataset_id") is String or view.dataset_id.is_empty(): return false
	if not _path(view.get("path")) or not _rectangle(view.get("rect")) or not _number(view.get("scale_height")) or float(view.scale_height)!=56.0: return false
	for anchor: String in ["grip_primary","grip_secondary","working_edge"]:
		if not _pair(view.get(anchor)): return false
	if view.has("working_polygon"):
		if not view.working_polygon is Array: return false
		for point: Variant in view.working_polygon:
			if not _pair(point): return false
	if view.has("segments"):
		if not view.segments is Array or view.segments.is_empty(): return false
		for segment: Variant in view.segments:
			if not segment is Dictionary or not _rectangle(segment.get("rect")) or not _integer(segment.get("depth_offset")): return false
			for key: Variant in segment:
				if key not in ["rect","depth_offset"]: return false
	return true

static func _load_region(path: String, region: Rect2, resolver: Callable, cache: Dictionary) -> bool:
	if not cache.has(path):
		var resource: Variant=resolver.call(path)
		if not resource is Texture2D: return false
		cache[path]=resource
	return Rect2(Vector2.ZERO,cache[path].get_size()).encloses(region)

static func _invalid(reason: String) -> Dictionary:
	return {"valid":false,"reason_code":reason}
