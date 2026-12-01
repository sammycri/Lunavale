extends SceneTree
## The release plaza through all four real edge corridors, with an isolated fair.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Fair := preload("res://scripts/e3_return_fair.gd")
const TownSquare := preload("res://scripts/e3_town_square.gd")
const CENTER := Vector2(886, 674)
const ROADS := [
	{"id":"town_west_post", "target":"farm", "read":Vector2(477, 570), "edge":Vector2(106, 544)},
	{"id":"town_north_post", "target":"stone", "read":Vector2(693, 272), "edge":Vector2(800, 106)},
	{"id":"town_east_post", "target":"lake", "read":Vector2(1136, 569), "edge":Vector2(1502, 544)},
	{"id":"town_south_post", "target":"forest", "read":Vector2(770, 812), "edge":Vector2(798, 982)},
]
const SERVICES := {
	"town_seed_plaque": Vector2(1273, 443),
	"dora_kitchen_sign": Vector2(1034, 854),
	"amelia_archive_sign": Vector2(578, 842),
}

class PlazaDriver extends "res://tests/real_input_driver.gd":
	var folder := ""
	var focus := Vector2.INF
	var sequence := 0

	func step() -> void:
		super.step()
		if folder.is_empty() or not focus.is_finite() or main.world.region != "town" or frame_count % 8 != 0:
			return
		if main.hero.distance_squared_to(focus) > 140.0 * 140.0:
			return
		RenderingServer.force_draw(true)
		var image := tree.root.get_texture().get_image()
		if image == null or image.save_png(folder.path_join("frame-%04d.png" % sequence)) != OK:
			fail("Falha na gravação da aproximação.")
		sequence += 1

