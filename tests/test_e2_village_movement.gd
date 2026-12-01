extends "res://tests/playtest_vertical_slice.gd"
## Routine, passersby, physical doors, weather, offscreen movement and Continue.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Routines := preload("res://scripts/vertical_slice_routines.gd")

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or FileAccess.file_exists(SAVE_DIR + "/state.json"):
		push_error("Use uma pasta de dados de teste vazia e isolada.")
		quit(1)
		return
	super._start()
	var scene := root.get_node_or_null("Lunavale")
	if scene == null:
		quit(1)
		return
	scene.set_process(false)
	var driver := Driver.new(scene)
	var ok := await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta") and await driver.travel("town")
	if ok:
		ok = await _observe_work(driver,"celia") and await _observe_work(driver,"bento")
	if ok:
		ok = await _day_in_town(driver)
	for failure: String in driver.failures:
		push_error(failure)
	driver.release_all()
	var shut := await Shutdown.shutdown(self, scene)
	if ok and shut.released:
		print("PASS: E2 village work, conversation pause, live door crossings, rain schedule and Continue.")
		quit()
	else:
		quit(1)

func _observe_work(driver: RefCounted, id: String) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	if not await driver.approach_npc(id):
		return false
	var routine: Dictionary = scene.npc_states[id]
	var before: Vector2 = routine.pos
	var work_stations: Array = Routines.WORK_POINTS[id]
	var next: int = 0
	for station_index: int in work_stations.size():
		var candidate: Vector2 = work_stations[station_index].target
		if not scene.world.walkable(candidate):
			return driver.fail("Station overlaps a solid cell for " + id)
		if before.distance_squared_to(candidate) > before.distance_squared_to(work_stations[next].target):
			next = station_index
	game.minutes = 421.0 + next * 9.0
	await driver.advance(0.16)
	var distance: float = scene.hero.distance_to(routine.pos)
	if distance <= 20.0 or distance >= 65.0 or before.distance_to(routine.pos) <= 1.0:
		return driver.fail("Moving resident stops prematurely beside the player: " + id)
	await driver.tap_key(KEY_E)
	if not scene.ui.modal:
		return driver.fail("No conversation while the resident works: " + id)
	var paused: Vector2 = routine.pos
	await driver.advance(0.20)
	if paused.distance_to(routine.pos) > 0.01:
		return driver.fail("Resident should pause while speaking: " + id)
	await driver.tap_key(KEY_ESCAPE)
	await driver.advance(0.20)
	if paused.distance_to(routine.pos) <= 1.0:
		return driver.fail("Resident should resume his current task after dialogue: " + id)
	return true

func _day_in_town(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	if not await driver.walk_to(Vector2(554,573)):
		return false
	var outside: Dictionary = _portal_to(scene.world,"bento_workshop")
	game.minutes = 482.0
	if not await _witness_crossing(driver,"bento","bento_workshop",outside):
		return false
	if not await driver.walk_to(outside.trigger.get_center()) or scene.world.region != "bento_workshop":
		return driver.fail("Player must follow Bento through the actual workshop door")
	if scene.ui.modal and not await driver.activate_button("Continuar"):
		return false
	if not await driver.approach_npc("bento"):
		return false
	await driver.tap_key(KEY_E)
	if not scene.ui.modal:
		return driver.fail("Bento's mission conversation must remain accessible indoors")
	await driver.tap_key(KEY_ESCAPE)
	if not await _capture("01_bento_na_ferraria"):
		return false
	var resident: Vector2 = scene.npc_states.bento.pos
	if not game.save_game():
		return driver.fail("Could not save inside Bento's workshop")
	scene.show_title()
	if not await driver.activate_button("Continuar"):
		return false
	driver.step()
	var resumed: Dictionary = scene.npc_states.bento
	if scene.world.region != "bento_workshop" or resumed.area != "bento_workshop" or resident.distance_to(resumed.pos) > Routines.PACE * driver.dt + 0.05:
		return driver.fail("Continue must preserve the resident and his position inside the workshop")
	var exit: Dictionary = _portal_to(scene.world,"town")
	if not await driver.walk_to(exit.trigger.get_center()) or scene.world.region != "town":
		return driver.fail("Player must use the actual return door")
	if not await driver.walk_to(Vector2(554,573)):
		return false
	game.minutes = 724.0
	if not await _witness_crossing(driver,"bento","town",exit):
		return false
	await driver.advance(15.0)
	if not Vector2(scene.npc_states.bento.pos).is_equal_approx(Vector2(904,596)):
		return driver.fail("Bento did not take his midday break at the plaza")
	if not await driver.travel("farm"):
		return false
	while game.day < 4:
		game.sleep_day()
	game.minutes = 860.0
	await driver.advance(35.0)
	if not game.save_game():
		return driver.fail("The rainy schedule test must preserve a valid save")
	if scene.npc_states["celia"].area != "celia_house" or scene.npc_states["bento"].area != "bento_workshop":
		return driver.fail("Rain must send each resident to shelter when the player is away")
	if not await driver.travel("town"):
		return false
	var celia_door := _portal_to(scene.world,"celia_house")
	if not await driver.walk_to(celia_door.trigger.get_center()) or scene.world.region != "celia_house":
		return driver.fail("Célia's shelter must be reached by the same visible doorway")
	if scene.ui.modal and not await driver.activate_button("Continuar"):
		return false
	if not await driver.approach_npc("celia"):
		return false
	if not await _capture("02_celia_abrigada"):
		return false
	game.minutes = 1240.0
	await driver.advance(6.0)
	var celia: Dictionary = scene.npc_states["celia"]
	return (celia.area == "celia_house" and celia.activity.contains("descansar")) or driver.fail("Night must send residents to their resting location")

func _portal_to(world: Node2D, area: String) -> Dictionary:
	for portal: Dictionary in world.portals:
		if portal.target == area:
			return portal
	return {}

func _witness_crossing(driver: RefCounted, id: String, area: String, portal: Dictionary) -> bool:
	var scene: Node = driver.main
	var state: Dictionary = scene.npc_states[id]
	var source: String = state.area
	var threshold: Rect2 = portal.trigger
	for frame: int in range(1500):
		var previous: Vector2 = state.pos
		driver.step()
		if state.area == area:
			return (previous.distance_to(previous.clamp(threshold.position,threshold.end)) <= Routines.PACE * driver.dt + 0.05
				and state.pos.is_equal_approx(portal.arrival)) or driver.fail("Resident teleported through a door outside physical contact: " + id)
		if state.area != source or previous.distance_to(state.pos) > Routines.PACE * driver.dt + 0.05:
			return driver.fail("Observed discontinuous resident motion: " + id)
		if frame % 120 == 0:
			await process_frame
	return driver.fail("Resident did not use the physical door: %s (%s → %s at %s)" % [id,source,area,state.pos])

func _capture(frame: String) -> bool:
	var directory := OS.get_environment("LUNAVALE_E2_PHOTOS")
	if directory.is_empty():
		return true
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	return image != null and not image.is_empty() and image.save_png(directory.path_join(frame + ".png")) == OK
