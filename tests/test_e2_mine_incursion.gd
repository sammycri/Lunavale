extends "res://tests/playtest_vertical_slice.gd"
## Physical arrival and return bracket the focused encounter checks.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Slime := preload("res://scripts/vertical_slice_slime.gd")

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\","/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\","/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or FileAccess.file_exists(SAVE_DIR + "/state.json"):
		push_error("Use uma pasta de dados de teste vazia e isolada.")
		quit(1)
		return
	super._start()
	var scene := root.get_node("Lunavale")
	scene.set_process(false)
	var driver := Driver.new(scene)
	var ok := await _enter(driver)
	if ok:
		var initial: Dictionary = scene.world.data.duplicate(true)
		ok = await _encounter(driver) and await _mine_copper(driver) and await _leave(driver) and await _check_variation(driver,initial) and await _natural_encounter(driver) and await _try_descent(driver)
	for failure: String in driver.failures:
		push_error(failure)
	driver.release_all()
	var shutdown := await Shutdown.shutdown(self,scene)
	if ok and shutdown.released:
		print("PASS: E2 Aurora from title, locked entrance on Continue, Rony, dodge and contact, defeat and pickup, surface return, next expedition, an unmodified encounter, chest interaction and physical descent.")
	quit(0 if ok and shutdown.released else 1)

