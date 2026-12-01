extends "res://tests/test_mining_west_lattice_continuous_wayfinding01.gd"
## Same generated copper and clock. Only the new planted display is private.
const PLANTED_REVIEW := "res://tests/review_main_mining_west_lattice_planted01.gd"
const PLANTED_BODY_SOURCE := "res://assets/art/action_v6/mining_west_grounded01/contact01/body.png"
const PLANTED_HANDS_SOURCE := "res://assets/art/action_v6/mining_west_grounded01/contact01/hands.png"
const PLANTED_PIN := {
	"res://tests/test_mining_west_lattice_continuous_wayfinding01.gd": "b99706db481e22185f491d701fa60ab52b4396c36dcbcabcd01b4b2e017932ee",
	"res://tests/review_main_mining_west_lattice_planted01.gd": "97a7403a28305b40c0ded56d7bb069b969936b55c5057cca536bfa4648e9afd7",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/planted01/wrist_overlap01.json": "8fe5a15261518ed3a23833546f5796ebbecf16fb765f64ac762335274cad1fab",
}

func _review_main_path() -> String:
	return PLANTED_REVIEW if west_grounded_scan_active else super._review_main_path()

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	for path: String in PLANTED_PIN:
		if not _check(FileAccess.get_sha256(path) == PLANTED_PIN[path], "Exact planted West source: " + path):
			return false
		expected_pins8[path] = PLANTED_PIN[path]
	return true

func _cycle_check_k2(pose: Dictionary, unshifted: Dictionary, support: Dictionary, shift: Vector2, observation: Dictionary) -> bool:
	if not _check(unshifted.get("valid", false) and observation.get("mode") == "west_grounded_review"
		and pose.get("west_lattice_shift") == shift and bool(pose.get("west_planted_body", false)) == (shift != Vector2.ZERO) and pose.primary_error <= 2.0 and pose.secondary_error <= 2.0
		and is_equal_approx(pose.primary_error, unshifted.primary_error) and is_equal_approx(pose.secondary_error, unshifted.secondary_error)
		and Vector2(pose.working_edge) == Vector2(unshifted.working_edge) + shift,
		"Only K2 gets the expected rigid displacement; both actual palms and steel stay attached"):
		return false
	var commands: Array = unshifted.commands.duplicate(true)
	for command: Dictionary in commands:
		if command.kind == "equipment":
			command.origin += shift
		elif command.path == PLANTED_HANDS_SOURCE:
			var destination: Rect2 = command.destination
			destination.position += shift
			command.destination = destination
		elif not _check(command.path == PLANTED_BODY_SOURCE, "Expected fixed body source"):
			return false
	var raw_support: Dictionary = _cycle_support(unshifted)
	return _check(pose.commands == commands and not raw_support.is_empty() and support == raw_support,
		"K2 sole projection stays exactly fixed while equipment and palms retain the signed lattice translation")

