extends RefCounted
## Explicit S contact-STILL review composer. No target/scene/Game/input is used.
## This is a separate authored-contact domain, never a canonical-reach bypass.
## It composes the same fixed native body/tool transforms; it solves no pose.
## Source/anatomy/optical contact and a complete cycle require separate review.
const Base = preload("res://scripts/semantic_renderer.gd")
const REFERENCE_HEIGHT := 56.0
const GRIP_TOLERANCE := 2.0 # Same world/raster tolerance as the published renderer.
const NATIVE_EDGE_TOLERANCE := 0.001 # Declared coordinate/float arithmetic only.
const ROUNDING_BOUND := 0.708 # sqrt(.5^2+.5^2)+native tolerance at47/56.
const SCHEMA := "lv_authored_contact_still_review1"
const CONTRACT_KEYS := ["schema","review_id","family","direction","dataset_id","canvas","pivot","registration_offset","contact_native","height","feet_policy","equipment_policy","publication"]

static func prepare(sample: Dictionary, equipment: Dictionary, feet: Vector2, contract: Dictionary, height: float = 47.0) -> Dictionary:
	var checked: Dictionary=_contract(sample,equipment,contract,height)
	if not checked.valid:return checked
	if not feet.is_finite() or not is_finite(height) or height<=0: return _invalid("invalid_actor")
	if not bool(sample.get("valid",false)) or not bool(equipment.get("valid",false)): return _invalid("unavailable_pose")
	if str(sample.get("dataset_id","")).is_empty() or sample.get("dataset_id")!=equipment.get("dataset_id"): return _invalid("dataset_mismatch")
	if float(sample.get("scale_height",0))!=REFERENCE_HEIGHT or float(equipment.get("scale_height",0))!=REFERENCE_HEIGHT: return _invalid("density_mismatch")
	if not Base._vector(sample.get("canvas")) or not Base._vector(sample.get("pivot")) or not Base._vector(sample.get("contact_native")): return _invalid("invalid_canvas")
	var canvas: Vector2=sample.canvas
	var pivot: Vector2=sample.pivot
	var registration: Variant=sample.get("registration_offset",Vector2.ZERO)
	if not Base._vector(registration): return _invalid("invalid_registration")
	if canvas.x<=0 or canvas.y<=0 or canvas!=canvas.round() or not Rect2(Vector2.ZERO,canvas).grow(0.001).has_point(pivot): return _invalid("invalid_canvas")
	if not sample.get("layers") is Array or sample.layers.is_empty(): return _invalid("missing_body_layers")
	var factor:=height/REFERENCE_HEIGHT
	# Clip-level native registration is the same fixed convention as locomotion.
	# It applies once to every layer and the tool, never per-frame or per-target.
	var registered_feet: Vector2=feet+Vector2(registration)*factor
	# This review path explicitly validates an authored native edge, not Work.REACH.
	var commands: Array[Dictionary]=[]
	var depths: Dictionary={}
	var body_origin: Vector2=(registered_feet-pivot*factor).round()
	var body_size: Vector2=(canvas*factor).round()
	for layer: Variant in sample.layers:
		if not layer is Dictionary or not Base._source(layer) or not layer.get("depth") is int: return _invalid("invalid_body_layer")
		var rect: Rect2=layer.rect
		# All raster layers share the declared canvas/pivot, including transparent
		# forearm overlays. Cropping cannot silently shift a hand relative to body.
		if rect.size!=canvas: return _invalid("layer_canvas_mismatch")
		if depths.has(int(layer.depth)): return _invalid("ambiguous_layer_order")
		depths[int(layer.depth)]=true
		commands.append({"kind":"body","path":str(layer.path),"source":rect,"destination":Rect2(body_origin,body_size),"depth":int(layer.depth)})
	var sockets: Dictionary=sample.get("sockets",{})
	var tool: Dictionary=sample.get("tool",{})
	if not Base._vector(sockets.get("primary_hand")) or not Base._vector(sockets.get("secondary_hand")) or not sockets.get("secondary_active") is bool: return _invalid("invalid_sockets")
	if not Rect2(Vector2.ZERO,canvas).grow(0.001).has_point(sockets.primary_hand) or not Rect2(Vector2.ZERO,canvas).grow(0.001).has_point(sockets.secondary_hand): return _invalid("socket_outside_canvas")
	if not Base._vector(tool.get("origin")) or not Base._number(tool.get("rotation")) or not tool.get("depth") is int or not tool.get("visible") is bool: return _invalid("invalid_tool_pose")
	if not Base._source(equipment): return _invalid("invalid_equipment_source")
	for key: String in ["grip_primary","grip_secondary","working_edge"]:
		if not Base._vector(equipment.get(key)) or not Rect2(Vector2.ZERO,equipment.rect.size).grow(0.001).has_point(equipment[key]): return _invalid("invalid_equipment_anchor")
	var origin: Vector2=(registered_feet+(Vector2(tool.origin)-pivot)*factor).round()
	var rotation:=float(tool.rotation)
	# Measure against the actual rounded body rectangle, not an ideal unrounded
	# transform. Its destination dimensions are the same raster rule as BL013.
	var primary: Vector2=body_origin+Vector2(sockets.primary_hand)*body_size/canvas
	var secondary: Vector2=body_origin+Vector2(sockets.secondary_hand)*body_size/canvas
	var secondary_grip:=origin+(Vector2(equipment.grip_secondary)-Vector2(equipment.grip_primary)).rotated(rotation)*factor
	var edge:=origin+(Vector2(equipment.working_edge)-Vector2(equipment.grip_primary)).rotated(rotation)*factor
	var native_edge: Vector2=Vector2(tool.origin)+(Vector2(equipment.working_edge)-Vector2(equipment.grip_primary)).rotated(rotation)
	var native_error: float=native_edge.distance_to(sample.contact_native)
	if native_error>NATIVE_EDGE_TOLERANCE:return _invalid("authored_edge_mismatch")
	var primary_error:=primary.distance_to(origin)
	var secondary_error:=secondary.distance_to(secondary_grip)
	if bool(tool.visible):
		if primary_error>GRIP_TOLERANCE or (bool(sockets.secondary_active) and secondary_error>GRIP_TOLERANCE): return _invalid("detached_grip")
	var segments:=Base._equipment_segments(equipment)
	if not segments.valid: return _invalid(str(segments.reason_code))
	if bool(tool.visible):
		for segment: Dictionary in segments.values:
			var depth: int=int(tool.depth)+int(segment.depth_offset)
			if depths.has(depth): return _invalid("ambiguous_layer_order")
			var local: Rect2=segment.rect
			commands.append({"kind":"equipment","path":str(equipment.path),"source":Rect2(equipment.rect.position+local.position,local.size),"destination":Rect2(local.position-Vector2(equipment.grip_primary),local.size),"origin":origin,"rotation":rotation,"factor":factor,"depth":depth})
	commands.sort_custom(func(a: Dictionary,b: Dictionary): return int(a.depth)<int(b.depth))
	var expected:=registered_feet+(Vector2(sample.contact_native)-pivot)*factor
	if edge.distance_to(expected)>ROUNDING_BOUND:return _invalid("authored_world_edge_mismatch")
	return {"review_only":true,"publication":false,"source_validation_performed":false,"canonical_contact_claim":false,"review_id":contract.review_id,"feet":feet,"native_working_edge":native_edge,"native_contact_error":native_error,"body_origin":body_origin,"body_size":body_size,"tool_origin":origin,"valid":true,"reason_code":"","commands":commands,"scale":factor,"primary_error":primary_error,"secondary_error":secondary_error,"working_edge":edge,"contact_expected":expected,"contact_error":edge.distance_to(expected)}

