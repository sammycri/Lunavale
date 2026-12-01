extends SceneTree

const Weather := preload("res://scripts/vale_weather.gd")
const Nature := preload("res://scripts/e7_outdoor_nature.gd")
const Camera := preload("res://scripts/pixel_camera.gd")
const Reveal := preload("res://scripts/story_reveals.gd")
const Chamber := preload("res://scripts/aurora_blue_chamber.gd")

var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E7_WORLD_PROFILE").replace("\\", "/").simplify_path()
	var data := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not data.begins_with(sandbox + "/"):
		push_error("Use dados descartáveis para testar a apresentação do mundo.")
		quit(2)
		return
	var game := root.get_node("Game")
	game.save_override = "user://e7_world_test.json"
	game.new_game()
	var campaign: Node = load("res://scripts/e3_resident_campaign.gd").new()
	campaign.expanded_exteriors = true
	root.add_child(campaign)
	campaign.set_process(false)
	campaign.ui.close()
	_check_weather_calendar()
	_check_shrines(campaign, game)
	_check_views()

	var positions := {"farm": Vector2(515, 442), "town": Vector2(97, 540),
		"forest": Vector2(500, 500), "lake": Vector2(1020, 722),
		"marsh": Vector2(1030, 703), "stone": Vector2(642, 744), "grove": Vector2(557, 620)}
	for region: String in positions:
		campaign.set_region(region, positions[region], false)
		var plants := Nature.layout(campaign.world)
		_check(plants.size() >= 24, "%s tem grupos de vegetação" % region)
		_check(plants.all(func(plant: Dictionary) -> bool:
			return campaign.world.distance_to_path(plant.at) >= 12.0 and not campaign.world.water_at(plant.at)),
			"%s preserva rotas e margens" % region)
		_check(Weather.is_exterior(campaign.world), "%s recebe clima exterior" % region)

	var captures := OS.get_environment("LUNAVALE_E7_WORLD_CAPTURE")
	if not captures.is_empty() and DisplayServer.get_name() != "headless":
		await _capture_world(campaign, game, captures)
	campaign.set_region("farm_house", Vector2(512, 514), false)
	_check(not Weather.is_exterior(campaign.world), "Precipitação não entra em casa")
	campaign.free()
	for failure: String in failures:
		push_error(failure)
	print(("%s: %d verificações de bordas, vegetação, clima e revelações." %
		["PASS" if failures.is_empty() else "FAIL", checks]))
	quit(0 if failures.is_empty() else 1)

func _check_weather_calendar() -> void:
	for day in range(1, 113):
		var kind := Weather.kind_for_day(day)
		_check((kind == "rain") == (day % 4 == 0), "Mantém os dias de rega por chuva.")
		_check(kind != "snow" or floori(float(day - 1) / 14.0) % 4 == 3, "Neva somente no inverno.")
	_check(Weather.kind_for_day(9) == "wind" and Weather.kind_for_day(55) == "snow", "Há inverno e rajadas no calendário.")
	_check(absf(Weather.sway(Vector2.ZERO, 1.0, "wind")) > absf(Weather.sway(Vector2.ZERO, 1.0, "rain")),
		"A copa inclina mais com rajadas.")

func _check_views() -> void:
	var size := Vector2(1600, 1088)
	for aspect: Vector2 in [Vector2(960, 540), Vector2(1280, 720), Vector2(1320, 540), Vector2(961, 541)]:
		var safe := Rect2(Vector2(25, 15), aspect - Vector2(50, 34))
		for feet: Vector2 in [Vector2(800, 540), Vector2(400, 400), Vector2(1100, 620)]:
			var frame := Camera.new().update(feet, 0.0, aspect, safe, size, true)
			_check(Rect2(Vector2.ZERO, size).encloses(Rect2(frame.scroll, aspect)), "Viewport cabe em %s no ponto %s." % [aspect, feet])
		for feet: Vector2 in [Vector2(20, 28), Vector2(1580, 28), Vector2(20, 1068), Vector2(1580, 1068)]:
			var frame := Camera.new().update(feet, 0.0, aspect, safe, size, true)
			_check(safe.grow(1.0).encloses(frame.body_screen), "O personagem fica visível junto à borda.")
			_check(Rect2(-Vector2.ONE * 544, size + Vector2.ONE * 1088).encloses(Rect2(frame.scroll, aspect)),
				"A continuação do terreno cobre a borda.")

