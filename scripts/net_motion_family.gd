class_name NetMotionFamily
extends RefCounted
const ToolResidency = preload("res://scripts/tool_sheet_residency.gd")
var _signatures: Dictionary = {}

## Inactive production support for the signed eight-view net.
## Rendering and capture share authored registration. The controller owns input,
## the live insect snapshot, energy and the single native transaction.

const Render = preload("res://scripts/semantic_renderer.gd")
const TextureBackend = preload("res://scripts/body_action_family.gd")
const Actions = preload("res://scripts/action_definitions.gd")
const Catalog = preload("res://scripts/item_catalog.gd")
const ROOT := "res://assets/art/net_actions_v1/"
const PUBLICATION := ROOT + "publication.json"
const DIRECTIONS := Render.DIRECTIONS
const STARTS := [0, 16, 40, 65, 99, 132, 160, 190, 224, 268, 310]
const CONTACT_KEY := 6
const BODY_SIZE := Vector2(64, 64)
const GEAR_SIZE := Vector2(96, 96)
const PIVOT := Vector2(32, 60)
const BODY_HEIGHT := 47.0
const DENSITY := 56.0
const SCALE := BODY_HEIGHT / DENSITY
const INSECT_RADIUS := 3.0
const DOMAIN_LIMIT := 4096.0
const SOURCE_COUNT := 88

var error := "unconfigured"
var _views: Dictionary = {}
var _textures: Dictionary = {}

static func load_selected(resolver: Callable) -> Dictionary:
	if not FileAccess.file_exists(PUBLICATION):
		return {"selected": false, "success": true, "reason": "not_selected", "family": null}
	var pointer: Variant = JSON.parse_string(FileAccess.get_file_as_string(PUBLICATION))
	if not pointer is Dictionary or pointer.get("schema") != "lv_net_motion_publication01" or pointer.get("review_status") != "approved":
		return {"selected": true, "success": false, "reason": "net_publication_pointer", "family": null}
	return load_profile(str(pointer.get("path", "")), str(pointer.get("sha256", "")), resolver)

static func load_profile(path: String, sha: String, resolver: Callable) -> Dictionary:
	if (not path.begins_with(ROOT) or not path.ends_with(".json") or ".." in path or "\\" in path
		or not TextureBackend.source_hash_valid(sha) or FileAccess.get_sha256(path) != sha):
		return {"selected": true, "success": false, "reason": "net_profile_pin", "family": null}
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	var family := NetMotionFamily.new()
	if not family.configure(raw, resolver):
		return {"selected": true, "success": false, "reason": family.error, "family": null}
	return {"selected": true, "success": true, "reason": "", "family": family}

func configure(raw: Variant, resolver: Callable) -> bool:
	_views.clear()
	_textures.clear()
	if (not raw is Dictionary or raw.get("schema") != "lv_net_motion_family01" or raw.get("actor") != "hero"
		or raw.get("action") != "net" or raw.get("visual_tier") != 0):
		return _fail("net_profile_schema")
	if not _valid_clock(raw.get("clock")) or "net" in Catalog.EQUIPMENT_IDS:
		return _fail("net_action_contract")
	if not raw.get("directions") is Dictionary or raw.directions.size() != DIRECTIONS.size():
		return _fail("net_directions")
	if not _load_textures(raw.get("source_authority"), resolver): return false
	var used: Dictionary = {}
	for view: String in DIRECTIONS:
		var decoded := _decode_view(view, raw.directions.get(view), used)
		if decoded.is_empty(): return _fail("net_view:" + view)
		_views[view] = decoded
	if used.size() != SOURCE_COUNT: return _fail("net_unused_sources")
	_signatures.clear()
	for path: String in raw.source_authority:
		_signatures[path] = raw.source_authority[path].sha256
	error = ""
	return true

func _fail(reason: String) -> bool:
	error = reason
	_views.clear()
	_textures.clear()
	return false

