extends "res://tests/test_e7_plaza_signs.gd"
## Release world signs under the HUD, with real paths and entrances.

const LakeSigns := preload("res://scripts/e3_lake_sereno.gd")
const MarshSigns := preload("res://scripts/e3_marsh.gd")
const Waymark := preload("res://scripts/world_waymark.gd")
const LAKE_CENTER := Vector2(830.3267, 593.54)
const APPROACHES := [
	{"id": "lake_iara_post", "point": Vector2(933, 561), "photo": "03-banca-placa"},
	{"id": "lake_pier_post", "point": Vector2(977, 662), "photo": "04-pier-placa"},
	{"id": "lake_waters_post", "point": Vector2(1302, 553), "photo": "05-aguas-placa"},
	{"id": "lake_west_post", "point": Vector2(167, 547), "photo": "06-lunavale-placa"},
]

func _run() -> void:
	var isolated := OS.get_environment("LUNAVALE_E7_PLAZA_PROFILE").replace("\\", "/").simplify_path()
	if isolated.is_empty() or not OS.get_user_data_dir().replace("\\", "/").simplify_path().begins_with(isolated + "/"):
		push_error("Use um perfil descartável para a sinalização exterior.")
		quit(2)
		return
	if DisplayServer.get_name() != "headless":
		output = OS.get_environment("LUNAVALE_E7_PLAZA_OUTPUT")
		if not output.is_empty():
			DirAccess.make_dir_recursive_absolute(output)
	var scene: Node = (load("res://scenes/release.tscn") as PackedScene).instantiate()
	scene.save_directory = "user://e7_regional_signs"
	root.add_child(scene)
	scene.set_process(false)
	var driver := PlazaDriver.new(scene)
	var game := root.get_node("Game")
	if await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"):
		while game.day < 11:
			game.sleep_day()
		game.quest_index = 10
		game.money = 501
		scene.ui.toast_timer = 0.0
		game.minutes = 474
		scene.set_region("lake", LAKE_CENTER, false)
		await driver.advance(0.3)
		if not await _lake(scene, driver) or not await _quarry(scene, driver, game) \
				or not await _marsh(scene, driver, game):
			failures.append("O percurso da sinalização exterior foi interrompido.")
	else:
		failures.append("O ensaio não saiu do título.")
	failures.append_array(driver.failures)
	driver.release_all()
	var teardown := await Shutdown.shutdown(self, scene)
	_check(teardown.released, "A cena de distribuição encerra.")
	for failure: String in failures:
		push_error(failure)
	print("%s: %d verificações da sinalização regional, %d falhas." % [
		"PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	quit(0 if failures.is_empty() else 1)

func _lake(scene: Node, driver: PlazaDriver) -> bool:
	await _capture("01-lago-centro")
	var labels := 0
	for id: String in LakeSigns.SIGNPOSTS.keys() + scene.world.LAKE_SERVICE_SIGNS.keys():
		if scene.world.waymark_text_opacity(scene, id) > 0.16:
			labels += 1
	_check(labels <= 1, "A vista da margem não acumula nomes da outra margem.")
	if await driver.approach_npc("iara"):
		await driver.tap_key(KEY_E)
		_check(scene.ui.modal, "A conversa com Iara continua disponível na margem.")
		if scene.ui.modal and _has_destination(scene, "Responder"):
			if not await driver.activate_button("Responder"):
				return false
		await _capture("02-atendimento-na-margem")
		await driver.tap_key(KEY_ESCAPE)
	for approach: Dictionary in APPROACHES:
		if not await driver.walk_to(approach.point):
			return false
		await driver.advance(0.14)
		_check(scene.world.waymark_text_opacity(scene, approach.id) > 0.80,
			"Legenda próxima e dentro da área livre para " + approach.id)
		var mark: Dictionary = LakeSigns.SIGNPOSTS[approach.id]
		var hero: Vector2 = scene.hero
		var actor := Rect2(hero - Vector2(14, 46), Vector2(28, 45))
		_check(not Waymark.caption_bounds(mark.foot, mark, hero).intersects(actor),
			"A legenda não cobre a silhueta perto de " + approach.id)
		await _capture(approach.photo)
		if approach.id == "lake_iara_post":
			var door: Dictionary = _door(scene, "iara_shop")
			if not await driver.cross_portal(door) or scene.world.region != "iara_shop":
				return false
			if not await driver.cross_portal(_door(scene, "lake")) or scene.world.region != "lake":
				return false
			_check(true, "A placa e seu apoio não bloqueiam a ida e volta à banca.")
		elif approach.id == "lake_pier_post":
			var deck := LakeSigns.DECK.end - Vector2(35, 22)
			if not await driver.walk_to(deck):
				return false
			_check(scene.hero.distance_to(deck) < 4.0 and not scene.world.walkable(deck + Vector2(0, 60)),
				"A ligação do píer preserva a continuidade da madeira e a colisão com a água.")
			await _capture("04b-pier-na-ponta")
		elif approach.id == "lake_waters_post":
			var gate: Dictionary = _door(scene, "water_shrine")
			_check(not gate.is_empty() and not str(scene.dungeon_gate_reason(gate)).is_empty(),
				"O arco conserva a pista narrativa antes de liberar o santuário.")
			await driver.tap_key(KEY_M)
			_check(scene.ui.modal and scene.ui.screen_id == "vale_map" and _has_destination(scene, "Lago Sereno"),
				"A carta continua identificando o destino.")
			await driver.tap_key(KEY_ESCAPE)
			_check(not scene.ui.modal and scene.world.region == "lake", "Fechar a carta devolve à mesma margem.")
	return await driver.travel("town")

func _quarry(scene: Node, driver: PlazaDriver, game: Node) -> bool:
	if not await driver.travel("stone") or not await driver.walk_to(Vector2(865, 676)):
		return false
	var first_board := Rect2(Vector2(846 - 83, 640 - 30), Vector2(166, 27))
	var visible := Waymark.inscription_visible(scene, first_board)
	_check(visible, "A pista ‘Mina da Aurora’ em Pedra Clara é legível de perto.")
	await _capture("07-pedra-clara-pista")
	var quest: Label = scene.ui.quest_label
	var quest_bounds := quest.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, quest.size)
	var inverse: Transform2D = scene.get_global_transform_with_canvas().affine_inverse()
	_check(not Waymark.inscription_visible(scene, inverse * quest_bounds), "A regra comum protege o objetivo do HUD.")
	scene.ui.toast("Aviso de teste para o espaço de notificação.")
	var toast: Control = scene.ui.toast_label
	var toast_bounds := toast.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, toast.size)
	_check(not Waymark.inscription_visible(scene, inverse * toast_bounds), "A regra comum protege o aviso fora da camada do HUD.")
	scene.change_preference("touch_controls", "on")
	var touch: Dictionary = scene.touch_controls.snapshot()
	var rect: Rect2 = touch.controls.get("joystick", Rect2())
	_check(touch.enabled and touch.gameplay_active and rect.has_area(), "A verificação ativou os controles de toque.")
	if rect.has_area():
		var on_screen: Rect2 = scene.touch_controls.get_global_transform_with_canvas() * rect
		_check(not Waymark.inscription_visible(scene, inverse * on_screen), "A regra comum protege os alvos dos botões de toque.")
	scene.change_preference("touch_controls", "off")
	if not await driver.walk_to(Vector2(1177, 349)):
		return false
	await _capture("08-aurora-entrada")
	var mine: Dictionary = _door(scene, "mine")
	_check(not mine.is_empty() and not game.flag("talk_rony"), "A cadeia inicial da Aurora continua fechada e identificável.")
	game.set_flag("talk_rony")
	if not await driver.cross_portal(mine) or scene.world.region != "mine":
		return false
	_check(scene.world.floor_index == 1, "A abertura leva ao primeiro piso.")
	if not await driver.cross_portal(_door(scene, "stone")):
		return false
	_check(scene.world.region == "stone", "A escadaria de volta continua funcional.")
	return await driver.travel("town")

