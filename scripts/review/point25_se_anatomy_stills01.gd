extends RefCounted
## Two frozen presentation-only stills. No Game, cell/target, contact or ore module.
const FIXTURE := "res://docs/evidence/e1_point25_se_anatomy_stills_20261030/fixture01.json"
const FIXTURE_SHA := "fa6895daf4f87068e1ac6d448bf0a4bd6448fa0756aa7990fa0667067854b8a9"
const IDS := ["near02","far03"]
const GRIP_LIMIT := 2.0 # Existing source composition grip policy; no hit policy.
var valid := false
var error := ""
var raw: Dictionary = {}
var images: Dictionary = {}
var textures: Dictionary = {} # Strong ownership, including original unused layers.
var rows: Dictionary = {}
var loads := 0
var png_reads := 0
var prepare_calls := 0
var draw_calls := 0

func _init() -> void: _load_once()
func _fail(reason: String) -> bool: error=reason;return false
static func _number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))
static func _point(value: Variant,integral: bool=false) -> Vector2:
	if not value is Array or value.size()!=2:return Vector2.INF
	for item: Variant in value:
		if not _number(item) or (integral and float(item)!=floorf(float(item))):return Vector2.INF
	return Vector2(float(value[0]),float(value[1]))
static func _rect(value: Variant) -> Rect2:
	if not value is Array or value.size()!=4:return Rect2()
	for item: Variant in value:
		if not _number(item) or float(item)!=floorf(float(item)):return Rect2()
	return Rect2(float(value[0]),float(value[1]),float(value[2]),float(value[3]))
func _bounds(path: String,rect: Rect2) -> bool:
	return images.has(path) and rect.has_area() and rect.position==rect.position.round() and rect.size==rect.size.round() and Rect2(Vector2.ZERO,Vector2(images[path].get_size())).encloses(rect)