func _enter(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return false
	_stock_fixture_tools(0b0011000)
	if not await driver.travel("stone") or not await _resume_at_locked_gate(driver):
		return false
	if not await driver.travel("marsh") or not await driver.approach_npc("rony"):
		return false
	await driver.tap_key(KEY_E)
	if not game.flag("talk_rony") or not await driver.activate_button("Até logo"):
		return driver.fail("The Aurora expedition must unlock through Rony")
	if not await driver.travel("stone") or not await _portal(driver,"enter_mine","mine"):
		return false
	return driver.main.world.floor_index == 1 or driver.fail("Aurora entrance did not start on the first floor")

func _resume_at_locked_gate(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var door: Dictionary = {}
	for portal: Dictionary in scene.world.portals:
		if portal.id == "enter_mine":
			door = portal
			break
	if door.is_empty():
		return driver.fail("The closed gate must have a physical approach")
	var trigger: Rect2 = door.trigger
	var approach := Vector2(trigger.get_center().x,trigger.end.y + 18.0)
	if game.flag("talk_rony") or not await driver.walk_to(approach):
		return driver.fail("The initial save should approach a closed mine on foot")
	var saved_feet: Vector2 = scene.hero
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Menu principal") or not await driver.activate_button("Continuar"):
		return false
	if scene.world.region != "stone" or scene.hero.distance_to(saved_feet) > 3.0:
		return driver.fail("Continue must restore the original near-mine position")
	await driver.advance(0.40)
	if not await driver.walk_to(trigger.get_center()):
		return false
	if scene.world.region != "stone" or scene.denied_portal != "enter_mine":
		return driver.fail("The closed entrance should refuse crossing after Continue")
	var entrance: Array = scene.world.props.filter(func(prop: Dictionary) -> bool:
		return prop.get("visual_id") == "aurora_entrance")
	if entrance.size() != 1 or entrance[0].sort_y >= scene.hero.y or entrance[0].occlusion_alpha < 0.98:
		return driver.fail("The recognizable quarry facade should stay opaque in the open approach")
	if "Rony" not in scene.ui.toast_label.text or "Brejo Manso" not in scene.ui.toast_label.text:
		return driver.fail("A player at the closed entrance should learn who can open it and where")
	return await _capture("00_entrada_fechada_ao_continuar")

func _encounter(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var original: Vector2 = scene.hero
	var lane := Vector2.ZERO
	for direction: Vector2 in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
		if scene.world.move_actor(original,direction * 47.0).distance_to(original + direction * 47.0) <= 0.1:
			lane = direction
			break
	if lane == Vector2.ZERO:
		return driver.fail("Expected a clear lane by the first-floor entrance")
	var enemy: Dictionary = scene.enemies[0]
	var aimed: Vector2 = original + lane * 38.0
	for other: Dictionary in scene.enemies:
		other.cooldown = 100.0
	# Use an uninjured enemy with its real health and sword geometry. Hold the
	# starting lane fixed to compare dodge with the same incoming attack.
	enemy.pos = aimed
	enemy.cooldown = 0.0
	var health: float = game.hp
	if not OS.get_environment("LUNAVALE_E2_PHOTOS").is_empty():
		await create_timer(3.5).timeout
	await driver.advance(0.24)
	if Slime.pose(enemy) != "windup" or not _preview_cue(scene,"threat") or not await _capture("01_ameaca"):
		return driver.fail("First-floor slime needs a visible anticipation before damage")
	var target: Vector2 = enemy.attack_target
	var dodge := Vector2.ZERO
	for side: Vector2 in [lane.orthogonal(),-lane.orthogonal()]:
		if scene.world.move_actor(original,side * 43.0).distance_to(original + side * 43.0) < 0.15:
			dodge = side
			break
	if dodge == Vector2.ZERO:
		return driver.fail("Expected a walkable perpendicular dodge from the entrance")
	driver.steer(dodge)
	await driver.tap_key(KEY_CTRL)
	await driver.advance(0.20)
	driver.release_all()
	await driver.advance(0.38)
	if scene.hero.distance_to(original) <= Slime.REACH or game.hp != health or enemy.attack_target != target:
		return driver.fail("A dodge must clear the committed attack without retargeting")
	if Slime.pose(enemy) != "recover" or not await _capture("02_esquiva_recuperacao"):
		return driver.fail("Slime did not expose a recovery pose")

	# Repeat from the player’s new position with a reachable cardinal approach.
	var player: Vector2 = scene.hero
	var facing := Vector2.ZERO
	for direction: Vector2 in [lane,-lane,dodge,-dodge]:
		if scene.world.move_actor(player,direction * 41).distance_to(player + direction * 41) < 0.1:
			facing = direction
			break
	if facing == Vector2.ZERO:
		return driver.fail("No walkable contact line at the dodge destination")
	enemy.pos = player + facing * 37
	enemy.attack_phase = ""
	enemy.cooldown = 0.0
	await driver.advance(Slime.WINDUP + 0.08)
	if not await _capture("03_salto"):
		return false
	await driver.advance(0.05)
	if game.hp != health - Slime.DAMAGE or not enemy.attack_hit:
		return driver.fail("A stationary hero must take a single declared contact on this lane")
	if not await _capture("03_ataque"):
		return false
	await driver.advance(0.36)
	if game.hp != health - Slime.DAMAGE:
		return driver.fail("An attack must not damage twice while the creature recovers")

	enemy.pos = player + facing * 36
	enemy.attack_phase = ""
	enemy.cooldown = 8.0
	driver.steer(facing)
	await driver.advance(0.05)
	driver.release_all()
	await driver.tap_key(KEY_5)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.19)
	if not scene.enemies.has(enemy) or enemy.hp >= enemy.max_hp or Slime.pose(enemy) != "hurt":
		return driver.fail("The first sword hit must show a hurt pose on the live slime")
	if not await _capture("04_reacao_ao_golpe"):
		return false
	await driver.advance(0.55)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.25)
	if scene.enemies.has(enemy) or scene._slime_remains.size() != 1:
		return driver.fail("A defeated slime must show its distinct death pose")
	var piles: Array[Dictionary] = game.visible_ground_rewards()
	if piles.size() != 1 or not await _capture("05_derrota"):
		return driver.fail("Defeat must leave one visible, committed pile")
	var point: Vector2 = piles[0].position
	var copper: int = game.count("copper")
	await driver.advance(0.48)
	if not await driver.walk_to(point):
		return false
	await driver.advance(0.2)
	return (game.count("copper") == copper + 1 and game.visible_ground_rewards().is_empty()) or driver.fail("Walking to the pile must collect it")

func _mine_copper(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var player: Vector2 = scene.hero
	var ordered: Array = scene.world.resources.filter(func(item: Dictionary) -> bool:
		return item.kind == "copper" and item.hp == 2)
	ordered.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		return player.distance_squared_to(a.pos) < player.distance_squared_to(b.pos))
	var selected: Dictionary = {}
	var stance := Vector2.INF
	var towards := Vector2.ZERO
	for ore: Dictionary in ordered:
		for direction: Vector2 in [Vector2.DOWN,Vector2.RIGHT,Vector2.UP,Vector2.LEFT]:
			var approach: Vector2 = ore.pos - direction * 43.0
			if not scene.world.walkable(approach) or not scene.world.has_line_of_sight(approach,ore.pos,ore.id):
				continue
			driver._prepare_nav()
			var a: Vector2i = driver._grid_near(player)
			var b: Vector2i = driver._grid_near(approach)
			if a.x < 0 or b.x < 0 or driver.nav.get_id_path(a,b).is_empty():
				continue
			stance = approach
			towards = direction
			selected = ore
			break
		if stance.is_finite():
			break
	if not stance.is_finite() or not await driver.walk_to(stance):
		return driver.fail("Mine must provide a reachable real copper vein")
	driver.steer(towards)
	await driver.advance(0.07)
	driver.release_all()
	await driver.tap_key(KEY_4)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.58)
	if not _preview_cue(scene,"stone_tap") or selected.hp != 1 or game.removed.has(selected.id):
		return driver.fail("A first swing must visibly weaken a native mine vein")
	if not await _capture("07_veio_danificado"):
		return false
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.22)
	if not _preview_cue(scene,"stone_break") or not game.removed.has(selected.id) or not scene.show_removed_mineral(selected):
		return driver.fail("The copper vein must physically fracture on the next contact")
	if not await _capture("08_veio_quebrado"):
		return false
	await driver.advance(0.54)
	var piles: Array[Dictionary] = game.visible_ground_rewards()
	if piles.size() != 1:
		return driver.fail("Native vein must leave one physical drop")
	var copper: int = game.count("copper")
	if not await driver.walk_to(piles[0].position):
		return false
	await driver.advance(0.10)
	return game.count("copper") == copper + 1 or driver.fail("Copper from the native vein was not collected")

