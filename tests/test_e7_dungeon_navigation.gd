extends SceneTree
## Progression fixtures isolate each gate. Movement and confirmation go through the game.

const Content := preload("res://scripts/content.gd")
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")

const DESCEND := "Caminhe até a escada para descer ao próximo piso"
const ASCEND := "Caminhe até a escada para voltar à superfície"
const GUARDIAN := "O guardião precisa repousar antes de descer."

var campaign: Node
var game: Node
var driver: Driver
var checks := 0
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E7_DUNGEON_QA").replace("\\", "/").simplify_path()
	var data := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not data.begins_with(sandbox + "/"):
		push_error("Use um APPDATA descartável para verificar as rotas da E7.")
		quit(2)
		return
	game = root.get_node("Game")
	campaign = load("res://scenes/release.tscn").instantiate()
	if campaign.get_script() == null:
		campaign.free()
		quit(2)
		return
	campaign.save_directory = "user://e7_dungeon_navigation"
	root.add_child(campaign)
	campaign.set_process(false)
	driver = Driver.new(campaign)
	if _check(await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"),
			"A cena de distribuição inicia uma nova história."):
		game.set_flag("talk_rony")
		_check_guardian()
		_check_deep_gate()
		await _check_surface_confirmation()
		_check_abyss_gate()
	driver.release_all()
	failures.append_array(driver.failures)
	var shutdown := await Shutdown.shutdown(self, campaign)
	_check(shutdown.released, "A cena fecha e libera os recursos de áudio.")
	for failure: String in failures:
		push_error(failure)
	print("%s: %d verificações de HUD, planta, travessia e retorno." %
		["PASS" if failures.is_empty() else "FAIL", checks])
	quit(0 if failures.is_empty() else 1)

func _check_guardian() -> void:
	campaign.set_region("mine", Vector2.ZERO, false, 4)
	var descent := _portal("mine_descend")
	if not _near(descent):
		return
	_check(campaign.ui.hint_label.text == GUARDIAN, "O HUD explica o guardião antes do gatilho no piso 4.")
	_check_chart(GUARDIAN)
	_cross(descent)
	_check(campaign.world.floor_index == 4 and campaign.ui.toast_label.text == GUARDIAN,
		"Caminhar na escada mantém o piso e confirma o motivo lido no HUD e na planta.")
	if not _defeat_guardian():
		return
	if not _near(descent):
		return
	_check(campaign.ui.hint_label.text == DESCEND, "O HUD libera a instrução no mesmo piso após a vitória.")
	_check_chart("")
	if not _check(game.save_game(), "O ensaio grava a vitória e a posição fora da escada."):
		return
	campaign.continue_game()
	_near(descent)
	_check(campaign.world.floor_index == 4 and campaign.ui.hint_label.text == DESCEND,
		"Recarregar conserva o desbloqueio no próprio piso 4.")
	_check_chart("")
	_cross(descent)
	_check(campaign.world.floor_index == 5 and not campaign.ui.modal,
		"Caminhar libera a descida sem interação adicional.")

func _defeat_guardian() -> bool:
	for guardian: Dictionary in campaign.enemies:
		if guardian.kind != "guardian":
			continue
		var origin: Vector2 = guardian.pos
		for direction: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			var hero := origin - direction * 38.0
			if not campaign.world.walkable(hero) or not campaign.world.has_line_of_sight(hero, origin) \
					or not campaign.world.enemy_can_engage(guardian, hero):
				continue
			campaign.hero = hero
			campaign.facing = direction
			guardian.hp = 1.0
			guardian.cooldown = 100.0
			campaign.attack()
			for frame: int in range(30):
				driver.step()
			return _check(game.flag("boss4"), "A ação de combate registra a vitória do guardião.")
	return _check(false, "O piso 4 oferece um ponto de combate livre para o golpe.")

func _check_deep_gate() -> void:
	campaign.set_region("mine", Vector2.ZERO, false, 1)
	if _near(_portal("mine_descend")):
		_check(campaign.ui.hint_label.text == DESCEND, "Um piso comum anuncia a descida aberta.")
		_check_chart("")
	game.begin_clovis_recovery()
	game.set_flag("boss8")
	campaign.set_region("mine", Vector2.ZERO, false, 8)
	var descent := _portal("mine_descend")
	if not _near(descent):
		return
	var closed: String = campaign.ui.hint_label.text
	_check(closed.contains("porta profunda") and not closed.contains("Clóvis"),
		"A porta profunda explica o estado sem antecipar a revelação de Clóvis.")
	_check_chart(closed)
	_cross(descent)
	_check(campaign.world.floor_index == 8 and campaign.ui.toast_label.text == closed,
		"O piso 8 continua fechado mesmo depois de derrotar o próprio guardião.")
	game.clovis = true
	game.set_flag("community")
	if _near(descent):
		_check(campaign.ui.hint_label.text == DESCEND, "A história completa libera a indicação da porta profunda.")
		_check_chart("")
		_cross(descent)
		_check(campaign.world.floor_index == 9, "A travessia libera o próximo piso quando a história permite.")

