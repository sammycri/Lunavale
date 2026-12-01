extends "res://tests/playtest_vertical_slice.gd"
## Drive the same integrated campaign on both gaits. Graphics capture is optional.
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Grid := preload("res://scripts/world_grid.gd")
const Items := preload("res://scripts/item_catalog.gd")

class RouteDriver extends "res://tests/real_input_driver.gd":
	var sprint := false
	var steps_by_gait := {"walk": {}, "run": {}}

	func steer(direction: Vector2) -> void:
		if sprint and not direction.is_zero_approx():
			press_key(KEY_SHIFT)
		super.steer(direction)

	func step() -> void:
		super.step()
		if main.walking:
			var steps: Dictionary = steps_by_gait.run if main.running else steps_by_gait.walk
			var region: String = main.world.region
			steps[region] = int(steps.get(region, 0)) + 1

var capture_dir := ""
var checks := 0
var failures: Array[String] = []

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or FileAccess.file_exists(SAVE_DIR + "/state.json"):
		push_error("Use uma pasta de dados de teste vazia e isolada.")
		quit(1)
		return
	capture_dir = OS.get_environment("LUNAVALE_E2_PHOTOS")
	super._start()
	var scene := root.get_node_or_null("Lunavale")
	if scene == null:
		quit(1)
		return
	scene.set_process(false)
	var driver := RouteDriver.new(scene)
	var reached := await _walk_route(driver)
	if reached:
		reached = await _run_route(driver)
	_check(reached, "Complete the round trip")
	failures.append_array(driver.failures)
	driver.release_all()
	var teardown := await Shutdown.shutdown(self, scene)
	_check(teardown.released, "The campaign and audio shut down cleanly")
	for failure: String in failures:
		push_error(failure)
	print("%s: %d route closure checks, %d simulation frames." % [
		"PASS" if failures.is_empty() else "FAIL", checks, driver.frame_count
	])
	print("Movement frames by region: ", JSON.stringify(driver.steps_by_gait))
	quit(0 if failures.is_empty() else 1)

func _walk_route(driver: RouteDriver) -> bool:
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return false
	# In graphical mode the real opening toast finishes before describing the route.
	if not capture_dir.is_empty():
		await create_timer(4.0).timeout
	if not await _survey(driver, Vector2(1019, 546), "01_fazenda"):
		return false
	_check_collection_anchors(driver.main.world)
	_check_support(driver.main.world, ["farm_coop", "farm_well"])
	if not await _visit_room(driver, "farm_house", Vector2(416, 500), "02_casa_do_recomeco"):
		return false
	if not await driver.travel("town") or not await _survey(driver, Vector2(790, 508), "03_praca"):
		return false
	_check_support(driver.main.world, ["town_east_shop"])
	if not await _survey(driver, Vector2(1120, 476), "04_casa_da_praca"):
		return false
	if not await _visit_room(driver, "celia_house", Vector2(510, 447), "05_casa_de_celia"):
		return false
	if not await _visit_room(driver, "bento_workshop", Vector2(500, 462), "06_ferraria"):
		return false
	if not await driver.travel("forest") or not await _survey(driver, Vector2(785, 420), "07_bosque"):
		return false
	if not await driver.travel("marsh") or not await _survey(driver, Vector2(738, 487), "08_brejo"):
		return false
	_check_support(driver.main.world, ["marsh_warden_shelter", "marsh_tidal_cottage"])
	if not await _talk_to_rony(driver):
		return false
	if not await driver.travel("stone") or not await _survey(driver, Vector2(727, 555), "09_pedra_clara"):
		return false
	_check_support(driver.main.world, ["quarry_station"])
	_check_quarry_samples(driver.main)
	if not await _survey(driver, Vector2(947, 547), "10_pedras"):
		return false
	if not await _survey(driver, Vector2(1170, 341), "11_aurora"):
		return false
	if not await _take_portal(driver, "enter_mine", "mine"):
		return false
	_check(driver.main.world.floor_index == 1, "Aurora enters the first floor")
	_check_chest_cells(driver.main.world)
	var door := _portal(driver.main.world, "mine_ascend")
	if door.is_empty():
		return driver.fail("Missing physical exit from the first floor")
	await driver.advance(0.6)
	var exit_rect: Rect2 = door.trigger
	var center := exit_rect.get_center()
	for direction: Vector2 in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
		var outside := center + direction * 28.0
		if driver.main.world.walkable(outside):
			if not await driver.walk_to(outside):
				return false
			break
	return await _take_portal(driver, "mine_ascend", "stone")

