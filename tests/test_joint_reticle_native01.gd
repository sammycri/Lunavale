extends SceneTree
## Native input and raster witnesses for the work marker in the normal scene.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const SCENE := "res://scenes/main.tscn"
const MAIN := "res://scripts/main.gd"
const SOURCE_PINS := [SCENE, MAIN, "res://scripts/touch_controls.gd", "res://project.godot"]
const FARM_FEET := Vector2(592, 631)
const NORTH_CELL := Vector2i(18, 18)
const SOUTH_CELL := Vector2i(18, 20)
const WEST_CELL := Vector2i(17, 20)

var output := ""
var capture := false
var focus_lost := false
var main: Node
var game: Node
var driver: RefCounted
var save_dir := ""
var prior: Dictionary = {}
var before: Dictionary = {}
var samples: Array[Dictionary] = []
var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture" and not capture:
			capture = true
		elif arg.begins_with("--evidence-root=") and output.is_empty():
			output = arg.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if (capture and DisplayServer.get_name() == "headless") or DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	if await _setup():
		await _mining_marker()
		await _watering_marker()
	await _finish()

func _check(value: bool, label: String) -> bool:
	checks += 1
	if not value:
		failures.append(label)
		push_error(label)
	return value

func _pins() -> Dictionary:
	var pins := {}
	for path: String in SOURCE_PINS:
		pins[path] = FileAccess.get_sha256(path)
	return pins

func _setup() -> bool:
	before = _pins()
	game = root.get_node_or_null("Game")
	if not _check(game != null and str(game.save_override).is_empty(), "Private save ownership is free"):
		return false
	prior = game.pack().duplicate(true)
	save_dir = "user://reticle_native_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not _check(not DirAccess.dir_exists_absolute(save_dir) and DirAccess.make_dir_recursive_absolute(save_dir) == OK, "Create fresh private save"):
		save_dir = ""
		return false
	game.save_override = save_dir + "/state.json"
	root.size = Vector2i(960, 540)
	root.content_scale_size = Vector2i(960, 540)
	root.title = "Lunavale | mira no chão"
	var scene := load(SCENE) as PackedScene
	if not _check(scene != null, "Load the normal scene"):
		return false
	main = scene.instantiate()
	root.add_child(main)
	main.set_process(false)
	driver = Driver.new(main)
	if capture:
		var stable := 0
		for index: int in range(120):
			if index % 30 == 0:
				DisplayServer.window_move_to_foreground()
				root.grab_focus()
			await process_frame
			stable = stable + 1 if DisplayServer.window_is_focused() else 0
			if stable >= 8:
				break
		if not _check(stable >= 8, "Native window focused before input"):
			return false
		root.focus_exited.connect(func(): focus_lost = true)
	if not _check(await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"), "Start by the normal title and prologue"):
		return false
	main.set_region("farm", FARM_FEET, false)
	main.facing = Vector2.UP
	main.camera.force_update_scroll()
	return _check(main.world.walkable(FARM_FEET) and main.started and not main.ui.modal, "Farm fixture uses the real walkable map")

func _point(cell: Vector2i) -> void:
	var point := Vector2(cell * 32) + Vector2(16, 16)
	var event := InputEventMouseMotion.new()
	event.position = driver.world_to_screen(point)
	event.global_position = event.position
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await driver.settle(2)
	_check(main.pointer_work_point.distance_to(point) < 0.1, "Actual mouse hover records the requested world point")

func _mining_marker() -> void:
	await driver.tap_key(KEY_5)
	_check(main.mining_target_cell_snapshot().is_empty(), "Sword idle has no mining marker")
	await _sample("mining_plain", NORTH_CELL)
	await driver.tap_key(KEY_4)
	await _point(NORTH_CELL)
	var selected: Dictionary = main.mining_target_cell_snapshot()
	_check(selected.get("cell", Vector2i(-1, -1)) == NORTH_CELL and main.hero == FARM_FEET, "Mining marks the adjacent north cell without moving the player")
	await _sample("mining_north", NORTH_CELL)

func _watering_marker() -> void:
	await driver.tap_key(KEY_1)
	await _point(SOUTH_CELL)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.55)
	if not _check(game.plot_status(SOUTH_CELL).tilled, "Actual hoe prepares the witness plot"):
		return
	await driver.tap_key(KEY_3)
	await _point(SOUTH_CELL)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.60)
	var energy: float = game.energy
	_check(game.plot_status(SOUTH_CELL).watered and main.active_work_intent.is_empty(), "Normal watering reaches its single contact and completes recovery")
	_check(main.farm_target_cell() == SOUTH_CELL, "Unmoved pointer retains the wet plot in idle")
	await _sample("watering_idle_south", SOUTH_CELL)
	await _point(WEST_CELL)
	_check(main.farm_target_cell() == WEST_CELL and main.active_work_intent.is_empty() and game.plot_status(SOUTH_CELL).watered
		and not game.plot_status(WEST_CELL).watered and is_equal_approx(game.energy, energy), "Hover retargets in idle without a second effect or charge")
	await _sample("watering_idle_west", WEST_CELL)
	driver.press_key(KEY_D)
	await driver.advance(0.06)
	driver.release_key(KEY_D)
	_check(main.hero.distance_to(FARM_FEET) > 1.0 and main.pointer_work_point == Vector2.INF and main.facing == Vector2.RIGHT,
		"Actual movement clears stale pointer and restores directional targeting")
	await _sample("watering_after_walk", main.farm_target_cell())

