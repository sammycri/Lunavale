extends "res://tests/test_mining_head_cell_north_lean01.gd"

const NORTH_SHARED_PINS := {
	"res://docs/evidence/e1_mining_N_lean_20261111/shared01/free_pose01/windup01/body_K0.png": "a9580fa645d3dd03d84bf02230a443883207a0e50d02c17417a45604f8db8de9",
	"res://docs/evidence/e1_mining_N_lean_20261111/shared01/free_pose01/windup01/body_K1.png": "7c3076b1cc5aacf2dc34ac0276b977d012cdd3b9c302c60c0c8d34a64f1afd16",
	"res://tests/review_main_mining_north_windup01.gd": "c97e4f8aed687c79744f015e415d841773c3879171ab5e9a05b06bc36ca0b4d7",
	"res://tests/review_main_mining_north_free01.gd": "621925eda8225957086c7acde402332532d0cfc432956d42486ec68710c2997b",
	"res://docs/evidence/e1_mining_N_lean_20261111/shared01/free_pose01/body_K2_free01.png": "b6afec36ca6b2a98d7522da8e87accf174af3eefaa1c267c9fbb1a8c498544de",
	"res://scripts/main.gd": "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26",
	"res://scripts/dungeon_landmarks.gd": "2b4f92de9c03f35147a7da674e4f40b8d70cb5ec5bae5f115194a1eea90134ef",
	"res://tools/test.ps1": "43f17af5d08a34e0534ece95ef94523f27b99d8d2ab0d7ee5b5e4af876869e2f",
	"res://docs/evidence/e1_discovery_next_gate/local_wayfinding_release01.json": "e905346ca80f0f490f8558a243d1b60630d0897d57cec42f3cd226a2a7f50baf",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/shared_copper01/receipt01.json": "481f7c3405c3c7188f235bc38889d095c82a8f077a449d7f8c93c0300b27b00d",
	"res://docs/evidence/e1_sword_full_gate/local_sword_release01.json": "f683eacb0d812e5ed767e30212c163ae6dd4223323679d056031866855825999",
	"res://scripts/touch_controls.gd": "4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c",
	"res://assets/art/rigid_actions_v1/sword/publication.json": "065ed2aad26eb5074eac71d3772fc64e37b815ae4985e1db18a3908d8e7f3f91",
	"res://assets/art/rod_actions_v1/publication.json": "c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7",
	"res://assets/art/net_actions_v1/publication.json": "3723cd9f4c0697f8de064d37dbae8388a1c3bcc8665ca6007ef42b61f30c27de",
	"res://tests/test_mining_head_cell_north_tiers01.gd": "5776f72ef32ef3895b322baef60bb41663050725ebed710d86f4a5974f6c7c3b",
	"res://tests/test_mining_head_cell_north_lean01.gd": "825e94e7eef3446106877e71c470d1eb072a91be26aa84f89608a97f523f4afc",
	"res://tests/review_main_head_cell_north_tiers01.gd": "a1aae33abae36c2bd494bb7b8acf8b3bee02f4f2c8450108f64c44aad7a55b9b",
	"res://tests/review_main_head_cell_north_lean01.gd": "cf5f2ae6c15bdbe16d37f05d7a60f98b336346bbe4c3f90e14cf52af535d969c",
	"res://docs/evidence/e1_mining_N_lean_20261111/north_tier_source_audit01.json": "7f539769597f0c87a59b50cb76dc242fc2235aa6477befb4193aa664d8ce8dbd",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/source.png": "52e90122384045f69e01f1b964dead1e13a5866b7bd2647e2c35f18722e63e21",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/variant_pending01.json": "a9e676e6f96746904028e31a83904b2df5a9dfdf49680712efeaa01880ff7355",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png": "71fcf8278516bcce2652b17aee14b08e3ba4008259384625929ea8c5a8684303",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/variant_pending01.json": "faa3b18fe9c186b3ab37cc4e16f3f556e55867db3ca643b9480c31175dead45c",
	"res://tests/review_main_mining_north_shared01.gd": "f24e03b84c278f6910a8a6156d9638823be14898b2bc1b5d8a22839ea18a086d",
}
## A material per run, three real approach stances, isolated Save5 evidence.
const TIER_REVIEW := "res://tests/review_main_mining_north_windup01.gd"
const TIER_REVIEW_SHA := "c97e4f8aed687c79744f015e415d841773c3879171ab5e9a05b06bc36ca0b4d7"
const TIER_MATERIALS := ["starter", "copper", "iron", "lunar"]
const UPGRADE_COSTS := [{"copper": 5, "wood": 4}, {"iron": 6, "wood": 6}, {"crystal": 8, "gear": 2}]