func _load_once() -> bool:
	loads+=1
	if loads!=1 or FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA:return _fail("fixture_hash_or_load")
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not parsed is Dictionary:return _fail("fixture_dictionary")
	raw=parsed
	if raw.get("schema")!="lv_point25_SE_two_anatomy_stills01" or raw.get("publication")!=false or raw.get("status")!="pending_native_two_sources_only":return _fail("fixture_identity")
	if _point(raw.get("canvas"),true)!=Vector2(64,96) or _point(raw.get("pivot"),true)!=Vector2(32,60) or _point(raw.get("registration_offset"),true)!=Vector2.ZERO:return _fail("fixed_registration")
	if not _number(raw.get("density")) or float(raw.density)!=56.0 or not _number(raw.get("height")) or float(raw.height)!=47.0:return _fail("fixed_density")
	if not raw.get("source_authority") is Dictionary or raw.source_authority.size()!=13:return _fail("thirteen_literal_PNGs")
	for path: Variant in raw.source_authority:
		if not path is String or not path.begins_with("res://") or ".." in path:return _fail("source_path")
		var authority: Variant=raw.source_authority[path]
		if not authority is Dictionary or authority.size()!=2 or not authority.get("sha256") is String or FileAccess.get_sha256(path)!=authority.sha256:return _fail("source_hash:"+str(path))
		var size: Vector2=_point(authority.get("size"),true)
		if not size.is_finite() or size.x<=0 or size.y<=0:return _fail("source_dimensions")
		var image:=Image.new()
		png_reads+=1
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK or Vector2(image.get_size())!=size:return _fail("source_PNG_size")
		image.convert(Image.FORMAT_RGBA8)
		images[path]=image;textures[path]=ImageTexture.create_from_image(image)
	if not raw.get("rows") is Array or raw.rows.size()!=2:return _fail("two_sources_only")
	for index: int in range(2):
		var item: Variant=raw.rows[index]
		if not item is Dictionary or item.get("id")!=IDS[index] or item.get("secondary_active")!=true:return _fail("source_id")
		if not item.get("author_rig") is String or FileAccess.get_sha256(item.author_rig)!=str(item.get("author_rig_sha256","")):return _fail("author_rig_hash")
		var primary: Vector2=_point(item.get("primary_hand"));var secondary: Vector2=_point(item.get("secondary_hand"))
		if not primary.is_finite() or not secondary.is_finite() or _point(item.get("tool_origin"))!=primary or not _number(item.get("rotation")) or float(item.rotation)!=2.1:return _fail("frozen_rig")
		if not item.get("layers") is Array or item.layers.size()!=2:return _fail("two_draw_layers")
		var layers: Array[Dictionary]=[]
		for layer_index: int in range(2):
			var layer: Variant=item.layers[layer_index]
			if not layer is Dictionary or not layer.get("path") is String or not _number(layer.get("depth")) or float(layer.depth)!=[0.0,20.0][layer_index]:return _fail("body_layer_types")
			var rectangle: Rect2=_rect(layer.get("rect"))
			if rectangle!=Rect2(0,0,64,96) or not _bounds(layer.path,rectangle):return _fail("body_bounds")
			layers.append({"path":str(layer.path),"rect":rectangle,"depth":int(layer.depth)})
		if not item.get("legs_path") is String or not _bounds(item.legs_path,Rect2(0,0,64,96)):return _fail("legs_source")
		var hands: Image=images[layers[1].path]
		for field: String in ["skin_primary","skin_secondary"]:
			var anchor: Vector2=_point(item.get(field),true)
			if not Rect2(0,0,64,96).has_point(anchor) or hands.get_pixelv(Vector2i(anchor)).a!=1.0:return _fail("real_skin_anchor")
		if not item.get("soles") is Array or item.soles.size()!=2:return _fail("two_supports")
		for value: Variant in item.soles:
			var sole: Vector2=_point(value,true)
			if not Rect2(0,0,64,96).has_point(sole) or images[item.legs_path].get_pixelv(Vector2i(sole)).a!=1.0:return _fail("support_source")
		var gear: Variant=item.get("equipment")
		if not gear is Dictionary or not gear.get("path") is String or _rect(gear.get("rect"))!=Rect2(80,0,40,56) or not _bounds(gear.path,Rect2(80,0,40,56)):return _fail("tool_source")
		if _point(gear.get("grip_primary"))!=Vector2(14,32) or _point(gear.get("grip_secondary"))!=Vector2(14,24) or _point(gear.get("working_edge"))!=Vector2(20,14) or not _number(gear.get("scale_height")) or float(gear.scale_height)!=56.0:return _fail("tool_rigid_geometry")
		if not gear.get("segments") is Array or gear.segments.size()!=2:return _fail("two_tool_segments")
		var segments: Array[Dictionary]=[]
		for segment_index: int in range(2):
			var segment: Variant=gear.segments[segment_index]
			if not segment is Dictionary or not _number(segment.get("depth_offset")) or float(segment.depth_offset)!=[0.0,-20.0][segment_index]:return _fail("tool_depth")
			var rectangle: Rect2=_rect(segment.get("rect"))
			if rectangle!=[Rect2(0,0,40,33),Rect2(0,33,40,23)][segment_index]:return _fail("tool_segment_bounds")
			segments.append({"rect":rectangle,"depth":10+int(segment.depth_offset)})
		rows[item.id]={"primary":primary,"secondary":secondary,"origin":primary,"rotation":2.1,"layers":layers,"legs_path":str(item.legs_path),"gear_path":str(gear.path),"segments":segments}
	valid=true
	return true
