extends "res://tests/review_main_mining_southern_joint01.gd"

func _joint_sw_pose(at: Vector2) -> Dictionary:
	var pose: Dictionary = sw_contact.pose(at)
	if not pose.get("valid", false):
		return pose
	var admitted: bool = active_mining_contact.get("allowed", false)
	# One pixel of follow-through at the same admitted cell. The steel, both
	# palms and the impact point share it. The support layer stays at the feet.
	return _shift_pose(pose, SW_GRIP_SHIFT + (Vector2.DOWN if admitted else Vector2.ZERO), true)

func _sw_commands(at: Vector2) -> Array[Dictionary]:
	if not _new_sw_active():
		return super._sw_commands(at)
	var pose := _joint_sw_pose(at)
	if not pose.get("valid", false):
		return []
	return SERender.resolve_commands(pose.commands, Callable(sw_contact, "texture"))

func _joint_sw_witness(resource: Dictionary, target_after: bool) -> Dictionary:
	var geometry: Dictionary = tile_resource_pose(resource)
	var pose := _joint_sw_pose(hero)
	if not pose.get("valid", false):
		return {"witness": false, "reason_code": "PresentationRefused:SW_joint_pose"}
	return depth_witness.evaluate(pose.commands, geometry, Callable(self, "_observe_image"),
		sw_contact.head(), _sw_surface(geometry), pose.working_edge, 10, target_after)

func southwest_visible_contact(resource: Dictionary, target_after: bool) -> Dictionary:
	return _joint_sw_witness(resource, target_after)

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	if not _new_sw_active():
		return super._fresh_other_fx(resource)
	var geometry: Dictionary = tile_resource_pose(resource)
	var target_after: bool = semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y > hero.y
	var witness := _joint_sw_witness(resource, target_after)
	witness.merge({"pose_freshly_prepared_at_hit": true, "body_source_mode": "SW_shared_planted_follow_through",
		"direction": "down_left", "elapsed": tool_timeline_elapsed(), "intent": active_work_intent.duplicate(true),
		"captured_tier": 0}, true)
	return witness

func _south_pose(at: Vector2, key: int, tier: int) -> Dictionary:
	var pose := super._south_pose(at, key, tier)
	if key != 2 or not pose.get("valid", false) or not _south_contact_committed():
		return pose
	# Retest with a second pixel of forward projection when this view is
	# admitted. It remains independent of ore geometry and uses the same rig.
	var extended := _shift_pose(pose, Vector2.DOWN, true)
	extended.tool_origin += Vector2.DOWN
	return extended