var tested_tier := -1
var focused := false
var critical_results: Array[Dictionary] = []
var active_review_ore: Dictionary = {}
var windup_reads: Array[Dictionary] = []
const CRITICAL := {
	"left_1x1": ["(1008.321, 229.6289)", "(1008.321, 227.7622)", "(1008.321, 225.8955)"],
	"left_2x2": ["(944.9487, 449.9347)"],
	"right_2x2": ["(976.6426, 451.2546)", "(976.6426, 449.3879)"],
}

func _run() -> void:
	if DisplayServer.get_name() == "headless" or "--capture" not in OS.get_cmdline_user_args() 		or "--only-60" not in OS.get_cmdline_user_args() 		or OS.get_environment("LUNAVALE_MINING_REVIEW_NORTH_MATERIAL") != "starter":
		push_error("North continuous capture requires GPU, starter and only-60")
		quit(2)
		return
	tested_tier = TIER_MATERIALS.find(OS.get_environment("LUNAVALE_MINING_REVIEW_NORTH_MATERIAL"))
	if tested_tier not in [0, 1, 2, 3]:
		push_error("Choose North review material starter, copper, iron or lunar")
		quit(2)
		return
	if focused and (tested_tier != 0 or "--only-60" not in OS.get_cmdline_user_args()):
		push_error("Critical replay requires starter at 60 Hz")
		quit(2)
		return
	await super._run()

func _load_freeze8() -> bool:
	var core_hash := "c19a303e2c26cf33bb244111b4c37437704bea3e3d024d81cfe165c383035d30"
	var pilot_hash := "90b5463af7fcc7d51f46c2588f9476a7247eef8244d6a9f2c6e2918e284153d1"
	if not _check(FileAccess.get_sha256(FREEZE8) == core_hash and FileAccess.get_sha256(HEAD_FREEZE) == pilot_hash,
		"Original core and pilot freezes are unchanged"):
		return false
	var core: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE8))
	var pilot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HEAD_FREEZE))
	if not _check(core.get("schema") == "lv_SE_fixed06_existing_approach_freeze01"
		and core.pins.size() == 435 and pilot.size() == 3, "Existing complete source closures"):
		return false
	expected_pins8 = core.pins.duplicate()
	expected_pins8.merge(pilot)
	expected_pins8[HEAD_FREEZE] = pilot_hash
	expected_pins8.merge(NORTH_SHARED_PINS, true)
	expected_pins8.merge({
		"res://tests/review_main_head_cell_published01.gd": "2bd189e1c6896f2d69d099224f9ebe610cfd16b74a77457b1d61dbcc2ebc41a4",
		"res://tests/review_main_head_cell_north01.gd": "c2209fefdea14c1390e8a31d02101ec16027bff29a40ab17078cc39e03443629",
		"res://assets/art/action_v6/mining_north_lean01/transition01/fixture01.json": "d432c984a9ceb477c95d815aa3095c4c4ea17eeac9e298b67c55fd2f652a6e46",
	})
	for path: String in [PUBLISHED_REVIEW, get_script().resource_path]:
		var digest := FileAccess.get_sha256(path)
		if not _check(not digest.is_empty(), "Review source present: " + path): return false
		expected_pins8[path] = digest
	for path: String in expected_pins8:
		if not _check(FileAccess.get_sha256(path) == str(expected_pins8[path]), "Pinned native dependency: " + path):
			return false
	return true

