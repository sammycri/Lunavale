extends RefCounted
## An authored directional rod profile, with one strong cache for cast and exit.
## Controllers supply the native session age and exit result; the source draws only.

const Renderer = preload("res://scripts/semantic_renderer.gd")
const ExitClock = preload("res://scripts/review/rod_east_exit_source03.gd")
const START_MS := [0, 50, 110, 190, 270, 350, 420, 480]
const DIRECTIONS := ["left", "up", "down_right", "down_left", "up_right", "up_left"]
const ACTIVE_IDS := ["K0", "K1", "K2", "K3", "K4", "K5", "K6", "K7", "C", "F", "L", "M", "N", "H", "B", "G"]
const ANCHORS := ["primary", "grip_secondary", "line_tip", "reel", "butt"]
const ROOT := "res://assets/art/action_v6/rod_directional01/"
const IDLE_ROOT := "res://assets/art/motion_v3/hero/idle/"
const ACTIVE_CANVAS := Vector2(96, 128)
const ACTIVE_PIVOT := Vector2(48, 92)
const IDLE_CANVAS := Vector2(64, 64)
const IDLE_PIVOT := Vector2(32, 60)
const SCALE_HEIGHT := 56.0

var valid := false
var error := "unconfigured"
var direction := ""
var textures: Dictionary = {}
var poses: Dictionary = {}
var paths: Dictionary = {}

func configure(profile_path: String, profile_sha256: String, view: String) -> bool:
	if valid:
		return false
	if not profile_path.begins_with(ROOT) or ".." in profile_path or view not in DIRECTIONS:
		return _fail("profile_scope")
	if profile_sha256.length() != 64 or FileAccess.get_sha256(profile_path) != profile_sha256:
		return _fail("profile_pin")
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(profile_path))
	if not raw is Dictionary or raw.get("schema") != "lv_rod_directional_source01" or raw.get("direction") != view:
		return _fail("profile_schema")
	if ExitClock.vector(raw.get("canvas")) != ACTIVE_CANVAS or ExitClock.vector(raw.get("pivot")) != ACTIVE_PIVOT:
		return _fail("active_registration")
	if ExitClock.vector(raw.get("idle_canvas")) != IDLE_CANVAS or ExitClock.vector(raw.get("idle_pivot")) != IDLE_PIVOT:
		return _fail("idle_registration")
	if raw.get("scale_height") != SCALE_HEIGHT or raw.get("target_height") != 47 or raw.get("tier") != 0:
		return _fail("density_scope")
	if not _matches_starts(raw.get("cast_start_ms")) or raw.get("release_ms") != 270 or raw.get("hold_key") != 7:
		return _fail("cast_clock")
	var idle_path := IDLE_ROOT + view + "/00.png"
	if raw.get("idle_path") != idle_path:
		return _fail("idle_authority")
	direction = view
	if not _load_textures(raw.get("source_hashes"), profile_path.get_base_dir() + "/", idle_path):
		return false
	if not _load_poses(raw.get("poses"), idle_path):
		return false
	if not _load_paths(raw.get("exit_paths")):
		return false
	valid = true
	error = ""
	return true

func _fail(reason: String) -> bool:
	valid = false
	error = reason
	direction = ""
	textures.clear()
	poses.clear()
	paths.clear()
	return false

func _matches_starts(value: Variant) -> bool:
	if not value is Array or value.size() != START_MS.size():
		return false
	for i: int in range(START_MS.size()):
		if value[i] != START_MS[i]:
			return false
	return true

func _load_textures(hashes: Variant, source_dir: String, idle_path: String) -> bool:
	if not hashes is Dictionary or hashes.is_empty() or hashes.size() > 96 or not hashes.has(idle_path):
		return _fail("source_count")
	for path: Variant in hashes:
		if not path is String or not path.ends_with(".png") or ".." in path:
			return _fail("texture_path")
		if path != idle_path and not path.begins_with(source_dir):
			return _fail("texture_scope")
		if not hashes[path] is String or FileAccess.get_sha256(path) != hashes[path]:
			return _fail("texture_pin")
		var texture_size := IDLE_CANVAS if path == idle_path else ACTIVE_CANVAS
		var image := ResourceLoader.load(path) as Texture2D
		if image == null or image.get_size() != texture_size:
			return _fail("texture_unavailable")
		textures[path] = image
	return true

