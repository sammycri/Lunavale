extends RefCounted
## ONE accepted artistic posture, presentation only. No Game, target or hit policy.
## Same GROUND/F32/round command geometry as authored_se_cycle_pose02, with its
## own frozen visual edge instead of the old Q25 authoring constraint.
const Base = preload("res://scripts/semantic_renderer.gd")
const Motion = preload("res://scripts/semantic_motion.gd")
const FIXTURE := "res://assets/art/action_v6/mining_SE_fixed_gesture01/contact01/fixture01.json"
const FIXTURE_SHA := "7e750c134cea52f2f1f865988516fc811a9afdf5dea6db93e5fc692060e0519d"
var valid := false
var error := ""
var raw: Dictionary = {}
var authority: Dictionary = {}
var images: Dictionary = {}
var textures: Dictionary = {}
var equipment: Dictionary = {}
var layers: Array[Dictionary] = []
var loads := 0
var prepare_calls := 0
var primary := Vector2.ZERO
var secondary := Vector2.ZERO
var native_origin := Vector2.ZERO
var authored_edge := Vector2.ZERO
var rotation := 0.0

func _init() -> void:
	_load_once()

func _fail(reason: String) -> bool:
	error = reason
	return false

static func _names(input: Dictionary) -> Dictionary:
	var output: Dictionary = {}
	for key: Variant in input:
		if not (key is String or key is StringName) or output.has(str(key)): return {}
		output[str(key)] = input[key]
	return output

static func _point(value: Variant) -> Vector2:
	if not value is Array or value.size()!=2 or not Base._number(value[0]) or not Base._number(value[1]): return Vector2.INF
	return Vector2(float(value[0]),float(value[1]))

static func _rect(value: Variant) -> Rect2:
	if not value is Array or value.size()!=4: return Rect2()
	for item: Variant in value:
		if not Base._number(item) or float(item)!=floorf(float(item)): return Rect2()
	return Rect2(float(value[0]),float(value[1]),float(value[2]),float(value[3]))

