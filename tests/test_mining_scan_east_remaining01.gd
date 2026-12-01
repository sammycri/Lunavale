extends "res://tests/test_mining_scan_east_upper_face03.gd"
## Private headless witness. Use in tests/ only after explicit authorization.
## VIEW=right; FOOTPRINT=1x1 with EAST_ROW=bottom (single), or 2x2 top/bottom.
## EAST_HOLDOUT=critical (-10.25/-9.75/-3.5), boundary (-2.5/2.5/3.5),
## or seam (-15.75/13.25/15.75). Start at --only-60 with a new evidence root.
## Never alter Main, pointers, poses, world tiles or progress outside the inherited slot.
const REMAINING_PHASES := {"critical": [-10.25, -9.75, -3.5],
	"boundary": [-2.5, 2.5, 3.5], "seam": [-15.75, 13.25, 15.75]}
const CROWN_AUDIT := "res://docs/evidence/e1_mining_E_lane_20261111/copper_upper_face01/color_review02/east_crown_continuity01.json"
const CROWN_AUDIT_SHA := "3ca6cd6c4af8900785a602ce87a84b7a588a483fed4b250de3a702d5d724b92d"
const UPPER03 := "res://tests/test_mining_scan_east_upper_face03.gd"
const UPPER03_SHA := "aeb56415d10e80414efea8b0fb8078c92c0b544ea5b1be75fbc7922148463665"
const CORE_SHA := "c19a303e2c26cf33bb244111b4c37437704bea3e3d024d81cfe165c383035d30"
const PILOT_SHA := "90b5463af7fcc7d51f46c2588f9476a7247eef8244d6a9f2c6e2918e284153d1"
const GATE03 := "res://docs/evidence/e1_net_retake_release_20261112/local_release_gate03.json"
const GATE03_SHA := "758d6edf7e74edf1c3ef0348c91f2320ace1a3684ebe73d72e093bb6a86099e0"
const NET03 := "3723cd9f4c0697f8de064d37dbae8388a1c3bcc8665ca6007ef42b61f30c27de"
const NET_PROFILE03 := "83346402e89e99ff44a8727c203a8f1642df38b3c145390e3efbf5990cd619a6"
const ROD_RELEASE := "c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7"
const RELEASE_MAIN := "514a4e2232c2d0bc92e024335f5ca946041a9351a65412033be43b7255e1befa"
const LANE_FIXTURE := "res://assets/art/action_v6/mining_east_lane_contact01/contact01/fixture01.json"
const LANE_FIXTURE_SHA := "5aa7c3fed2673ae1e588178ac3cb91f99dc6b8751fc5cf82c5b70ade94859dad"
const LANE_EPSILON := .245

var crown_audit: Dictionary = {}

func _run() -> void:
	if DisplayServer.get_name() != "headless" or "--capture" in OS.get_cmdline_user_args() or (OS.get_environment("LUNAVALE_MINING_REVIEW_FOOTPRINT") == "1x1"
		and OS.get_environment("LUNAVALE_MINING_REVIEW_EAST_ROW") != "bottom"):
		push_error("Headless only; use EAST_ROW=bottom for the one 1x1 row")
		quit(2)
		return
	await super._run()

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
		_review_main_path(): "b66cd1218da7185cfc19b5165197a1bbc17f330852b5b9e156d3ab6ce5bc9266",
		"res://tests/test_mining_scan_published_four01.gd": "9ee2d8f1b74693f457d9f3074309ea22803025f83cf78fa1228b76fbd03385c6",
		PRIOR_HOLDOUT: PRIOR_HOLDOUT_SHA, UPPER03: UPPER03_SHA, CROWN_AUDIT: CROWN_AUDIT_SHA,
		LANE_FIXTURE: LANE_FIXTURE_SHA, FACE_VARIANT: FACE_VARIANT_SHA,
		FACE_SOURCE: FACE_SOURCE_SHA, PRIOR_FACE: PRIOR_FACE_SHA}, true)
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
		and crown_audit.has("crown02_stop_x_minus9_incomplete"), "Diagnostic design refers to exact existing poses and facet02")

func _block_remaining(row: Dictionary, reason: String) -> bool:
	row.status = "blocked_context"
	row["reason"] = reason
	row["completed"] = false
	blocked8.append({"case": row.case, "reason": reason})
	return true

func _unchanged_remaining() -> bool:
	return _check(_in_floor() and not main.ui.modal and main.world.data == canonical.data
		and _neighbors() == neighbors_before and game.get_resource_hp(ore_id, 2) == 2
		and _footprint_count(ore_id) == size.x * size.y and main.pending_tool_action.is_empty()
		and main.contact_fx_snapshot().events.is_empty(), "No swing, unchanged mine, footprint, neighbors and shared HP")

func _case8(row: Dictionary) -> bool:
	# Do not use the upper03 critical-only assertions or rewrite a requested lane to make contact.
	var lane: float = REMAINING_PHASES[east_set][HOLDOUT_STANCES.find(probe_condition)]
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
		and (size == Vector2i.ONE or geometry.get("source") == FACE_SOURCE) and _unchanged_remaining(),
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
	return true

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
	var passed := collected and recorded == expected and discordant_samples == 0
	var out := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if out == null:
		quit(2)
		return
	out.store_string(JSON.stringify({"schema": "lv_east_facet02_remaining_holdouts01", "passed": passed,
		"collection_completed": collected, "recorded": recorded, "blocked": blocked,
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

