extends "res://tests/test_rod_south_exit01.gd"
## Eight directions via real input and unchanged native shorelines.
const FAMILY_PILOT := "res://scripts/review/main_rod_directional_family01.gd"
const FAMILY_FREEZE := "res://docs/evidence/e1_rod_family_Main_20261111/source_freeze01.json"
const ROUTES := [
	["right", "lake", Vector2(1000, 832), Vector2(1080, 832), Vector2.RIGHT],
	["down_right", "lake", Vector2(1064, 536), Vector2(1136, 558), Vector2(1, 1)],
	["down", "lake", Vector2(1370, 464), Vector2(1370, 528), Vector2.DOWN],
	["down_left", "lake", Vector2(1472, 444), Vector2(1472, 534), Vector2(-1, 1)],
	["left", "marsh", Vector2(1490, 528), Vector2(1490, 579), Vector2.LEFT],
	["up_left", "lake", Vector2(1268, 1064), Vector2(1336, 1064), Vector2(-1, -1)],
	["up", "lake", Vector2(1192, 1060), Vector2(1268, 1060), Vector2.UP],
	["up_right", "lake", Vector2(1056, 910), Vector2(1120, 910), Vector2(1, -1)],
]
const PATHS_BY_RATE := {
	30: ["abortK0", "abortK1", "abortK2", "abortK3"],
	60: ["abortK4", "abortK5", "lowerK7", "catchK7"],
	144: ["abortK6", "catchK7", "lowerK7", "abortK3"],
}
var dry: Array[Dictionary] = []
var only_view := ""

func _hashes() -> Dictionary:
	var found: Dictionary = {}
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(FAMILY_FREEZE))
	if freeze is Dictionary and freeze.get("pins") is Dictionary:
		for path: String in freeze.pins:
			found[path] = FileAccess.get_sha256(path)
	found[FAMILY_FREEZE] = FileAccess.get_sha256(FAMILY_FREEZE)
	return found

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture":
			capture = true
		elif arg == "--only-60":
			only60 = true
		elif arg.begins_with("--only-view="):
			only_view = arg.trim_prefix("--only-view=")
		elif arg.begins_with("--evidence-root="):
			output_root = arg.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if capture and DisplayServer.get_name() == "headless":
		quit(2)
		return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output_root) != OK:
		quit(2)
		return
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(FAMILY_FREEZE))
	before_sources = _hashes()
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary or freeze.pins.is_empty():
		check(false, "Family source freeze available")
		await _finish_family("setup_failed")
		return
	for path: String in freeze.pins:
		check(before_sources[path] == freeze.pins[path], "Source before " + path)
	if not failures.is_empty() or not await _setup_family():
		await _finish_family("setup_failed")
		return

	var rates: Array[int] = []
	rates.assign([60] if only60 else [30, 60, 144])
	var selected: int = 0
	for route: Array in ROUTES:
		if not only_view.is_empty() and route[0] != only_view:
			continue
		selected += 1
		for rate: int in rates:
			for tier: int in range(4):
				var path: String = PATHS_BY_RATE[rate][tier]
				await _wet_trial(route, rate, tier, path)
				if not failures.is_empty():
					await _finish_family("wet_failed")
					return
		for tier: int in range(4):
			await _dry_trial(route, tier)
			if not failures.is_empty():
				await _finish_family("dry_failed")
				return
	check(selected == (8 if only_view.is_empty() else 1), "Requested directions exercised")
	check(cases.size() == selected * 4 * rates.size() and dry.size() == selected * 4, "Wet and dry context matrix complete")
	await _finish_family("completed")

