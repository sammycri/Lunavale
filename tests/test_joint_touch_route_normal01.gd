extends SceneTree
## BL-011.04. The crop from the continuous tool route, with real GUI touches,
## automatic Godot mouse emulation, and normal scene interruption/reload.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const Grid = preload("res://scripts/world_grid.gd")
const MAIN := "res://scripts/main.gd"
const MAIN_SHA := "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26"
const ADAPTER := "res://scripts/touch_controls.gd"
const ADAPTER_SHA := "4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c"
const BASE := "res://docs/evidence/e1_joint_tool_route_20261112/test_joint_tool_route_normal02.gd.txt"
const BASE_SHA := "d8ad875e69e23f96cf18ca60932331265a7aee35d17cee8dbd29b1729e1cd585"
const CROP := Vector2i(18, 20)
const ACTIONS := ["move_left", "move_right", "move_up", "move_down", "run", "use_tool", "pause"]

class Readback extends Node:
	var events: Array[Dictionary] = []
	func _input(event: InputEvent) -> void: record("input", event)
	func _unhandled_input(event: InputEvent) -> void: record("unhandled", event)
	func record(phase: String, event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			events.append({"phase":phase, "kind":"mouse", "device":event.device,
				"position":event.position, "pressed":event.pressed})
		elif event is InputEventScreenTouch:
			events.append({"phase":phase, "kind":"touch", "finger":event.index,
				"position":event.position, "pressed":event.pressed, "canceled":event.canceled})
		elif event is InputEventAction and event.action in [&"move_down", &"use_tool", &"pause"]:
			events.append({"phase":phase, "kind":"action", "action":str(event.action), "pressed":event.pressed})

var main: Node
var game: Node
var driver: RefCounted
var readback: Readback
var rate := 60
var output := ""
var private_slot := ""
var before: Dictionary = {}
var original: Dictionary = {}
var previous_emulation := false
var checks := 0
var failures: Array[String] = []
var cases: Array[Dictionary] = []
var stage := "startup"
var scenes := 0
var touch_events := 0
var device_events := 0

func _initialize() -> void:
	_run.call_deferred()

func check(condition: bool, label: String) -> bool:
	checks += 1
	if not condition:
		var error := stage + ": " + label
		failures.append(error)
		push_error(error)
	return condition

func sources() -> Dictionary:
	var pins := {}
	for path: String in [MAIN, ADAPTER, BASE, "res://project.godot", "res://scenes/main.tscn",
		"res://scripts/interface.gd", "res://scripts/player_preferences.gd", "res://scripts/game_state.gd",
		"res://tests/real_input_driver.gd", "res://tests/scene_shutdown.gd", get_script().resource_path]:
		pins[path] = FileAccess.get_sha256(path)
	return pins

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty():
			output = arg.trim_prefix("--evidence-root=")
		elif arg.begins_with("--rate=") and arg.trim_prefix("--rate=") in ["30", "60", "144"]:
			rate = int(arg.trim_prefix("--rate="))
		else:
			quit(2)
			return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	before = sources()
	previous_emulation = Input.emulate_mouse_from_touch
	if not check(before[MAIN] == MAIN_SHA and before[ADAPTER] == ADAPTER_SHA and before[BASE] == BASE_SHA,
		"Exact normal Main, touch adapter and approved joint route"):
		await finish()
		return
	game = root.get_node_or_null("Game")
	if not check(game != null and str(game.save_override).is_empty(), "Exclusive private save path"):
		await finish()
		return
	original = game.pack().duplicate(true)
	var folder := "user://joint_touch_route_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(folder) and DirAccess.make_dir_recursive_absolute(folder) == OK, "Fresh private save directory"):
		await finish()
		return
	private_slot = folder
	game.save_override = folder + "/story.json"
	var preferences := ConfigFile.new()
	preferences.set_value("preferences", "touch_controls", "on")
	preferences.set_value("preferences", "music", 0.0)
	preferences.set_value("preferences", "sfx", 0.0)
	if not check(preferences.save(folder + "/preferences.cfg") == OK, "Touch mode only in the private preference file"):
		await finish()
		return
	root.size = Vector2i(960, 540)
	root.content_scale_size = Vector2i(960, 540)
	Input.emulate_mouse_from_touch = true
	if await open_scene() and await gui_button("Nova história", 1) and await gui_button("Abrir a porta", 2):
		if check(main.started and not main.ui.modal, "First scene starts through touch and automatic emulation") and await driver.walk_to(Grid.center(CROP - Vector2i.DOWN), 3.2):
			if await live_pause() and await cancel_fingers() and await checkpoint_without_pending():
				await reload_then_mouse()
	await finish()

func open_scene() -> bool:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver = Driver.new(main, 1.0 / float(rate))
	readback = Readback.new()
	root.add_child(readback)
	scenes += 1
	await driver.settle()
	return check(main.get_script().resource_path == MAIN and main.touch_controls.get_script().resource_path == ADAPTER
		and main._body_seed_requested and main._watering_selected and main.ui.screen_id == "title",
		"Actual scene instance loads published touch, seed and watering and opens the title")

func raw_touch(finger: int, point: Vector2, pressed: bool, canceled: bool = false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = point
	event.pressed = pressed
	event.canceled = canceled
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	touch_events += 1

func tap_gui(point: Vector2, finger: int) -> void:
	raw_touch(finger, point, true)
	await driver.settle(2)
	raw_touch(finger, point, false)
	await driver.settle(3)

func gui_button(prefix: String, finger: int) -> bool:
	await driver.settle(3)
	if is_instance_valid(main.ui.panel):
		for node: Node in main.ui.panel.find_children("*", "Button", true, false):
			if node.is_visible_in_tree() and not node.disabled and node.text.begins_with(prefix):
				await tap_gui(node.get_global_rect().get_center(), finger)
				return true
	return check(false, "Visible touch button: " + prefix)

func toolbar(slot: int, finger: int) -> bool:
	await driver.settle(2)
	var button: Button = main.ui.tools_row.get_child(slot)
	var old_aim: Vector2 = main.facing
	var old_energy: float = game.energy
	await tap_gui(button.get_global_rect().get_center(), finger)
	return check(main.tool == slot and not main.ui.modal and main.facing == old_aim and game.energy == old_energy,
		"Toolbar touch changes only selected slot, without aiming or spending")

func point(control: String, offset: Vector2 = Vector2.ZERO) -> Vector2:
	return main.touch_controls.get_global_transform_with_canvas() * (main.touch_controls.control_rect(control).get_center() + offset)

func two_fingers(stick_index: int, tool_index: int, family: String) -> Dictionary:
	var size: Vector2 = main.touch_controls.control_rect("joystick").size
	var stick := point("joystick", Vector2(0, size.y * 0.20))
	var use := point("use_tool")
	var original_sequence: int = main.work_sequence
	var first_event := readback.events.size()
	raw_touch(stick_index, stick, true)
	await driver.settle(2)
	if not check(main.work_sequence == original_sequence and main.pending_tool_action.is_empty(),
		"Automatic joystick mouse press starts no gesture"): return {}
	driver.step()
	raw_touch(tool_index, use, true)
	await driver.settle(2)
	var owners: Dictionary = main.touch_controls.snapshot().owners
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	if not check(owners.get(stick_index) == "joystick" and owners.get(tool_index) == "use_tool"
		and intent.get("cell") == CROP and intent.get("family") == family and main.work_sequence == original_sequence + 1,
		"Two simultaneous owners start one actual south work gesture on the crop"): return {}
	var mouse_down := -1
	var finger_down := -1
	var mouse_leak := false
	for index: int in range(first_event, readback.events.size()):
		var event: Dictionary = readback.events[index]
		if event.kind == "mouse" and event.device == InputEvent.DEVICE_ID_EMULATION and event.pressed and event.position.distance_to(stick) < 0.1:
			if event.phase == "input" and mouse_down < 0: mouse_down = index
			if event.phase == "unhandled": mouse_leak = true
		elif event.kind == "touch" and event.phase == "input" and event.finger == stick_index and event.pressed and finger_down < 0:
			finger_down = index
	if not check(mouse_down >= first_event and finger_down > mouse_down and not mouse_leak,
		"Godot sends device -1 MouseDown before ScreenTouch; the world never receives it"): return {}
	return {"intent":intent, "stick":stick, "use":use, "owners":owners, "mouse_down":mouse_down, "finger_down":finger_down}

func all_released() -> bool:
	if not main.touch_controls.snapshot().owners.is_empty(): return false
	for action: String in ACTIONS:
		if Input.is_action_pressed(action): return false
	return true

func settle_contact() -> void:
	for step: int in range(ceili(0.55 / driver.dt)):
		if main.tool_action_timer <= 0: break
		driver.step()

func live_pause() -> bool:
	stage = "focus interruption during switched hoe"
	if not await toolbar(0, 5): return false
	var context := await two_fingers(11, 12, "hoe")
	if context.is_empty() or not await toolbar(1, 13): return false
	var timer: float = main.tool_action_timer
	var energy: float = game.energy
	if not check(main.active_work_intent == context.intent and not game.plot_status(CROP).tilled, "Slot change preserves uncooked hoe windup"): return false
	main.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var checkpoint := FileAccess.get_sha256(game.save_override)
	main.notification(NOTIFICATION_APPLICATION_PAUSED)
	await driver.advance(0.30)
	if not check(main._app_interrupted and main.ui.screen_id == "pause" and not main.touch_controls.enabled() and all_released()
		and main.tool_action_timer == timer and main.active_work_intent == context.intent and game.energy == energy
		and not game.plot_status(CROP).tilled and not checkpoint.is_empty() and FileAccess.get_sha256(game.save_override) == checkpoint,
		"Focus/suspend notifications release both fingers and freeze one private checkpoint and the live gesture"): return false
	raw_touch(12, context.use, false, true)
	raw_touch(11, context.stick, false, true)
	main.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	if not await gui_button("Continuar", 14): return false
	if not check(not main.ui.modal and main.touch_controls.enabled() and all_released(), "Fresh touch resumes with no resurrected action"): return false
	await settle_contact()
	if not check(game.plot_status(CROP).tilled and not game.plot_status(CROP).planted and game.energy == energy - 3.0
		and main.work_sequence == context.intent.sequence and main.active_work_intent.is_empty(),
		"Original hoe commits once after live resume, even with seeds selected"): return false
	cases.append({"case":"focus_live_resume", "frozen":context, "checkpoint_sha256":checkpoint,
		"committed_once":true, "selected_after":main.tool, "released":all_released()})
	return true

func cancel_fingers() -> bool:
	stage = "canceled native fingers during switched seed"
	var seeds: int = game.count("seed")
	var context := await two_fingers(21, 22, "seed")
	if context.is_empty() or not await toolbar(2, 23): return false
	raw_touch(22, context.use, false, true)
	raw_touch(21, context.stick, false, true)
	await driver.settle(2)
	if not check(all_released() and main.active_work_intent == context.intent and not game.plot_status(CROP).planted,
		"ScreenTouch cancellation releases physical commands without replacing the committed seed intent"): return false
	await settle_contact()
	if not check(game.plot_status(CROP).planted and not game.plot_status(CROP).watered and game.count("seed") == seeds - 1
		and main.work_sequence == context.intent.sequence and main.active_work_intent.is_empty(),
		"Seed contact completes once, with no queued watering after the canceled fingers"): return false
	cases.append({"case":"canceled_native_fingers", "frozen":context, "seed_delta":game.count("seed") - seeds,
		"selected_after":main.tool, "released":all_released()})
	return true

func checkpoint_without_pending() -> bool:
	stage = "suspend and stop pending watering"
	var context := await two_fingers(31, 32, "watering")
	if context.is_empty() or not await toolbar(4, 33): return false
	main.notification(NOTIFICATION_APPLICATION_PAUSED)
	var checkpoint: Variant = JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
	var checkpoint_sha := FileAccess.get_sha256(game.save_override)
	if not check(main.ui.screen_id == "pause" and all_released() and main.active_work_intent == context.intent
		and checkpoint is Dictionary and checkpoint.get("version") == 5 and not checkpoint.has("active_work_intent")
		and not game.plot_status(CROP).watered and not checkpoint_sha.is_empty(),
		"Suspend writes Save5 without serializing the pending action or watering the crop"): return false
	raw_touch(32, context.use, false, true)
	raw_touch(31, context.stick, false, true)
	cases.append({"case":"suspend_private_checkpoint", "frozen":context, "checkpoint_sha256":checkpoint_sha,
		"saved_energy":checkpoint.energy, "saved_plot":checkpoint.plots.get("18,20"), "released":all_released()})
	await close_scene()
	return true

func reload_then_mouse() -> bool:
	stage = "second normal scene and ordinary mouse"
	if not await open_scene() or not await gui_button("Continuar", 41): return false
	await driver.advance(0.52)
	var checkpoint: Dictionary = cases.back()
	if not check(main.started and not main.ui.modal and all_released() and main.active_work_intent.is_empty()
		and main.tool_action_timer <= 0 and game.plot_status(CROP).planted and not game.plot_status(CROP).watered
		and game.last_load_result.get("reason_code") == "loaded" and FileAccess.get_sha256(game.save_override) == checkpoint.checkpoint_sha256,
		"Second scene loads the primary checkpoint; interrupted watering never replays"): return false
	if not await toolbar(2, 42): return false
	var sequence: int = main.work_sequence
	var observed_from := readback.events.size()
	await driver.mouse_click_world(Grid.center(CROP))
	var aim: Dictionary = main.active_work_intent.duplicate(true)
	var ordinary_press := false
	for row: Dictionary in readback.events.slice(observed_from):
		if row.kind == "mouse" and row.phase == "input" and row.device != InputEvent.DEVICE_ID_EMULATION and row.pressed: ordinary_press = true
	if not check(ordinary_press and aim.get("cell") == CROP and aim.get("family") == "watering"
		and main.work_sequence == sequence + 1 and not game.plot_status(CROP).watered,
		"Ordinary mouse still aims and begins one new watering after automatic-emulated touch"): return false
	await settle_contact()
	if not check(game.plot_status(CROP).watered and all_released() and main.active_work_intent.is_empty()
		and main.work_sequence == sequence + 1, "Only the fresh mouse gesture waters the restored crop"): return false
	cases.append({"case":"normal_continue_then_ordinary_mouse", "restored_pending":false, "mouse_intent":aim,
		"checkpoint_sha256":checkpoint.checkpoint_sha256, "normal_scene_count":scenes, "released":all_released()})
	return true

var recorded_input: Array[Dictionary] = []

func close_scene() -> void:
	if is_instance_valid(readback):
		recorded_input.append_array(readback.events)
		readback.queue_free()
		readback = null
	if driver != null:
		driver.release_all()
		device_events += driver.event_count
		for message: String in driver.failures: check(false, "Driver: " + message)
		driver.main = null
		driver.tree = null
		driver = null
	if is_instance_valid(main):
		var result: Dictionary = await Shutdown.shutdown(self, main)
		check(result.released, "Normal scene and audio release")
		main = null

func finish() -> void:
	await close_scene()
	Input.emulate_mouse_from_touch = previous_emulation
	var restored := false
	if not private_slot.is_empty():
		game.save_override = ""
		restored = check(game.unpack(original), "Restore original isolated Game state")
		for name: String in DirAccess.get_files_at(private_slot):
			check(DirAccess.remove_absolute(private_slot + "/" + name) == OK, "Remove only owned save")
		check(DirAccess.remove_absolute(private_slot) == OK, "Remove owned save directory")
	var after := sources()
	check(before == after, "All pinned runtime and evidence bytes are stable")
	check(cases.size() == 4 and scenes == 2, "Four joined cases use two actual normal scene instances")
	var report := {"schema":"lv_joint_touch_route_normal01", "passed":failures.is_empty(), "rate":rate,
		"checks":checks, "failures":failures, "cases":cases, "scene_instances":scenes,
		"submitted_screen_touch_events":touch_events, "driver_keyboard_mouse_events":device_events, "observed_input":recorded_input,
		"sources_before":before, "sources_after":after, "private_progress_restored":restored,
		"scope":"Headless Godot InputEvents with automatic emulation enabled. Real GUI hotbar/title/Continue, two simultaneous touch owners, explicit focus/suspend notifications, controlled save, actual ordinary mouse. No hardware/OS focus, capture or production changes."}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	if file == null:
		quit(2)
		return
	file.store_string(JSON.stringify(report, "\t", true, true))
	file.close()
	print("JOINT TOUCH | Hz=", rate, " | checks=", checks, " | touch events=", touch_events, " | failures=", failures.size())
	quit(0 if failures.is_empty() else 1)
