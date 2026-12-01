extends RefCounted
## Eight-view private net reader. Each source lot remains separately signed.
const Render = preload("res://scripts/semantic_renderer.gd")
const Actions = preload("res://scripts/action_definitions.gd")
const Southeast = preload("res://scripts/review/net_se_vertical_source02.gd")
const PACKS = [
	{"path": "res://assets/art/action_v6/net_e_s_vertical01/private01/fixture01.json", "sha": "220947687c391fc22cf21043de0994f7130881ac791529f7548c61675b802b1a", "schema": "lv_net_E_S_vertical_source01", "directions": ["right", "down"]},
	{"path": "res://assets/art/action_v6/net_se_vertical02/private01/fixture01.json", "sha": "99caddc2ceaa025174fc0f896347f7bf33fd1b744e1283f5bae9bcb04531de8c", "schema": "lv_net_SE_diagonal_axis_full_source01", "directions": ["down_right"]},
	{"path": "res://assets/art/action_v6/net_w_sw_vertical01/private01/fixture01.json", "sha": "d95f9824487b194cbbc4d537af6dfd9130b4703b2e54afbef3dc8393a7b19014", "schema": "lv_net_W_SW_vertical_source01", "directions": ["left", "down_left"]},
	{"path": "res://assets/art/action_v6/net_rear_vertical01/private01/fixture01.json", "sha": "7952837fdc5ad5247c0dc6d7f03cea296c6b301a7d409eae485ccf507cb00dca", "schema": "lv_net_N_NE_NW_vertical_source01", "directions": ["up", "up_right", "up_left"]}
]
const VIEWS = ["right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right"]
const STARTS = Southeast.RETIMED_STARTS
const HEIGHT := 47.0
const BODY_SIZE := Vector2(64, 64)
const GEAR_SIZE := Vector2(96, 96)
const PIVOT := Vector2(32, 60)

var valid := false
var error := ""
var textures: Dictionary = {}
var images: Dictionary = {}
var samples: Dictionary = {}
var gear: Dictionary = {}
var idle: Dictionary = {}
var png_reads := 0

func _init() -> void:
	valid = _load_all()

func _fail(reason: String) -> bool:
	error = reason
	return false

static func _vector(data: Array) -> Vector2:
	return Vector2(data[0], data[1])

static func _rect(data: Array) -> Rect2:
	return Rect2(data[0], data[1], data[2], data[3])

func _load_all() -> bool:
	var action: Dictionary = Actions.definition("net")
	if action.duration != .32 or action.contact_time != .16 or action.lock_duration != .36 or action.energy_cost != 3:
		return _fail("native_clock")
	for pack: Dictionary in PACKS:
		if not _load_pack(pack): return false
	return true

func _load_pack(pack: Dictionary) -> bool:
	if FileAccess.get_sha256(pack.path) != pack.sha: return _fail("fixture_hash:" + str(pack.path))
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(pack.path))
	if not raw is Dictionary or raw.get("schema") != pack.schema: return _fail("fixture_schema")
	var directions: Array = pack.directions
	if raw.direction_count != directions.size() or raw.family != "net" or raw.equipment_id != "net" or raw.art_tier != 0:
		return _fail("private_scope")
	if _vector(raw.canvas) != BODY_SIZE or _vector(raw.pivot) != PIVOT or _vector(raw.registration_offset) != Vector2.ZERO or raw.scale_height != 56:
		return _fail("literal_registration")
	if raw.source_authority.size() != 11 * directions.size() or raw.views.size() != directions.size():
		return _fail("finite_sources")
	if not _load_authority(raw.source_authority): return false
	for direction: String in directions:
		if not raw.views.has(direction): return _fail("missing_view:" + direction)
		if not _load_view(direction, raw.views[direction]): return false
	return true

func _load_authority(authority: Dictionary) -> bool:
	for path: String in authority:
		if images.has(path): return _fail("duplicate_source")
		var declared: Dictionary = authority[path]
		if FileAccess.get_sha256(path) != declared.sha256: return _fail("source_hash:" + path)
		var image := Image.new()
		png_reads += 1
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK or image.get_size() != Vector2i(_vector(declared.size)):
			return _fail("source_decode:" + path)
		images[path] = image
		textures[path] = ImageTexture.create_from_image(image)
	return true

