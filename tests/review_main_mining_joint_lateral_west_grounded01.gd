extends "res://tests/review_main_mining_joint_lateral_east_tiers01.gd"
## Fixed private West K2. Published animation, input and transaction are inherited.
const WEST_GROUNDED_FIXTURE := "res://assets/art/action_v6/mining_west_grounded01/contact01/fixture01.json"
const WEST_GROUNDED_SHA := "c6aea1ef660a3eec5990eedc754db7bf63366325bb7640cd4977a5ce812487ca"
const WEST_GROUNDED_SCALE := 47.0 / 56.0
const WEST_GROUNDED_PIVOT := Vector2(32, 60)
const WEST_GROUNDED_STEEL := Vector2(100.5, 9.5)

var west_grounded_valid := false
var west_grounded_error := ""
var west_grounded_sample: Dictionary = {}
var west_grounded_gear: Dictionary = {}
var west_grounded_images: Dictionary = {}
var west_grounded_textures: Dictionary = {}

func _ready() -> void:
	super._ready()
	west_grounded_valid = _load_west_grounded_source()
	if not west_grounded_valid:
		push_error("West contact source refused: " + west_grounded_error)

func _west_grounded_fail(reason: String) -> bool:
	west_grounded_error = reason
	return false

func _load_west_grounded_source() -> bool:
	if FileAccess.get_sha256(WEST_GROUNDED_FIXTURE) != WEST_GROUNDED_SHA:
		return _west_grounded_fail("fixture_pin")
	var fixture: Variant = JSON.parse_string(FileAccess.get_file_as_string(WEST_GROUNDED_FIXTURE))
	if not fixture is Dictionary or fixture.get("schema") != "lv_west_k2_grounded_art_fixture01":
		return _west_grounded_fail("fixture_schema")
	if SemanticMotionScript._v2(fixture.canvas) != Vector2(64, 64) or SemanticMotionScript._v2(fixture.pivot) != WEST_GROUNDED_PIVOT \
		or fixture.scale_height != 56 or fixture.key_index != 2 or fixture.contact_ms != 140 or fixture.duration_ms != 475 \
		or SemanticMotionScript._v2(fixture.anchor_atlas) != WEST_GROUNDED_STEEL:
		return _west_grounded_fail("fixture_rig_or_clock")
	var profile: Dictionary = _mining_family_production.family_snapshot()
	var published: Dictionary = profile.directions.left.clip.frames[2].tool
	var raw_gear: Dictionary = profile.equipment.starter[published.view_id]
	if fixture.gear != raw_gear:
		return _west_grounded_fail("literal_gear")
	for path: String in fixture.source_hashes:
		if FileAccess.get_sha256(path) != str(fixture.source_hashes[path]):
			return _west_grounded_fail("source_pin:" + path)
	west_grounded_gear = SemanticMotionScript.decode_equipment(raw_gear)
	if not west_grounded_gear.get("valid", false):
		return _west_grounded_fail("gear_decode")
	var head: Dictionary = diagnostic8.heads.left.duplicate(true)
	var metal: Image = _observe_image(west_grounded_gear.path)
	if metal == null or not head.head_region.has_point(WEST_GROUNDED_STEEL) \
		or int(metal.get_pixelv(Vector2i(WEST_GROUNDED_STEEL)).to_rgba32()) not in head.metal_rgba32:
		return _west_grounded_fail("fixed_steel_point")
	var origin := Vector2(float(fixture.tool_origin[0]), float(fixture.tool_origin[1]))
	var rotation: float = fixture.rotation
	var expected := SemanticMotionScript._v2(published.origin) + Vector2(-1, 4) / WEST_GROUNDED_SCALE
	if origin.distance_to(expected) > .0001 or absf(rotation - float(published.rotation) - deg_to_rad(-33.0)) > .000001:
		return _west_grounded_fail("tool_transform")
	for path: String in [fixture.body, fixture.hands]:
		if not path.begins_with("res://assets/art/action_v6/mining_west_grounded01/contact01/") or ".." in path:
			return _west_grounded_fail("private_source_path")
		var image := Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK or image.get_size() != Vector2i(64, 64):
			return _west_grounded_fail("source_decode:" + path)
		image.convert(Image.FORMAT_RGBA8)
		west_grounded_images[path] = image
		west_grounded_textures[path] = ImageTexture.create_from_image(image)
		diagnostic8.pins[path] = str(fixture.source_hashes[path])
		diagnostic8.images[path] = image
	var primary := Vector2(float(fixture.primary_hand[0]), float(fixture.primary_hand[1]))
	var secondary := Vector2(float(fixture.secondary_hand[0]), float(fixture.secondary_hand[1]))
	var hands: Image = west_grounded_images[fixture.hands]
	for palm: Vector2 in [primary, secondary]:
		if not Rect2(0, 0, 64, 64).has_point(palm) or hands.get_pixelv(Vector2i(palm)).a != 1.0:
			return _west_grounded_fail("physical_palm")
	west_grounded_gear.working_edge = WEST_GROUNDED_STEEL - west_grounded_gear.rect.position
	var local: Vector2 = west_grounded_gear.working_edge - west_grounded_gear.grip_primary
	west_grounded_sample = {"valid": true, "dataset_id": west_grounded_gear.dataset_id, "family": "west_grounded_review",
		"direction": "left", "canvas": Vector2(64, 64), "pivot": WEST_GROUNDED_PIVOT, "scale_height": 56.0,
		"contact_native": origin + local.rotated(rotation),
		"layers": [{"path": fixture.body, "rect": Rect2(0, 0, 64, 64), "depth": 0},
			{"path": fixture.hands, "rect": Rect2(0, 0, 64, 64), "depth": 20}],
		"sockets": {"primary_hand": primary, "secondary_hand": secondary, "secondary_active": true},
		"tool": {"visible": true, "origin": origin, "depth": 10, "rotation": rotation}}
	for at: Vector2 in [Vector2.ZERO, Vector2(.125, .625), Vector2(120.625, -62.375)]:
		var prepared: Dictionary = SERender.prepare(west_grounded_sample, west_grounded_gear, at, 47.0)
		if not prepared.get("valid", false) or prepared.primary_error > 2.0 or prepared.secondary_error > 2.0:
			return _west_grounded_fail("renderer_rig")
	# Preserve scalar precision through the whole-cell projection.
	var offset_x: float = (float(fixture.tool_origin[0]) - 32.0 + float(local.x) * cos(rotation) - float(local.y) * sin(rotation)) * WEST_GROUNDED_SCALE
	var offset_y: float = (float(fixture.tool_origin[1]) - 60.0 + float(local.x) * sin(rotation) + float(local.y) * cos(rotation)) * WEST_GROUNDED_SCALE
	published_offsets["left"] = [offset_x, offset_y]
	head.rotation = rotation
	diagnostic8.heads["left"] = head
	return true