func _load_poses(rows: Variant, idle_path: String) -> bool:
	if not rows is Dictionary or rows.size() != ACTIVE_IDS.size() + 1:
		return _fail("pose_count")
	var used: Dictionary = {}
	for id: String in ACTIVE_IDS + ["idle"]:
		var row: Variant = rows.get(id)
		var idle := id == "idle"
		var size := IDLE_CANVAS if idle else ACTIVE_CANVAS
		var pivot := IDLE_PIVOT if idle else ACTIVE_PIVOT
		var bounds := Rect2(Vector2.ZERO, size)
		if not row is Dictionary or row.get("id") != id or not row.get("layers") is Array:
			return _fail("pose_schema")
		if row.layers.size() != (1 if idle else 4):
			return _fail("body_count")
		for field: String in ANCHORS + ["secondary_hand"]:
			if not bounds.has_point(ExitClock.vector(row.get(field))):
				return _fail("pose_anchor")
		if not row.get("tool_visible") is bool or row.tool_visible == idle or not row.get("secondary_active") is bool:
			return _fail("pose_visibility")
		if not ExitClock.integer(row.get("tool_depth")) or int(row.tool_depth) not in [-10, 10]:
			return _fail("tool_depth")
		if not row.get("gear_path") is String or row.gear_path == idle_path or not textures.has(row.gear_path):
			return _fail("gear_texture")
		var layers: Array[Dictionary] = []
		var used_depths: Dictionary = {}
		for i: int in range(row.layers.size()):
			var layer: Variant = row.layers[i]
			if not layer is Dictionary or not layer.get("path") is String or not textures.has(layer.path):
				return _fail("body_layer")
			if not ExitClock.integer(layer.get("depth")):
				return _fail("body_depth_type")
			var depth := int(layer.depth)
			if (layer.path == idle_path) != idle or depth not in [-20, 0, 20, 30, 40] or used_depths.has(depth):
				return _fail("body_depth")
			used_depths[depth] = true
			layers.append({"path": layer.path, "rect": bounds, "depth": depth})
			used[layer.path] = true
		if not used_depths.has(0):
			return _fail("missing_body_base")
		used[row.gear_path] = true
		var dataset := "rod_directional01_" + direction + "_" + id
		var primary := ExitClock.vector(row.primary)
		var tip := ExitClock.vector(row.line_tip)
		var sample := {
			"valid": true, "dataset_id": dataset, "family": "rod", "direction": direction,
			"canvas": size, "pivot": pivot, "registration_offset": Vector2.ZERO,
			"scale_height": SCALE_HEIGHT, "contact_native": tip, "layers": layers,
			"sockets": {"primary_hand": primary, "secondary_hand": ExitClock.vector(row.secondary_hand), "secondary_active": row.secondary_active},
			"tool": {"origin": primary, "rotation": 0.0, "depth": int(row.tool_depth), "visible": row.tool_visible},
		}
		var gear := {
			"valid": true, "dataset_id": dataset, "path": row.gear_path,
			"rect": Rect2(Vector2.ZERO, ACTIVE_CANVAS), "scale_height": SCALE_HEIGHT,
			"grip_primary": primary, "grip_secondary": ExitClock.vector(row.grip_secondary), "working_edge": tip,
		}
		var anchors: Dictionary = {}
		for field: String in ANCHORS:
			anchors[field] = ExitClock.vector(row[field]) - primary
		anchors.support = anchors.grip_secondary
		poses[id] = {"sample": sample, "gear": gear, "anchors": anchors}
	if used.size() != textures.size():
		return _fail("unused_texture")
	return true

func _load_paths(rows: Variant) -> bool:
	if not rows is Array or rows.size() != ExitClock.IDS.size():
		return _fail("exit_path_count")
	for i: int in range(rows.size()):
		var row: Variant = rows[i]
		if not row is Dictionary or row.get("id") != ExitClock.IDS[i] or row.get("entry_key") != mini(i, 7):
			return _fail("exit_path_binding")
		if not row.get("caught") is bool or row.caught != (i == 8):
			return _fail("exit_result_binding")
		if not row.get("times_ms") is Array or not row.get("pose_ids") is Array or row.times_ms.size() != row.pose_ids.size() or row.times_ms.size() < 3:
			return _fail("exit_clock")
		var previous := -1
		for j: int in range(row.times_ms.size()):
			if not ExitClock.integer(row.times_ms[j]) or int(row.times_ms[j]) <= previous or not poses.has(row.pose_ids[j]):
				return _fail("exit_key")
			previous = int(row.times_ms[j])
		var duration := 120 if i == 0 else 280 if i == 2 else 240
		if row.times_ms[0] != 0 or row.get("duration_ms") != duration or previous != duration:
			return _fail("exit_duration")
		if row.pose_ids[0] != "K" + str(mini(i, 7)) or row.pose_ids.back() != "idle":
			return _fail("exit_bookends")
		paths[row.id] = row.duplicate(true)
	return true