func _load_once() -> bool:
	loads += 1
	if loads!=1 or FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA: return _fail("fixture_hash_or_load_count")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not parsed is Dictionary: return _fail("fixture_dictionary")
	raw = parsed
	if raw.get("schema")!="lv_SE_fixed06_contact_presentation01" or raw.get("publication")!=false or raw.get("source_id")!="SE_fixed06_contact" or raw.get("family")!="pickaxe" or raw.get("direction")!="down_right": return _fail("source_identity")
	if _point(raw.get("canvas"))!=Vector2(64,96) or _point(raw.get("pivot"))!=Vector2(32,60) or _point(raw.get("registration_offset"))!=Vector2.ZERO: return _fail("fixed_registration")
	if not Base._number(raw.get("scale_height")) or float(raw.scale_height)!=56.0 or not Base._number(raw.get("height")) or float(raw.height)!=47.0: return _fail("fixed_density")
	primary=_point(raw.get("primary_hand"));secondary=_point(raw.get("secondary_hand"));native_origin=_point(raw.get("tool_origin"));authored_edge=_point(raw.get("visual_edge_native_after_art_freeze"))
	if not primary.is_finite() or not secondary.is_finite() or native_origin!=primary or not authored_edge.is_finite() or raw.get("secondary_active")!=true: return _fail("two_real_grips")
	if not Base._number(raw.get("rotation")) or not Base._number(raw.get("tool_depth")) or float(raw.tool_depth)!=10.0: return _fail("tool_pose")
	rotation=float(raw.rotation)
	if not raw.get("source_authority") is Dictionary or raw.source_authority.size()!=3: return _fail("three_sources")
	authority=raw.source_authority.duplicate(true)
	for path: Variant in authority:
		if not path is String or not path.begins_with("res://") or ".." in path: return _fail("source_path")
		var declared: Variant=authority[path]
		if not declared is Dictionary or declared.size()!=2 or not declared.get("sha256") is String or declared.sha256.length()!=64 or FileAccess.get_sha256(path)!=declared.sha256: return _fail("source_hash:"+str(path))
		var size: Vector2=_point(declared.get("size"))
		if not size.is_finite() or size!=size.round() or size.x<=0 or size.y<=0: return _fail("source_size_metadata")
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK or Vector2(image.get_size())!=size: return _fail("literal_png_size:"+str(path))
		image.convert(Image.FORMAT_RGBA8)
		images[path]=image;textures[path]=ImageTexture.create_from_image(image)
	if not raw.get("layers") is Array or raw.layers.size()!=2: return _fail("body_layers")
	for item: Variant in raw.layers:
		if not item is Dictionary or item.size()!=3 or not item.get("path") is String or not authority.has(item.path) or not Base._number(item.get("depth")) or float(item.depth)!=floorf(float(item.depth)): return _fail("body_layer_types")
		var rect: Rect2=_rect(item.get("rect"))
		if rect!=Rect2(0,0,64,96) or Vector2(images[item.path].get_size())!=Vector2(64,96): return _fail("body_source_bounds")
		layers.append({"path":str(item.path),"rect":rect,"depth":int(item.depth)})
	if layers[0].depth!=0 or layers[1].depth!=20: return _fail("body_order")
	var hands: Image=images[layers[1].path]
	for palm: Vector2 in [primary,secondary]:
		if palm!=palm.round() or not Rect2(0,0,64,96).has_point(palm) or hands.get_pixelv(Vector2i(palm)).a!=1.0: return _fail("palm_not_opaque")
	if not raw.get("equipment_published_literal") is Dictionary: return _fail("published_tool")
	equipment=_names(Motion.decode_equipment(raw.equipment_published_literal))
	if not equipment.get("valid",false) or not Base._source(equipment) or not authority.has(equipment.path) or equipment.rect!=Rect2(80,0,40,56) or float(equipment.scale_height)!=56.0: return _fail("published_tool_geometry")
	if equipment.grip_primary!=Vector2(14,32) or equipment.grip_secondary!=Vector2(14,24) or equipment.working_edge!=Vector2(20,14): return _fail("published_tool_anchors")
	var edge: Vector2=native_origin+(Vector2(equipment.working_edge)-Vector2(equipment.grip_primary)).rotated(rotation)
	var secondary_grip: Vector2=native_origin+(Vector2(equipment.grip_secondary)-Vector2(equipment.grip_primary)).rotated(rotation)
	if edge.distance_to(authored_edge)>.001 or secondary.distance_to(secondary_grip)>Base.GRIP_TOLERANCE: return _fail("frozen_authored_rig")
	var tool_image: Image=images[equipment.path]
	var steel: Array=[0x242a2aff,0x788c8fff,0x49585dff,0xb9c8bdff]
	if int(tool_image.get_pixelv(Vector2i(equipment.rect.position+equipment.working_edge)).to_rgba32()) not in steel: return _fail("edge_not_real_metal")
	var gate: Dictionary=raw.get("artistic_gate",{})
	if not gate.get("path") is String or FileAccess.get_sha256(gate.path)!=str(gate.get("sha256","")): return _fail("artistic_gate_hash")
	var accepted: Variant=JSON.parse_string(FileAccess.get_file_as_string(gate.path))
	if not accepted is Dictionary or not accepted.get("accepted",false) or accepted.get("native_executed",true): return _fail("artistic_gate_scope")
	valid=true
	return true

