extends "res://tests/test_mining_west_shared_tiers01.gd"

const LATERAL_CLOSURE := "res://docs/evidence/e1_mining_joint_scene_20261112/lateral01/sources01.json"

func _review_main_path() -> String:
	return "res://tests/review_main_mining_joint_lateral01.gd"

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	var closure: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LATERAL_CLOSURE))
	for path: String in closure.pins:
		if not _check(FileAccess.get_sha256(path) == closure.pins[path], "Pinned lateral source " + path):
			return false
		expected_pins8[path] = closure.pins[path]
	expected_pins8[LATERAL_CLOSURE] = FileAccess.get_sha256(LATERAL_CLOSURE)
	return true
