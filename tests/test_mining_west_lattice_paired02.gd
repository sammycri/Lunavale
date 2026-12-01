extends "res://tests/test_mining_west_lattice_paired01.gd"
## JSON decodes numeric cell components as floats; compare the actual grid integers.

func _lattice_validate_pair(record: Dictionary) -> bool:
	var old: Dictionary = lattice_pair_cases.get(record.case, {})
	if not _check(not old.is_empty() and record.signed_face_relative == old.signed_face_relative
		and Vector2i(int(record.reached_relative[0]), int(record.reached_relative[1])) == Vector2i(int(old.reached_relative[0]), int(old.reached_relative[1])) and record.selection_admits == old.selection_admits
		and record.surface == (LATTICE_SOURCE_SMALL if size == Vector2i.ONE else LATTICE_SOURCE_LARGE),
		"Exact paired target position and unchanged cell and admission"):
		return false
	var here: Array = record.actual_face_relative
	var there: Array = old.actual_face_relative
	if not _check(Vector2(float(here[0]), float(here[1])).distance_to(Vector2(float(there[0]), float(there[1]))) < .002
		and JSON.parse_string(JSON.stringify(record.projected_pose, "", true, true)) == old.projected_pose and (record.current.nearest_gap == 0.0) == record.selection_admits,
		"Exact prior projected pose and corrected paired optical contact"):
		return false
	record["west_lattice_previous_gap"] = old.current.nearest_gap
	return true