static func _valid_clock(clock: Variant) -> bool:
	if not clock is Dictionary or clock.get("duration_ms") != 320 or clock.get("contact_ms") != 160 or clock.get("reuse_ms") != 360:
		return false
	var timeline: Variant = clock.get("key_starts_ms")
	if not timeline is Array or timeline.size() != STARTS.size(): return false
	for i: int in range(STARTS.size()):
		if not TextureBackend.number(timeline[i]) or timeline[i] != STARTS[i]: return false
	var action := Actions.definition("net")
	return (action.duration == .32 and action.contact_time == .16 and action.lock_duration == .36
		and action.movement_lock_duration == .32 and action.energy_cost == 3 and action.energy_when == "contact_on_success")

func _load_textures(authority: Variant, resolver: Callable) -> bool:
	if not authority is Dictionary or authority.size() != SOURCE_COUNT:
		return _fail("net_source_count")
	for path: Variant in authority:
		var descriptor: Variant = authority[path]
		if not path is String or not descriptor is Dictionary or not descriptor.get("sha256") is String:
			return _fail("net_source_descriptor")
		var size := TextureBackend.vector(descriptor.get("size"))
		var loaded := TextureBackend.texture_result(path, descriptor.sha256, size, resolver)
		if not loaded.success:
			return _fail("net_source:" + str(loaded.reason_code) + ":" + path)
		_textures[path] = loaded.texture
	return true

func _region_valid(path: Variant, region: Rect2, size: Vector2) -> bool:
	if not path is String or not _textures.has(path) or region.size != size or region.position != region.position.round():
		return false
	return Rect2(Vector2.ZERO, _textures[path].get_size()).encloses(region)

func _decode_view(view: String, raw: Variant, used: Dictionary) -> Dictionary:
	if not raw is Dictionary or not raw.get("rows") is Array or raw.rows.size() != STARTS.size():
		return {}
	var starts: Variant = raw.get("key_starts_ms", STARTS)
	if not _valid_view_starts(starts): return {}
	var register := TextureBackend.vector(raw.get("registration_offset"))
	if register != (Vector2(0, 2) if view == "up" else Vector2.ZERO):
		return {}
	var idle := "res://assets/art/motion_v3/hero/idle/" + view + "/00.png"
	if raw.get("idle") != idle or not _textures.has(idle):
		return {}
	var samples: Array[Dictionary] = []
	var gears: Array[Dictionary] = []
	var id := "hero_net_vertical01_" + view
	for index: int in range(STARTS.size()):
		var row: Variant = raw.rows[index]
		var active := index > 0 and index < STARTS.size() - 1
		if not row is Dictionary or row.get("start_ms") != starts[index] or not row.get("visible") is bool or row.visible != active:
			return {}
		var entries: Variant = row.get("body_layers")
		if not entries is Array or entries.size() != (9 if active else 1):
			return {}
		var layers: Array[Dictionary] = []
		for entry: Variant in entries:
			if not entry is Dictionary or not TextureBackend.number(entry.get("depth")) or float(entry.depth) != floorf(float(entry.depth)):
				return {}
			var region := TextureBackend.rectangle(entry.get("rect"))
			if not _region_valid(entry.get("path"), region, BODY_SIZE):
				return {}
			if not active and (entry.path != idle or entry.depth != 0 or region != Rect2(Vector2.ZERO, BODY_SIZE)):
				return {}
			used[entry.path] = true
			layers.append({"path": str(entry.path), "rect": region, "depth": int(entry.depth)})
		var gear_rect := TextureBackend.rectangle(row.get("gear_rect"))
		if not _region_valid(row.get("gear_path"), gear_rect, GEAR_SIZE):
			return {}
		if not TextureBackend.number(row.get("gear_depth")) or float(row.gear_depth) != floorf(float(row.gear_depth)):
			return {}
		var hand := TextureBackend.vector(row.get("hand"))
		var counter := TextureBackend.vector(row.get("counter_hand"))
		var grip := TextureBackend.vector(row.get("grip"))
		var mouth := TextureBackend.vector(row.get("mouth"))
		var native_mouth := TextureBackend.vector(row.get("actor_mouth"))
		if not native_mouth.is_finite() or hand + mouth - grip != native_mouth:
			return {}
		var sample := {
			"valid": true, "dataset_id": id, "family": "net", "direction": view,
			"canvas": BODY_SIZE, "pivot": PIVOT, "registration_offset": register, "scale_height": DENSITY,
			"contact_native": native_mouth, "layers": layers,
			"sockets": {"primary_hand": hand, "secondary_hand": counter, "secondary_active": false},
			"tool": {"origin": hand, "rotation": 0.0, "depth": int(row.gear_depth), "visible": active},
		}
		var gear := {
			"valid": true, "dataset_id": id, "path": str(row.gear_path), "rect": gear_rect, "scale_height": DENSITY,
			"grip_primary": grip, "grip_secondary": grip, "working_edge": mouth,
		}
		var verified := Render.prepare(sample, gear, Vector2(225.25, 330.375), BODY_HEIGHT)
		if not verified.get("valid", false): return {}
		used[row.gear_path] = true
		samples.append(sample)
		gears.append(gear)
	var opening := _decode_opening(raw.get("opening"), samples[CONTACT_KEY].contact_native, register)
	if opening.is_empty(): return {}
	return {"samples": samples, "gears": gears, "opening": opening, "starts": starts.duplicate()}

