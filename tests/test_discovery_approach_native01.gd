extends SceneTree
## Full route from the title using normal viewport input and the real controller.
## Autopilot reads geometry/NPC locations. This does NOT validate discoverability.
## No injected progress, direct transitions, actor writes or emitted button signals.
const Driver := preload("res://tests/real_input_driver.gd")
const SceneShutdown := preload("res://tests/scene_shutdown.gd")
const REVIEW_MAIN := "res://tests/wayfinding_review_main01.gd"
const REVIEW_LANDMARKS := "res://tests/wayfinding_review_landmarks01.gd"
var output := ""
var capture := false
var candidate := false
var focus_lost := false
var images: Array[Dictionary] = []
var game: Node
var main: Node
var driver: RefCounted
var directory := ""
var checks := 0
var failures: Array[String] = []
var started_usec := 0
var initial_source_hashes: Dictionary = {}

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, message: String) -> bool:
	checks += 1
	if not condition:
		failures.append(message)
		if driver!=null: driver.mark("assertion_failed",{"message":message})
	return condition

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture" and not capture:
			capture = true
		elif arg == "--candidate" and not candidate:
			candidate = true
		elif arg.begins_with("--evidence-root=") and output.is_empty():
			output = arg.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if not output.begins_with("res://test-results/") or ".." in output or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if (capture and DisplayServer.get_name() == "headless") or DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	started_usec = Time.get_ticks_usec()
	initial_source_hashes = _source_hashes()
	root.size = Vector2i(960,540)
	root.content_scale_size = Vector2i(960,540)
	game = root.get_node("Game")
	directory = "user://dungeon_input_%d_%d" % [OS.get_process_id(),started_usec]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override = directory+"/state.json"
	main = load("res://scenes/main.tscn").instantiate()
	if candidate:
		var review: Script = load(REVIEW_MAIN)
		if review == null:
			game.save_override = ""
			DirAccess.remove_absolute(directory)
			main.free()
			quit(2)
			return
		main.set_script(review)
	root.add_child(main)
	main.set_process(false)
	driver = Driver.new(main)
	if capture and not await _focus_capture():
		await _finish(); return
	await driver.settle()
	_check(main.ui.screen_id=="title" and not main.started,"Fresh isolated launch opens the real title")
	if not await driver.activate_button("Nova história"):
		await _finish(); return
	_check(main.started and main.ui.modal,"Enter on the title starts the real prologue")
	if not await driver.activate_button("Abrir a porta"):
		await _finish(); return
	if not _check(main.world.region=="farm" and main.hero==Vector2(800,510),"Input-started game uses the production farm spawn"):
		await _finish(); return
	_check(not game.flag("talk_rony") and int(game.flags.get("deepest",0))==0,"No dungeon prerequisites injected")
	driver.mark("new_game_started",{"fixtures":["isolated save/preferences directory","960x540 viewport","manual fixed-delta processing"],"progression_fixtures":[]})

	# Visit the actual entrance before permission: a closed doorway must explain
	# itself without pressing E, opening a developer menu or setting quest flags.
	if not await driver.travel("stone"):
		await _finish(); return
	await _photo("arrival")
	for stop: Dictionary in [{"stage":"fork", "at":Vector2(1040,434)},
		{"stage":"bend", "at":Vector2(1120,402)}, {"stage":"rails", "at":Vector2(1184,315)}]:
		if not await driver.walk_to(stop.at):
			await _finish(); return
		await _photo(stop.stage)
	if not await driver.walk_to(Vector2(1184,260)):
		await _finish(); return
	await driver.advance(0.45)
	await _photo("locked")
	_check(main.world.region=="stone","Closed mine prevents premature entry")
	_check(not main.ui.modal,"Closed doorway does not trap the player in a menu")
	var blocked_text: String = main.ui.toast_label.text
	_check(blocked_text.to_lower().contains("rony"),"Walking into the closed entrance explains Rony's prerequisite")
	driver.mark("locked_entrance",{"message":blocked_text,"talk_rony":game.flag("talk_rony")})

	# Normal outdoor routes, including the whole Forest/Marsh connection.
	if not await driver.travel("marsh"):
		await _finish(); return
	if not await driver.approach_npc("rony"):
		await _finish(); return
	await driver.tap_key(KEY_E)
	_check(main.ui.modal and game.flag("talk_rony"),"E near Rony opens conversation and records the prerequisite")
	if not await driver.activate_button("Até logo"):
		await _finish(); return
	_check(not main.ui.modal,"Conversation can be completed through keyboard navigation")
	driver.mark("rony_conversation_completed")
	if not await driver.travel("stone"):
		await _finish(); return
	if not await driver.walk_to(Vector2(1184,260)):
		await _finish(); return
	if not _check(main.world.region=="mine" and main.world.floor_index==1,"Walking into the unlocked entrance reaches floor 1 without E/menu"):
		await _finish(); return
	_check(not main.ui.modal,"Dungeon arrival retains normal player control")
	_check(int(game.flags.get("deepest",0))==1,"First floor is recorded by the actual transition")
	if not await _arrival_latch_during_cooldown():
		await _finish(); return
	await driver.advance(0.8)
	_check(main.world.region=="mine","Standing at arrival never bounces immediately back to the surface")
	driver.mark("first_floor_arrived")
	await _photo("first_floor")

	var descent := _marker("descend")
	if not _check(not descent.is_empty(),"First floor exposes its descent"):
		await _finish(); return
	driver.press_key(KEY_SHIFT)
	if not await driver.walk_to(descent.pos):
		await _finish(); return
	if not _check(main.world.region=="mine" and main.world.floor_index==2,"Walking onto the stairs enters floor 2 without interaction"):
		await _finish(); return
	_check(int(game.flags.get("deepest",0))==2,"Descent records the newly reached floor")
	await driver.advance(0.8)
	_check(main.world.region=="mine" and main.world.floor_index==2,"Second-floor arrival stays in the dungeon")
	driver.mark("second_floor_arrived")

	# Saving and continuing are also driven through actual menu focus and Enter.
	var saved_position: Vector2 = main.hero
	var inventory_before := _inventory_counts(game.inventory)
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Menu principal"):
		await _finish(); return
	_check(main.ui.screen_id=="title" and not main.started,"Pause menu saves and returns to the title")
	if not await driver.activate_button("Continuar"):
		await _finish(); return
	_check(main.started and not main.ui.modal and main.world.region=="mine","Continue restores an active dungeon session")
	_check(main.world.floor_index==2 and main.hero.distance_to(saved_position)<0.1,"Continue restores floor and saved position")
	var inventory_changes: Array[Dictionary] = []
	for id: String in inventory_before:
		var before: Variant = inventory_before[id]
		var after: Variant = game.inventory.get(id,-1)
		if before!=after or typeof(before)!=typeof(after):
			inventory_changes.append({"id":id,"before":before,"after":after,"before_type":typeof(before),"after_type":typeof(after)})
	driver.mark("inventory_reload_comparison",{"changes":inventory_changes,"talk_rony":game.flag("talk_rony")})
	_check(game.flag("talk_rony") and _inventory_counts(game.inventory)==inventory_before,"Continue preserves permission and inventory")
	await driver.advance(0.8)
	_check(main.world.region=="mine","Reload does not auto-trigger the arrival portal")

	var ascent := _marker("ascend")
	if ascent.is_empty():
		_check(false,"Floor has an ascent marker"); await _finish(); return
	# Leave the arrival trigger, then cross it normally. The harness does not
	# clear cooldowns or tell the controller which transition to execute.
	var staging := _staging_point(ascent.pos)
	if not _check(staging!=Vector2.INF,"A walkable approach exists beside the ascent"):
		await _finish(); return
	if not await driver.walk_to(staging):
		await _finish(); return
	if not await driver.walk_to(ascent.pos):
		await _finish(); return
	if not _check(main.world.region=="stone","Walking onto the ascent returns automatically to the surface"):
		await _finish(); return
	_check(not main.ui.modal and _inventory_counts(game.inventory)==inventory_before,"Surface return preserves inventory and control")
	await driver.advance(0.8)
	_check(main.world.region=="stone","Surface arrival does not immediately re-enter the mine")
	driver.mark("surface_return_completed")
	await _photo("surface_return")
	await _finish()

