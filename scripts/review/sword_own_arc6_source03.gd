extends RefCounted
## Private source reader for the five unchanged sword views and the revised North view. Geometry here is visual.
const Render = preload("res://scripts/semantic_renderer.gd")
const Actions = preload("res://scripts/action_definitions.gd")
const FIXTURE = "res://assets/art/action_v6/sword_own_arc6_source01/fixture03.json"
const FIXTURE_SHA = "344850960421d6ad3f64e353fafbf7f5265694057b36afa97bbc00dd341938fa"
const DIRECTIONS = ["left", "down_right", "down_left", "up", "up_right", "up_left"]
const TIERS = ["starter", "copper", "iron", "lunar"]
const START_MS = [0, 16, 40, 80, 120, 160, 215, 280, 330]
const GEAR_KEYS = ["draw", "raised", "impact", "brake", "recover"]
const BODY_SIZE := Vector2(64, 64)
const GEAR_SIZE := Vector2(40, 40)
const PIVOT := Vector2(32, 60)
const DENSITY := 56.0
const DURATION := 0.34
const CONTACT := 0.12
const TEXTURE_COUNT := 310

var valid := false
var error := ""
var loads := 0
var textures: Dictionary = {}
var profiles: Dictionary = {}

func _init() -> void:
	_load_once()

static func _number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value))

static func _integer(value: Variant) -> bool:
	return _number(value) and float(value) == floorf(float(value))

static func _point(value: Variant) -> Vector2:
	if value is Array and value.size() == 2 and _number(value[0]) and _number(value[1]):
		return Vector2(value[0], value[1])
	return Vector2.INF

func _fail(reason: String) -> bool:
	error = reason
	textures.clear()
	profiles.clear()
	return false

func texture(path: String) -> Texture2D:
	return textures.get(path) as Texture2D

