extends "res://tests/test_e3_exteriors.gd"
## Comparative playthrough. Time advances through the running campaign and its bed.
## A checkpoint is a byte copy of the campaign's own save after a verified night.

var output := ""
var active_driver: Driver
var day_start := {}
var trace_start := 0
var photos: Array[String] = []
var wildlife_photos := {}
const OFFERING_BED := [Vector2i(23,19),Vector2i(23,20),Vector2i(22,20)]
const ForestTrees := preload("res://scripts/woodland.gd")
const TREE_BED := Vector2i(25,20)

# World time runs on synthetic frames during this benchmark. Drive the HUD on
# those same frames so the morning notice cannot follow the player for hours.
class CampaignDriver extends Driver:
	const Wildlife := preload("res://scripts/woodland_wildlife.gd")
	var sampled_wildlife := {}

	func step() -> void:
		super.step()
		main.ui._process(dt)
		if frame_count % 10 == 0 and main.started and not main.ui.modal and Wildlife.HABITATS.has(main.world.region):
			observe_wildlife()

	func observe_wildlife() -> void:
		var game := tree.root.get_node("Game")
		var viewport: Rect2 = main.get_viewport_rect()
		for animal: Dictionary in main.world.wild_animals.animals:
			var point: Vector2 = main.get_global_transform_with_canvas() * Wildlife._drawing_point(animal)
			var key := "%d/%s/%d/%s" % [game.day, main.world.region, animal.species, animal.state]
			if not sampled_wildlife.has(key) and viewport.grow(-12).has_point(point):
				sampled_wildlife[key] = true
				mark("fauna_no_enquadramento", {"dia": game.day, "hora": game.time_text(),
					"especie": ["esquilo", "lebre", "pato"][animal.species], "estado": animal.state,
					"tela": [roundi(point.x), roundi(point.y)]})

	func settle(frames: int = 4) -> void:
		for index in range(frames):
			await tree.process_frame
			if main.ui.modal:
				main.ui._process(dt)

func _start() -> void:
	var profile := OS.get_environment("LUNAVALE_PLAY20_PROFILE").replace("\\","/").simplify_path()
	output = OS.get_environment("LUNAVALE_PLAY20_OUT")
	if profile.is_empty() or output.is_empty() or not OS.get_user_data_dir().replace("\\","/").simplify_path().begins_with(profile+"/"):
		push_error("A rodada requer um perfil isolado e um diretório de evidências.")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(output)
	var scene: Node = load("res://scenes/release.tscn").instantiate()
	scene.save_directory = "user://play20"
	var save_path := ProjectSettings.globalize_path(scene.save_directory.path_join("state.json"))
	var resume := OS.get_environment("LUNAVALE_PLAY20_RESUME").to_int()
	var replay_one_day := "--rever-dia" in OS.get_cmdline_user_args() and resume >= 4
	if resume > 0:
		var checkpoint := output.path_join("manha-%02d.save" % resume)
		DirAccess.make_dir_recursive_absolute(save_path.get_base_dir())
		if resume < 4 or resume > 20 or DirAccess.copy_absolute(checkpoint,save_path) != OK:
			push_error("Falta o save da manhã solicitada.")
			quit(2)
			return
	elif FileAccess.file_exists(save_path) or FileAccess.file_exists(output.path_join("dia-01.json")):
		push_error("A partida nova requer dados vazios.")
		quit(2)
		return
	root.add_child(scene)
	scene.set_process(false)
	scene.ui.set_process(false)
	active_driver = CampaignDriver.new(scene)
	if DisplayServer.get_name() != "headless":
		RenderingServer.frame_post_draw.connect(_capture_wildlife_frame)
	var game := root.get_node("Game")
	var ok: bool
	if resume > 0:
		ok = await active_driver.activate_button("Continuar") and game.day == resume
		await active_driver.advance(0.2)
		day_start = _state()
	else:
		day_start = {"dia":1,"inicio":"Nova história"}
		ok = await _beginning(active_driver) and await _field(active_driver) and await _rumors(active_driver) and await _aurora(active_driver)
		if ok:
			ok = await _sleep(active_driver)
	while ok and game.day <= 20:
		# Let the normal arrival lock expire before walking straight back inside.
		await active_driver.advance(0.4)
		print("PLAY20 dia %d: %s" % [game.day,_assignment(game.day)])
		ok = await _day(active_driver,game.day)
		if ok:
			ok = await _capture("fim_da_atividade") and await _sleep(active_driver)
		if replay_one_day:
			break
	ok = ok and failures.is_empty() and active_driver.failures.is_empty()
	if replay_one_day:
		ok = ok and game.day == resume+1
	else:
		ok = ok and game.day == 21 and _complete_ledger()
	if not ok:
		_save_json("tentativa-interrompida.json",{"estado":_state(),"falhas":failures+active_driver.failures,
			"ultimas_entradas":active_driver.trace.slice(-16)})
		push_error("Rodada interrompida no dia %d: %s / %s" % [game.day,failures,active_driver.failures])
	elif replay_one_day:
		print("PASS: revisita pela manhã arquivada do dia %d." % resume)
	else:
		print("PASS: vinte dias ativos, vinte registros e save da manhã do dia 21.")
	active_driver.release_all()
	if RenderingServer.frame_post_draw.is_connected(_capture_wildlife_frame):
		RenderingServer.frame_post_draw.disconnect(_capture_wildlife_frame)
	var teardown := await Shutdown.shutdown(self,scene)
	quit(0 if ok and teardown.released else 1)

