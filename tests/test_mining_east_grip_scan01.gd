extends "res://tests/test_mining_scan_east_remaining01.gd"

const EAST_GRIP_NATIVE_PINS := {
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/source.png": "52e90122384045f69e01f1b964dead1e13a5866b7bd2647e2c35f18722e63e21",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/variant_pending01.json": "a9e676e6f96746904028e31a83904b2df5a9dfdf49680712efeaa01880ff7355",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png": "71fcf8278516bcce2652b17aee14b08e3ba4008259384625929ea8c5a8684303",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/variant_pending01.json": "faa3b18fe9c186b3ab37cc4e16f3f556e55867db3ca643b9480c31175dead45c",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_contact_pilot01/east_contact_pilot01.json": "041d8f69ed4fa1e23736bdb2d98c37d864721963aaf5a52e5f60dcdeb8a6dc32",
	"res://docs/evidence/e1_sword_full_gate/local_sword_release01.json": "f683eacb0d812e5ed767e30212c163ae6dd4223323679d056031866855825999",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/paired_native01.zip": "0d3f8caf4397ed57c6b88de9a4dab4d021a4aa4240a4c171d7b1c28d3a3faad8",
	"res://docs/evidence/e1_mining_E_lane_20261111/copper_upper_face01/native_remaining01.zip": "68f37e9c67dc813b885818d94704ec903f8d54c31a5ba1efb01f269bc577ba32",
	"res://docs/evidence/e1_mining_E_lane_20261111/copper_upper_face01/native_color03.zip": "16250db520b090faf6149d636df3b55f265d6666b545304e82e466eb8f35ae07",
	"res://tests/east_grip_presentation01.gd": "43797789cc7775f44b781da8a4db807af4c3b729014486c872431e7a780cff9c",
	"res://tests/review_main_mining_east_grip01.gd": "940a8f7408379ffdec6f377bd8bc7c72e95c26c0ac81368ec571464efc235f44",
	"res://tests/test_mining_scan_east_remaining01.gd": "a8a40550b96deb8a9add0b0a85c64ef000f0b9d2ad2344b36de9515126ca4978",
	"res://scripts/main.gd": "a40672cf1a2b7fa3bab95fda50d009609a7bccbb57c3a2b73f8a21a564fef4a9",
	"res://assets/art/rigid_actions_v1/sword/publication.json": "065ed2aad26eb5074eac71d3772fc64e37b815ae4985e1db18a3908d8e7f3f91",
	"res://tools/test.ps1": "14c1e50c30ebc33e153ff0155020f31437b4a28816b2a7e04287022d90d8611f",
	"res://scripts/touch_controls.gd": "4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c",
	"res://project.godot": "5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06"
}

## Shared archived comparison. A source verdict never mutates work-cell selection.
const EAST_PILOT_MAIN := "res://tests/review_main_mining_east_grip01.gd"
const EAST_PILOT_RECEIPT := "res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_contact_pilot01/east_contact_pilot01.json"
const EAST_REMAINDER_ARCHIVE := "res://docs/evidence/e1_mining_E_lane_20261111/copper_upper_face01/native_remaining01.zip"
const EAST_CONTROL_ARCHIVE := "res://docs/evidence/e1_mining_E_lane_20261111/copper_upper_face01/native_color03.zip"
const EAST_PAIRED_ARCHIVE := "res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/paired_native01.zip"
const EAST_PILOT_SMALL_SOURCE := "res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/source.png"
const EAST_PILOT_LARGE_SOURCE := "res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png"
var east_grip_scope := ""
var east_grip_expected: Array = []
var east_grip_shifts: Dictionary = {}

func _run() -> void:
	east_grip_scope = OS.get_environment("LUNAVALE_MINING_EAST_PILOT_SCOPE")
	if east_grip_scope not in ["remaining", "control", "paired"]:
		push_error("East review scope must be remaining, control or paired")
		quit(2)
		return
	await super._run()

