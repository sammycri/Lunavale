extends "res://tests/test_e2_opening_story.gd"
## Grows the donation using the campaign's actual tools, sleep and harvest.

const Garden := preload("res://scripts/e3_town_square.gd")
const DONATION_CELLS := [Vector2i(23, 18), Vector2i(23, 19), Vector2i(23, 20), Vector2i(23, 21), Vector2i(23, 22)]

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E3_TEST_APPDATA").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") \
			or FileAccess.file_exists(EXPANSION_SAVE_DIR + "/state.json") or "--e3-preview" not in OS.get_cmdline_user_args():
		push_error("Abra o ensaio da horta em uma pasta vazia isolada e com --e3-preview.")
		quit(1)
		return
	_open_preview()
	var scene := root.get_node("Lunavale")
	scene.set_process(false)
	var driver := InputDriver.new(scene)
	var ok := await _beginning(driver) and await _accept_garden_offer(driver) \
		and await _field(driver, DONATION_CELLS) and await _donate_and_check_garden(driver)
	ok = ok and driver.failures.is_empty()
	for failure: String in driver.failures:
		push_error(failure)
	driver.release_all()
	var teardown := await Shutdown.shutdown(self, scene)
	if ok and teardown.released:
		print("PASS: Horta comunitária. Oferta voluntária, cinco nabos plantados e colhidos, entrega presencial, recibo, recarga dos brotos e crescimento em dois dias.")
	quit(0 if ok and teardown.released else 1)

func _accept_garden_offer(driver: InputDriver) -> bool:
	var game := root.get_node("Game")
	if not await driver.travel("town"):
		return false
	var world: Node = driver.main.world
	for cell: Vector2i in Garden.GARDEN_BED_CELLS:
		if world.walkable(Grid.center(cell)):
			return driver.fail("O canteiro deve ocupar os próprios quadros.")
	if not world.walkable(Garden.GARDEN_APPROACH):
		return driver.fail("O corredor entre os canteiros deve aceitar caminhada.")
	if not await _inspect_garden(driver, "Ela está juntando nabos", "20_canteiros_vazios"):
		return false
	if not await driver.walk_to(Vector2(640, 570)):
		return false
	await driver.tap_key(KEY_E)
	if game.flag("e2_request_accepted:s01") or not _garden_label(driver, "Disponível · Canteiro de lembranças"):
		return driver.fail("Examinar a horta mantém o pedido como oferta no mural.")
	if not await driver.activate_button("Aceitar · Canteiro de lembranças"):
		return false
	if not game.flag("e2_request_accepted:s01") or not _garden_label(driver, "0/5"):
		return driver.fail("Aceitar no mural abre o objetivo antes da colheita.")
	return await driver.activate_button("Voltar ao mundo")

func _donate_and_check_garden(driver: InputDriver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	if game.count("turnip") < 5 or game.completed_sides.has(Garden.GARDEN_REQUEST):
		return driver.fail("A produção deixa cinco nabos prontos para entregar.")
	var money: int = game.money
	var turnips: int = game.count("turnip")
	var experience: int = game.skills.farming
	if not await driver.approach_npc("celia"):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Entregar materiais") or not await driver.activate_button("Entregar a Célia"):
		return false
	var planted: int = game.flags.get(Garden.GARDEN_PLANTED_DAY, 0)
	if not game.completed_sides.has(Garden.GARDEN_REQUEST) or not game.reward_receipts.has("side:s01") \
			or planted != game.day or game.money != money + 100 or game.skills.farming != experience + 25 \
			or game.count("turnip") != turnips - 5 or not _garden_label(driver, "A horta foi reaberta"):
		return driver.fail("Entregar uma vez registra a semeadura, paga ouro e XP e atualiza o recibo.")
	if not await driver.activate_button("Voltar") or not _garden_label(driver, "Reabri a horta a leste do poço"):
		return driver.fail("Célia reconhece a consequência no diálogo.")
	if not await driver.activate_button("Até logo") or not await _leave_celia_home(driver):
		return false
	if not await _inspect_garden(driver, "Os primeiros brotos", "21_primeiros_brotos"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Salvar") or not await driver.activate_button("Menu principal") \
			or not await driver.activate_button("Continuar"):
		return false
	await driver.advance(0.16)
	if game.flags.get(Garden.GARDEN_PLANTED_DAY) != planted or game.money != money + 100 \
			or not await _inspect_garden(driver, "Os primeiros brotos", "22_brotos_apos_recarga"):
		return driver.fail("Continuar no mesmo dia conserva os brotos e o pagamento.")
	for visit: Array in [["folhas novas", "23_folhas_novas"], ["Os nabos da horta cresceram", "24_horta_madura"]]:
		if not await _sleep(driver) or not await driver.travel("town") or not await _inspect_garden(driver, visit[0], visit[1]):
			return false
	if game.flags.get(Garden.GARDEN_PLANTED_DAY) != planted or game.money != money + 100:
		return driver.fail("Cuidar dos canteiros durante a passagem dos dias não repete a entrega.")
	if Garden.garden_stage(game.day, 0, true) != "mature":
		return driver.fail("Entregas de saves anteriores também deixam a horta aberta.")
	return true

func _leave_celia_home(driver: InputDriver) -> bool:
	var world: Node = driver.main.world
	if world.region == "town":
		return true
	for door: Dictionary in world.portals:
		if door.target == "town":
			return await driver.cross_portal(door)
	return driver.fail("Não achei a porta de saída para a praça.")

func _inspect_garden(driver: InputDriver, label: String, frame: String) -> bool:
	if not await driver.walk_to(Garden.GARDEN_APPROACH) or not await _capture(frame):
		return false
	await driver.tap_key(KEY_E)
	if not _garden_label(driver, "Horta comunitária") or not _garden_label(driver, label):
		return driver.fail("A horta deve reconhecer o estágio: " + label)
	return await driver.activate_button("Voltar à praça")

func _garden_label(driver: InputDriver, text: String) -> bool:
	if not driver.main.ui.modal:
		return false
	for label: Label in driver.main.ui.panel.find_children("*", "Label", true, false):
		if text in label.text:
			return true
	return false
