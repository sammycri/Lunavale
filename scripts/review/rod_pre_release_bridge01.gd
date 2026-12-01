extends RefCounted
## One authored bridge and its exact withdrawal entry. Existing source readers
## keep authority for every other pose, the rigid draw and the stored texture.

const Renderer = preload("res://scripts/semantic_renderer.gd")
const Geometry = preload("res://scripts/review/rod_east_exit_source03.gd")
const START_MS := [0, 50, 110, 190, 270, 350, 420, 480]
const BRIDGE_START := 0.23
const RELEASE := 0.27
const BRIDGE_ENTRY := 8
const BRIDGE_EXIT := "abortK3Release"
const CANVAS := Vector2(96, 128)
const PIVOT := Vector2(48, 92)
const ROOT := "res://assets/art/action_v6/rod_directional01/release_bridge01/"
const ANCHORS := ["primary", "grip_secondary", "line_tip", "reel", "butt"]

var valid := false
var error := "unconfigured"
var direction := ""
var textures: Dictionary = {}
var paths: Dictionary = {}
var _cast: RefCounted
var _exit: RefCounted
var _sample: Dictionary = {}
var _gear: Dictionary = {}
var _relative_anchors: Dictionary = {}
var _exit_reference_times: Dictionary = {}

func configure(cast: RefCounted, exit: RefCounted, view: String, profile_path: String, sha: String) -> bool:
	if valid:
		return false
	if cast == null or exit == null or not profile_path.begins_with(ROOT) or ".." in profile_path or FileAccess.get_sha256(profile_path) != sha:
		return _fail("bridge_source_binding")
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(profile_path))
	if not raw is Dictionary or raw.get("schema") != "lv_rod_pre_release_bridge01" or raw.get("direction") != view:
		return _fail("bridge_schema")
	if not raw.get("base_profile") is String or not raw.get("base_profile_sha256") is String or FileAccess.get_sha256(raw.base_profile) != raw.base_profile_sha256:
		return _fail("bridge_base_pin")
	if raw.get("pose_time_ms") != 230 or raw.get("release_ms") != 270 or raw.get("hold_ms") != 480:
		return _fail("bridge_clock")
	_cast = cast
	_exit = exit
	direction = view
	textures = exit.textures.duplicate()
	paths = exit.paths.duplicate()
	if not _load_layers(raw.get("source_hashes"), profile_path.get_base_dir() + "/"):
		return false
	if not _load_pose(raw.get("pose"), raw.source_hashes):
		return false
	if not _load_withdrawal(raw.get("withdrawal")):
		return false
	valid = true
	error = ""
	return true

func _fail(reason: String) -> bool:
	error = reason
	valid = false
	textures.clear()
	paths.clear()
	_cast = null
	_exit = null
	return false

func _load_layers(hashes: Variant, directory: String) -> bool:
	if not hashes is Dictionary or hashes.size() != 5:
		return _fail("bridge_texture_count")
	for path: Variant in hashes:
		if not path is String or not path.ends_with(".png") or ".." in path or not hashes[path] is String or FileAccess.get_sha256(path) != hashes[path]:
			return _fail("bridge_texture_pin")
		if textures.has(path):
			continue
		if not path.begins_with(directory):
			return _fail("bridge_texture_scope")
		var tex := ResourceLoader.load(path) as Texture2D
		if tex == null or tex.get_size() != CANVAS:
			return _fail("bridge_texture")
		textures[path] = tex
	return true

func _load_pose(row: Variant, hashes: Dictionary) -> bool:
	if not row is Dictionary or row.get("id") != "K3a" or not row.get("layers") is Array or row.layers.size() != 4:
		return _fail("bridge_pose_schema")
	if row.get("tool_visible") != true or row.get("secondary_active") != true or row.get("tool_depth") != 10:
		return _fail("bridge_pose_depth")
	var bounds := Rect2(Vector2.ZERO, CANVAS)
	for field: String in ANCHORS + ["secondary_hand"]:
		if not bounds.has_point(Geometry.vector(row.get(field))):
			return _fail("bridge_anchor")
	var layers: Array[Dictionary] = []
	var used: Dictionary = {}
	for i: int in range(4):
		var layer: Variant = row.layers[i]
		var depth: int = [0, 20, 30, 40][i]
		if not layer is Dictionary or not layer.get("path") is String or not hashes.has(layer.path) or layer.get("depth") != depth:
			return _fail("bridge_body_layer")
		layers.append({"path": layer.path, "rect": bounds, "depth": depth})
		used[layer.path] = true
	if not row.get("gear_path") is String or not hashes.has(row.gear_path):
		return _fail("bridge_gear")
	used[row.gear_path] = true
	if used.size() != hashes.size():
		return _fail("bridge_unreferenced_texture")
	var dataset := "rod_bridge01_" + direction
	var primary := Geometry.vector(row.primary)
	var tip := Geometry.vector(row.line_tip)
	_sample = {
		"valid": true, "dataset_id": dataset, "family": "rod", "direction": direction,
		"canvas": CANVAS, "pivot": PIVOT, "scale_height": 56.0, "contact_native": tip, "layers": layers,
		"sockets": {"primary_hand": primary, "secondary_hand": Geometry.vector(row.secondary_hand), "secondary_active": true},
		"tool": {"origin": primary, "rotation": 0.0, "depth": 10, "visible": true},
	}
	_gear = {
		"valid": true, "dataset_id": dataset, "path": row.gear_path, "rect": bounds,
		"scale_height": 56.0, "grip_primary": primary,
		"grip_secondary": Geometry.vector(row.grip_secondary), "working_edge": tip,
	}
	for field: String in ANCHORS:
		_relative_anchors[field] = Geometry.vector(row[field]) - primary
	_relative_anchors.support = _relative_anchors.grip_secondary
	return true

