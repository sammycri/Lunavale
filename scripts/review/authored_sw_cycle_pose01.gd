extends RefCounted
## Isolated five-key SW mining rehearsal; approved03 K2 and normal idle endpoints. No target, cell, Game or pose solving.
## Strict01 contract retained. Caller canonicalizes StringName key types only.
## Caller verifies the supplied source authority against real PNG bytes/sizes.
## This pure composer checks its structure/bounds, never anatomy or optical contact.
const Base = preload("res://scripts/semantic_renderer.gd")
const SCHEMA := "authored_SW_native_cycle_review1"
const CONTACT := Vector2(10.937244815719861,81.06275518428014)
const STARTS_MS := [0,150,190,230,400]
const CONTRACT_KEYS := ["schema","review_id","family","direction","dataset_id","canvas","pivot","registration_offset","contact_native","contact_frame","key_starts_ms","duration_ms","contact_ms","height","feet_policy","equipment_policy","publication"]
const SAMPLE_KEYS := ["valid","dataset_id","family","direction","scale_height","canvas","pivot","registration_offset","contact_native","layers","sockets","tool","key_index"]
const EQUIPMENT_KEYS := ["valid","dataset_id","scale_height","path","rect","grip_primary","grip_secondary","working_edge","segments","id","review_status","working_polygon"]

static func key_for_elapsed(seconds: float) -> int:
	if not is_finite(seconds) or seconds<0.0 or seconds>0.475:return -1
	var index:=0
	for candidate: int in range(1,5):
		if seconds+0.000000001>=float(STARTS_MS[candidate])/1000.0:index=candidate
	return index

