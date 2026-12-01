extends "res://tests/test_e2_mine_incursion.gd"
## Real viewport input with a post-Rony fixture, in the distribution scene.

const Grid := preload("res://scripts/world_grid.gd")
const SMALL_WINDOW := Vector2i(640, 360)

var evidence := ""
var frames: Array[Dictionary] = []

func _start() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E7_AURORA_QA").replace("\\", "/").simplify_path()
	var data := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not data.begins_with(sandbox + "/"):
		push_error("O teste da chegada da Aurora exige um perfil descartável.")
		quit(2)
		return
	evidence = OS.get_environment("LUNAVALE_E7_AURORA_CAPTURE")
	if not evidence.is_empty() and (DisplayServer.get_name() == "headless"
			or DirAccess.make_dir_recursive_absolute(evidence) != OK):
		push_error("Capturas da Aurora exigem uma janela e uma pasta gravável.")
		quit(2)
		return
	var scene: Node = load("res://scenes/release.tscn").instantiate()
	if scene.get_script() == null:
		scene.free()
		quit(2)
		return
	scene.save_directory = "user://e7_aurora_arrival"
	root.add_child(scene)
	scene.set_process(false)
	root.size = SMALL_WINDOW
	root.content_scale_size = SMALL_WINDOW
	var driver := Driver.new(scene)
	var ok := await _enter(driver) and await _inspect_landing(driver)
	if ok:
		ok = await _mine_copper(driver) and await _natural_encounter(driver) and await _leave(driver)
	for failure: String in driver.failures:
		push_error(failure)
	driver.release_all()
	if not evidence.is_empty():
		var note := FileAccess.open(evidence.path_join("percurso.json"), FileAccess.WRITE)
		if note:
			note.store_string(JSON.stringify({"success": ok, "frames": frames,
				"input_events": driver.event_count, "simulated_seconds": driver.simulated_seconds}, "\t"))
	var shutdown := await Shutdown.shutdown(self, scene)
	if ok and shutdown.released:
		print("PASS: BL-079 em 640 × 360. Chegada, marcha, minério, luta, confirmação, recarga e volta.")
	quit(0 if ok and shutdown.released else 1)

func _enter(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return false
	game.set_flag("talk_rony")
	_stock_fixture_tools(0b0011000)
	driver.main.set_region("stone", Vector2(1184, 333), false)
	await driver.advance(0.4)
	if not await _portal(driver, "enter_mine", "mine") or driver.main.world.floor_index != 1:
		return driver.fail("Entre fisicamente pelos trilhos e chegue ao piso 1.")
	await driver.advance(0.36)
	return await _capture("00-chegada")

func _inspect_landing(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var ascent := _ascent(scene)
	if ascent.is_empty() or not scene.world.visual_terrain_renderer.is_valid():
		return driver.fail("O piso tem escadaria norte e terreno instalado.")
	var trigger: Rect2 = ascent.trigger
	var center := trigger.get_center()
	var north := Grid.center(Grid.cell_at(center) + Vector2i.UP)
	if scene.world.walkable(north) or not scene.world.walkable(center):
		return driver.fail("A parede ao norte é sólida. O acesso pela base é transitável.")
	if not scene.world.boundary_transition(north).is_empty() \
			or scene.world.boundary_transition(center).get("id") != "mine_ascend":
		return driver.fail("A parede e a soleira continuam em posições diferentes e estáveis.")
	var approach := center + Vector2.DOWN * 67.0
	if not await driver.walk_to(approach):
		return false
	# Capture a short, fixed-delta walk toward the stair from the same feet.
	for frame: int in range(12):
		if not await _capture("passo-%02d" % frame):
			return driver.fail("Grava a sequência de aproximação.")
		driver.steer(Vector2.UP)
		for tick: int in range(3):
			driver.step()
		driver.release_all()
		if scene.ui.modal:
			break
	if not scene.ui.modal and not await driver.walk_to(center, 3.0, "aurora_exit"):
		return false
	if scene.ui.screen_id != "aurora_exit" or not await _capture("01-confirmacao"):
		return driver.fail("A escadaria norte abre a confirmação e a janela mantém as opções visíveis.")
	if not await driver.activate_button("Continuar na mina") or scene.world.floor_index != 1:
		return driver.fail("Cancelar conserva o piso.")
	var game := root.get_node("Game")
	var digest: String = scene.world.dungeon_view.digest
	if not await driver.walk_to(approach) or not game.save_game():
		return driver.fail("Depois de sair do gatilho, grave o piso para reteste.")
	scene.continue_game()
	if scene.world.floor_index != 1 or scene.world.dungeon_view.digest != digest or _ascent(scene).trigger != trigger:
		return driver.fail("Continuar preserva terreno, colisão e posição da escadaria.")
	return true

func _ascent(scene: Node) -> Dictionary:
	for route: Dictionary in scene.world.portals:
		if route.id == "mine_ascend":
			return route
	return {}

func _capture(frame: String, _floor_probe: Vector2 = Vector2.INF) -> bool:
	var scene := root.get_node("Lunavale")
	var point: Vector2 = scene.hero
	var camera: Vector2 = scene.camera.position
	frames.append({"name": frame, "region": scene.world.region, "feet": [point.x, point.y],
		"camera": [camera.x, camera.y], "digest": scene.world.dungeon_view.get("digest", ""),
		"ascent": str(_ascent(scene).get("trigger", ""))})
	if evidence.is_empty():
		return true
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var raster := root.get_texture().get_image()
	return raster != null and raster.get_size() == SMALL_WINDOW \
		and raster.save_png(evidence.path_join(frame + ".png")) == OK
