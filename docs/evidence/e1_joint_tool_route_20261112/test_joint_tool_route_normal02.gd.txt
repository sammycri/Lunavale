extends SceneTree
## BL-011.04 functional continuity through the normal scene, at one fixed rate.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const NetFixture = preload("res://tests/net_opening_regression_wayfinding_fixture01.gd")
const Grid = preload("res://scripts/world_grid.gd")
const MAIN := "res://scripts/main.gd"
const MAIN_SHA := "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26"
const CROP := Vector2i(18, 20)
const ORE := Vector2i(48, 18)
const SOURCES := [MAIN, "res://scripts/dungeon_landmarks.gd", "res://scenes/main.tscn", "res://project.godot",
	"res://scripts/game_state.gd", "res://scripts/world.gd", "res://scripts/touch_controls.gd",
	"res://scripts/combat_feedback_layout.gd", "res://tests/real_input_driver.gd", "res://tests/scene_shutdown.gd",
	"res://tests/net_opening_regression_wayfinding_fixture01.gd", "res://assets/art/action_v5/manifest.json",
	"res://assets/art/action_v6/mining_publication.json", "res://assets/art/body_actions_v1/publication.json",
	"res://assets/art/rigid_actions_v1/watering/publication.json", "res://assets/art/rigid_actions_v1/sword/publication.json",
	"res://assets/art/rod_actions_v1/publication.json", "res://assets/art/net_actions_v1/publication.json"]
var output := ""
var rate := 60
var main: Node
var game: Node
var driver: RefCounted
var net_fixture = NetFixture.new()
var checks := 0
var failures: Array[String] = []
var observations: Array[Dictionary] = []
var initial: Dictionary = {}
var initial_sources: Dictionary = {}
var owned_save := ""
var tool_cases: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, message: String) -> bool:
	checks += 1
	if not ok:
		failures.append(message)
		push_error(message)
	return ok

func pins() -> Dictionary:
	var result := {}
	for path: String in SOURCES:
		result[path] = FileAccess.get_sha256(path)
	var test_path: String = get_script().resource_path
	result[test_path] = FileAccess.get_sha256(test_path)
	return result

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
	initial_sources = pins()
	if not check(initial_sources[MAIN] == MAIN_SHA and not initial_sources.values().has(""), "Exact normal scene sources"):
		await finish()
		return
	game = root.get_node_or_null("Game")
	if not check(game != null and str(game.save_override).is_empty(), "Private save path available"):
		await finish()
		return
	initial = game.pack().duplicate(true)
	var folder := "user://joint_tool_route_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(folder) and DirAccess.make_dir_recursive_absolute(folder) == OK, "Fresh isolated save directory"):
		await finish()
		return
	owned_save = folder
	game.save_override = owned_save + "/story.json"
	root.size = Vector2i(960, 540)
	root.content_scale_size = Vector2i(960, 540)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.music.set_volume(0)
	driver = Driver.new(main, 1.0 / float(rate))
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		await finish()
		return
	if check(net_fixture.ready(main) and main._sword_selected and main._body_seed_requested and main._watering_selected
		and main.mining_family_production_snapshot().get("valid", false) and main.mining_family_review_snapshot().is_empty()
		and main.tile_resource_review_snapshot().is_empty(), "All selected action families come from the normal scene"):
		if await farming() and await mineral_and_boundary() and await rod_and_boundaries():
			await forest_net_and_sword()
	await finish()

func slot(index: int) -> bool:
	await driver.tap_key(KEY_1 + index)
	return check(main.tool == index, "Real hotbar slot %d" % [index + 1])

func look(direction: Vector2) -> void:
	driver.steer(direction)
	driver.step()
	driver.release_all()
	driver.step()

func until_contact() -> bool:
	var budget := ceili(0.56 / driver.dt)
	for step: int in range(budget):
		if main.pending_tool_action.is_empty(): break
		driver.step()
	return check(main.pending_tool_action.is_empty() and main.tool_action_timer > 0, "One action reaches contact before recovering")

func recover() -> void:
	for step: int in range(ceili(0.7 / driver.dt)):
		if main.tool_action_timer <= 0 and main.attack_timer <= 0 and main.net_timer <= 0 and not main.sword_active: break
		driver.step()

