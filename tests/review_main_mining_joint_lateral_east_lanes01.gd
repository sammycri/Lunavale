extends "res://tests/review_main_mining_joint_north_windup01.gd"
## Private east K2. Actor position in the tile determines one rigid pose per gesture.
const EAST_FIXTURE := "res://assets/art/action_v6/mining_east_lane_contact01/contact01/fixture01.json"
const EAST_SHA := "5aa7c3fed2673ae1e588178ac3cb91f99dc6b8751fc5cf82c5b70ade94859dad"
const EAST_SCALE := 47.0 / 56.0
const EAST_PIVOT := Vector2(32, 60)
const EAST_STEEL := Vector2(94.5, 11.5)
const EAST_BANDS := ["high", "center", "low"]
const EAST_ANGLES := [33.0, 12.0, -6.0]

var east_source_valid := false
var east_error := ""
var east_poses: Dictionary = {}
var east_textures: Dictionary = {}
var east_images: Dictionary = {}
var east_gear: Dictionary = {}
var east_head: Dictionary = {}

func _ready() -> void:
	super._ready()
	east_source_valid = _load_east()
	if not east_source_valid: push_error("East contact source refused: " + east_error)

func _east_fail(reason: String) -> bool:
	east_error = reason
	return false

func _load_east() -> bool:
	if FileAccess.get_sha256(EAST_FIXTURE) != EAST_SHA: return _east_fail("fixture_pin")
	var fixture: Variant = JSON.parse_string(FileAccess.get_file_as_string(EAST_FIXTURE))
	if not fixture is Dictionary or fixture.get("schema") != "lv_east_k2_lane_art_fixture01":
		return _east_fail("fixture_schema")
	if (SemanticMotionScript._v2(fixture.canvas) != Vector2(64, 64) or SemanticMotionScript._v2(fixture.pivot) != EAST_PIVOT
		or SemanticMotionScript._v2(fixture.registration_offset) != Vector2.ZERO or fixture.scale_height != 56
		or SemanticMotionScript._v2(fixture.anchor_atlas) != EAST_STEEL or fixture.poses.size() != 3):
		return _east_fail("fixture_rig")
	var profile: Dictionary = _mining_family_production.family_snapshot()
	var published: Dictionary = profile.directions.right.clip.frames[2].tool
	var raw_gear: Dictionary = profile.equipment.starter[published.view_id]
	if fixture.gear != raw_gear: return _east_fail("literal_gear")
	east_gear = SemanticMotionScript.decode_equipment(raw_gear)
	if not east_gear.get("valid", false): return _east_fail("gear_decode")
	east_head = diagnostic8.heads.right.duplicate(true)
	var metal: Image = _observe_image(east_gear.path)
	if metal == null or not east_head.head_region.has_point(EAST_STEEL) or int(metal.get_pixelv(Vector2i(EAST_STEEL)).to_rgba32()) not in east_head.metal_rgba32:
		return _east_fail("fixed_steel_point")
	east_gear.working_edge = EAST_STEEL - east_gear.rect.position
	for index: int in range(EAST_BANDS.size()):
		var name: String = EAST_BANDS[index]
		var row: Dictionary = fixture.poses.get(name, {})
		if row.is_empty(): return _east_fail("missing_pose:" + name)
		var rotation: float = row.rotation
		if absf(rotation - float(published.rotation) - deg_to_rad(EAST_ANGLES[index])) > .000001:
			return _east_fail("pose_rotation:" + name)
		var origin := Vector2(row.tool_origin[0], row.tool_origin[1])
		var expected_y := 40.0 + (1.0 / EAST_SCALE if name == "high" else 0.0)
		if origin.distance_to(Vector2(36.0, expected_y)) > .0001: return _east_fail("pose_origin:" + name)
		var primary := Vector2(row.primary_hand[0], row.primary_hand[1])
		var secondary := Vector2(row.secondary_hand[0], row.secondary_hand[1])
		for path: String in [row.body, row.hands]:
			if not path.begins_with("res://assets/art/action_v6/mining_east_lane_contact01/") or ".." in path:
				return _east_fail("source_path")
			var pin: String = str(fixture.source_hashes.get(path, ""))
			if not _load_east_image(path, pin): return false
		var hands: Image = east_images[row.hands]
		for palm: Vector2 in [primary, secondary]:
			if not Rect2(0, 0, 64, 64).has_point(palm) or hands.get_pixelv(Vector2i(palm.round())).a != 1.0:
				return _east_fail("palm_mask:" + name)
		var local: Vector2 = east_gear.working_edge - east_gear.grip_primary
		var native_edge := origin + local.rotated(rotation)
		var offset_x: float = (float(row.tool_origin[0]) - 32.0 + float(local.x) * cos(rotation) - float(local.y) * sin(rotation)) * EAST_SCALE
		var offset_y: float = (float(row.tool_origin[1]) - 60.0 + float(local.x) * sin(rotation) + float(local.y) * cos(rotation)) * EAST_SCALE
		var sample := {"valid": true, "dataset_id": east_gear.dataset_id, "family": "east_lane_review", "direction": "right",
			"canvas": Vector2(64, 64), "pivot": EAST_PIVOT, "scale_height": 56.0, "contact_native": native_edge,
			"layers": [{"path": row.body, "rect": Rect2(0, 0, 64, 64), "depth": 0},
				{"path": row.hands, "rect": Rect2(0, 0, 64, 64), "depth": 20}],
			"sockets": {"primary_hand": primary, "secondary_hand": secondary, "secondary_active": true},
			"tool": {"visible": true, "origin": origin, "depth": 10, "rotation": rotation}}
		for at: Vector2 in [Vector2.ZERO, Vector2(.125, .625), Vector2(120.625, -62.375)]:
			if not SERender.prepare(sample, east_gear, at, 47.0).get("valid", false): return _east_fail("rig_check:" + name)
		east_poses[name] = {"sample": sample, "offset": [offset_x, offset_y]}
	return true

