extends "res://tests/test_mining_scan_west_faces02.gd"
## Native scan of the fixed authoring pose against the exact signed West routes.
const WEST_GROUNDED_CONTROLLER := "res://tests/review_main_head_cell_west_grounded01.gd"
const WEST_GROUNDED_CONTROLLER_SHA := "1ec4c91962fa7b233036d6b7b092253c7563e217bbee3952e0c81f0ded95d227"
const WEST_GROUNDED_BASE_SCANNER := "res://tests/test_mining_scan_west_faces02.gd"
const WEST_GROUNDED_BASE_SCANNER_SHA := "f092e51da8c6c8f70716f200455a06960431533d9b8ca715162098eb3baf223a"
const WEST_GROUNDED_BASE_ZIP := "res://docs/evidence/e1_mining_published_four_20261111/west_scan01/native_west_faces02.zip"
const WEST_GROUNDED_BASE_ZIP_SHA := "92210931a2037eaf31b44287bc9cdfca10efbe08a8642a158b54abaa393b6c8d"
const WEST_GROUNDED_PROOF := "res://docs/evidence/e1_mining_published_four_20261111/west_scan01/pose02/west_contact_readback01.json"
const WEST_GROUNDED_PROOF_SHA := "206441da9adfb5ea89477b97b1ecf30fdbb14f7713b5b6bebead91eeeb9fde69"

var west_grounded_scan_active := false
var west_grounded_prior_cases: Dictionary = {}
var west_grounded_expected: Dictionary = {}

func _review_main_path() -> String:
	return WEST_GROUNDED_CONTROLLER if west_grounded_scan_active else super._review_main_path()

func _load_freeze8() -> bool:
	# Let the signed original scanner verify its own base controller before selecting the candidate.
	if not super._load_freeze8():
		return false
	var pins := {WEST_GROUNDED_CONTROLLER: WEST_GROUNDED_CONTROLLER_SHA, WEST_GROUNDED_BASE_SCANNER: WEST_GROUNDED_BASE_SCANNER_SHA,
		WEST_GROUNDED_BASE_ZIP: WEST_GROUNDED_BASE_ZIP_SHA, WEST_GROUNDED_PROOF: WEST_GROUNDED_PROOF_SHA}
	for path: String in pins:
		if not _check(FileAccess.get_sha256(path) == pins[path], "Grounded West exact source " + path):
			return false
		expected_pins8[path] = pins[path]
	var archive := ZIPReader.new()
	if not _check(archive.open(WEST_GROUNDED_BASE_ZIP) == OK, "Signed West archive opens"):
		return false
	var raw := archive.read_file(west_row + "/report01.json")
	archive.close()
	var prior: Variant = JSON.parse_string(raw.get_string_from_utf8())
	var proof: Variant = JSON.parse_string(FileAccess.get_file_as_string(WEST_GROUNDED_PROOF))
	if not _check(prior is Dictionary and prior.get("passed", false) and prior.cases.size() == 3
		and proof is Dictionary and int(proof.controls.positions) == 191 and proof.remaining_disagreements.size() == 11,
		"Three native paths and all 191 offline comparisons, including 11 retained disagreements"):
		return false
	for row: Dictionary in prior.cases:
		west_grounded_prior_cases[row.case] = row
	west_grounded_expected = proof.candidate_samples
	west_grounded_scan_active = true
	return true

func _create_main() -> bool:
	if not await super._create_main():
		return false
	return _check(main.west_grounded_valid and main.west_grounded_error.is_empty(), "Private West K2 uses both opaque authored palms")

func _case8(row: Dictionary) -> bool:
	if not _check(only60, "Preserve the signed 60Hz West route"):
		return false
	if not await super._case8(row):
		return false
	var record: Dictionary = small_rows.back()
	var prior: Dictionary = west_grounded_prior_cases.get(record.case, {})
	var expected: Array = west_grounded_expected.get(record.case, [])
	if not _check(not prior.is_empty() and prior.ore == record.ore
		and _west_grounded_footprint(prior.footprint) == _west_grounded_footprint(record.footprint)
		and prior.samples.size() == record.samples.size() and expected.size() == record.samples.size(),
		"Same West route, ore, four-tile registration and steps"):
		return false
	var differences: Array[Dictionary] = []
	var retained: Array[Dictionary] = []
	for index: int in range(record.samples.size()):
		var actual: Dictionary = record.samples[index]
		var original: Dictionary = prior.samples[index]
		var prediction: Dictionary = expected[index]
		var feet := Vector2(float(actual.feet[0]), float(actual.feet[1]))
		var original_feet := Vector2(float(original.feet[0]), float(original.feet[1]))
		var requested := Vector2i(int(prediction.cell[0]), int(prediction.cell[1]))
		if feet.distance_to(original_feet) >= .002 or actual.ore_collision != original.ore_collision \
			or actual.preview_occupies != prediction.selected or not actual.get("valid", false) \
			or not is_equal_approx(float(actual.gap), float(prediction.gap)) \
			or actual.selected.get("reached") != requested or int(actual.visible_steel_pixels) != int(prediction.visible_steel):
			differences.append({"step": index + 1, "actual": actual, "baseline": original, "prediction": prediction})
		if actual.preview_occupies != (actual.get("valid", false) and actual.get("gap") == 0.0):
			retained.append({"actual": actual, "baseline": original, "prediction": prediction})
	record["grounded_comparison"] = {"baseline_sha256": WEST_GROUNDED_BASE_ZIP_SHA,
		"offline_sha256": WEST_GROUNDED_PROOF_SHA, "points": record.samples.size(), "differences_from_offline": differences,
		"retained_contact_disagreements": retained, "old_admitted_gaps": prior.admitted_gaps}
	return _check(differences.is_empty(), "Measured West renderer reproduces each candidate result, including unresolved contact")

func _west_grounded_footprint(raw: Array) -> Rect2i:
	return Rect2i(int(raw[0]), int(raw[1]), int(raw[2]), int(raw[3]))