func begin_work(index: int, family: String, target: Vector2i) -> Dictionary:
	if not await slot(index): return {}
	var sequence: int = main.work_sequence
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	if not check(intent.get("family") == family and intent.get("cell") == target and main.work_sequence == sequence + 1
		and not main.pending_tool_action.is_empty(), "Actual Space captures one work intent: " + family): return {}
	return intent

func swap_while_working(next_slot: int, frozen: Dictionary) -> bool:
	if not await slot(next_slot): return false
	await driver.tap_key(KEY_SPACE)
	return check(main.active_work_intent == frozen and main.work_sequence == int(frozen.sequence)
		and not main.pending_tool_action.is_empty(), "Selection and repeated use leave the captured work untouched")

func farming() -> bool:
	if not await driver.walk_to(Grid.center(CROP - Vector2i.DOWN), 3.2): return false
	look(Vector2.DOWN)
	var seeds: int = game.count("seed")
	for action: Array in [[0, "hoe", "tilled", "soil"], [1, "seed", "planted", "soil"], [2, "watering", "watered", "water"]]:
		var before: float = game.energy
		var frozen := await begin_work(action[0], action[1], CROP)
		if frozen.is_empty() or not await swap_while_working(int(action[0]) + 1, frozen): return false
		if not check(not bool(game.plot_status(CROP)[action[2]]), "No farm mutation before contact"): return false
		if action[0] == 0:
			var timer: float = main.tool_action_timer
			await driver.tap_key(KEY_ESCAPE)
			await driver.advance(0.25)
			if not check(main.ui.screen_id == "pause" and main.tool_action_timer == timer and main.active_work_intent == frozen,
				"Actual pause freezes the switched-away hoe"): return false
			if not await driver.activate_button("Continuar"): return false
		if not await until_contact(): return false
		var marks: Array = main.contact_marks.duplicate(true)
		if not check(bool(game.plot_status(CROP)[action[2]]) and is_equal_approx(game.energy, before - 3.0)
			and marks.size() == 1 and marks[0].kind == action[3], "Captured farm action commits once at its own feedback mark"): return false
		observations.append({"case":action[1], "region":"farm", "intent":frozen, "selected_next":main.tool, "mark":marks[0], "energy_delta":before - game.energy})
		tool_cases.append(action[1])
		recover()
		if not check(main.active_work_intent.is_empty() and is_equal_approx(game.energy, before - 3.0), "Farm recovery never repeats the effect"): return false
	return check(game.count("seed") == seeds - 1 and game.plot_status(CROP).planted and game.plot_status(CROP).watered,
		"Three gestures share the same planted and watered tile in one session")

func mineral_and_boundary() -> bool:
	var ore: Dictionary = {"id":"test:joint_route_copper", "kind":"copper", "tile_origin":ORE,
		"tile_size":Vector2i.ONE, "pos":Grid.center(ORE), "hp":1}
	main.world.resources.append(ore)
	main.world.refresh_resource_navigation()
	if not await driver.walk_to(Grid.center(ORE - Vector2i.DOWN), 3.2): return false
	look(Vector2.DOWN)
	var before: int = game.count("copper")
	var xp: int = game.skills.mining
	var energy: float = game.energy
	var frozen := await begin_work(3, "pickaxe", ORE)
	if frozen.is_empty() or not await swap_while_working(4, frozen) or not await until_contact(): return false
	if not check(ore.hp == 0 and game.removed.has(ore.id) and game.count("copper") == before + 1 and game.skills.mining == xp + 8
		and is_equal_approx(game.energy, energy - 4) and main.particles.size() == 1 and main.contact_marks.size() == 1,
		"Real mineral contact yields one reward, one charge, one particle and one mark"): return false
	var timer: float = main.tool_action_timer
	var text: Array = main.particles.duplicate(true)
	var marks: Array = main.contact_marks.duplicate(true)
	await driver.tap_key(KEY_M)
	await driver.advance(0.24)
	if not check(main.ui.modal and main.world.region == "farm" and main.tool_action_timer == timer and main.particles == text
		and main.contact_marks == marks, "Map preview freezes live feedback without transitioning"): return false
	if not await driver.activate_button("Voltar"): return false
	recover()
	var last_life := 0.0
	driver.press_key(KEY_D)
	for step: int in range(ceili(0.4 / driver.dt)):
		if main.world.region != "farm": break
		last_life = float(main.particles[0].life) if not main.particles.is_empty() else 0.0
		driver.step()
	driver.release_all()
	if not check(main.world.region == "town" and last_life > driver.dt and main.particles.is_empty()
		and main.contact_marks.is_empty() and main.active_work_intent.is_empty() and game.count("copper") == before + 1,
		"Automatic boundary clears still-live reward and preserves the transaction"): return false
	observations.append({"case":"pickaxe", "region":"farm→town", "intent":frozen, "selected_next":main.tool,
		"last_old_feedback_life":last_life, "arrival_particles":main.particles.size(), "copper_delta":game.count("copper") - before})
	tool_cases.append("pickaxe")
	return true