func _create_main() -> bool:
	var scene := load("res://scenes/main.tscn") as PackedScene
	var script := load(TIER_REVIEW) as Script
	if not _check(scene != null and scene.can_instantiate() and script != null and script.can_instantiate(), "Private North material Main compiles"):
		return false
	main = scene.instantiate()
	main.set_script(script)
	root.add_child(main)
	main.set_process(false)
	if not _check(main.north_windup_ready and main.north_free_body_ready and main.north_tiers_valid and main.north_tier_gear.size() == 3 and main.north_tier_heads.size() == 3,
		"All three source palettes and shared North rig resolve"):
		return false
	driver = Driver.new(main, 1.0 / 60.0)
	if main.music != null:
		main.music.set_volume(0)
	await driver.settle()
	var production: Dictionary = main.mining_family_production_snapshot()
	if not _check(production.get("valid", false) and production.get("profile_sha256") == PUBLISHED_SHA,
		"Production mining profile remains the original one"):
		return false
	if not _check(main._sword_selected and main._net_selected and main._rod_selected and main.configure_shared_north_review(), "Current normal families and exact common East/West copper profiles"):
		return false
	var layer := CanvasLayer.new()
	main.add_child(layer)
	caption = Label.new()
	caption.position = Vector2(14, 88)
	layer.add_child(caption)
	return true

func _advance_equipment() -> bool:
	for tier: int in range(tested_tier):
		var price := 100 * (tier + 1)
		var receipt := "review:north_tiers:%d:%d" % [current_case, tier]
		var result: Dictionary = game.grant_reward(receipt, {"source": "story", "items": UPGRADE_COSTS[tier], "money": price}, false)
		var balance: int = game.money
		if not _check(result.get("success", false) and game.upgrade() and game.equipment == tier + 1 and game.money == balance - price,
			"Isolated reward funds the genuine public equipment upgrade"):
			return false
	return _check(game.equipment == tested_tier, "Actual equipment now matches the requested material")

func _case8(row: Dictionary) -> bool:
	var material: String = TIER_MATERIALS[tested_tier]
	var stance := "two_cells_away" if probe_condition == "center" else probe_condition
	row.case = "north_%s_%s_%dx%d_%d_%s" % [material, column, size.x, size.y, rate, stance]
	row.direction = view
	row.PAIR_index = NORTH_PAIRS[column]
	if not await _create_main() or (case_capture and not await _acquire_focus()):
		return false
	if not await _start_private_story(str(row.case)) or not _advance_equipment():
		return false
	if not _check(game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false), "Select existing V2 mine"):
		return false
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	if not _check(_in_floor() and main.world.data == canonical.data, "Real floor and original seed"):
		return false
	var route := _find_route()
	if not _check(not route.is_empty(), "Original reachable copper footprint"):
		return false
	var ore: Dictionary = route.ore
	active_review_ore = ore
	ore_id = ore.id
	ore_origin = ore.tile_origin
	neighbors_before = _neighbors()
	if not _check(game.get_resource_hp(ore_id, 2) == 2 and _footprint_count(ore_id) == size.x * size.y,
		"Real generated shared HP and footprint"):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool == 3, "Real pickaxe slot"):
		return false
	var samples: Array[Dictionary] = []
	if not await _reach_stance(route, samples):
		return false
	var chosen := _probe_small(ore)
	for projected: Dictionary in samples + [chosen]:
		var optical: Dictionary = projected.optical
		if not _check(optical.get("valid", false) and optical.nearest_gap != null
			and (float(optical.nearest_gap) == 0.0) == projected.preview_matches
			and int(optical.visible_after_own_actor) >= 30, "Projected K2 keeps steel visible and agrees with the same admitted cell at " + str(projected.feet)):
			return false
	var should_hit: bool = probe_condition != "center"
	if not _check(chosen.selection.get("accepted", false) and chosen.preview_matches == should_hit,
		"Same native whole-cell selection across materials"):
		return false
	var surface: String = main.tile_resource_pose(ore).get("source", "")
	if not _check(NORTH_SHARED_PINS.has(surface) and main.north_common_surfaces.has(surface), "Live copper texture is the exact shared source"):
		return false
	var entry := {"surface":surface, "case": row.case, "direction": view, "material": material, "tier": tested_tier, "condition": stance,
		"footprint": size, "rate": rate, "ore": ore_id, "route": route, "samples": samples, "chosen": chosen}
	small_rows.append(entry)
	var primary := await _tier_strike(str(row.case), should_hit, case_capture)
	entry["first_gesture"] = primary
	if primary.is_empty():
		return false
	entry["optical_passed"] = primary.optical_passed
	if not _check(main.world.data == canonical.data and _neighbors() == neighbors_before and _footprint_count(ore_id) == (0 if should_hit and tested_tier > 0 else size.x * size.y),
		"Actual depletion releases only this footprint; canonical layout/neighbor HP remain intact"):
		return false
	if tested_tier > 0 and should_hit:
		var repeat := await _tier_strike(str(row.case) + "_repeat", false, false)
		if repeat.is_empty():
			return false
		entry["empty_repeat_after_depletion"] = repeat
	if tested_tier > 0 and probe_condition == "first_collision" and rate == 60:
		if not await _save_reload_material(entry):
			return false
	row.status = "executed"
	return true

