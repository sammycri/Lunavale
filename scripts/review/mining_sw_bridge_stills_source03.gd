extends RefCounted
## Two SW source stills only. No timeline, targets, Main, native event or cost override.
const Render = preload("res://scripts/semantic_renderer.gd")
const Ground = preload("res://scripts/review/authored_sw_bridge_stills_pose01.gd")
const FIXTURE := "res://assets/art/action_v6/mining_southwest_bridge_stills01/rig_stills_bag03/fixture_pending03.json"
const LEGACY := "res://assets/art/action_v6/mining_southwest_cycle01/fixture_pending01.json"
var valid := false
var error := ""
var raw: Dictionary = {}
var textures: Dictionary = {}
var images: Dictionary = {}
var samples: Array[Dictionary] = []
var gears: Array[Dictionary] = []
var loads := 0
var contract: Dictionary = {}
func _init() -> void: _load_once()
func _fail(reason: String) -> bool: error=reason;return false
static func _number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))
static func _pair(value: Variant,expected: Vector2) -> bool:
	if not value is Array or value.size()!=2: return false
	for component: Variant in value:
		if not _number(component) or float(component)!=floor(float(component)): return false
	return Vector2(float(value[0]),float(value[1]))==expected
func _v(value: Array) -> Vector2: return Vector2(float(value[0]),float(value[1]))
func _rect(value: Array) -> Rect2: return Rect2(float(value[0]),float(value[1]),float(value[2]),float(value[3]))
func _names(value: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for key: Variant in value:
		if not (key is String or key is StringName):_fail("non_text_adapter_key");return {}
		var name: String=str(key)
		if result.has(name):_fail("ambiguous_adapter_key");return {}
		result[name]=value[key]
	return result
func _decode_sample(value: Dictionary) -> Dictionary:
	var sample: Dictionary=value.duplicate(true)
	for key: String in ["canvas","pivot","registration_offset","contact_native"]:sample[key]=_v(value[key])
	sample.scale_height=float(value.scale_height)
	var layers: Array[Dictionary]=[]
	for layer: Dictionary in value.layers:layers.append({"path":str(layer.path),"rect":_rect(layer.rect),"depth":int(layer.depth)})
	sample.layers=layers
	sample.sockets={"primary_hand":_v(value.sockets.primary_hand),"secondary_hand":_v(value.sockets.secondary_hand),"secondary_active":bool(value.sockets.secondary_active)}
	sample.tool={"origin":_v(value.tool.origin),"rotation":float(value.tool.rotation),"depth":int(value.tool.depth),"visible":bool(value.tool.visible)}
	return _names(sample)
func _decode_gear(value: Dictionary) -> Dictionary:
	var gear: Dictionary=value.duplicate(true)
	gear.scale_height=float(value.scale_height);gear.rect=_rect(value.rect)
	for key: String in ["grip_primary","grip_secondary","working_edge"]:gear[key]=_v(value[key])
	var segments: Array[Dictionary]=[]
	for segment: Dictionary in value.segments:segments.append({"rect":_rect(segment.rect),"depth_offset":int(segment.depth_offset)})
	gear.segments=segments
	return _names(gear)
func _load_once() -> bool:
	loads+=1
	if loads!=1:return _fail("load_once")
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not parsed is Dictionary:return _fail("fixture_dictionary")
	raw=parsed
	if raw.get("schema")!="lv_SW_two_bridge_stills01" or raw.get("publication")!=false:return _fail("fixture_schema")
	var camera: Variant=raw.get("camera")
	if not camera is Dictionary:return _fail("camera_dictionary")
	if not _pair(camera.get("canvas"),Vector2(64,96)) or not _pair(camera.get("pivot"),Vector2(32,60)) or not _pair(camera.get("registration_offset"),Vector2.ZERO):return _fail("fixed_registration")
	if not _number(camera.get("scale_height")) or float(camera.scale_height)!=56.0:return _fail("fixed_density")
	if not raw.get("source_authority") is Dictionary or raw.source_authority.is_empty():return _fail("source_authority")
	for path: String in raw.source_authority:
		var declared: Dictionary=raw.source_authority[path]
		if FileAccess.get_sha256(path)!=str(declared.sha256):return _fail("source_hash:"+path)
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return _fail("source_PNG:"+path)
		if not _pair(declared.size,Vector2(image.get_size())):return _fail("source_size:"+path)
		images[path]=image;textures[path]=ImageTexture.create_from_image(image)
	var legacy: Variant=JSON.parse_string(FileAccess.get_file_as_string(LEGACY))
	if not legacy is Dictionary or legacy["keys"][2]!=raw.contact_K2_literal:return _fail("K2_not_literal")
	if float(raw.native_clock_metadata_only.duration_ms)!=475 or float(raw.native_clock_metadata_only.contact_ms)!=190:return _fail("native_clock_metadata")
	if not raw.get("rows") is Array or raw.rows.size()!=2:return _fail("two_stills_only")
	contract=_names({"schema":"authored_SW_two_bridge_stills_review1","review_id":"SW_two_bridge_stills01","family":"pickaxe","direction":"down_left","dataset_id":"BL011_SW_ground_contact03","canvas":Vector2(64,96),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"contact_native":Vector2(10.937244815719861,81.06275518428014),"height":47.0,"feet_policy":"fixed","equipment_policy":"rigid","publication":false,"stills":["sw-early60-source01","sw-recover330-source01"]})
	for index: int in range(2):
		var row: Dictionary=raw.rows[index]
		if float(row.proposed_ms)!=(60.0 if index==0 else 330.0):return _fail("stills_identity")
		var sample: Dictionary=_decode_sample(row.sample)
		sample["still_id"]=str(row.id)
		sample=_names(sample)
		var gear: Dictionary=_decode_gear(row.equipment)
		for layer: Dictionary in sample.layers:
			if not images.has(layer.path) or not Rect2(Vector2.ZERO,Vector2(images[layer.path].get_size())).encloses(layer.rect):return _fail("body_source_bounds")
		if not images.has(gear.path) or not Rect2(Vector2.ZERO,Vector2(images[gear.path].get_size())).encloses(gear.rect):return _fail("gear_source_bounds")
		var palms: Dictionary=sample.layers[1]
		for name: String in ["primary_hand","secondary_hand"]:
			var pixel: Vector2i=Vector2i(sample.sockets[name])
			if images[palms.path].get_pixelv(pixel).a!=1.0:return _fail("palms_not_real")
		var grip: Vector2i=Vector2i(gear.rect.position+gear.grip_primary)
		if images[gear.path].get_pixelv(grip).a!=1.0:return _fail("hilt_not_real")
		var pose: Dictionary=Ground.prepare(sample,gear,Vector2(120.25,220.375),contract,raw.source_authority,47)
		if not pose.get("valid",false):return _fail("prepare:"+str(pose.get("reason_code")))
		samples.append(sample);gears.append(gear)
	valid=true;return true
func prepare(index: int,feet: Vector2,height: float=47.0) -> Dictionary:
	if not valid:return {"valid":false,"reason_code":error}
	if index<0 or index>=2:return {"valid":false,"reason_code":"still_index"}
	return Ground.prepare(samples[index],gears[index],feet,contract,raw.source_authority,height)
func draw_pose(canvas: CanvasItem,prepared: Dictionary,color: Color=Color.WHITE) -> bool:
	if not is_instance_valid(canvas) or not valid or not prepared.get("valid",false):return false
	var commands: Array[Dictionary]=[]
	for raw_command: Dictionary in prepared.commands:
		if not textures.has(str(raw_command.path)):return false
		var command: Dictionary=raw_command.duplicate();command.texture=textures[str(command.path)];commands.append(command)
	return Render.draw_commands(canvas,commands,color)
