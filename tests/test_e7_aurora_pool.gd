extends "res://tests/test_e3_exteriors.gd"

const Plates := preload("res://scripts/fish_illustrations.gd")
const Archive := "res://docs/evidence/e7_comparativo_20_dias/lunavale/partida-validada.zip"
const Morning := "ebea8342273bdbf4f88b9a094ad5cdf23e1d753fcbe80539dfa4bbec0bfc2c37"
# Independent expectations. Day 1 is spring; 4 is rainy; 29 is autumn.
const Passes := {
	"lake": {"lambari_cobre": [1, 720], "carpa_espelho": [1, 720], "lanterna_lunar": [1, 1200],
		"acara_vidro": [1, 720], "pirapitinga_ipe": [1, 720], "traira_sereno": [1, 1200]},
	"marsh": {"bagre_barro": [1, 720], "cascudo_junco": [1, 720], "enguia_fita": [1, 1200],
		"douradinho_chuva": [4, 720], "folha_brejo": [1, 720], "piaba_ambar": [29, 1200]},
	"aurora_pool": {"bagre_calcita": [19, 720], "cascudo_mica": [19, 720],
		"mussum_obsidiana": [19, 1200], "tetra_opala": [19, 720]},
}

var campaign: Node
var state: Node
var controls: Driver
var casts := 0
var verified := 0

