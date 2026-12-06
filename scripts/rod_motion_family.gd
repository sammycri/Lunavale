class_name RodMotionFamily
extends RefCounted
const ToolResidency = preload("res://scripts/tool_sheet_residency.gd")
var _signatures: Dictionary = {}

## Production candidate. The eight-view family is selected atomically by a
## publication pointer; this reader has no gameplay or review dependency.

const Renderer = preload("res://scripts/semantic_renderer.gd")
const TextureBackend = preload("res://scripts/body_action_family.gd")
const Value = preload("res://scripts/rigid_action_family.gd")
const ROOT := "res://assets/art/rod_actions_v1/"
const PUBLICATION := ROOT + "publication.json"
const STARTS := [0, 50, 110, 190, 270, 350, 420, 480]
const ANCHORS := ["primary", "grip_secondary", "line_tip", "reel", "butt"]
const DIRECTIONS := Renderer.DIRECTIONS

var error := "unconfigured"
var _views: Dictionary = {}
var _textures: Dictionary = {}

static func load_selected(resolver: Callable) -> Dictionary:
	if not FileAccess.file_exists(PUBLICATION):
		return {"selected": false, "success": true, "reason": "not_selected", "family": null}
	var pointer: Variant = JSON.parse_string(FileAccess.get_file_as_string(PUBLICATION))
	if not pointer is Dictionary or pointer.get("schema") != "lv_rod_motion_publication01" or pointer.get("review_status") != "approved":
		return {"selected": true, "success": false, "reason": "rod_publication_pointer", "family": null}
	return load_profile(str(pointer.get("path", "")), str(pointer.get("sha256", "")), resolver)

static func load_profile(path: String, sha: String, resolver: Callable) -> Dictionary:
	if not path.begins_with(ROOT) or not path.ends_with(".json") or ".." in path or not Value.digest(sha) or FileAccess.get_sha256(path) != sha:
		return {"selected": true, "success": false, "reason": "rod_profile_pin", "family": null}
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	var family := RodMotionFamily.new()
	if not family.configure(raw, resolver):
		return {"selected": true, "success": false, "reason": family.error, "family": null}
	return {"selected": true, "success": true, "reason": "", "family": family}

func configure(raw: Variant, resolver: Callable) -> bool:
	if not raw is Dictionary or raw.get("schema") != "lv_rod_motion_family01" or raw.get("actor") != "hero" or raw.get("action") != "rod" or raw.get("visual_tier") != 0:
		return _fail("rod_profile_schema")
	if raw.get("release_ms") != 270 or raw.get("hold_ms") != 480:
		return _fail("rod_profile_clock")
	if not raw.get("directions") is Dictionary or raw.directions.size() != DIRECTIONS.size():
		return _fail("rod_profile_directions")
	_views.clear()
	_textures.clear()
	if not _load_textures(raw.get("source_hashes"), raw.get("source_sizes"), resolver):
		return false
	for view: String in DIRECTIONS:
		var decoded := _decode_view(view, raw.directions.get(view))
		if decoded.is_empty():
			return _fail("rod_profile_view:" + view)
		_views[view] = decoded
	_signatures = raw.source_hashes.duplicate()
	error = ""
	return true

func _fail(reason: String) -> bool:
	error = reason
	_views.clear()
	_textures.clear()
	return false

func _load_textures(hashes: Variant, sizes: Variant, resolver: Callable) -> bool:
	if not hashes is Dictionary or not sizes is Dictionary or hashes.size() != 16 or sizes.size() != 16:
		return _fail("rod_texture_count")
	for path: Variant in hashes:
		if not path is String or not hashes[path] is String:
			return _fail("rod_texture_descriptor")
		var size := TextureBackend.vector(sizes.get(path))
		var loaded: Dictionary = TextureBackend.texture_result(path, hashes[path], size, resolver)
		if not loaded.success:
			return _fail("rod_texture:" + loaded.reason_code + ":" + path)
		_textures[path] = loaded.texture
	return true

