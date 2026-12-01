extends "res://tests/review_main_mining_s_sw_shared01.gd"

# One fixed projection for the South contact. The stone and the selected cell
# are deliberately absent from the pose function.
const PALM_SHIFT := Vector2(-4, -6)
const TOOL_ANGLE_DELTA := -16.0 * PI / 180.0

func _south_pose(at: Vector2, key: int, tier: int) -> Dictionary:
	var pose: Dictionary = s8_material_source.pose(key, at, tier)
	if key != 2 or not pose.get("valid", false):
		return pose
	var changed := _shift_pose(pose, PALM_SHIFT, true)
	var new_origin: Vector2 = pose.tool_origin + PALM_SHIFT
	for command: Dictionary in changed.commands:
		if command.kind == "equipment":
			command.rotation += TOOL_ANGLE_DELTA
	changed.working_edge = new_origin + (Vector2(pose.working_edge) - Vector2(pose.tool_origin)).rotated(TOOL_ANGLE_DELTA)
	changed.tool_origin = new_origin
	return changed

func _s8_pose(at: Vector2) -> Dictionary:
	var tier := int(active_work_intent.get("tier", -1))
	if not _s8_active("hero", tool_action_facing, "pickaxe", 47, tier):
		return super._s8_pose(at)
	return _south_pose(at, S8Source.Authored.key_for_elapsed(tool_timeline_elapsed()), tier)

func _south_head(tier: int) -> Dictionary:
	var head: Dictionary = s8_material_source.head(tier)
	head.rotation += TOOL_ANGLE_DELTA
	return head

func _measure_south(resource: Dictionary, target_after: bool) -> Dictionary:
	var geometry: Dictionary = tile_resource_pose(resource)
	var surface: Dictionary = _sw_surface(geometry)
	var pose := _south_pose(hero, 2, 0)
	if not geometry.get("valid", false) or not pose.get("valid", false) or surface.get("source") != geometry.get("source"):
		return {"valid": false, "reason_code": "south_registered_surface"}
	var head := _south_head(0)
	for command: Dictionary in pose.commands:
		if command.kind != "equipment" or command.source != head.command_source:
			continue
		var metal: Image = _observe_image(head.source)
		var rock: Image = _observe_image(surface.source)
		if metal == null or rock == null:
			return {"valid": false, "reason_code": "south_missing_source"}
		var raster: RefCounted = diagnostic8.raster
		return diagnostic8._measure(raster._head_mask(command, head, metal), raster._surface_mask(geometry.draw_rect, surface, rock),
			command, pose.commands, geometry.draw_rect, pose.working_edge, target_after)
	return {"valid": false, "reason_code": "south_head_missing"}

func bevel_optical(resource: Dictionary, target_after: bool = false) -> Dictionary:
	if actor_direction(facing) != "down":
		return super.bevel_optical(resource, target_after)
	return _measure_south(resource, target_after)

func south_visible_contact(resource: Dictionary, target_after: bool) -> Dictionary:
	var pose := _south_pose(hero, 2, 0)
	var geometry: Dictionary = tile_resource_pose(resource)
	var witness: Dictionary = depth_witness.evaluate(pose.commands, geometry, Callable(self, "_observe_image"),
		_south_head(0), _sw_surface(geometry), pose.working_edge, 10, target_after)
	return {"contact": witness.witness, "reason": witness.reason_code, "source": geometry.get("source", ""),
		"visible_pixels": witness.get("visible_head_pixels", 0)}

func _fx_at_contact(resource: Dictionary) -> Dictionary:
	if not _south_contact_active():
		return super._fx_at_contact(resource)
	var geometry: Dictionary = tile_resource_pose(resource)
	var pose := _south_pose(hero, 2, 0)
	var target_after: bool = semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y > hero.y
	var witness: Dictionary = depth_witness.evaluate(pose.commands, geometry, Callable(self, "_observe_image"),
		_south_head(0), _sw_surface(geometry), pose.working_edge, 10, target_after)
	witness.merge({"pose_freshly_prepared_at_hit": true, "body_source_mode": "S_shared_grounded_forward",
		"direction": "down", "elapsed": tool_timeline_elapsed(), "intent": active_work_intent.duplicate(true),
		"captured_tier": 0, "display_tier": 0}, true)
	return witness
