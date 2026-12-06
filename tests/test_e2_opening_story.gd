extends "res://tests/test_e2_farm_day.gd"
## The opening story must progress by real world actions from a new save.

const STORY_PLOTS := [Vector2i(23,18),Vector2i(23,19),Vector2i(23,20)]

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\","/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\","/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or FileAccess.file_exists(SAVE_DIR + "/state.json"):
		push_error("Use uma pasta de dados de teste vazia e isolada.")
		quit(1)
		return
	var release_opening := "--release-opening" in OS.get_cmdline_user_args()
	if release_opening:
		var campaign := load("res://scenes/release.tscn").instantiate() as Node
		campaign.save_directory = SAVE_DIR
		root.add_child(campaign)
	else:
		_open_preview()
	var scene := root.get_node("Lunavale")
	scene.set_process(false)
	var driver := _route_driver(scene)
	var ok: bool
	if release_opening:
		if "--compact-safe-area" in OS.get_cmdline_user_args():
			root.content_scale_size = Vector2i(640,360)
			root.size = Vector2i(640,360)
			await driver.settle()
			scene.change_preference("touch_controls","on")
			scene.touch_controls.configure({"safe_insets":Vector4(42,22,38,22)})
			scene._sync_safe_ui()
			await driver.settle()
			if not _check_compact_viewport(driver):
				quit(1)
				return
		ok = await _opening_computer(driver,true)
	else:
		ok = await _beginning(driver) and await _field(driver) and await _rumors(driver) and await _aurora(driver)
		if ok:
			ok = await _store_cook_and_sell(driver)
	ok = ok and driver.failures.is_empty()
	for failure: String in driver.failures:
		push_error(failure)
	driver.release_all()
	var teardown := await Shutdown.shutdown(self,scene)
	if ok and teardown.released:
		if release_opening:
			print("PASS: Release opening guides the player from the farm to the computer, handles keyboard, mouse and touch, and preserves the memory on reload.")
		else:
			print("PASS: E2 story from empty tools to the Aurora return with equipment earned via house, Célia, Iara, Lia and Bento. Three turnips, explicit report, one chapter payout, reward history and return to title on the same save.")
	quit(0 if ok and teardown.released else 1)

func _route_driver(scene: Node) -> RefCounted:
	return InputDriver.new(scene)

func _check_compact_viewport(driver: RefCounted) -> bool:
	return (root.get_visible_rect().size == Vector2(640,360) and driver.main.ui.safe_ui_rect().size == Vector2(560,316)) \
		or driver.fail("The compact opening needs 640 × 360 with 316 safe vertical pixels")

func _opening_computer(driver: RefCounted, check_pointer: bool = false) -> bool:
	var game := root.get_node("Game")
	var scene: Node = driver.main
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return false
	await driver.advance(0.12)
	if scene.tool_access_mask() != 0 or game.count("seed") != 0 or not scene.inventory_snapshot().tools.is_empty():
		return driver.fail("A new E2 story must start with empty tool slots and no seeds")
	if not await _capture("13_inicio_sem_ferramentas"):
		return false
	await driver.tap_key(KEY_SPACE)
	if scene.tool_action_timer > 0 or scene.tool != -1:
		return driver.fail("Using the tool command before acquisition must not create a stroke")
	if "computador" not in driver.main.ui.quest_label.text:
		return driver.fail("The opening objective must lead toward the computer")
	if "porta da Casa" not in scene.quest_hint():
		return driver.fail("The journal must lead to the door from outside")
	if not await driver.travel("farm_house"):
		return false
	if "mesa" not in scene.quest_hint() or "porta" in scene.quest_hint():
		return driver.fail("Inside the house the journal must lead to the computer")
	if check_pointer:
		for touch: bool in [false, true]:
			scene.ui.toast_label.text = ""
			await _point_at_computer(driver,touch)
			if scene.ui.modal or game.flag("e2_computer_memory") or "Aproxime-se" not in scene.ui.toast_label.text:
				return driver.fail("Targeting the computer out of reach must explain how to approach it")
		if not await _capture("00_computador_fora_de_alcance"):
			return false
		if "--compact-safe-area" in OS.get_cmdline_user_args() and not _compact_hud_clear(driver):
			return false
	if not await _take_hoe(driver) or not await driver.walk_to_marker("computer",Vector2(18,8)):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Ligar o computador") or not await _capture("01_o_computador"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if game.flag("e2_computer_memory") or game.quest_index != 0:
		return driver.fail("Closing the memory early must keep the objective available")
	if check_pointer:
		await _point_at_computer(driver,false)
		if not await driver.activate_button("Ligar o computador"):
			return false
		await driver.tap_key(KEY_ESCAPE)
		if game.flag("e2_computer_memory"):
			return driver.fail("The mouse path must respect cancelling before storing the memory")
		await _point_at_computer(driver,true,true)
		if scene.tool_action_timer > 0.0:
			return driver.fail("A leading emulated click on the computer must not swing the equipped tool")
	else:
		await driver.tap_key(KEY_E)
	if not await driver.activate_button("Ligar o computador") or not await driver.activate_button("Guardar a lembrança"):
		return false
	await driver.advance(0.12)
	if not game.flag("e2_computer_memory") or game.quest_index != 0 or "Célia" not in driver.main.ui.quest_label.text:
		return driver.fail("Reading the computer should lead to a conversation with Célia")
	if not check_pointer:
		return true
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Menu principal") or not await driver.activate_button("Continuar"):
		return false
	await driver.advance(0.16)
	return (game.flag("e2_computer_memory") and "Célia" in scene.quest_hint()) \
		or driver.fail("Reloading must keep the memory and the next direction")

