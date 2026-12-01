extends "res://tests/playtest_vertical_slice.gd"

const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const ROUTES := [
	{"from": "farm", "to": "town", "arrival": Vector2(752, 560)},
	{"from": "forest", "to": "marsh", "arrival": Vector2(800, 500)},
]
const DIRECTION_KEYS := {
	Vector2.LEFT: KEY_A,
	Vector2.RIGHT: KEY_D,
	Vector2.UP: KEY_W,
	Vector2.DOWN: KEY_S,
}

var scene: Node
var driver: Driver
var game: Node

func _start() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E5_INPUT_APPDATA").replace("\\", "/").simplify_path()
	var userdata := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not userdata.begins_with(sandbox + "/") \
			or OS.get_cmdline_user_args() != PackedStringArray(["--e3-preview", "--e5-playtest=campanha-a"]) \
			or FileAccess.file_exists(E5_PLAYTEST_DIR.path_join("campanha-a/state.json")):
		push_error("Use um perfil novo de campanha em um diretório temporário isolado.")
		quit(1)
		return
	_open_preview()
	scene = root.get_node("Lunavale")
	game = root.get_node("Game")
	driver = Driver.new(scene)
	var ok := await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
	for pass_index in range(1, 4):
		for route: Dictionary in ROUTES:
			ok = await _cross(route, pass_index) and ok
	driver.release_all()
	for failure: String in driver.failures:
		push_error(failure)
	var teardown := await Shutdown.shutdown(self, scene)
	ok = ok and teardown.released and driver.failures.is_empty()
	print("%s: seis travessias com tecla mantida e um novo comando após a chegada." % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

func _cross(route: Dictionary, pass_index: int) -> bool:
	scene.set_region(route.from, route.arrival, false)
	await driver.settle(2)
	var edge: Dictionary = {}
	for candidate: Dictionary in scene.world.exits:
		if candidate.target == route.to:
			edge = candidate
			break
	if edge.is_empty():
		return driver.fail("Saída ausente: " + str(route))
	var outward: Vector2 = edge.outward
	var point: Vector2 = edge.contact - outward * 5
	if not scene.world.walkable(point) or not DIRECTION_KEYS.has(outward):
		return driver.fail("Ponto de aproximação inválido: " + str(route))
	# Place the fixture just inside the boundary. Movement and transition run
	# through real buffered key events and regular SceneTree process frames.
	scene.hero = point
	game.player_pos = point
	scene.transition_cooldown = 0.0
	var event_us := Time.get_ticks_usec()
	driver.press_key(DIRECTION_KEYS[outward])
	for frame in range(20):
		await process_frame
		if scene.world.region == route.to:
			break
	var arrival_us := Time.get_ticks_usec()
	if scene.world.region != route.to or scene.ui.modal:
		return driver.fail("A entrada falhou: " + str(route))
	var arrival: Vector2 = scene.hero
	await process_frame
	var held_us := Time.get_ticks_usec()
	if (scene.hero - arrival).dot(outward) <= 0.0:
		return driver.fail("Tecla mantida não moveu no primeiro quadro após chegada: " + str(route))
	driver.release_key(DIRECTION_KEYS[outward])
	var turn_position: Vector2 = scene.hero
	var turn_us := Time.get_ticks_usec()
	driver.press_key(DIRECTION_KEYS[-outward])
	await process_frame
	var response_us := Time.get_ticks_usec()
	driver.release_key(DIRECTION_KEYS[-outward])
	if scene.world.region != route.to or (scene.hero - turn_position).dot(-outward) <= 0.0:
		return driver.fail("Novo comando perdido após chegada: " + str(route))
	print("E5 input | %s > %s | visita %d | tecla até chegada %.2f ms | quadro com tecla mantida %.2f ms | novo comando %.2f ms | %s" % [
		route.from, route.to, pass_index, (arrival_us - event_us) / 1000.0,
		(held_us - arrival_us) / 1000.0, (response_us - turn_us) / 1000.0, DisplayServer.get_name()])
	return true
