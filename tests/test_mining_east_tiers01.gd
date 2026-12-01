extends "res://tests/test_mining_east_grip_paired01.gd"

const EAST_TIER_NATIVE_PINS := {
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_grip_native_sources01.json": "4f11db11a73a060180c6d23e5321c29aa97044852cb11962acf3e3e97c57e0fa",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_grip_ramp_gpu_sources01.json": "035adf2c85673e61f526e594a4dfbed88e6615db21abea2676218cef7cc18e4f",
	"res://docs/evidence/e1_discovery_next_gate/local_wayfinding_release01.json": "e905346ca80f0f490f8558a243d1b60630d0897d57cec42f3cd226a2a7f50baf",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_tiers01/east_tier_geometry01.json": "5b256cbde695c2c410de338559a3402e0f986542c2eecbe46cab1a9c1e2c30df",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_contact_pilot01/native_east_contact01.json": "28f7204f2169dc27572a948a20b0081fb134b3fd5b2980920ece2ef2823bda0a",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_contact_pilot01/east_ramp_native01.json": "f33cb970ee3bb26e7dc477c604e1399fa6bdbf7079fb02535781d20f19739607",
	"res://scripts/main.gd": "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26",
	"res://tools/test.ps1": "43f17af5d08a34e0534ece95ef94523f27b99d8d2ab0d7ee5b5e4af876869e2f",
	"res://project.godot": "5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06",
	"res://scripts/dungeon_landmarks.gd": "2b4f92de9c03f35147a7da674e4f40b8d70cb5ec5bae5f115194a1eea90134ef",
	"res://scripts/world.gd": "0afd5a481d0d4021fbdd786acb9180f187056af6e1e3c27d3560b823f4db7f27",
	"res://tests/review_main_mining_east_tiers01.gd": "82e6483f835f90d663582b79955947469644ea0f47eefd396714f1cf71a7fb30",
	"res://tests/east_grip_presentation01.gd": "43797789cc7775f44b781da8a4db807af4c3b729014486c872431e7a780cff9c",
	"res://tests/review_main_mining_east_grip01.gd": "940a8f7408379ffdec6f377bd8bc7c72e95c26c0ac81368ec571464efc235f44",
	"res://tests/test_mining_east_grip_scan01.gd": "7edcd767abb639e9b90c01c90275070a7b6b2df14280420bc3a82cbd799a4e3e",
	"res://tests/test_mining_east_grip_paired01.gd": "b748f8faeb58cd1832b43109728f1256b195c8eadf22d85fd63e76919f822aa0",
	"res://tests/east_grip_ramp01.gd": "2c02204de075ddb7374f01aeda0014dda01822ef2f2da5062bb17ad70fe76463",
	"res://tests/review_main_mining_east_ramp01.gd": "7af9190828c68e3b80437038ba151b40c8d78b1bf67064d3d575ac2fea1807dc",
	"res://assets/art/action_v6/mining_east_physical_repair01/tool02/native_sources01/east-physical02/full.png": "4cbf58068a49bf8e221dde9145617fea0565c4b2154199cf4398962193786313",
	"res://assets/art/action_v6/mining_lunavale_tiers03/E/native_sources01/e-copper03/full.png": "614dde8df148361d7513b571c3a1a203800c1d29c7b8529fa95f95ebc56626f1",
	"res://assets/art/action_v6/mining_lunavale_tiers03/E/native_sources01/e-iron03/full.png": "d5d919b5653bdc77e591ea312049559051cf332511539fbbe4f751b8f54b840f",
	"res://assets/art/action_v6/mining_lunavale_tiers03/E/native_sources01/e-lunar03/full.png": "91d20038ed62214f34d12f3fd598455df1c22d6c3fe390871c2e09fe8e02de18",
	"res://assets/art/action_v6/private_east_grip_ramp01/K0_palmas_descida.png": "dc1b7aadd75d7c5332fb8f378e6cbfab29009e4f95cda5952432dc8bf3b83a31"
}

## Isolated, headless tier matrix on the normal wayfinding scene.
const EAST_TIER_MAIN := "res://tests/review_main_mining_east_tiers01.gd"
const MATERIALS_EAST := ["starter", "copper", "iron", "lunar"]
const COSTS_EAST := [{"copper":5,"wood":4}, {"iron":6,"wood":6}, {"crystal":8,"gear":2}]
const STANCES_EAST := ["free", "admitted", "collision"]
var tier_east := -1
var east_tier_rows: Array[Dictionary] = []
var requested_tier_cases := 0