func _review_main_path() -> String:
	return EAST_PILOT_MAIN

func _create_main() -> bool:
	if not await super._create_main():
		return false
	return _check(main.configure_east_grip_review(), "Signed private E source and registered geometry compile")

func _load_east_pilot_archive() -> bool:
	var receipt: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EAST_PILOT_RECEIPT))
	var key := "small" if size == Vector2i.ONE else "large"
	for row: Dictionary in receipt.assets[key].changed_presentation:
		east_grip_shifts["%s:%d" % [row.case, int(row.step)]] = row.shift
	var subject := "single" if size == Vector2i.ONE else east_row
	var archive := EAST_REMAINDER_ARCHIVE
	var member := subject + "_" + east_set + "/native/report01.json"
	if east_grip_scope == "control":
		if not _check(size == Vector2i(2, 2) and east_set == "critical", "Signed original 2x2 control routes"):
			return false
		archive = EAST_CONTROL_ARCHIVE
		member = east_row + "/report01.json"
	elif east_grip_scope == "paired":
		archive = EAST_PAIRED_ARCHIVE
		member = "east_" + key + "/native/report01.json"
	var reader := ZIPReader.new()
	if not _check(reader.open(archive) == OK, "Open pinned archive for the selected E scope"):
		return false
	var prior: Variant = JSON.parse_string(reader.read_file(member).get_string_from_utf8())
	reader.close()
	if not _check(prior is Dictionary and prior.get("restored", false) and prior.cases.size() == 3,
		"Three previous E paths with isolated progress"):
		return false
	east_grip_expected = prior.cases
	return true

func _expected_east_shift(name: String, step: int) -> Vector2:
	var raw: Array = east_grip_shifts.get("%s:%d" % [name, step], [0, 0])
	return Vector2(float(raw[0]), float(raw[1]))

func _east_grip_vector(raw: Array) -> Vector2:
	return Vector2(float(raw[0]), float(raw[1]))

func _validate_east_pilot_row(row: Dictionary) -> bool:
	var old: Dictionary = east_grip_expected[HOLDOUT_STANCES.find(probe_condition)]
	if not _check(row.samples.size() == old.samples.size(), "Original E number of sampled native steps"):
		return false
	var changes := 0
	var translated := 0
	for i: int in range(row.samples.size()):
		var sample: Dictionary = row.samples[i]
		var before: Dictionary = old.samples[i]
		var original_admission: bool = before.get("admitted", before.get("preview_occupies", false))
		var expected_shift := _expected_east_shift(old.case, int(before.step))
		if not _check(_east_grip_vector(sample.feet).distance_to(_east_grip_vector(before.feet)) < .002
			and str(sample.selected.reached) == str(before.selected.reached) and sample.admitted == original_admission
			and sample.collision == before.collision, "Original E feet, cell, admission and collision"):
			return false
		if not _check(_east_grip_vector(sample.pilot_shift) == expected_shift and sample.admitted == (sample.gap == 0.0),
			"Native revised source and K2 projection reproduce expected contact"):
			return false
		sample["archived_gap"] = before.gap
		changes += int((sample.gap == 0.0) != (before.gap == 0.0))
		translated += int(expected_shift != Vector2.ZERO)
	row["east_grip_changed_optical_count"] = changes
	row["east_grip_shifted_pose_count"] = translated
	return true

func _block_remaining(row: Dictionary, reason: String) -> bool:
	var old: Dictionary = east_grip_expected[HOLDOUT_STANCES.find(probe_condition)]
	if not _check(east_grip_scope == "remaining" and old.status == "blocked_context" and old.reason == reason
		and row.samples.size() == old.samples.size(), "Original blocked context is reproduced and remains a coverage gap"):
		return false
	return super._block_remaining(row, reason)

