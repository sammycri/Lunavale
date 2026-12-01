extends "res://scripts/review/rod_east_exit_source03.gd"
## Private south withdrawal source. Reuses the exit clock and layered draw contract.

const SouthCast = preload("res://scripts/review/rod_south_cast_hold01.gd")
const SOUTH_FIXTURE := "res://assets/art/action_v6/rod_south_cast_hold01/exit01/fixture01.json"
const SOUTH_FIXTURE_SHA := "cfbac00d51544326635cd67ee6bfc4423fd274dd5f27eb81a1f24f135050bfc1"
const SOUTH_IDLE := "res://assets/art/motion_v3/hero/idle/down/00.png"
const SOUTH_CANVAS := Vector2(96, 128)
const SOUTH_PIVOT := Vector2(48, 92)
const IDLE_CANVAS := Vector2(64, 64)
const IDLE_PIVOT := Vector2(32, 60)
const SOUTH_IDS := ["C", "F", "L", "M", "N", "H", "B", "G", "idle"]
const SOUTH_COUNT := 49

func _load_once() -> bool:
	loads += 1
	if loads != 1:
		return _fail("load_once")
	if FileAccess.get_sha256(SOUTH_FIXTURE) != SOUTH_FIXTURE_SHA:
		return _fail("south_exit_fixture_pin")
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOUTH_FIXTURE))
	if not raw is Dictionary or raw.get("schema") != "lv_rod_s_exit_source01":
		return _fail("south_exit_fixture_schema")
	if vector(raw.get("canvas")) != SOUTH_CANVAS or vector(raw.get("pivot")) != SOUTH_PIVOT or vector(raw.get("registration_offset")) != Vector2.ZERO:
		return _fail("south_exit_registration")
	if vector(raw.get("idle_canvas")) != IDLE_CANVAS or vector(raw.get("idle_pivot")) != IDLE_PIVOT or raw.get("idle_path") != SOUTH_IDLE:
		return _fail("south_exit_idle_registration")
	if raw.get("scale_height") != 56 or raw.get("target_height") != 47 or raw.get("tier") != 0 or raw.get("direction") != "down":
		return _fail("south_exit_density")
	if not raw.get("approved_cast_fixture") is Dictionary or raw.approved_cast_fixture.get("path") != SouthCast.FIXTURE or raw.approved_cast_fixture.get("sha256") != SouthCast.FIXTURE_SHA:
		return _fail("south_exit_cast_authority")
	# The inherited exit clock hands its first key to the selected cast reader.
	if SouthCast.START_MS != Cast.START_MS:
		return _fail("south_exit_cast_clock")
	cast = SouthCast.new()
	if not cast.configure():
		return _fail("south_cast:" + str(cast.error))
	if not _load_south_textures(raw.get("source_hashes")):
		return false
	if not _load_south_poses(raw.get("poses")):
		return false
	if not _load_south_paths(raw.get("paths")):
		return false
	valid = true
	error = ""
	return true

func _load_south_textures(hashes: Variant) -> bool:
	if not hashes is Dictionary or hashes.size() != SOUTH_COUNT:
		return _fail("south_exit_source_count")
	for path: String in cast.textures:
		textures[path] = cast.textures[path]
	for path: Variant in hashes:
		if not path is String or not path.ends_with(".png") or ".." in path:
			return _fail("south_exit_source_path")
		if path != SOUTH_IDLE and not path.begins_with("res://assets/art/action_v6/rod_south_cast_hold01/"):
			return _fail("south_exit_source_scope")
		if not hashes[path] is String or FileAccess.get_sha256(path) != hashes[path]:
			return _fail("south_exit_source_hash")
		if textures.has(path):
			continue
		var texture_size := IDLE_CANVAS if path == SOUTH_IDLE else SOUTH_CANVAS
		var tex := ResourceLoader.load(path) as Texture2D
		if tex == null or tex.get_size() != texture_size:
			return _fail("south_exit_source_texture")
		textures[path] = tex
		texture_loads += 1
	if textures.size() != SOUTH_COUNT:
		return _fail("south_exit_cache_union")
	return true

