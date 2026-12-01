extends SceneTree
## Observational E0 reproduction. A passing harness does not approve NPC life,
## dialogue presentation, scene composition, or human dungeon discoverability.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const RESULT_PATH = "res://test-results/e0_reproduction_observations.json"
var game: Node
var main: Node
var driver: RefCounted
var directory: String
var failures: Array[String] = []
var checks := 0
var observations: Array[Dictionary] = []
var initial_sources: Dictionary

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message)

func _sources() -> Dictionary:
	var result: Dictionary = {}
	for path: String in ["res://project.godot","res://scenes/main.tscn","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/world.gd","res://scripts/npc_routine.gd","res://scripts/interface.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://tests/test_e0_reproduction.gd"]:
		result[path] = FileAccess.get_sha256(path)
	return result

func _static_props_hash() -> String:
	var props: Array = main.world.props.duplicate(true)
	for prop: Dictionary in props: prop.erase("occlusion_alpha")
	return var_to_str(props).sha256_text()

func _run() -> void:
	initial_sources = _sources()
	game = root.get_node("Game")
	directory = "user://e0_reproduction_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override = directory+"/state.json"
	root.size = Vector2i(960,540)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver = Driver.new(main)
	await driver.settle()
	_check(await driver.activate_button("Nova história"),"New journey starts with focused keyboard input")
	_check(await driver.activate_button("Abrir a porta"),"Prologue closes with focused keyboard input")
	_check(await driver.travel("town"),"Town reached by walking from the real farm spawn")
	var props_hash: String = _static_props_hash()
	observations.append({"case":"scene_new","region":"town","static_props_hash":props_hash,"comparison":"Asset, position, size, tint, depth and collision definitions; transient occlusion_alpha excluded","visual_evidence":"docs/evidence/e0_town_sign.png; separate GPU capture, not rendered by this harness"})
	await _observe("new")
	await driver.tap_key(KEY_ESCAPE)
	_check(await driver.activate_button("Menu principal"),"Pause returns to title through real input")
	_check(await driver.activate_button("Continuar"),"Title restores the isolated save through real input")
	_check(main.world.region=="town","Continue restores town")
	_check(_static_props_hash()==props_hash,"Continue reconstructs the same static prop definitions")
	observations.append({"case":"scene_continue","region":"town","static_props_hash":_static_props_hash(),"comparison":"Same static definitions after reload; does not claim a second rendered capture"})
	await _observe("continue")
	# This declared clock fixture isolates the proximity rule from travel time.
	game.minutes = 720
	var celia: Dictionary = main._person("celia")
	var before: Vector2 = main.npc_position(celia)
	await driver.advance(2)
	var nearby: Dictionary = main.npc_states.celia
	observations.append({"case":"proximity_without_conversation","fixture":"Clock changed to day1 12:00 while hero remains beside Celia; no NPC position, route, or animation edits","minutes":game.minutes,"modal":main.ui.modal,"hero_distance":main.hero.distance_to(before),"distance_walked":before.distance_to(main.npc_position(celia)),"pending_route_points":nearby.route.size(),"moving":nearby.moving,"activity":nearby.activity})
	_check(not main.ui.modal and nearby.route.size()>0,"Proximity observation has an actual pending schedule route without conversation")
	_check(await driver.walk_to(Vector2(800,750)),"Hero walks away using normal movement")
	await driver.advance(3)
	observations.append({"case":"proximity_released","fixture":"No new fixture; hero walked away","npc_displacement":before.distance_to(main.npc_position(celia)),"activity":main.npc_states.celia.activity,"moving":main.npc_states.celia.moving})
	_check(before.distance_to(main.npc_position(celia))>1,"Resident can resume movement after proximity clears")
	await _finish()

func _observe(origin: String) -> void:
	var celia: Dictionary = main._person("celia")
	var before: Vector2 = main.npc_position(celia)
	var moving_frames := 0
	for second: int in range(10):
		await driver.advance(1)
		if main.npc_states.celia.moving: moving_frames += 1
	var state: Dictionary = main.npc_states.celia
	observations.append({"case":"npc_rest_"+origin,"origin":origin,"fixture":"No progression or clock fixture in this observation; normal morning schedule","day":game.day,"minutes":game.minutes,"duration_simulated_seconds":10,"npc":"celia","activity_label":state.activity,"position_before":[before.x,before.y],"position_after":[state.pos.x,state.pos.y],"displacement":before.distance_to(state.pos),"moving_samples":moving_frames,"samples":10,"pending_route_points":state.route.size(),"render_states_available":["idle","walk"],"meaning":"Records stillness and activity label, not proof of an activity animation"})
	_check(await driver.approach_npc("celia"),"Celia reached by normal walking for "+origin)
	var friendship_before: int = int(game.relations.get("celia",0))
	var talked_before: bool = game.flag("talk_celia")
	await driver.tap_key(KEY_E)
	_check(main.ui.modal,"E opens the resident interaction for "+origin)
	var buttons: Array[String] = []
	var texts: Array[String] = []
	for node: Node in main.ui.panel.find_children("*","",true,false):
		if node is Button and node.is_visible_in_tree(): buttons.append(node.text)
		elif (node is Label or node is RichTextLabel) and node.is_visible_in_tree() and not node.text.is_empty(): texts.append(node.text)
	observations.append({"case":"dialogue_"+origin,"origin":origin,"input":"E, without calling interact/show_npc or emitting button signals","modal":main.ui.modal,"screen_id":main.ui.screen_id,"buttons":buttons,"texts":texts,"friendship_before":friendship_before,"friendship_after_open":int(game.relations.get("celia",0)),"talk_flag_before":talked_before,"talk_flag_after_open":game.flag("talk_celia"),"meaning":"The opening itself records Game.talk; content is presented in the generic action panel"})
	_check(await driver.activate_button("Até logo"),"Dialogue closes by keyboard for "+origin)
	_check(not main.ui.modal,"Closing dialogue restores world control for "+origin)

func _finish() -> void:
	failures.append_array(driver.failures)
	var final_sources := _sources()
	_check(initial_sources==final_sources,"Observed source stayed unchanged throughout reproduction")
	var report := {"captured_utc":Time.get_datetime_string_from_system(true),"engine":Engine.get_version_info().string,"render_driver":DisplayServer.get_name(),"version":ProjectSettings.get_setting("application/config/version"),"status":"PASS" if failures.is_empty() else "FAIL","checks":checks,"failures":failures,"source_sha256_before":initial_sources,"source_sha256":final_sources,"observations":observations,"input_events":driver.event_count,"simulated_seconds":driver.simulated_seconds,"trace":driver.trace,"personal_save_accessed":false,"limits":["Headless functional observations, no artistic approval","Geometry-aware navigation, no human discovery test","No physical hardware/focus certification","Original player launch path and save remain unknown"]}
	driver.release_all()
	driver.main = null
	driver.tree = null
	driver = null
	var teardown: Dictionary = await Shutdown.shutdown(self,main)
	main = null
	if not teardown.released: failures.append("Scene/audio teardown: "+str(teardown.retained))
	report.teardown = teardown
	report.status = "PASS" if failures.is_empty() else "FAIL"
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var output := FileAccess.open(RESULT_PATH,FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	game.save_override = ""
	for file: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+file)
	DirAccess.remove_absolute(directory)
	for failure: String in failures: push_error(failure)
	print("%s: %d E0 reproduction harness checks; observations do not approve experience."%[report.status,checks])
	quit(0 if failures.is_empty() else 1)