func _validate_east_pilot_pair(record: Dictionary) -> bool:
	var i := HOLDOUT_STANCES.find(probe_condition)
	var old: Dictionary = east_grip_expected[i]
	var case_key := "east_small" if size == Vector2i.ONE else "east_large"
	var expected_shift := _expected_east_shift(case_key, i + 1)
	if not _check(record.signed_face_relative == old.signed_face_relative
		and _east_grip_vector(record.actual_face_relative).distance_to(_east_grip_vector(old.actual_face_relative)) < .002
		and record.reached_relative == old.reached_relative and record.selection_admits == old.selection_admits,
		"Original matched E feet, cell and admission"):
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

func _load_freeze8() -> bool:
	# Same finalized Net03 branch as west_faces02; this draft has no staging fallback.
	if not _check(FileAccess.get_sha256(GATE03) == GATE03_SHA
		and FileAccess.get_sha256(FREEZE8) == CORE_SHA and FileAccess.get_sha256(HEAD_FREEZE) == PILOT_SHA,
		"Committed Net03 receipt and original mining closures"):
		return false
	var gate: Variant = JSON.parse_string(FileAccess.get_file_as_string(GATE03))
	if not _check(gate is Dictionary and gate.get("schema") == "lv_net_retake_local_release03"
		and gate.get("passed", false) and gate.get("local_normal_selected", false)
		and gate.get("combined_Main") == RELEASE_MAIN and gate.get("rod_pointer_sha256") == ROD_RELEASE
		and gate.get("net_pointer_sha256") == NET03 and gate.get("net_profile_sha256") == NET_PROFILE03
		and int(gate.get("native_suites", 0)) == 84 and gate.get("normal_smoke", {}).has("north")
		and gate.get("normal_smoke", {}).has("south"), "Finalized Net03 release with both native smoke witnesses"):
		return false
	var core: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE8))
	var pilot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HEAD_FREEZE))
	expected_pins8 = core.pins.duplicate(true)
	expected_pins8.merge(pilot)
	expected_pins8.merge({FREEZE8: CORE_SHA, HEAD_FREEZE: PILOT_SHA, GATE03: GATE03_SHA,
		"res://scripts/main.gd": RELEASE_MAIN, "res://assets/art/rod_actions_v1/publication.json": ROD_RELEASE,
		"res://assets/art/net_actions_v1/publication.json": NET03,
		"res://assets/art/net_actions_v1/vertical_retake_candidate03.json": NET_PROFILE03,
		"res://tools/test-rod-net-release-v12.ps1": "1163e45c0e31b20656ee09436edb3a58f687857e95cd2cf4c93ba887d7b9331d",
		"res://tools/test.ps1": "9f562e1cabec60ddab42109310ceef9859b46ae514f4c779c9d61240e4238436",
		"res://tests/review_main_head_cell_east_lanes01.gd": "b66cd1218da7185cfc19b5165197a1bbc17f330852b5b9e156d3ab6ce5bc9266",
		"res://tests/test_mining_scan_published_four01.gd": "9ee2d8f1b74693f457d9f3074309ea22803025f83cf78fa1228b76fbd03385c6",
		PRIOR_HOLDOUT: PRIOR_HOLDOUT_SHA, UPPER03: UPPER03_SHA, CROWN_AUDIT: CROWN_AUDIT_SHA,
		LANE_FIXTURE: LANE_FIXTURE_SHA, FACE_VARIANT: FACE_VARIANT_SHA,
		FACE_SOURCE: FACE_SOURCE_SHA, PRIOR_FACE: PRIOR_FACE_SHA}, true)
	expected_pins8.merge(EAST_GRIP_NATIVE_PINS, true)
	var own_path: String = get_script().resource_path
	expected_pins8[own_path] = FileAccess.get_sha256(own_path)
	for path: String in expected_pins8:
		if not _check(not str(expected_pins8[path]).is_empty()
			and FileAccess.get_sha256(path) == str(expected_pins8[path]), "Pinned East remainder source: " + path):
			return false
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LANE_FIXTURE))
	for path: String in fixture.source_hashes:
		var pin: String = fixture.source_hashes[path]
		if not _check(FileAccess.get_sha256(path) == pin, "Literal pose layer: " + path):
			return false
		expected_pins8[path] = pin
	crown_audit = JSON.parse_string(FileAccess.get_file_as_string(CROWN_AUDIT))
	var audit_pins: Dictionary = crown_audit.source_hashes
	return _check(audit_pins.get("fixture01.json") == LANE_FIXTURE_SHA and audit_pins.get("source.png") == FACE_SOURCE_SHA
		and audit_pins.get("variant_pending01.json") == FACE_VARIANT_SHA
		and crown_audit.has("crown02_stop_x_minus9_incomplete"), "Diagnostic design refers to exact existing poses and facet02") and _load_east_pilot_archive()