static func prepare(sample: Dictionary,equipment: Dictionary,feet: Vector2,contract: Dictionary,source_authority: Dictionary,height: float=47.0) -> Dictionary:
	var checked:=_contract(sample,equipment,contract,height)
	if not checked.valid:return checked
	if not feet.is_finite():return _invalid("invalid_actor")
	if not _authority_valid(source_authority):return _invalid("invalid_source_authority")
	var canvas: Vector2=sample.canvas
	var pivot: Vector2=sample.pivot
	var factor:=height/56.0
	var body_origin: Vector2=(feet-pivot*factor).round()
	var body_size: Vector2=(canvas*factor).round()
	var commands: Array[Dictionary]=[]
	var depths: Dictionary={}
	if not sample.get("layers") is Array or sample.layers.is_empty():return _invalid("missing_body_layers")
	for raw: Variant in sample.layers:
		if not raw is Dictionary or not _exact_keys(raw,["path","rect","depth"]) or not Base._source(raw) or not raw.get("depth") is int:return _invalid("invalid_body_layer")
		if raw.rect.size!=canvas:return _invalid("layer_canvas_mismatch")
		if not _authorized_source(raw,source_authority):return _invalid("unauthorized_body_source")
		if depths.has(raw.depth):return _invalid("ambiguous_layer_order")
		depths[raw.depth]=true
		commands.append({"kind":"body","path":raw.path,"source":raw.rect,"destination":Rect2(body_origin,body_size),"depth":raw.depth})
	if not depths.has(0):return _invalid("missing_body_base")
	var sockets: Dictionary=sample.sockets
	var tool: Dictionary=sample.tool
	if not _exact_keys(sockets,["primary_hand","secondary_hand","secondary_active"]) or not Base._vector(sockets.get("primary_hand")) or not Base._vector(sockets.get("secondary_hand")) or not sockets.get("secondary_active") is bool:return _invalid("invalid_sockets")
	for key: String in ["primary_hand","secondary_hand"]:
		if not Rect2(Vector2.ZERO,canvas).grow(0.001).has_point(sockets[key]):return _invalid("socket_outside_canvas")
	if not _exact_keys(tool,["origin","rotation","depth","visible"]) or not Base._vector(tool.get("origin")) or not Base._number(tool.get("rotation")) or not tool.get("depth") is int or not tool.get("visible") is bool:return _invalid("invalid_tool_pose")
	if sample.key_index==2 and (not tool.visible or not sockets.secondary_active):return _invalid("contact_requires_visible_two_hand_tool")
	if not Base._source(equipment) or not _authorized_source(equipment,source_authority):return _invalid("unauthorized_equipment_source")
	for key: String in ["grip_primary","grip_secondary","working_edge"]:
		if not Base._vector(equipment.get(key)) or not Rect2(Vector2.ZERO,equipment.rect.size).grow(0.001).has_point(equipment[key]):return _invalid("invalid_equipment_anchor")
	var segments:=Base._equipment_segments(equipment)
	if not segments.valid:return _invalid(str(segments.reason_code))
	var origin: Vector2=(feet+(Vector2(tool.origin)-pivot)*factor).round()
	var rotation:=float(tool.rotation)
	var primary: Vector2=body_origin+Vector2(sockets.primary_hand)*body_size/canvas
	var secondary: Vector2=body_origin+Vector2(sockets.secondary_hand)*body_size/canvas
	var secondary_grip: Vector2=origin+(Vector2(equipment.grip_secondary)-Vector2(equipment.grip_primary)).rotated(rotation)*factor
	var edge: Vector2=origin+(Vector2(equipment.working_edge)-Vector2(equipment.grip_primary)).rotated(rotation)*factor
	var native_edge: Vector2=Vector2(tool.origin)+(Vector2(equipment.working_edge)-Vector2(equipment.grip_primary)).rotated(rotation)
	var primary_error:=primary.distance_to(origin)
	var secondary_error:=secondary.distance_to(secondary_grip)
	if tool.visible and (primary_error>Base.GRIP_TOLERANCE or (sockets.secondary_active and secondary_error>Base.GRIP_TOLERANCE)):return _invalid("detached_grip")
	var contact_checked: bool=sample.key_index==2
	var expected: Vector2=feet+(CONTACT-pivot)*factor
	if contact_checked and native_edge.distance_to(CONTACT)>0.001:return _invalid("authored_contact_edge_mismatch")
	if contact_checked and edge.distance_to(expected)>0.708:return _invalid("authored_contact_rounding_mismatch")
	if tool.visible:
		for segment: Dictionary in segments.values:
			var depth: int=int(tool.depth)+int(segment.depth_offset)
			if depths.has(depth):return _invalid("ambiguous_layer_order")
			var local: Rect2=segment.rect
			commands.append({"kind":"equipment","path":equipment.path,"source":Rect2(equipment.rect.position+local.position,local.size),"destination":Rect2(local.position-Vector2(equipment.grip_primary),local.size),"origin":origin,"rotation":rotation,"factor":factor,"depth":depth})
	commands.sort_custom(func(a: Dictionary,b: Dictionary):return int(a.depth)<int(b.depth))
	return {"valid":true,"reason_code":"","review_only":true,"publication":false,"canonical_contact_claim":false,"source_validation_performed":false,"source_authority_bounds_checked":true,"review_id":contract.review_id,"key_index":sample.key_index,"contact_checked":contact_checked,"contact_native":CONTACT,"native_working_edge":native_edge,"native_contact_error":native_edge.distance_to(CONTACT) if contact_checked else null,"contact_expected":expected if contact_checked else null,"contact_error":edge.distance_to(expected) if contact_checked else null,"working_edge":edge,"feet":feet,"body_origin":body_origin,"body_size":body_size,"tool_origin":origin,"scale":factor,"primary_error":primary_error,"secondary_error":secondary_error,"tool_visible":tool.visible,"secondary_active":sockets.secondary_active,"commands":commands}

