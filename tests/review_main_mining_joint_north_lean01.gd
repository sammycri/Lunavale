extends "res://tests/review_main_mining_joint_north_published01.gd"
## Private N/starter presentation. Native clock, intent, charge and occupancy stay in Main.
const NORTH_FIXTURE := "res://assets/art/action_v6/mining_north_lean01/transition01/fixture01.json"
const NORTH_SHA := "d432c984a9ceb477c95d815aa3095c4c4ea17eeac9e298b67c55fd2f652a6e46"
const NORTH_STEEL := Vector2(123.5, 56.5)
const NORTH_CLOCK := [0, 100, 140, 180, 400]
const NORTH_SCALE := 47.0 / 56.0
const NORTH_PIVOT := Vector2(32, 60)

var north_source_valid := false
var north_images: Dictionary = {}
var north_textures: Dictionary = {}
var north_frames: Array[Dictionary] = []
var north_error := ""

func _ready() -> void:
	super._ready()
	north_source_valid = _load_north_source()
	if not north_source_valid:
		push_error("North shoulder source refused: " + north_error)

func _north_fail(reason: String) -> bool:
	north_error = reason
	return false

func _north_vec(data: Array) -> Vector2:
	return Vector2(float(data[0]), float(data[1]))

func _north_rect(data: Array) -> Rect2:
	return Rect2(float(data[0]), float(data[1]), float(data[2]), float(data[3]))

func _load_north_source() -> bool:
	if FileAccess.get_sha256(NORTH_FIXTURE) != NORTH_SHA:
		return _north_fail("fixture_pin")
	var fixture: Variant = JSON.parse_string(FileAccess.get_file_as_string(NORTH_FIXTURE))
	if not fixture is Dictionary or fixture.get("schema") != "lv_north_shoulder_K1_K2_K3_fixture01":
		return _north_fail("fixture_schema")
	if int(fixture.duration_ms) != 475 or int(fixture.contact_ms) != 140 or fixture.frames.size() != 5:
		return _north_fail("clock")
	var selected: Dictionary = mining_family_production_snapshot()
	if selected.get("profile_sha256") != fixture.reference_profile_sha256:
		return _north_fail("production_mining_binding")
	var profile: Dictionary = _mining_family_production.family_snapshot()
	var original: Dictionary = profile.directions.up.clip
	var pins: Dictionary = fixture.source_hashes.duplicate()
	pins.merge(fixture.tool_source_hashes)
	for path: String in pins:
		if FileAccess.get_sha256(path) != str(pins[path]):
			return _north_fail("source_pin:" + path)
		var image := Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
			return _north_fail("source_decode:" + path)
		image.convert(Image.FORMAT_RGBA8)
		north_images[path] = image
		north_textures[path] = ImageTexture.create_from_image(image)
		if diagnostic8.pins.has(path) and str(diagnostic8.pins[path]) != str(pins[path]):
			return _north_fail("optical_authority_conflict:" + path)
		diagnostic8.pins[path] = str(pins[path])
		diagnostic8.images[path] = image
	for key: int in range(5):
		var row: Dictionary = fixture.frames[key]
		var published: Dictionary = original.frames[key]
		if int(row.key) != key or int(row.ms) != NORTH_CLOCK[key] or row.gear != profile.equipment.starter[published.tool.view_id]:
			return _north_fail("frame_binding:" + str(key))
		if int(row.depth) != -10 or float(row.rotation) != 0.0 or not north_images.has(row.body):
			return _north_fail("frame_transform:" + str(key))
		var primary := _north_vec(row.primary_hand)
		var secondary := _north_vec(row.secondary_hand)
		var gear_primary := _north_vec(row.gear.grip_primary)
		var gear_secondary := _north_vec(row.gear.grip_secondary)
		var body: Image = north_images[row.body]
		if body.get_size() != Vector2i(64, 64):
			return _north_fail("body_canvas:" + str(key))
		if key in [1, 2, 3]:
			if not row.secondary_active or secondary - primary != gear_secondary - gear_primary:
				return _north_fail("literal_grip_spacing:" + str(key))
			for hand: Vector2 in [primary, secondary]:
				if not Rect2(0, 0, 64, 64).has_point(hand) or body.get_pixelv(Vector2i(hand)).a < 1.0:
					return _north_fail("palm_mask:" + str(key))
		elif row.body != published.layers[0].path or row.primary_hand != published.sockets.primary_hand:
			return _north_fail("unchanged_bookend:" + str(key))
		north_frames.append(row)
	var contact: Dictionary = north_frames[2]
	var head: Dictionary = diagnostic8.heads.up
	var tool_image: Image = north_images[contact.gear.path]
	if not head.head_region.has_point(NORTH_STEEL) or int(tool_image.get_pixelv(Vector2i(NORTH_STEEL)).to_rgba32()) not in head.metal_rgba32:
		return _north_fail("real_metal_landmark")
	var local := NORTH_STEEL - _north_rect(contact.gear.rect).position - _north_vec(contact.gear.grip_primary)
	var offset := _north_vec(contact.primary_hand) + local - NORTH_PIVOT
	# Scalar tile calculation in AuthoredCell receives this fixed rig offset.
	published_offsets["up"] = [float(offset.x) * NORTH_SCALE, float(offset.y) * NORTH_SCALE]
	return true

