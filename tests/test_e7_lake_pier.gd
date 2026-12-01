extends SceneTree
## Replays the ordinary approach and fishing inputs on the distribution lake.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Lake := preload("res://scripts/e3_lake_sereno.gd")
const Plates := preload("res://scripts/fish_illustrations.gd")
const Catalog := preload("res://scripts/content.gd")
const LAND := Vector2(1010, 667)
const CAST := Vector2(1256, 668)

var failures: Array[String] = []
var checks := 0
var output := ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var isolated := OS.get_environment("LUNAVALE_E7_PIER_PROFILE").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/"):
		push_error("Use um perfil isolado para testar o píer.")
		quit(2)
		return
	output = OS.get_environment("LUNAVALE_E7_PIER_OUTPUT") if DisplayServer.get_name() != "headless" else ""
	var scene := (load("res://scenes/release.tscn") as PackedScene).instantiate()
	scene.save_directory = "user://e7_pier_%d" % OS.get_process_id()
	root.add_child(scene)
	if not is_instance_valid(scene.get("ui")) or not is_instance_valid(scene.get("world")):
		push_error("A cena de distribuição não conseguiu inicializar o mundo e a interface.")
		quit(1)
		return
	scene.set_process(false)
	var game := root.get_node("Game")
	var cells := {}
	for species: Dictionary in Catalog.SPECIES:
		if species.category == "fish":
			var icon := Plates.portrait(species.id)
			_check(icon != null, "Retrato de " + str(species.name))
			if icon != null:
				var location := [icon.atlas.resource_path, icon.region]
				_check(not cells.has(location) and Rect2(Vector2.ZERO, icon.atlas.get_size()).encloses(icon.region),
					"Recorte exclusivo dentro da prancha de " + str(species.name))
				cells[location] = true
	_check(cells.size() == 16, "Dezesseis espécies ilustradas.")
	for day: int in [1, 8]:
		var stage := "chuva" if day == 8 else "seco"
		game.new_game()
		while game.day < day:
			game.sleep_day()
		game.minutes = 521
		game.set_flag("e2_tool_progression", true)
		game.set_flag("e2_tool_mask", 1 << 5)
		scene.started = true
		scene.ui.close()
		scene.ui.hud.show()
		scene.set_region("lake", LAND, false)
		scene.elapsed = 15.0
		var driver := Driver.new(scene)
		if not await _route(scene, game, driver, stage):
			failures.append("Percurso interrompido em " + stage)
		driver.release_all()
		failures.append_array(driver.failures)
	var teardown := await Shutdown.shutdown(self, scene)
	_check(teardown.released, "A distribuição encerra após o ensaio.")
	for failure: String in failures:
		push_error(failure)
	print("%s: %d verificações do cais de Lago Sereno, %d falhas." % [
		"PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	quit(0 if failures.is_empty() else 1)

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures.append(description)

func _route(scene: Node, game: Node, driver: RefCounted, stage: String) -> bool:
	await driver.advance(0.5)
	_check(game.is_raining() == (stage == "chuva"), "Clima da tomada confere.")
	var world: Node = scene.world
	_check(world.decks == [Lake.DECK] and world.walkable(LAND) and world.walkable(CAST), "O chão e o piso do píer são transitáveis.")
	_check(world.water_at(CAST) and world.water_at(Vector2(1220, 706)) and not world.walkable(Vector2(1220, 706)),
		"Ao lado do piso, a água continua intransponível a pé.")
	var stopped: Vector2 = world.move_actor(CAST, Vector2(72, 0))
	_check(stopped.x > CAST.x and stopped.x < Lake.DECK.end.x, "O movimento encontra a borda física e fica sobre o píer.")
	if not await driver.walk_to(CAST):
		return false
	await driver.advance(0.22)
	await _capture(stage + "-cais")
	await driver.tap_key(KEY_6)
	await driver.mouse_click_world(scene.hero + Vector2(64, 0))
	if scene.fishing == null:
		return driver.fail("A vara não iniciou a pesca a partir do píer.")
	_check(world.water_at(scene.bobber) and not Lake.DECK.has_point(scene.bobber), "A boia cai na água além das tábuas.")
	var receipt := "fishing:" + str(scene.fishing_session_id)
	var plate := Plates.portrait(scene.fishing_species.id)
	var fish_before: int = game.count("fish")
	for tick in range(18 * 60):
		if scene.fishing == null or scene.fishing.state == "bite":
			break
		driver.step()
		if tick % 120 == 0:
			await process_frame
	if scene.fishing == null or scene.fishing.state != "bite":
		return driver.fail("A boia não chegou à fisgada.")
	_check(not game.reward_receipts.has(receipt) and scene.fishing.bobber_depth == 1.0 \
		and "Recolha agora" in scene.ui.hint_label.text, "A fisgada afunda a boia e mostra a indicação antes da coleta.")
	await _capture(stage + "-fisgada")
	await driver.tap_key(KEY_SPACE)
	driver.step()
	_check(scene.fishing == null and game.count("fish") == fish_before + 2 and game.reward_receipts.has(receipt), "Recolher durante a fisgada concede a recompensa uma vez.")
	_check(scene._landed_fish == plate and plate != null,"A retirada usa a ilustração da espécie sorteada.")
	if stage == "chuva":
		scene.set_region("lake",CAST,false)
		_check(scene._landed_fish == null,"Mudar de área encerra a retirada imediatamente.")
	else:
		await driver.advance(Plates.LANDING_SECONDS + 0.1)
		_check(scene._landed_fish == null,"A retirada se encerra sem nova entrada.")
	await driver.mouse_click_world(scene.hero + Vector2(64,0))
	if scene.fishing == null:
		return driver.fail("O segundo arremesso não começou.")
	await driver.advance(0.7)
	await driver.tap_key(KEY_SPACE)
	_check(scene.fishing == null and scene._landed_fish == null and game.count("fish") == fish_before + 2,
		"Recolher cedo conserva o lote anterior e não ilustra outra captura.")
	return await driver.walk_to(LAND)

func _capture(name: String) -> void:
	if output.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(output)
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image != null and image.save_png(output.path_join(name + ".png")) == OK, "Captura " + name)