func _tier_strike(label: String, should_hit: bool, capture_keys: bool) -> Dictionary:
	var copper_before: int = game.count("copper")
	var xp_before: int = game.skills.get("mining", 0)
	var hp_before: int = game.get_resource_hp(ore_id, 2)
	var count_before: int = main.contact_fx_snapshot().events.size()
	driver.dt = 1.0 / rate
	if capture_keys and not await _capture_north_tick(label, 0):
		return {}
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	var strength: int = int(main.pending_tool_action.get("strength", -1))
	if not _check(Intent.validate(intent) and intent.tier == tested_tier and strength == 1 + tested_tier,
		"Real Space captures material and strength from equipped tier"):
		return {}
	var debit := 0.0
	var consumed := 0
	var keys: Dictionary = {}
	var measured_windup := {}
	for tick: int in range(ceili(.475 * rate) + 3):
		var expected: float = _expected_energy_after_tick(driver.dt)
		var pending: bool = not main.pending_tool_action.is_empty()
		driver.step()
		debit += expected - float(game.energy)
		if capture_keys and not await _capture_north_tick(label, tick + 1):
			return {}
		if pending and main.pending_tool_action.is_empty():
			consumed += 1
		var key: int = main._north_live_key() if tested_tier == 0 else main._north_tier_key()
		if key in [0, 1] and not should_hit and hp_before > 0 and not measured_windup.has(key):
			var measure: Dictionary = main.north_windup_optical(active_review_ore, key, tested_tier)
			windup_reads.append({"label": label, "key": key, "feet": main.hero, "optical": measure})
			if not _check(measure.get("valid", false) and measure.nearest_gap != null and float(measure.nearest_gap) > 0.0
				and int(measure.visible_after_own_actor) >= 20, "Both preparation frames visibly clear the copper silhouette"):
				return {}
			measured_windup[key] = true
		if key not in [1, 2, 3] or keys.has(key):
			continue
		var observation: Dictionary = main.mining8_pose_snapshot()
		var pose: Dictionary = observation.get("pose", {})
		var gear: Dictionary = main.north_frames[key].gear if tested_tier == 0 else main.north_tier_gear[tested_tier][key]
		if not _check(observation.get("mode") == ("north_lean_review" if tested_tier == 0 else "north_lean_tier_review") and pose.get("valid", false) and pose.north_key == key
			and pose.get("display_tier", 0) == tested_tier and pose.get("gear_source", gear.path) == gear.path and pose.primary_error <= 2.0 and pose.secondary_error <= 2.0,
			"Each native key uses both actual palms and the captured published material"):
			return {}
		if not _check(pose.commands.size() == 2 and pose.commands[0].path == gear.path and pose.commands[0].depth == -10
			and pose.commands[1].depth == 0, "Same rigid tool geometry stays behind the body"):
			return {}
		keys[key] = {"elapsed": main.tool_timeline_elapsed(), "pose": pose}
		if key == 2:
			if not _check(pose.get("free_pose", false) == not should_hit,
				"Actual K2 retains the presentation branch captured on Space"):
				return {}
			if not should_hit and hp_before > 0:
				var measure: Dictionary = main.bevel_optical(active_review_ore)
				var continuity: Dictionary = main.north_free_continuity(tested_tier)
				if not _check(measure.get("valid", false) and measure.nearest_gap != null and float(measure.nearest_gap) > 0.0
					and int(measure.visible_after_own_actor) >= 30 and continuity.get("valid", false),
					"Actual free K2 clears ore with visible steel, planted registration and continuous tool directions"):
					return {}
				keys[key]["free_optical"] = measure
				keys[key]["continuity"] = continuity
	var events: Array = main.contact_fx_snapshot().events.slice(count_before)
	var copper_delta: int = game.count("copper") - copper_before
	var xp_delta: int = int(game.skills.get("mining", 0)) - xp_before
	var hp_after: int = game.get_resource_hp(ore_id, 2)
	if not _check(keys.size() == 3 and consumed == 1 and main.pending_tool_action.is_empty() and main.tool_action_timer <= 0.0,
		"Every gesture shows all three keys, resolves once and returns to rest"):
		return {}
	var depleted := should_hit and tested_tier > 0
	if not _check(is_equal_approx(debit, 4.0 if should_hit else 0.0) and events.size() == int(should_hit)
		and hp_after == (maxi(0, hp_before - strength) if should_hit else hp_before) and copper_delta == int(depleted) and xp_delta == (8 if depleted else 0),
		"One native hit, exact tier strength, one copper and eight XP when depleted; free miss"):
		return {}
	var optical_passed := true
	if should_hit:
		var event: Dictionary = events[0]
		var witness: Dictionary = event.get("witness", {})
		optical_passed = event.get("visual_status") == "closed_contact" and int(event.marks_after) == int(event.marks_before) + 1 \
			and witness.get("captured_tier") == tested_tier and witness.get("display_tier", 0) == tested_tier
	return {"intent": intent, "strength": strength, "HP_before": hp_before, "HP_after": hp_after, "debit": debit,
		"copper_delta": copper_delta, "xp_delta": xp_delta, "feedback": events, "keys": keys, "windup": measured_windup, "optical_passed": optical_passed}