func rod_and_boundaries() -> bool:
	if not await driver.travel("lake") or not await driver.walk_to(Vector2(1120, 620), 4.2): return false
	look(Vector2.RIGHT)
	if not await slot(5): return false
	var fish_before: int = game.count("fish")
	await driver.tap_key(KEY_SPACE)
	var session: RefCounted = main.fishing
	if not check(session != null and main._rod_selected, "Real shoreline launches the signed rod"): return false
	await driver.tap_key(KEY_7)
	if not check(main.tool == 5 and main.fishing == session, "Casting locks tool changes for the active rod session"): return false
	await driver.tap_key(KEY_ESCAPE)
	if not check(main.fishing == null and not main.ui.modal and game.count("fish") == fish_before, "Escape cancels rod without reward or pause overlay"): return false
	recover()
	await driver.tap_key(KEY_SPACE)
	if not check(main.fishing != null, "Second cast starts after actual cancellation"): return false
	for step: int in range(ceili(6.0 / driver.dt)):
		if main.fishing == null or main.fishing.state == "bite": break
		driver.step()
	if not check(main.fishing != null and main.fishing.state == "bite" and float(main.fishing.snapshot().bobber_depth) >= 0.99,
		"Published bobber submerges before the reel press"): return false
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.1)
	if not check(main.fishing == null and game.count("fish") == fish_before + 2 and main.particles.size() == 1,
		"One real reel yields exactly two fish and one local name particle"): return false
	observations.append({"case":"rod", "region":"lake", "fish_delta":game.count("fish") - fish_before,
		"canceled_without_reward":true, "blocked_slot_during_cast":true, "local_particle":main.particles[0].text})
	tool_cases.append("rod")
	recover()
	if not await driver.travel("forest"): return false
	return check(main.fishing == null and not main._rod_presentation.has_withdrawal() and main.particles.is_empty()
		and game.count("fish") == fish_before + 2 and game.plot_status(CROP).watered,
		"Real lake→town→forest transitions retain farming/reward and clear fishing presentation")