func _compact_hud_clear(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var ui: Node = scene.ui
	var buttons: Dictionary = scene.touch_controls.snapshot().controls
	for widget: Control in [ui._location_panel,ui._stats_panel,ui.tools_row,ui.toast_label]:
		var rect := widget.get_global_rect()
		if not ui.safe_ui_rect().encloses(rect):
			return driver.fail("HUD outside compact safe rectangle: " + str(rect))
		for action: String in buttons:
			if rect.intersects(buttons[action]):
				return driver.fail("Compact touch control overlaps HUD: %s %s" % [action,rect])
	if ui.tools_row.get_global_rect().intersects(ui.toast_label.get_global_rect()):
		return driver.fail("Wrapped notice covers the compact hotbar")
	return (ui.toast_label.visible and ui.toast_label.modulate.a >= 0.95) or driver.fail("Interaction feedback lost contrast")

func _point_at_computer(driver: RefCounted, touch: bool, emulated_mouse_first: bool = false) -> void:
	var scene: Node = driver.main
	scene.camera.force_update_scroll()
	var position: Vector2 = scene.get_global_transform_with_canvas() * Vector2(262,477)
	if not scene.ui.safe_ui_rect().has_point(position):
		driver.fail("The computer must be visible inside the safe area before pointer input")
		return
	for pressed: bool in [true, false]:
		if not touch or emulated_mouse_first:
			var click := InputEventMouseButton.new()
			click.position = position
			click.global_position = position
			click.button_index = MOUSE_BUTTON_LEFT if touch else MOUSE_BUTTON_RIGHT
			click.device = InputEvent.DEVICE_ID_EMULATION if touch else 0
			click.pressed = pressed
			root.push_input(click,true)
		if touch:
			var event := InputEventScreenTouch.new()
			event.index = 1
			event.position = position
			event.pressed = pressed
			root.push_input(event,true)
		await driver.settle(2)

func _beginning(driver: RefCounted) -> bool:
	if not await _opening_computer(driver):
		return false
	var game := root.get_node("Game")
	var scene: Node = driver.main
	if not await driver.travel("town") or not await driver.approach_npc("celia") or not await _talk_and_reply(driver):
		return false
	await driver.advance(0.15)
	if game.quest_index != 1 or not game.reward_receipts.has("quest:0") or game.flag("e2_harvest_accepted"):
		return driver.fail("Declining the offer should finish the homecoming while leaving the crop request optional")
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Menu principal") or not await driver.activate_button("Continuar"):
		return false
	await driver.advance(0.16)
	if game.quest_index != 1 or not game.reward_receipts.has("quest:0") or game.flag("e2_harvest_accepted"):
		return driver.fail("Loading an older crop chapter with no acceptance must keep the offer and the earlier receipt")
	if not await driver.approach_npc("celia"):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Continuar") or not await driver.activate_button("Responder") or not await _capture("10_oferta_de_celia"):
		return false
	if not await driver.activate_button("Aceitar o pedido dos três nabos"):
		return false
	await driver.advance(0.15)
	if not game.flag("e2_harvest_accepted") or game.reward_receipts.has("quest:1"):
		return driver.fail("Accepting the crop request should register it without paying out yet")
	if scene.tool_access_mask() != 0b0000111 or game.count("seed") != 8 or not game.reward_receipts.has("story:e2:celia_field_kit"):
		return driver.fail("Célia should grant exactly eight seeds and the watering can with the acceptance")
	if not await _capture("14_material_de_celia"):
		return false
	if "--seed-replacement" in OS.get_cmdline_user_args() and not await _test_seed_replacement(driver):
		return false
	# Iara can be met early. The rumor chapter must remember what she explained.
	if not await driver.travel("lake") or not await driver.approach_npc("iara"):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Continuar") or not await _capture("02_iara_no_lago"):
		return false
	if not await driver.activate_button("Responder") or not await driver.activate_button("Pegar a vara de pesca"):
		return false
	await driver.advance(0.15)
	if not scene.has_tool_slot(5) or not game.reward_receipts.has("story:e2:iara_rod"):
		return driver.fail("Iara should hand over the first fishing rod")
	return (game.flag("talk_iara") and game.quest_index == 1) or driver.fail("An early discovery must leave the turnip requirement in force")

func _take_hoe(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	if not await driver.walk_to_marker("storage",Vector2(0,18)):
		return false
	await driver.tap_key(KEY_E)
	if not await _capture("15_enxada_no_bau") or not await driver.activate_button("Pegar a enxada"):
		return false
	await driver.advance(0.15)
	if driver.main.tool_access_mask() != 1 or not game.reward_receipts.has("story:e2:farm_chest"):
		return driver.fail("The chest should grant the hoe once and nothing else")
	await driver.tap_key(KEY_E)
	if driver.main.ui.screen_id != "storage":
		return driver.fail("The chest should reopen ordinary storage after picking up the hoe")
	await driver.tap_key(KEY_ESCAPE)
	return true

func _test_seed_replacement(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	game.inventory.erase("seed") # Simulate a player who lost every unplanted seed.
	if "reposição" not in driver.main.quest_hint():
		return driver.fail("The journal should connect lost seeds to Célia's replacement dialogue")
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Continuar") or not await driver.activate_button("Responder"):
		return false
	if not await driver.activate_button("Pedir sementes de reposição") or game.count("seed") != 3:
		return driver.fail("Célia should replace only enough seeds to finish the request")
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Continuar") or not await driver.activate_button("Responder"):
		return false
	for button: Button in driver.main.ui.panel.find_children("*","Button",true,false):
		if button.text.begins_with("Pedir sementes"):
			return driver.fail("The replacement should not be offered a second time that day")
	return await driver.activate_button("Até logo")

func _field(driver: RefCounted, field_cells: Array = STORY_PLOTS) -> bool:
	var game := root.get_node("Game")
	if not await driver.travel("farm"):
		return false
	if "Prepare terra livre" not in driver.main.quest_hint():
		return driver.fail("The first harvest hint must explain how to begin planting")
	for cell: Vector2i in field_cells:
		if not await _face_plot(driver,cell):
			return false
		await _stroke(driver,KEY_1)
		await _stroke(driver,KEY_2)
		if not game.plot_status(cell).planted:
			return driver.fail("The narrative crop should be planted normally")
	if not game.is_raining() and "terra seca" not in driver.main.quest_hint():
		return driver.fail("The journal should identify crops that still need watering")
	for night: int in 2:
		for cell: Vector2i in field_cells:
			if not await _face_plot(driver,cell):
				return false
			await _stroke(driver,KEY_3)
		if "já foram regados" not in driver.main.quest_hint():
			return driver.fail("The journal should point toward a new day after watering")
		if night == 0:
			await driver.tap_key(KEY_ESCAPE)
			if not await driver.activate_button("Diário") or driver.main.ui.screen_id != "story_journal":
				return driver.fail("The current farming advice should be accessible in the journal")
			var notice: Label = driver.main.ui.panel.find_child("JournalNotice", true, false)
			if notice == null or "Terra regada" not in notice.text or driver.main.ui.toast_label.visible:
				return driver.fail("The watering notice should stay inside the journal, clear of the footer")
			if not await _capture("16_diario_depois_da_rega"):
				return false
			await driver.tap_key(KEY_ESCAPE)
			await driver.tap_key(KEY_ESCAPE)
		if not await _sleep(driver):
			return false
	if "nabo pronto" not in driver.main.quest_hint():
		return driver.fail("The journal should explain how to harvest ripe turnips")
	for cell: Vector2i in field_cells:
		if not await _face_plot(driver, cell):
			return false
		await driver.tap_key(KEY_E)
		await driver.advance(0.30)
		if game.quest_index != 1 or game.reward_receipts.has("quest:1"):
			return driver.fail("The crop chapter should wait for the report to Célia")
	if "Conte a Célia" not in driver.main.ui.quest_label.text or not await _capture("03_apos_tres_nabos"):
		return driver.fail("The three turnips should leave a clear report objective")
	return await _report_to_celia(driver)

func _report_to_celia(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	if not await driver.travel("town"):
		return false
	if driver.main.npc_states.celia.area == "celia_house" and not await _take_portal(driver,"enter_celia_house","celia_house"):
		return false
	if not await driver.approach_npc("celia"):
		return false
	var coins: int = game.money
	var turnips: int = game.count("turnip")
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Continuar") or not await driver.activate_button("Responder"):
		return false
	if not await driver.activate_button("Contar sobre a colheita"):
		return false
	await driver.advance(0.25)
	if game.quest_index != 2 or game.money != coins + 40 or game.count("turnip") != turnips or not game.reward_receipts.has("quest:1"):
		return driver.fail("Reporting to Célia should complete and pay for the crop chapter once")
	if "Concluída · Terra que espera · +40 ouros" not in driver.main.ui.toast_label.text:
		return driver.fail("The completed crop chapter and payment should be visible")
	if not await _capture("11_recompensa_dos_nabos"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Diário") or not await driver.activate_button("Missões concluídas"):
		return false
	var entries := PackedStringArray()
	for label: Label in driver.main.ui.body.find_children("*","Label",true,false):
		entries.append(label.text)
	if not entries.has("Terra que espera") or entries.count("+40 ouros") != 2:
		return driver.fail("The journal must list the two completed chapters and their payments")
	if not await _capture("12_historico_das_missoes"):
		return false
	for _screen in 3:
		await driver.tap_key(KEY_ESCAPE)
	return not driver.main.ui.modal or driver.fail("Leaving the journal should resume the world")

func _rumors(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	var scene: Node = driver.main
	if "Bento" not in scene.ui.quest_label.text or not await driver.travel("town"):
		return driver.fail("The current objective should direct the player to the remaining witness")
	if scene.npc_states.bento.area == "bento_workshop":
		if not await _take_portal(driver,"enter_bento_workshop","bento_workshop"):
			return false
		if scene.ui.modal and not await driver.activate_button("Continuar"):
			return false
	if not await driver.approach_npc("bento") or not await _talk_and_reply(driver):
		return false
	await driver.advance(0.16)
	if game.quest_index != 2 or scene.has_tool_slot(3) or scene.has_tool_slot(4):
		return driver.fail("Talking to Bento without accepting the equipment must not skip the acquisition")
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Continuar") or not await driver.activate_button("Responder") or not await _capture("16_equipamento_de_bento"):
		return false
	if not await driver.activate_button("Receber picareta e espada"):
		return false
	await driver.advance(0.16)
	if game.quest_index != 3 or "Rony" not in scene.ui.quest_label.text:
		return driver.fail("Bento and the earlier clue from Iara must open the search for Rony")
	if not scene.has_tool_slot(3) or not scene.has_tool_slot(4) or not game.reward_receipts.has("story:e2:bento_mine_gear"):
		return driver.fail("Bento must hand over both unlocked tools before the mine")
	if scene.world.region == "bento_workshop" and not await _take_portal(driver,"exit_bento_workshop","town"):
		return false
	if not await driver.travel("forest") or not await driver.approach_npc("lia"):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Pegar a rede") or not scene.has_tool_slot(6) or not game.reward_receipts.has("story:e2:lia_net"):
		return driver.fail("Lia must hand over the insect net")
	if not await driver.travel("marsh") or not await driver.approach_npc("rony"):
		return false
	if scene.npc_states.rony.activity != "Investigando os rastros":
		return driver.fail("Rony needs a physical track patrol during the chapter")
	await driver.tap_key(KEY_E)
	if not await _capture("04_rony_no_brejo") or not await driver.activate_button("Até logo"):
		return false
	await driver.advance(0.16)
	return (game.quest_index == 4 and "Pedra Clara" in scene.ui.quest_label.text) or driver.fail("Rony must point toward Aurora")

func _aurora(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	var scene: Node = driver.main
	if not await driver.travel("stone") or not await _take_portal(driver,"enter_mine","mine"):
		return false
	await driver.advance(0.42)
	if game.quest_index != 4 or "superfície" not in scene.ui.quest_label.text:
		return driver.fail("The first expedition should ask for a safe return before the next chapter")
	if not game.flag("e2_aurora_entered") or "Mina da Aurora encontrada" not in scene.ui.toast_label.text:
		return driver.fail("Crossing into Aurora should explain what triggered the exploration objective")
	if not await _capture("05_objetivo_de_retorno"):
		return false
	if not await _leave_landing(driver) or not await _first_exploration(driver):
		return false
	if "--return-via-level-two" in OS.get_cmdline_user_args():
		if not await _descend_and_continue(driver):
			return false
	var cash_before_return: int = game.money
	var loot_before_return := _uncollected_combat_coins(game)
	if not await _take_portal(driver,"mine_ascend","stone"):
		return false
	await driver.advance(0.30)
	var reward_count := 0
	for chapter: int in 5:
		if game.reward_receipts.has("quest:%d" % chapter): reward_count += 1
	var picked_up_on_return := loot_before_return - _uncollected_combat_coins(game)
	var cash_after_return := cash_before_return + 40 + picked_up_on_return
	if game.quest_index != 5 or reward_count != 5 or game.money != cash_after_return or not game.flag("e2_aurora_returned"):
		return driver.fail("The return should close the fifth chapter and grant five tracked rewards")
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Menu principal") or not await driver.activate_button("Continuar"):
		return false
	await driver.advance(0.15)
	return (game.quest_index == 5 and game.money == cash_after_return and scene.world.region == "stone" and scene.tool_access_mask() == 127) or driver.fail("Continue must preserve the five completed chapters and all earned equipment")

func _uncollected_combat_coins(game: Node) -> int:
	var coins := 0
	for reward: Dictionary in game.pending_rewards.values():
		if reward.source == "combat":
			coins += int(reward.money)
	return coins

func _descend_and_continue(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	if not await _take_portal(driver,"mine_descend","mine") or scene.world.floor_index != 2:
		return driver.fail("The alternate route must descend naturally to floor two")
	await driver.advance(0.40)
	if game.quest_index != 4 or game.flag("e2_aurora_returned"):
		return driver.fail("Descending must not complete the return")
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Menu principal") or not await driver.activate_button("Continuar"):
		return false
	await driver.advance(0.42)
	if scene.world.region != "mine" or scene.world.floor_index != 2 or game.flag("e2_aurora_returned"):
		return driver.fail("Continue must restore floor two without registering a return")
	if not await _leave_landing(driver):
		return false
	return await _capture("07_saida_do_segundo_piso")

func _leave_landing(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var point: Vector2 = scene.hero
	for direction: Vector2 in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
		if scene.world.walkable(point + direction * 30):
			return await driver.walk_to(point + direction * 30)
	return driver.fail("The entrance landing should lead to a walkable tile")

func _first_exploration(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var ores: Array = scene.world.resources.filter(func(item: Dictionary) -> bool: return item.kind == "copper")
	var vein := _near_entry(driver,ores,42.0)
	if vein.is_empty() or not await driver.walk_to(vein.stance):
		return driver.fail("The first story expedition should yield a reachable copper vein")
	driver.steer(vein.facing)
	await driver.advance(0.07)
	driver.release_all()
	await _stroke(driver,KEY_4)
	await _stroke(driver,KEY_4)
	if not game.removed.has(vein.item.id):
		return driver.fail("Two actual pickaxe contacts should break the native copper")
	var ground: Array[Dictionary] = game.visible_ground_rewards()
	if ground.is_empty():
		return driver.fail("The ore should produce a physical reward")
	var copper: int = game.count("copper")
	if not await driver.walk_to(ground[0].position):
		return false
	await driver.advance(0.25)
	if game.count("copper") <= copper:
		return driver.fail("The first mined copper must be picked up by walking to it")
	var encounter := _near_entry(driver,scene.enemies,50.0)
	if encounter.is_empty() or not await driver.walk_to(encounter.stance):
		return driver.fail("The same expedition must contain a reachable live enemy")
	var enemy: Dictionary = encounter.item
	await driver.tap_key(KEY_5)
	for _attempt: int in 10:
		if not scene.enemies.has(enemy):
			break
		if scene.world.region != "mine" or scene.ui.modal:
			return driver.fail("The first expedition must be survivable with the starter sword")
		var aim: Vector2 = enemy.pos - scene.hero
		driver.steer(aim.normalized())
		await driver.advance(0.16 if aim.length() > 49.0 else 0.05)
		driver.release_all()
		await driver.tap_key(KEY_SPACE)
		await driver.advance(0.60)
	if not game.removed.has(enemy.id) or scene.world.region != "mine":
		return driver.fail("Normal inputs must defeat a naturally generated enemy")
	ground = game.visible_ground_rewards()
	if ground.is_empty() or not await _capture("06_saque_da_primeira_incursao"):
		return driver.fail("The first defeated enemy must leave loot")
	copper = game.count("copper")
	if not await driver.walk_to(ground[0].position):
		return false
	await driver.advance(0.24)
	return game.count("copper") > copper or driver.fail("The enemy's reward must be recoverable on foot")

func _near_entry(driver: RefCounted, entries: Array, distance: float) -> Dictionary:
	var scene: Node = driver.main
	var hero: Vector2 = scene.hero
	var ordered := entries.duplicate()
	ordered.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		return hero.distance_squared_to(a.pos) < hero.distance_squared_to(b.pos))
	driver._prepare_nav()
	var from: Vector2i = driver._grid_near(hero)
	for item: Dictionary in ordered:
		for direction: Vector2 in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
			var point: Vector2 = item.pos - direction * distance
			var to: Vector2i = driver._grid_near(point)
			if to.x < 0 or not scene.world.walkable(point) or not scene.world.boundary_transition(point).is_empty():
				continue
			if scene.world.has_line_of_sight(point,item.pos,str(item.id)) and not driver.nav.get_id_path(from,to).is_empty():
				return {"stance":point,"facing":direction,"item":item}
	return {}

func _talk_and_reply(driver: RefCounted) -> bool:
	await driver.tap_key(KEY_E)
	return await driver.activate_button("Continuar") and await driver.activate_button("Responder") and await driver.activate_button("Até logo")

func _take_portal(driver: RefCounted, id: String, destination: String) -> bool:
	var scene: Node = driver.main
	for portal: Dictionary in scene.world.portals:
		if portal.id == id:
			if portal.get("confirm_surface",false):
				if not await _cancel_and_reload_exit(driver,portal):
					return false
			return await driver.cross_portal(portal) and scene.world.region == destination
	return driver.fail("Missing story portal " + id)

func _cancel_and_reload_exit(driver: RefCounted, portal: Dictionary) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var trigger: Rect2 = portal.trigger
	var center := trigger.get_center()
	var cell := Grid.cell_at(center)
	var north: Vector2i = cell + Vector2i.UP
	var front := Grid.center(cell + Vector2i.DOWN)
	if int(scene.world.data.tiles[north.y][north.x]) != 0 or not scene.world.walkable(front):
		return driver.fail("The up staircase must meet a north wall and a walkable approach")
	if not await driver.walk_to(front) or not await _capture("08_escadaria_na_parede_norte"):
		return false
	if not await driver.walk_to(center,3.0,"aurora_exit") or scene.ui.screen_id != "aurora_exit":
		return driver.fail("Physical ascent must ask for confirmation")
	if not await _capture("09_confirmar_retorno"):
		return false
	var floor_number: int = scene.world.floor_index
	var position: Vector2 = scene.hero
	var loot: Array = game.visible_ground_rewards().duplicate(true)
	var inventory: Dictionary = game.inventory.duplicate()
	if not await driver.activate_button("Continuar na mina"):
		return false
	await driver.advance(0.25)
	if scene.ui.modal or scene.hero != position or scene.world.floor_index != floor_number or scene.world.region != "mine":
		return driver.fail("Cancelling must stay on the same floor and suppress immediate reopening")
	if game.flag("e2_aurora_returned") or game.visible_ground_rewards() != loot or game.inventory != inventory:
		return driver.fail("Cancelling must preserve loot and story progress")
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Menu principal") or not await driver.activate_button("Continuar"):
		return false
	await driver.advance(0.42)
	if scene.ui.modal or scene.world.region != "mine" or scene.world.floor_index != floor_number or not trigger.has_point(scene.hero):
		return driver.fail("Loading on the threshold must preserve the landing without reopening the prompt")
	return await driver.walk_to(front)
