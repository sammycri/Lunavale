extends "res://tests/review_main_head_cell_s01.gd"

const COMMON_ROOT := "res://assets/art/tile_resources_v1/private_east_contact_pilot01/"
var common_surfaces: Dictionary = {}

func configure_common_copper() -> bool:
	var definitions: Array[Dictionary] = []
	for size: String in ["small", "large"]:
		var path := COMMON_ROOT + size + "/variant_pending01.json"
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not raw is Dictionary or raw.get("review_status") != "pending" or not raw.get("fixture", false):
			return false
		definitions.append(raw)
		var surface: Dictionary = diagnostic8.surface.duplicate(true)
		surface.source = raw.path
		surface.source_sha256 = raw.source_sha256
		surface.variant_id = raw.variant_id
		surface.native_canvas = Vector2(float(raw.native_canvas[0]), float(raw.native_canvas[1]))
		diagnostic8.pins[raw.path] = raw.source_sha256
		var source: Image = diagnostic8.source_image(raw.path)
		if source == null or Vector2(source.get_size()) != surface.native_canvas:
			return false
		common_surfaces[raw.path] = surface
	return configure_tile_resource_review(definitions).get("valid", false)

func _sw_surface(geometry: Dictionary) -> Dictionary:
	var source: String = geometry.get("source", "")
	return common_surfaces[source] if common_surfaces.has(source) else super._sw_surface(geometry)

func _observe_image(path: String) -> Image:
	return diagnostic8.source_image(path) if common_surfaces.has(path) else super._observe_image(path)

# Replay small fixed translations from the actual contact frame. This does not
# change the displayed pose, the selection, the target or the hit transaction.
func probe_contact_translations(resource: Dictionary) -> Dictionary:
	var geometry: Dictionary = tile_resource_pose(resource)
	var surface: Dictionary = _sw_surface(geometry)
	var south: bool = actor_direction(facing) == "down"
	var head: Dictionary = s8_material_source.head(0) if south else sw_contact.head()
	var authored: Dictionary = s8_material_source.pose(2, hero, 0) if south else sw_contact.pose(hero)
	var target_after: bool = semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y > hero.y
	var observer: Callable = Callable(self, "_observe_image")
	var results: Array[Dictionary] = []
	for y: int in range(-8, 3):
		for x: int in range(-4, 5):
			var delta := Vector2(x, y)
			var source := authored
			if planted_sw and not south:
				source = _shift_pose(authored, SW_GRIP_SHIFT, true)
			var shifted := _shift_pose(source, delta, false)
			var witness: Dictionary = depth_witness.evaluate(shifted.commands, geometry, observer, head, surface,
				shifted.working_edge, 10, target_after)
			if not witness.witness and witness.reason_code != "PresentationRefused:no_closed_pixel_contact":
				return {"valid": false, "reason": witness.reason_code, "shift": [x, y]}
			results.append({"delta": [x, y], "contact": witness.witness, "visible_head": witness.visible_head_pixels})
	return {"valid": true, "target_after": target_after, "results": results}

const SW_GRIP_SHIFT := Vector2(-2, -2)
var planted_sw := OS.get_environment("LUNAVALE_MINING_PLANTED_SW") == "1"

func _shift_pose(pose: Dictionary, delta: Vector2, only_grip: bool) -> Dictionary:
	var result := pose.duplicate(true)
	for command: Dictionary in result.commands:
		if command.kind == "equipment":
			command.origin += delta
		elif not only_grip or int(command.depth) == 20:
			var rect: Rect2 = command.destination
			rect.position += delta
			command.destination = rect
	result.working_edge += delta
	return result

func _sw_commands(at: Vector2) -> Array[Dictionary]:
	if not planted_sw:
		return super._sw_commands(at)
	var pose: Dictionary = _shift_pose(sw_contact.pose(at), SW_GRIP_SHIFT, true)
	return SERender.resolve_commands(pose.commands, Callable(sw_contact, "texture"))

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	if not planted_sw or not _new_sw_active():
		return super._fresh_other_fx(resource)
	var geometry: Dictionary = tile_resource_pose(resource)
	var pose: Dictionary = _shift_pose(sw_contact.pose(hero), SW_GRIP_SHIFT, true)
	var target_after: bool = semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y > hero.y
	var witness: Dictionary = depth_witness.evaluate(_sw_commands(hero), geometry, Callable(self, "_observe_image"),
		sw_contact.head(), _sw_surface(geometry), pose.working_edge, 10, target_after)
	witness.merge({"pose_freshly_prepared_at_hit": true, "body_source_mode": "SW_shared_planted_grip",
		"direction": "down_left", "elapsed": tool_timeline_elapsed(), "intent": active_work_intent.duplicate(true),
		"captured_tier": 0}, true)
	return witness

const SW8_SOURCE = preload("res://scripts/review/mining_sw8_source02.gd")
var extended_sw := OS.get_environment("LUNAVALE_MINING_SW_EXTENDED") == "1"

func _ready() -> void:
	if extended_sw:
		sw5_source = SW8_SOURCE.new()
	super._ready()

func _sw5_pose(at: Vector2) -> Dictionary:
	if not extended_sw:
		return super._sw5_pose(at)
	var key := SW8_SOURCE.Authored.key_for_elapsed(tool_timeline_elapsed())
	return sw5_source.pose(key, at)

func _new_sw_active() -> bool:
	return super._new_sw_active() and (not extended_sw or
		SW8_SOURCE.Authored.key_for_elapsed(tool_timeline_elapsed()) == SW8_SOURCE.Authored.CONTACT_SOURCE_KEY)
