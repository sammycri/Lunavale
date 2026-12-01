extends "res://tests/test_rod_directional_family01.gd"
## Real wet and dry family regression, plus cancellation inside each new bridge.
const BRIDGE_MAIN := "res://scripts/review/main_rod_directional_family03.gd"
const BRIDGE_FREEZE := "res://docs/evidence/e1_rod_rear_release_bridge_20261111/source_freeze03.json"
const BRIDGE_VIEWS := ["left", "down", "down_right", "down_left", "up", "up_right", "up_left"]
const BRIDGE_ENTRY := 8
const BRIDGE_EXIT := "abortK3Release"
var bridge_rows: Array[Dictionary] = []

func _hashes() -> Dictionary:
	var found := super._hashes()
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(BRIDGE_FREEZE))
	if freeze is Dictionary and freeze.get("pins") is Dictionary:
		for path: String in freeze.pins:
			found[path] = FileAccess.get_sha256(path)
	found[BRIDGE_FREEZE] = FileAccess.get_sha256(BRIDGE_FREEZE)
	return found

func _setup_family() -> bool:
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(BRIDGE_FREEZE))
	if not check(freeze is Dictionary and freeze.get("pins") is Dictionary and not freeze.pins.is_empty(), "Bridge sources fixed"):
		return false
	for path: String in freeze.pins:
		check(before_sources[path] == freeze.pins[path], "Bridge source before " + path)
	if not failures.is_empty():
		return false
	game = root.get_node_or_null("Game")
	if not check(game != null, "Game autoload available"):
		return false
	old_override = str(game.save_override)
	old_pack = game.pack().duplicate(true)
	if not check(old_override.is_empty(), "No competing save owner"):
		return false
	private_dir = "user://rod_bridge_Main_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir) == OK, "Exclusive test progress directory"):
		return false
	game.save_override = private_dir + "/initial.json"
	owns_progress = true
	if not check(not game.has_save(), "Private namespace before title save query"):
		return false
	var script := load(BRIDGE_MAIN) as Script
	if not check(script != null and script.can_instantiate(), "Private bridge Main loads"):
		return false
	main = script.new()
	main.rod_review_enabled = true
	root.add_child(main)
	main.set_process(false)
	if not check(main.rod_family != null and main.rod_family.valid, "Eight sources and seven bridges load once"):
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
	return await _guard_bridge_entries()

func _guard_bridge_entries() -> bool:
	for route: Array in ROUTES:
		var view: String = route[0]
		if view not in BRIDGE_VIEWS or (not only_view.is_empty() and only_view != view):
			continue
		for rate: int in ([60] if only60 else [30, 60, 144]):
			var label := "%s_%d_bridge_abort" % [view, rate]
			if not await _reset(route, label, 2, rate, true):
				return false
			var source: RefCounted = main.rod_family.cast_for(view)
			check(source == main.rod_family.exit_for(view), label + " same source and withdrawal reader")
			check(source.frame_for_elapsed(0.229999) == 3 and source.frame_for_elapsed(0.23) == BRIDGE_ENTRY and source.frame_for_elapsed(0.269999) == BRIDGE_ENTRY and source.frame_for_elapsed(0.27) == 4, label + " exact visual boundaries")
			check(source.select_path(3, false) == "abortK3" and source.select_path(BRIDGE_ENTRY, false) == BRIDGE_EXIT and source.select_path(BRIDGE_ENTRY, true).is_empty(), label + " old and new termination paths distinct")
			var origin: Vector2 = main.hero
			var target: Vector2 = main.fishing_target()
			if not check(target.is_finite() and main.actor_direction(origin.direction_to(target)) == view, label + " real target"):
				return false
			await driver.tap_key(KEY_SPACE)
			if not check(main.fishing != null and main.fishing.elapsed == 0, label + " real cast"):
				return false
			var original: Dictionary = main.rod_review_snapshot()
			var release: Dictionary = source.prepare(0.27, origin)
			check(original.valid and original.pose.frame == 0 and original.capture.release_world == release.line_tip, label + " entry and release anchors preserved")
			var session: ValeFishingSession = main.fishing
			for tick: int in range(ceili(0.27 * rate)):
				if session.elapsed >= 0.23:
					break
				driver.step()
			var shown: Dictionary = main.rod_review_snapshot()
			if not check(shown.valid and shown.pose.frame == BRIDGE_ENTRY and shown.visual_phase == "attached_preparation" and shown.float_world == shown.line_tip and session.elapsed < 0.27, label + " intermediate pose reached through native clock"):
				return false
			check(main.hero == origin and main.bobber == target and game.energy == 97, label + " no displacement or extra fee")
			var exit_commands: Array = shown.pose.commands.duplicate(true)
			var before: Dictionary = game.pack().duplicate(true)
			if capture:
				await _family_photo(label, "K3a_attached", "cast")
			await driver.tap_key(KEY_ESCAPE)
			var withdrawal: Dictionary = main.rod_exit_snapshot()
			if not check(main.fishing == null and withdrawal.enabled and withdrawal.valid and withdrawal.values.path == BRIDGE_EXIT, label + " real Escape selects new entry"):
				return false
			check(withdrawal.values.entry_key == BRIDGE_ENTRY and withdrawal.values.tier == 2 and withdrawal.pose.commands == exit_commands and withdrawal.pose.exit_elapsed == 0.0, label + " terminal starts with exact last drawn pose")
			check(main.attack_timer == 0.35 and _values_only(main.rod_exit_values) and main.rod_exit_values.size() == 8, label + " cooldown and packet authority unchanged")
			check(game.inventory == before.inventory and game.reward_receipts == before.reward_receipts and game.collection == before.collection, label + " cancel grants no fish")
			if capture:
				await _family_photo(label, "K3a_abort_start", "exit")
			var keys: Array[int] = []
			for tick: int in range(ceili(0.30 * rate)):
				withdrawal = main.rod_exit_snapshot()
				if not withdrawal.enabled:
					break
				if not keys.has(int(withdrawal.pose.exit_frame)):
					keys.append(int(withdrawal.pose.exit_frame))
					if capture and withdrawal.pose.exit_frame in [1, 2]:
						await _family_photo(label, "abort_step_" + str(withdrawal.pose.exit_frame), "exit")
				driver.step()
			check(keys == [0, 1, 2] and main.rod_exit_values.is_empty(), label + " withdrawal visits own paths then clears")
			check(game.inventory == before.inventory and game.reward_receipts == before.reward_receipts, label + " no deferred award")
			bridge_rows.append({"view": view, "rate": rate, "entry": BRIDGE_ENTRY, "path": BRIDGE_EXIT, "exit_keys": keys})
			if not failures.is_empty():
				return false
	return true