func _case8(row: Dictionary) -> bool:
	# Do not use the upper03 critical-only assertions or rewrite a requested lane to make contact.
	var phases: Dictionary = HOLDOUT_POSES if east_grip_scope == "control" else REMAINING_PHASES
	var lane: float = phases[east_set][HOLDOUT_STANCES.find(probe_condition)]
	var row_name := "single" if size == Vector2i.ONE else east_row
	row.case = "east_remaining_%s_%s_%dx%d_%d_y%+.2f" % [east_set, row_name, size.x, size.y, rate, lane]
	row.direction = view
	row["east_row"] = row_name
	row["requested_phase"] = lane
	# The synthetic stop-X rows are provenance, not an oracle for live footsteps.
	var audit_row := "1x1_row1" if size == Vector2i.ONE else "2x2_row1" if east_row == "top" else "2x2_row2"
	var prior_findings: Dictionary = {}
	for model: String in ["discrete_pose", "heldout_pose"]:
		for finding: Dictionary in crown_audit.crown02_stop_x_minus9_incomplete[model][audit_row]:
			if is_equal_approx(float(finding.phase_y), lane):
				prior_findings[model] = finding
	row["synthetic_stop_x_minus9_findings"] = prior_findings
	row["samples"] = []
	row["action_executed"] = false
	var counts := {"empty_clear": 0, "admitted_closed": 0, "admitted_gap": 0,
		"touch_without_admission": 0, "invalid_optics": 0}
	row["counts"] = counts
	if not await _create_main() or not await _start_private_story("east_remainder_" + str(current_case)):
		return false
	if not _check(game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false), "Original isolated V2 mine"):
		return false
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	if not _check(_in_floor() and main.world.data == canonical.data and main.east_source_valid, "Unchanged floor and existing East poses"):
		return false
	var ore_count := 0
	for candidate: Dictionary in main.world.resources:
		ore_count += int(candidate.kind == "copper" and Grid.footprint(candidate).size == size)
	row["generated_candidate_count"] = ore_count
	if not _check(ore_count > 0, "Requested generated copper exists"):
		return false
	# Same deterministic route choice as the ancestor, before phase, preview or optical measurement.
	var route := _find_route()
	row["route"] = route
	if route.is_empty():
		return _block_remaining(row, "no_existing_two_tile_approach_for_declared_row")
	if not _check(route.step == Vector2i.RIGHT, "Requested eastward heading"):
		return false
	var ore: Dictionary = route.ore
	ore_id = ore.id
	ore_origin = ore.tile_origin
	neighbors_before = _neighbors()
	var footprint: Rect2i = Grid.footprint(ore)
	var geometry: Dictionary = main.tile_resource_pose(ore)
	var surface: Dictionary = main._sw_surface(geometry)
	row["ore"] = ore_id
	row["footprint"] = [footprint.position.x, footprint.position.y, size.x, size.y]
	row["surface_source"] = geometry.get("source")
	row["surface_sha256"] = surface.get("source_sha256")
	if not _check(geometry.get("valid", false) and geometry.get("source") == surface.get("source")
		and (geometry.get("source") == (EAST_PILOT_SMALL_SOURCE if size == Vector2i.ONE else EAST_PILOT_LARGE_SOURCE)) and _unchanged_remaining(),
		"Small stock source or exact 2x2 facet02, unchanged original tile ownership"):
		return false
	var start := Grid.center(route.far) + Vector2(0, lane)
	row["requested_start"] = [start.x, start.y]
	row["foot_seam_world_y"] = start.y - lane - 16.0 if lane < 0.0 else start.y - lane + 16.0
	if not main.world.walkable(start):
		row["start_walkable_without_subject_ore"] = main.world.walkable(start, ore_id)
		return _block_remaining(row, "requested_lane_start_physically_blocked")
	if not await _walk_to_phase(start):
		row["failed_start_feet"] = [main.hero.x, main.hero.y]
		row["driver_failures"] = driver.failures.duplicate()
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool == 3 and game.equipment == 0, "Real starter pickaxe slot"):
		return false
	_scan_remaining(row, route, ore, geometry, start)
	if not _unchanged_remaining():
		return false
	if not _check(int(counts.invalid_optics) == 0 and int(row.invalid_prior_readbacks) == 0
		and int(row.wrong_pose_or_lane_steps) == 0 and int(row.invalid_selector_steps) == 0,
		"Both readbacks valid, precise requested phase and existing band, genuine selector"):
		return false
	if row.get("collision_kind") == "other_physical_blocker":
		return _block_remaining(row, "physical_obstruction_before_subject_ore")
	if not _check(row.get("collision_kind") == "subject_ore" and main.actor_direction(main.facing) == view,
		"Actual input reached declared subject ore, without modal/floor interruption"):
		return false
	row.status = "recorded"
	row["completed"] = true
	return _validate_east_pilot_row(row)

