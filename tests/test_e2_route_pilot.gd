extends "res://tests/playtest_vertical_slice.gd"

const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")

var checks := 0
var failures: Array[String] = []

func _start() -> void:
	# Deliberately launch only in a fresh test data root, never the user's preview.
	var isolated_root := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\", "/").simplify_path()
	var actual_root := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated_root.is_empty() or not actual_root.begins_with(isolated_root + "/"):
		push_error("Set LUNAVALE_E2_TEST_APPDATA to the isolated app data root.")
		quit(1)
		return
	if FileAccess.file_exists(SAVE_DIR + "/state.json") or FileAccess.file_exists(SAVE_DIR + "/preferences.cfg"):
		push_error("E2 preview test needs a fresh application data directory.")
		quit(1)
		return

	super._start()
	var main := root.get_node_or_null("Lunavale")
	if main == null:
		quit(1)
		return
	main.set_process(false)
	var driver := Driver.new(main)
	await _check_route(driver)
	failures.append_array(driver.failures)
	driver.release_all()
	var teardown := await Shutdown.shutdown(self, main)
	_check(teardown.released, "Preview releases the campaign and audio")
	for failure: String in failures:
		push_error(failure)
	print("%s: %d E2 route checks across %d simulated gameplay frames." % [
		"PASS" if failures.is_empty() else "FAIL", checks, driver.frame_count
	])
	quit(0 if failures.is_empty() else 1)

func _check_route(driver: RefCounted) -> void:
	var main = driver.main
	var world: Node2D = main.world
	_check(root.get_node("Game").save_override == SAVE_DIR + "/state.json", "Preview has a separate save")
	_check(main.preferences_path() == SAVE_DIR + "/preferences.cfg", "Preview has separate preferences")
	if not await driver.activate_button("Nova história"):
		return
	if not await driver.activate_button("Abrir a porta"):
		return
	_check(world.region == "farm", "New campaign starts on the farm")
	if not await driver.travel("town"):
		return
	_check(world.region == "town", "Farm edge opens the plaza")
	var well := _landmark(world, "well", "well")
	if not well.is_empty():
		_check(well.footprints.size() == 1, "Well uses one authored base")
		if well.footprints.size() != 1:
			return
		var base: Rect2 = well.footprints[0]
		var reserved_tiles := Rect2(800, 608, 64, 32)
		_check(well.pos == reserved_tiles.get_center() and reserved_tiles.encloses(base),
			"Well is centered on two 32 px tiles with its base contained")
		_check(world.walkable(Vector2(786, 625)), "Plaza path stays open alongside the well")
		_check(world.obstacles.has(base) and not world.walkable(base.get_center()), "Well base blocks feet")
		var behind: Vector2 = well.pos + Vector2(0, -25)
		if not await driver.walk_to(behind):
			return
		_check(main.hero.distance_to(behind) <= 3.0 and well.occlusion_alpha < 1.0,
			"Character can pass behind the well with foreground fading")
	if not await driver.travel("forest"):
		return
	_check(world.region == "forest", "Plaza edge opens the forest")
	var arch := _landmark(world, "arch", "ruins_arch")
	if not arch.is_empty():
		if not await _check_arch(driver, world, arch):
			return
	if not await driver.travel("marsh"):
		return
	_check(_find_rony(main).has("id"), "The physical forest route still reaches Rony in the marsh")
	if not await driver.travel("stone"):
		return
	var mine_portal := _portal(world, "enter_mine")
	_check(world.region == "stone" and not mine_portal.is_empty(), "The plaza's north route reaches the mine approach")
	if mine_portal.is_empty():
		return
	var entry := _landmark(world, "aurora_entrance", "dungeon_entry")
	var abyss := _landmark(world, "abyss_entrance", "")
	var shed := _landmark(world, "quarry_shed", "")
	_check(not shed.is_empty() and not world.walkable(shed.footprints[0].get_center()), "Shed wall has a grounded base")
	var abyss_portal := _portal(world, "enter_endless")
	_check(not abyss.is_empty() and not abyss_portal.is_empty() and abyss_portal.requires == "home",
		"The other entrance retains its own story gate")
	if not abyss_portal.is_empty():
		var abyss_trigger: Rect2 = abyss_portal.trigger
		_check(abyss_trigger.has_area() and abyss_trigger.size.x < 48.0, "Abismo threshold fits between its narrower jambs")
	var entrance: Rect2 = mine_portal.trigger
	_check(not entry.is_empty() and entry.pos.x == entrance.get_center().x, "The visible mouth centers on the actual entrance")
	_check(world.visual_terrain_renderer.is_valid(), "Pedra Clara uses the new ground")
	_check(not main.dungeon_gate_reason(mine_portal).is_empty(), "A fresh story preserves the mine gate")
	if not await driver.walk_to(Vector2(entrance.get_center().x, entrance.end.y + 34)):
		return
	driver.steer(Vector2.UP)
	await driver.advance(0.75)
	driver.release_all()
	_check(world.region == "stone" and not world.touches_water(main.hero), "A closed entrance keeps the player on the dry approach")
	_check(main.hero.y > float(mine_portal.barrier.end.y), "The locked barrier holds the player outside")

	if not await driver.travel("marsh") or not await _talk_to_rony(driver):
		return
	if not await driver.travel("stone"):
		return
	mine_portal = _portal(world, "enter_mine")
	if mine_portal.is_empty():
		_check(false, "The unlocked mine has its original entrance")
		return
	entrance = mine_portal.trigger
	if not await driver.walk_to(entrance.get_center()):
		return
	_check(world.region == "mine" and world.floor_index == 1, "Walking past the open entrance reaches floor one")
	if world.region != "mine":
		return
	# Give the spawn latch time to clear before testing the way back.
	await driver.advance(0.6)
	var exit_portal := _portal(world, "mine_ascend")
	var exit_rect: Rect2 = exit_portal.trigger
	var center := exit_rect.get_center()
	for direction: Vector2 in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
		var outside := center + direction * 28.0
		if world.walkable(outside):
			if not await driver.walk_to(outside):
				return
			break
	if not await driver.cross_portal(exit_portal):
		return
	_check(world.region == "stone", "The physical exit returns to Pedra Clara")
	if not await driver.travel("farm"):
		return
	_check(world.region == "farm", "The return route still reaches the farm")
	_check(FileAccess.file_exists(SAVE_DIR + "/state.json"), "Campaign autosaves to the preview slot")