static func _contract(sample: Dictionary,equipment: Dictionary,contract: Dictionary,height: float) -> Dictionary:
	if not _exact_keys(contract,CONTRACT_KEYS):return _invalid("invalid_review_contract_keys")
	for key: String in ["schema","review_id","family","direction","dataset_id","feet_policy","equipment_policy"]:
		if not contract.get(key) is String:return _invalid("invalid_review_contract_type")
	if contract.schema!=SCHEMA or contract.review_id.is_empty() or contract.review_id.length()>128 or contract.dataset_id.is_empty():return _invalid("invalid_review_identity")
	if contract.family!="pickaxe" or contract.direction!="down_left" or contract.feet_policy!="fixed" or contract.equipment_policy!="rigid":return _invalid("unsupported_review_scope")
	if not contract.get("publication") is bool or contract.publication:return _invalid("review_cannot_publish")
	if not Base._number(contract.get("height")) or float(contract.height)!=47.0 or height!=47.0:return _invalid("review_height_mismatch")
	if not _integer(contract.get("contact_frame")) or contract.contact_frame!=2 or not _integer(contract.get("duration_ms")) or contract.duration_ms!=475 or not _integer(contract.get("contact_ms")) or contract.contact_ms!=190:return _invalid("review_clock_mismatch")
	if not contract.get("key_starts_ms") is Array or contract.key_starts_ms.size()!=5:return _invalid("review_clock_mismatch")
	for index: int in range(5):
		if not _integer(contract.key_starts_ms[index]) or contract.key_starts_ms[index]!=STARTS_MS[index]:return _invalid("review_clock_mismatch")
	if not _exact_keys(sample,SAMPLE_KEYS) or not _allowed_keys(equipment,EQUIPMENT_KEYS):return _invalid("invalid_pose_keys")
	if not sample.get("valid") is bool or not sample.valid or not equipment.get("valid") is bool or not equipment.valid:return _invalid("unavailable_pose")
	for key: String in ["dataset_id","family","direction"]:
		if not sample.get(key) is String or sample[key]!=contract[key]:return _invalid("review_pose_identity_mismatch")
	if not equipment.get("dataset_id") is String or equipment.dataset_id!=contract.dataset_id:return _invalid("dataset_mismatch")
	if not sample.get("key_index") is int or sample.key_index<0 or sample.key_index>4:return _invalid("invalid_key_index")
	for value: Variant in [sample.get("scale_height"),equipment.get("scale_height")]:
		if not Base._number(value) or float(value)!=56.0:return _invalid("density_mismatch")
	# Actions remain64x96; standalone normal idle endpoints remain64x64.
	# Contract canvas describes authored action space, never padding normal idle.
	var geometry: Dictionary={"canvas":Vector2(64,96),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"contact_native":CONTACT}
	for key: String in geometry:
		if _point(contract.get(key))!=geometry[key]:return _invalid("review_geometry_mismatch")
		var expected: Vector2=Vector2(64,64) if key=="canvas" and sample.key_index in [0,4] else geometry[key]
		if not Base._vector(sample.get(key)) or sample[key]!=expected:return _invalid("review_geometry_mismatch")
	if not sample.get("sockets") is Dictionary or not sample.get("tool") is Dictionary:return _invalid("invalid_pose_rig")
	var idle: bool=sample.key_index in [0,4]
	if idle and (sample.tool.get("visible",true) or sample.sockets.get("secondary_active",true)):return _invalid("bookend_requires_hidden_equipment")
	if not idle and (not sample.tool.get("visible",false) or not sample.sockets.get("secondary_active",false)):return _invalid("action_requires_visible_two_hand_tool")
	return {"valid":true,"reason_code":""}

static func _authority_valid(authority: Dictionary) -> bool:
	if authority.is_empty():return false
	for path: Variant in authority:
		if not path is String or not path.begins_with("res://") or ".." in path:return false
		var row: Variant=authority[path]
		if not row is Dictionary or not _exact_keys(row,["sha256","size"]):return false
		if not row.get("sha256") is String or row.sha256.length()!=64:return false
		for character: String in row.sha256:
			if character not in "0123456789abcdef":return false
		var size: Vector2=_point(row.get("size"))
		if not size.is_finite() or size.x<=0 or size.y<=0 or size!=size.round():return false
	return true

static func _authorized_source(source: Dictionary,authority: Dictionary) -> bool:
	if not authority.has(source.path):return false
	return Rect2(Vector2.ZERO,_point(authority[source.path].size)).encloses(source.rect)

static func _point(value: Variant) -> Vector2:
	if Base._vector(value):return value
	if value is Array and value.size()==2 and Base._number(value[0]) and Base._number(value[1]):return Vector2(float(value[0]),float(value[1]))
	return Vector2.INF

static func _integer(value: Variant) -> bool:
	return Base._number(value) and float(value)==floorf(float(value))

static func _allowed_keys(value: Dictionary,keys: Array) -> bool:
	for key: Variant in value:
		if not key is String or key not in keys:return false
	return true

static func _exact_keys(value: Dictionary,keys: Array) -> bool:
	return value.size()==keys.size() and _allowed_keys(value,keys)

static func _invalid(reason: String) -> Dictionary:
	return {"valid":false,"reason_code":reason,"review_only":true,"publication":false,"canonical_contact_claim":false}