func _load_view(direction: String, clip: Dictionary) -> bool:
	if clip.rows.size() != STARTS.size() or not images.has(clip.idle): return _fail("view_scope:" + direction)
	var register := _vector(clip.get("registration_offset", [0, 0]))
	if register != (Vector2(0, 2) if direction == "up" else Vector2.ZERO):
		return _fail("view_registration:" + direction)
	var view_samples: Array[Dictionary] = []
	var view_gear: Array[Dictionary] = []
	idle[direction] = str(clip.idle)
	for index: int in range(STARTS.size()):
		var row: Dictionary = clip.rows[index]
		var active := index > 0 and index < STARTS.size() - 1
		if row.start_ms != STARTS[index] or row.visible != active or row.body_layers.size() != (9 if active else 1):
			return _fail("key_scope")
		var layers: Array[Dictionary] = []
		for layer: Dictionary in row.body_layers:
			var region := _rect(layer.rect)
			if not _encloses(str(layer.path), region, BODY_SIZE): return _fail("body_rect")
			layers.append({"path": str(layer.path), "rect": region, "depth": int(layer.depth)})
		if not active and (layers[0].path != clip.idle or layers[0].rect != Rect2(Vector2.ZERO, BODY_SIZE)):
			return _fail("canonical_idle")
		var gear_rect := _rect(row.gear_rect)
		if not _encloses(str(row.gear_path), gear_rect, GEAR_SIZE): return _fail("gear_rect")
		var hand := _vector(row.hand)
		var grip := _vector(row.grip)
		var mouth := _vector(row.mouth)
		var native_mouth := _vector(row.actor_mouth)
		if hand + mouth - grip != native_mouth: return _fail("mouth_registration")
		var id := "hero_net_vertical01_" + direction
		view_samples.append({
			"valid": true, "dataset_id": id, "family": "net", "direction": direction,
			"canvas": BODY_SIZE, "pivot": PIVOT, "registration_offset": register, "scale_height": 56.0,
			"contact_native": native_mouth, "layers": layers,
			"sockets": {"primary_hand": hand, "secondary_hand": _vector(row.counter_hand), "secondary_active": false},
			"tool": {"origin": hand, "rotation": 0.0, "depth": int(row.gear_depth), "visible": active},
		})
		view_gear.append({"valid": true, "dataset_id": id, "path": str(row.gear_path), "rect": gear_rect,
			"scale_height": 56.0, "grip_primary": grip, "grip_secondary": grip, "working_edge": mouth})
	samples[direction] = view_samples
	gear[direction] = view_gear
	return true

func _encloses(path: String, rect: Rect2, size: Vector2) -> bool:
	var source: Image = images.get(path)
	return source != null and rect.size == size and Rect2(Vector2.ZERO, Vector2(source.get_size())).encloses(rect)

func prepare_key(direction: String, index: int, feet: Vector2, height: float = HEIGHT) -> Dictionary:
	if not valid or direction not in VIEWS or index < 0 or index >= STARTS.size() or height != HEIGHT:
		return {"valid": false, "reason_code": error if not valid else "outside_private_scope"}
	var pose := Render.prepare(samples[direction][index], gear[direction][index], feet, height)
	if pose.valid: pose.frame = index
	return pose

func prepare(direction: String, elapsed: float, feet: Vector2, height: float = HEIGHT) -> Dictionary:
	return prepare_key(direction, Southeast.retimed_index(elapsed), feet, height)

func draw_pose(canvas: CanvasItem, pose: Dictionary, tint: Color = Color.WHITE) -> bool:
	if not is_instance_valid(canvas) or not valid or not pose.get("valid", false): return false
	return Render.draw_commands(canvas, Render.resolve_commands(pose.commands, _texture), tint)

func _texture(path: String) -> Texture2D:
	return textures.get(path) as Texture2D

func idle_texture(direction: String) -> Texture2D:
	return _texture(str(idle.get(direction, "")))