func _review_main_path() -> String:
	return EAST_TIER_MAIN

func _run() -> void:
	var options := OS.get_cmdline_user_args()
	for arg: String in options:
		if arg == "--only-60":
			only60 = true
		elif arg.begins_with("--evidence-root="):
			output_root = arg.trim_prefix("--evidence-root=")
		else:
			push_error("Headless tier matrix accepts only --only-60 and --evidence-root")
			quit(2)
			return
	var footprint := OS.get_environment("LUNAVALE_MINING_REVIEW_FOOTPRINT")
	tier_east = MATERIALS_EAST.find(OS.get_environment("LUNAVALE_MINING_REVIEW_EAST_MATERIAL"))
	if DisplayServer.get_name() != "headless" or footprint not in ["1x1", "2x2"] or tier_east < 0 \
		or not output_root.begins_with("res://test-results/") or output_root.contains("..") \
		or output_root.contains(char(92)) or DirAccess.dir_exists_absolute(output_root):
		push_error("Choose a material, footprint and new headless evidence root")
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output_root) != OK:
		quit(2)
		return
	view = "right"
	size = Vector2i.ONE if footprint == "1x1" else Vector2i(2, 2)
	east_row = "bottom"
	east_set = "critical"
	east_grip_scope = "paired"
	game = root.get_node_or_null("Game")
	if not _check(game != null and str(game.save_override).is_empty(), "No competing progress owner"):
		await _finish_east_tier()
		return
	old_override = str(game.save_override)
	old_pack = game.pack().duplicate(true)
	if not _load_freeze8():
		await _finish_east_tier()
		return
	source_before = _hashes()
	owned_root = "user://east_tier_matrix_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not _check(DirAccess.make_dir_recursive_absolute(owned_root) == OK, "Fresh private progress root"):
		await _finish_east_tier()
		return
	owns_override = true
	var rates: Array[int] = [60]
	if not only60:
		rates.assign([30, 60, 144])
	requested_tier_cases = rates.size() * STANCES_EAST.size()
	for hz: int in rates:
		rate = hz
		for stance: String in STANCES_EAST:
			var directory := "%s/%d_%s" % [owned_root, hz, stance]
			if not _check(DirAccess.make_dir_recursive_absolute(directory) == OK, "Private tier case save"):
				break
			game.save_override = directory + "/state.json"
			current_case = east_tier_rows.size()
			if not await _east_tier_case(stance):
				break
			await _destroy_main()
		if not failures.is_empty():
			break
	await _finish_east_tier()

func _create_main() -> bool:
	if not await super._create_main():
		return false
	return _check(main.east_tiers_ready and main.east_tier_tools.size() == 4 and main.configure_east_grip_ramp(),
		"Signed East frame, four literal atlases and timed grip ramp")

func _upgrade_east_tier() -> bool:
	for index: int in range(tier_east):
		var price := 100 * (index + 1)
		var id := "review:east_tiers:%d:%d" % [current_case, index]
		var result: Dictionary = game.grant_reward(id, {"source":"story", "items":COSTS_EAST[index], "money":price}, false)
		var money: int = game.money
		if not _check(result.get("success", false) and game.upgrade() and game.equipment == index + 1 and game.money == money - price,
			"Use the genuine upgrade transaction on the isolated profile"):
			return false
	return _check(game.equipment == tier_east, "Correct actual material selected")

