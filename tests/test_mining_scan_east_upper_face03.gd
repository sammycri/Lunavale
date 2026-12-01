extends "res://tests/test_mining_scan_east_holdout01.gd"
## Private art successor. The tile, resource HP, navigation, intent and tool stay native.
const FACE_VARIANT := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/upper_face_review02/variant_pending01.json"
const FACE_VARIANT_SHA := "eb76ed6089a3701d732c98a1d590b3b38f63cdfc01f22ab82c0bab56282dec8c"
const FACE_SOURCE := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/upper_face_review02/source.png"
const FACE_SOURCE_SHA := "6491100cc92259f9db2011b64288de5d89256548f06e10842079d784c9104530"
const PRIOR_FACE := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const PRIOR_FACE_SHA := "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"
const NATIVE_CONTROLS := "res://docs/evidence/e1_mining_E_lane_20261111/copper_upper_face01/native_top_sample_controls01.json"
const NATIVE_CONTROLS_SHA := "8f2cef9b098c6840d4afbb5db2c3300455c7f593df63d99ed187ad50f2f28b25"
const PRIOR_HOLDOUT := "res://tests/test_mining_scan_east_holdout01.gd"
const PRIOR_HOLDOUT_SHA := "b7c9c8d3c0d08097bc0a76a79af10b246ee9ed28d8c239bc6d24a7c7e299ad37"

var upper_controls: Dictionary = {}

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	var pins := {FACE_VARIANT: FACE_VARIANT_SHA, FACE_SOURCE: FACE_SOURCE_SHA, PRIOR_FACE: PRIOR_FACE_SHA, NATIVE_CONTROLS: NATIVE_CONTROLS_SHA,
		PRIOR_HOLDOUT: PRIOR_HOLDOUT_SHA}
	for path: String in pins:
		if not _check(FileAccess.get_sha256(path) == pins[path], "Upper face private source pin " + path):
			return false
		expected_pins8[path] = pins[path]
	upper_controls = JSON.parse_string(FileAccess.get_file_as_string(NATIVE_CONTROLS))
	return _check(upper_controls.cases.size() == 3, "Three signed native top routes")

func _create_main() -> bool:
	if not await super._create_main():
		return false
	var small: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SMALL_VARIANT))
	var candidate: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FACE_VARIANT))
	var installed: Dictionary = main.configure_tile_resource_review([small, candidate])
	if not _check(installed.get("valid", false), "Exact original geometry compiles with the new source: " + str(installed.get("reason_code", ""))):
		return false
	var optical: Dictionary = main.diagnostic8.surface.duplicate(true)
	optical.source = FACE_SOURCE
	optical.source_sha256 = FACE_SOURCE_SHA
	optical.variant_id = candidate.variant_id
	main.diagnostic8.pins[FACE_SOURCE] = FACE_SOURCE_SHA
	main.diagnostic8.surface = optical
	var image: Image = main.diagnostic8.source_image(FACE_SOURCE)
	return _check(image != null and image.get_size() == Vector2i(80, 80), "Pinned candidate surface pixels decoded")

func _case8(row: Dictionary) -> bool:
	if not _check(only60 and size == Vector2i(2, 2) and east_set == "critical", "Match the native 60Hz 2x2 holdout"):
		return false
	if not await super._case8(row):
		return false
	var record: Dictionary = small_rows.back()
	var samples: Array = record.samples
	var ore: Dictionary = record.route.ore
	var geometry: Dictionary = main.tile_resource_pose(ore)
	if not _check(geometry.get("valid", false) and geometry.get("source") == FACE_SOURCE and _footprint_count(ore_id) == 4,
		"Generated resource keeps four occupied cells and uses the private source"):
		return false
	if east_row == "top" and not _same_native_positions(record):
		return false
	var selected := 0
	var contact := 0
	var matched_prior := 0
	var disagreements: Array[Dictionary] = []
	for sample: Dictionary in samples:
		var eligible: bool = sample.preview_occupies
		var touch: bool = sample.get("valid", false) and sample.get("gap") == 0.0
		selected += int(eligible)
		contact += int(touch)
		if east_row == "bottom":
			var measured := _prior_optical(geometry, Vector2(float(sample.feet[0]), float(sample.feet[1])))
			sample["original_gap"] = measured.get("nearest_gap")
			if sample.get("valid", false) and measured.get("valid", false) and is_equal_approx(float(sample.gap), float(measured.nearest_gap)):
				matched_prior += 1
		if not sample.get("valid", false) or eligible != touch:
			disagreements.append(sample)
	record["visual_readback"] = {"selected": selected, "contact": contact, "disagreements": disagreements,
		"source_sha256": FACE_SOURCE_SHA, "control_row": east_row, "positions_equal_to_original_raster": matched_prior}
	var valid_row := disagreements.is_empty() if east_row == "top" else matched_prior == samples.size()
	if not _check(selected > 0 and contact > 0 and valid_row, "Top matches selection; bottom matches the original raster at every footstep"):
		return false
	if east_row == "bottom" and probe_condition != "first_collision":
		return true
	var stance := "collision"
	if probe_condition == "first_R2_eligible":
		if not await _repeat_until_first_admission(record):
			return false
		stance = "first_admission"
	return await _real_strike(record, ore, stance)