var failures: Array[String] = []
var checks := 0
var output := ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var isolated := OS.get_environment("LUNAVALE_E7_PLAZA_PROFILE").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/"):
		push_error("Use um perfil descartável para o ensaio da praça.")
		quit(2)
		return
	if DisplayServer.get_name() != "headless":
		output = OS.get_environment("LUNAVALE_E7_PLAZA_OUTPUT")
	if not output.is_empty():
		DirAccess.make_dir_recursive_absolute(output)
	var scene := (load("res://scenes/release.tscn") as PackedScene).instantiate()
	scene.save_directory = "user://e7_plaza_%d" % OS.get_process_id()
	root.add_child(scene)
	scene.set_process(false)
	var game := root.get_node("Game")
	game.new_game()
	while game.day < 7:
		game.sleep_day()
	for fixture: Dictionary in [{"stage":"dia", "minutes":594}, {"stage":"noite", "minutes":1200}]:
		game.minutes = fixture.minutes
		scene.elapsed = 12.0
		scene.started = true
		scene.ui.close()
		scene.ui.hud.show()
		scene.set_region("town", CENTER, false)
		var driver := PlazaDriver.new(scene)
		if not output.is_empty() and OS.get_cmdline_user_args().has("--movement"):
			driver.folder = output.path_join(fixture.stage + "-movimento")
			DirAccess.make_dir_recursive_absolute(driver.folder)
		if fixture.stage == "dia" and not await _finish_fair(scene, game, driver):
			failures.append("A Feira do Retorno não foi concluída.")
		if not await _roads(scene, driver, fixture.stage):
			failures.append("A rota das placas foi interrompida durante " + fixture.stage)
		if fixture.stage == "dia" and scene.world.has_method("waymark_text_opacity"):
			await _services(scene, driver)
		driver.release_all()
		failures.append_array(driver.failures)
	var teardown := await Shutdown.shutdown(self, scene)
	_check(teardown.released, "A cena encerra ao final do circuito.")
	for failure: String in failures:
		push_error(failure)
	print("%s: %d verificações no circuito das quatro saídas, %d falhas." % [
		"PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	quit(0 if failures.is_empty() else 1)

func _finish_fair(scene: Node, game: Node, driver: PlazaDriver) -> bool:
	var seeds: int = game.count("seed")
	await driver.advance(0.45)
	for slot in [0, 1, 2]:
		if not await driver.walk_to(Fair.BOARD):
			return false
		await driver.tap_key(KEY_E)
		var label := "Levar cesta de " + str(Fair.GOODS[slot].name).to_lower()
		if not await driver.activate_button(label) or not await driver.walk_to(Fair.GOODS[slot].at):
			return false
		await driver.tap_key(KEY_E)
	_check(Fair.completed(game) and game.count("seed") == seeds + 4, "A feira mantém a recompensa real e o recibo.")
	_check("Quatro sementes" in scene.ui.toast_label.text, "O aviso de recompensa continua legível no centro.")
	await _capture("dia-feira-recompensa")
	return true

func _roads(scene: Node, driver: PlazaDriver, stage: String) -> bool:
	if not await driver.walk_to(CENTER):
		return false
	await driver.advance(0.35)
	await _capture(stage + "-centro")
	if scene.world.has_method("waymark_text_opacity"):
		var labels := 0
		for id: String in TownSquare.SIGNPOSTS.keys() + TownSquare.SERVICE_SIGNS.keys():
			if scene.world.waymark_text_opacity(scene, id) >= 0.16:
				labels += 1
		_check(labels <= 1, "O centro mantém o cenário livre de texto distante sob " + stage)
		var quest: Label = scene.ui.quest_label
		var hud_bounds := quest.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, quest.size)
		_check(not scene.world_label_visible(scene.get_global_transform_with_canvas().affine_inverse() * hud_bounds),
			"Os dizeres do cenário cedem espaço ao objetivo do HUD.")
	driver.focus = CENTER
	await driver.advance(0.5)
	await driver.tap_key(KEY_M)
	_check(scene.ui.modal and scene.ui.screen_id == "vale_map", "O mapa continua abrindo na praça.")
	for destination in ["Fazenda", "Pedra Clara", "Lago Sereno", "Bosque"]:
		_check(_has_destination(scene, destination), "O mapa conserva " + destination)
	await driver.tap_key(KEY_ESCAPE)
	_check(not scene.ui.modal and scene.world.region == "town", "O mapa fecha no mesmo lugar.")
	for route: Dictionary in ROADS:
		driver.focus = route.read
		if not await driver.walk_to(route.read):
			return false
		await driver.advance(0.12)
		await _capture(stage + "-" + route.target + "-placa")
		if scene.world.has_method("waymark_text_opacity"):
			_check(scene.world.waymark_text_opacity(scene, route.id) > 0.90,
				"Destino legível de perto sob %s para %s." % [stage, route.target])
		driver.focus = route.edge
		if not await driver.walk_to(route.edge):
			return false
		await _capture(stage + "-" + route.target + "-soleira")
		driver.focus = Vector2.INF
		if not await driver.travel(route.target) or not await driver.travel("town") or not await driver.walk_to(CENTER):
			return false
		_check(scene.world.region == "town", "Travessia e volta por " + route.target)
	return true

func _services(scene: Node, driver: PlazaDriver) -> void:
	var names := TownSquare.SERVICE_SIGNS.duplicate()
	names.merge(TownSquare.SIGNPOSTS)
	for mark: Dictionary in names.values():
		var font := ThemeDB.fallback_font
		_check(font.get_string_size(mark.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x <= mark.width - 23,
			"A inscrição cabe na placa de " + mark.label)
		if mark.has("subline"):
			_check(font.get_string_size(mark.subline, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x <= mark.width - 23,
				"A linha secundária cabe na placa de " + mark.label)
	for id: String in SERVICES:
		if not await driver.walk_to(SERVICES[id]):
			failures.append("Aproximação da placa interrompida para " + id)
			return
		_check(scene.world.waymark_text_opacity(scene, id) > 0.85, "O serviço tem nome legível perto: " + id)
		await _capture("dia-servico-" + id)

func _has_destination(scene: Node, destination: String) -> bool:
	for control in scene.ui.panel.find_children("*", "", true, false):
		if control is Button or control is Label:
			if destination in control.text or destination in control.tooltip_text:
				return true
	return false

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures.append(description)

func _capture(name: String) -> void:
	if output.is_empty():
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image != null and image.save_png(output.path_join(name + ".png")) == OK, "Captura " + name)