func _save_reload_material(entry: Dictionary) -> bool:
	var feet: Vector2 = main.hero
	var mine_namespace := str(game.current_dungeon_namespace())
	var copper: int = game.count("copper")
	var xp: int = game.skills.get("mining", 0)
	await driver.tap_key(KEY_ESCAPE)
	if not _check(main.ui.screen_id == "pause", "Escape opens real pause UI") or not await driver.activate_button("Salvar"):
		return false
	if not _check(game.last_save_result.get("success", false), "Real pause Save writes the private state"):
		return false
	var save_path: String = game.save_override
	var bytes := FileAccess.get_file_as_bytes(save_path)
	var signature := FileAccess.get_sha256(save_path)
	var evidence := FileAccess.open(output_root + "/save_after_depletion.json", FileAccess.WRITE)
	if not _check(evidence != null and not bytes.is_empty() and not signature.is_empty(), "Read actual Save5 evidence"):
		return false
	evidence.store_buffer(bytes)
	evidence.close()
	await _destroy_main()
	if not await _create_main() or not await driver.activate_button("Continuar"):
		return false
	if not _check(_in_floor() and game.last_load_result.get("success", false) and game.last_load_result.get("reason_code") == "loaded"
		and game.equipment == tested_tier and game.current_dungeon_namespace() == mine_namespace and Vector2(main.hero).distance_to(feet) < .01
		and game.count("copper") == copper and game.skills.get("mining", 0) == xp and game.get_resource_hp(ore_id, 2) == 0
		and game.removed.get(ore_id, false) and _footprint_count(ore_id) == 0 and main.world.data == canonical.data
		and FileAccess.get_sha256(save_path) == signature, "Continue restores material, depletion, reward, floor and natural position"):
		return false
	await driver.tap_key(KEY_4)
	driver.steer(Vector2.UP)
	driver.step()
	driver.release_all()
	driver.step()
	var selected: Dictionary = main.mining_head_cell_snapshot()
	if not _check(main.facing == Vector2.UP and selected.get("accepted", false) and main.mining_preview().is_empty(),
		"Real post-load input faces the released footprint"):
		return false
	var repeat := await _tier_strike("continued_empty", false, false)
	if repeat.is_empty():
		return false
	entry["continue"] = {"save_sha256": signature, "tier": int(game.equipment), "restored_position": feet,
		"namespace": mine_namespace, "empty_repeat": repeat}
	return true