func _setup_family() -> bool:
	game = root.get_node_or_null("Game")
	if not check(game != null, "Game autoload available"):
		return false
	old_override = str(game.save_override)
	old_pack = game.pack().duplicate(true)
	if not check(old_override.is_empty(), "No competing save owner"):
		return false
	private_dir = "user://rod_family_Main_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir) == OK, "Exclusive test progress directory"):
		return false
	game.save_override = private_dir + "/initial.json"
	owns_progress = true
	if not check(not game.has_save(), "Private namespace before title save query"):
		return false
	var script := load(FAMILY_PILOT) as Script
	if not check(script != null and script.can_instantiate(), "Private Main loads"):
		return false
	main = script.new()
	main.rod_review_enabled = true
	root.add_child(main)
	main.set_process(false)
	if not check(main.rod_family != null and main.rod_family.valid, "Eight directional sources load once"):
		return false
	driver = Driver.new(main, 1.0 / 60.0)
	root.size = Vector2i(960, 540)
	root.content_scale_size = Vector2i(960, 540)
	if main.music != null:
		main.music.set_volume(0)
	if capture and not await _focus_start():
		return false
	if not check(await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"), "Native title and prologue"):
		return false
	baseline_pack = game.pack().duplicate(true)
	var layer := CanvasLayer.new()
	layer.layer = 20
	main.add_child(layer)
	caption = Label.new()
	caption.position = Vector2(12, 86)
	layer.add_child(caption)
	return true

func _reset(route: Array, label: String, tier: int, rate: int, wet: bool) -> bool:
	driver.release_all()
	main.ui.close()
	main.cancel_fishing()
	game.save_override = private_dir + "/" + label + ".json"
	if not check(game.unpack(baseline_pack.duplicate(true)), "Restore fresh-story fixture"):
		return false
	main.set_region(route[1] if wet else "farm", route[2] if wet else Vector2(800, 544), false)
	driver.dt = 1.0 / 60.0
	if wet and not check(await driver.walk_to(route[3], 1.5 if route[0] in ["left", "up_left"] else 3.0), label + " walks by input to native shore"):
		return false
	driver.steer(route[4])
	driver.step()
	driver.release_all()
	driver.step()
	await driver.tap_key(KEY_6)
	game.minutes = 480
	game.energy = 100
	game.action_rest = 30
	game.rng.seed = 81427
	game.equipment = tier
	main.damage_flash_timer = 0
	main.update_camera(0, true)
	driver.dt = 1.0 / float(rate)
	return check(main.actor_direction(main.facing) == route[0], label + " input points in requested view")

func _wet_trial(route: Array, rate: int, tier: int, path: String) -> void:
	var view: String = route[0]
	var label := "%s_%d_t%d_%s" % [view, rate, tier, path]
	if not await _reset(route, label, tier, rate, true):
		return
	var origin: Vector2 = main.hero
	var target: Vector2 = main.fishing_target()
	if not check(target.is_finite() and main.world.water_at(target) and main.actor_direction(origin.direction_to(target)) == view, label + " native water target in exact view " + str(origin) + " -> " + str(target)):
		return
	var source: RefCounted = main.rod_family.cast_for(view)
	var withdrawal: RefCounted = main.rod_family.exit_for(view)
	await driver.tap_key(KEY_SPACE)
	if not check(main.fishing != null and main.fishing.state == "casting" and main.fishing.elapsed == 0, label + " real Space starts native cast"):
		return
	var session: ValeFishingSession = main.fishing
	var species: String = str(main.fishing_species.id)
	var id: String = str(main.fishing_session_id)
	var shown: Dictionary = main.rod_review_snapshot()
	check(shown.enabled and shown.valid and shown.pose.frame == 0 and shown.capture.tier == tier, label + " selected source and captured context")
	check(main.rod_review_source == source and main.rod_exit_source == withdrawal and main.hero == origin and main.bobber == target, label + " one source, same actor and target")
	check(game.energy == 97 and main.active_work_intent.is_empty(), label + " one native fee, no tile action")
	check(shown.capture.release_world == source.prepare(0.27, origin).line_tip, label + " release uses actual source tip")
	var wrong_heading: Vector2 = -Vector2(route[4])
	check(not main._rod_scope(wrong_heading) and main.rod_review_source == source and main.rod_exit_source == withdrawal, label + " prospective other view cannot displace live session")
	game.equipment = (tier + 1) % 4

	var entry := mini(PATH_IDS.find(path), 7)
	var keys: Array[int] = []
	var events_before: int = driver.event_count
	var reached := false
	for tick: int in range(ceili(22.0 * rate)):
		if main.fishing != session:
			break
		shown = main.rod_review_snapshot()
		if not check(shown.valid and shown.capture.tier == tier and main.rod_review_source == source and main.action_equipment_tier == tier, label + " captured art survives live equipment change"):
			return
		if not keys.has(int(shown.pose.frame)):
			keys.append(int(shown.pose.frame))
		var elapsed: float = session.elapsed
		var expected := "attached_preparation" if elapsed < 0.27 else "released_flight" if elapsed < 0.48 else "native_target_hold"
		check(shown.visual_phase == expected, label + " native visual clock")
		if expected == "attached_preparation":
			check(shown.float_world == shown.line_tip, label + " float remains attached before release")
		elif expected == "native_target_hold":
			check(shown.float_world == target and shown.pose.frame == 7, label + " actual bobber target held")
		if capture and tier == 2 and rate == 60 and elapsed >= 0.18 and elapsed <= 0.33:
			await _family_photo(label, "release_%03d" % roundi(elapsed * 1000), "cast")
		reached = session.state == "bite" if path == "catchK7" else int(shown.pose.frame) == entry
		if reached:
			break
		driver.step()
		if tick % 120 == 119:
			await process_frame
	if not check(reached and main.fishing == session and int(shown.pose.frame) == entry, label + " native clock reaches terminal entry"):
		return
	if path == "catchK7":
		check(session.snapshot().can_reel and session.bobber_depth >= 0.9, label + " fresh reel requires visible full bite")
		if capture and rate == 60:
			await _family_photo(label, "bite", "cast")
	var cast_commands: Array = shown.pose.commands
	var before: Dictionary = game.pack().duplicate(true)
	if path == "catchK7":
		await driver.tap_key(KEY_SPACE)
	else:
		await driver.tap_key(KEY_ESCAPE)
	var exit_pose: Dictionary = main.rod_exit_snapshot()
	if not check(main.fishing == null and exit_pose.enabled and exit_pose.valid and exit_pose.values.path == path, label + " terminal input starts exact withdrawal"):
		return
	check(exit_pose.pose.commands == cast_commands and exit_pose.values.tier == tier and exit_pose.pose.exit_elapsed == 0, label + " literal entry and captured tier")
	check(main.attack_timer == 0.35 and main.rod_review_session == null and main.rod_review_capture.is_empty(), label + " native cooldown and no live session")
	check(main.rod_exit_values.size() == 8 and _values_only(main.rod_exit_values), label + " bounded exit data")
	var receipt := "fishing:" + id
	if path == "catchK7":
		check(session.result_reason == "caught" and game.reward_receipts.has(receipt), label + " native catch receipt committed before withdrawal")
		check(game.count("fish") == int(before.inventory.get("fish", 0)) + 2 and int(game.collection.get(species, 0)) == int(before.collection.get(species, 0)) + 1, label + " native fish and collection delivered once")
	else:
		check(not game.reward_receipts.has(receipt) and game.inventory == before.inventory and game.collection == before.collection, label + " cancelled cast yields no fish or receipt")
	var after: Dictionary = game.pack().duplicate(true)
	var age: float = 0.0
	while main.rod_exit_snapshot().enabled and age < 0.4:
		driver.step()
		age += driver.dt
		if capture and rate == 60 and age >= 0.10 and age < 0.10 + driver.dt:
			await _family_photo(label, "withdrawal", "exit")
	check(main.rod_exit_values.is_empty() and main.hero == origin and main.bobber == target, label + " exit clears and actor/target stay registered")
	check(game.inventory == after.inventory and game.reward_receipts == after.reward_receipts and game.collection == after.collection, label + " withdrawal does not repeat native reward")
	cases.append({"view": view, "region": route[1], "tier": tier, "rate": rate, "path": path, "keys": keys, "origin": origin, "target": target, "events": driver.event_count - events_before})

func _dry_trial(route: Array, tier: int) -> void:
	var label := "%s_t%d_dry" % [route[0], tier]
	if not await _reset(route, label, tier, 60, false):
		return
	var origin: Vector2 = main.hero
	var pack: Dictionary = game.pack().duplicate(true)
	var rng: int = game.rng.state
	var source: RefCounted = main.rod_family.cast_for(route[0])
	await driver.tap_key(KEY_SPACE)
	var shown: Dictionary = main.rod_dry_snapshot()
	if not check(shown.enabled and shown.valid and shown.view == route[0] and shown.tier == tier and main.tool_timeline_duration() == 0.48, label + " dry uses native captured clock and same view"):
		return
	var keys: Array[int] = []
	for tick: int in range(33):
		shown = main.rod_dry_snapshot()
		if not shown.enabled:
			break
		check(main.fishing == null and not main.rod_review_snapshot().enabled and main.rod_exit_values.is_empty(), label + " dry never invents a session or withdrawal")
		check(shown.valid and shown.tier == tier and shown.pose.commands == source.prepare(main.tool_timeline_elapsed(), origin).commands, label + " dry uses exact rigid native source")
		var frame: int = shown.pose.frame
		if not keys.has(frame):
			keys.append(frame)
			if capture and frame == 4:
				await _family_photo(label, "dry_K4", "cast")
		if tick == 10:
			game.equipment = (tier + 1) % 4
		driver.step()
	check(keys == [0, 1, 2, 3, 4, 5, 6] and main.tool_action_timer == 0 and not main.rod_dry_snapshot().enabled, label + " all active keys and natural return")
	check(main.hero == origin and game.energy == 100 and game.rng.state == rng, label + " no actor displacement, fee or fishing RNG")
	check(game.inventory == pack.inventory and game.reward_receipts == pack.reward_receipts and game.collection == pack.collection and game.skills == pack.skills, label + " no dry reward")
	dry.append({"view": route[0], "tier": tier, "keys": keys, "origin": origin})

func _family_photo(label: String, stage: String, mode: String) -> void:
	var draws: int = main.rod_exit_draws if mode == "exit" else main.rod_review_draws
	var suppressed: int = main.rod_review_legacy_suppressed
	caption.text = "Vara | %s | %s" % [label, stage]
	main.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var after: int = main.rod_exit_draws if mode == "exit" else main.rod_review_draws
	check(DisplayServer.window_is_focused() and not focus_lost and not main._app_interrupted and after > draws, label + " focused selected source draw")
	if mode == "cast":
		check(main.rod_review_legacy_suppressed > suppressed, label + " old procedural rod suppressed")
	else:
		check(main.rod_review_legacy_suppressed == suppressed, label + " no line/float draw after native termination")
	var image := root.get_texture().get_image()
	var file := output_root + "/%03d_%s_%s.png" % [png_count, label, stage]
	check(image.save_png(file) == OK, label + " captured")
	rows.append({"file": file, "sha256": FileAccess.get_sha256(file), "label": label, "stage": stage, "hero_screen": driver.world_to_screen(main.hero)})
	png_count += 1

func _finish_family(status: String) -> void:
	if driver != null:
		for message: String in driver.failures:
			check(false, "RealInputDriver " + message)
		driver.release_all()
		driver.main = null
		driver.tree = null
		driver = null
	if is_instance_valid(main):
		check(main.rod_review_errors.is_empty(), "No selected source/line errors")
	if capture and focus_armed:
		check(DisplayServer.window_is_focused() and not focus_lost, "Capture focus remained stable")
		focus_armed = false
	var after := _hashes()
	check(after == before_sources, "Fixed source and normal bytes unchanged")
	var teardown: Dictionary = {"released": true}
	if is_instance_valid(main):
		teardown = await Shutdown.shutdown(self, main)
		main = null
		check(teardown.released, "Private scene released")
	var restored := false
	if owns_progress:
		restored = game.unpack(old_pack)
		check(restored, "Original in-memory pack restored")
		game.save_override = old_override
		for name: String in DirAccess.get_files_at(private_dir):
			check(DirAccess.remove_absolute(private_dir + "/" + name) == OK, "Remove own private file")
		check(DirAccess.remove_absolute(private_dir) == OK, "Remove own private directory")
	var report := {
		"schema": "lv_rod_directional_real_Main01", "status": status, "passed": failures.is_empty() and status == "completed",
		"checks": checks, "failures": failures, "wet": cases, "dry": dry,
		"captures": rows, "capture": capture, "focus_lost": focus_lost, "focus_ledger": focus_ledger,
		"sources_before": before_sources, "sources_after": after, "teardown": teardown,
		"autoload_pack_restored": restored, "private_override_restored": not owns_progress or game.save_override == old_override,
		"normal_publication": false,
	}
	var file := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(_json(report), "\t"))
	file.close()
	print(JSON.stringify({"checks": checks, "failed": failures.size(), "wet": cases.size(), "dry": dry.size(), "PNGs": png_count, "report": output_root + "/report01.json"}))
	quit(0 if report.passed else 1)