func _leave(driver: RefCounted) -> bool:
	if not await _portal(driver,"mine_ascend","stone"):
		return false
	var game := root.get_node("Game")
	var copper: int = game.count("copper")
	if not game.save_game() or not game.load_game() or game.region != "stone" or game.count("copper") != copper:
		return driver.fail("Surface return and copper must survive Continue")
	return await _capture("06_retorno")

func _check_variation(driver: RefCounted, initial: Dictionary) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	# A new expedition resets resource availability and reuses the art mask.
	game.sleep_day()
	await driver.advance(0.5)
	if not await _portal(driver,"enter_mine","mine"):
		return false
	var changed: bool = scene.world.data.tiles != initial.tiles or scene.world.data.ores != initial.ores
	if not changed or scene.world.resources.is_empty() or not scene.world.visual_terrain_renderer.is_valid():
		return driver.fail("Another expedition must vary the layout with the same registered terrain")
	var start: Vector2i = scene.world.data.spawn
	var exit: Vector2i = scene.world.data.exit
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(0,0,scene.world.data.width,scene.world.data.height)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for y: int in int(scene.world.data.height):
		for x: int in int(scene.world.data.width):
			grid.set_point_solid(Vector2i(x,y),scene.world.data.tiles[y][x] == 0)
	return not grid.get_id_path(start,exit).is_empty() or driver.fail("The alternate floor must connect the stairs")