func pose(feet: Vector2,height: float=47.0) -> Dictionary:
	prepare_calls+=1
	if not valid: return {"valid":false,"reason_code":error}
	if not feet.is_finite() or height!=47.0: return {"valid":false,"reason_code":"source47_actor"}
	# Literal compositor ordering/math from authored_se_cycle_pose02.prepare.
	var canvas:=Vector2(64,96)
	var pivot:=Vector2(32,60)
	var factor:=height/56.0
	var body_origin: Vector2=(feet-pivot*factor).round()
	var body_size: Vector2=(canvas*factor).round()
	var commands: Array[Dictionary]=[]
	var depths: Dictionary={}
	for layer: Dictionary in layers:
		depths[layer.depth]=true
		commands.append({"kind":"body","path":layer.path,"source":layer.rect,"destination":Rect2(body_origin,body_size),"depth":layer.depth})
	var segments: Dictionary=Base._equipment_segments(equipment)
	if not segments.valid: return {"valid":false,"reason_code":str(segments.reason_code)}
	var origin: Vector2=(feet+(native_origin-pivot)*factor).round()
	var primary_world: Vector2=body_origin+primary*body_size/canvas
	var secondary_world: Vector2=body_origin+secondary*body_size/canvas
	var secondary_grip: Vector2=origin+(Vector2(equipment.grip_secondary)-Vector2(equipment.grip_primary)).rotated(rotation)*factor
	var edge: Vector2=origin+(Vector2(equipment.working_edge)-Vector2(equipment.grip_primary)).rotated(rotation)*factor
	var native_edge: Vector2=native_origin+(Vector2(equipment.working_edge)-Vector2(equipment.grip_primary)).rotated(rotation)
	var primary_error: float=primary_world.distance_to(origin)
	var secondary_error: float=secondary_world.distance_to(secondary_grip)
	if primary_error>Base.GRIP_TOLERANCE or secondary_error>Base.GRIP_TOLERANCE: return {"valid":false,"reason_code":"detached_grip"}
	var expected: Vector2=feet+(authored_edge-pivot)*factor
	if native_edge.distance_to(authored_edge)>.001 or edge.distance_to(expected)>.708: return {"valid":false,"reason_code":"authored_visual_edge_rounding"}
	for segment: Dictionary in segments.values:
		var depth: int=10+int(segment.depth_offset)
		if depths.has(depth): return {"valid":false,"reason_code":"ambiguous_layer_order"}
		var local: Rect2=segment.rect
		commands.append({"kind":"equipment","path":equipment.path,"source":Rect2(equipment.rect.position+local.position,local.size),"destination":Rect2(local.position-Vector2(equipment.grip_primary),local.size),"origin":origin,"rotation":rotation,"factor":factor,"depth":depth})
	commands.sort_custom(func(a: Dictionary,b: Dictionary):return int(a.depth)<int(b.depth))
	return {"valid":true,"reason_code":"","review_only":true,"publication":false,"source_id":"SE_fixed06_contact","source_validation_performed":true,"source_authority_bounds_checked":true,"canonical_contact_claim":false,"contact_checked":true,"contact_native":authored_edge,"native_working_edge":native_edge,"native_contact_error":native_edge.distance_to(authored_edge),"contact_expected":expected,"contact_error":edge.distance_to(expected),"working_edge":edge,"feet":feet,"body_origin":body_origin,"body_size":body_size,"tool_origin":origin,"scale":factor,"primary_error":primary_error,"secondary_error":secondary_error,"tool_visible":true,"secondary_active":true,"commands":commands,"native_intent_point_is_separate":true,"target_input_used":false}

func head() -> Dictionary:
	if not valid:return {}
	var result: Dictionary=raw.head.duplicate(true)
	for field: String in ["command_source","command_destination","head_region"]:result[field]=_rect(result[field])
	var colors: Array=[]
	for color: Variant in result.metal_rgba32:colors.append(int(color))
	result["metal_rgba32"]=colors
	return result

func texture(path: String) -> Texture2D: return textures.get(path)
func source_image(path: String) -> Image: return images.get(path)
func snapshot() -> Dictionary:
	return {"valid":valid,"error":error,"loads":loads,"verified_images":images.size(),"cached_textures":textures.size(),"prepare_calls":prepare_calls,"fixture_sha256":FIXTURE_SHA,"source_id":"SE_fixed06_contact","art_only_accepted":true,"native_contact_accepted":false,"publication":false}
