extends "res://scripts/review/mining_se_fixed_contact06.gd"
## Uses the same rigid renderer as SE. Only source and authored anchors differ.
const SW_FIXTURE := "res://assets/art/action_v6/mining_SW_fixed_gesture01/contact01/fixture01.json"
const SW_FIXTURE_SHA := "b927078b43bb66cd3adce1d26e35bc6f95bee47926b45feef1b2bc7a89999089"
const SW_ID := "SW_fixed01_contact"
var bevel_offset_x: float
var bevel_offset_y: float

func _load_once() -> bool:
	loads+=1
	if loads!=1 or FileAccess.get_sha256(SW_FIXTURE)!=SW_FIXTURE_SHA:
		return _fail("sw_fixture_hash")
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(SW_FIXTURE))
	if not parsed is Dictionary:
		return _fail("sw_fixture_schema")
	raw=parsed
	if raw.get("schema")!="lv_SW_fixed01_contact_presentation01" or raw.get("source_id")!=SW_ID or raw.get("direction")!="down_left" or raw.get("publication")!=false:
		return _fail("sw_fixture_identity")
	if _point(raw.get("canvas"))!=Vector2(64,96) or _point(raw.get("pivot"))!=Vector2(32,60) or _point(raw.get("registration_offset"))!=Vector2.ZERO:
		return _fail("sw_registration")
	if raw.get("scale_height")!=56 or raw.get("height")!=47 or raw.get("tool_depth")!=10 or raw.get("secondary_active")!=true:
		return _fail("sw_density_depth")
	primary=_point(raw.get("primary_hand"))
	secondary=_point(raw.get("secondary_hand"))
	native_origin=_point(raw.get("tool_origin"))
	authored_edge=_point(raw.get("visual_edge_native_after_art_freeze"))
	if not primary.is_finite() or not secondary.is_finite() or native_origin!=primary or not authored_edge.is_finite() or not Base._number(raw.get("rotation")):
		return _fail("sw_rig_points")
	rotation=float(raw.rotation)
	if not raw.get("source_authority") is Dictionary or raw.source_authority.size()!=3:
		return _fail("sw_source_authority")
	authority=raw.source_authority.duplicate(true)
	for path: Variant in authority:
		if not path is String or not path.begins_with("res://assets/art/action_v6/") or ".." in path:
			return _fail("sw_source_path")
		var pin: Variant=authority[path]
		if not pin is Dictionary or pin.get("sha256","")!=FileAccess.get_sha256(path):
			return _fail("sw_source_pin")
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK or Vector2(image.get_size())!=_point(pin.get("size")):
			return _fail("sw_png")
		image.convert(Image.FORMAT_RGBA8)
		images[path]=image
		textures[path]=ImageTexture.create_from_image(image)
	if not raw.get("layers") is Array or raw.layers.size()!=2:
		return _fail("sw_layers")
	for i: int in range(2):
		var entry: Variant=raw.layers[i]
		if not entry is Dictionary or not images.has(entry.get("path")) or _rect(entry.get("rect"))!=Rect2(0,0,64,96) or entry.get("depth")!=i*20:
			return _fail("sw_layer_geometry")
		if images[entry.path].get_size()!=Vector2i(64,96):
			return _fail("sw_layer_size")
		layers.append({"path":str(entry.path),"rect":Rect2(0,0,64,96),"depth":i*20})
	var hands: Image=images[layers[1].path]
	for palm: Vector2 in [primary,secondary.round()]:
		if not Rect2(0,0,64,96).has_point(palm) or hands.get_pixelv(Vector2i(palm)).a!=1.0:
			return _fail("sw_art_grip")
	if not raw.get("equipment_published_literal") is Dictionary:
		return _fail("sw_literal_tool")
	equipment=_names(Motion.decode_equipment(raw.equipment_published_literal))
	if not equipment.get("valid",false) or not Base._source(equipment) or not images.has(equipment.path) or equipment.rect!=Rect2(80,0,40,48):
		return _fail("sw_tool_crop")
	if equipment.grip_primary!=Vector2(18,35) or equipment.grip_secondary!=Vector2(20,28) or equipment.working_edge!=Vector2(21,15):
		return _fail("sw_tool_anchors")
	var rigid_secondary: Vector2=native_origin+(Vector2(equipment.grip_secondary)-Vector2(equipment.grip_primary)).rotated(rotation)
	if secondary.distance_to(rigid_secondary)>Base.GRIP_TOLERANCE:
		return _fail("sw_secondary_grip")
	# Fixed point in the opaque metal outline, inset .25 px from its lower/right edges.
	# The source export is immutable; this selects a different contact landmark.
	var bevel:=Vector2(26.75,14.75)
	var tool: Image=images[equipment.path]
	if tool.get_pixelv(Vector2i(equipment.rect.position+bevel)).to_rgba32()!=0x242a2aff:
		return _fail("sw_bevel_metal")
	var dx: float=float(bevel.x)-float(equipment.grip_primary.x)
	var dy: float=float(bevel.y)-float(equipment.grip_primary.y)
	bevel_offset_x=(float(native_origin.x)-32.0+dx*cos(rotation)-dy*sin(rotation))*47.0/56.0
	bevel_offset_y=(float(native_origin.y)-60.0+dx*sin(rotation)+dy*cos(rotation))*47.0/56.0
	var gate: Dictionary=raw.get("artistic_gate",{})
	if not gate.get("path") is String or FileAccess.get_sha256(gate.path)!=str(gate.get("sha256","")):
		return _fail("sw_artistic_gate")
	valid=true
	if not pose(Vector2.ZERO).get("valid",false):
		valid=false
		return _fail("sw_native_pose")
	return true

func pose(feet: Vector2,height: float=47.0) -> Dictionary:
	var result: Dictionary=super.pose(feet,height)
	if result.get("valid",false):
		result.source_id=SW_ID
	return result
