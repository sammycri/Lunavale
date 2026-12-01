extends "res://tests/test_mining_head_cell_north_lean01.gd"
## A material per run, three real approach stances, isolated Save5 evidence.
const TIER_REVIEW := "res://tests/review_main_head_cell_north_tiers01.gd"
const TIER_REVIEW_SHA := "a1aae33abae36c2bd494bb7b8acf8b3bee02f4f2c8450108f64c44aad7a55b9b"
const TIER_MATERIALS := ["starter", "copper", "iron", "lunar"]
const UPGRADE_COSTS := [{"copper": 5, "wood": 4}, {"iron": 6, "wood": 6}, {"crystal": 8, "gear": 2}]

var tested_tier := -1

func _run() -> void:
	tested_tier = TIER_MATERIALS.find(OS.get_environment("LUNAVALE_MINING_REVIEW_NORTH_MATERIAL"))
	if tested_tier not in [1, 2, 3]:
		push_error("Choose North review material copper, iron or lunar")
		quit(2)
		return
	await super._run()

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	var tier_pins := {
		TIER_REVIEW: TIER_REVIEW_SHA,
		"res://tests/test_mining_head_cell_north_lean01.gd": "825e94e7eef3446106877e71c470d1eb072a91be26aa84f89608a97f523f4afc",
		"res://tests/review_main_head_cell_north_lean01.gd": "cf5f2ae6c15bdbe16d37f05d7a60f98b336346bbe4c3f90e14cf52af535d969c",
		"res://docs/evidence/e1_mining_N_lean_20261111/north_tier_source_audit01.json": "7f539769597f0c87a59b50cb76dc242fc2235aa6477befb4193aa664d8ce8dbd",
	}
	for path: String in tier_pins:
		if not _check(FileAccess.get_sha256(path) == tier_pins[path], "Pinned North material fixture " + path):
			return false
		expected_pins8[path] = tier_pins[path]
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
	if not _check(main.north_tiers_valid and main.north_tier_gear.size() == 3 and main.north_tier_heads.size() == 3,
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
	var profiles: Array = []
	for path: String in [SMALL_VARIANT, LARGE_VARIANT]:
		profiles.append(JSON.parse_string(FileAccess.get_file_as_string(path)))
	if not _check(main.configure_tile_resource_review(profiles).get("valid", false), "Exact copper profile"):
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
	var should_hit: bool = probe_condition != "center"
	if not _check(chosen.selection.get("accepted", false) and chosen.preview_matches == should_hit,
		"Same native whole-cell selection across materials"):
		return false
	var entry := {"case": row.case, "direction": view, "material": material, "tier": tested_tier, "condition": stance,
		"footprint": size, "rate": rate, "ore": ore_id, "route": route, "samples": samples, "chosen": chosen}
	small_rows.append(entry)
	var primary := await _tier_strike(str(row.case), should_hit, case_capture)
	entry["first_gesture"] = primary
	if primary.is_empty():
		return false
	entry["optical_passed"] = primary.optical_passed
	if not _check(main.world.data == canonical.data and _neighbors() == neighbors_before and _footprint_count(ore_id) == (0 if should_hit else size.x * size.y),
		"Actual depletion releases only this footprint; canonical layout/neighbor HP remain intact"):
		return false
	if should_hit:
		var repeat := await _tier_strike(str(row.case) + "_repeat", false, false)
		if repeat.is_empty():
			return false
		entry["empty_repeat_after_depletion"] = repeat
	if probe_condition == "first_collision" and rate == 60:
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
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	var strength: int = int(main.pending_tool_action.get("strength", -1))
	if not _check(Intent.validate(intent) and intent.tier == tested_tier and strength == 1 + tested_tier,
		"Real Space captures material and strength from equipped tier"):
		return {}
	var debit := 0.0
	var consumed := 0
	var keys: Dictionary = {}
	for tick: int in range(ceili(.475 * rate) + 3):
		var expected: float = _expected_energy_after_tick(driver.dt)
		var pending: bool = not main.pending_tool_action.is_empty()
		driver.step()
		debit += expected - float(game.energy)
		if pending and main.pending_tool_action.is_empty():
			consumed += 1
		var key: int = main._north_tier_key()
		if key not in [1, 2, 3] or keys.has(key):
			continue
		var observation: Dictionary = main.mining8_pose_snapshot()
		var pose: Dictionary = observation.get("pose", {})
		var gear: Dictionary = main.north_tier_gear[tested_tier][key]
		if not _check(observation.get("mode") == "north_lean_tier_review" and pose.get("valid", false) and pose.north_key == key
			and pose.display_tier == tested_tier and pose.gear_source == gear.path and pose.primary_error <= 2.0 and pose.secondary_error <= 2.0,
			"Each native key uses both actual palms and the captured published material"):
			return {}
		if not _check(pose.commands.size() == 2 and pose.commands[0].path == gear.path and pose.commands[0].depth == -10
			and pose.commands[1].depth == 0, "Same rigid tool geometry stays behind the body"):
			return {}
		keys[key] = {"elapsed": main.tool_timeline_elapsed(), "pose": pose}
		if capture_keys and not await _small_capture(label + "_K" + str(key)):
			return {}
	var events: Array = main.contact_fx_snapshot().events.slice(count_before)
	var copper_delta: int = game.count("copper") - copper_before
	var xp_delta: int = int(game.skills.get("mining", 0)) - xp_before
	var hp_after: int = game.get_resource_hp(ore_id, 2)
	if not _check(keys.size() == 3 and consumed == 1 and main.pending_tool_action.is_empty() and main.tool_action_timer <= 0.0,
		"Every gesture shows all three keys, resolves once and returns to rest"):
		return {}
	if not _check(is_equal_approx(debit, 4.0 if should_hit else 0.0) and events.size() == int(should_hit)
		and hp_after == (0 if should_hit else hp_before) and copper_delta == int(should_hit) and xp_delta == (8 if should_hit else 0),
		"One real depletion, one copper, eight XP, and cost four; empty action grants/debits nothing"):
		return {}
	var optical_passed := true
	if should_hit:
		var event: Dictionary = events[0]
		var witness: Dictionary = event.get("witness", {})
		optical_passed = event.get("visual_status") == "closed_contact" and int(event.marks_after) == int(event.marks_before) + 1 \
			and witness.get("captured_tier") == tested_tier and witness.get("display_tier") == tested_tier
	return {"intent": intent, "strength": strength, "HP_before": hp_before, "HP_after": hp_after, "debit": debit,
		"copper_delta": copper_delta, "xp_delta": xp_delta, "feedback": events, "keys": keys, "optical_passed": optical_passed}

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