func _finish8() -> void:
	await _destroy_main()
	var restored := false
	if owns_override:
		restored = game.unpack(old_pack)
		game.save_override = old_override
		_check(restored and str(game.save_override) == old_override, "Private game state restored")
	if not source_before.is_empty(): _check(_hashes() == source_before, "Pinned native inputs preserved")
	if focused:
		var route_key := "%s_%dx%d" % [column, size.x, size.y]
		_check(CRITICAL.has(route_key) and critical_results.size() == CRITICAL[route_key].size(),
			"Every previously premature sample was reached and exercised with real Space")
	var expected := 3 if only60 else 9
	_check(small_rows.size() == expected and small_images.size() == expected * 33 and not sticky_focus_lost,
		"Complete three-stance matrix and capture focus")
	for row: Dictionary in small_rows:
		if row.has("optical_passed"):
			_check(row.optical_passed, "Steel contact visible with one mark in " + str(row.case))
	var report := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if report == null: quit(2); return
	report.store_string(JSON.stringify({"schema": "lv_mining_north_windup_visual01", "windup_reads": windup_reads, "critical": critical_results, "passed": failures.is_empty(),
		"view": view, "column": column, "footprint": size, "checks": checks, "failures": failures, "cases": small_rows, "images": small_images,
		"planned": planned8, "restored": restored, "sources_before": source_before, "sources_after": _hashes(), "normal_publication": false}, "\t", true, true))
	report.close()
	print("MINING CELL | %s %s | checks=%d failures=%d samples=%d" % [view, size, checks, failures.size(), small_rows.size()])
	quit(0 if failures.is_empty() else 1)

func _reach_stance(route: Dictionary, samples: Array[Dictionary]) -> bool:
	var heading := Vector2(route.step).normalized()
	var start: Vector2i = route.outside if probe_condition == "first_collision" else route.far
	if not _check(await driver.walk_to(Grid.center(start), 2.0) and _in_floor() and not main.ui.modal, "Walk to the intended exterior stance"):
		return false
	driver.steer(heading)
	driver.step()
	var sample := _probe_small(route.ore)
	samples.append(sample)
	var stopped := probe_condition == "center"
	if not stopped:
		var natural_step: Vector2 = heading * float(main.WALK_SPEED) * driver.dt
		for tick: int in range(1, 33):
			var before: Vector2 = main.hero
			driver.step()
			sample = _probe_small(route.ore)
			samples.append(sample)
			if focused and probe_condition == "first_R2_eligible":
				var route_key := "%s_%dx%d" % [column, size.x, size.y]
				if str(sample.feet) in CRITICAL.get(route_key, []):
					driver.release_all()
					driver.step()
					if not _check(main.hero == sample.feet and not sample.preview_matches, "Real stopped feet still on the historical empty-cell stance"):
						return false
					var gesture := await _tier_strike("critical_" + str(critical_results.size()), false, false)
					if gesture.is_empty() or not _check(main.hero == sample.feet, "Actual free gesture remains at the historical stance"):
						return false
					critical_results.append({"stance": sample, "gesture": gesture})
					driver.steer(heading)
			stopped = sample.preview_matches if probe_condition == "first_R2_eligible" else (main.hero - before).distance_to(natural_step) > .001
			if stopped: break
	driver.release_all()
	driver.step()
	return _check(stopped and main.actor_direction(main.facing) == view, "First selection or collision reached by directional input")

func _capture_north_tick(label: String, tick: int) -> bool:
	if not await _small_capture(label + "_%02d" % tick):
		return false
	var image: Dictionary = small_images.back()
	image.tick = tick
	image.elapsed = main.tool_timeline_elapsed()
	image.action_active = main.active_mining_family != null and main.tool_action_timer > 0.0
	image.animation_key = main.active_mining_family.key_for_elapsed(image.elapsed) if image.action_active else -1
	image.actor_feet = main.hero
	image.focused = DisplayServer.window_is_focused()
	return true
