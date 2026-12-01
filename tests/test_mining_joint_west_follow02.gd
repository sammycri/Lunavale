extends "res://tests/test_mining_joint_lateral_west02.gd"

func _review_main_path() -> String:
	return "res://tests/review_main_mining_joint_west_follow01.gd" if west_grounded_scan_active else super._review_main_path()

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	for source: String in ["res://tests/review_main_mining_joint_all01.gd", "res://tests/review_main_mining_joint_west_follow01.gd"]:
		var expected := "e583a1e91175229d480c557fe7dd9c65d408143e7361b7e93faed6da6f2f38c3" if source == "res://tests/review_main_mining_joint_all01.gd" else "2c5c4f726736b3a66382a59820b5dcd38c51946d2954e536df9f7022c9bc97b5"
		if not _check(FileAccess.get_sha256(source) == expected, "Pinned combined West follow-through"):
			return false
		expected_pins8[source] = expected
	var manifest := "res://docs/evidence/e1_mining_joint_scene_20261112/all01/sources01.json"
	var manifest_sha := "851c9645341e18be03c7c6216af51fa50e5f1dc427f56b3640bed5115185820e"
	if not _check(FileAccess.get_sha256(manifest) == manifest_sha, "Exact all-direction sources after tint forwarding"):
		return false
	expected_pins8[manifest] = manifest_sha
	var closure: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(manifest))
	for ref: String in closure.pins:
		if not _check(FileAccess.get_sha256(ref) == closure.pins[ref], "Frozen full-scope dependency: " + ref):
			return false
		expected_pins8[ref] = closure.pins[ref]
	return true