func _check_surface_confirmation() -> void:
	campaign.set_region("mine", Vector2.ZERO, false, 8)
	var ascent := _portal("mine_ascend")
	if not _near(ascent):
		return
	_check(campaign.world.interactions.any(func(marker: Dictionary) -> bool:
		return (marker.id == "ascend" and marker.get("north_return", false)
			and Vector2(marker.pos).distance_to(ascent.trigger.get_center()) < 2.0)
	), "A escadaria norte indica o mesmo lugar que a travessia reconhece.")
	_check(campaign.ui.hint_label.text == ASCEND and bool(ascent.get("confirm_surface", false)),
		"O retorno fica legível e requer confirmação.")
	_cross(ascent)
	if not _check(campaign.ui.screen_id == "aurora_exit", "Caminhar até a escadaria abre a confirmação."):
		return
	if _check(await driver.activate_button("Continuar na mina"), "Cancelar está disponível pela interface."):
		driver.step()
		_check(campaign.world.region == "mine" and campaign.world.floor_index == 8 and not campaign.ui.modal,
			"Cancelar preserva o piso e não reabre a confirmação ao ficar parado.")
		if not _near(ascent):
			return
		_cross(ascent)
		if _check(await driver.activate_button("Subir para Pedra Clara"), "A confirmação aparece ao se aproximar outra vez."):
			_check(campaign.world.region == "stone" and not campaign.ui.modal,
				"Confirmar retorna ao controle normal em Pedra Clara.")

func _check_abyss_gate() -> void:
	campaign.set_region("stone", Vector2(1408, 296), false)
	var entry := _portal("enter_endless")
	if not _near(entry):
		return
	var closed: String = campaign.ui.hint_label.text
	_check(closed.contains("passagem está selada"), "A entrada do Abismo usa a própria condição narrativa.")
	_cross(entry)
	_check(campaign.world.region == "stone" and campaign.ui.toast_label.text == closed,
		"Tocar a entrada selada mantém o jogador na superfície.")
	game.set_flag("home")
	if _near(entry):
		_check(campaign.ui.hint_label.text == closed, "A marca de casa sozinha não libera a entrada da campanha.")
		game.set_flag("restored")
		driver.step()
		_check(campaign.ui.hint_label.text.contains("Diário"),
			"Após a restauração, o motivo indica registrar o reencontro no Diário.")
		game.quest_index = Content.QUESTS.size()
		driver.step()
		_check(campaign.ui.hint_label.text == "Entrada do Abismo das Memórias · caminhe pelos trilhos",
			"Completar a história libera a indicação do Abismo.")
		_cross(entry)
		_check(campaign.world.is_abyss_expedition(), "Caminhar pela entrada liberada inicia a expedição.")

func _portal(id: String) -> Dictionary:
	for portal: Dictionary in campaign.world.portals:
		if portal.id == id:
			return portal
	_check(false, "O portal %s existe na região atual." % id)
	return {}

func _near(portal: Dictionary) -> bool:
	if portal.is_empty():
		return false
	var trigger: Rect2 = portal.trigger
	var center := trigger.get_center()
	for distance: float in [29.0, 25.0, 21.0]:
		for direction: Vector2 in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
			var point := center + direction * distance
			if not trigger.has_point(point) and campaign.world.walkable(point) \
					and campaign.world.has_line_of_sight(point, center):
				campaign.hero = point
				# Sample outside the trigger and clear any arrival latch or cooldown.
				campaign.transition_cooldown = 0.0
				driver.step()
				return true
	return _check(false, "Abordagem transitável fora do gatilho: %s." % portal.id)

func _cross(portal: Dictionary) -> void:
	var trigger: Rect2 = portal.trigger
	var center := trigger.get_center()
	var region: String = campaign.world.region
	var floor_index: int = campaign.world.floor_index
	for step: int in range(24):
		driver.steer(center - campaign.hero)
		driver.step()
		if campaign.world.region != region or campaign.world.floor_index != floor_index \
				or campaign.ui.modal or trigger.has_point(campaign.hero):
			break
	driver.release_all()

func _check_chart(expected_reason: String) -> void:
	campaign.show_map()
	var chart: Control = campaign.ui.screen_content.find_child("DungeonChart", true, false)
	_check(chart != null and chart.stairs.has("mine_descend")
		and chart.stairs.mine_descend.reason == expected_reason,
		"A planta apresenta a mesma condição do HUD no piso %d." % campaign.world.floor_index)
	campaign.ui.close()

func _check(condition: bool, message: String) -> bool:
	checks += 1
	if not condition:
		failures.append(message)
	return condition
