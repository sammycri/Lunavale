extends RefCounted
## Private SE source pilot. It has no target, capture or controller authority.
const Render = preload("res://scripts/semantic_renderer.gd")
const Actions = preload("res://scripts/action_definitions.gd")
const FIXTURE = "res://assets/art/action_v6/net_se_vertical01/private01/fixture01.json"
const FIXTURE_SHA = "facda890eec8d06bbfd28734d4f35d788c460eda3f9c34cc175c0c3beabc91a6"
const STARTS = [0, 16, 40, 75, 105, 132, 160, 190, 224, 268, 310]
const VIEWS = ["down_right"]
const CONTACT_INDEX = 6
const HEIGHT = 47.0
const DURATION = 0.32
const CONTACT = 0.16

var valid := false
var error := ""
var textures: Dictionary = {}
var images: Dictionary = {}
var samples: Array[Dictionary] = []
var gear: Array[Dictionary] = []
var authority: Dictionary = {}
var idle := ""
var png_reads := 0

func _init() -> void:
	valid = _load()

func _fail(reason: String) -> bool:
	error = reason
	return false

static func _vec(value: Array) -> Vector2:
	return Vector2(value[0], value[1])

static func _rect(value: Array) -> Rect2:
	return Rect2(value[0], value[1], value[2], value[3])

func _load() -> bool:
	if FileAccess.get_sha256(FIXTURE) != FIXTURE_SHA: return _fail("fixture_hash")
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not raw is Dictionary or raw.get("schema") != "lv_net_SE_vertical_source01": return _fail("fixture_schema")
	if raw.direction != "down_right" or raw.family != "net" or raw.equipment_id != "net" or raw.art_tier != 0:
		return _fail("fixed_scope")
	var action: Dictionary = Actions.definition("net")
	if action.duration != DURATION or action.contact_time != CONTACT or action.lock_duration != .36 or action.energy_cost != 3 or action.energy_when != "contact_on_success":
		return _fail("native_action_clock")
	authority = raw.source_authority
	if authority.size() != 11 or raw.rows.size() != STARTS.size(): return _fail("finite_sources")
	for path: String in authority:
		var declared: Dictionary = authority[path]
		if FileAccess.get_sha256(path) != declared.sha256: return _fail("source_hash:" + path)
		var image := Image.new()
		png_reads += 1
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK or image.get_size() != Vector2i(_vec(declared.size)):
			return _fail("source_decode:" + path)
		images[path] = image
		textures[path] = ImageTexture.create_from_image(image)
	var pivot := _vec(raw.pivot)
	for index: int in range(STARTS.size()):
		var row: Dictionary = raw.rows[index]
		var active := index > 0 and index < STARTS.size() - 1
		if row.start_ms != STARTS[index] or row.visible != active or row.body_layers.size() != (9 if active else 1):
			return _fail("key_scope")
		var layers: Array[Dictionary] = []
		for layer: Dictionary in row.body_layers:
			var region := _rect(layer.rect)
			var source: Image = images.get(layer.path)
			if source == null or region.size != Vector2(64, 64) or not Rect2(Vector2.ZERO, Vector2(source.get_size())).encloses(region):
				return _fail("body_rect")
			layers.append({"path": str(layer.path), "rect": region, "depth": int(layer.depth)})
		var gear_rect := _rect(row.gear_rect)
		var gear_source: Image = images.get(row.gear_path)
		if gear_source == null or gear_rect.size != Vector2(96, 80) or not Rect2(Vector2.ZERO, Vector2(gear_source.get_size())).encloses(gear_rect):
			return _fail("gear_rect")
		if not active:
			var canonical: String = layers[0].path
			if idle.is_empty(): idle = canonical
			if idle != canonical or layers[0].rect != Rect2(0, 0, 64, 64): return _fail("idle_reference")
		var hand := _vec(row.hand)
		var grip := _vec(row.grip)
		var mouth := _vec(row.mouth)
		var native_mouth := _vec(row.actor_mouth)
		if hand + mouth - grip != native_mouth: return _fail("authored_mouth_registration")
		var id := "hero_net_se_vertical01"
		samples.append({
			"valid": true, "dataset_id": id, "family": "net", "direction": "down_right",
			"canvas": _vec(raw.canvas), "pivot": pivot, "registration_offset": _vec(raw.registration_offset),
			"scale_height": float(raw.scale_height), "contact_native": native_mouth, "layers": layers,
			"sockets": {"primary_hand": hand, "secondary_hand": _vec(row.counter_hand), "secondary_active": false},
			"tool": {"origin": hand, "rotation": 0.0, "depth": int(row.gear_depth), "visible": active},
		})
		gear.append({"valid": true, "dataset_id": id, "path": str(row.gear_path), "rect": gear_rect,
			"scale_height": float(raw.scale_height), "grip_primary": grip, "grip_secondary": grip, "working_edge": mouth})
	return true

static func index_for_elapsed(elapsed: float) -> int:
	if not is_finite(elapsed): return -1
	var index := 0
	for key: int in range(STARTS.size()):
		if elapsed >= float(STARTS[key]) / 1000.0: index = key
	return index

func prepare_key(direction: String, index: int, feet: Vector2, height: float = HEIGHT) -> Dictionary:
	if not valid or direction not in VIEWS or index < 0 or index >= STARTS.size() or height != HEIGHT:
		return {"valid": false, "reason_code": error if not valid else "outside_private_source_scope"}
	var pose := Render.prepare(samples[index], gear[index], feet, height)
	if pose.valid: pose.frame = index
	return pose

func prepare(direction: String, elapsed: float, feet: Vector2, height: float = HEIGHT) -> Dictionary:
	return prepare_key(direction, index_for_elapsed(elapsed), feet, height)

func draw_pose(canvas: CanvasItem, pose: Dictionary, tint: Color = Color.WHITE) -> bool:
	if not is_instance_valid(canvas) or not valid or not pose.get("valid", false): return false
	return Render.draw_commands(canvas, Render.resolve_commands(pose.commands, _texture), tint)

func _texture(path: String) -> Texture2D:
	return textures.get(path) as Texture2D