func _arrival_latch_during_cooldown() -> bool:
	var arrival_portal: Dictionary = {}
	for portal: Dictionary in main.world.portals:
		if str(portal.get("id",""))=="mine_ascend": arrival_portal=portal; break
	if not _check(not arrival_portal.is_empty(),"Arrival has an ascent portal"): return false
	var origin: Vector2 = main.hero
	var trigger: Rect2 = arrival_portal.trigger
	var portal_id: String = arrival_portal.id
	if not _check(trigger.has_point(origin) and main.portal_latches.has(portal_id),"Arrival inside the ascent arms its latch"): return false
	var just_outside := Vector2.INF
	for direction: Vector2 in [Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT,Vector2.UP]:
		var candidate := origin+direction*16.0
		if not trigger.grow(2).has_point(candidate) and main.world.has_line_of_sight(origin,candidate):
			just_outside=candidate
			break
	if not _check(just_outside!=Vector2.INF,"Arrival has room for a short leave-and-return movement"): return false
	if not await driver.walk_to(just_outside,1.4): return false
	if not _check(main.world.region=="mine" and main.transition_cooldown>0,"Player leaves the arrival volume before cooldown expires"): return false
	if not _check(not trigger.has_point(main.hero) and not main.portal_latches.has(portal_id),"Leaving clears the latch even while transitions are cooling down"): return false
	if not await driver.walk_to(origin,1.4): return false
	if not _check(main.world.region=="mine" and main.transition_cooldown>0 and trigger.has_point(main.hero),"Player re-enters before cooldown expires without bypassing the guard"): return false
	var remaining: float = main.transition_cooldown
	driver.mark("arrival_reentered_during_cooldown",{"remaining":remaining,"latch_present":main.portal_latches.has(portal_id)})
	await driver.advance(remaining+0.08)
	if not _check(main.world.region=="stone","A valid re-entry transitions when cooldown expires, without a second leave"): return false
	if not await driver.walk_to(Vector2(1184,260)): return false
	if not _check(main.world.region=="mine" and main.world.floor_index==1,"Player can re-enter the mine after the short return"): return false
	driver.mark("cooldown_latch_regression_completed")
	return true