func _decode_view(view: String, raw: Variant) -> Dictionary:
	if not raw is Dictionary or not raw.get("poses") is Dictionary or not raw.get("withdrawals") is Dictionary or not raw.get("cast_keys") is Array:
		return {}
	var canvas := Vector2(64, 64) if view == "right" else Vector2(96, 128)
	var pivot := Vector2(32, 60) if view == "right" else Vector2(48, 92)
	if TextureBackend.vector(raw.get("canvas")) != canvas or TextureBackend.vector(raw.get("pivot")) != pivot:
		return {}
	var idle := "res://assets/art/motion_v3/hero/idle/" + view + "/00.png"
	var atlas: Variant = raw.get("atlas", ROOT + view + ".png")
	if not atlas is String or not atlas.begins_with(ROOT) or not atlas.ends_with("/" + view + ".png") or not _textures.has(atlas):
		return {}
	if raw.get("idle") != idle or not _textures.has(idle):
		return {}
	var idle_pose: Variant = raw.poses.get("idle")
	if not idle_pose is Dictionary or not idle_pose.get("layers") is Array or idle_pose.layers.size() != 1:
		return {}
	var idle_layer: Variant = idle_pose.layers[0]
	if not idle_layer is Dictionary or idle_layer.get("path") != idle or idle_layer.get("depth") != 0 or TextureBackend.rectangle(idle_layer.get("rect")) != Rect2(0, 0, 64, 64):
		return {}
	var cast: Array = []
	for i: int in range(STARTS.size()):
		cast.append([STARTS[i], "K" + str(i)])
	if view != "right":
		cast.insert(4, [230, "K3a"])
	if raw.cast_keys.size() != cast.size():
		return {}
	for i: int in range(cast.size()):
		var key: Variant = raw.cast_keys[i]
		if not key is Array or key.size() != 2 or key[0] != cast[i][0] or key[1] != cast[i][1]:
			return {}
	var decoded := {"cast": cast, "poses": {}, "paths": {}, "idle": idle}
	for id: Variant in raw.poses:
		if not id is String:
			return {}
		if id == "idle":
			continue
		var pose := _decode_pose(view, id, raw.poses[id], canvas, pivot, atlas)
		if pose.is_empty():
			return {}
		decoded.poses[id] = pose
	var paths: Array = []
	for i: int in range(7):
		paths.append(["abortK" + str(i), "K" + str(i), 120 if i == 0 else 280 if i == 2 else 240])
	paths.append(["lowerK7", "K7", 240])
	paths.append(["catchK7", "K7", 240])
	if view != "right":
		paths.append(["abortK3Release", "K3a", 240])
	if raw.withdrawals.size() != paths.size():
		return {}
	var used: Dictionary = {}
	for key: Array in cast:
		if not decoded.poses.has(key[1]):
			return {}
		used[key[1]] = true
	for contract: Array in paths:
		var path := _decode_withdrawal(raw.withdrawals.get(contract[0]), contract, decoded.poses)
		if path.is_empty():
			return {}
		for id: String in path.ids:
			if id != "idle":
				used[id] = true
		decoded.paths[contract[0]] = path
	if used.size() != decoded.poses.size():
		return {}
	var envelope := Rect2()
	for key: Array in cast:
		var pose := _prepare_active(decoded.poses[key[1]], Vector2.ZERO, 47.0)
		if not pose.get("valid", false):
			return {}
		envelope = envelope.merge(pose.body_rect) if envelope.has_area() else pose.body_rect
		for anchor: Vector2 in pose.anchors_world.values():
			envelope = envelope.merge(Rect2(anchor - Vector2(4, 4), Vector2(8, 8)))
	decoded.bounds = envelope.grow(1)
	return decoded