func _capture_wildlife_frame() -> void:
	var scene := active_driver.main
	if not scene.started or scene.ui.modal or not CampaignDriver.Wildlife.HABITATS.has(scene.world.region):
		return
	var day: int = root.get_node("Game").day
	for animal: Dictionary in scene.world.wild_animals.animals:
		if animal.state not in ["forage", "climb", "retreat"]:
			continue
		var name := "dia-%02d-fauna-%s-%s-%s.png" % [day, scene.world.region,
			["esquilo", "lebre", "pato"][animal.species], animal.state]
		if wildlife_photos.has(name):
			continue
		var screen: Vector2 = scene.get_global_transform_with_canvas() * CampaignDriver.Wildlife._drawing_point(animal)
		if not scene.get_viewport_rect().grow(-24).has_point(screen):
			continue
		var actual := root.get_texture().get_image()
		if actual != null and not actual.is_empty() and actual.save_png(output.path_join(name)) == OK:
			wildlife_photos[name] = true

func _assignment(day: int) -> String:
	return ["Chegada, Célia e semeadura","Rega e crescimento","Colheita, relato e primeira incursão",
		"Despensa, fogão e venda da produção","Comprar sementes no turno de Nilo","Descer e enfrentar o guardião das vigas",
		"Montar as bancas da Feira do Retorno","Pescar e acolher Lume","Visitar Amélia, cortar e replantar uma árvore",
		"Descobrir a Câmara Azul","Visitar Ema e comparar o Remanso de dia e à noite","Consertar Clóvis",
		"Semear uma segunda safra para a nascente","Regar e restaurar o viveiro","Colher e restaurar a nascente e os ecos","Capturar um inseto no bosque",
		"Explorar os quartos de Iara e Nara","Voltar ao cais e pescar no verão","Firmar o pacto com Amélia",
		"Revisitar os marcos do vale e consultar o mapa"][day-1]

func _complete_ledger() -> bool:
	for day in range(1,21):
		var file := output.path_join("dia-%02d.json" % day)
		var checkpoint := output.path_join("manha-%02d.save" % (day+1))
		if not FileAccess.file_exists(file) or not FileAccess.file_exists(checkpoint):
			return false
		var record: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
		if not record is Dictionary or record.antes_da_cama.dia != day or record.manha_seguinte.dia != day+1 or record.save_sha256 != FileAccess.get_sha256(checkpoint):
			return false
	return true

func _state() -> Dictionary:
	var game := root.get_node("Game")
	var scene := active_driver.main
	return {"dia":game.day,"hora":game.time_text(),"estacao":game.season_name(),"clima":game.weather_kind(),
		"lugar":scene.world.region,"piso":scene.world.floor_index,"ouro":game.money,"inventario":game.inventory.duplicate(true),
		"capitulo":game.quest_index,"recibos":game.reward_receipts.keys(),"objetivo":scene.quest_hint(),
		"quadros":active_driver.frame_count,"entradas":active_driver.event_count}

func _save_json(name: String, value: Dictionary) -> bool:
	var file := FileAccess.open(output.path_join(name),FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(value,"\t")+"\n")
	return file.get_error() == OK