func _scan_remaining(row: Dictionary, route: Dictionary, ore: Dictionary, geometry: Dictionary, start: Vector2) -> void:
	driver.dt = 1.0 / rate
	var full_step := Vector2.RIGHT * float(main.WALK_SPEED) * float(driver.dt)
	var counts: Dictionary = row.counts
	var samples: Array = row.samples
	var target_band := "high" if float(row.requested_phase) < -3.0 else "low" if float(row.requested_phase) > 3.0 else "center"
	row["expected_band"] = target_band
	row["first_admission_step"] = -1
	row["first_touch_step"] = -1
	row["invalid_prior_readbacks"] = 0
	row["wrong_pose_or_lane_steps"] = 0
	row["invalid_selector_steps"] = 0
	row["collision_kind"] = "not_reached"
	driver.steer(Vector2.RIGHT)
	for tick: int in range(1, ceili(1.2 * rate) + 1):
		var before: Vector2 = main.hero
		driver.step()
		var feet: Vector2 = main.hero
		if not _in_floor() or main.ui.modal:
			row["collision_kind"] = "interrupted"
			break
		var prepared: Dictionary = main._published_contact_pose()
		var pilot_shift: Vector2 = prepared.get("east_grip_shift", Vector2.INF)
		var selection: Dictionary = main.mining_head_cell_snapshot()
		var preview: Dictionary = main.mining_preview()
		var optical: Dictionary = main.bevel_optical(ore)
		var admitted: bool = preview.get("resource_id") == ore_id
		var valid: bool = optical.get("valid", false)
		var touch: bool = valid and optical.get("nearest_gap") == 0.0
		var prior: Dictionary = _prior_optical(geometry, feet) if size == Vector2i(2, 2) else {}
		var kind := "invalid_optics"
		if valid:
			kind = ("admitted_closed" if touch else "admitted_gap") if admitted else ("touch_without_admission" if touch else "empty_clear")
		counts[kind] = int(counts[kind]) + 1
		if admitted and int(row.first_admission_step) < 0:
			row["first_admission_step"] = tick
		if touch and int(row.first_touch_step) < 0:
			row["first_touch_step"] = tick
		var phase := fposmod(feet.y, 32.0) - 16.0
		var band: String = main.east_band(feet)
		var foot_cell: Vector2i = Grid.cell_at(feet)
		row["wrong_pose_or_lane_steps"] += int(absf(feet.y - start.y) > LANE_EPSILON
			or band != target_band or foot_cell.y != int(route.cell.y))
		row["invalid_selector_steps"] += int(not selection.get("accepted", false)
			or selection.get("east_band") != band or (admitted and not Grid.footprint(ore).has_point(selection.get("reached", Vector2i(-1, -1)))))
		row["invalid_prior_readbacks"] += int(size == Vector2i(2, 2) and not prior.get("valid", false))
		var stopped := (feet - before).distance_to(full_step) > .001
		var next_feet := before + full_step
		var blocked_full: bool = stopped and not main.world.walkable(next_feet)
		var cleared_without_ore: bool = stopped and main.world.walkable(next_feet, ore_id)
		if stopped:
			row["collision_kind"] = ("subject_ore" if cleared_without_ore else "other_physical_blocker") if blocked_full else "unexplained_partial_step"
		samples.append({"step": tick, "feet": [feet.x, feet.y], "feet_tile": [foot_cell.x, foot_cell.y],
			"x_from_ore_left_tile": feet.x - float(ore_origin.x) * 32.0, "phase": phase, "band": band,
			"pilot_shift": [pilot_shift.x, pilot_shift.y],
			"selected": selection, "preview_resource_id": preview.get("resource_id"), "admitted": admitted,
			"gap": optical.get("nearest_gap"), "valid": valid, "visible_steel_pixels": optical.get("visible_after_own_actor"),
			"classification": kind, "witness_kind": optical.get("witness", {}).get("kind"),
			"prior_source_gap": prior.get("nearest_gap"),
			"collision": stopped, "would_walk_full_step": not blocked_full,
			"blocked_step_walkable_without_subject_ore": cleared_without_ore})
		if stopped:
			break
	driver.release_all()
	driver.step()