func _start() -> void:
	var profile := OS.get_environment("LUNAVALE_AURORA_POOL_PROFILE").replace("\\", "/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\", "/").simplify_path().begins_with(profile + "/"):
		push_error("Use dados isolados para a pesca da Aurora.")
		quit(2)
		return
	capture_dir = OS.get_environment("LUNAVALE_AURORA_POOL_OUTPUT") if DisplayServer.get_name() != "headless" else ""
	campaign = load("res://scenes/release.tscn").instantiate()
	campaign.save_directory = "user://poco_aurora"
	var save: String = campaign.save_directory.path_join("state.json")
	var zip := ZIPReader.new()
	if FileAccess.file_exists(save) or zip.open(Archive) != OK or DirAccess.make_dir_recursive_absolute(campaign.save_directory) != OK:
		campaign.free()
		quit(2)
		return
	var file := FileAccess.open(save, FileAccess.WRITE)
	file.store_buffer(zip.read_file("manha-19.save"))
	file.close()
	zip.close()
	if FileAccess.get_sha256(save) != Morning:
		push_error("A manhã de origem diverge do arquivo histórico.")
		campaign.free()
		quit(2)
		return
	root.add_child(campaign)
	campaign.set_process(false)
	state = root.get_node("Game")
	controls = Driver.new(campaign)
	var ready := await controls.activate_button("Continuar")
	if ready:
		ready = _verify(state.day == 19 and campaign.world.region == "farm" and state.collection.get("fish_bagre_barro", 0) == 2, "Continuação da manhã 19 com as descobertas antigas.")
	if ready:
		ready = await _route_to_pool()
	if ready:
		ready = await _cave()
	if ready:
		for area: String in ["lake", "marsh"]:
			var bank := Vector2(1256, 668) if area == "lake" else Vector2(1225, 705)
			campaign.set_region(area, bank, false)
			await controls.advance(0.45)
			for name: String in Passes[area]:
				var date: Array = Passes[area][name]
				state.day = date[0]
				state.minutes = date[1]
				ready = await _catch("fish_" + name, bank + Vector2.RIGHT * 64)
				if not ready:
					break
			if not ready:
				break
	if ready:
		state.day = 19
		await _field_guide()
		await _continue_and_compare()
		_other_floors()
	if not ready:
		failures.append("A matriz de pescaria não chegou ao final.")
		print("PARADA região=%s piso=%d posição=%s tela=%s hp=%s destino=%s" % [campaign.world.region, campaign.world.floor_index, campaign.hero, campaign.ui.screen_id, state.hp, campaign.world.aurora_pool.get("bank", Vector2.INF)])
	controls.release_all()
	failures.append_array(controls.failures)
	print("PESCA lances_concluídos=%d entradas=%d quadros=%d" % [casts, controls.event_count, controls.frame_count])
	var teardown := await Shutdown.shutdown(self, campaign)
	for failure: String in failures:
		push_error(failure)
	print("%s: %d verificações; %d falhas." % ["PASS" if failures.is_empty() else "FAIL", verified, failures.size()])
	quit(0 if failures.is_empty() and teardown.released else 1)

func _verify(ok: bool, message: String) -> bool:
	verified += 1
	return _check(ok, message)

func _route_to_pool() -> bool:
	var world: Node = campaign.world
	if not await controls.travel("stone") or not await controls.cross_portal(_portal_named(world, "enter_mine")):
		return false
	for floor_index in [1, 2]:
		if not _verify(world.region == "mine" and world.floor_index == floor_index and world.aurora_pool.is_empty(), "Entrada regular e piso %d sem poço." % floor_index):
			return false
		await controls.advance(0.4)
		if not await controls.cross_portal(_portal_named(world, "mine_descend")):
			return false
	if not _verify(world.floor_index == 3 and world.fishing_habitat() == "aurora_pool", "A escada do piso 2 chega ao habitat no piso 3."):
		return false
	await controls.advance(0.4)
	# Treat both stairs as destinations, not shortcuts to the bank.
	controls._prepare_nav()
	for portal: Dictionary in world.portals:
		var trigger: Rect2 = portal.trigger.grow(4)
		var first := Vector2i((trigger.position / Driver.GRID).floor())
		var last := Vector2i((trigger.end / Driver.GRID).ceil())
		for x in range(first.x, last.x + 1):
			for y in range(first.y, last.y + 1):
				var cell := Vector2i(x, y)
				if controls.nav.is_in_boundsv(cell) and trigger.has_point(Vector2(cell) * Driver.GRID):
					controls.nav.set_point_solid(cell)
	if not await controls.walk_to(world.aurora_pool.bank):
		return false
	print("PERCURSO fazenda→Pedra Clara→mina 1→2→3→margem posição=%s hp=%s" % [campaign.hero, state.hp])
	return _verify(campaign.hero.distance_to(world.aurora_pool.bank) < 8 and state.hp > 0, "Chegada à margem em terra a pé.")

func _cave() -> bool:
	var world: Node = campaign.world
	var pool: Dictionary = world.aurora_pool
	var bank: Vector2 = pool.bank
	var water: Vector2 = pool.water
	var heading: Vector2 = pool.heading
	_verify(world.walkable(bank) and world.water_at(water) and not world.walkable(water), "Colisão distingue água e margem.")
	_verify(world.underground_cast_target(bank, heading).is_finite() and not world.underground_cast_target(bank, -heading).is_finite(), "Direção e obstrução no poço.")
	if not await _secure_bank():
		return false
	await controls.advance(1.25)
	controls.steer(heading)
	controls.step()
	controls.release_all()
	await controls.tap_key(KEY_6)
	controls.step()
	var cast_cue: String = campaign.gameplay_prompt("use_tool") + "  •  Lançar a linha no poço"
	if not _verify(campaign.ui.hint_label.text == cast_cue, "Vara voltada para a água mostra o comando de lançar mesmo junto à escada."):
		return false
	await _capture("01-margem")
	await controls.tap_key(KEY_5)
	controls.step()
	var stairs_cue: String = campaign.ui.hint_label.text
	_verify("escada" in stairs_cue and "superfície" in stairs_cue, "Trocar para a espada restaura a indicação da escada.")
	await controls.tap_key(KEY_6)
	controls.step()
	print("MARGEM HUD vara=%s | espada=%s | vara=%s" % [cast_cue, stairs_cue, campaign.ui.hint_label.text])
	_verify(campaign.ui.hint_label.text == cast_cue, "Voltar à vara restaura a indicação da pesca.")
	var before: Dictionary = state.collection.duplicate(true)
	var receipts: int = state.reward_receipts.size()
	await controls.mouse_click_world(water)
	if not _verify(campaign.fishing != null, "O arremesso inicial alcançou a água."):
		return false
	await controls.advance(0.6)
	await controls.tap_key(KEY_SPACE)
	if not _verify(campaign.fishing == null and state.collection == before and state.reward_receipts.size() == receipts, "Recolher cedo não conta uma descoberta."):
		return false
	await controls.advance(0.55)
	if not await _catch("", water):
		return false
	for name: String in Passes.aurora_pool:
		state.minutes = Passes.aurora_pool[name][1]
		var weights := {}
		for species: Dictionary in campaign.eligible_species(true):
			weights[species.id] = 1 + int(weights.get(species.id, 0))
		var expected := {"fish_bagre_calcita": 3, "fish_tetra_opala": 1}
		expected["fish_cascudo_mica" if state.minutes < 1080 else "fish_mussum_obsidiana"] = 2
		_verify(weights == expected, "Distribuição por horário e raridade do poço: " + str(weights))
		if not await _catch("fish_" + name, water):
			return false
	return await _continue_and_compare()

func _secure_bank() -> bool:
	await controls.tap_key(KEY_5)
	var departed: int = campaign.enemies.size()
	for pass_index in range(75):
		var nearest := {}
		var distance := 200.0
		for foe: Dictionary in campaign.enemies:
			var gap: float = campaign.hero.distance_to(foe.pos)
			if gap < distance:
				nearest = foe
				distance = gap
		if nearest.is_empty():
			break
		if distance < 42.0 and not campaign.sword_active and campaign.attack_timer <= 0:
			await controls.mouse_click_world(nearest.pos)
		await controls.advance(0.14)
		if campaign.world.region != "mine" or campaign.ui.modal:
			return _verify(false, "O jogador manteve a margem durante a defesa.")
	print("MARGEM inimigos eliminados com a espada=%d hp=%s" % [departed - campaign.enemies.size(), state.hp])
	return true

func _catch(expected: String, water: Vector2) -> bool:
	await controls.tap_key(KEY_6)
	var eligible: Array = campaign.eligible_species(true)
	if not expected.is_empty():
		var probe := RandomNumberGenerator.new()
		var found := false
		for attempt in range(512):
			var candidate := 910001 + casts * 512 + attempt
			probe.seed = candidate
			if not eligible.is_empty() and eligible[probe.randi_range(0, eligible.size() - 1)].id == expected:
				state.rng.seed = candidate
				found = true
				break
		if not _verify(found, "Elegibilidade de " + expected):
			return false
	var previous_count: int = state.count("fish")
	var before: Dictionary = state.collection.duplicate(true)
	await controls.mouse_click_world(water)
	if not _verify(campaign.fishing != null, "Lançar a vara pela entrada normal para " + expected):
		return false
	var actual: String = campaign.fishing_species.id
	var token: String = campaign.fishing_session_id
	var receipt := "fishing:" + token
	var session: ValeFishingSession = campaign.fishing
	_verify((expected.is_empty() or actual == expected) and campaign.world.water_at(campaign.bobber), "Seleção e boia sobre a água: " + actual)
	for tick in range(1080):
		if campaign.fishing == null or session.state == "bite":
			break
		controls.step()
		if tick % 120 == 0:
			await process_frame
	if not _verify(session.state == "bite" and session.bobber_depth == 1.0 and not state.reward_receipts.has(receipt), "Boia submersa antes da fisgada: " + actual):
		return false
	if casts == 0:
		_verify("Recolha agora" in campaign.ui.hint_label.text and not "Lançar" in campaign.ui.hint_label.text, "A fisgada tem prioridade durante a mordida.")
		await _capture("02-boia")
	await controls.tap_key(KEY_SPACE)
	controls.step()
	var illustrations := Plates.portrait(actual)
	_verify(campaign._landed_fish == illustrations and illustrations != null, "Retirada ilustrada: " + actual)
	_verify(campaign.fishing == null and state.count("fish") == previous_count + 2 and state.reward_receipts.has(receipt)
		and int(state.collection.get(actual,0)) == 1 + int(before.get(actual,0)), "Mochila, caderno e recibo: " + actual)
	campaign.finish_fishing(session, true, "caught")
	_verify(state.fishing_result(actual, token).reason_code == "already_applied" and state.count("fish") == previous_count + 2
		and int(state.collection[actual]) == 1 + int(before.get(actual,0)), "Repetir sinal e recibo não duplica " + actual)
	if actual == "fish_tetra_opala":
		_verify("Lançar a linha no poço" in campaign.ui.hint_label.text, "A retirada devolve a pista de pesca na margem.")
		await _capture("03-retirada-tetra")
	print("FISGADA %s habitat=%s dia=%d hora=%d chuva=%s mochila=%d→%d caderno=%s→%s" % [
		actual, campaign.world.fishing_habitat(), state.day, int(state.minutes / 60), state.is_raining(),
		previous_count, state.count("fish"), before.get(actual,0), state.collection.get(actual,0)])
	casts += 1
	await controls.advance(0.7)
	return true

func _continue_and_compare() -> bool:
	var book: Dictionary = state.collection.duplicate(true)
	var fish: int = state.count("fish")
	var receipts: Dictionary = state.reward_receipts.duplicate(true)
	var area: String = campaign.world.region
	var floor_index: int = campaign.world.floor_index
	await controls.tap_key(KEY_ESCAPE)
	if not await controls.activate_button("Menu principal") or not await controls.activate_button("Continuar"):
		return false
	await controls.advance(0.45)
	var counts_match: bool = book.size() == state.collection.size()
	for id: String in book:
		counts_match = counts_match and int(state.collection.get(id, -1)) == int(book[id])
	print("CONTINUAR região=%s piso=%d mochila=%d caderno=%s recibos=%s" % [campaign.world.region, campaign.world.floor_index, state.count("fish"), counts_match, state.reward_receipts == receipts])
	return _verify(counts_match and state.count("fish") == fish and state.reward_receipts == receipts
		and campaign.world.region == area and (area != "mine" or campaign.world.floor_index == floor_index),
		"Continuar restaura exatamente coleção, itens, recibos e região de " + area)

func _field_guide() -> void:
	await controls.tap_key(KEY_I)
	if not await controls.activate_button("Coleções"):
		return
	var counts := {}
	for species: Dictionary in MarketContent.SPECIES:
		if species.category != "fish":
			continue
		counts[species.region] = 1 + int(counts.get(species.region,0))
		var icon := campaign.ui.panel.find_child(str(species.id), true, false) as TextureRect
		_verify(Passes[species.region].has(str(species.id).trim_prefix("fish_")) and icon != null and icon.texture == Plates.portrait(species.id)
			and _panel_contains(campaign,species.name), "Espécie ilustrada e identificada no caderno: " + str(species.id))
	_verify(counts == {"lake":6, "marsh":6, "aurora_pool":4}, "Catálogo distribuído em 6 + 6 + 4.")
	_verify(_panel_contains(campaign, "Poço da Aurora · piso 3") and _panel_contains(campaign, "Iara acompanha") and _panel_contains(campaign,"Outono"), "Orientações de local, estação e moradora no caderno.")
	var tetra := campaign.ui.panel.find_child("fish_tetra_opala", true, false) as Control
	if tetra != null:
		var scroll: ScrollContainer = campaign.ui.body.get_parent()
		scroll.ensure_control_visible(tetra)
		await _capture("04-caderno")
	await controls.activate_button("Voltar à mochila")
	await controls.tap_key(KEY_I)

func _other_floors() -> void:
	var world: Node = campaign.world
	for floor_index in range(1, 13):
		if floor_index != 3:
			campaign.set_region("mine", Vector2.ZERO, false, floor_index, false)
			_verify(world.aurora_pool.is_empty() and world.fishing_habitat().is_empty() and campaign.eligible_species(true).is_empty() and not campaign.fishing_target().is_finite(),
				"O piso %d da Aurora continua seco." % floor_index)
	campaign.set_region("stone", Vector2(1184, 312), false)
	state.quest_index = MarketContent.QUESTS.size()
	state.set_flag("home")
	if not _verify(state.prepare_abyss_expedition().get("valid", false), "Preparação do Abismo para teste de isolamento."):
		return
	for floor_index in range(1, 25):
		campaign.set_region("mine", Vector2.ZERO, false, floor_index, true)
		_verify(world.is_abyss_expedition() and world.aurora_pool.is_empty() and world.fishing_habitat().is_empty() and campaign.eligible_species(true).is_empty(),
			"O Abismo conserva seu próprio terreno no piso %d." % floor_index)