func _sleep(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	var before := _state()
	var day: int = game.day
	if not await _capture("antes_de_voltar") or not await super._sleep(driver):
		return false
	if game.day != day+1 or not game.last_save_result.success:
		return driver.fail("Dormir precisa produzir a manhã seguinte e o save nativo.")
	var checkpoint := output.path_join("manha-%02d.save" % game.day)
	if DirAccess.copy_absolute(ProjectSettings.globalize_path(game.save_override),checkpoint) != OK:
		return driver.fail("Falha ao arquivar o save produzido pela cama.")
	var after := _state()
	for name: String in wildlife_photos:
		if name.begins_with("dia-%02d-fauna-" % day):
			photos.append(name)
	var record := {"atividade":_assignment(day),"inicio":day_start,"antes_da_cama":before,"manha_seguinte":after,
		"percurso":driver.trace.slice(trace_start),"imagens":photos.duplicate(),"save_sha256":FileAccess.get_sha256(checkpoint)}
	if not _save_json("dia-%02d.json" % day,record):
		return false
	print("PLAY20 dia %d gravado às %s; %s" % [day,before.hora,before.lugar])
	trace_start = driver.trace.size()
	day_start = after
	photos.clear()
	return true

func _capture(label: String) -> bool:
	if DisplayServer.get_name() == "headless":
		return true
	if active_driver.main.started and not active_driver.main.ui.modal:
		active_driver.step()
	var file := "dia-%02d-%02d-%s.png" % [root.get_node("Game").day,photos.size()+1,label]
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var img := root.get_texture().get_image()
	if img == null or img.is_empty() or img.save_png(output.path_join(file)) != OK:
		return false
	photos.append(file)
	return true

func _day(driver: Driver, day: int) -> bool:
	var world: Node = driver.main.world
	match day:
		4: return await _store_cook_and_sell(driver)
		5: return await _shop(driver)
		6:
			if not await driver.travel("stone") or not await driver.cross_portal(_portal_named(world,"enter_mine")):
				return false
			for floor in range(1,4):
				if world.floor_index != floor or not await driver.cross_portal(_portal_named(world,"mine_descend")):
					return false
			return await _campaign_guardian(driver,4) and await _record_preview_chapter(driver,5) and await driver.cross_portal(_portal_named(world,"mine_ascend"))
		7: return await _fair(driver)
		8: return await _campaign_lume(driver)
		9:
			return await _visit(driver,AmeliaHome.EXTERIOR,AmeliaHome.AREA,[AmeliaHome.REST]) and await _plant_after_felling(driver)
		10: return await _campaign_blue_chamber(driver)
		11:
			if not await _visit(driver,EmaHome.EXTERIOR,EmaHome.AREA,[EmaHome.REST]):
				return false
			if not await driver.walk_to(Vector2(1225,705)) or not await _fish_from_pier(driver,Marsh.DECK):
				return false
			await driver.tap_key(KEY_I)
			if not await driver.activate_button("Coleções") or not await _capture("caderno_antes_do_anoitecer"):
				return false
			await driver.tap_key(KEY_ESCAPE)
			await driver.tap_key(KEY_I)
			if not await _wait_until(driver,1095) or not await _capture("remanso_ao_anoitecer"):
				return false
			return await _fish_from_pier(driver,Marsh.DECK)
		12: return await _campaign_repair_clovis(driver)
		13: return await _tend_offering_bed(driver,day)
		14: return await _tend_offering_bed(driver,day) and await _campaign_restore_waters(driver)
		15: return await _tend_offering_bed(driver,day) and await _campaign_restore_leaves(driver) and await _record_preview_chapter(driver,11) and await _campaign_restore_echoes(driver)
		16:
			if not await driver.travel("forest"):
				return false
			await driver.tap_key(KEY_7)
			for bug: Dictionary in world.bugs:
				if not root.get_node("Game").removed.has(bug.id):
					return await _catch_field_bug(driver,driver.main.bug_species(bug).category,"captura_na_rede")
			return driver.fail("Bosque sem insetos disponíveis neste percurso.")
		17: return await _visit(driver,SistersHome.EXTERIOR,SistersHome.AREA,[SistersHome.IARA_REST,SistersHome.NARA_REST])
		18:
			var site := ForestTrees.id_for("farm", TREE_BED)
			var planted: int = root.get_node("Game").woodland_trees.get(site,{}).get("planted",0)
			if planted == 0 and not "--rever-dia" in OS.get_cmdline_user_args():
				return driver.fail("O plantio do dia 9 desapareceu ao longo da partida.")
			if planted > 0:
				if ForestTrees.growth(planted,day) < 1.0 or not await driver.walk_to(WorldGrid.center(TREE_BED + Vector2i.DOWN)) or not await _capture("arvore_nove_dias"):
					return driver.fail("A árvore plantada no nono dia não chegou à maturidade.")
			return await driver.travel("lake") and await driver.walk_to(Lakeshore.DECK.end-Vector2(36,22)) and await _fish_from_pier(driver)
		19: return await driver.travel("stone") and await _campaign_pact(driver,true)
		20:
			for destination: String in ["lake","town","forest","grove","marsh","farm"]:
				if not await driver.travel(destination):
					return false
				await driver.tap_key(KEY_M)
				if driver.main.ui.screen_id != "vale_map" or not await _capture(destination+"_na_carta"):
					return false
				await driver.tap_key(KEY_ESCAPE)
			return true
	return false

func _tend_offering_bed(driver: Driver, day: int) -> bool:
	var game := root.get_node("Game")
	if not await driver.travel("farm"):
		return false
	for cell: Vector2i in OFFERING_BED:
		var center := TileGrid.center(cell)
		if not await driver.walk_to(center+Vector2(35,0)):
			return false
		driver.steer(Vector2.LEFT)
		await driver.advance(0.05)
		driver.release_all()
		if day == 15:
			if not game.plot_status(cell).ready:
				return driver.fail("A segunda safra ainda não está madura.")
			await driver.tap_key(KEY_E)
			await driver.advance(0.3)
			continue
		if day == 13:
			if not game.plot_status(cell).tilled:
				await driver.tap_key(KEY_1)
				await driver.mouse_click_world(center)
				await driver.advance(0.7)
			await driver.tap_key(KEY_2)
			await driver.mouse_click_world(center)
			await driver.advance(0.7)
		if not game.plot_status(cell).effective_watered:
			await driver.tap_key(KEY_3)
			await driver.mouse_click_world(center)
			await driver.advance(0.7)
		if not game.plot_status(cell).planted or not game.plot_status(cell).effective_watered:
			return driver.fail("A cova da oferenda precisa estar plantada e úmida.")
	if day == 15 and game.count("turnip") < 3:
		return driver.fail("A colheita precisa sustentar a oferenda.")
	return await _capture("safra_para_a_nascente")

func _visit(driver: Driver, outside: String, room: String, points: Array) -> bool:
	var world: Node = driver.main.world
	if not await driver.travel(outside) or not await driver.cross_portal(_portal_named(world,"enter_"+room)):
		return false
	for point: Vector2 in points:
		if not await driver.walk_to(point) or not await _capture(room):
			return false
	return await driver.cross_portal(_portal_named(world,"exit_"+room))

func _fish_from_pier(driver: Driver, deck: Rect2 = Lakeshore.DECK) -> bool:
	if not await super._fish_from_pier(driver,deck):
		return false
	await driver.advance(0.49)
	var fish: Texture2D = driver.main._landed_fish
	if fish == null or not await _capture("peixe_recolhido"):
		return driver.fail("O peixe recolhido precisa ser reconhecível junto à personagem.")
	if root.get_node("Game").day != 18:
		return true
	await driver.tap_key(KEY_I)
	if not await driver.activate_button("Coleções"):
		return false
	var illustrated := false
	for icon: TextureRect in driver.main.ui.panel.find_children("*","TextureRect",true,false):
		if icon.texture == fish:
			illustrated = true
	if not illustrated or driver.main.ui.toast_label.is_visible_in_tree() or not await _capture("caderno_de_peixes"):
		return driver.fail("O caderno não mostrou a espécie recolhida.")
	if not await driver.activate_button("Voltar à mochila"):
		return false
	await driver.tap_key(KEY_I)
	return not driver.main.ui.modal

func _equip_in_first_slot(driver: Driver, item: String) -> bool:
	var game := root.get_node("Game")
	var index: int = game.inventory_positions().find(item)
	if index < 0:
		return driver.fail("Item ausente da mochila: "+item)
	if index != 0:
		await driver.tap_key(KEY_I)
		if not await _activate_inventory_position(driver,index) or not await _activate_inventory_position(driver,0):
			return false
		await driver.tap_key(KEY_I)
	await driver.tap_key(KEY_1)
	return game.shortcut_ids()[0] == item

func _plant_after_felling(driver: Driver) -> bool:
	var game := root.get_node("Game")
	var scene := driver.main
	var world: Node = scene.world
	if not await _wait_until(driver,550) or not await driver.cross_portal(_portal_named(world,"enter_bento_workshop")):
		return false
	if not await _speak_to_resident(driver,"bento"):
		return false
	var shop := "Ver a ferraria" if _has_enabled_dialogue_button(scene.ui.panel,"Ver a ferraria") else "Ver mercadorias e serviços"
	if not await driver.activate_button(shop) or not await driver.activate_button("1 × Machado de lenhador") or not await driver.activate_button("Até logo"):
		return false
	if not await driver.cross_portal(_portal_named(world,"exit_bento_workshop")) or not await driver.travel("farm") or not await _equip_in_first_slot(driver,ForestTrees.Axe):
		return false
	var tree: Dictionary = world.woodland_sites.values().front()
	var foot: Vector2 = tree.pos
	var cell := WorldGrid.cell_at(foot)
	var approach := Vector2.INF
	for step: Vector2i in WorldGrid.CELL_STEPS:
		var candidate := WorldGrid.center(cell + step)
		if world.walkable(candidate) and not world.woodland_tree_at(cell,candidate).is_empty():
			approach = candidate
			break
	if not approach.is_finite() or not await driver.walk_to(approach):
		return driver.fail("Não foi possível chegar ao pé da árvore.")
	for hit in range(ForestTrees.HIT_POINTS):
		await driver.mouse_click_world(foot)
		await driver.advance(0.50)
	if not await _capture("copa_em_queda"):
		return false
	await driver.advance(1.0)
	var pile: Dictionary = {}
	for reward: Dictionary in game.visible_ground_rewards():
		if reward.items.has(ForestTrees.Seed):
			pile = reward
			break
	if pile.is_empty() or not await driver.walk_to(pile.position) or not await _equip_in_first_slot(driver,ForestTrees.Seed):
		return driver.fail("A madeira e a bolota da queda não chegaram à mochila.")
	if not world.can_plant_woodland(TREE_BED) or not await driver.walk_to(WorldGrid.center(TREE_BED + Vector2i.DOWN)):
		return driver.fail("Não foi possível plantar em terra livre junto ao canteiro.")
	await driver.mouse_click_world(WorldGrid.center(TREE_BED))
	await driver.advance(0.5)
	var site := ForestTrees.id_for("farm",TREE_BED)
	if game.woodland_trees.get(site,{}).get("planted") != game.day:
		return driver.fail("A bolota não iniciou o crescimento no dia do plantio.")
	return await _capture("muda_de_bolota") and await _equip_in_first_slot(driver,"hoe")

func _wait_until(driver: Driver, minutes: int) -> bool:
	var game := root.get_node("Game")
	var day: int = game.day
	while game.minutes < minutes:
		var before: float = game.minutes
		await driver.advance(4.0)
		if game.day != day or game.minutes <= before:
			return driver.fail("O relógio deixou de avançar durante a espera no cenário.")
	return true

func _shop(driver: Driver) -> bool:
	var world: Node = driver.main.world
	var game := root.get_node("Game")
	var previous: int = game.count("seed")
	if not await driver.travel("town") or not await _wait_until(driver,555) or not await driver.cross_portal(_portal_named(world,"enter_"+NiloShop.AREA)):
		return false
	await driver.advance(3.0)
	if not await _speak_to_resident(driver,"nilo") or not await driver.activate_button("Ver mercadorias e serviços"):
		return false
	return await _capture("sementes_no_balcao") and await driver.activate_button("4 × Semente de nabo") and await driver.activate_button("Confirmar compra") and game.count("seed") == previous+4 and await driver.activate_button("Até logo") and await driver.cross_portal(_portal_named(world,"exit_"+NiloShop.AREA))

func _fair(driver: Driver) -> bool:
	var game := root.get_node("Game")
	if not await driver.travel("town") or not await _wait_until(driver,575):
		return false
	for goods: Dictionary in ReturnFair.GOODS:
		if not await driver.walk_to(ReturnFair.BOARD):
			return false
		await driver.tap_key(KEY_E)
		if not await driver.activate_button("Levar cesta de "+str(goods.name).to_lower()) or not await driver.walk_to(Vector2(goods.at)-Vector2(0,36)):
			return false
		if not await _capture("carregando_"+str(goods.name).to_lower()):
			return false
		if not await driver.walk_to(goods.at):
			return false
		await driver.tap_key(KEY_E)
		await driver.advance(0.05)
		if "preparar terra" in driver.main.ui.hint_label.text:
			return driver.fail("Um solo de fazenda foi sugerido na praça.")
	if not ReturnFair.completed(game) or not await driver.walk_to(Vector2(857,749)) or not await _capture("feira_montada"):
		return false
	for resident: String in ["celia", "bento"]:
		var subject:String=preload("res://scripts/festivals/roles/traditions.gd").PEOPLE[ReturnFair.ID][resident].done
		if not await _speak_to_resident(driver, resident) or not _check(_panel_contains(driver.main, subject), "Conversa de feira com " + resident):
			return false
		if not await _capture("conversa_na_feira_" + resident):
			return false
		await driver.tap_key(KEY_ESCAPE)
	return true