func _marsh(scene: Node, driver: PlazaDriver, game: Node) -> bool:
	if not await driver.travel("forest") or not await driver.walk_to(Vector2(858, 563)):
		return false
	await _capture("09-bosque-entroncamento")
	if not await driver.travel("marsh"):
		return false
	game.minutes = 1122
	var posts := {
		"marsh_patrol_sign": Vector2(534, 627),
		"marsh_cottage_sign": Vector2(1095, 591),
		"marsh_pier_sign": Vector2(1005, 691),
		MarshSigns.WEST_POST_ID: Vector2(165, 556),
	}
	for id: String in posts:
		if not await driver.walk_to(posts[id]):
			return false
		_check(scene.world.waymark_text_opacity(scene, id) > 0.8, "A placa do Brejo mantém a leitura de " + id)
		await _capture("10-" + id)
		if id == "marsh_pier_sign":
			var deck := MarshSigns.DECK.end - Vector2(35, 22)
			if not await driver.walk_to(deck):
				return false
			_check(scene.hero.distance_to(deck) < 4.0 and not scene.world.walkable(deck + Vector2(0, 52)),
				"A lanterna, o convés e a água mantêm a mesma circulação.")
			await _capture("11-remanso-anoitecer")
	return await driver.travel("forest") and await driver.travel("town")

func _door(scene: Node, region: String) -> Dictionary:
	for portal: Dictionary in scene.world.portals:
		if portal.get("target", "") == region:
			return portal
	return {}