func _natural_encounter(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var hero: Vector2 = scene.hero
	var living: Array = scene.enemies.duplicate()
	living.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		return hero.distance_squared_to(a.pos) < hero.distance_squared_to(b.pos))
	var witness: Dictionary = {}
	var approach := Vector2.INF
	driver._prepare_nav()
	var entry: Vector2i = driver._grid_near(hero)
	for enemy: Dictionary in living:
		for direction: Vector2 in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
			var point: Vector2 = enemy.pos - direction * 40.0
			var destination: Vector2i = driver._grid_near(point)
			if destination.x < 0 or not scene.world.walkable(point) or not scene.world.has_line_of_sight(point,enemy.pos):
				continue
			var path: PackedVector2Array = driver.nav.get_point_path(entry,destination)
			if path.size() < 2:
				continue
			witness = enemy
			approach = point
			break
		if approach.is_finite():
			break
	if witness.is_empty() or not await driver.walk_to(approach) or scene.world.region != "mine":
		return driver.fail("An unmodified slime must be naturally reachable in the next expedition")
	await driver.tap_key(KEY_5)
	for attempt: int in 12:
		if not scene.enemies.has(witness):
			break
		if scene.world.region != "mine" or scene.ui.modal:
			return driver.fail("The unmodified fight should be survivable with the starter sword")
		var offset: Vector2 = witness.pos - scene.hero
		driver.steer(offset.normalized())
		await driver.advance(0.16 if offset.length() > 52.0 else 0.045)
		driver.release_all()
		await driver.tap_key(KEY_SPACE)
		await driver.advance(0.58)
	if scene.enemies.has(witness) or not game.removed.has(witness.id):
		return driver.fail("Normal input must defeat the naturally placed enemy")
	return await _capture("09_encontro_natural")

func _try_descent(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var door: Dictionary = {}
	for portal: Dictionary in scene.world.portals:
		if portal.id == "mine_descend":
			door = portal
			break
	if door.is_empty():
		return driver.fail("Expected a descent off the first floor")
	var threshold: Rect2 = door.trigger
	var center := threshold.get_center()
	_avoid_travel_triggers(driver)
	var from: Vector2i = driver._grid_near(scene.hero)
	var approach := Vector2.INF
	for outward: Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN,Vector2.UP]:
		var candidate := center + outward * 31.0
		var cell: Vector2i = driver._grid_near(candidate)
		if cell.x >= 0 and scene.world.walkable(candidate) and scene.world.has_line_of_sight(candidate,center) and not driver.nav.get_id_path(from,cell).is_empty():
			approach = candidate
			break
	if not approach.is_finite() or not await driver.walk_to(approach) or scene.world.floor_index != 1:
		return driver.fail("The descent should have a distinct and reachable approach")
	await driver.advance(0.14)
	if "descer ao próximo piso" not in scene.ui.hint_label.text:
		return driver.fail("The descent prompt should win over a neighboring mineral hint")
	if not OS.get_environment("LUNAVALE_E2_PHOTOS").is_empty():
		await create_timer(4.6).timeout
		var tile_below_hero: Vector2 = scene.hero + Vector2(0,10)
		if not scene.world._ground_walkable(tile_below_hero):
			return driver.fail("The terrain probe should be below the player on walkable floor")
		if not await _capture("10_escada_de_descida",tile_below_hero):
			return driver.fail("A walkable tile near the far staircase must still show the slate after the camera moves")
	if not await _open_chest_by_descent(driver,center):
		return false
	driver.nav_key = ""
	if not await _portal(driver,"mine_descend","mine") or scene.world.floor_index != 2:
		return driver.fail("Walking over the marked descent should enter the second floor")
	return await _second_floor_chest(driver)

func _avoid_travel_triggers(driver: RefCounted) -> void:
	driver._prepare_nav()
	for portal: Dictionary in driver.main.world.portals:
		var keep_clear: Rect2 = (portal.trigger as Rect2).grow(5.0)
		for y: int in range(floori(keep_clear.position.y / Driver.GRID),ceili(keep_clear.end.y / Driver.GRID)):
			for x: int in range(floori(keep_clear.position.x / Driver.GRID),ceili(keep_clear.end.x / Driver.GRID)):
				if driver.nav.is_in_bounds(x,y):
					driver.nav.set_point_solid(Vector2i(x,y))