func _dry_trial(route: Array, tier: int) -> void:
	if route[0] not in BRIDGE_VIEWS:
		await super._dry_trial(route, tier)
		return
	var label := "%s_t%d_dry" % [route[0], tier]
	if not await _reset(route, label, tier, 60, false):
		return
	var origin: Vector2 = main.hero
	var pack: Dictionary = game.pack().duplicate(true)
	var rng: int = game.rng.state
	var source: RefCounted = main.rod_family.cast_for(route[0])
	await driver.tap_key(KEY_SPACE)
	var shown: Dictionary = main.rod_dry_snapshot()
	if not check(shown.enabled and shown.valid and shown.view == route[0] and shown.tier == tier and main.tool_timeline_duration() == 0.48, label + " dry native context"):
		return
	var keys: Array[int] = []
	for tick: int in range(33):
		shown = main.rod_dry_snapshot()
		if not shown.enabled:
			break
		if not check(shown.valid and shown.tier == tier and shown.pose.commands == source.prepare(main.tool_timeline_elapsed(), origin).commands, label + " dry exact rigid source"):
			return
		check(main.fishing == null and not main.rod_review_snapshot().enabled and main.rod_exit_values.is_empty(), label + " no fishing session or terminal packet")
		var frame: int = shown.pose.frame
		if not keys.has(frame):
			keys.append(frame)
			if capture and frame in [BRIDGE_ENTRY, 4]:
				await _family_photo(label, "dry_" + str(frame), "cast")
		if tick == 10:
			game.equipment = (tier + 1) % 4
		driver.step()
	check(keys == [0, 1, 2, 3, BRIDGE_ENTRY, 4, 5, 6] and main.tool_action_timer == 0, label + " every active source key then idle")
	check(main.hero == origin and game.energy == 100 and game.rng.state == rng, label + " no movement, fee or RNG")
	check(game.inventory == pack.inventory and game.reward_receipts == pack.reward_receipts and game.collection == pack.collection and game.skills == pack.skills, label + " no dry reward")
	dry.append({"view": route[0], "tier": tier, "keys": keys, "origin": origin})

func _finish_family(status: String) -> void:
	var file := FileAccess.open(output_root + "/bridge_checks03.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({
			"schema": "lv_rod_private_bridge_native_results03", "status": status,
			"bridge_cases": bridge_rows, "capture": capture, "normal_publication": false,
		}, "\t"))
		file.close()
	await super._finish_family(status)