func north_shoulder_pose(key: int, feet: Vector2) -> Dictionary:
	if not north_source_valid or key not in [1, 2, 3]:
		return {"valid": false, "reason_code": "north_review_scope"}
	var frame: Dictionary = north_frames[key]
	var primary := _north_vec(frame.primary_hand)
	var secondary := _north_vec(frame.secondary_hand)
	var data: Dictionary = frame.gear
	var equipment := {"valid": true, "dataset_id": str(data.dataset_id), "path": str(data.path),
		"rect": _north_rect(data.rect), "scale_height": 56.0, "grip_primary": _north_vec(data.grip_primary),
		"grip_secondary": _north_vec(data.grip_secondary), "working_edge": _north_vec(data.working_edge)}
	# Renderer-only sample identity. The current published pickaxe renderer
	# requires its old canonical edge, while this test measures a new rigid pose.
	var sample := {"valid": true, "dataset_id": str(data.dataset_id), "family": "north_lean_review",
		"direction": "up", "canvas": Vector2(64, 64), "pivot": NORTH_PIVOT, "scale_height": 56.0,
		"contact_native": primary + equipment.working_edge - equipment.grip_primary,
		"layers": [{"path": str(frame.body), "rect": Rect2(0, 0, 64, 64), "depth": 0}],
		"sockets": {"primary_hand": primary, "secondary_hand": secondary, "secondary_active": true},
		"tool": {"visible": true, "origin": primary, "depth": -10, "rotation": 0.0}}
	var result: Dictionary = SERender.prepare(sample, equipment, feet, 47.0)
	result["north_key"] = key
	result["body_source"] = str(frame.body)
	return result

func _north_live_key() -> int:
	if not north_source_valid or active_mining_family == null or tool_action_timer <= 0.0:
		return -1
	if active_work_intent.get("family") != "pickaxe" or active_work_intent.get("tier") != 0 or actor_direction(tool_action_facing) != "up":
		return -1
	return active_mining_family.key_for_elapsed(tool_timeline_elapsed())

func _north_texture(path: String) -> Texture2D:
	return north_textures.get(path) as Texture2D

func _observe_image(path: String) -> Image:
	if north_images.has(path):
		return north_images[path]
	return super._observe_image(path)

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	var key := _north_live_key()
	if key not in [1, 2, 3] or id != "hero" or actor_direction(direction) != "up" or family != "pickaxe" or tier != 0 or height != 47.0:
		return super.draw_semantic_action(id, at, direction, family, phase, height, tint, tier, allow_pending)
	var pose := north_shoulder_pose(key, at)
	if not pose.get("valid", false):
		north_error = str(pose.get("reason_code"))
		return false
	return SERender.draw_commands(self, SERender.resolve_commands(pose.commands, Callable(self, "_north_texture")), tint)

func mining8_pose_snapshot() -> Dictionary:
	var result := super.mining8_pose_snapshot()
	var key := _north_live_key()
	if key in [1, 2, 3]:
		result["pose"] = north_shoulder_pose(key, hero)
		result["mode"] = "north_lean_review"
	return result

func _published_contact_pose() -> Dictionary:
	var direction: Vector2 = tool_action_facing if active_mining_family != null else facing
	if north_source_valid and actor_direction(direction) == "up":
		return north_shoulder_pose(2, hero)
	return super._published_contact_pose()

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	var result := super._fresh_other_fx(resource)
	if _north_live_key() == 2:
		result["body_source_mode"] = "north_lean_review"
	return result