func _decode_withdrawal(row: Variant, contract: Array, poses: Dictionary) -> Dictionary:
	if not row is Dictionary or not row.get("times_ms") is Array or not row.get("pose_ids") is Array:
		return {}
	var times: Array = row.times_ms
	var ids: Array = row.pose_ids
	if times.size() < 3 or times.size() != ids.size() or times[0] != 0 or times.back() != contract[2] or ids[0] != contract[1] or ids.back() != "idle":
		return {}
	var previous: int = -1
	for i: int in range(times.size()):
		if not Value.integer(times[i]) or int(times[i]) <= previous:
			return {}
		if not ids[i] is String or (i < times.size() - 1 and not poses.has(ids[i])):
			return {}
		previous = int(times[i])
	return {"times": times.duplicate(), "ids": ids.duplicate(), "duration": float(times.back()) / 1000.0}

func _region(layer: Variant, atlas: String, canvas: Vector2) -> Rect2:
	if not layer is Dictionary or layer.get("path") != atlas or not Value.rect(layer.get("rect")):
		return Rect2()
	var area := Value.rectangle(layer.rect)
	if area.size != canvas or not Rect2(Vector2.ZERO, _textures[atlas].get_size()).encloses(area):
		return Rect2()
	return area

func _decode_pose(view: String, id: String, row: Variant, canvas: Vector2, pivot: Vector2, atlas: String) -> Dictionary:
	if not row is Dictionary or not row.get("anchors") is Dictionary or not row.get("layers") is Array or not row.get("secondary_active") is bool:
		return {}
	if row.layers.is_empty() or row.layers.size() > 4:
		return {}
	var layers: Array[Dictionary] = []
	var depths: Dictionary = {}
	for layer: Variant in row.layers:
		var area := _region(layer, atlas, canvas)
		if not area.has_area() or not Value.integer(layer.get("depth")):
			return {}
		var depth := int(layer.depth)
		if depth not in [-20, 0, 20, 30, 40] or depths.has(depth):
			return {}
		depths[depth] = true
		layers.append({"path": atlas, "rect": area, "depth": depth})
	var gear_area := _region(row.get("gear"), atlas, canvas)
	if not depths.has(0) or not gear_area.has_area() or not Value.integer(row.gear.get("depth")) or int(row.gear.depth) not in [-10, 10]:
		return {}
	var points: Dictionary = {}
	for field: String in ANCHORS + ["secondary_hand"]:
		var value := TextureBackend.vector(row.anchors.get(field))
		if not Rect2(Vector2.ZERO, canvas).has_point(value):
			return {}
		points[field] = value
	var dataset := "rod_" + view + "_" + id
	var primary: Vector2 = points.primary
	return {
		"sample": {
			"valid": true, "family": "rod", "direction": view, "dataset_id": dataset,
			"canvas": canvas, "pivot": pivot, "registration_offset": Vector2.ZERO, "scale_height": 56.0,
			"contact_native": points.line_tip, "layers": layers,
			"sockets": {"primary_hand": primary, "secondary_hand": points.secondary_hand, "secondary_active": row.secondary_active},
			"tool": {"origin": primary, "rotation": 0.0, "depth": int(row.gear.depth), "visible": true},
		},
		"gear": {
			"valid": true, "dataset_id": dataset, "path": atlas, "rect": gear_area,
			"scale_height": 56.0, "grip_primary": primary, "grip_secondary": points.grip_secondary, "working_edge": points.line_tip,
		},
		"anchors": points,
	}

func _prepare_active(row: Dictionary, feet: Vector2, height: float) -> Dictionary:
	var pose := Renderer.prepare(row.sample, row.gear, feet, height)
	if not pose.valid:
		return pose
	var points: Dictionary = row.anchors
	pose.anchors_world = {}
	for command: Dictionary in pose.commands:
		if command.kind == "body" and int(command.depth) == 0:
			pose.body_rect = command.destination
		if command.kind == "equipment":
			for name: String in ANCHORS:
				pose.anchors_world[name] = Vector2(command.origin) + (Vector2(points[name]) - Vector2(points.primary)) * float(command.factor)
			pose.line_tip = pose.anchors_world.line_tip
	return pose