func forest_net_and_sword() -> bool:
	if not await driver.walk_to(Vector2(800, 544), 3.2): return false
	look(Vector2.DOWN)
	var delay := NetFixture.contact_step(driver.dt)
	var bug: Dictionary = net_fixture.aimed(main, "test:joint_route_butterfly", "down", delay)
	var future := NetFixture.future(main, bug, delay)
	if not check(net_fixture.intersects("down", main.hero, future) and main.world.has_line_of_sight(main.hero, future), "Controlled moving butterfly reaches the signed opening"): return false
	main.world.bugs.append(bug)
	var species: Dictionary = main.bug_species(bug)
	var category: String = str(species.category)
	var count: int = game.count(category)
	var collection_count: int = int(game.collection.get(species.id, 0))
	if not await slot(6): return false
	await driver.tap_key(KEY_SPACE)
	var net_context: Dictionary = main._net_context.duplicate(true)
	if not await slot(4): return false
	await driver.tap_key(KEY_SPACE)
	if not check(main.net_pending and main._net_context == net_context and not main.sword_active, "Switching away cannot retarget a live net or launch the sword early"): return false
	for step: int in range(ceili(0.25 / driver.dt)):
		if not main.net_pending: break
		driver.step()
	var net_result := {"case":"net", "region":"forest", "capture_id":bug.id, "species":species.id, "category":category,
		"selected_next":main.tool, "context":net_context, "world_particles":main.particles.size(), "toast":main.ui.toast_label.text,
		"removed":game.removed.has(bug.id), "inventory_delta":game.count(category) - count,
		"collection_delta":int(game.collection.get(species.id, 0)) - collection_count, "consumed":main._net_context.get("consumed", false)}
	observations.append(net_result)
	if not check(net_result.removed and net_result.inventory_delta == 1 and net_result.collection_delta == 1 and net_result.consumed
		and net_result.toast.contains("caderno de campo") and net_result.world_particles == 0,
		"Capture commits once with HUD toast and no world text over the actor"): return false
	tool_cases.append("net")
	recover()
	var enemy: Dictionary = {"id":"test:joint_route_slime", "kind":"slime", "pos":main.hero + Vector2(0, 23),
		"hp":100.0, "max_hp":100.0, "cooldown":100.0, "windup":0.0, "hurt":0.0, "path":PackedVector2Array()}
	main.enemies.append(enemy)
	var damage: float = game.damage()
	await driver.tap_key(KEY_SPACE)
	var sword: Dictionary = main._sword_action.duplicate(true)
	if not await slot(6): return false
	await driver.tap_key(KEY_SPACE)
	if not check(main.sword_pending and main._sword_action == sword and not main.net_pending and enemy.hp == 100.0,
		"Switching away cannot retarget a live sword or launch the net early"): return false
	for step: int in range(ceili(0.25 / driver.dt)):
		if not main.sword_pending: break
		driver.step()
	var hits: Array = main._sword_action.marks
	var motion: Dictionary = main.motion_snapshot()
	var visual: Dictionary = main.prepare_sword_visual(main.hero, 47.0, int(motion.equipment_tier))
	var layout: Dictionary = main.prepare_combat_feedback(motion, visual)
	if not check(is_equal_approx(float(enemy.hp), 100.0 - damage) and hits.size() == 1 and main.particles.size() == 1
		and main.particles[0].get("sword_feedback_enemy") == enemy.id and main.combat_feedback_visible()
		and layout.has(enemy.id) and layout[enemy.id].bounds.has_area(),
		"The sword commits one signed hit; switched-away feedback remains attached to the same enemy"): return false
	observations.append({"case":"sword", "region":"forest", "selected_next":main.tool, "damage":damage,
		"hit_marks":hits.duplicate(true), "particle":main.particles[0].duplicate(true), "feedback_enemy_bounds":str(layout[enemy.id].bounds)})
	tool_cases.append("sword")
	recover()
	return check(is_equal_approx(float(enemy.hp), 100.0 - damage) and main._sword_action.is_empty() and main._net_context.is_empty(),
		"Final recovery leaves both action contexts empty with no repeat damage")

func finish() -> void:
	var driver_trace: Array = []
	var input_events := 0
	var frames := 0
	if driver != null:
		driver.release_all()
		for item: String in driver.failures: check(false, "Driver: " + item)
		driver_trace = driver.trace.duplicate(true)
		input_events = driver.event_count
		frames = driver.frame_count
		driver.main = null
		driver.tree = null
		driver = null
	if is_instance_valid(main):
		var released: Dictionary = await Shutdown.shutdown(self, main)
		check(released.released, "Scene and audio release")
		main = null
	var restored := false
	if not owned_save.is_empty():
		game.save_override = ""
		restored = check(game.unpack(initial), "Restore original isolated Game state")
		for name: String in DirAccess.get_files_at(owned_save):
			check(DirAccess.remove_absolute(owned_save + "/" + name) == OK, "Remove own temporary save")
		check(DirAccess.remove_absolute(owned_save) == OK, "Remove own save directory")
	var final_sources := pins()
	check(final_sources == initial_sources, "Scene and selector sources stay byte-identical")
	check(tool_cases == ["hoe", "seed", "watering", "pickaxe", "rod", "net", "sword"], "All seven tools share one uninterrupted progress session")
	var report := {"schema":"lv_joint_tool_route_normal01", "rate":rate, "passed":failures.is_empty(), "checks":checks,
		"failures":failures, "tool_cases":tool_cases, "input_events":input_events, "frames":frames, "observations":observations,
		"trace":driver_trace, "private_progress_restored":restored, "sources_before":initial_sources, "sources_after":final_sources,
		"scope":"Continuous normal Main with starter tier. Actual title/prologue, movement, tool slot/input, pause/map, shoreline and boundaries. Three declared target placements: copper, butterfly, passive slime. No resets, synthetic art, actor placement, player progression writes, capture, visual acceptance, or export."}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	if file == null:
		quit(2)
		return
	file.store_string(JSON.stringify(report, "\t", true, true))
	file.close()
	print("JOINT TOOLS | Hz=", rate, " | checks=", checks, " | input=", input_events, " | failures=", failures.size())
	quit(0 if failures.is_empty() else 1)
