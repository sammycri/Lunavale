extends "res://tests/playtest_vertical_slice.gd"
## A campaign with complete managed schedules skips the redundant standard graph.

const SAVE_PATH := "user://playtests/e5/campanha-a/state.json"


func _start() -> void:
	var profile := OS.get_environment("LUNAVALE_E5_PERF_PROFILE").replace("\\", "/").simplify_path()
	var user_dir := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if profile.is_empty() or not user_dir.begins_with(profile + "/") or FileAccess.file_exists(SAVE_PATH) \
			or OS.get_cmdline_user_args() != PackedStringArray(["--e3-preview", "--e5-playtest=campanha-a"]):
		push_error("Use a fresh isolated campaign profile to test the standard NPC router.")
		quit(1)
		return
	_open_preview()
	var scene := root.get_node_or_null("Lunavale")
	if scene == null:
		push_error("The campaign could not open the router fixture.")
		quit(1)
		return
	scene.set_process(false)
	var instruments: GDScript = load("res://tests/benchmark_e5_instrumentation.gd")
	var router: RefCounted = instruments.ProfiledRouter.new()
	scene.npc_routine = router

	scene.set_region("town", Vector2(820, 673), false)
	if router.setup_calls != 0:
		push_error("The expanded town configured an unused standard router.")
		quit(1)
		return

	var celia: Dictionary = scene._person("celia")
	scene._managed_ids.erase("celia")
	scene.set_region("town", Vector2(820, 673), false)
	var destination: Dictionary = scene.standard_npc_destination(celia)
	if router.setup_calls != 1 or not destination.get("available", false) or router._cells.is_empty():
		push_error("A potentially standard resident lost access to the fallback router.")
		quit(1)
		return

	scene._managed_ids.append("celia")
	scene.expanded_exteriors = false
	scene.configure_standard_npc_router()
	if router.setup_calls != 2:
		push_error("The compatibility campaign stopped configuring the standard router.")
		quit(1)
		return
	print("PASS: expanded campaign skips the unused standard router, mixed and compatibility campaigns configure it.")
	quit()