func cast_key(view: String, seconds: float) -> String:
	if not _views.has(view) or not is_finite(seconds) or seconds < 0.0:
		return ""
	var id := "K0"
	for key: Array in _views[view].cast:
		if seconds < float(key[0]) / 1000.0:
			break
		id = key[1]
	return id

func cast_pose(view: String, seconds: float, feet: Vector2, height: float = 47.0) -> Dictionary:
	var id := cast_key(view, seconds)
	return _pose(view, id, feet, height)

static func withdrawal_id(key: String, caught: bool) -> String:
	if caught:
		return "catchK7" if key == "K7" else ""
	if key == "K7":
		return "lowerK7"
	if key == "K3a":
		return "abortK3Release"
	return "abort" + key if key in ["K0", "K1", "K2", "K3", "K4", "K5", "K6"] else ""

func withdrawal_duration(view: String, id: String) -> float:
	var data: Dictionary = _views.get(view, {})
	return float(data.get("paths", {}).get(id, {}).get("duration", 0.0))

func withdrawal_pose(view: String, id: String, seconds: float, feet: Vector2, height: float = 47.0) -> Dictionary:
	if not _views.has(view) or not _views[view].paths.has(id) or not is_finite(seconds) or seconds < 0.0:
		return {"valid": false}
	var path: Dictionary = _views[view].paths[id]
	var key: int = 0
	for index: int in range(1, path.times.size()):
		if seconds < float(path.times[index]) / 1000.0:
			break
		key = index
	return _pose(view, path.ids[key], feet, height)

func _pose(view: String, id: String, feet: Vector2, height: float) -> Dictionary:
	if id.is_empty() or not feet.is_finite() or not is_finite(height) or height <= 0.0:
		return {"valid": false}
	var data: Dictionary = _views[view]
	if id == "idle":
		var factor := height / 56.0
		var destination := Rect2((feet - Vector2(32, 60) * factor).round(), (Vector2(64, 64) * factor).round())
		return {"valid": true, "pose_id": id, "commands": [{"kind": "body", "path": data.idle, "source": Rect2(0, 0, 64, 64), "destination": destination, "depth": 0}]}
	var pose := _prepare_active(data.poses[id], feet, height)
	pose.pose_id = id
	return pose

func scene_bounds(view: String, feet: Vector2, target: Vector2) -> Rect2:
	if not _views.has(view) or not feet.is_finite() or not target.is_finite():
		return Rect2()
	var envelope: Rect2 = _views[view].bounds
	var bounds := Rect2(envelope.position + feet, envelope.size).merge(Rect2(target - Vector2(20, 20), Vector2(40, 40)))
	var release := cast_pose(view, 0.27, feet)
	if not release.get("valid", false):
		return Rect2()
	var tip: Vector2 = release.line_tip
	for index: int in range(33):
		var progress := float(index) / 32.0
		bounds = bounds.expand(tip.lerp(target, progress) + Vector2(0, -sin(progress * PI) * 52))
	return bounds.grow(2)

func archive_diagonal_sheets(cache: Dictionary) -> int:
	var by_view := {}
	for view: String in _views:
		# _decode_pose validates that every gear and body layer of a
		# view comes from this one sheet. Idle belongs to locomotion.
		var sheet: String = _views[view].poses.K0.gear.path
		by_view[view] = {sheet: true}
	return ToolResidency.archive(_textures, by_view, _signatures, cache)

func texture(path: String) -> Texture2D:
	return ToolResidency.fetch(_textures, path)


func draw_pose(canvas: CanvasItem, pose: Dictionary, tint: Color) -> bool:
	return pose.get("valid", false) and Renderer.draw_commands(canvas, Renderer.resolve_commands(pose.commands, Callable(self, "texture")), tint)

func texture_count() -> int:
	return _textures.size()