func _east_tier_case(stance: String) -> bool:
	var row := {"stance":stance,"rate":rate,"tier":tier_east,"material":MATERIALS_EAST[tier_east],"footprint":[size.x,size.y],"completed":false}
	east_tier_rows.append(row)
	if not await _create_main() or not await _start_private_story("east_tier_%d_%s" % [rate, stance]) or not _upgrade_east_tier():
		return false
	if not _check(game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false), "Existing isolated V2 mine"):
		return false
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	var route := _find_route()
	var ore_id_expected := "ore:1:1:false:0" if size == Vector2i.ONE else "ore:1:1:false:7"
	if not _check(not route.is_empty() and route.ore.id == ore_id_expected and _in_floor() and main.world.data == canonical.data,
		"Real East generated copper lane and initial HP"):
		return false
	var ore: Dictionary = route.ore
	ore_id = ore.id
	ore_origin = ore.tile_origin
	neighbors_before = _neighbors()
	if not _check(game.get_resource_hp(ore_id, 2) == 2 and _footprint_count(ore_id) == size.x * size.y, "HP2 and complete footprint"):
		return false
	var hit := stance != "free"
	var relative := Vector2(-16.6812134, -9.8424377) if size == Vector2i.ONE else Vector2(-16.75, -10.35)
	if not hit:
		relative = Vector2(-16.75, -10.35) if size == Vector2i.ONE else Vector2(-18.25, -10.35)
	var start := Grid.center(route.far) + Vector2(0, relative.y)
	var goal := Vector2(float(ore_origin.x) * 32.0, Grid.center(route.cell).y) + relative
	if not await driver.walk_to(start, 2.0) or not _pair_walk_axis(start.y, true):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool == 3 and game.equipment == tier_east, "Actual key switches to the equipped pickaxe") or not _pair_walk_axis(goal.x, false):
		return false
	if stance == "collision" and not _east_tier_collision():
		return false
	var feet: Vector2 = main.hero
	var selection: Dictionary = main.mining_head_cell_snapshot()
	var optics: Dictionary = main.bevel_optical(ore)
	row.merge({"ore":ore_id,"feet":feet,"selection":selection,"initial_gap":optics.get("nearest_gap"),"approach_shift":relative})
	if not _check(selection.get("accepted", false) and selection.origin == feet and (main.mining_preview().get("resource_id") == ore_id) == hit
		and optics.get("valid", false) and (optics.get("nearest_gap") == 0.0) == hit, "Same cell authority and physical contact at the chosen native feet"):
		return false
	var result := await _east_tier_strike(hit)
	if result.is_empty():
		return false
	row["first_gesture"] = result
	if hit and tier_east == 0:
		var depletion := await _east_tier_strike(true)
		if depletion.is_empty():
			return false
		row["starter_second_hit"] = depletion
	if hit:
		if not _check(game.get_resource_hp(ore_id, 2) == 0 and _footprint_count(ore_id) == 0,
			"Depletion releases the exact native footprint"):
			return false
		var after_removal := await _east_tier_strike(false)
		if after_removal.is_empty():
			return false
		row["after_depletion_empty"] = after_removal
	if not _check(_neighbors() == neighbors_before and main.world.data == canonical.data, "Other tiles and ore remain exact"):
		return false
	if stance == "collision" and rate == 60 and not await _east_tier_continue(row):
		return false
	row["completed"] = true
	return true

func _east_tier_collision() -> bool:
	driver.dt = 1.0 / rate
	var step := Vector2.RIGHT * float(main.WALK_SPEED) * float(driver.dt)
	var at_ore := false
	driver.steer(Vector2.RIGHT)
	for i: int in range(ceili(.6 * rate)):
		var before: Vector2 = main.hero
		driver.step()
		if (main.hero - before).distance_to(step) > .001:
			at_ore = not main.world.walkable(before + step) and main.world.walkable(before + step, ore_id)
			break
	driver.release_all()
	driver.step()
	return _check(at_ore and _in_floor() and main.facing == Vector2.RIGHT, "Real path stops on this ore collision")