func _load_withdrawal(row: Variant) -> bool:
	if not row is Dictionary or row.get("id") != BRIDGE_EXIT or row.get("entry_key") != 3 or row.get("visual_entry_key") != BRIDGE_ENTRY or row.get("caught") != false:
		return _fail("bridge_exit_binding")
	if row.get("duration_ms") != 240 or not row.get("times_ms") is Array or not row.get("pose_ids") is Array:
		return _fail("bridge_exit_clock")
	var expected := [0, 65, 150, 240]
	if row.times_ms.size() != expected.size() or row.pose_ids != ["K3a", "M", "N", "idle"]:
		return _fail("bridge_exit_keys")
	for i: int in range(expected.size()):
		if row.times_ms[i] != expected[i]:
			return _fail("bridge_exit_key_time")
	var reference: Dictionary = _exit.paths.get("lowerK7", {})
	for id: String in ["M", "N", "idle"]:
		var index: int = reference.get("pose_ids", []).find(id)
		if index < 0:
			return _fail("bridge_exit_reference")
		_exit_reference_times[id] = float(reference.times_ms[index]) / 1000.0
	paths[BRIDGE_EXIT] = row.duplicate(true)
	return true

func frame_for_elapsed(seconds: float) -> int:
	if not valid or not is_finite(seconds) or seconds < 0.0:
		return -1
	# Keep the existing integer exit protocol. Index 8 denotes the extra visual
	# entry between K3 and K4, not an additional native fishing state.
	if seconds >= BRIDGE_START and seconds < RELEASE:
		return BRIDGE_ENTRY
	return _cast.frame_for_elapsed(seconds)

func prepare(seconds: float, feet: Vector2, height: float = 47.0) -> Dictionary:
	var key := frame_for_elapsed(seconds)
	if key < 0:
		return {"valid": false, "reason_code": "invalid_bridge_time"}
	if key != BRIDGE_ENTRY:
		return _cast.prepare(seconds, feet, height)
	var pose := _prepare_bridge(feet, height)
	if pose.valid:
		pose.frame = BRIDGE_ENTRY
		pose.elapsed_seconds = seconds
		pose.source_stage = "casting_source"
		pose.source_phase = seconds / 0.48
	return pose

func _prepare_bridge(feet: Vector2, height: float) -> Dictionary:
	var pose := Renderer.prepare(_sample, _gear, feet, height)
	if not pose.valid:
		return pose
	pose.pose_id = "K3a"
	pose.secondary_active = true
	pose.tool_visible = true
	pose.anchors_world = {}
	for command: Dictionary in pose.commands:
		if command.kind == "body" and command.depth == 0:
			pose.body_rect = command.destination
		if command.kind == "equipment":
			var transform := Transform2D(float(command.rotation), Vector2.ONE * float(command.factor), 0.0, Vector2(command.origin))
			pose.equipment_transform = transform
			for anchor: String in _relative_anchors:
				pose.anchors_world[anchor] = transform * Vector2(_relative_anchors[anchor])
			pose.line_tip = pose.anchors_world.line_tip
	return pose

func select_path(entry_key: Variant, caught: Variant = false) -> String:
	if not valid:
		return ""
	if Geometry.integer(entry_key) and int(entry_key) == BRIDGE_ENTRY:
		return BRIDGE_EXIT if caught is bool and not caught else ""
	return _exit.select_path(entry_key, caught)

func key_for_elapsed(id: String, seconds: float) -> int:
	if not valid or not is_finite(seconds) or seconds < 0.0:
		return -1
	if id != BRIDGE_EXIT:
		return _exit.key_for_elapsed(id, seconds)
	var times: Array = paths[BRIDGE_EXIT].times_ms
	var key := 0
	for i: int in range(1, times.size()):
		if seconds < float(times[i]) / 1000.0:
			break
		key = i
	return key

func prepare_path(id: String, seconds: float, feet: Vector2, height: float = 47.0) -> Dictionary:
	if not valid:
		return {"valid": false, "reason_code": "bridge_not_configured"}
	if id != BRIDGE_EXIT:
		return _exit.prepare_path(id, seconds, feet, height)
	var key := key_for_elapsed(id, seconds)
	if key < 0:
		return {"valid": false, "reason_code": "invalid_bridge_exit_time"}
	var row: Dictionary = paths[id]
	var pose_id: String = row.pose_ids[key]
	var pose: Dictionary = _prepare_bridge(feet, height) if key == 0 else _exit.prepare_path("lowerK7", _exit_reference_times[pose_id], feet, height)
	if pose.get("valid", false):
		pose.exit_path = id
		pose.exit_frame = key
		pose.pose_id = pose_id
		pose.exit_elapsed = seconds
		pose.exit_duration = float(row.duration_ms) / 1000.0
		pose.entry_key = BRIDGE_ENTRY
		pose.caught_source_only = false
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

