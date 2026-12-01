extends RefCounted
## Two immutable E/starter stills only. No timeline, target, Game, cost or hit binding.
const Render = preload("res://scripts/semantic_renderer.gd")
const FIXTURE := "res://assets/art/action_v6/sword_east_stills01/rig_stills03/fixture_pending02.json"
var valid := false
var error := ""
var raw: Dictionary = {}
var textures: Dictionary = {}
var images: Dictionary = {}
var samples: Array[Dictionary] = []
var gears: Array[Dictionary] = []
var loads := 0

func _init() -> void:
	_load_once()

func _fail(reason: String) -> bool:
	error = reason
	return false

func _v(raw_value: Array) -> Vector2:
	return Vector2(float(raw_value[0]),float(raw_value[1]))

func _rect(raw_value: Array) -> Rect2:
	return Rect2(float(raw_value[0]),float(raw_value[1]),float(raw_value[2]),float(raw_value[3]))

static func _finite_number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))

static func _fixed_pair(value: Variant,expected: Vector2) -> bool:
	if not value is Array or value.size() != 2: return false
	for component: Variant in value:
		if not _finite_number(component): return false
		if float(component) != floor(float(component)): return false
	return Vector2(float(value[0]),float(value[1])) == expected

static func _fixed_registration(data: Dictionary) -> bool:
	if not _fixed_pair(data.get("canvas"),Vector2(64,64)): return false
	if not _fixed_pair(data.get("pivot"),Vector2(32,60)): return false
	if not _fixed_pair(data.get("registration_offset"),Vector2.ZERO): return false
	return _finite_number(data.get("scale_height")) and float(data.scale_height) == 56.0

func _load_once() -> bool:
	loads += 1
	if loads != 1: return _fail("load_once")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not parsed is Dictionary: return _fail("fixture_dictionary")
	raw = parsed
	if raw.get("schema") != "lv_sword_E_two_stills01" or raw.get("status") != "pending_native_and_independent_review": return _fail("fixture_schema")
	if not _fixed_registration(raw): return _fail("fixed_registration")
	if not raw.get("source_authority") is Dictionary or raw.source_authority.is_empty(): return _fail("source_authority_missing")
	for path: String in raw.source_authority:
		var declared: Dictionary = raw.source_authority[path]
		if FileAccess.get_sha256(path) != str(declared.sha256): return _fail("source_hash:"+path)
		var image := Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK: return _fail("source_png:"+path)
		if image.get_size() != Vector2i(int(declared.size[0]),int(declared.size[1])): return _fail("source_size:"+path)
		images[path] = image
		textures[path] = ImageTexture.create_from_image(image)
	if not raw.get("rows") is Array or raw.rows.size() != 2: return _fail("two_stills_only")
	for index: int in range(2):
		var row: Dictionary = raw.rows[index]
		if int(row.key_index) != index+1 or row.secondary_active != false or row.tool_origin != row.hand: return _fail("pose_identity")
		var layers: Array[Dictionary] = []
		for layer: Dictionary in row.body_layers:
			if not textures.has(str(layer.path)): return _fail("body_authority")
			var rect := _rect(layer.rect)
			if rect.size != Vector2(64,64) or not Rect2(Vector2.ZERO,images[layer.path].get_size()).encloses(rect): return _fail("body_rect")
			layers.append({"path":str(layer.path),"rect":rect,"depth":int(layer.depth)})
		var hand := _v(row.hand)
		var tip: Vector2 = hand + _v(row.gear_tip) - _v(row.gear_grip)
		var sample: Dictionary = {"valid":true,"dataset_id":"hero_sword_E_stills01","family":"sword","direction":"right","canvas":Vector2(64,64),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"scale_height":56.0,"contact_native":tip,"layers":layers,"sockets":{"primary_hand":hand,"secondary_hand":hand,"secondary_active":false},"tool":{"origin":hand,"rotation":0.0,"depth":10,"visible":true}}
		var segments: Array[Dictionary] = []
		for segment: Dictionary in row.gear_segments: segments.append({"rect":_rect(segment.rect),"depth_offset":int(segment.depth)-10})
		var gear: Dictionary = {"valid":true,"dataset_id":"hero_sword_E_stills01","scale_height":56.0,"path":str(row.gear_path),"rect":Rect2(0,0,40,40),"grip_primary":_v(row.gear_grip),"grip_secondary":_v(row.gear_grip),"working_edge":_v(row.gear_tip),"segments":segments}
		if not textures.has(gear.path): return _fail("gear_authority")
		var blade_pixel := Vector2i(int(row.gear_tip[0]),int(row.gear_tip[1]))
		if images[gear.path].get_pixelv(blade_pixel).a != 1.0: return _fail("blade_marker_must_be_opaque")
		var blade_color: Color = images[gear.path].get_pixelv(blade_pixel)
		if blade_color not in [Color8(62,82,98),Color8(113,136,150),Color8(194,210,215),Color8(240,245,238)]: return _fail("blade_marker_must_be_real_steel")
		var grip_pixel := Vector2i(int(row.gear_grip[0]),int(row.gear_grip[1]))
		if images[gear.path].get_pixelv(grip_pixel).a != 1.0: return _fail("grip_must_be_opaque")
		var prepared: Dictionary = Render.prepare(sample,gear,Vector2(120.25,220.375),47)
		if not prepared.valid: return _fail("prepare:"+str(prepared.reason_code))
		samples.append(sample)
		gears.append(gear)
	valid = true
	return true

func prepare(index: int,feet: Vector2,height: float=47.0) -> Dictionary:
	if not valid: return {"valid":false,"reason_code":error}
	if index < 0 or index >= 2: return {"valid":false,"reason_code":"still_index"}
	return Render.prepare(samples[index],gears[index],feet,height)

func draw_pose(canvas: CanvasItem,prepared: Dictionary,color: Color=Color.WHITE) -> bool:
	if not is_instance_valid(canvas) or not valid or not prepared.get("valid",false): return false
	var commands: Array[Dictionary] = []
	for raw_command: Dictionary in prepared.commands:
		if not textures.has(str(raw_command.path)): return false
		var command: Dictionary = raw_command.duplicate()
		command.texture = textures[str(command.path)]
		commands.append(command)
	return Render.draw_commands(canvas,commands,color)
