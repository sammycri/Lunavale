extends "res://tests/review_main_mining_joint_all01.gd"

## Presentation-only one-pixel follow-through for an already admitted W/copper 2x2.
const JointWestRaster = preload("res://scripts/review/contact_fx_witness_depth01.gd")
const JOINT_WEST_COMMON_COPPER := "copper_2x2_east_contact_fixture01"
var joint_west_raster := JointWestRaster.new()
var joint_west_probe_key: Array = []
var joint_west_has_follow := false

func _west_grounded_pose(at: Vector2) -> Dictionary:
	var pose := super._west_grounded_pose(at)
	if not pose.get("valid", false) or at != hero:
		return pose
	var intent := _west_current_intent()
	var tier := _west_tier_for_intent(intent)
	if tier < 0:
		return pose
	var target: Dictionary = active_mining_contact if active_mining_family != null and tool_action_timer > 0.0 else mining_preview(intent)
	var footprint: Rect2i = target.get("footprint", Rect2i())
	if not target.get("allowed", false) or footprint.size != Vector2i(2, 2):
		return pose
	var ore: Dictionary = {}
	for candidate: Dictionary in world.resources:
		if candidate.id == target.resource_id and candidate.pos == target.resource_position and candidate.kind == "copper":
			ore = candidate
			break
	if ore.is_empty():
		return pose
	var geometry: Dictionary = tile_resource_pose(ore)
	if not geometry.get("valid", false) or geometry.get("variant_id") != JOINT_WEST_COMMON_COPPER:
		return pose
	var key := [world.get_instance_id(), target.resource_id, tier, at, geometry.draw_rect, pose.working_edge]
	if key != joint_west_probe_key:
		joint_west_probe_key = key
		joint_west_has_follow = _joint_west_probe(pose, geometry, tier, at)
	return _joint_west_shift_pose(pose) if joint_west_has_follow else pose

func _joint_west_probe(pose: Dictionary, geometry: Dictionary, tier: int, at: Vector2) -> bool:
	var head: Dictionary = diagnostic8.heads.left if tier == 0 else west_tier_heads[tier]
	var surface: Dictionary = _sw_surface(geometry)
	var target_after: bool = geometry.sort_position.y > at.y and not SERender.world_partition(pose.commands, at.y, geometry.sort_position.y).split
	var observer := Callable(self, "_observe_image")
	var before: Dictionary = joint_west_raster.evaluate(pose.commands, geometry, observer, head, surface,
		pose.working_edge, HEAD_DEPTHS.left, target_after)
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return false
	var follow := _joint_west_shift_pose(pose)
	var after: Dictionary = joint_west_raster.evaluate(follow.commands, geometry, observer, head, surface,
		follow.working_edge, HEAD_DEPTHS.left, target_after)
	return after.get("witness", false)

func _joint_west_shift_pose(pose: Dictionary) -> Dictionary:
	var follow := pose.duplicate(true)
	for command: Dictionary in follow.commands:
		if command.kind == "equipment":
			command.origin = Vector2(command.origin) + Vector2.LEFT
		elif command.kind == "body" and command.path == PLANTED_HANDS and command.depth == 20:
			var destination: Rect2 = command.destination
			destination.position += Vector2.LEFT
			command.destination = destination
	follow.working_edge = Vector2(follow.working_edge) + Vector2.LEFT
	follow.contact_error = Vector2(follow.working_edge).distance_to(Vector2(follow.contact_expected))
	follow["joint_west_follow"] = Vector2.LEFT
	return follow