func _load_south_poses(rows: Variant) -> bool:
	if not rows is Dictionary or rows.size() != SOUTH_IDS.size():
		return _fail("south_exit_pose_count")
	var used: Dictionary = {}
	for path: String in cast.textures:
		used[path] = true
	for id: String in SOUTH_IDS:
		var row: Variant = rows.get(id)
		var idle := id == "idle"
		var canvas := IDLE_CANVAS if idle else SOUTH_CANVAS
		var pivot := IDLE_PIVOT if idle else SOUTH_PIVOT
		if not row is Dictionary or row.get("id") != id or not row.get("layers") is Array or row.layers.size() != (1 if idle else 4):
			return _fail("south_exit_pose_schema")
		for field: String in ["primary", "secondary_hand", "grip_secondary", "line_tip", "reel", "butt"]:
			if not Rect2(Vector2.ZERO, canvas).has_point(vector(row.get(field))):
				return _fail("south_exit_pose_anchor")
		if not row.get("tool_visible") is bool or row.tool_visible == idle or not row.get("secondary_active") is bool:
			return _fail("south_exit_visibility")
		if not integer(row.get("tool_depth")) or int(row.tool_depth) != (-10 if id in ["N", "idle"] else 10):
			return _fail("south_exit_tool_depth")
		if not row.get("gear_path") is String or row.gear_path == SOUTH_IDLE or not textures.has(row.gear_path):
			return _fail("south_exit_gear")
		var layers: Array[Dictionary] = []
		for i: int in range(row.layers.size()):
			var layer: Variant = row.layers[i]
			if not layer is Dictionary or not layer.get("path") is String or not textures.has(layer.path):
				return _fail("south_exit_body_layer")
			if layer.path == SOUTH_IDLE and not idle or idle and layer.path != SOUTH_IDLE:
				return _fail("south_exit_body_scope")
			var depth: int = [0, 20, 30, 40][i]
			if not integer(layer.get("depth")) or int(layer.depth) != depth:
				return _fail("south_exit_body_depth")
			layers.append({"path": str(layer.path), "rect": Rect2(Vector2.ZERO, canvas), "depth": depth})
			used[layer.path] = true
		used[row.gear_path] = true
		var dataset := "rod_S_exit01_" + id
		var primary := vector(row.primary)
		var tip := vector(row.line_tip)
		poses[id] = row.duplicate(true)
		samples[id] = {
			"valid": true, "dataset_id": dataset, "family": "rod", "direction": "down",
			"canvas": canvas, "pivot": pivot, "registration_offset": Vector2.ZERO,
			"scale_height": 56.0, "contact_native": tip, "layers": layers,
			"sockets": {"primary_hand": primary, "secondary_hand": vector(row.secondary_hand), "secondary_active": row.secondary_active},
			"tool": {"origin": primary, "rotation": 0.0, "depth": int(row.tool_depth), "visible": row.tool_visible},
		}
		gears[id] = {
			"valid": true, "dataset_id": dataset, "path": str(row.gear_path),
			"rect": Rect2(Vector2.ZERO, SOUTH_CANVAS), "scale_height": 56.0,
			"grip_primary": primary, "grip_secondary": vector(row.grip_secondary), "working_edge": tip,
		}
	if used.size() != textures.size():
		return _fail("south_exit_unused_texture")
	return true

func _load_south_paths(rows: Variant) -> bool:
	if not rows is Array or rows.size() != IDS.size():
		return _fail("south_exit_path_count")
	for index: int in range(IDS.size()):
		var row: Variant = rows[index]
		if not row is Dictionary or row.get("id") != IDS[index] or not integer(row.get("entry_key")) or int(row.entry_key) != mini(index, 7):
			return _fail("south_exit_path_binding")
		if not row.get("caught") is bool or row.caught != (index == 8):
			return _fail("south_exit_catch_binding")
		if not row.get("times_ms") is Array or not row.get("pose_ids") is Array or row.times_ms.size() != row.pose_ids.size() or row.times_ms.size() < 3:
			return _fail("south_exit_path_clock")
		var previous := -1
		for i: int in range(row.times_ms.size()):
			if not integer(row.times_ms[i]) or int(row.times_ms[i]) <= previous:
				return _fail("south_exit_key_order")
			previous = int(row.times_ms[i])
			if i > 0 and not poses.has(row.pose_ids[i]):
				return _fail("south_exit_unknown_pose")
		var duration: int = 120 if index == 0 else 280 if index == 2 else 240
		if row.times_ms[0] != 0 or row.get("duration_ms") != duration or previous != duration:
			return _fail("south_exit_duration")
		if row.pose_ids[0] != "K" + str(int(row.entry_key)) or row.pose_ids.back() != "idle":
			return _fail("south_exit_bookends")
		paths[row.id] = row.duplicate(true)
	return true