func _second_floor_chest(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	scene.enemies.clear() # Keep the normal chest geometry and reward isolated.
	_avoid_travel_triggers(driver)
	for chest: Dictionary in scene.world.resources:
		if chest.kind != "chest":
			continue
		var approach := _chest_stance(driver,chest)
		if not approach.is_finite():
			continue
		if not await driver.walk_to(approach):
			return false
		await driver.advance(0.12)
		if scene.nearest.get("id") != chest.id or not await _capture("12_bau_segundo_piso"):
			return driver.fail("The second floor should render and offer its real chest")
		var count: int = game.count("relic")
		var meals: int = game.count("stew")
		var coins: int = game.money
		await driver.tap_key(KEY_E)
		await driver.tap_key(KEY_E)
		return (game.removed.has(chest.id) and game.count("relic") == count+1 and game.count("stew") == meals+1 and game.money == coins+30) or driver.fail("Second-floor chest must keep its payload and grant it once")
	return driver.fail("Expected a reachable chest on the second floor")

func _open_chest_by_descent(driver: RefCounted, stairs: Vector2) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var chest: Dictionary = {}
	for resource: Dictionary in scene.world.resources:
		if resource.kind == "chest" and stairs.distance_to(resource.pos) < 80.0:
			chest = resource
			break
	if chest.is_empty():
		return driver.fail("The second expedition should keep its natural chest beside the stairs")
	var approach := _chest_stance(driver,chest)
	if not approach.is_finite() or not await driver.walk_to(approach) or scene.world.floor_index != 1:
		return driver.fail("The old chest should be physically approachable without taking the stairs")
	await driver.advance(0.12)
	if scene.nearest.get("id") != chest.id or "Abrir baú antigo" not in scene.ui.hint_label.text:
		return driver.fail("A chest in reach must retain its own action next to the descent")
	if not await _capture("11_bau_ao_lado_da_escada"):
		return false
	var relics: int = game.count("relic")
	var stew: int = game.count("stew")
	var coins: int = game.money
	await driver.tap_key(KEY_E)
	await driver.advance(0.26)
	if scene.world.floor_index != 1 or not game.removed.has(chest.id) or game.count("relic") != relics + 1 or game.count("stew") != stew + 1 or game.money != coins + 30:
		return driver.fail("Interaction must open the chest once and grant its actual contents before descending")
	if not game.save_game() or not game.load_game() or not game.removed.has(chest.id):
		return driver.fail("The opened chest must remain open after saving and loading")
	return true

func _chest_stance(driver: RefCounted, chest: Dictionary) -> Vector2:
	var scene: Node = driver.main
	var origin: Vector2i = driver._grid_near(scene.hero)
	for side: Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN,Vector2.UP]:
		var point: Vector2 = chest.pos + side * 18.0
		var target: Vector2i = driver._grid_near(point)
		if target.x < 0 or not scene.world.walkable(point) or not scene.world.boundary_transition(point).is_empty():
			continue
		if not driver.nav.get_id_path(origin,target).is_empty() and scene.world.has_line_of_sight(point,chest.pos):
			return point
	return Vector2.INF

func _portal(driver: RefCounted, id: String, destination: String) -> bool:
	var scene: Node = driver.main
	for portal: Dictionary in scene.world.portals:
		if portal.id != id:
			continue
		if not await driver.cross_portal(portal):
			return false
		return str(scene.world.region) == destination or driver.fail("Physical crossing failed for " + id)
	return driver.fail("Missing portal " + id)

static func _preview_cue(scene: Node, kind: String) -> bool:
	for voice: AudioStreamPlayer in scene.music._voices:
		if voice.stream == scene.music._sounds[kind]:
			return true
	return false

func _capture(frame: String, floor_probe: Vector2 = Vector2.INF) -> bool:
	var directory := OS.get_environment("LUNAVALE_E2_PHOTOS")
	if directory.is_empty():
		return true
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	if image == null or image.is_empty() or image.save_png(directory.path_join(frame + ".png")) != OK:
		return false
	if floor_probe.is_finite():
		var pixel := Vector2i((root.get_canvas_transform() * floor_probe).round())
		var region := Rect2i(pixel - Vector2i(4,3),Vector2i(8,6))
		if not Rect2i(Vector2i.ZERO,image.get_size()).encloses(region):
			return false
		var shades := {}
		for y: int in range(region.position.y,region.end.y):
			for x: int in range(region.position.x,region.end.x):
				shades[image.get_pixel(x,y).to_rgba32()] = true
		return shades.size() >= 5
	return true
