extends "res://tests/test_mining_scan_west_bilateral03.gd"
## Rebind only the adapter and default test runner to the audited touch release.

func _load_west_net03_freeze() -> bool:
	var release_pins := _verified_net03_pins()
	if release_pins.is_empty():
		return false
	var core_sha := "c19a303e2c26cf33bb244111b4c37437704bea3e3d024d81cfe165c383035d30"
	var pilot_sha := "90b5463af7fcc7d51f46c2588f9476a7247eef8244d6a9f2c6e2918e284153d1"
	if not _check(FileAccess.get_sha256(FREEZE8) == core_sha and FileAccess.get_sha256(HEAD_FREEZE) == pilot_sha,
		"Original mining source closures remain literal"):
		return false
	var core: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE8))
	var pilot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HEAD_FREEZE))
	expected_pins8 = core.pins.duplicate(true)
	expected_pins8.merge(pilot)
	expected_pins8.merge({FREEZE8: core_sha, HEAD_FREEZE: pilot_sha, MAIN_SOURCE: WEST_MAIN_SOURCE_SHA, ROD_POINTER: ROD_SHA,
		NET_POINTER: NET_03_SHA, NET_03_PROFILE: NET_03_PROFILE_SHA,
		NET_03_WRAPPER: NET_03_WRAPPER_SHA, NET_03_FORWARDER: NET_03_FORWARDER_SHA}, true)
	expected_pins8.merge(release_pins)
	var touch_release := "res://docs/evidence/e1_touch_emulation_order_20261112/local_touch_release01.json"
	if not _check(FileAccess.get_sha256(touch_release) == "111fce88f245465a1cab34b07166286fede6af3e32d91b75590e60926e8f7c33", "Exact active touch release receipt"):
		return false
	expected_pins8[touch_release] = FileAccess.get_sha256(touch_release)
	expected_pins8["res://tests/test_mining_scan_west_bilateral03.gd"] = "47ae2bb37f45a580f281d2c2e59fcb864ea257d12d2deaad473554410a15b5be"
	expected_pins8["res://scripts/touch_controls.gd"] = "4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c"
	expected_pins8[NET_03_FORWARDER] = "82a6fbbcd5e96e493c4a59cd0a95d50e33ca3afba7e72e45678c4d1547441a46"
	expected_pins8[_review_main_path()] = "2bd189e1c6896f2d69d099224f9ebe610cfd16b74a77457b1d61dbcc2ebc41a4"
	var own_path: String = get_script().resource_path
	expected_pins8[own_path] = FileAccess.get_sha256(own_path)
	for path: String in expected_pins8:
		if not _check(FileAccess.get_sha256(path) == expected_pins8[path], "Exact west source " + path):
			return false
	return true