func _marker(id: String) -> Dictionary:
	for marker: Dictionary in main.world.interactions:
		if str(marker.id)==id: return marker
	return {}

func _inventory_counts(inventory: Dictionary) -> Dictionary:
	# Validated JSON restores whole-number quantities as floats. Compare the
	# complete ID set and numeric quantities, not Godot's strict Variant types.
	var result := {}
	for id: String in inventory: result[id] = int(inventory[id])
	return result

func _focus_capture() -> bool:
	var stable := 0
	for index: int in range(120):
		if index % 30 == 0:
			DisplayServer.window_move_to_foreground()
			root.grab_focus()
		await process_frame
		stable = stable + 1 if DisplayServer.window_is_focused() else 0
		if stable >= 8:
			root.focus_exited.connect(func(): focus_lost = true)
			return true
	return _check(false, "Native viewport focus")

func _photo(stage: String) -> void:
	if not capture:
		return
	main.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var file := output + "/" + stage + ".png"
	if _check(not focus_lost and DisplayServer.window_is_focused() and image.get_size() == Vector2i(960, 540)
		and image.save_png(file) == OK, "Focused capture " + stage):
		images.append({"stage":stage,"path":file,"sha256":FileAccess.get_sha256(file),
			"feet":[main.hero.x,main.hero.y],"region":main.world.region,"floor":main.world.floor_index})

