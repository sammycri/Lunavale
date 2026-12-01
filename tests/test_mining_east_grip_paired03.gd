extends "res://tests/test_mining_east_grip_paired02.gd"
## Read the archive through the same vector units as the native pose.

func _validate_east_pilot_pair(record: Dictionary) -> bool:
	var i := HOLDOUT_STANCES.find(probe_condition)
	var old: Dictionary = east_grip_expected[i]
	var case_key := "east_small" if size == Vector2i.ONE else "east_large"
	var expected_shift := _expected_east_shift(case_key, i + 1)
	if not _check(_east_grip_vector(record.signed_face_relative) == _east_grip_vector(old.signed_face_relative),
		"Original prescribed E stance in native Vector2 units"):
		return false
	if not _check(_east_grip_vector(record.actual_face_relative).distance_to(_east_grip_vector(old.actual_face_relative)) < .002,
		"Original physical E feet"):
		return false
	var cell := Vector2i(int(record.reached_relative[0]), int(record.reached_relative[1]))
	var previous_cell := Vector2i(int(old.reached_relative[0]), int(old.reached_relative[1]))
	if not _check(cell == previous_cell and record.selection_admits == old.selection_admits,
		"Original E integer cell and admission"):
		return false
	var pose: Dictionary = main._published_contact_pose()
	if not _check(pose.get("east_grip_shift", Vector2.INF) == expected_shift
		and record.selection_admits == (record.current.nearest_gap == 0.0), "Expected E pair contact and palm-tool translation"):
		return false
	var prior_commands: Array = old.projected_pose
	var commands: Variant = JSON.parse_string(JSON.stringify(record.projected_pose, "", true, true))
	for index: int in range(prior_commands.size()):
		var previous: Dictionary = prior_commands[index]
		if previous.kind == "body" and int(previous.depth) == 0 and not _check(commands[index] == previous, "Body command and planted feet unchanged"):
			return false
	record["east_grip_shift"] = [expected_shift.x, expected_shift.y]
	record["east_grip_archived_gap"] = old.current.nearest_gap
	return true
