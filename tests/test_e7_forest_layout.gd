extends "res://tests/playtest_vertical_slice.gd"

const Grid := preload("res://scripts/world_grid.gd")
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Woods := preload("res://scripts/e3_whispering_woods.gd")
const Lia := preload("res://scripts/e3_lia_field_room.gd")
const Sol := preload("res://scripts/e3_sol_shelter.gd")

var errors: Array[String] = []

func _start() -> void:
	var sandbox := OS.get_environment("LUNAVALE_FOREST_QA").replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not OS.get_user_data_dir().replace("\\", "/").simplify_path().begins_with(sandbox + "/"):
		push_error("Use um perfil de teste separado para a floresta.")
		quit(2)
		return
	var scene: Node = (load("res://scenes/release.tscn") as PackedScene).instantiate()
	scene.save_directory = "user://forest_layout"
	root.add_child(scene)
	scene.set_process(false)
	var game := root.get_node("Game")
	var driver := Driver.new(scene)
	if await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"):
		if DisplayServer.get_name() != "headless" and not OS.get_environment("LUNAVALE_FOREST_CAPTURE").is_empty():
			await create_timer(scene.ui.toast_timer + 0.15).timeout
		await _walk_woods(scene, game, driver)
		await _audit_grove(scene, driver)
	else:
		errors.append("O título não abriu uma partida nova.")
	driver.release_all()
	errors.append_array(driver.failures)
	await Shutdown.shutdown(self, scene)
	for error: String in errors:
		push_error(error)
	if errors.is_empty():
		print("PASS: clareiras e trilhas conectadas, grupos de copas, habitat estável e travessia do Bosque.")
	quit(0 if errors.is_empty() else 1)

func _walk_woods(scene: Node, game: Node, driver: RefCounted) -> void:
	scene.set_region("forest", Vector2(800, 96), false)
	var world: Node = scene.world
	var original_sites: Array = world.woodland_sites.keys()
	var original_shade: Texture2D = world._canopy_shade
	_audit_canopy(world, 52)
	var fork := Woods.FORK
	for point: Vector2 in [Vector2(800, 52), Vector2(48, 544), Vector2(1540, 545),
			Lia.APPROACH[-2], Sol.APPROACH[-2], Woods.TREE_FOOT + Vector2(22, 26)]:
		_check(not _path(world, fork, point).is_empty(), "Não há rota do entroncamento até %s." % point)
	var weather_day: int = game.day
	for day in [4, 9, 55]:
		game.day = day
		scene.set_region("forest", Vector2(804, 260), false)
		var sites: Array = world.woodland_sites.keys()
		_check(sites == original_sites, "O calendário deslocou árvores ou IDs de corte.")
		_check(world._canopy_shade == original_shade, "As sombras estáticas foram reconstruídas sem mudança na vegetação.")
	game.day = weather_day
	scene.set_region("forest", Vector2(800, 96), false)
	await _capture("bosque-norte", driver)
	if not await driver.walk_to(Vector2(800, 318)):
		errors.append("O jogador não desceu a trilha norte.")
		return
	await _capture("bosque-trilha", driver)
	if not await driver.walk_to(Woods.FORK):
		errors.append("O jogador não alcançou a clareira da figueira.")
		return
	await _capture("bosque-figueira", driver)
	for at: Vector2 in [Vector2(982, 546), Vector2(1270, 535), Vector2(1514, 545)]:
		if not await driver.walk_to(at):
			errors.append("O jogador não atravessou a trilha leste até %s." % at)
			return
	await _capture("bosque-beira-leste", driver)
	_check(await driver.travel("marsh"), "A travessia do Bosque para o Brejo falhou.")
	_check(scene.world.region == "marsh", "A saída leste não chegou ao Brejo.")

func _audit_grove(scene: Node, driver: RefCounted) -> void:
	scene.set_region("grove", Vector2(736, 433), false)
	var world: Node = scene.world
	_audit_canopy(world, 27)
	for point: Vector2 in [Vector2(736, 433), Vector2(385, 748), Vector2(1064, 692)]:
		_check(not _path(world, Vector2(1500, 545), point).is_empty(), "A vegetação bloqueou uma rota de Verdelume.")
	await _capture("verdelume", driver)

func _audit_canopy(world: Node, min_trees: int) -> void:
	_check(world.woodland_sites.size() >= min_trees, "%s ficou com %d árvores de manejo." % [world.region, world.woodland_sites.size()])
	var sources := {}
	var neighbors := 0
	for tree: Dictionary in world.woodland_sites.values():
		var point: Vector2 = tree.pos
		var entry: Dictionary = tree.native_visual
		sources[entry.path] = true
		var nearby := false
		for other: Dictionary in world.woodland_sites.values():
			if other != tree and point.distance_to(other.pos) <= 109.0:
				nearby = true
				break
		if nearby:
			neighbors += 1
		_check(tree.footprints.size() == 1 and Rect2(tree.footprints[0]).size.x < 22.0, "Uma copa ganhou colisão fora da base.")
	_check(sources.size() >= 3, "%s perdeu variação de silhueta." % world.region)
	_check(neighbors * 4 >= world.woodland_sites.size() * 3, "%s ainda tem árvores muito isoladas." % world.region)
	print("%s: %d árvores manejáveis, %d texturas e %d copas vizinhas." %
		[world.region, world.woodland_sites.size(), sources.size(), neighbors])

func _path(world: Node, from: Vector2, to: Vector2) -> Array[Vector2i]:
	var layout := AStarGrid2D.new()
	layout.region = Rect2i(Vector2i.ZERO, Vector2i(world.bounds) / Grid.SIZE)
	layout.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	layout.update()
	for y in layout.region.size.y:
		for x in layout.region.size.x:
			var cell := Vector2i(x, y)
			layout.set_point_solid(cell, not world.walkable(Grid.center(cell)))
	var start := Grid.cell_at(world.nearest_walkable(from))
	var finish := Grid.cell_at(world.nearest_walkable(to))
	return layout.get_id_path(start, finish)

func _capture(name: String, driver: RefCounted) -> void:
	var folder := OS.get_environment("LUNAVALE_FOREST_CAPTURE")
	if folder.is_empty() or DisplayServer.get_name() == "headless":
		return
	DirAccess.make_dir_recursive_absolute(folder)
	await driver.advance(0.22)
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image.save_png(folder.path_join(name + ".png")) == OK, "Não foi possível gravar " + name + ".")

func _check(condition: bool, message: String) -> void:
	if not condition:
		errors.append(message)