func _find_rony(main: Node) -> Dictionary:
	for npc: Dictionary in main.available_npcs():
		if npc.id == "rony":
			return npc
	return {}

func _talk_to_rony(driver: RefCounted) -> bool:
	var main: Node = driver.main
	var rony := _find_rony(main)
	if rony.is_empty():
		return driver.fail("Rony is missing")
	var target: Vector2 = main.npc_position(rony)
	if not await driver.walk_to(target + Vector2(0, 22)):
		return false
	await driver.tap_key(KEY_E)
	if not main.ui.modal or not root.get_node("Game").flag("talk_rony"):
		return driver.fail("Speaking with Rony did not open the mine")
	_check(true, "Rony opens the mine through the existing conversation")
	return await driver.activate_button("Até logo")

func _portal(world: Node2D, id: String) -> Dictionary:
	for portal: Dictionary in world.portals:
		if portal.id == id:
			return portal
	return {}

func _check_arch(driver: RefCounted, world: Node2D, arch: Dictionary) -> bool:
	var main = driver.main
	_check(arch.footprints.size() == 2, "Arch has two authored bases")
	for base: Rect2 in arch.footprints:
		_check(world.obstacles.has(base) and not world.walkable(base.get_center()), "Arch pillar blocks feet")
		var approach := Vector2(base.get_center().x, base.end.y + 23)
		_check(world.move_actor(approach, Vector2.UP * 85).y >= base.end.y,
			"Arch pillar blocks swept movement")
	var north: Vector2 = arch.pos + Vector2(0, -38)
	var south: Vector2 = arch.pos + Vector2(0, 38)
	if not await driver.walk_to(north):
		return false
	driver.steer(Vector2.DOWN)
	var walked := false
	for frame: int in range(120):
		driver.step()
		walked = walked or (main.walking and not main.running)
		if main.hero.y >= south.y:
			break
	driver.release_all()
	_check(walked and main.hero.y >= south.y and absf(main.hero.x - south.x) <= 3.0,
		"Walking straight through the arch needs no interaction")
	driver.press_key(KEY_SHIFT)
	driver.steer(Vector2.UP)
	var ran := false
	for frame: int in range(120):
		driver.step()
		ran = ran or main.running
		if main.hero.y <= north.y:
			break
	driver.release_all()
	_check(ran and main.hero.y <= north.y and absf(main.hero.x - north.x) <= 3.0,
		"Running straight back through the arch keeps the aperture open")
	return true

func _landmark(world: Node2D, id: String, replaced_asset: String) -> Dictionary:
	var found: Array[Dictionary] = []
	for prop: Dictionary in world.props:
		if prop.get("visual_id") == id:
			found.append(prop)
		if prop.get("asset") == replaced_asset:
			_check(false, "Legacy duplicate remains for " + id)
	_check(found.size() == 1, "Exactly one native placement for " + id)
	if found.size() != 1:
		return {}
	var authored: Dictionary = found[0].native_visual
	_check(ResourceLoader.exists(authored.path, "Texture2D"), "Native texture is imported for " + id)
	_check(FileAccess.get_sha256(authored.path) == authored.sha256, "Native texture matches its source receipt for " + id)
	return found[0]

func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures.append(label)