func _east_tier_strike(hit: bool) -> Dictionary:
	var hp_before: int = game.get_resource_hp(ore_id, 2)
	var copper_before: int = game.count("copper")
	var xp_before: int = game.skills.get("mining", 0)
	var events_before: int = main.contact_fx_snapshot().events.size()
	driver.dt = 1.0 / rate
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	var power: int = main.pending_tool_action.get("strength", -1)
	if not _check(Intent.validate(intent) and intent.tier == tier_east and intent.heading == Vector2.RIGHT and power == 1 + tier_east,
		"Real Space captures material and damage before contact"):
		return {}
	var keys := {}
	var debit := 0.0
	var consumed := 0
	var previous := Vector2.ZERO
	for tick: int in range(ceili(.475 * rate) + 3):
		var pending: bool = not main.pending_tool_action.is_empty()
		var expected: float = _expected_energy_after_tick(driver.dt)
		driver.step()
		debit += expected - float(game.energy)
		consumed += int(pending and main.pending_tool_action.is_empty())
		var pose: Dictionary = main.east_tier_visual_readback()
		var shift: Vector2 = pose.shift
		var difference := (shift - previous).abs()
		if not _check(pose.valid and difference.x <= 1.0 and difference.y <= 1.0 and main.hero == intent.origin,
			"Ramped presentation stays at the original feet and within one extra pixel per frame"):
			return {}
		previous = shift
		if not pose.active:
			continue
		var sources: Array = pose.gear_sources
		if not _check(pose.tier == tier_east and sources.size() == 1 and sources[0] == main.east_tier_paths[tier_east]
			and float(pose.primary_error) <= 2.0 and (int(pose.key) == 4 or float(pose.secondary_error) <= 2.0),
			"Each key uses the captured atlas and active grip anchors: " + str(pose)):
			return {}
		if not keys.has(int(pose.key)):
			keys[int(pose.key)] = pose
	var hp_after: int = game.get_resource_hp(ore_id, 2)
	var expected_hp := maxi(0, hp_before - power) if hit else hp_before
	var depleted := hit and expected_hp == 0
	var events: Array = main.contact_fx_snapshot().events.slice(events_before)
	if not _check(keys.size() == 5 and consumed == 1 and main.pending_tool_action.is_empty() and main.tool_action_timer <= 0.0,
		"Native action reaches all five keys, resolves once and returns to rest"):
		return {}
	if not _check(hp_after == expected_hp and is_equal_approx(debit, 4.0 if hit else 0.0)
		and game.count("copper") - copper_before == int(depleted) and int(game.skills.get("mining", 0)) - xp_before == (8 if depleted else 0)
		and events.size() == int(hit), "Only contact changes HP, loot, experience, cost and one effect"):
		return {}
	if hit:
		var event: Dictionary = events[0]
		var witness: Dictionary = event.get("witness", {})
		if not _check(event.get("visual_status") == "closed_contact" and int(event.marks_after) == int(event.marks_before) + 1
			and witness.get("captured_tier") == tier_east and witness.get("display_tier") == tier_east
			and witness.get("gear_source") == main.east_tier_paths[tier_east], "One native K2 surface witness uses the captured atlas"):
			return {}
	return {"intent":intent,"power":power,"HP_before":hp_before,"HP_after":hp_after,"depleted":depleted,
		"cost":debit,"effects":events,"keys":keys,"consumed":consumed}

func _east_tier_continue(row: Dictionary) -> bool:
	var feet: Vector2 = main.hero
	var mine := str(game.current_dungeon_namespace())
	var copper: int = game.count("copper")
	var xp: int = game.skills.get("mining", 0)
	await driver.tap_key(KEY_ESCAPE)
	if not _check(main.ui.screen_id == "pause", "Open actual pause before Save") or not await driver.activate_button("Salvar"):
		return false
	if not _check(game.last_save_result.get("success", false), "Actual isolated save"):
		return false
	var save: String = game.save_override
	var signature := FileAccess.get_sha256(save)
	var saved := FileAccess.open(output_root + "/save_after_collision.json", FileAccess.WRITE)
	if not _check(saved != null and not signature.is_empty(), "Archive the actual isolated Save5 bytes"):
		return false
	saved.store_buffer(FileAccess.get_file_as_bytes(save))
	saved.close()
	await _destroy_main()
	if not await _create_main() or not await driver.activate_button("Continuar"):
		return false
	if not _check(_in_floor() and game.last_load_result.get("success", false) and game.equipment == tier_east
		and str(game.current_dungeon_namespace()) == mine and Vector2(main.hero).distance_to(feet) < .01
		and game.count("copper") == copper and game.skills.get("mining", 0) == xp and game.get_resource_hp(ore_id, 2) == 0
		and _footprint_count(ore_id) == 0 and main.world.data == canonical.data and FileAccess.get_sha256(save) == signature,
		"Continue preserves the material, generated floor, depletion and rewards"):
		return false
	row["continue"] = {"save_sha256":signature,"tier":int(game.equipment),"feet":feet,"mine_namespace":mine}
	return true

func _finish_east_tier() -> void:
	await _destroy_main()
	var restored := false
	if owns_override:
		restored = game.unpack(old_pack)
		game.save_override = old_override
		_check(restored, "Private progress restored")
	var after := _hashes()
	if not source_before.is_empty():
		_check(after == source_before, "All active and archived sources remain exact")
	var completed := 0
	for row: Dictionary in east_tier_rows:
		completed += int(row.completed)
	var passed := restored and failures.is_empty() and requested_tier_cases > 0 and completed == requested_tier_cases
	var report := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if report == null:
		quit(2)
		return
	report.store_string(JSON.stringify({"schema":"lv_east_tier_native01","passed":passed,"restored":restored,
		"checks":checks,"failures":failures,"completed":completed,"expected":requested_tier_cases,
		"cases":east_tier_rows,"sources_before":source_before,"sources_after":after,"normal_publication":false}, "\t", true, true))
	report.close()
	quit(0 if passed else 1)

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
	expected_pins8.merge(EAST_TIER_NATIVE_PINS, true)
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