func _key_for_time(times: Array, seconds: float) -> int:
	if not valid or not is_finite(seconds) or seconds < 0:
		return -1
	var key := 0
	for i: int in range(1, times.size()):
		if seconds < float(times[i]) / 1000.0:
			break
		key = i
	return key

func frame_for_elapsed(seconds: float) -> int:
	return _key_for_time(START_MS, seconds)

func prepare(seconds: float, feet: Vector2, height: float = 47.0) -> Dictionary:
	var key := frame_for_elapsed(seconds)
	if key < 0:
		return {"valid": false, "reason_code": "invalid_cast_time"}
	var pose := _prepare_pose("K" + str(key), feet, height)
	if pose.valid:
		pose.frame = key
		pose.elapsed_seconds = seconds
		pose.source_phase = clampf(seconds / 0.48, 0.0, 1.0)
		pose.source_stage = "hold_source" if key == 7 else "casting_source"
	return pose

func select_path(entry_key: Variant, caught: Variant = false) -> String:
	if not valid or not ExitClock.integer(entry_key) or not caught is bool:
		return ""
	var key := int(entry_key)
	if key < 0 or key > 7 or (caught and key != 7):
		return ""
	if key < 7:
		return "abortK" + str(key)
	return "catchK7" if caught else "lowerK7"

func key_for_elapsed(id: String, seconds: float) -> int:
	return _key_for_time(paths[id].times_ms, seconds) if paths.has(id) else -1

func prepare_path(id: String, seconds: float, feet: Vector2, height: float = 47.0) -> Dictionary:
	var key := key_for_elapsed(id, seconds)
	if key < 0:
		return {"valid": false, "reason_code": "invalid_exit_path_or_time"}
	var row: Dictionary = paths[id]
	var pose := _prepare_pose(row.pose_ids[key], feet, height)
	if pose.valid:
		pose.exit_path = id
		pose.exit_frame = key
		pose.exit_elapsed = seconds
		pose.exit_duration = float(row.duration_ms) / 1000.0
		pose.entry_key = int(row.entry_key)
		pose.caught_source_only = row.caught
	return pose

func _prepare_pose(id: String, feet: Vector2, height: float) -> Dictionary:
	var row: Dictionary = poses[id]
	var pose := Renderer.prepare(row.sample, row.gear, feet, height)
	if not pose.valid:
		return pose
	pose.pose_id = id
	pose.anchors_world = {}
	pose.tool_visible = row.sample.tool.visible
	pose.secondary_active = row.sample.sockets.secondary_active
	for command: Dictionary in pose.commands:
		if command.kind == "body" and command.depth == 0:
			pose.body_rect = command.destination
		if command.kind == "equipment":
			var transform := Transform2D(float(command.rotation), Vector2.ONE * float(command.factor), 0.0, Vector2(command.origin))
			pose.equipment_transform = transform
			for anchor: String in row.anchors:
				pose.anchors_world[anchor] = transform * Vector2(row.anchors[anchor])
			pose.line_tip = pose.anchors_world.line_tip
	return pose

func texture(path: String) -> Texture2D:
	return textures.get(path) as Texture2D

func draw_pose(canvas: CanvasItem, pose: Dictionary, tint: Color = Color.WHITE, diagnostic: bool = false) -> bool:
	if not valid or not pose.get("valid", false):
		return false
	var commands: Array[Dictionary] = []
	for command: Dictionary in pose.commands:
		if not diagnostic or command.kind == "equipment" or int(command.depth) in [30, 40]:
			commands.append(command)
	return Renderer.draw_commands(canvas, Renderer.resolve_commands(commands, Callable(self, "texture")), tint)

