extends SceneTree

const Grid := preload("res://scripts/world_grid.gd")
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")

var main: Node
var driver: Driver
var game: Node
var checks := 0
var failures := PackedStringArray()

func _initialize() -> void:
	begin.call_deferred()

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures.append(description)
		push_error(description)

func hover(point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = driver.world_to_screen(point)
	event.global_position = event.position
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func begin() -> void:
	var profile := OS.get_environment("LUNAVALE_TOOL_PROFILE").replace("\\", "/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\", "/").begins_with(profile + "/"):
		quit(2)
		return
	root.size = Vector2i(960, 540)
	main = load("res://scenes/release.tscn").instantiate()
	main.save_directory = "user://ferramentas"
	root.add_child(main)
	main.set_process(false)
	game = root.get_node("Game")
	driver = Driver.new(main)
	if await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"):
		game.set_flag("e2_tool_mask", 127)
		main.set_region("mine", Vector2.ZERO, false, 1, false)
		await driver.tap_key(KEY_4)
		check(main.tool == 3, "A barra precisa equipar a picareta.")
		await exercise_ore()
		await exercise_hold()
	else:
		failures.append_array(driver.failures)
	driver.release_all()
	var done := await Shutdown.shutdown(self, main)
	print("%s: %d verificações da mira da picareta, %d falhas." % ["PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	quit(0 if failures.is_empty() and done.released else 1)

func exercise_ore() -> void:
	# Choose a real generated rock with walkable ground to its south.
	for ore: Dictionary in main.world.resources:
		var cell := Grid.footprint(ore).position
		var feet := Grid.center(cell + Vector2i.DOWN)
		if not main.world.walkable(feet) or not main.world.has_line_of_sight(feet, Grid.center(cell), str(ore.id)):
			continue
		main.hero = feet
		main.update_camera(0, true)
		var far := Grid.center(cell + Vector2i.UP * 2)
		main.facing = Vector2.RIGHT
		hover(far)
		var preview: Dictionary = main.mining_target_cell_snapshot()
		await photograph("mira-cobre")
		var energy_before: float = game.energy
		var hp_before: float = ore.hp
		await driver.mouse_click_world(far)
		print("MIRA minério=%s célula=%s realce=%s golpe=%s" % [ore.kind, cell, preview.get("cell"), main.active_work_intent.get("cell")])
		check(preview.get("cell") == cell and main.active_work_intent.get("cell") == cell, "Prévia e clique distante precisam apontar para o mesmo minério ao alcance.")
		hover(Grid.center(cell + Vector2i(2, 1)))
		check(main.mining_target_cell_snapshot().get("cell") == cell, "O golpe já iniciado conserva a célula.")
		check(ore.hp == hp_before and game.energy == energy_before, "Preparar o golpe ainda não afeta a rocha.")
		var duration: float = main.tool_timeline_duration()
		var contact: float = main.tool_timeline_contact()
		await driver.advance(contact + 0.01)
		await photograph("contato-cobre")
		await driver.advance(duration - contact + 0.05)
		check(game.removed.has(ore.id) or ore.hp < hp_before, "O contato da picareta danifica essa rocha.")
		check(game.energy < energy_before, "O acerto tem um custo único.")
		print("TEMPO contato_nominal=%.3f ciclo=%.3f energia=%.1f→%.1f" % [contact, duration, energy_before, game.energy])
		var origin := Grid.cell_at(feet)
		for step: Vector2i in Grid.CELL_STEPS:
			main.facing = -Vector2(step)
			hover(Grid.center(origin + step * 3))
			check(main.mining_target_cell_snapshot().get("cell") == origin + step, "Mira distante deve iluminar o vizinho do lado do cursor: " + str(step))
			hover(Grid.center(origin + step))
			check(main.mining_target_cell_snapshot().get("cell") == origin + step, "A mira adjacente mantém a célula indicada: " + str(step))
		return
	check(false, "O piso precisa oferecer uma rocha com aproximação livre.")

func exercise_hold() -> void:
	for hz: int in [30, 60, 144]:
		driver.dt = 1.0 / hz
		var start: int = main.work_sequence
		driver.press_key(KEY_SPACE)
		await driver.advance(1.16)
		driver.release_key(KEY_SPACE)
		var strokes: int = main.work_sequence - start
		await driver.advance(0.65)
		print("REPETIÇÃO Hz=%d golpes=%d após_soltar=%d" % [hz, strokes, main.work_sequence - start])
		check(strokes == 3 and main.work_sequence - start == 3, "Manter por 1,16 s executa três ciclos completos sem novo gesto após soltar.")
	var before: int = main.work_sequence
	driver.press_key(KEY_SPACE)
	driver.release_key(KEY_SPACE)
	await driver.advance(0.09)
	driver.press_key(KEY_SPACE)
	driver.release_key(KEY_SPACE)
	await driver.advance(1.1)
	check(main.work_sequence == before + 1, "Um segundo toque solto na preparação não é colocado em fila.")
	before = main.work_sequence
	driver.press_key(KEY_SPACE)
	await driver.advance(0.12)
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	await driver.advance(0.9)
	driver.release_key(KEY_SPACE)
	check(main.work_sequence == before + 1, "Fechar a pausa com o comando ainda pressionado não retoma o uso.")
	before = main.work_sequence
	driver.press_key(KEY_SPACE)
	await driver.tap_key(KEY_1)
	await driver.tap_key(KEY_4)
	await driver.advance(1.2)
	driver.release_key(KEY_SPACE)
	check(main.work_sequence == before + 1, "Trocar e reequipar a ferramenta exige nova pressão.")
	before = main.work_sequence
	driver.press_key(KEY_SPACE)
	driver.press_key(KEY_D)
	await driver.advance(0.18)
	driver.release_key(KEY_D)
	await driver.advance(1.1)
	driver.release_key(KEY_SPACE)
	check(main.work_sequence == before + 1, "Tentar andar interrompe a repetição.")
	before = main.work_sequence
	driver.press_key(KEY_SPACE)
	main.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	main.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	if main.ui.modal:
		await driver.tap_key(KEY_ESCAPE)
	await driver.advance(1.1)
	driver.release_key(KEY_SPACE)
	check(main.work_sequence == before + 1, "O retorno de foco não retoma a ferramenta por conta própria.")
	driver.dt = 1.0 / 60
	for device: String in ["mouse", "gamepad", "touch"]:
		if device == "touch":
			main.touch_controls.configure({"mode": "on"})
			await driver.settle()
		before = main.work_sequence
		await set_device_pressed(device, true)
		await driver.advance(1.12)
		await set_device_pressed(device, false)
		await driver.advance(0.65)
		print("ENTRADA dispositivo=%s golpes=%d" % [device, main.work_sequence - before])
		check(main.work_sequence == before + 3, "Pressão e soltura pelo dispositivo " + device)

func set_device_pressed(device: String, pressed: bool) -> void:
	var event: InputEvent
	match device:
		"mouse":
			var mouse := InputEventMouseButton.new()
			mouse.position = driver.world_to_screen(main.hero + Vector2.RIGHT * 37)
			mouse.global_position = mouse.position
			mouse.button_index = MOUSE_BUTTON_LEFT
			mouse.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
			mouse.pressed = pressed
			event = mouse
		"gamepad":
			var button := InputEventJoypadButton.new()
			button.button_index = JOY_BUTTON_X
			button.pressed = pressed
			event = button
		"touch":
			var touch := InputEventScreenTouch.new()
			touch.index = 2
			touch.position = main.touch_controls.get_global_transform_with_canvas() * main.touch_controls.control_rect("use_tool").get_center()
			touch.pressed = pressed
			event = touch
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await driver.settle()

func photograph(filename: String) -> void:
	var folder := OS.get_environment("LUNAVALE_TOOL_PHOTOS")
	if folder.is_empty():
		return
	if filename == "mira-cobre":
		# The HUD is normally repainted by the game loop between selection and use.
		driver.step()
		await create_timer(3.0).timeout
	main.queue_redraw()
	await driver.settle()
	RenderingServer.force_draw(false)
	var photo := root.get_texture().get_image()
	check(photo != null and photo.save_png(folder.path_join(filename + ".png")) == OK, "Captura gráfica da " + filename)