func _west_grounded_scope(intent: Dictionary) -> bool:
	return west_grounded_valid and intent.get("family") == "pickaxe" and intent.get("tier") == 0 and intent.get("heading") == Vector2.LEFT

func _west_grounded_live() -> bool:
	return _west_grounded_scope(active_work_intent) and _native_starter_hit_domain()

func _west_grounded_pose(at: Vector2) -> Dictionary:
	return SERender.prepare(west_grounded_sample, west_grounded_gear, at, 47.0)

func _west_grounded_texture(path: String) -> Texture2D:
	return west_grounded_textures.get(path) if west_grounded_textures.has(path) else art.motion_texture(path)

func _west_grounded_commands(at: Vector2) -> Array[Dictionary]:
	var pose := _west_grounded_pose(at)
	if not pose.get("valid", false):
		return []
	return SERender.resolve_commands(pose.commands, Callable(self, "_west_grounded_texture"))

func _observe_image(path: String) -> Image:
	return west_grounded_images[path] if west_grounded_images.has(path) else super._observe_image(path)

func _published_contact_pose() -> Dictionary:
	var native: Dictionary = active_work_intent if active_mining_family != null else work_intent("pickaxe")
	if _west_grounded_scope(native):
		return _west_grounded_pose(hero)
	return super._published_contact_pose()

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	if id == "hero" and actor_direction(direction) == "left" and family == "pickaxe" and tier == 0 and height == 47.0 and _west_grounded_live():
		return SERender.draw_commands(self, _west_grounded_commands(at), tint)
	return super.draw_semantic_action(id, at, direction, family, phase, height, tint, tier, allow_pending)

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	if not _west_grounded_live():
		return super.semantic_mining_layers(motion)
	if not active_mining_contact.get("allowed", false):
		return {}
	for resource: Dictionary in world.resources:
		if resource.id != active_mining_contact.resource_id or Game.removed.has(resource.id) or resource.pos != active_mining_contact.resource_position:
			continue
		var partition: Dictionary = SERender.world_partition(_west_grounded_commands(hero), hero.y, mineral_sort_position(resource).y)
		return partition if partition.split else {}
	return {}

func mining8_pose_snapshot() -> Dictionary:
	var result := super.mining8_pose_snapshot()
	if _west_grounded_live():
		result["pose"] = _west_grounded_pose(hero)
		result["mode"] = "west_grounded_review"
	return result

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	var result := super._fresh_other_fx(resource)
	if _west_grounded_live():
		result["body_source_mode"] = "west_grounded_review"
	return result