func _check_shrines(campaign: Node, game: Node) -> void:
	for kind: String in ["leaves", "water", "echoes"]:
		var route := {"target": {"leaves":"leaves_shrine", "water":"water_shrine", "echoes":"echo_shrine"}[kind]}
		game.clovis = false
		game.set_flag("boss8", true)
		game.set_flag(Chamber.PHASE_FLAG, Chamber.Phase.SEALED)
		campaign.show_shrine(kind)
		var closed: String = campaign.dungeon_gate_reason(route)
		_check(not closed.is_empty() and not closed.contains("Clóvis"), "Arco fechado com pista local em " + kind)
		_check(not _text(campaign.ui.body).contains("Clóvis"), "Diálogo inicial sem revelação em " + kind)
		game.set_flag(Chamber.PHASE_FLAG, Chamber.Phase.IDENTIFIED)
		campaign.show_shrine(kind)
		_check(campaign.dungeon_gate_reason(route).contains("Clóvis") and _text(campaign.ui.body).contains("Clóvis"),
			"Referência após identificar Clóvis em " + kind)
		game.clovis = true
		campaign.show_shrine(kind)
		_check(campaign.dungeon_gate_reason(route).is_empty() and not _text(campaign.ui.body).contains("despertar"),
			"Acesso e instrução após restauração em " + kind)
		game.flags.erase(Chamber.PHASE_FLAG)
		_check(Reveal.clovis_known(game), "O estado antigo do Save5 preserva a revelação.")
	game.new_game()
	var abyss := {"id": "enter_endless"}
	_check(campaign.dungeon_gate_reason(abyss).contains("selada"), "O bloqueio do Abismo evita detalhes do epílogo.")
	game.set_flag("restored", true)
	_check(campaign.dungeon_gate_reason(abyss).contains("reencontro"), "Depois de restaurar, a pista orienta o reencontro.")
	game.new_game()
	campaign.ui.close()

func _text(node: Node) -> String:
	var result := str(node.get("text")) if node is Label or node is RichTextLabel else ""
	for child: Node in node.get_children():
		result += _text(child)
	return result

func _capture_world(campaign: Node, game: Node, path: String) -> void:
	DirAccess.make_dir_recursive_absolute(path)
	var normal_size := root.size
	for sample: Array in [
		["borda-praca", "town", Vector2(32, 540), 1],
		["borda-larga", "town", Vector2(32, 540), 1],
		["bosque", "forest", Vector2(500, 500), 1],
		["chuva-lago", "lake", Vector2(1048, 734), 4],
		["neve-fazenda", "farm", Vector2(580, 460), 55],
		["vento-brejo", "marsh", Vector2(980, 684), 9],
		["chuva-bosque", "forest", Vector2(800, 318), 4],
		["neve-bosque", "forest", Vector2(800, 318), 55],
		["vento-verdelume", "grove", Vector2(736, 433), 9],
	]:
		root.size = Vector2i(1320, 540) if sample[0] == "borda-larga" else normal_size
		await process_frame
		game.day = sample[3]
		campaign.set_region(sample[1], sample[2], false)
		campaign.started = true
		campaign.ui.update_hud(campaign.world, campaign.tool, "", campaign.story_objective(), campaign.tool_access_mask())
		for frame in [1, 2]:
			campaign.elapsed += 0.27
			campaign.queue_redraw()
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			_check(image.save_png(path.path_join("%s-%d.png" % [sample[0], frame])) == OK, "Captura " + str(sample[0]))

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures.append(description)