func _load_east_image(path: String, pin: String) -> bool:
	if pin.length() != 64 or FileAccess.get_sha256(path) != pin:
		return _east_fail("source_pin:" + path)
	if east_images.has(path): return true
	var image := Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK or image.get_size() != Vector2i(64, 64):
		return _east_fail("source_decode:" + path)
	image.convert(Image.FORMAT_RGBA8)
	east_images[path] = image
	east_textures[path] = ImageTexture.create_from_image(image)
	diagnostic8.pins[path] = pin
	diagnostic8.images[path] = image
	return true

func east_band(origin: Vector2) -> String:
	var phase := fposmod(origin.y, 32.0) - 16.0
	return "high" if phase < -3.0 else "low" if phase > 3.0 else "center"

func _east_scope(intent: Dictionary) -> bool:
	return east_source_valid and intent.get("family") == "pickaxe" and intent.get("tier") == 0 and intent.get("heading") == Vector2.RIGHT

func _east_live_contact() -> bool:
	return _east_scope(active_work_intent) and _native_starter_hit_domain()

func mining_head_cell_snapshot(intent: Dictionary = {}) -> Dictionary:
	var native: Dictionary = active_work_intent if intent.is_empty() and not active_work_intent.is_empty() else work_intent("pickaxe") if intent.is_empty() else intent
	if not _east_scope(native): return super.mining_head_cell_snapshot(native)
	var context: Dictionary = r2_snapshot(native)
	if not context.get("context_valid", false): return {}
	var name := east_band(native.origin)
	var offset: Array = east_poses[name].offset
	var selection: Dictionary = AuthoredCell.select_cell(native, context.pointer, Vector2.RIGHT, offset[0], offset[1])
	if not selection.is_empty(): selection["east_band"] = name
	return selection

func _east_pose(at: Vector2, native: Dictionary) -> Dictionary:
	var name := east_band(native.origin)
	var sample: Dictionary = east_poses[name].sample
	var pose: Dictionary = SERender.prepare(sample, east_gear, at, 47.0)
	if pose.get("valid", false):
		pose["east_band"] = name
		diagnostic8.heads["right"] = east_head.duplicate(true)
		diagnostic8.heads.right.rotation = sample.tool.rotation
	return pose

func _east_texture(path: String) -> Texture2D:
	return east_textures.get(path) if east_textures.has(path) else art.motion_texture(path)

func _east_commands(at: Vector2) -> Array[Dictionary]:
	var pose := _east_pose(at, active_work_intent)
	if not pose.get("valid", false): return []
	return SERender.resolve_commands(pose.commands, Callable(self, "_east_texture"))

func _observe_image(path: String) -> Image:
	return east_images[path] if east_images.has(path) else super._observe_image(path)

func _published_contact_pose() -> Dictionary:
	var native: Dictionary = active_work_intent if active_mining_family != null else work_intent("pickaxe")
	if _east_scope(native): return _east_pose(hero, native)
	return super._published_contact_pose()

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	if id == "hero" and actor_direction(direction) == "right" and family == "pickaxe" and tier == 0 and height == 47.0 and _east_live_contact():
		return SERender.draw_commands(self, _east_commands(at), tint)
	return super.draw_semantic_action(id, at, direction, family, phase, height, tint, tier, allow_pending)

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	if not _east_live_contact(): return super.semantic_mining_layers(motion)
	if not active_mining_contact.get("allowed", false): return {}
	for resource: Dictionary in world.resources:
		if resource.id != active_mining_contact.resource_id or Game.removed.has(resource.id) or resource.pos != active_mining_contact.resource_position:
			continue
		var partition: Dictionary = SERender.world_partition(_east_commands(hero), hero.y, mineral_sort_position(resource).y)
		return partition if partition.split else {}
	return {}

func mining8_pose_snapshot() -> Dictionary:
	var result := super.mining8_pose_snapshot()
	if _east_live_contact():
		result["pose"] = _east_pose(hero, active_work_intent)
		result["mode"] = "east_lane_review"
	return result

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	var result := super._fresh_other_fx(resource)
	if _east_live_contact(): result["body_source_mode"] = "east_lane_review"
	return result