static func _contract(sample: Dictionary,equipment: Dictionary,contract: Dictionary,height: float) -> Dictionary:
	if contract.size()!=CONTRACT_KEYS.size():return _invalid("invalid_review_contract_keys")
	for key: Variant in contract:
		if not key is String or key not in CONTRACT_KEYS:return _invalid("invalid_review_contract_keys")
	for key: String in ["schema","review_id","family","direction","dataset_id","feet_policy","equipment_policy"]:
		if not contract.get(key) is String:return _invalid("invalid_review_contract_type")
	if contract.schema!=SCHEMA or contract.review_id.is_empty() or contract.review_id.length()>128:return _invalid("invalid_review_contract_identity")
	if contract.family!="pickaxe" or contract.direction!="down" or contract.feet_policy!="fixed" or contract.equipment_policy!="rigid":return _invalid("unsupported_review_scope")
	if not contract.get("publication") is bool or contract.publication:return _invalid("review_cannot_publish")
	if not Base._number(contract.get("height")) or float(contract.height)!=47.0 or height!=47.0:return _invalid("review_height_mismatch")
	if not sample.get("valid") is bool or not sample.valid or not equipment.get("valid") is bool or not equipment.valid:return _invalid("unavailable_pose")
	for key: String in ["dataset_id","family","direction"]:
		if not sample.get(key) is String:return _invalid("invalid_pose_identity")
	if not equipment.get("dataset_id") is String:return _invalid("invalid_equipment_identity")
	if sample.dataset_id!=contract.dataset_id or sample.family!=contract.family or sample.direction!=contract.direction:return _invalid("review_pose_identity_mismatch")
	for value: Variant in [sample.get("scale_height"),equipment.get("scale_height")]:
		if not Base._number(value) or float(value)!=REFERENCE_HEIGHT:return _invalid("density_mismatch")
	for key: String in ["canvas","pivot","contact_native"]:
		if not Base._vector(sample.get(key)):return _invalid("invalid_pose_geometry")
		var declared: Vector2=_point(contract.get(key))
		if not declared.is_finite() or declared!=sample[key]:return _invalid("review_geometry_mismatch")
	var registration: Variant=sample.get("registration_offset",Vector2.ZERO)
	if not Base._vector(registration) or registration!=Vector2.ZERO or _point(contract.get("registration_offset"))!=Vector2.ZERO:return _invalid("review_requires_zero_registration")
	if sample.canvas.x>128 or sample.canvas.y>128:return _invalid("review_canvas_out_of_scope")
	if not sample.get("sockets") is Dictionary or not sample.get("tool") is Dictionary:return _invalid("invalid_pose_rig")
	if not sample.tool.get("visible") is bool or not sample.tool.visible:return _invalid("contact_still_requires_visible_tool")
	if not sample.sockets.get("secondary_active") is bool or not sample.sockets.secondary_active:return _invalid("contact_still_requires_two_grips")
	return {"valid":true,"reason_code":""}

static func _point(value: Variant) -> Vector2:
	if Base._vector(value):return value
	if value is Array and value.size()==2 and Base._number(value[0]) and Base._number(value[1]):return Vector2(float(value[0]),float(value[1]))
	return Vector2.INF

static func _invalid(reason: String) -> Dictionary:
	return {"valid":false,"reason_code":reason,"review_only":true,"publication":false,"canonical_contact_claim":false}