static func _valid_view_starts(starts: Variant) -> bool:
	if not starts is Array or starts.size() != STARTS.size() or starts[0] != 0: return false
	for index: int in range(starts.size()):
		var value: Variant = starts[index]
		if not TextureBackend.number(value) or float(value) != floorf(float(value)): return false
		if index > 0 and value <= starts[index - 1]: return false
		# A view can retime the preparation without changing contact or recovery.
		if index >= CONTACT_KEY and value != STARTS[index]: return false
	return true

static func _decode_opening(raw: Variant, center: Vector2, register: Vector2) -> Dictionary:
	if not raw is Dictionary or TextureBackend.vector(raw.get("center")) != center or raw.get("insect_radius") != INSECT_RADIUS:
		return {}
	var vertices: Variant = raw.get("vertices")
	if not vertices is Array or vertices.size() != 8: return {}
	var points: Array[Vector2] = []
	for point: Variant in vertices:
		var native := TextureBackend.vector(point)
		if not native.is_finite() or native.distance_squared_to(center) > 20.0 * 20.0: return {}
		points.append(native)
	for index: int in range(points.size()):
		var a := points[index]
		var b := points[(index + 1) % points.size()]
		if _cross(a, b, points[(index + 2) % points.size()]) <= 0 or _cross(a, b, center) <= 0:
			return {}
	var offsets: Array[Vector2] = []
	for native: Vector2 in points:
		offsets.append((native - PIVOT + register) * SCALE)
	return {"center": (center - PIVOT + register) * SCALE, "vertices": offsets}

static func frame_for_elapsed(elapsed: float, starts: Array = STARTS) -> int:
	if not is_finite(elapsed): return -1
	var frame := 0
	for index: int in range(starts.size()):
		if elapsed >= float(starts[index]) / 1000.0: frame = index
	return frame

func prepare(view: String, elapsed: float, feet: Vector2) -> Dictionary:
	if not _views.has(view) or not is_finite(elapsed):
		return {"valid": false, "reason_code": "unavailable_net_pose"}
	var clip: Dictionary = _views[view]
	var frame := frame_for_elapsed(elapsed, clip.starts)
	var pose := Render.prepare(clip.samples[frame], clip.gears[frame], feet, BODY_HEIGHT)
	if pose.valid: pose.frame = frame
	return pose

func pose_parts(view: String, key: int) -> Dictionary:
	if not _views.has(view) or key < 0 or key >= STARTS.size():
		return {}
	var clip: Dictionary = _views[view]
	return {"sample":clip.samples[key], "equipment":clip.gears[key]}