func _source_hashes() -> Dictionary:
	var result := {}
	for name: String in DirAccess.get_files_at("res://scripts"):
		if name.ends_with(".gd"):
			var path := "res://scripts/"+name
			result[path] = FileAccess.get_sha256(path)
	for path: String in ["res://project.godot","res://scenes/main.tscn","res://tests/real_input_driver.gd","res://tests/test_dungeon_access_flow.gd"]:
		result[path] = FileAccess.get_sha256(path)
	if candidate:
		result[REVIEW_MAIN] = FileAccess.get_sha256(REVIEW_MAIN)
		result[REVIEW_LANDMARKS] = FileAccess.get_sha256(REVIEW_LANDMARKS)
	return result

func _staging_point(origin: Vector2) -> Vector2:
	for distance: float in [64.0,80.0,48.0]:
		for direction: Vector2 in [Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT,Vector2.UP]:
			var point := origin+direction*distance
			if not main.world.walkable(point): continue
			var path: PackedVector2Array = main.world.navigation.get_point_path(Vector2i(main.hero/32),Vector2i(point/32))
			if not path.is_empty(): return point
	return Vector2.INF

func _finish() -> void:
	driver.release_all()
	var errors: Array = failures.duplicate()
	if capture and (focus_lost or images.size() != 7): errors.append("Incomplete focused capture")
	errors.append_array(driver.failures)
	var sources := _source_hashes()
	if sources!=initial_source_hashes: errors.append("Source changed during execution; rerun against a stable snapshot")
	var record := {
		"captured_utc":Time.get_datetime_string_from_system(true),
		"engine":Engine.get_version_info().string,"render_driver":DisplayServer.get_name(),
		"script":"tests/test_discovery_approach_native01.gd","candidate":candidate,"captures":images,"status":"PASS" if errors.is_empty() else "FAIL",
		"checks":checks,"failures":errors,"source_sha256":sources,"source_sha256_before":initial_source_hashes,
		"input_events":driver.event_count,"simulation_frames":driver.frame_count,
		"simulated_seconds":driver.simulated_seconds,"wall_seconds":(Time.get_ticks_usec()-started_usec)/1000000.0,
		"progression_fixtures":[],"personal_save_accessed":false,
		"limitations":["Geometry-aware autopilot: does not prove human discoverability.",
			"Input.parse_input_event uses Godot input dispatch, not a physical device or OS focus test.",
			"Fixed-delta main._process with UI process-frame yields; not a rendered frame-rate/performance measurement.",
			"Sammy's original launch path/save remain unidentified; passing this regression does not resolve that original session."],
		"trace":driver.trace
	}
	driver.main = null
	driver.tree = null
	driver = null
	var shutdown_result: Dictionary = await SceneShutdown.shutdown(self,main)
	main = null
	if not shutdown_result.released: errors.append("Scene/audio teardown: "+str(shutdown_result.retained))
	record.teardown = shutdown_result
	record.status = "PASS" if errors.is_empty() else "FAIL"
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var file := FileAccess.open(output + "/report01.json",FileAccess.WRITE)
	if file!=null: file.store_string(JSON.stringify(record,"\t")); file.close()
	else: errors.append("Cannot write result metadata")
	# Only known artifacts in the unique directory created above are removed.
	for name: String in ["state.json","state.json.bak","state.json.tmp","preferences.cfg","preferences.cfg.tmp"]:
		var path := directory+"/"+name
		if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(directory)
	game.save_override = ""
	if errors.is_empty():
		print("PASS: %d dungeon access checks; %d real input events; %.1fs simulated. Geometry-aware autopilot, isolated save; human discoverability NOT verified." % [checks,int(record.input_events),float(record.simulated_seconds)])
	else:
		for error: String in errors: push_error("FAIL: "+error)
	quit(0 if errors.is_empty() else 1)
