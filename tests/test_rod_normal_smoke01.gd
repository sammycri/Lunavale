extends SceneTree
## Smoke on the actual normal Main and complete rod publication pointer.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const Routes = preload("res://tests/test_rod_directional_family01.gd")
const MainPath := "res://scripts/main.gd"
const POINTER := "res://assets/art/rod_actions_v1/publication.json"

var main: Node
var game: Node
var driver: RefCounted
var progress := ""
var old_override := ""
var original: Dictionary = {}
var baseline: Dictionary = {}
var output := ""
var checks := 0
var failures: Array[String] = []
var cases: Array[Dictionary] = []
var captures: Array[Dictionary] = []
var capture := false
var focus_lost := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)
	return ok

func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture":
			capture = true
		elif arg.begins_with("--evidence-root="):
			output = arg.trim_prefix("--evidence-root=")
	if not output.begins_with("res://test-results/") or ".." in output:
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(output)
	if await setup():
		for i: int in range(Routes.ROUTES.size()):
			var route: Array = Routes.ROUTES[i]
			await wet(route, i % 4)
			if not failures.is_empty():
				break
			await dry(route, i % 4)
			if not failures.is_empty():
				break
	check(cases.size() == 16, "Eight wet and eight dry normal routes")
	await finish()

func setup() -> bool:
	game = root.get_node_or_null("Game")
	if not check(game != null and str(game.save_override).is_empty(), "Exclusive test progress ownership"):
		return false
	old_override = str(game.save_override)
	original = game.pack().duplicate(true)
	var candidate := "user://normal_rod_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(candidate) and DirAccess.make_dir_recursive_absolute(candidate) == OK, "Own empty save directory"):
		return false
	progress = candidate
	game.save_override = progress + "/initial.json"
	var script := load(MainPath) as Script
	if not check(script != null and script.can_instantiate(), "Normal Main script available"):
		return false
	main = script.new()
	root.add_child(main)
	main.set_process(false)
	if not check(main.get_script().resource_path == MainPath and main.get("_rod_selected") == true and main.get("_rod_presentation") != null, "Actual normal Main selects the installed whole rod family"):
		return false
	driver = Driver.new(main, 1.0 / 60.0)
	root.size = Vector2i(960, 540)
	root.content_scale_size = Vector2i(960, 540)
	if main.music != null:
		main.music.set_volume(0)
	if capture and not await focus_capture():
		return false
	if not check(await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"), "Normal title/prologue inputs"):
		return false
	baseline = game.pack().duplicate(true)
	return true

func reset_route(route: Array, tier: int, bank: bool) -> bool:
	driver.release_all()
	main.ui.close()
	main.cancel_fishing()
	if not check(game.unpack(baseline.duplicate(true)), "Restore initial test pack"):
		return false
	game.save_override = progress + "/case_%d.json" % cases.size()
	main.set_region(route[1] if bank else "farm", route[2] if bank else Vector2(800, 544), false)
	if bank and not check(await driver.walk_to(route[3], 1.5 if route[0] in ["left", "up_left"] else 3.0), str(route[0]) + " approaches natural bank via input"):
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
	main.update_camera(0, true)
	return true

func wet(route: Array, tier: int) -> void:
	if not await reset_route(route, tier, true):
		return
	var origin: Vector2 = main.hero
	var target: Vector2 = main.fishing_target()
	var view: String = route[0]
	if not check(target.is_finite() and main.actor_direction(origin.direction_to(target)) == view, view + " normal target direction"):
		return
	await driver.tap_key(KEY_SPACE)
	if not check(main.fishing != null and main.bobber == target and game.energy == 97 and main.action_equipment_tier == tier, view + " normal session and one fee"):
		return
	var id: String = main.fishing_session_id
	var specimen: String = main.fishing_species.id
	var catch_fish := view in ["right", "up_left"]
	for i: int in range(20 * 60):
		if main.fishing == null or (main.fishing.state == "bite" if catch_fish else main.fishing.elapsed >= 0.23):
			break
		driver.step()
		if i % 120 == 119:
			await process_frame
	if not check(main.fishing != null, view + " live terminal context"):
		return
	var cast: Dictionary = main._hero_rod_visual(origin)
	var pose_id := "K7" if catch_fish else "K3a"
	if not check(cast.get("valid", false) and cast.pose.pose_id == pose_id, view + " normal atlas pose " + pose_id):
		return
	if capture:
		await photo(view, "native_" + pose_id, origin)
	var before: Dictionary = game.pack().duplicate(true)
	if catch_fish:
		if not check(main.fishing.snapshot().can_reel, view + " native bite"):
			return
		await driver.tap_key(KEY_SPACE)
	else:
		await driver.tap_key(KEY_ESCAPE)
	var terminal: Dictionary = main._hero_rod_visual(origin)
	check(main.fishing == null and main.attack_timer == 0.35 and terminal.get("valid", false) and terminal.pose.commands == cast.pose.commands, view + " same rendered entry after native finish")
	check(game.reward_receipts.has("fishing:" + id) == catch_fish, view + " native receipt only on a real catch")
	if capture:
		await photo(view, "withdrawal", origin)
	if catch_fish:
		check(game.count("fish") == int(before.inventory.get("fish", 0)) + 2 and int(game.collection.get(specimen, 0)) == int(before.collection.get(specimen, 0)) + 1, view + " one real catch credited")
	else:
		check(game.inventory == before.inventory and game.collection == before.collection, view + " cancellation grants nothing")
	await driver.advance(0.40)
	check(main._hero_rod_visual(origin).is_empty(), view + " normal return from withdrawal")
	cases.append({"view": view, "type": "wet", "tier": tier, "caught": catch_fish})

func dry(route: Array, tier: int) -> void:
	if not await reset_route(route, tier, false):
		return
	var origin: Vector2 = main.hero
	var pack: Dictionary = game.pack().duplicate(true)
	await driver.tap_key(KEY_SPACE)
	var start: Dictionary = main._hero_rod_visual(origin)
	check(main.fishing == null and main.action_equipment_tier == tier and start.get("valid", false) and start.pose.pose_id == "K0" and not start.has("tip"), str(route[0]) + " same authored dry tool with no line/boia")
	if capture:
		await driver.advance(0.28)
		var pose: Dictionary = main._hero_rod_visual(origin)
		check(pose.get("valid", false) and pose.pose.pose_id == "K4" and not pose.has("tip"), str(route[0]) + " captured dry release is tool-only")
		await photo(str(route[0]), "dry_K4", origin)
	await driver.advance(0.50)
	check(main._hero_rod_visual(origin).is_empty() and game.energy == 100 and game.inventory == pack.inventory and game.reward_receipts == pack.reward_receipts, str(route[0]) + " dry returns without reward or fee")
	cases.append({"view": route[0], "type": "dry", "tier": tier})

func focus_capture() -> bool:
	var stable := 0
	for i: int in range(120):
		if i % 30 == 0:
			DisplayServer.window_move_to_foreground()
			root.grab_focus()
		await process_frame
		stable = stable + 1 if DisplayServer.window_is_focused() else 0
		if stable >= 8:
			break
	if not check(stable >= 8 and not main.started, "Focus stable before normal first input"):
		return false
	root.focus_exited.connect(func(): focus_lost = true)
	return true

func photo(view: String, stage: String, origin: Vector2) -> void:
	main.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	if not check(not focus_lost and DisplayServer.window_is_focused() and not main._app_interrupted, view + " focused normal readback"):
		return
	var path := output + "/" + view + "_" + stage + ".png"
	var image := root.get_texture().get_image()
	check(image.get_size() == Vector2i(960, 540) and image.save_png(path) == OK, view + " normal original readback")
	var screen: Vector2 = driver.world_to_screen(origin)
	captures.append({"path": path, "sha256": FileAccess.get_sha256(path), "view": view, "stage": stage, "hero_screen": [screen.x, screen.y]})

func finish() -> void:
	if capture:
		check(not focus_lost and captures.size() == 24, "Complete eight-view normal readback")
	if driver != null:
		for label: String in driver.failures:
			check(false, label)
		driver.release_all()
		driver.main = null
		driver.tree = null
		driver = null
	if is_instance_valid(main):
		var result: Dictionary = await Shutdown.shutdown(self, main)
		check(result.released, "Normal scene released")
		main = null
	if not progress.is_empty():
		check(game.unpack(original), "Original in-memory pack restored")
		game.save_override = old_override
		for name: String in DirAccess.get_files_at(progress):
			check(DirAccess.remove_absolute(progress + "/" + name) == OK, "Delete own test progress")
		check(DirAccess.remove_absolute(progress) == OK, "Delete own empty progress directory")
	var report := {"schema": "lv_rod_normal_smoke01", "passed": failures.is_empty(), "checks": checks, "failures": failures, "cases": cases, "images": captures, "capture_focus_lost": focus_lost, "Main_sha256": FileAccess.get_sha256(MainPath), "normal_pointer": FileAccess.get_sha256(POINTER), "personal_save_accessed": false}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print(JSON.stringify({"checks": checks, "failures": failures.size(), "cases": cases.size()}))
	quit(0 if failures.is_empty() else 1)

