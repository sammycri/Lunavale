class_name MiningPose
extends RefCounted
## Joins an authored body to the immutable physical stroke. No target or IK is
## accepted here; the PNG's real palm sockets remain the renderer's authority.
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const DIRECTIONS=["right","down_right","down","down_left","left","up_left","up","up_right"]

static func bind(body: Dictionary, equipment: Dictionary, stroke: Dictionary, phase: float, feet: Vector2) -> Dictionary:
	if not feet.is_finite() or not is_finite(phase): return _invalid("invalid_actor_or_phase")
	if not body.get("valid") is bool or not equipment.get("valid") is bool: return _invalid("unavailable_pose")
	if not body.valid or not equipment.valid: return _invalid("unavailable_pose")
	if not body.get("actor") is String or not body.get("family") is String: return _invalid("wrong_actor_or_family")
	if body.actor!="hero" or body.family!="pickaxe": return _invalid("wrong_actor_or_family")
	if not stroke.get("revision") is String or str(stroke.revision).is_empty(): return _invalid("invalid_stroke")
	if not body.get("rigid_trajectory") is String or str(body.rigid_trajectory).is_empty() or body.rigid_trajectory!=stroke.get("revision"): return _invalid("trajectory_mismatch")
	if not body.get("dataset_id") is String or not equipment.get("dataset_id") is String: return _invalid("dataset_mismatch")
	if body.dataset_id.is_empty() or body.dataset_id!=equipment.dataset_id: return _invalid("dataset_mismatch")
	var validated:=_validated_stroke(stroke)
	if validated.is_empty(): return _invalid("invalid_stroke")
	var direction: int=Work.DIRECTIONS.find(validated.heading)
	if direction<0 or not body.get("direction") is String: return _invalid("direction_mismatch")
	if body.direction!=DIRECTIONS[direction]: return _invalid("direction_mismatch")
	if feet.distance_squared_to(validated.origin)>0.0001: return _invalid("actor_moved")
	if phase<float(validated.keys[0].phase) or phase>float(validated.active_to): return _invalid("invalid_visual_phase")
	if not _number(body.get("phase")) or absf(float(body.phase)-phase)>0.0000001: return _invalid("body_phase_mismatch")
	if not _vector(body.get("pivot")) or not _vector(body.get("registration_offset",Vector2.ZERO)) or not body.get("tool") is Dictionary: return _invalid("invalid_body_registration")
	if not _number(body.get("scale_height")) or not _number(equipment.get("scale_height")): return _invalid("density_mismatch")
	if float(body.scale_height)!=56.0 or float(equipment.scale_height)!=56.0: return _invalid("density_mismatch")
	if not equipment.get("rect") is Rect2 or equipment.rect.size!=validated.tool.canvas: return _invalid("tool_canvas_mismatch")
	for anchor: String in ["grip_primary","grip_secondary","working_edge"]:
		if not _vector(equipment.get(anchor)) or Vector2(equipment[anchor]).distance_squared_to(validated.tool[anchor])>0.00000001: return _invalid("tool_anchor_mismatch")
	var rigid:=Stroke.sample(validated,phase*float(validated.duration))
	# Derive the native rig before adding world coordinates. Subtracting feet
	# from a rounded world grip loses low bits and can move a raster pixel at
	# the preparation/active seam. Authoring uses this same local convention.
	var local_stroke:=validated.duplicate()
	local_stroke.origin=Vector2.ZERO
	var local_rigid:=Stroke.sample(local_stroke,phase*float(validated.duration))
	var result:=body.duplicate(true)
	# World motion stays fixed to the captured origin. Registration is cancelled
	# here once, then applied once by the ordinary compositor, including rounding.
	# Preserve the existing <=.01 feet guard: a small accepted actor displacement
	# must not drag the physical tool away from its captured world origin.
	result.tool.origin=Vector2(body.pivot)-Vector2(body.get("registration_offset",Vector2.ZERO))+Vector2(local_rigid.origin)/Stroke.SCALE
	result.tool.origin+=(Vector2(validated.origin)-feet)/Stroke.SCALE
	result.tool.rotation=float(rigid.rotation)
	return {"valid":true,"reason_code":"","sample":result,"working_tip":rigid.tip}

static func _validated_stroke(value: Dictionary) -> Dictionary:
	if not _vector(value.get("origin")) or not _vector(value.get("heading")): return {}
	var direction: int=Work.DIRECTIONS.find(value.heading)
	if direction<0 or not value.get("keys") is Array or not value.get("tool") is Dictionary: return {}
	if not _number(value.get("active_from")) or not _number(value.get("active_to")): return {}
	var view: Dictionary={"keys":value.keys,"tool":value.tool,"active_from":value.active_from,"active_to":value.active_to}
	var profile: Dictionary={"schema_version":1,"revision":value.get("revision"),"duration":value.get("duration"),"directions":{str(direction):view}}
	return Stroke.capture(profile,Work.capture(value.origin,value.heading,"pose_validation","pickaxe",0,1))

static func _number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))

static func _vector(value: Variant) -> bool:
	return value is Vector2 and (value as Vector2).is_finite()

static func _invalid(reason: String) -> Dictionary:
	return {"valid":false,"reason_code":reason}