func _sample(stage: String, cell: Vector2i) -> void:
	var top_left: Vector2 = driver.world_to_screen(Vector2(cell * 32))
	var bottom_right: Vector2 = driver.world_to_screen(Vector2((cell + Vector2i.ONE) * 32))
	var feet: Vector2 = driver.world_to_screen(main.hero)
	var snapshot: Dictionary = main.motion_snapshot()
	var row := {"stage": stage, "cell": [cell.x, cell.y], "cell_screen": [top_left.x, top_left.y, bottom_right.x, bottom_right.y],
		"hero_screen": [feet.x, feet.y], "hero": [main.hero.x, main.hero.y], "raw_facing": [main.facing.x, main.facing.y],
		"pointer_world": str(main.pointer_work_point), "state": snapshot.state, "direction": snapshot.direction, "energy": game.energy}
	if capture:
		main.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := output + "/" + stage + ".png"
		if _check(not focus_lost and DisplayServer.window_is_focused() and image.get_size() == Vector2i(960, 540)
			and image.save_png(path) == OK, stage + " focused native capture"):
			row["path"] = path
			row["sha256"] = FileAccess.get_sha256(path)
	samples.append(row)

func _finish() -> void:
	if driver != null:
		driver.release_all()
		driver = null
	if is_instance_valid(main):
		var teardown: Dictionary = await Shutdown.shutdown(self, main)
		_check(teardown.released, "Normal scene resources released")
	if not save_dir.is_empty():
		var restored: bool = game.unpack(prior)
		game.save_override = ""
		for filename: String in DirAccess.get_files_at(save_dir):
			_check(DirAccess.remove_absolute(save_dir.path_join(filename)) == OK, "Remove isolated save file")
		_check(DirAccess.remove_absolute(save_dir) == OK and restored, "Restore original in-memory progress")
	_check(before == _pins() and not focus_lost and samples.size() == 5, "Sources and full sample set remain stable")
	var result := {"schema": "lv_joint_reticle_native01", "passed": failures.is_empty(), "checks": checks,
		"failures": failures, "captures": capture, "sources": before, "samples": samples}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(result, "\t"))
		file.close()
	print(JSON.stringify({"passed": failures.is_empty(), "checks": checks, "samples": samples.size()}))
	quit(0 if failures.is_empty() and file != null else 1)