func _load_once() -> bool:
	loads += 1
	if loads != 1 or FileAccess.get_sha256(FIXTURE) != FIXTURE_SHA:
		return _fail("fixture_pin_or_once")
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not raw is Dictionary or raw.get("schema") != "lv_sword_own_arc6_source03":
		return _fail("fixture_schema")
	if raw.normal_publication or _point(raw.body_canvas) != BODY_SIZE or _point(raw.gear_canvas) != GEAR_SIZE or _point(raw.pivot) != PIVOT or raw.scale_height != DENSITY or raw.target_height != 47:
		return _fail("registration")
	if raw.duration_ms != 340 or raw.contact_ms != 120 or Actions.duration("sword") != DURATION or Actions.contact_time("sword") != CONTACT or raw.starts_ms.size() != START_MS.size():
		return _fail("native_clock")
	for index: int in range(START_MS.size()):
		if raw.starts_ms[index] != START_MS[index]:
			return _fail("clock_key")
	if raw.tiers != TIERS or raw.gear_frames != GEAR_KEYS or raw.views.size() != DIRECTIONS.size() or raw.source_hashes.size() != TEXTURE_COUNT or raw.source_sizes.size() != TEXTURE_COUNT:
		return _fail("finite_catalog")
	for path: String in raw.source_hashes:
		var size: Vector2 = _point(raw.source_sizes.get(path))
		if ".." in path or not path.ends_with(".png") or not (path.begins_with("res://assets/art/action_v6/sword_own_arc6_source01/native02/") or path.begins_with("res://assets/art/action_v6/sword_own_arc6_source01/native03/") or path.begins_with("res://assets/art/motion_v3/hero/idle/")) or size not in [BODY_SIZE, GEAR_SIZE]:
			return _fail("source_path")
		if FileAccess.get_sha256(path) != raw.source_hashes[path]:
			return _fail("source_hash:" + path)
		var image: Texture2D = ResourceLoader.load(path) as Texture2D
		if image == null or image.get_size() != size:
			return _fail("source_texture:" + path)
		textures[path] = image
	var used: Dictionary = {}
	for direction: String in DIRECTIONS:
		var view: Dictionary = raw.views[direction]
		var registration: Vector2 = Vector2(0, 2) if direction == "up" else Vector2.ZERO
		var canonical := "res://assets/art/motion_v3/hero/idle/%s/00.png" % direction
		if _point(view.registration_offset) != registration or view.canonical != canonical or view.rows.size() != START_MS.size():
			return _fail("direction_registration:" + direction)
		var keys: Array[Dictionary] = []
		var pose_gears: Array = GEAR_KEYS
		var body_layers := 6
		if direction == "up":
			pose_gears = ["draw", "raised", "impact", "follow", "brake", "recover"]
			body_layers = 7
			if view.gear_frames != pose_gears:
				return _fail("north_projections")
		for index: int in range(START_MS.size()):
			var row: Dictionary = view.rows[index]
			var visible := index not in [0, 8]
			if row.index != index or row.reference_ms != START_MS[index] or row.tool_visible != visible or row.layers.size() != (body_layers if visible else 1) or row.projection not in pose_gears:
				return _fail("pose_scope:" + direction)
			var layers: Array[Dictionary] = []
			var seen_depths: Dictionary = {}
			for layer: Dictionary in row.layers:
				var path: String = layer.path
				var depth: int = int(layer.depth)
				if not _integer(layer.depth) or not textures.has(path) or textures[path].get_size() != BODY_SIZE or seen_depths.has(depth):
					return _fail("layer:" + direction)
				if not visible and (path != canonical or depth != 0):
					return _fail("idle_not_literal:" + direction)
				layers.append({"path": path, "rect": Rect2(Vector2.ZERO, BODY_SIZE), "depth": depth})
				seen_depths[depth] = true
				used[path] = true
			var primary: Vector2 = _point(row.primary_hand)
			var free_hand: Vector2 = _point(row.free_hand)
			var geometry: Dictionary = view.geometry[row.projection]
			var grip: Vector2 = _point(geometry.grip)
			var tip: Vector2 = _point(geometry.tip)
			var depth: int = int(geometry.tool_depth)
			var body_rect := Rect2(Vector2.ZERO, BODY_SIZE)
			var gear_rect := Rect2(Vector2.ZERO, GEAR_SIZE)
			if not body_rect.has_point(primary) or not body_rect.has_point(free_hand) or not gear_rect.has_point(grip) or not gear_rect.has_point(tip) or seen_depths.has(depth):
				return _fail("socket:" + direction)
			var dataset := "sword_own_arc6_%s_%d" % [direction, index]
			var gear: Array[Dictionary] = []
			for tier: String in TIERS:
				var path: String = view.equipment_paths[tier][row.projection]
				if not textures.has(path) or textures[path].get_size() != GEAR_SIZE:
					return _fail("equipment:" + direction)
				used[path] = true
				gear.append({
					"valid": true, "dataset_id": dataset, "path": path, "rect": gear_rect,
					"scale_height": DENSITY, "grip_primary": grip, "grip_secondary": grip, "working_edge": tip,
				})
			keys.append({
				"name": row.id,
				"body": {
					"valid": true, "dataset_id": dataset, "family": "sword", "direction": direction,
					"canvas": BODY_SIZE, "pivot": PIVOT, "registration_offset": registration, "scale_height": DENSITY,
					"contact_native": primary + tip - grip, "layers": layers,
					"sockets": {"primary_hand": primary, "secondary_hand": free_hand, "secondary_active": false},
					"tool": {"origin": primary, "rotation": 0.0, "depth": depth, "visible": visible},
				},
				"gear": gear,
			})
		profiles[direction] = keys
	if used.size() != textures.size():
		return _fail("finite_used_cache")
	valid = true
	return true

static func key_for_elapsed(elapsed: float) -> int:
	if not is_finite(elapsed):
		return -1
	var index := 0
	for key: int in range(START_MS.size()):
		if elapsed >= float(START_MS[key]) / 1000.0:
			index = key
	return index

func prepare_key(direction: String, key: Variant, feet: Vector2, tier: Variant, height: float = 47.0) -> Dictionary:
	if not valid or not profiles.has(direction) or not _integer(key) or int(key) < 0 or int(key) >= START_MS.size() or not _integer(tier) or int(tier) < 0 or int(tier) >= TIERS.size():
		return {"valid": false, "reason_code": "sword_source_selector"}
	var row: Dictionary = profiles[direction][int(key)]
	var result: Dictionary = Render.prepare(row.body, row.gear[int(tier)], feet, height)
	if result.valid:
		result.frame = int(key)
		result.key = row.name
		result.reference_ms = START_MS[int(key)]
		result.direction = direction
	return result

func prepare(direction: String, elapsed: float, feet: Vector2, tier: Variant, height: float = 47.0) -> Dictionary:
	return prepare_key(direction, key_for_elapsed(elapsed), feet, tier, height)

func draw_pose(canvas: CanvasItem, pose: Dictionary, tint: Color = Color.WHITE) -> bool:
	if not pose.get("valid", false):
		return false
	return Render.draw_commands(canvas, Render.resolve_commands(pose.commands, Callable(self, "texture")), tint)

