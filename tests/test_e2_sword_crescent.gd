extends "res://tests/test_e2_mine_incursion.gd"
## Real input at a fixed cadence in a generated room. The enemy fixtures keep
## the normal collision, recoil and contact path while supplying enough HP.
const Grid := preload("res://scripts/world_grid.gd")

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\","/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\","/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or FileAccess.file_exists(SAVE_DIR + "/state.json"):
		push_error("Use uma pasta de dados de teste vazia e isolada.")
		quit(1)
		return
	_open_preview()
	var scene := root.get_node("Lunavale")
	scene.set_process(false)
	var driver := Driver.new(scene)
	var ok := await _enter(driver) and await _repeat_contacts(driver) and await _outside_contact(driver) and await _protected_by_wall(driver)
	for failure: String in driver.failures:
		push_error(failure)
	driver.release_all()
	var shutdown := await Shutdown.shutdown(self,scene)
	if ok and shutdown.released:
		print("PASS: E2 half-moon contact for 8 directions and 4 tiers, two attacks at cadence without retreat, no hit from behind or through a wall.")
	quit(0 if ok and shutdown.released else 1)

func _repeat_contacts(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var template: Dictionary = scene.enemies[0].duplicate(true)
	scene.enemies.clear()
	var stance := _open_stance(scene.world)
	if not stance.is_finite() or not await driver.walk_to(stance):
		return driver.fail("No reachable open space on the first floor")
	await driver.tap_key(KEY_5)
	var canonical_area := _area(scene._sword_crescent.outline(Vector2.ZERO,Vector2.RIGHT))
	for tier in 4:
		game.equipment = tier
		for direction: Vector2 in Grid.DIRECTIONS:
			game.energy = game.max_energy()
			driver.steer(direction)
			await driver.advance(0.017)
			driver.release_all()
			var start: Vector2 = scene.hero
			var enemy := _idle_fixture(template,start+direction*40.0)
			scene.particles.clear()
			scene.enemies.assign([enemy])
			var area := _area(scene._sword_crescent.outline(Vector2.ZERO,direction))
			if absf(canonical_area-area) > 0.02:
				return driver.fail("Rotating the outline changed its area")
			var damage: float = game.damage()
			await driver.tap_key(KEY_SPACE)
			await driver.advance(0.15)
			if not is_equal_approx(enemy.hp,300.0-damage):
				return driver.fail("First contact failed at %s, tier %d" % [direction,tier])
			var recoil: float = Vector2(enemy.pos).distance_to(start+direction*40.0)
			if absf(recoil-12) > 0.15:
				return driver.fail("Fixture must preserve the 12 px recoil")
			if tier == 0 and not await _capture("contato_" + scene.actor_direction(direction)):
				return false
			await driver.advance(0.20)
			await driver.tap_key(KEY_SPACE)
			await driver.advance(0.15)
			if scene.hero != start or not is_equal_approx(enemy.hp,300.0-damage*2):
				return driver.fail("Second consecutive contact failed at %s, tier %d" % [direction,tier])
			await driver.advance(0.22)
	return true

func _outside_contact(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var enemy := _idle_fixture(scene.enemies[0],scene.hero-scene.facing*35.0)
	scene.enemies.assign([enemy])
	game.energy = game.max_energy()
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.36)
	return enemy.hp == 300.0 or driver.fail("A slime behind the hero must be outside the swing")

func _protected_by_wall(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var case := _wall_case(scene.world)
	if case.is_empty():
		return driver.fail("Expected a wall between two bodies inside the radial reach")
	# The fixed points exercise the normal attack and world LOS without
	# requiring a path to walk a weapon test actor to a different cave room.
	scene.hero = case.hero
	scene.facing = case.facing
	scene.enemies.assign([_idle_fixture(scene.enemies[0],case.enemy)])
	game.energy = game.max_energy()
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.36)
	return scene.enemies[0].hp == 300.0 or driver.fail("The wall must protect a body inside the displayed swing")

func _open_stance(world: Node2D) -> Vector2:
	for y in range(3,int(world.data.height)-3):
		for x in range(3,int(world.data.width)-3):
			var point := Grid.center(Vector2i(x,y))
			if not world.walkable(point):
				continue
			var clear := true
			for direction: Vector2 in Grid.DIRECTIONS:
				var offset := direction*64.0
				if world.move_actor(point,offset).distance_to(point+offset) > 0.1:
					clear = false
					break
			if clear:
				return point
	return Vector2.INF

func _wall_case(world: Node2D) -> Dictionary:
	var geometry := preload("res://scripts/vertical_slice_sword_crescent.gd").new()
	for y in range(32,int(world.bounds.y)-32,8):
		for x in range(32,int(world.bounds.x)-32,8):
			var point := Vector2(x,y)
			if not world.walkable(point):
				continue
			for direction: Vector2 in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
				var target := point+direction*52.0
				if world.walkable(target) and not world.has_line_of_sight(point,target) and geometry.evaluate(point,direction,"slime",target).hit:
					return {"hero":point,"enemy":target,"facing":direction}
	return {}

func _idle_fixture(template: Dictionary, feet: Vector2) -> Dictionary:
	var enemy := template.duplicate(true)
	enemy.merge({"pos":feet,"kind":"slime","hp":300.0,"max_hp":300.0,"attack_phase":"recover","attack_left":6.0,"cooldown":20.0,"hurt":0.0},true)
	return enemy

func _area(polygon: PackedVector2Array) -> float:
	var measure := 0.0
	for index in polygon.size():
		measure += polygon[index].cross(polygon[(index+1)%polygon.size()])
	return absf(measure)*0.5
