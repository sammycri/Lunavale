extends "res://tests/test_mining_scan_west_grounded01.gd"
## Exact bilateral art replay against the already observed fixed West pose.
const WEST_BILATERAL_VARIANT := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/bilateral_lower_face_review03/variant_pending01.json"
const WEST_BILATERAL_VARIANT_SHA := "bb07ef2e897cd57286b19c545873be0681e57253336c5fde082b59c438cd7a64"
const WEST_BILATERAL_PNG := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/bilateral_lower_face_review03/source.png"
const WEST_BILATERAL_PNG_SHA := "b44f91b210f3cdb9caba4deedca4f959ccac4c73adcba40717014696feadb33c"
const WEST_BILATERAL_EXPECTED := "res://docs/evidence/e1_mining_published_four_20261111/west_scan01/pose02/bilateral03/west_lower_native_expectations01.json"
const WEST_BILATERAL_EXPECTED_SHA := "ccad0ee840d0f2181e8ac0aaa428a5f025df5e8e2877bbe36266c9c10e4c5929"
const WEST_BILATERAL_PARENT := "res://tests/test_mining_scan_west_grounded01.gd"
const WEST_BILATERAL_PARENT_SHA := "2570bff76b7021ffc36c9ff292038dea113206034a34addc693a309c190ca75f"

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	var pins := {WEST_BILATERAL_VARIANT: WEST_BILATERAL_VARIANT_SHA, WEST_BILATERAL_PNG: WEST_BILATERAL_PNG_SHA,
		WEST_BILATERAL_EXPECTED: WEST_BILATERAL_EXPECTED_SHA, WEST_BILATERAL_PARENT: WEST_BILATERAL_PARENT_SHA}
	for path: String in pins:
		if not _check(FileAccess.get_sha256(path) == pins[path], "Bilateral private source pin " + path):
			return false
		expected_pins8[path] = pins[path]
	var expected: Variant = JSON.parse_string(FileAccess.get_file_as_string(WEST_BILATERAL_EXPECTED))
	if not _check(expected is Dictionary and expected.cases.size() == 9 and expected.retained_disagreements.size() == 2,
		"All original paths and two preserved pre-touches"):
		return false
	west_grounded_expected = expected.cases
	return true

func _create_main() -> bool:
	if not await super._create_main():
		return false
	if size == Vector2i.ONE:
		return true
	var small: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SMALL_VARIANT))
	var large: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WEST_BILATERAL_VARIANT))
	var installed: Dictionary = main.configure_tile_resource_review([small, large])
	if not _check(installed.get("valid", false), "Bilateral rock compiles with the original support and registration"):
		return false
	var surface: Dictionary = main.diagnostic8.surface.duplicate(true)
	surface.source = WEST_BILATERAL_PNG
	surface.source_sha256 = WEST_BILATERAL_PNG_SHA
	surface.variant_id = large.variant_id
	main.diagnostic8.pins[WEST_BILATERAL_PNG] = WEST_BILATERAL_PNG_SHA
	main.diagnostic8.surface = surface
	var image: Image = main.diagnostic8.source_image(WEST_BILATERAL_PNG)
	return _check(image != null and image.get_size() == Vector2i(80, 80), "Pinned bilateral source decodes")

func _case8(row: Dictionary) -> bool:
	var passed: bool = await super._case8(row)
	if not small_rows.is_empty() and small_rows.back().get("case") == row.case:
		var record: Dictionary = small_rows.back()
		if record.has("grounded_comparison"):
			record.grounded_comparison["offline_sha256"] = WEST_BILATERAL_EXPECTED_SHA
		record["bilateral_variant"] = WEST_BILATERAL_VARIANT if size != Vector2i.ONE else SMALL_VARIANT
	if not passed or probe_condition != "first_collision" or size == Vector2i.ONE:
		return passed
	return await _west_bilateral_strike(small_rows.back())

func _west_bilateral_strike(record: Dictionary) -> bool:
	var ore: Dictionary = record.route.ore
	var before := _probe_small(ore)
	if not _check(before.preview_matches and before.optical.get("valid", false) and before.optical.get("nearest_gap") == 0.0,
		"The real collision stance selects and touches the registered art"):
		return false
	var feet: Vector2 = main.hero
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(intent) and intent.origin == feet and intent.heading == Vector2.LEFT and intent.tier == 0,
		"Actual Space freezes the normal West intent"):
		return false
	var debit := 0.0
	var consumed := 0
	for tick: int in range(ceili(.475 * rate) + 2):
		var expected: float = _expected_energy_after_tick(driver.dt)
		var pending: bool = not main.pending_tool_action.is_empty()
		driver.step()
		debit += expected - float(game.energy)
		if pending and main.pending_tool_action.is_empty():
			consumed += 1
	var hp: int = game.get_resource_hp(ore_id, 2)
	var events: Array = main.contact_fx_snapshot().events
	record["bilateral_native_strike"] = {"feet": feet, "intent": intent, "hp_after": hp, "consumed": consumed,
		"debit": debit, "events": events}
	if not _check(consumed == 1 and hp == 1 and is_equal_approx(debit, 4.0) and events.size() == 1
		and _footprint_count(ore_id) == 4 and _neighbors() == neighbors_before and main.world.data == canonical.data,
		"One hit, four energy, shared HP2 to HP1, original cells and neighbors"):
		return false
	var event: Dictionary = events[0]
	return _check(event.get("visual_status") == "closed_contact" and int(event.marks_after) == int(event.marks_before) + 1,
		"Native collision strike shows one mark on actual contact")