func draw_pose(canvas: CanvasItem, pose: Dictionary, tint: Color = Color.WHITE) -> bool:
	if not is_instance_valid(canvas) or not pose.get("valid", false): return false
	return Render.draw_commands(canvas, Render.resolve_commands(pose.commands, texture), tint)

func archive_diagonal_sheets(cache: Dictionary) -> int:
	var by_view := {}
	for view: String in _views:
		var sources := {}
		for sample: Dictionary in _views[view].samples:
			ToolResidency.add_layers(sources, sample.layers)
		for gear: Dictionary in _views[view].gears:
			sources[gear.path] = true
		by_view[view] = sources
	return ToolResidency.archive(_textures, by_view, _signatures, cache)

func texture(path: String) -> Texture2D:
	return ToolResidency.fetch(_textures, path)


func opening_center(view: String) -> Vector2:
	if not _views.has(view): return Vector2.INF
	return _views[view].opening.center

func source_count() -> int:
	return _textures.size()

static func _in_domain(point: Vector2) -> bool:
	return point.is_finite() and absf(point.x) <= DOMAIN_LIMIT and absf(point.y) <= DOMAIN_LIMIT

static func _cross(a: Vector2, b: Vector2, p: Vector2) -> float:
	return (float(b.x) - float(a.x)) * (float(p.y) - float(a.y)) - (float(b.y) - float(a.y)) * (float(p.x) - float(a.x))

static func _distance_to_edge_squared(a: Vector2, b: Vector2, p: Vector2) -> float:
	var dx := float(b.x) - float(a.x)
	var dy := float(b.y) - float(a.y)
	var px := float(p.x) - float(a.x)
	var py := float(p.y) - float(a.y)
	var t := clampf((px * dx + py * dy) / (dx * dx + dy * dy), 0.0, 1.0)
	var ex := px - t * dx
	var ey := py - t * dy
	return ex * ex + ey * ey

func choose(view: String, actor: Vector2, candidates: Array[Dictionary]) -> Dictionary:
	if not _views.has(view) or not _in_domain(actor):
		return {"valid": false, "reason": "invalid_view_or_actor"}
	var opening: Dictionary = _views[view].opening
	var center: Vector2 = actor + Vector2(opening.center)
	var rim: Array[Vector2] = []
	for offset: Vector2 in opening.vertices:
		rim.append(actor + offset)
	var seen: Dictionary = {}
	var selected := -1
	var best_distance := INF
	var best_opening_distance := INF
	for index: int in range(candidates.size()):
		var candidate := candidates[index]
		if not candidate.get("id") is String or candidate.id.is_empty() or candidate.id.length() > 200 or seen.has(candidate.id):
			return {"valid": false, "reason": "invalid_insect_id"}
		if not candidate.get("position") is Vector2 or not _in_domain(candidate.position) or not candidate.get("LOS") is bool or not candidate.get("removed") is bool:
			return {"valid": false, "reason": "invalid_insect_value"}
		seen[candidate.id] = true
		if candidate.removed or not candidate.LOS: continue
		var point: Vector2 = candidate.position
		var inside := true
		var boundary := INF
		for i: int in range(rim.size()):
			var a := rim[i]
			var b := rim[(i + 1) % rim.size()]
			if _cross(a, b, point) < 0: inside = false
			boundary = minf(boundary, _distance_to_edge_squared(a, b, point))
		var opening_distance := 0.0 if inside else boundary
		if opening_distance > INSECT_RADIUS * INSECT_RADIUS: continue
		var dx := float(point.x) - float(center.x)
		var dy := float(point.y) - float(center.y)
		var distance := dx * dx + dy * dy
		if distance < best_distance:
			selected = index
			best_distance = distance
			best_opening_distance = opening_distance
	return {"valid": true, "found": selected >= 0, "index": selected,
		"id": str(candidates[selected].id) if selected >= 0 else "", "center": center, "polygon": rim,
		"distance_squared": best_distance, "opening_distance_squared": best_opening_distance}