func prepare(id: String,feet: Vector2,height: float=47.0,mode: String="equipped") -> Dictionary:
	prepare_calls+=1
	if not valid:return {"valid":false,"reason_code":error}
	if not rows.has(id):return {"valid":false,"reason_code":"source_id"}
	if not feet.is_finite() or height!=47.0:return {"valid":false,"reason_code":"source47_only"}
	if mode not in ["equipped","legs"]:return {"valid":false,"reason_code":"diagnostic_mode"}
	var row: Dictionary=rows[id];var factor:=height/56.0
	var body_origin: Vector2=(feet-Vector2(32,60)*factor).round()
	var body_size: Vector2=(Vector2(64,96)*factor).round()
	var origin: Vector2=(feet+(Vector2(row.origin)-Vector2(32,60))*factor).round()
	var primary: Vector2=body_origin+Vector2(row.primary)*body_size/Vector2(64,96)
	var secondary: Vector2=body_origin+Vector2(row.secondary)*body_size/Vector2(64,96)
	var other_grip: Vector2=origin+(Vector2(14,24)-Vector2(14,32)).rotated(2.1)*factor
	var primary_error: float=primary.distance_to(origin);var secondary_error: float=secondary.distance_to(other_grip)
	if primary_error>GRIP_LIMIT or secondary_error>GRIP_LIMIT:return {"valid":false,"reason_code":"detached_grip"}
	var commands: Array[Dictionary]=[]
	if mode=="legs":commands.append({"kind":"body","path":row.legs_path,"source":Rect2(0,0,64,96),"destination":Rect2(body_origin,body_size),"depth":0})
	else:
		for layer: Dictionary in row.layers:commands.append({"kind":"body","path":layer.path,"source":layer.rect,"destination":Rect2(body_origin,body_size),"depth":layer.depth})
		for segment: Dictionary in row.segments:
			var local: Rect2=segment.rect
			commands.append({"kind":"equipment","path":row.gear_path,"source":Rect2(Vector2(80,0)+local.position,local.size),"destination":Rect2(local.position-Vector2(14,32),local.size),"origin":origin,"rotation":2.1,"factor":factor,"depth":segment.depth})
		commands.sort_custom(func(a: Dictionary,b: Dictionary):return int(a.depth)<int(b.depth))
	return {"valid":true,"reason_code":"","id":id,"mode":mode,"feet":feet,"height":height,"body_origin":body_origin,"body_size":body_size,"tool_origin":origin,"primary":primary,"secondary":secondary,"secondary_grip":other_grip,"primary_error":primary_error,"secondary_error":secondary_error,"working_edge_visual_only":origin+(Vector2(20,14)-Vector2(14,32)).rotated(2.1)*factor,"commands":commands,"contact_checked":false,"contact_expected":null,"publication":false}
func draw_pose(canvas: CanvasItem,pose: Dictionary,tint: Color=Color.WHITE) -> bool:
	if not is_instance_valid(canvas) or not valid or not pose.get("valid",false):return false
	if not is_finite(tint.r) or not is_finite(tint.g) or not is_finite(tint.b) or not is_finite(tint.a):return false
	if not pose.get("id") is String or not pose.get("feet") is Vector2 or not pose.get("mode") is String:return false
	# Reject a caller-mutated prepared command without loading or touching a target.
	if pose!=prepare(pose.id,pose.feet,47.0,pose.mode):return false
	for command: Dictionary in pose.commands:
		if not textures.has(command.path) or not _bounds(command.path,command.source):return false
	draw_calls+=1
	for command: Dictionary in pose.commands:
		if command.kind=="equipment":canvas.draw_set_transform(command.origin,command.rotation,Vector2.ONE*command.factor)
		else:canvas.draw_set_transform(Vector2.ZERO)
		canvas.draw_texture_rect_region(textures[command.path],command.destination,command.source,tint)
	canvas.draw_set_transform(Vector2.ZERO)
	return true
func snapshot() -> Dictionary:
	return {"valid":valid,"error":error,"loads":loads,"png_reads":png_reads,"strong_images":images.size(),"strong_textures":textures.size(),"prepare_calls":prepare_calls,"draw_calls":draw_calls,"source_ids":IDS,"contact_checked":false,"publication":false}
