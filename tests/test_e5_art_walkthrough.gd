extends "res://tests/playtest_vertical_slice.gd"
## Captures the campaign camera against unchanged game art and authored fixtures.

const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const OUTDOORS := {
	"farm": Vector2(759, 550), "town": Vector2(788, 541), "forest": Vector2(745, 466),
	"lake": Vector2(911, 608), "marsh": Vector2(703, 511), "stone": Vector2(1184, 312),
	"grove": Vector2(902, 543),
}
const INTERIORS := ["farm_house", "celia_house", "bento_workshop", "marsh_house",
	"lake_sisters_home", "amelia_archive", "quarry_boarding_house", "verdelume_apiary"]
const SHRINES := ["leaves_shrine", "water_shrine", "echo_shrine"]

var scene: Node
var game: Node
var output := ""
var failures: Array[String] = []
var captured := 0

func _start() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E5_PERF_PROFILE").replace("\\", "/").simplify_path()
	output = sandbox.path_join("art-review")
	var userdata := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not userdata.begins_with(sandbox + "/") or DisplayServer.get_name() == "headless" \
			or FileAccess.file_exists(E5_PLAYTEST_DIR.path_join("campanha-a/state.json")) \
			or OS.get_cmdline_user_args() != PackedStringArray(["--e3-preview", "--e5-playtest=campanha-a"]) \
			or DirAccess.make_dir_recursive_absolute(output) != OK:
		push_error("Abra a revisão de arte em um perfil gráfico novo e isolado.")
		quit(1)
		return
	_open_preview()
	scene = root.get_node("Lunavale")
	game = root.get_node("Game")
	var driver := Driver.new(scene)
	await _capture("00_titulo")
	if await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"):
		await _walkthrough()
	else:
		failures.append_array(driver.failures)
	driver.release_all()
	var teardown := await Shutdown.shutdown(self, scene)
	if not teardown.released:
		failures.append("Recursos da cena retidos.")
	for failure in failures:
		push_error(failure)
	print("%s: %d imagens da câmera nativa. Pasta %s" % [
		"PASS" if failures.is_empty() else "FAIL", captured, output])
	quit(0 if failures.is_empty() else 1)

func _walkthrough() -> void:
	game.minutes = 550.0
	for id: String in OUTDOORS:
		await _visit(id, OUTDOORS[id], "exterior_" + id)
	game.pet = true
	for id: String in INTERIORS + SHRINES:
		await _visit(id, Vector2(458, 510), "interior_" + id)
	for index in range(3):
		game.sleep_day()
	game.minutes = 1120.0
	await _visit("marsh", OUTDOORS.marsh, "clima_brejo_chuva_anoitecer")
	await _visit("town", OUTDOORS.town, "clima_praca_chuva_anoitecer")
	var original_day: int = game.day
	game.minutes = 590.0
	for sample: Array in [[1, "primavera"], [15, "verao"], [29, "outono"], [43, "inverno"]]:
		game.day = sample[0]
		await _visit("farm", OUTDOORS.farm, "estacao_" + sample[1])
	game.day = original_day
	for floor in [1, 4, 8, 12]:
		await _visit("mine", Vector2.ZERO, "aurora_%02d" % floor, floor)
	game.region = "stone"
	game.quest_index = game.Content.QUESTS.size()
	game.set_flag("home")
	if not game.prepare_abyss_expedition().valid:
		failures.append("Não abriu a expedição de revisão.")
		return
	for floor in [1, 5, 9, 24]:
		await _visit("mine", Vector2.ZERO, "abismo_%02d" % floor, floor, true)

func _visit(id: String, at: Vector2, label: String, floor: int = 1, endless: bool = false) -> void:
	scene.set_region(id, at, false, floor, endless)
	scene.ui.toast_timer = 0.0
	if scene.world.region != id or not scene.world.configuration_error.is_empty() or not scene.hero.is_finite():
		failures.append("Visita inválida: " + label)
		return
	await _capture(label)

func _capture(label: String) -> void:
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	if image == null or image.is_empty() or image.save_png(output.path_join(label + ".png")) != OK:
		failures.append("Captura indisponível: " + label)
		return
	captured += 1