func _finish8() -> void:
	await _destroy_main()
	var restored := false
	if owns_override:
		restored = game.unpack(old_pack)
		game.save_override = old_override
		_check(restored and str(game.save_override) == old_override, "Private progress restored")
	var after := _hashes()
	if not source_before.is_empty():
		_check(after == source_before, "Frozen original and private inputs preserved")
	var expected := 3 if only60 else 9
	var recorded := 0
	var blocked := 0
	var discordant_samples := 0
	for row: Dictionary in planned8:
		recorded += int(row.status == "recorded")
		blocked += int(row.status == "blocked_context")
		var counts: Dictionary = row.get("counts", {})
		discordant_samples += int(counts.get("admitted_gap", 0)) + int(counts.get("touch_without_admission", 0))
	var collected := failures.is_empty() and planned8.size() == expected and recorded + blocked == expected
	var passed := collected and restored and discordant_samples == 0
	var out := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if out == null:
		quit(2)
		return
	out.store_string(JSON.stringify({"schema": "lv_east_grip_pilot_scan01", "passed": passed,
		"collection_completed": collected, "coverage_complete": recorded == expected,
		"comparison_scope": east_grip_scope, "recorded": recorded, "blocked": blocked,
		"discordant_samples": discordant_samples, "expected": expected, "checks": checks, "failures": failures,
		"pose_policy": "literal discrete high/center/low, not the synthetic heldout curve",
		"scope": "Headless native input approach and source-raster readback only; no strikes, publication or art approval",
		"synthetic_design_input": CROWN_AUDIT, "synthetic_design_sha256": CROWN_AUDIT_SHA,
		"sources_before": source_before, "sources_after": after, "restored": restored,
		"cases": planned8, "normal_publication": false}, "\t", true, true))
	out.close()
	print("EAST REMAINDER | recorded=%d blocked=%d discordances=%d checks=%d failures=%d" %
		[recorded, blocked, discordant_samples, checks, failures.size()])
	quit(0 if passed else 1)