func _same_native_positions(record: Dictionary) -> bool:
	var expected: Dictionary = upper_controls.cases[HOLDOUT_STANCES.find(probe_condition)]
	var expected_rect := Rect2i(int(expected.footprint[0]), int(expected.footprint[1]), int(expected.footprint[2]), int(expected.footprint[3]))
	var actual_rect := Rect2i(int(record.footprint[0]), int(record.footprint[1]), int(record.footprint[2]), int(record.footprint[3]))
	if not _check(record.ore == expected.ore and actual_rect == expected_rect and record.samples.size() == expected.samples.size(),
		"Same generated ore, four-tile origin and 21 recorded steps"):
		return false
	for index: int in range(record.samples.size()):
		var after: Dictionary = record.samples[index]
		var before: Array = expected.samples[index]
		var a := Vector2(float(after.feet[0]), float(after.feet[1]))
		var b := Vector2(float(before[0]), float(before[1]))
		if not _check(a.distance_to(b) < .002 and after.preview_occupies == before[2] and after.collision == before[3],
			"Same original feet, selected cell and collision step " + str(index)):
			return false
	record["original_report_sha256"] = upper_controls.original_report_sha256
	return true

func _prior_optical(geometry: Dictionary, feet: Vector2) -> Dictionary:
	# Observe the same in-engine composition at a recorded position without moving the actor or replacing world art.
	var pose: Dictionary = main._east_pose(feet, {"origin": feet})
	if not pose.get("valid", false):
		return {}
	var observer: RefCounted = main.diagnostic8.raster
	var head: Dictionary = main.diagnostic8.heads.right
	var original: Dictionary = main.diagnostic8.surface.duplicate(true)
	original.source = PRIOR_FACE
	original.source_sha256 = PRIOR_FACE_SHA
	original.variant_id = "copper_2x2_large01_take02"
	var rock: Image = main.diagnostic8.source_image(PRIOR_FACE)
	var metal: Image = main.diagnostic8.source_image(head.source)
	if rock == null or metal == null:
		return {}
	for command: Dictionary in pose.commands:
		if command.kind == "equipment" and command.source == head.command_source:
			return main.diagnostic8._measure(observer._head_mask(command, head, metal),
				observer._surface_mask(geometry.draw_rect, original, rock), command, pose.commands, geometry.draw_rect, pose.working_edge, false)
	return {}

func _repeat_until_first_admission(record: Dictionary) -> bool:
	var start := Grid.center(record.route.far) + Vector2(0, record.lane)
	if not await _walk_to_phase(start):
		return false
	if not _check(main.mining_preview().get("resource_id") != ore_id, "Reapproach starts outside selection"):
		return false
	driver.dt = 1.0 / rate
	var trace: Array[Dictionary] = []
	var selected := false
	driver.steer(Vector2.RIGHT)
	for step: int in range(ceili(1.2 * rate)):
		driver.step()
		selected = main.mining_preview().get("resource_id") == ore_id
		trace.append({"feet": main.hero, "selected": selected})
		if selected:
			break
	driver.release_all()
	driver.step()
	record["reapproach"] = trace
	return _check(selected and trace.size() > 1 and not trace[-2].selected and main.mining_preview().get("resource_id") == ore_id,
		"Native input stops on the first eligible footstep after a genuine miss")

func _real_strike(record: Dictionary, ore: Dictionary, stance: String) -> bool:
	var feet: Vector2 = main.hero
	var before := _probe_small(ore)
	if not _check(before.preview_matches and before.optical.get("valid", false) and before.optical.get("nearest_gap") == 0.0,
		"Private source shows visible steel contact before a real swing"):
		return false
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(intent) and intent.origin == feet and intent.heading == Vector2.RIGHT and intent.tier == 0,
		"Native Space freezes the real East intent"):
		return false
	var debit := 0.0
	var consumed := 0
	for tick: int in range(ceili(.475 * rate) + 2):
		var energy_expected: float = _expected_energy_after_tick(driver.dt)
		var pending: bool = not main.pending_tool_action.is_empty()
		driver.step()
		debit += energy_expected - float(game.energy)
		if pending and main.pending_tool_action.is_empty():
			consumed += 1
	var hp: int = game.get_resource_hp(ore_id, 2)
	var events: Array = main.contact_fx_snapshot().events
	record["native_strike"] = {"stance": stance, "feet": feet, "intent": intent, "before": before, "hp_after": hp,
		"consumed": consumed, "debit": debit, "events": events}
	if not _check(consumed == 1 and hp == 1 and is_equal_approx(debit, 4.0) and events.size() == 1
		and _footprint_count(ore_id) == 4 and _neighbors() == neighbors_before and main.world.data == canonical.data,
		"One native hit debits four, reduces shared HP from two to one, and preserves all tiles"):
		return false
	var event: Dictionary = events[0]
	return _check(event.get("visual_status") == "closed_contact" and int(event.marks_after) == int(event.marks_before) + 1,
		"Actual first eligible or collision strike emits exactly one mark at visible contact")