func _run_route(driver: RouteDriver) -> bool:
	driver.sprint = true
	for target: String in ["town", "forest", "marsh", "forest", "town", "farm"]:
		if not await driver.travel(target):
			return false
		if target == "marsh" and not await driver.walk_to(Vector2(738, 487)):
			return false
	if not await driver.walk_to(Vector2(1090, 544)):
		return false
	driver.sprint = false
	for region: String in ["farm", "town", "forest", "marsh", "stone"]:
		_check(int(driver.steps_by_gait.walk.get(region, 0)) >= 60, "Walk through " + region)
		_check(int(driver.steps_by_gait.run.get(region, 0)) >= 60, "Run through " + region)
	return true

func _visit_room(driver: RouteDriver, id: String, view: Vector2, frame: String) -> bool:
	var outside: String = driver.main.world.region
	if not await _take_portal(driver, "enter_" + id, id):
		return false
	if not await _survey(driver, view, frame):
		return false
	return await _take_portal(driver, "exit_" + id, outside)

func _talk_to_rony(driver: RouteDriver) -> bool:
	var main: Node = driver.main
	for npc: Dictionary in main.available_npcs():
		if npc.id != "rony":
			continue
		var at: Vector2 = main.npc_position(npc)
		if not await driver.walk_to(at + Vector2(0, 22)):
			return false
		await driver.tap_key(KEY_E)
		_check(root.get_node("Game").flag("talk_rony"), "Rony's conversation unlocks Aurora")
		return await driver.activate_button("Até logo")
	return driver.fail("Rony is missing from the marsh")

func _take_portal(driver: RouteDriver, id: String, destination: String) -> bool:
	var door := _portal(driver.main.world, id)
	if door.is_empty():
		return driver.fail("Missing portal " + id)
	if not await driver.cross_portal(door):
		return false
	if driver.main.world.region != destination:
		return driver.fail("Could not walk through " + id)
	return true

func _portal(world: Node2D, id: String) -> Dictionary:
	for door: Dictionary in world.portals:
		if door.id == id:
			return door
	return {}

func _check_support(world: Node2D, ids: Array[String]) -> void:
	for id: String in ids:
		var count := 0
		for prop: Dictionary in world.props:
			if prop.get("visual_id") != id:
				continue
			count += 1
			var rect: Rect2i = prop.tile_reservation
			var reservation := Rect2(Vector2(rect.position) * Grid.SIZE, Vector2(rect.size) * Grid.SIZE)
			_check(reservation.has_area() and not prop.footprints.is_empty(), "Authored support and reserve for " + id)
			for base: Rect2 in prop.footprints:
				_check(reservation.encloses(base) and not world.walkable(base.get_center()),
					"Physical base stays inside the reserve for " + id)
		_check(count == 1, "One native placement for " + id)

func _check_collection_anchors(world: Node2D) -> void:
	var found := {}
	for resource: Dictionary in world.resources:
		if resource.kind not in ["herb", "flower", "fiber"]:
			continue
		var reserve := Grid.footprint(resource)
		found[resource.kind] = true
		_check(reserve.size == Vector2i.ONE and Grid.center(reserve.position) == resource.pos,
			"Collectible center matches its 1×1 cell")
		_check(world.forage_icons.get(resource.pos) == resource.kind and Items.texture(resource.kind) != null,
			"World art matches the collectible kind in that cell")
	_check(found.size() == 3, "Herbs, flowers and fiber are present on the route")

func _check_chest_cells(world: Node2D) -> void:
	var count := 0
	for resource: Dictionary in world.resources:
		if resource.kind == "chest":
			var reserve := Grid.footprint(resource)
			_check(reserve.size == Vector2i.ONE and Grid.center(reserve.position) == resource.pos, "Chest is centered in one cell")
			count += 1
	_check(count > 0, "The first floor provides a chest sample")

func _check_quarry_samples(main: Node) -> void:
	var count := 0
	for mineral: Dictionary in main.world.resources:
		if ":sample_" not in str(mineral.id):
			continue
		var tile := Grid.footprint(mineral)
		var bounds := Rect2(Vector2(tile.position) * Grid.SIZE, Vector2(tile.size) * Grid.SIZE)
		var pose: Dictionary = main.tile_resource_pose(mineral)
		_check(tile.size == mineral.tile_size and bounds.get_center() == mineral.pos, "Quarry sample uses the center of its full reserve")
		_check(not main.world.walkable(mineral.pos), "Quarry sample blocks the reserved cells")
		_check(pose.get("valid", false), "Quarry sample resolves the signed sprite and impact surface")
		count += 1
	_check(count == 2, "The 1×1 stone and 2×2 copper are both present")

func _survey(driver: RouteDriver, point: Vector2, name: String) -> bool:
	if not await driver.walk_to(point):
		return false
	if capture_dir.is_empty():
		return true
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image: Image = root.get_texture().get_image()
	if image == null or image.is_empty():
		return driver.fail("No rendered image for " + name)
	if image.save_png(capture_dir.path_join(name + ".png")) != OK:
		return driver.fail("Could not save graphics capture " + name)
	return true

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
