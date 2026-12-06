extends "res://tests/test_e2_opening_story.gd"

const Driver := preload("res://tests/real_input_driver.gd")
const CeliaTurn := preload("res://tests/celia_turn_presentation.gd")
const TileGrid := preload("res://scripts/world_grid.gd")
const Lakeshore := preload("res://scripts/e3_lake_sereno.gd")
const Woods := preload("res://scripts/e3_whispering_woods.gd")
const Marsh := preload("res://scripts/e3_marsh.gd")
const Quarry := preload("res://scripts/e3_pedra_clara.gd")
const Farmstead := preload("res://scripts/e3_farmstead.gd")
const FarmSupplies := preload("res://scripts/farm_supplies.gd")
const FarmHen := preload("res://scripts/farm_hen.gd")
const HomeDecor := preload("res://scripts/e4_home_decor.gd")
const HomePlan := preload("res://scripts/interior_catalog.gd")
const MarketOffers := preload("res://scripts/market_offers.gd")
const MarketRecipes := preload("res://scripts/recipe_catalog.gd")
const MarketContent := preload("res://scripts/content.gd")
const FarmCrops := preload("res://scripts/crop_catalog.gd")
const TownSquare := preload("res://scripts/e3_town_square.gd")
const ReturnFair := preload("res://scripts/e3_return_fair.gd")
const SeasonalFestivals := preload("res://scripts/e3_seasonal_festivals.gd")
const AbyssLayout := preload("res://scripts/generation/dungeon_generator_v3.gd")
const AbyssVisuals := preload("res://scripts/abyss_visuals.gd")
const RouteLandmarks := preload("res://scripts/vertical_slice_landmarks.gd")
const IaraShop := preload("res://scripts/e3_iara_shop.gd")
const IaraFishing := preload("res://scripts/e3_iara_fishing.gd")
const DialoguePortrait := preload("res://scripts/dialogue_portrait.gd")
const SistersHome := preload("res://scripts/e3_lake_sisters_home.gd")
const NiloShop := preload("res://scripts/e3_nilo_shop.gd")
const FloraShop := preload("res://scripts/e3_flora_conservatory.gd")
const OtavioStation := preload("res://scripts/e3_otavio_station.gd")
const RonyEscort := preload("res://scripts/e3_rony_escort.gd")
const RonyShelter := preload("res://scripts/e3_rony_shelter.gd")
const EmaHome := preload("res://scripts/e3_ema_home.gd")
const Lume := preload("res://scripts/e3_lume.gd")
const TidalCottage := preload("res://scripts/e3_tidal_cottage.gd")
const DoraKitchen := preload("res://scripts/e3_dora_kitchen.gd")
const MaraWorkshop := preload("res://scripts/e3_mara_workshop.gd")
const AmeliaArchive := preload("res://scripts/e3_amelia_archive.gd")
const FieldExhibits := preload("res://scripts/e4_field_exhibits.gd")
const AmeliaHome := preload("res://scripts/e3_amelia_home.gd")
const LiaFieldRoom := preload("res://scripts/e3_lia_field_room.gd")
const BoatWorkshop := preload("res://scripts/e3_lake_boat_workshop.gd")
const Tavern := preload("res://scripts/e3_lake_tavern.gd")
const SoraObservatory := preload("res://scripts/e3_sora_observatory.gd")
const DaviWorkshop := preload("res://scripts/e3_davi_workshop.gd")
const JoanaPost := preload("res://scripts/e3_joana_post.gd")
const RuiDepot := preload("res://scripts/e3_rui_depot.gd")
const BoardingHouse := preload("res://scripts/e3_quarry_boarding_house.gd")
const InesHome := preload("res://scripts/e3_ines_home.gd")
const Apiary := preload("res://scripts/e3_verdelume_apiary.gd")
const AUTHORED_GAITS := ["amelia", "baltazar", "caio", "davi", "dora", "ema", "flora", "gaspar", "iara", "ines", "joana", "lia", "mara", "nara", "nilo", "otavio", "rui", "sol", "sora", "teo"]
const School := preload("res://scripts/e3_community_school.gd")
const SolShelter := preload("res://scripts/e3_sol_shelter.gd")
const PostOffice := preload("res://scripts/e3_lunavale_post.gd")
const Waters := preload("res://scripts/e4_water_shrine.gd")
const Echoes := preload("res://scripts/e4_echo_shrine.gd")
const Leaves := preload("res://scripts/e4_leaves_shrine.gd")
const ClovisCoreGuide := preload("res://scripts/e3_clovis_core_guide.gd")
const ClovisWorkshop := preload("res://scripts/e3_clovis_workshop.gd")
const BlueChamber := preload("res://scripts/aurora_blue_chamber.gd")
const AuroraCore := preload("res://scripts/aurora_core.gd")
const AuroraArena := preload("res://scripts/aurora_guardian_arena.gd")
const AuroraSlime := preload("res://scripts/vertical_slice_slime.gd")
const AuroraFoe := preload("res://scripts/aurora_foe_attack.gd")
const AuroraHazard := preload("res://scripts/aurora_hazard.gd")
const FieldActions := preload("res://scripts/action_definitions.gd")
const NET_VIEWS := {"right": Vector2.RIGHT, "left": Vector2.LEFT, "down": Vector2.DOWN, "up": Vector2.UP}
const Story := preload("res://scripts/vertical_slice_story.gd")
const CELIA_CIRCUIT := [Vector2(686, 758), Vector2(724, 758), Vector2(751, 785), Vector2(751, 823),
	Vector2(724, 850), Vector2(686, 850), Vector2(659, 823), Vector2(659, 785), Vector2(686, 758)]
const CELIA_CIRCUIT_VIEWS := ["right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right"]

var failures: Array[String] = []
var capture_dir := OS.get_environment("LUNAVALE_E3_PHOTOS")

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E3_TEST_APPDATA").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or FileAccess.file_exists(_expansion_test_save()):
		push_error("Use dados temporários vazios para o teste dos exteriores.")
		quit(1)
		return
	if "--e3-preview" not in OS.get_cmdline_user_args():
		push_error("O teste precisa de --e3-preview.")
		quit(1)
		return
	_open_preview()
	var scene := root.get_node_or_null("Lunavale")
	if scene == null:
		push_error("A prévia de teste não abriu.")
		quit(1)
		return
	scene.set_process(false)
	var driver := _route_driver(scene) as Driver
	var args := OS.get_cmdline_user_args()
	var name := "Verdelume"
	var walk := _walk_verdelume
	if "--independent-gear" in args:
		name = "Melhorias da ferraria e atalhos vazios"
		walk = _walk_independent_gear
	elif "--skill-effects" in args:
		name = "Progressão e efeitos das cinco habilidades"
		walk = _walk_skill_effects
	elif "--open-farm-soil" in args:
		name = "Cultivo fora dos canteiros fixos"
		walk = _walk_open_farm_soil
	elif "--farm-supplies" in args:
		name = "Composto e aspersores na fazenda"
		walk = _walk_farm_supplies
	elif "--orchard" in args:
		name = "Colheita sazonal no pomar"
		walk = _walk_orchard
	elif "--crop-calendar" in args:
		name = "Calendário das seis culturas"
		walk = _walk_crop_calendar
	elif "--farm-hen" in args:
		name = "Galinheiro e árvores da fazenda"
		walk = _walk_farm_hen
	elif "--fishing-conditions" in args:
		name = "Pesca por local, horário e chuva"
		walk = _walk_fishing_conditions
	elif "--insect-shifts" in args:
		name = "Espécies de insetos entre dia e noite"
		walk = _walk_insect_shifts
	elif "--insect-escape" in args:
		name = "Reação dos insetos e contato da rede"
		walk = _walk_insect_escape
	elif "--field-exhibits" in args:
		name = "Coleções no Arquivo de Amélia"
		walk = _walk_field_exhibits
	elif "--e4-market-craft" in args:
		name = "Fundição, marcenaria e cozinha"
		walk = _walk_e4_market_craft
	elif "--home-decor" in args:
		name = "Reformas e decoração das duas casas"
		walk = _walk_home_decor
	elif "--campaign-sequence" in args:
		name = "Campanha E3 em ordem alternativa" if "--campaign-continuity" in args else "Campanha E3 a partir de Nova história"
		walk = _walk_campaign_sequence
	elif "--festival-calendar" in args:
		name = "Calendário dos quatro festivais"
		walk = _walk_festival_calendar
	elif "--return-fair" in args:
		name = "Feira do Retorno na praça"
		walk = _walk_return_fair
	elif "--light-night" in args:
		name = "Noite das Luzes no Lago Sereno"
		walk = _walk_festival_lights
	elif "--marsh-vigil" in args:
		name = "Vigília na passarela do Brejo"
		walk = _walk_festival_vigil
	elif "--root-celebration" in args:
		name = "Celebração das Raízes na praça"
		walk = _walk_festival_roots
	elif "--abyss-expedition" in args:
		name = "Abismo das Memórias, pisos iniciais e nova expedição"
		walk = _walk_abyss_expedition
	elif "--abyss-end" in args:
		name = "Marco e retorno do piso 24 do Abismo"
		walk = _walk_abyss_end
	elif "--abyss-complete-descent" in args:
		name = "Descida completa pelos 24 pisos do Abismo"
		walk = _walk_abyss_complete_descent
	elif "--resident-simulation" in args:
		name = "Simulação e recarga dos moradores da E3"
		walk = _walk_resident_simulation
	elif "--resident-market" in args:
		name = "Agenda de feira dos moradores da E3"
		walk = _walk_resident_market
	elif "--resident-post-route" in args:
		name = "Rota semanal de Baltazar entre Lunavale e Lago Sereno"
		walk = _walk_resident_post_route
	elif "--resident-survey-route" in args:
		name = "Rota semanal de Sol entre Bosque, Lunavale e Lago Sereno"
		walk = _walk_resident_survey_route
	elif "--resident-downtime" in args:
		name = "Casa, trabalho, pausa e lazer dos 24 moradores"
		walk = _walk_resident_downtime
	elif "--request-guards" in args:
		name = "Aceite, presença e recibos dos doze pedidos de materiais"
		walk = _walk_request_guards
	elif "--resident-context-audit" in args:
		name = "Assuntos e lembranças dos 24 moradores"
		walk = _walk_resident_context_audit
	elif "--resident-personal" in args:
		name = "Aniversário, presente e lembrança no diálogo de Nilo"
		walk = _walk_resident_personal
	elif "--resident-dialogue" in args:
		name = "Conversas de Célia e Bento na praça e na chuva"
		walk = _walk_resident_dialogue
	elif "--resident-farm" in args:
		name = "Rotinas de quem vive longe enquanto o jogador fica na fazenda"
		walk = _walk_resident_farm
	elif "--iara-rain-meeting" in args:
		name = "Encontro com Iara na banca durante a chuva"
		walk = _walk_iara_rain_meeting
	elif "--interior-audit" in args:
		name = "Auditoria dos interiores da E3"
		walk = _walk_interior_audit
	elif "--lake" in args:
		name = "Lago Sereno"
		walk = _walk_lakeshore
	elif "--forest" in args:
		name = "Bosque dos Sussurros"
		walk = _walk_woods
	elif "--ema-home" in args:
		name = "Casa de Ema"
		walk = _walk_ema_home
	elif "--lume" in args or "--lume-cache-solo" in args:
		name = "Lume e o musgo do Brejo"
		walk = _walk_lume
	elif "--marsh" in args or "--ema" in args:
		name = "Casa das Marés" if "--ema" in args else "Brejo Manso"
		walk = _walk_marsh
	elif "--rony-escort" in args:
		name = "Com Rony até a Aurora"
		walk = _walk_rony_escort
	elif "--aurora-ordinary-foes" in args:
		name = "Rasante do morcego e golpe do autômato na Aurora"
		walk = _walk_aurora_ordinary_foes
	elif "--aurora-deep-slime" in args:
		name = "Lodo com salto telegrafado no piso 5 da Aurora"
		walk = _walk_aurora_deep_slime
	elif "--aurora-hazards" in args:
		name = "Perigos das três faixas da Aurora"
		walk = _walk_aurora_hazards
	elif "--aurora-ore" in args:
		name = "Minérios e reparo da Aurora"
		walk = _walk_aurora_ore
	elif "--aurora-guardian-battles" in args:
		name = "Três guardiões da Aurora com padrões próprios"
		walk = _walk_aurora_guardian_battles
	elif "--aurora-arenas" in args:
		name = "Arenas dos guardiões da Aurora"
		walk = _walk_aurora_arenas
	elif "--final-campaign" in args:
		name = "Do mutirão ao reencontro com Célia"
		walk = _walk_final_campaign
	elif "--lineage-pact" in args:
		name = "O pacto voluntário de Clóvis e Amélia"
		walk = _walk_lineage_pact
	elif "--echo-shrine" in args:
		name = "As leituras e o arquivo do Santuário dos Ecos sem áudio"
		walk = _walk_echo_shrine
	elif "--water-shrine" in args:
		name = "O retorno do Santuário das Águas"
		walk = _walk_water_shrine
	elif "--leaves-shrine" in args:
		name = "Água e luz no Santuário das Folhas"
		walk = _walk_leaf_shrine
	elif "--clovis-core-guide" in args:
		name = "Leitura dos condutos com Clóvis"
		walk = _walk_clovis_core_guide
	elif "--aurora-core" in args:
		name = "Núcleo Azul e reconexão da Raiz-Mãe"
		walk = _walk_aurora_core
	elif "--aurora-progression" in args:
		name = "Descida e elevador da Aurora"
		walk = _walk_aurora_progression
	elif "--aurora-returns" in args:
		name = "Escadarias de retorno nos doze pisos da Aurora"
		walk = _walk_aurora_returns
	elif "--stone" in args:
		name = "Pedra Clara"
		walk = _walk_quarry
	elif "--farm" in args:
		name = "Fazenda do Recomeço"
		walk = _walk_farm
	elif "--well-repair" in args:
		name = "Balde de volta ao poço"
		walk = _walk_well_repair
	elif "--town" in args:
		name = "Praça de Lunavale"
		walk = _walk_town
	elif "--shop" in args:
		name = "Banca de Iara"
		walk = _walk_iara_shop
	elif "--iara-dinner" in args:
		name = "Jantar depois da espera"
		walk = _walk_iara_dinner
	elif "--iara-pier" in args:
		name = "Pescaria de Iara no píer"
		walk = _walk_iara_pier
	elif "--sisters-home" in args:
		name = "Casa de Iara e Nara"
		walk = _walk_sisters_home
	elif "--nilo" in args:
		name = "Loja de sementes de Nilo"
		walk = _walk_seed_shop
	elif "--nilo-home" in args:
		name = "Moradia de Nilo"
		walk = _walk_nilo_home
	elif "--verd-rest" in args:
		name = "Quartos de Flora e Caio"
		walk = _walk_verdelume_rest
	elif "--ines-home" in args:
		name = "Casa de Inês"
		walk = _walk_ines_home
	elif "--flora" in args:
		name = "Viveiro de Verdelume"
		walk = _walk_conservatory
	elif "--otavio" in args:
		name = "Posto dos Mineiros"
		walk = _walk_mining_station
	elif "--rony" in args:
		name = "Abrigo de Rony"
		walk = _walk_rony_shelter
	elif "--dora" in args:
		name = "Cozinha de Dora"
		walk = _walk_dora_kitchen
	elif "--dora-home" in args:
		name = "Casa de Dora e Téo"
		walk = _walk_dora_home
	elif "--mara" in args:
		name = "Ateliê de Mara"
		walk = _walk_mara_workshop
	elif "--mara-home" in args:
		name = "Quarto de Mara"
		walk = _walk_mara_home
	elif "--amelia" in args:
		name = "Arquivo de Amélia"
		walk = _walk_amelia_archive
	elif "--amelia-home" in args:
		name = "Casa de Amélia"
		walk = _walk_amelia_home
	elif "--lia" in args:
		name = "Sala de Lia"
		walk = _walk_lia_field_room
	elif "--lia-home" in args:
		name = "Quarto de Lia"
		walk = _walk_lia_home
	elif "--boats" in args:
		name = "Oficina de barcos e redes"
		walk = _walk_boat_workshop
	elif "--gaspar-home" in args:
		name = "Taverna do Lago"
		walk = _walk_gaspar_home
	elif "--sora" in args:
		name = "Observatório de Sora"
		walk = _walk_sora_observatory
	elif "--sora-home" in args:
		name = "Quarto de Sora"
		walk = _walk_sora_home
	elif "--davi" in args or "--davi-survey" in args:
		name = "Vistoria do Remanso" if "--davi-survey" in args else "Oficina de Davi"
		walk = _walk_davi_workshop
	elif "--davi-home" in args:
		name = "Casa de Davi"
		walk = _walk_davi_home
	elif "--joana-home" in args:
		name = "Quarto de Joana"
		walk = _walk_joana_home
	elif "--joana" in args:
		name = "Posto comunitário de Joana"
		walk = _walk_joana_post
	elif "--rui" in args:
		name = "Depósito de Rui"
		walk = _walk_rui_depot
	elif "--boarding" in args:
		name = "Pensão dos Trabalhadores"
		walk = _walk_quarry_boarding_house
	elif "--apiary" in args:
		name = "Apiário de Verdelume"
		walk = _walk_verdelume_apiary
	elif "--school" in args:
		name = "Escola Comunitária"
		walk = _walk_community_school
	elif "--sol-rest" in args:
		name = "Quarto de hóspedes de Sol"
		walk = _walk_sol_guest_room
	elif "--baltazar-rest" in args:
		name = "Quarto do correio"
		walk = _walk_baltazar_night_room
	elif "--sol" in args:
		name = "Abrigo cartográfico de Sol"
		walk = _walk_sol_shelter
	elif "--post" in args:
		name = "Correio de Lunavale"
		walk = _walk_lunavale_post
	elif "--blue-chamber" in args:
		name = "Câmara Azul e transferência de Clóvis"
		walk = _walk_blue_chamber
	elif "--clovis-workshop" in args:
		name = "Oficina de Reparos"
		walk = _walk_clovis_workshop
	elif "--bento-review" in args or "--bento-e3-release" in args:
		name = "Bento na prévia E3" if "--bento-e3-release" in args else "Locomoção e bigorna de Bento"
		walk = _walk_bento_review
	elif "--celia-family-review" in args or "--celia-e3-release" in args:
		name = "Célia na prévia E3" if "--celia-e3-release" in args else "Revisão jogável de Célia"
		walk = _walk_celia_activities
	elif "--celia-activities" in args:
		name = "Gestos de Célia na praça e na cozinha"
		walk = _walk_celia_activities
	elif "--celia-turn-lock" in args:
		name = "Apoio nas viradas de Célia"
		walk = _walk_celia_motion_family
	elif "--celia-walk-family" in args:
		name = "Caminhada de Célia nas oito direções"
		walk = _walk_celia_motion_family
	elif "--celia-rear-family" in args:
		name = "Caminhada de Célia para norte, nordeste e noroeste"
		walk = _walk_celia_motion_family
	elif "--celia-idle-family" in args:
		name = "Repouso de Célia nas oito direções"
		walk = _walk_celia_idle_family
	elif "--celia-se-ground" in args:
		name = "Passada sudeste de Célia com apoios nos dois eixos"
		walk = _walk_celia_se_pilot
	elif "--celia-east-ground" in args:
		name = "Passada leste de Célia com apoios completos"
		walk = _walk_celia_se_pilot
	elif "--celia-east-support" in args:
		name = "Apoio leste de Célia"
		walk = _walk_celia_se_pilot
	elif "--celia-se" in args or "--celia-east" in args:
		name = "Caminhada leste de Célia" if "--celia-east" in args else "Piloto sudeste de Célia"
		walk = _walk_celia_se_pilot
	var finished := false
	if "--campaign-sequence" in args:
		if _check(_uses_expansion_save(driver), "A campanha usa o mundo e o progresso da expansão."):
			finished = await walk.call(driver)
	elif await _open_story(driver):
		finished = await walk.call(driver)
	driver.release_all()
	failures.append_array(driver.failures)
	if not finished:
		failures.append("A rota não foi concluída: " + name)
	var teardown := await Shutdown.shutdown(self, scene)
	if not teardown.released:
		failures.append("Falha ao liberar a prévia.")
	for failure: String in failures:
		push_error(failure)
	print("%s: %s, %d quadros simulados e %d eventos de entrada." % [
		"PASS" if failures.is_empty() else "FAIL", name, driver.frame_count, driver.event_count,
	])
	quit(0 if failures.is_empty() else 1)

func _expansion_test_save() -> String:
	var args := OS.get_cmdline_user_args()
	var directory := EXPANSION_SAVE_DIR
	if "--celia-family-review" in args:
		directory = CELIA_REVIEW_SAVE_DIR
	elif "--bento-review" in args:
		directory = BENTO_REVIEW_SAVE_DIR
	return directory + "/state.json"

func _uses_expansion_save(driver: Driver) -> bool:
	var game := root.get_node("Game")
	return is_instance_of(driver.main.world, load("res://scripts/world_expansion.gd")) \
		and game.save_override == _expansion_test_save()

func _open_story(driver: Driver) -> bool:
	if not _check(_uses_expansion_save(driver), "A expansão usa seu próprio mundo e progresso."):
		return false
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return false
	if not capture_dir.is_empty():
		await create_timer(5.0).timeout
	return true

func _festival_for_date(scene: Node, season: int, day: int) -> Dictionary:
	for event: Dictionary in scene.social_calendar_festivals(season):
		if event.day == day:
			return event
	return {}

func _walk_festival_calendar(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var names := ["Feira do Retorno", "Noite das Luzes", "Vigília do Brejo", "Celebração das Raízes"]
	var places := ["Praça de Lunavale", "Píer de Lago Sereno", "Passarela do Brejo Manso", "Poço da praça de Lunavale"]
	var hours := ["09:30–13:00", "17:00–22:00", "16:00–21:00", "09:00–13:30"]
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Moradores e aniversários") or not await driver.activate_button("Calendário do vale"):
		return false
	for season in range(4):
		var day := 7 + 2 * season
		if not await driver.activate_button("%02d" % day):
			return false
		if not _check(_panel_contains(scene, names[season]) and _panel_contains(scene, places[season])
				and _panel_contains(scene, hours[season]), "A data e o local de %s aparecem no calendário." % names[season]):
			return false
		var cell: Control = scene.ui.panel.find_child("CalendarDay_%d" % day, true, false)
		if not _check(cell != null and scene.ui.panel.get_global_rect().encloses(cell.get_global_rect()),
				"O dia %d cabe no calendário." % day) or not await _capture("festival_%d_calendario" % (season + 1)):
			return false
		if season < 3 and not await driver.activate_button("Estação ›"):
			return false
	# Calendar boundary fixtures keep the route independent of 56 sleeps.
	for year in [0, 1, 5]:
		for season in range(4):
			game.day = year * 56 + season * 14 + 7 + 2 * season
			var festival: Dictionary = _festival_for_date(scene, season, 7 + 2 * season)
			if not _check(not game.is_raining() and festival.get("name") == names[season], "A data anual preserva o evento a céu aberto."):
				return false
			for minute: int in [festival.opens - 1, festival.opens, festival.closes - 1, festival.closes]:
				game.minutes = float(minute)
				festival = _festival_for_date(scene, season, 7 + 2 * season)
				var active: bool = minute >= festival.opens and minute < festival.closes
				if not _check(("Em andamento" in festival.status) == active, "A abertura e o encerramento seguem o horário local."):
					return false
	return true

func _walk_return_fair(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	# Fast-forward with the same day transition as the bed, including its save.
	if not _advance_festival_day(game, 7) or not await driver.travel("town") or not await driver.walk_to(ReturnFair.BOARD):
		return false
	game.minutes = 569.9
	scene.find_nearest()
	if not _check(scene.nearest.get("id") != ReturnFair.ID, "A atividade fica indisponível antes de 09:30."):
		return false
	await driver.advance(0.35)
	if not _check(scene.nearest.get("id") == ReturnFair.ID, "A mesa aparece sem sair da praça.") \
			or not await _capture("01_abertura_feira"):
		return false
	var chapter: int = game.quest_index
	var seeds: int = game.count("seed")
	for slot in [2, 0, 1]:
		if not await driver.walk_to(ReturnFair.BOARD):
			return false
		await driver.tap_key(KEY_E)
		if not _check(_panel_contains(scene, "Feira do Retorno"), "A mesa orienta o jogador no mapa."):
			return false
		var goods: Dictionary = ReturnFair.GOODS[slot]
		var pick := "Levar cesta de " + str(goods.name).to_lower()
		if not await driver.activate_button(pick) or not _check(ReturnFair.carried(game) == slot, "Uma cesta pode ser levada."):
			return false
		if slot == 2:
			await driver.tap_key(KEY_M)
			if not await _resume_from_map(driver) or not _check(game.last_load_result.success
					and ReturnFair.carried(game) == slot, "Continuar mantém a cesta carregada."):
				return false
			if not await driver.walk_to(ReturnFair.GOODS[0].at):
				return false
			await driver.tap_key(KEY_E)
			if not _check(ReturnFair.carried(game) == slot and ReturnFair.displayed(game) == 0
					and "Confira o nome" in scene.ui.toast_label.text, "Bancada trocada dá pista e preserva a cesta."):
				return false
		if not await driver.walk_to(goods.at):
			return false
		await driver.tap_key(KEY_E)
		if not _check(ReturnFair.carried(game) < 0 and ReturnFair.displayed(game) & (1 << slot),
				"A cesta fica na banca correspondente."):
			return false
	if not _check(game.last_save_result.success and ReturnFair.completed(game) and game.count("seed") == seeds + 4
			and game.quest_index == chapter, "Quatro sementes, recibo único e campanha preservada.") \
			or not await _capture("02_cestas_expostas"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not _check(game.last_load_result.success and ReturnFair.completed(game)
			and ReturnFair.displayed(game) == ReturnFair.ALL_BASKETS and game.count("seed") == seeds + 4,
			"Continuar mantém as cestas e a recompensa sem repeti-la."):
		return false
	game.minutes = 700.0
	if not _check(scene._resident_goal(scene._person("celia"), false).key == "market:bread"
			and scene._resident_goal(scene._person("bento"), false).key == "market:repairs",
			"Célia e Bento participam até o encerramento do festival."):
		return false
	game.minutes = 779.9
	await driver.advance(0.35)
	if not await driver.walk_to(ReturnFair.BOARD) or not _check(scene.nearest.get("id") != ReturnFair.ID
			and not scene._resident_goal(scene._person("celia"), false).key.begins_with("market:"),
			"A feira fecha e as rotinas retomam sem mudar de mapa."):
		return false
	if not _advance_festival_day(game, game.day + 56):
		return false
	game.minutes = 575.0
	await driver.advance(0.35)
	await driver.tap_key(KEY_E)
	return _check(not ReturnFair.completed(game) and ReturnFair.displayed(game) == 0
		and _panel_contains(scene, "Feira do Retorno") and game.quest_index == chapter,
		"No ano seguinte, a banca abre com cestas novas e a história mantém o mesmo marco.")

func _walk_festival_lights(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var id := SeasonalFestivals.LIGHTS
	if not await driver.travel("lake") or not await _borrow_rod(driver):
		return false
	if not _advance_festival_day(game, 23):
		return false
	game.minutes = 1030.0
	var money: int = game.money
	var chapter: int = game.quest_index
	if not await _enter_festival_site(driver, id):
		return false
	if not _check(scene._resident_goal(scene._person("iara"), false).key == "festival:" + id
			and scene._resident_goal(scene._person("nara"), false).key == "festival:" + id,
			"As duas irmãs têm estações próprias no píer festivo."):
		return false
	if not await driver.walk_to(Lakeshore.DECK.end - Vector2(36, 22)):
		return false
	await driver.tap_key(KEY_6)
	await driver.mouse_click_world(scene.hero + Vector2(64, 0))
	if not _check(scene.fishing != null and SeasonalFestivals.LIGHTS_SHORE.has_point(scene.bobber),
			"A linha alcança a água iluminada."):
		return false
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.4)
	if not _check(not SeasonalFestivals.complete(game, id), "Recolher cedo deixa a atividade em aberto."):
		return false
	if not await _fish_from_pier(driver) or not _check(game.last_save_result.success and SeasonalFestivals.complete(game, id)
			and game.money == money + 45 and game.quest_index == chapter, "Uma fisgada válida completa o festival."):
		return false
	if not await _capture("06_noite_das_luzes"):
		return false
	await driver.advance(0.65)
	if not await _fish_from_pier(driver) or not _check(game.money == money + 45, "Outra fisgada mantém uma única premiação."):
		return false
	return await _check_seasonal_closing(driver, id, 1320.0)

func _walk_festival_vigil(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var id := SeasonalFestivals.VIGIL
	var site: Dictionary = SeasonalFestivals.SITES[id]
	if not _advance_festival_day(game, 39) or not await driver.travel("marsh"):
		return false
	game.minutes = 965.0
	if not await _enter_festival_site(driver, id) or not await driver.walk_to(site.stations[0]):
		return false
	var chapter: int = game.quest_index
	await driver.tap_key(KEY_E)
	if not _check(not scene._festival_observation.is_empty(), "A primeira marca exige que o jogador fique quieto."):
		return false
	driver.steer(Vector2.RIGHT)
	await driver.advance(0.25)
	driver.release_all()
	if not _check(scene._festival_observation.is_empty() and SeasonalFestivals.progress(game, id) == 0
			and "se escondeu" in scene.ui.toast_label.text, "Sair da marca interrompe a observação."):
		return false
	var herbs: int = game.count("herb")
	for index in [2, 0, 1]:
		if not await driver.walk_to(site.stations[index]):
			return false
		await driver.tap_key(KEY_E)
		await driver.advance(SeasonalFestivals.OBSERVE_SECONDS + 0.1)
		if not _check(bool(SeasonalFestivals.progress(game, id) & (1 << index)), "O caderno registra %s." % site.names[index]):
			return false
		if index == 2:
			await driver.tap_key(KEY_M)
			if not await _resume_from_map(driver) or not _check(game.last_load_result.success and SeasonalFestivals.progress(game, id) == 4,
					"Continuar mantém uma observação concluída."):
				return false
	if not _check(game.last_save_result.success and SeasonalFestivals.complete(game, id) and game.count("herb") == herbs + 2
			and game.quest_index == chapter, "A vigília conta as três marcas e preserva a missão principal.") \
			or not await _capture("01_vigilia_observacoes"):
		return false
	return await _check_seasonal_closing(driver, id, 1260.0)

func _walk_festival_roots(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var id := SeasonalFestivals.ROOTS
	var site: Dictionary = SeasonalFestivals.SITES[id]
	if not _advance_festival_day(game, 55) or not await driver.travel("town"):
		return false
	game.minutes = 545.0
	var chapter: int = game.quest_index
	var amount: int = game.count("seed")
	if not await driver.walk_to(site.stations[2]):
		return false
	await driver.tap_key(KEY_E)
	if not _check("ponto de encontro" in scene.ui.toast_label.text and SeasonalFestivals.progress(game, id) == 0,
			"O plantio aguarda as mudas da praça."):
		return false
	if not await _enter_festival_site(driver, id):
		return false
	for index in [1, 2, 0]:
		if not await driver.walk_to(site.stations[index]):
			return false
		await driver.tap_key(KEY_E)
		if not _check(bool(SeasonalFestivals.progress(game, id) & (1 << index)),
			"Plantio no canteiro %d (%s, personagem %s, interação %s, aviso %s)." %
				[index, site.stations[index], scene.hero, scene.nearest.get("id"), scene.ui.toast_label.text]):
			return false
		await driver.tap_key(KEY_E)
	if not _check(game.last_save_result.success and SeasonalFestivals.complete(game, id) and game.count("seed") == amount + 6
			and game.quest_index == chapter, "A celebração entrega a recompensa sem avançar a campanha.") \
			or not await _capture("01_canteiros_da_celebracao"):
		return false
	return await _check_seasonal_closing(driver, id, 810.0)

func _enter_festival_site(driver: Driver, id: String) -> bool:
	var game := root.get_node("Game")
	var site: Dictionary = SeasonalFestivals.SITES[id]
	if not await driver.walk_to(site.board):
		return false
	await driver.tap_key(KEY_E)
	return await driver.activate_button(site.start) and _check(SeasonalFestivals.enrolled(game, id),
		"A participação começa por escolha no ponto de encontro do festival.")

func _check_seasonal_closing(driver: Driver, id: String, closing: float) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var site: Dictionary = SeasonalFestivals.SITES[id]
	if not await driver.walk_to(site.board):
		return false
	var chapter: int = game.quest_index
	var opening: float = scene._local_festival().opens
	game.minutes = closing - 0.1
	await driver.advance(0.35)
	if not _check(scene._local_festival().is_empty() and scene.nearest.get("id") != id,
			"A atividade fecha sem interromper a exploração do mapa."):
		return false
	if not _advance_festival_day(game, game.day + 56):
		return false
	game.minutes = opening + 1.0
	await driver.advance(0.35)
	return _check(scene.nearest.get("id") == id and not SeasonalFestivals.complete(game, id)
		and not SeasonalFestivals.enrolled(game, id) and game.quest_index == chapter,
		"A próxima edição reabre independente da premiação anterior.")

func _advance_festival_day(game: Node, day: int) -> bool:
	for _night in range(game.day, day):
		game.sleep_day()
	return _check(game.day == day and game.last_save_result.success, "O calendário avançou com o save válido até o dia %d." % day)

func _walk_campaign_sequence(driver: Driver) -> bool:
	if not await _beginning(driver) or not await _field(driver) or not await _rumors(driver) or not await _aurora(driver):
		return false
	print("CAMPAIGN chapters=05 source=new_story destination=stone continued=true")
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var alternate := "--campaign-continuity" in OS.get_cmdline_user_args()
	if alternate:
		while game.day < 8:
			if not await _sleep(driver):
				return false
			await driver.advance(0.4)
		if not _check(game.is_raining() and not game.reward_receipts.has(ReturnFair.receipt(7)) and game.quest_index == 5,
				"A história continua depois de deixar passar toda a Feira do Retorno."):
			return false
		print("CONTINUITY missed=return_fair weather=rain day=%d chapter=06" % game.day)
		if not await driver.travel("stone"):
			return false
	if not await driver.cross_portal(_portal_named(world, "enter_mine")):
		return false
	for floor in range(1, 4):
		if not await _check(world.floor_index == floor, "A descida parte do piso %d." % floor) \
				or not await driver.cross_portal(_portal_named(world, "mine_descend")):
			return false
	if not await _check(world.floor_index == 4, "A primeira arena é alcançada pela escadaria do piso 3."):
		return false
	if not await _campaign_guardian(driver, 4) or not await _record_preview_chapter(driver, 5):
		return false
	if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
		return false
	print("CAMPAIGN chapters=06 guardian=beams source=physical_descent destination=stone")
	return await _campaign_lume(driver) and await _campaign_blue_chamber(driver) \
		and await _campaign_repair_clovis(driver, alternate) and await _campaign_shrines(driver, alternate) \
		and await _campaign_pact(driver, alternate) and await _campaign_epilogue(driver)

func _abyss_postgame_fixture(game: Node) -> void:
	# The campaigns from a new save cover this gate. This route isolates post-game inputs.
	game.quest_index = 18
	game.set_flag("home")
	game.set_flag(Story.TOOL_MASK, Story.MINE_KIT)

func _walk_abyss_expedition(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("stone") or not await driver.walk_to(RouteLandmarks.ABYSS_LOGBOOK):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "A passagem está selada") and not _panel_contains(scene, "reencontro")
			and not _has_enabled_dialogue_button(scene.ui.panel, "Entrar no Abismo"), "O caderno indica a passagem selada sem adiantar o epílogo."):
		return false
	if not await driver.activate_button("Voltar a Pedra Clara"):
		return false
	_abyss_postgame_fixture(game)
	if not await driver.cross_portal(_portal_named(world, "enter_endless")) or not _check(world.is_abyss_expedition(),
			"A passagem começa a expedição versionada no primeiro piso."):
		return false
	var visited := {}
	var first: Dictionary = game.abyss_expedition()
	for floor in range(1, 5):
		await driver.advance(0.42)
		if not _check(world.is_abyss_expedition() and world.floor_index == floor
				and world.visual_terrain_renderer.is_valid(), "O piso %d usa terreno e roster do Abismo." % floor):
			return false
		var biome: String = world.data.biome
		visited[biome] = true
		if not _check(AbyssVisuals.biome_name(biome) in scene.ui.location_label.text
				and world.data.tiles[world.data.return_cell.y - 1][world.data.return_cell.x] == 0,
				"O HUD e a escadaria norte identificam %s." % biome):
			return false
		if floor <= 3:
			if not await _capture("abismo_%02d_%s" % [floor, biome]):
				return false
			if floor == 1:
				await driver.tap_key(KEY_M)
				var chart: Control = scene.ui.panel.find_child("DungeonChart", true, false)
				if not _check(_panel_contains(scene, "Abismo das Memórias") and chart != null
						and chart.stairs.mine_ascend.cell == world.data.return_cell and chart.player == TileGrid.cell_at(scene.hero),
						"O mapa do Abismo situa o jogador, identifica o retorno real e distingue a expedição."):
					return false
				if not await _capture("abismo_planta"):
					return false
				await driver.tap_key(KEY_ESCAPE)
				if not await _open_abyss_chest(driver) or not await _mine_aurora_ore(driver, "copper", false):
					return false
			if not await driver.cross_portal(_portal_named(world, "mine_descend")):
				return false
		else:
			if not await _fight_abyss_guardian(driver):
				return false
	if not _check(visited.size() == 3, "Os três biomas foram encontrados pela descida contínua."):
		return false
	if not await driver.cross_portal(_portal_named(world, "mine_ascend")) or not await _sleep(driver):
		return false
	if not await driver.travel("stone") or not await driver.walk_to(RouteLandmarks.ABYSS_LOGBOOK):
		return false
	await driver.tap_key(KEY_E)
	if not _check(game.abyss_expedition() == first and game.abyss_entry_floor() == 4 and game.last_save_result.success,
			"Dormir mantém a semente e a profundidade selecionada.") \
			or not _panel_contains(scene, "piso 4 de 24") or not await _capture("abismo_caderno"):
		return false
	if not await driver.activate_button("Retomar no piso 4") or not _check(world.is_abyss_expedition() and world.floor_index == 4
			and not scene.enemies.any(func(enemy: Dictionary) -> bool: return enemy.kind == "guardian"),
			"Retomar o piso avançado mantém o guardião derrotado."):
		return false
	if not await driver.cross_portal(_portal_named(world, "mine_ascend")) or not await driver.walk_to(RouteLandmarks.ABYSS_LOGBOOK):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Preparar nova expedição") or not await driver.activate_button("Manter esta expedição") \
			or not _check(game.abyss_expedition() == first, "Cancelar conserva a mesma expedição."):
		return false
	if not await driver.activate_button("Preparar nova expedição") or not await driver.activate_button("Confirmar nova expedição"):
		return false
	var second: Dictionary = game.abyss_expedition()
	if not _check(second.run_index == first.run_index + 1 and second.effective_seed != first.effective_seed and game.last_save_result.success,
			"A confirmação registra uma semente nova no caderno."):
		return false
	if not await driver.activate_button("Retomar no piso 1"):
		return false
	print("ABYSS floors=4 biomes=3 map=separate ore=physical chest=physical guardian=defeated rest=stable restart=explicit")
	return _check(world.is_abyss_expedition() and world.floor_index == 1 and game.quest_index == 18,
		"A nova descida começa no primeiro piso e conserva o fim da história.")

func _open_abyss_chest(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	for chest: Dictionary in scene.world.resources:
		if chest.kind != "chest":
			continue
		if not await driver.walk_to(chest.pos):
			return false
		var receipt: String = "ground-resource:%s:%s" % [game.current_dungeon_namespace(), chest.id]
		await driver.tap_key(KEY_E)
		if not _check(game.removed.has(chest.id) and game.pending_rewards.get(receipt, {}).get("items") == chest.reward.items
				and game.ground_reward_locations.has(receipt), "O baú deixa o prêmio determinístico no chão."):
			return false
		return await _capture("abismo_bau_recompensa")
	return driver.fail("O primeiro piso do Abismo não trouxe seu baú.")

func _fight_abyss_guardian(driver: Driver, provisions := false) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var previous:bool=game.flag("boss4")
	for enemy: Dictionary in scene.enemies:
		if enemy.kind != "guardian":
			continue
		if not _check(scene.enemy_has_custom_attack(enemy), "O guardião procedural usa os golpes telegrafados."):
			return false
		if not await _duel_with_inputs(driver, enemy, scene.world.floor_index, provisions):
			return false
		return _check(game.flag("boss4")==previous, "A vitória no Abismo preserva os marcos da Aurora.")
	return driver.fail("O piso quatro não trouxe o guardião procedural.")

func _walk_abyss_end(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	_abyss_postgame_fixture(game)
	if not await driver.travel("stone") or not _check(game.prepare_abyss_expedition().valid, "A expedição está disponível."):
		return false
	# Jump only to the boundary being exercised in this focused route.
	scene.set_region("mine", Vector2.ZERO, true, AbyssLayout.MAX_FLOOR, true)
	if not _check(world.is_abyss_expedition() and _portal_named(world, "mine_descend").is_empty(),
			"O último piso não expõe passagem para uma camada inválida."):
		return false
	var end := Vector2.INF
	for marker: Dictionary in world.interactions:
		if marker.id == "abyss_end":
			end = marker.pos
	if not _check(end.is_finite(), "O marco final está no lugar da descida.") or not await _capture("abismo_piso_24"):
		return false
	return await driver.cross_portal(_portal_named(world, "mine_ascend")) and _check(world.region == "stone"
		and game.abyss_entry_floor() == AbyssLayout.MAX_FLOOR, "A saída fica disponível no último piso.")

func _walk_abyss_complete_descent(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	_abyss_postgame_fixture(game)
	# Supply a plausible late-game kit. Floors, challenges and consumption use the game.
	game.equipment = 2
	game.inventory["stew"] = 18
	if not await driver.travel("stone") or not await driver.cross_portal(_portal_named(world, "enter_endless")):
		return false
	return await _descend_all_floors(driver)

func _descend_all_floors(driver:Driver)->bool:
	var scene:=driver.main
	var game:=root.get_node("Game")
	var world:Node=scene.world
	for floor in range(1, AbyssLayout.MAX_FLOOR + 1):
		await driver.advance(0.38)
		if not _check(world.is_abyss_expedition() and world.floor_index == floor, "A descida alcançou o piso %d." % floor):
			return false
		if game.hp < game.max_hp() - 34.0:
			await driver.tap_key(KEY_Q)
		if floor % 4 == 0:
			if not await _fight_abyss_guardian(driver, true):
				return false
			print("ABYSS depth=%d biome=%s intensity=%d" % [floor, world.data.biome, world.data.intensity])
		if floor < AbyssLayout.MAX_FLOOR and not await driver.cross_portal(_portal_named(world, "mine_descend")):
			return false
	if not _check(_portal_named(world, "mine_descend").is_empty(), "O marco substitui a descida no piso final."):
		return false
	for marker: Dictionary in world.interactions:
		if marker.id != "abyss_end":
			continue
		if not await driver.walk_to(marker.pos):
			return false
		await driver.tap_key(KEY_E)
		if not _check(_panel_contains(scene, "Os veios, a água e as raízes"), "O marco reconhece a vitória.") \
				or not await driver.activate_button("Voltar ao piso"):
			return false
	if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
		return false
	print("ABYSS full_descent=24 guardians=6 surface=true provisions_left=%d" % game.count("stew"))
	return _check(world.region == "stone" and game.abyss_entry_floor() == AbyssLayout.MAX_FLOOR
		and game.last_save_result.success, "A saída do último piso salva a descida completa.")

func _campaign_guardian(driver: Driver, floor: int) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var guards: Array = scene.enemies.filter(func(enemy: Dictionary) -> bool: return enemy.kind == "guardian")
	if not _check(guards.size() == 1, "O guardião aguarda no piso %d." % floor):
		return false
	var guard: Dictionary = guards[0]
	if not await _duel_with_inputs(driver, guard, floor):
		return false
	var receipt: String = "combat:" + game.current_dungeon_namespace() + ":" + str(guard.id)
	for drop: Dictionary in game.visible_ground_rewards():
		if drop.id == receipt:
			if not await driver.walk_to(drop.position):
				return false
			await driver.advance(0.52)
	return _check(not game.pending_rewards.has(receipt), "O saque real do piso %d foi recolhido." % floor) \
		and await _capture("campanha_piso_%02d_vitoria" % floor)

func _campaign_lume(driver: Driver) -> bool:
	var game := root.get_node("Game")
	if not await _campaign_gather(driver, "wood", 6, ["stone", "lake", "marsh"]):
		return false
	if not await driver.travel("lake") or not await driver.walk_to(Lakeshore.DECK.end - Vector2(36, 22)):
		return false
	if not await _fish_from_pier(driver):
		return false
	if not await driver.travel("marsh") or not await driver.walk_to(Vector2(1216, 447)):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Reparar o abrigo e acolher Lume") \
			or not await driver.activate_button("Continuar explorando"):
		return false
	if not _check(game.pet and game.count("pet_token") == 1, "A adoção usa a madeira e o peixe da partida.") \
			or not await _record_preview_chapter(driver, 6):
		return false
	print("CAMPAIGN chapters=07 companion=lume source=shore_fishing_and_foraging")
	return await _capture("campanha_07_lume")

func _campaign_gather(driver: Driver, kind: String, amount: int, regions: Array) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	for region: String in regions:
		if game.count(kind) >= amount:
			return true
		if not await driver.travel(region):
			return false
		var resources: Array = world.resources.filter(func(resource: Dictionary) -> bool:
			return resource.kind == kind and not game.removed.has(resource.id))
		for resource: Dictionary in resources:
			driver._prepare_nav()
			var source: Vector2i = driver._grid_near(scene.hero)
			for direction: Vector2 in [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2.UP]:
				var point: Vector2 = resource.pos + direction * 19.0
				if not world.walkable(point) or not world.has_line_of_sight(point, resource.pos, resource.id):
					continue
				var target: Vector2i = driver._grid_near(point)
				if target.x < 0 or driver.nav.get_id_path(source, target).is_empty():
					continue
				if not await driver.walk_to(point):
					return false
				if scene.nearest.get("id") != resource.id:
					continue
				await driver.tap_key(KEY_E)
				await driver.advance(0.28)
				break
			if game.count(kind) >= amount:
				return true
	return _check(game.count(kind) >= amount, "A coleta alcança %d de %s." % [amount, kind])

func _campaign_blue_chamber(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	if not await driver.travel("stone") or not await _open_aurora_lift(driver, 4) \
			or not await driver.activate_button("Piso 4"):
		return false
	for floor in range(4, 8):
		if not _check(world.floor_index == floor, "O elevador e a escada levam ao piso %d." % floor) \
				or not await driver.cross_portal(_portal_named(world, "mine_descend")):
			return false
	if not await _check(world.floor_index == 8, "A escada do piso 7 leva à Câmara Azul.") \
			or not await _campaign_guardian(driver, 8):
		return false
	var chamber: Dictionary = world.blue_chamber
	if not await driver.walk_to(chamber.inspection):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Soltar as travas do berço") \
			or not await driver.walk_to(chamber.lever):
		return false
	await driver.tap_key(KEY_E)
	if not _check(game.clovis_workshop_ready(), "A alavanca envia Clóvis à oficina.") \
			or not await _record_preview_chapter(driver, 7) \
			or not await driver.cross_portal(_portal_named(world, "mine_ascend")):
		return false
	print("CAMPAIGN chapters=08 guardian=blue_chamber destination=clovis_workshop")
	return await _capture("campanha_08_pedra_clara")

func _walk_skill_effects(driver: Driver) -> bool:
	var game := root.get_node("Game")
	var damage_before: float = game.damage()
	var life_before: float = game.max_hp()
	var force_before: int = game.mining_force()
	game.xp("combat", 60)
	game.xp("mining", 135)
	game.xp("farming", 398)
	game.xp("nature", 239)
	var progression: Dictionary = game.skill_progress("farming")
	if not _check(is_equal_approx(game.damage(), damage_before + 2.8) and game.max_hp() == life_before + 8
			and game.mining_force() == force_before + 1 and progression.xp == 23 and progression.next_xp == 165,
			"Dano, vida, mineração e XP relativo sobem nos limites previstos."):
		return false
	game.plots["23,18"] = {"planted":true, "tilled":true, "watered":true, "age":12, "crop_id":"turnip", "regrowing":false}
	# Choose a deterministic roll inside the bonus window and replay it in harvest.
	for seed_value in range(100):
		game.rng.seed = seed_value
		var before_roll: int = game.rng.state
		if game.rng.randf() < game.extra_crop_chance():
			game.rng.state = before_roll
			break
	if not _check(game.farm_action_result(Vector2i(23,18), 0).success and game.count("turnip") == 2
			and is_equal_approx(game.extra_crop_chance(), 0.225),
			"A chance de cultivo pode render uma unidade extra na colheita."):
		return false
	var first := {"id":"skill-herb-a", "kind":"herb"}
	var second := {"id":"skill-herb-b", "kind":"herb"}
	var herbs_before: int = game.count("herb")
	if not _check(game.resource_action_result(first, 1, 0.0).success and game.count("herb") == herbs_before + 1
			and game.level("nature") == 4 and game.resource_action_result(second, 1, 0.0).success
			and not game.resource_action_result(second, 1, 0.0).success and game.count("herb") == herbs_before + 3
			and game.skills.nature == 255,
			"O bônus de natureza começa no nível 4. Coletar a mesma planta não duplica itens ou XP."):
		return false
	var catch_id := "skills-check"
	var fish := "fish_lambari_cobre"
	var starter := ValeFishingSession.reaction_window(0, 1)
	var first_catch: Dictionary = game.fishing_result(fish, catch_id)
	var replay: Dictionary = game.fishing_result(fish, catch_id)
	if not _check(first_catch.success and replay.reason_code == "already_applied" and game.skills.fishing == 20
			and ValeFishingSession.reaction_window(game.level("fishing"), 1) > starter,
			"A fisgada concede XP uma vez e amplia a janela de reação."):
		return false
	await driver.tap_key(KEY_I)
	if not _check(driver.main.ui.screen_id == "inventory", "As habilidades ficam na própria mochila."):
		return false
	var descriptions := PackedStringArray()
	for label: Label in driver.main.ui.inventory_view.find_children("*", "Label", true, false):
		if label.is_visible_in_tree():
			descriptions.append(label.text)
	if not _check("22,5% de chance de colher uma unidade extra." in descriptions
			and "+1 por coleta de madeira, fibra, ervas e flores. O bônus sobe nos níveis 4 e 8." in descriptions,
			"A mochila mostra os efeitos que estão ativos no jogo."):
		return false
	var earned: Dictionary = game.skills.duplicate()
	if not await _resume_from_map(driver):
		return false
	var matching := true
	for skill in earned:
		matching = matching and int(game.skills.get(skill, -1)) == int(earned[skill])
	return _check(game.last_load_result.success and matching and game.forage_bonus() == 1,
		"Continuar preserva a experiência e os bônus.")

func _walk_independent_gear(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var previous_toast: String = scene.ui.toast_label.text
	await driver.tap_key(KEY_4)
	if not _check(scene.tool == -1 and scene.ui.toast_label.text == previous_toast and not scene.ui.modal,
			"Um atalho vazio não exibe dicas nem seleciona uma ferramenta."):
		return false
	var previous_damage: float = game.damage()
	var previous_force: int = game.mining_force()
	var previous_max: float = game.max_hp()
	game.set_flag("e2_tool_mask", scene.tool_access_mask() | (1 << 3) | (1 << 4))
	game.money = 100
	game.add("copper", 5)
	game.add("wood", 3)
	game.add("fiber", 2)
	if not await _campaign_town_resident(driver, "bento", ["town", "bento_workshop"]):
		return false
	while _has_enabled_dialogue_button(scene.ui.panel, "Continuar"):
		if not await driver.activate_button("Continuar"):
			return false
	if _has_enabled_dialogue_button(scene.ui.panel, "Responder") and not await driver.activate_button("Responder"):
		return false
	if not await driver.activate_button("Ver a ferraria"):
		return false
	if not await driver.activate_button("Picareta → Cobre • 2 × Minério de cobre + 2 × Madeira + 40 ouros") \
			or not _check(game.mining_force() == previous_force + 1 and game.damage() == previous_damage
				and game.max_hp() == previous_max and game.money == 60, "Somente a força da picareta aumenta."):
		return false
	if not await driver.activate_button("Espada → Cobre • 2 × Minério de cobre + 1 × Madeira + 35 ouros") \
			or not _check(game.mining_force() == previous_force + 1 and game.damage() > previous_damage
				and game.max_hp() == previous_max and game.money == 25, "Somente o dano da espada aumenta."):
		return false
	if not await driver.activate_button("Proteção → Cobre • 1 × Minério de cobre + 2 × Fibra + 25 ouros") \
			or not _check(game.max_hp() > previous_max and game.money == 0
				and game.count("copper") == 0 and game.count("wood") == 0 and game.count("fiber") == 0,
				"A proteção aumenta a vida máxima e cada melhoria consome seus próprios materiais."):
		return false
	if not await driver.activate_button("Até logo"):
		return false
	game.add("stew", 2)
	var stew_count: int = game.count("stew")
	await driver.tap_key(KEY_I)
	if not _check(scene.ui.screen_id == "inventory", "A mochila abre diretamente na organização."):
		return false
	var view: Control = scene.ui.inventory_view
	var pick: Button = view.find_child("Position_3", true, false)
	var empty: Button = view.find_child("Position_0", true, false)
	if not _check(pick != null and empty != null, "A mochila mostra as posições da barra."):
		return false
	await _drag_organized_stack(driver, pick, empty)
	if not _check(game.shortcut_ids()[0] == "pickaxe", "Arrastar a picareta muda o primeiro atalho."):
		return false
	var stew_position: int = game.inventory_positions().find("stew")
	if not await _activate_inventory_position(driver, stew_position) or not await _activate_inventory_position(driver, 3):
		return false
	if not _check(game.shortcut_ids()[3] == "stew" and game.count("stew") == stew_count,
			"Mover uma pilha pelo teclado conserva todos os itens."):
		return false
	await _tap_inventory_joy(driver, JOY_BUTTON_A)
	await _tap_inventory_joy(driver, JOY_BUTTON_DPAD_RIGHT)
	await _tap_inventory_joy(driver, JOY_BUTTON_A)
	if not _check(game.shortcut_ids()[3] == "sword" and game.shortcut_ids()[4] == "stew",
			"A navegação por controle troca as duas pilhas."):
		return false
	var emulation := Input.emulate_mouse_from_touch
	Input.emulate_mouse_from_touch = true
	await _tap_inventory_touch(driver, view.find_child("Position_4", true, false))
	await _tap_inventory_touch(driver, view.find_child("Position_3", true, false))
	Input.emulate_mouse_from_touch = emulation
	if not _check(game.shortcut_ids()[3] == "stew" and game.shortcut_ids()[4] == "sword",
			"O toque em origem e destino troca as pilhas de volta."):
		return false
	await driver.tap_key(KEY_I)
	await driver.tap_key(KEY_1)
	if not _check(scene.tool == 3 and scene.hotbar_position == 0, "O primeiro atalho equipa a picareta."):
		return false
	var toast_before_empty: String = scene.ui.toast_label.text
	await driver.tap_key(KEY_2)
	if not _check(scene.tool == -1 and scene.hotbar_position == 1
			and scene.ui.toast_label.text in ["", toast_before_empty],
			"Pressionar um espaço vazio deseleciona a picareta em silêncio."):
		return false
	await driver.tap_key(KEY_4)
	await driver.tap_key(KEY_SPACE)
	if not _check(game.count("stew") == stew_count - 1 and scene.attack_timer <= 0,
			"O antigo atalho da picareta usa a refeição associada."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Salvar") or not await driver.activate_button("Menu principal") \
			or not await driver.activate_button("Continuar"):
		return false
	await driver.tap_key(KEY_1)
	if not _check(game.last_load_result.success and game.gear_tier("pickaxe") == 1
			and game.gear_tier("sword") == 1 and game.gear_tier("protection") == 1
			and game.equipment == 0 and game.shortcut_ids()[3] == "stew" and scene.tool == 3,
			"Continuar restaura os níveis e as posições."):
		return false
	await driver.tap_key(KEY_SPACE)
	if not _check(scene.active_work_intent.get("tier") == 1
			and scene.active_work_intent.get("family") == "pickaxe",
			"Usar a ferramenta pelo novo atalho captura a apresentação do tier equipado."):
		return false
	await driver.advance(0.65)
	return await _check_remaining_equipment_tiers(driver)

func _check_remaining_equipment_tiers(driver: Driver) -> bool:
	var game := root.get_node("Game")
	var scene := driver.main
	var materials := {"iron":6, "wood":4, "fiber":10, "crystal":8, "gear":2}
	for item in materials:
		game.add(item, materials[item])
	game.money = 500
	if not await _campaign_town_resident(driver, "bento", ["town", "bento_workshop"]):
		return false
	while _has_enabled_dialogue_button(scene.ui.panel, "Continuar"):
		if not await driver.activate_button("Continuar"):
			return false
	if _has_enabled_dialogue_button(scene.ui.panel, "Responder") and not await driver.activate_button("Responder"):
		return false
	if not await driver.activate_button("Ver a ferraria"):
		return false
	var pieces := {"pickaxe":"Picareta", "sword":"Espada", "protection":"Proteção"}
	for tier in ["Ferro", "Lunar"]:
		for piece in pieces:
			var before: int = game.gear_tier(piece)
			if not await driver.activate_button("%s → %s" % [pieces[piece], tier]) \
					or not _check(game.gear_tier(piece) == before + 1, "A ferraria aplica o tier %s de %s." % [tier, piece]):
				return false
	if not _check(game.money == 0 and game.count("gear") == 0 and game.count("crystal") == 0
			and not game.upgrade_gear("pickaxe") and game.gear_offer("sword").is_empty(),
			"Os custos fecham a conta e o tier lunar impede outra compra."):
		return false
	var legacy: Dictionary = game.pack().duplicate(true)
	legacy.erase("equipment_levels")
	legacy.erase("inventory_order")
	legacy.equipment = 2
	return _check(game.unpack(legacy) and game.gear_tier("pickaxe") == 2
			and game.gear_tier("sword") == 2 and game.gear_tier("protection") == 2
			and game.shortcut_ids()[3] == "pickaxe",
			"Um save com equipamento único conserva seus níveis e seus atalhos iniciais.")

func _tap_inventory_joy(driver: Driver, button: JoyButton) -> void:
	for pressed in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await driver.settle()

func _tap_inventory_touch(driver: Driver, target: Button) -> void:
	var point := root.get_final_transform() * target.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = point
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await driver.settle()

func _activate_inventory_position(driver: Driver, index: int) -> bool:
	var position: Button = driver.main.ui.inventory_view.find_child("Position_%d" % index, true, false)
	if position == null:
		return driver.fail("Posição não encontrada: %d" % index)
	for attempt in range(35):
		if root.gui_get_focus_owner() == position:
			await driver.tap_key(KEY_ENTER)
			return true
		await driver.tap_key(KEY_TAB)
	return driver.fail("O teclado não chegou à posição %d." % index)

func _drag_organized_stack(driver: Driver, origin: Button, target: Button) -> void:
	var start := root.get_final_transform() * origin.get_global_rect().get_center()
	var end := root.get_final_transform() * target.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = start
	motion.global_position = start
	Input.parse_input_event(motion)
	Input.flush_buffered_events()
	var press := InputEventMouseButton.new()
	press.position = start
	press.global_position = start
	press.button_index = MOUSE_BUTTON_LEFT
	press.button_mask = MOUSE_BUTTON_MASK_LEFT
	press.pressed = true
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	await driver.settle()
	for point in [start.lerp(end, 0.5), end]:
		var drag := InputEventMouseMotion.new()
		drag.position = point
		drag.global_position = point
		drag.relative = point - motion.position
		drag.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(drag)
		Input.flush_buffered_events()
		motion = drag
		await driver.settle()
	var release := InputEventMouseButton.new()
	release.position = end
	release.global_position = end
	release.button_index = MOUSE_BUTTON_LEFT
	Input.parse_input_event(release)
	Input.flush_buffered_events()
	await driver.settle()

func _campaign_repair_clovis(driver: Driver, postpone_intro := false) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if game.count("old_chip") == 0:
		if not await driver.travel("farm_house") or not await driver.walk_to_marker("computer",Vector2(18,8)):
			return false
		await driver.tap_key(KEY_E)
		if not await driver.activate_button("Reaproveitar o circuito para Clóvis") or not await driver.travel("farm"):
			return false
	if not await _campaign_gather(driver, "fiber", 6, ["farm", "town", "stone"]) \
			or not await _campaign_gather(driver, "wood", 4, ["town", "farm", "forest"]):
		return false
	if game.count("iron") < 7 or game.count("crystal") < 6:
		if not await driver.travel("stone") or not await _open_aurora_lift(driver, 8) \
				or not await driver.activate_button("Piso 8"):
			return false
		while game.count("iron") < 7:
			if not await _mine_aurora_ore(driver, "iron", false):
				return false
		while game.count("crystal") < 6:
			if not await _mine_aurora_ore(driver, "crystal", false):
				return false
		if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
			return false
	if not await _campaign_town_resident(driver, "bento", ["town", "bento_workshop"]):
		return false
	while _has_enabled_dialogue_button(scene.ui.panel, "Continuar"):
		if not await driver.activate_button("Continuar"):
			return false
	if _has_enabled_dialogue_button(scene.ui.panel, "Responder") and not await driver.activate_button("Responder"):
		return false
	if not await driver.activate_button("Ver a ferraria"):
		return false
	while game.count("iron") < 10:
		var previous: int = game.count("iron")
		if not await driver.activate_button("1 × Minério de ferro — 42 ouros") \
				or not _check(game.count("iron") == previous + 1, "Bento vende o ferro que falta para a segunda engrenagem."):
			return false
	for gear in range(2):
		if not await driver.activate_button("Criar engrenagem • 3 ferros + 2 madeiras") \
				or not _check(game.count("gear") == gear + 1, "A ferraria produz as duas engrenagens."):
			return false
	if not await driver.activate_button("Até logo"):
		return false
	if world.region == "bento_workshop" and not await driver.cross_portal(_portal_named(world, "exit_bento_workshop")):
		return false
	if not await driver.travel("stone") or not await driver.walk_to(ClovisWorkshop.APPROACH[0]) \
			or not await driver.walk_to(ClovisWorkshop.APPROACH[1]) \
			or not await driver.cross_portal(_portal_named(world, "enter_" + ClovisWorkshop.AREA)) \
			or not await driver.walk_to(ClovisWorkshop.BENCH_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Restaurar Clóvis") or not await _record_preview_chapter(driver, 8):
		return false
	if not postpone_intro and not await _campaign_clovis_intro(driver):
		return false
	return await driver.cross_portal(_portal_named(world, "exit_" + ClovisWorkshop.AREA))

func _campaign_clovis_intro(driver: Driver) -> bool:
	var game := root.get_node("Game")
	if not await _speak_to_resident(driver, "clovis") \
			or not _check(_panel_contains(driver.main, "Esse pulso no mostrador é meu?")
				and not game.flag("lineage"), "A primeira conversa preserva a escolha futura com Amélia.") \
			or not await _capture("campanha_10_clovis_desperto") \
			or not await driver.activate_button("Até logo") or not await _record_preview_chapter(driver, 9):
		return false
	print("CAMPAIGN chapters=10 clovis=restored supplies=computer_foraging_mining_and_forge")
	return true

func _campaign_town_resident(driver: Driver, id: String, areas: Array) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	if not await driver.travel("town"):
		return false
	for attempt in range(2):
		var area: String = scene.npc_states.get(id, {}).get("area", "")
		if area in areas:
			if area != "town" and not await driver.cross_portal(_portal_named(world, "enter_" + area)):
				return false
			# A resident can finish a shift while we walk from the square to the door.
			if area != "town" and scene.npc_states.get(id, {}).get("area", "") != area:
				if not await driver.cross_portal(_portal_named(world, "exit_" + area)):
					return false
				continue
			return await _speak_to_resident(driver, id)
		if attempt == 0:
			if not await _sleep(driver) or not await driver.travel("town"):
				return false
			await driver.advance(3.0)
	return driver.fail("O morador %s não apareceu em %s." % [id, areas])

func _campaign_shrines(driver: Driver, alternate := false) -> bool:
	var game := root.get_node("Game")
	if alternate:
		if not await _campaign_restore_echoes(driver) or not await _campaign_restore_waters(driver) \
				or not await _campaign_restore_leaves(driver) or not await driver.travel("stone"):
			return false
		if not _check(game.quest_index == 9 and not game.flag("awake_talk") and game.has_restored_shrines(),
				"Descobrir todos os selos conserva a primeira conversa de Clóvis pendente."):
			return false
		var world: Node = driver.main.world
		if not await driver.walk_to(ClovisWorkshop.APPROACH[0]) or not await driver.walk_to(ClovisWorkshop.APPROACH[1]) \
				or not await driver.cross_portal(_portal_named(world, "enter_" + ClovisWorkshop.AREA)) \
				or not await _campaign_clovis_intro(driver):
			return false
		for chapter in range(10, 13):
			if not await _record_preview_chapter(driver, chapter):
				return false
		if not await driver.cross_portal(_portal_named(world, "exit_" + ClovisWorkshop.AREA)):
			return false
		print("CONTINUITY shrines=echoes_waters_leaves intro=after_seals pact=pending")
	else:
		if not await _campaign_restore_leaves(driver) or not await _campaign_restore_waters(driver) \
				or not await _campaign_restore_echoes(driver):
			return false
	print("CAMPAIGN chapters=13 offerings=earned alternate=%s" % alternate)
	return _check(game.has_restored_shrines(), "As três memórias seguem restauradas no mesmo progresso.")

func _campaign_restore_leaves(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	if not await _campaign_gather(driver, "flower", 2, ["stone", "town", "forest", Leaves.EXTERIOR]) \
			or not await driver.travel(Leaves.EXTERIOR) \
			or not await driver.cross_portal(_portal_named(world, "enter_" + Leaves.AREA)):
		return false
	if not await driver.walk_to(Leaves.NOTES_POS):
		return false
	await driver.tap_key(KEY_E)
	return await driver.activate_button("Voltar ao santuário") \
		and await _use_leaf_control(driver, 1, 2) and await _use_leaf_control(driver, 0, 3) \
		and await _use_leaf_control(driver, 2, 7) and await _use_leaf_control(driver, 3, Leaves.ALL) \
		and await _campaign_shrine_offering(driver, Leaves.ALTAR_POS, "Replantar a nascente", 10, Leaves.AREA)

func _campaign_restore_waters(driver: Driver) -> bool:
	var world: Node = driver.main.world
	var game := root.get_node("Game")
	if not await driver.travel(Waters.EXTERIOR) or not await driver.walk_to(Lakeshore.DECK.end - Vector2(36, 22)):
		return false
	if game.count("fish") < 2 and not await _fish_from_pier(driver):
		return false
	if not await driver.cross_portal(_portal_named(world, "enter_" + Waters.AREA)) \
			or not await driver.walk_to(Waters.METER):
		return false
	await driver.tap_key(KEY_E)
	return await driver.activate_button("Voltar ao santuário") \
		and await _use_water_control(driver, Waters.LEVEL, Waters.LOW) \
		and await _use_water_control(driver, Waters.GATE, Waters.ALL) \
		and await _use_water_control(driver, Waters.LEVEL, Waters.RETURN) \
		and await _campaign_shrine_offering(driver, Waters.ALTAR, "Devolver dois peixes ao viveiro", 11, Waters.AREA)

func _campaign_restore_echoes(driver: Driver) -> bool:
	var world: Node = driver.main.world
	if not await driver.travel(Echoes.EXTERIOR) or not await driver.cross_portal(_portal_named(world, "enter_" + Echoes.AREA)) \
			or not await driver.walk_to(Echoes.INSCRIPTION):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Voltar ao santuário"):
		return false
	for reading: Vector2 in Echoes.READINGS:
		if not await driver.walk_to(reading):
			return false
		await driver.tap_key(KEY_E)
	return await _tap_echo_pedestal(driver, 2, 1) and await _tap_echo_pedestal(driver, 0, 2) \
		and await _tap_echo_pedestal(driver, 1, 3) \
		and await _campaign_shrine_offering(driver, Echoes.ALTAR, "Restaurar a gravação", 12, Echoes.AREA)

func _campaign_shrine_offering(driver: Driver, position: Vector2, action: String, chapter: int, area: String) -> bool:
	var game := root.get_node("Game")
	if not await driver.walk_to(position):
		return false
	await driver.tap_key(KEY_E)
	return await driver.activate_button(action) and await _capture("campanha_%02d_memoria" % (chapter + 1)) \
		and await driver.activate_button("Voltar ao santuário") \
		and (game.quest_index != chapter or await _record_preview_chapter(driver, chapter)) \
		and await driver.cross_portal(_portal_named(driver.main.world, "exit_" + area))

func _campaign_pact(driver: Driver, alternate := false) -> bool:
	var world: Node = driver.main.world
	if not await driver.walk_to(ClovisWorkshop.APPROACH[0]) or not await driver.walk_to(ClovisWorkshop.APPROACH[1]) \
			or not await driver.cross_portal(_portal_named(world, "enter_" + ClovisWorkshop.AREA)) \
			or not await _speak_to_resident(driver, "clovis") or not await driver.activate_button("Vou falar com Amélia") \
			or not await driver.cross_portal(_portal_named(world, "exit_" + ClovisWorkshop.AREA)):
		return false
	var areas := [AmeliaArchive.AREA, AmeliaHome.AREA, "town"] if alternate else [AmeliaArchive.AREA]
	if not await _campaign_town_resident(driver, "amelia", areas) \
			or not await driver.activate_button("Vamos fazer isso juntos") or not await _capture("campanha_14_pacto") \
			or not await driver.activate_button("Até logo") or not await _record_preview_chapter(driver, 13):
		return false
	print("CAMPAIGN chapters=14 pact=accepted_in_person area=%s" % world.region)
	return world.region == "town" or await driver.cross_portal(_portal_named(world, "exit_" + world.region))

func _campaign_epilogue(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	if not await _campaign_town_resident(driver, DoraKitchen.OWNER, [DoraKitchen.AREA]):
		return false
	if _has_enabled_dialogue_button(scene.ui.panel, "Pedir ingredientes do mutirão") \
			and not await driver.activate_button("Pedir ingredientes do mutirão"):
		return false
	if not await driver.activate_button("Até logo"):
		return false
	var provisions: int = game.count("stew")
	if provisions < game.COMMUNITY_PORTIONS:
		if not await driver.walk_to(Vector2(389, 329)):
			return false
		await driver.tap_key(KEY_E)
		for portion: int in range(provisions + 1, game.COMMUNITY_PORTIONS + 1):
			if not await driver.activate_button("Cozinhar Ensopado do vale") \
					or not _check(game.count("stew") == portion, "A porção %d sai do fogão." % portion):
				return false
		await driver.tap_key(KEY_ESCAPE)
	if not await driver.cross_portal(_portal_named(world, "exit_" + DoraKitchen.AREA)) \
			or not await driver.walk_to(TownSquare.TABLE_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	for portion in range(game.COMMUNITY_PORTIONS):
		if not await driver.activate_button("Servir um ensopado") \
				or not _check(game.community_portions_served() == portion + 1, "A mesa conserva a porção %d." % (portion + 1)):
			return false
	if not await _capture("campanha_15_mutirao") or not await driver.activate_button("Voltar à praça") \
			or not await _record_preview_chapter(driver, 14) or not await _sleep(driver):
		return false
	print("CAMPAIGN chapters=15 meal=three_portions")
	if not await _play_final_descent(driver, false) or not await _play_core_restoration(driver, false) \
			or not await _play_celia_homecoming(driver, false):
		return false
	for index in range(18):
		if not _check(game.reward_receipts.has("quest:%d" % index), "O save final tem o recibo do capítulo %d." % (index + 1)):
			return false
	print("CAMPAIGN chapters=18 receipts=18 destination=abyss floor=1")
	return true

func _walk_final_campaign(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	# Earlier chapters, the pact and the recorded elevator stop are fixtures.
	game.quest_index = 13
	game.clovis = true
	for flag: String in ["talk_rony", "clovis", "boss4", "boss8", "lineage", Leaves.SIGNAL, Waters.SIGNAL, Echoes.SIGNAL]:
		game.set_flag(flag)
	game.set_flag(BlueChamber.PHASE_FLAG, BlueChamber.Phase.SENT)
	game.set_flag("deepest", 8)
	game.set_flag(Story.TOOL_MASK, Story.MINE_KIT)
	game.inventory["stew"] = 0
	game.inventory["turnip"] = 3
	game.inventory["herb"] = 2
	if not await _play_community_meal(driver):
		return false
	if not await _play_final_descent(driver):
		return false
	if not await _play_core_restoration(driver):
		return false
	return await _play_celia_homecoming(driver)

func _record_preview_chapter(driver: Driver, index: int) -> bool:
	var game := root.get_node("Game")
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Concluir missão e ler a próxima página"):
		return false
	if not _check(game.quest_index == index + 1 and game.reward_receipts.has("quest:%d" % index),
			"O capítulo %d avança com um recibo." % (index + 1)):
		return false
	return await driver.activate_button("Continuar a jornada")

func _play_community_meal(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("town") or not await driver.walk_to(TownSquare.TABLE_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Uma mesa para todos")
			and not _has_enabled_dialogue_button(scene.ui.panel, "Servir um ensopado"),
			"A mesa aguarda o capítulo do mutirão antes da entrega."):
		return false
	if not await driver.activate_button("Voltar à praça") or not await _record_preview_chapter(driver, 13):
		return false
	if not await _cook_for_community(driver, 1) or not await driver.walk_to(TownSquare.TABLE_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Servir um ensopado"):
		return false
	if not _check(game.community_portions_served() == 1 and game.count("stew") == 0 and not game.quest_ready()
			and _panel_contains(scene, "1 de 3 ensopados") and not _has_enabled_dialogue_button(scene.ui.panel, "Servir um ensopado"),
			"Servir conta na mesa, preserva a missão e bloqueia a entrega sem ensopado."):
		return false
	if not await _capture("02_primeiro_ensopado") or not await driver.activate_button("Voltar à praça"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not _check(game.community_portions_served() == 1 and not game.flag("community"),
			"O primeiro ensopado continua servido após recarregar."):
		return false
	if not await driver.travel("stone") or not await _open_aurora_lift(driver, 8) or not await driver.activate_button("Piso 8"):
		return false
	scene.enemies.clear()
	await driver.advance(0.45)
	var stairs := _portal_named(world, "mine_descend")
	if not await _test_blocked_aurora_descent(driver, stairs, 8, "comunidade reunida"):
		return false
	if not await driver.cross_portal(_portal_named(world, "mine_ascend")) or not await driver.travel("town"):
		return false
	if not await _cook_for_community(driver, 2) or not await driver.walk_to(TownSquare.TABLE_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	for portion in [2, 3]:
		if not await driver.activate_button("Servir um ensopado"):
			return false
		if not _check(game.community_portions_served() == portion and game.count("stew") == (3 - portion),
				"Cada entrega usa só um ensopado e preserva o total."):
			return false
	if not _check(game.quest_ready() and not _has_enabled_dialogue_button(scene.ui.panel, "Servir um ensopado")
			and not game.serve_community_meal(), "A terceira porção conclui a mesa uma vez."):
		return false
	if not await driver.activate_button("Voltar à praça") or not await driver.walk_to(Vector2(1010, 593)):
		return false
	if not await _capture("03_mesa_posta"):
		return false
	return await _record_preview_chapter(driver, 14)

func _cook_for_community(driver: Driver, count: int) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if count == 1:
		game.minutes = 440.0
	if not await driver.walk_to(Vector2(1092, 862)) or not await driver.cross_portal(_portal_named(world, "enter_" + DoraKitchen.AREA)):
		return false
	if count == 1:
		if not await _speak_to_resident(driver, DoraKitchen.OWNER) or not await driver.activate_button("Pedir ingredientes do mutirão"):
			return false
		if not _check(game.count("herb") == 3 and not _has_enabled_dialogue_button(scene.ui.panel, "Pedir ingredientes do mutirão"),
				"Dora repõe só a erva que faltava, com um recibo e sem repetir a entrega."):
			return false
		if not await driver.activate_button("Até logo"):
			return false
	if not await driver.walk_to(Vector2(389, 329)):
		return false
	await driver.tap_key(KEY_E)
	var stew_before: int = game.count("stew")
	for portion in count:
		if not await driver.activate_button("Cozinhar Ensopado do vale"):
			return false
	if not _check(game.count("stew") == stew_before + count, "A cozinha prepara os ensopados pelo fogão."):
		return false
	if count == 1 and not await _capture("01_receita_da_dora"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	return await driver.cross_portal(_portal_named(world, "exit_" + DoraKitchen.AREA))

func _play_final_descent(driver: Driver, isolate: bool = true) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("stone") or not await _open_aurora_lift(driver, 8) or not await driver.activate_button("Piso 8"):
		return false
	for floor in range(8, 12):
		if not _check(world.floor_index == floor, "A descida passa pelo piso %d." % floor):
			return false
		if isolate:
			scene.enemies.clear()
		await driver.advance(0.45)
		if not await driver.cross_portal(_portal_named(world, "mine_descend")):
			return false
	if not _check(world.floor_index == 12 and game.quest_ready(), "Chegar pela escada conclui o marco de chegada ao Núcleo."):
		return false
	var preparation: Dictionary = {}
	for marker: Dictionary in world.interactions:
		if marker.id == AuroraCore.PREPARATION:
			preparation = marker
			break
	if not _check(not preparation.is_empty() and world.walkable(preparation.pos),
			"Há uma bancada acessível perto da escada de retorno.") or not await driver.walk_to(preparation.pos):
		return false
	var health_at_bench: float = game.hp
	await driver.advance(1.5)
	if not _check(world.core_preparation_safe(scene.hero) and not scene.enemies.is_empty()
			and scene.enemies.all(func(enemy: Dictionary) -> bool: return not world.enemy_can_engage(enemy, scene.hero))
			and is_equal_approx(game.hp, health_at_bench),
			"A bancada protege o preparo mesmo com criaturas vivas no piso."):
		return false
	if not await _capture("04a_estacao_no_piso"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Um recado de Rony") and _has_enabled_dialogue_button(scene.ui.panel, "Conferir a mochila"),
			"O recado mostra a saída, as pistas de Clóvis e o acesso à mochila.") or not await _capture("04_bancada_de_preparo"):
		return false
	if not await driver.activate_button("Voltar à passagem"):
		return false
	return await _record_preview_chapter(driver, 15)

func _play_core_restoration(driver: Driver, isolate: bool = true) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var arena: Dictionary = world.guardian_arena
	var guard: Dictionary = {}
	for enemy: Dictionary in scene.enemies:
		if enemy.id == arena.get("guardian_id"):
			guard = enemy
			break
	if not _check(not guard.is_empty(), "O Guardião Descompassado conserva o encontro do piso 12."):
		return false
	if isolate:
		if not await _finish_guardian_duel(driver, guard, arena, 12):
			return false
	elif not await _campaign_guardian(driver, 12):
		return false
	var layout: Dictionary = world.core_layout
	for index in [1, 0, 2]:
		if not await driver.walk_to(layout.stations[index].pos):
			return false
		await driver.tap_key(KEY_E)
	if not _check(game.core_channels() == AuroraCore.ALL_CHANNELS and not game.quest_ready(),
			"A vitória e os condutos preparam a escuta da Raiz-Mãe."):
		return false
	if not await driver.walk_to(layout.approach):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Estabilizar a conexão"):
		return false
	if not _check(game.flag("restored") and game.quest_ready() and not game.flag("home"),
			"Escutar a raiz estabiliza a rede e abre a volta sem decidir o reencontro.") or not await _capture("05_raiz_mae_escuta"):
		return false
	if not await driver.activate_button("Voltar ao piso"):
		return false
	return await driver.cross_portal(_portal_named(world, "mine_ascend"))

func _play_celia_homecoming(driver: Driver, isolate: bool = true) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("town"):
		return false
	if isolate:
		game.minutes = 570.0
		await driver.advance(1.5)
	if not await _campaign_town_resident(driver, "celia", ["town", "celia_house"]) or not _check(
			not _has_enabled_dialogue_button(scene.ui.panel, "Vou abrir as janelas amanhã também")
			and not game.flag("home"), "Célia aguarda o registro da raiz antes de propor o reencontro."):
		return false
	if not await driver.activate_button("Voltar depois") or not await _record_preview_chapter(driver, 16):
		return false
	if not await _speak_to_resident(driver, "celia") or not await _capture("06_pergunta_de_celia") \
			or not await driver.activate_button("Voltar depois"):
		return false
	if not _check(not game.flag("home") and not game.quest_ready(),
			"Adiar deixa a decisão com o jogador."):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	await driver.advance(0.30)
	if not await _speak_to_resident(driver, "celia") or not await driver.activate_button("Vou abrir as janelas amanhã também"):
		return false
	if not _check(game.flag("home") and game.quest_ready() and not scene._abyss_unlocked()
			and _panel_contains(scene, "outra xícara"), "O aceite preserva a baixa no Diário e deixa o Abismo fechado até o fim."):
		return false
	if not await driver.activate_button("Até amanhã"):
		return false
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Concluir missão e ler a próxima página"):
		return false
	if not _check(game.quest_index == 18 and game.reward_receipts.has("quest:17") and scene._abyss_unlocked()
			and _panel_contains(scene, "Não há urgência"), "O epílogo abre o Abismo e entrega a carta com recibo único.") \
			or not await _capture("07_epilogo") or not await driver.activate_button("Ver os créditos da vila"):
		return false
	for id: String in ["Dora", "Rony", "Clóvis"]:
		if not _check(_panel_contains(scene, id) and scene.ui.panel.find_child("VillagePortrait", true, false) != null,
				"Os créditos mostram %s na rotina." % id):
			return false
		if not await _capture("credito_" + id.to_lower()):
			return false
		if not await driver.activate_button("Voltar à carta" if id == "Clóvis" else "Próxima cena"):
			return false
	if not await driver.activate_button("Voltar a Lunavale"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Missões concluídas") or not _check(
			_panel_contains(scene, "Carta de Célia") and game.quest_index == 18,
			"A carta continua no Diário depois de salvar e continuar."):
		return false
	var reward_count: int = game.reward_receipts.size()
	var final_money: int = game.money
	if not await driver.activate_button("Rever o epílogo") or not _check(game.money == final_money
			and game.reward_receipts.size() == reward_count and _panel_contains(scene, "Carta de Célia"),
			"Rever o epílogo mantém o progresso e a recompensa exata."):
		return false
	if not await driver.activate_button("Voltar a Lunavale"):
		return false
	if world.region == "celia_house" and not await driver.cross_portal(_portal_named(world, "exit_celia_house")):
		return false
	if not await driver.travel("stone") or not await driver.cross_portal(_portal_named(world, "enter_endless")):
		return false
	if not _check(world.region == "mine" and world.endless and world.floor_index == 1,
			"O pós-jogo abre a entrada física do Abismo."):
		return false
	return await _capture("08_abismo_aberto")

func _walk_lineage_pact(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	# The repaired Clóvis and all three restorations belong to preceding chapters.
	game.quest_index = 13
	game.clovis = true
	game.set_flag("clovis")
	game.set_flag("boss8")
	game.set_flag("awake_talk")
	game.set_flag(BlueChamber.PHASE_FLAG, BlueChamber.Phase.SENT)
	for seal: String in [Leaves.SIGNAL, Waters.SIGNAL, Echoes.SIGNAL]:
		game.set_flag(seal)
	game.minutes = 585.0

	if not await driver.travel("town") or not await driver.walk_to(Vector2(478, 827)) \
			or not await driver.cross_portal(_portal_named(world, "enter_" + AmeliaArchive.AREA)):
		return false
	if not await _speak_to_resident(driver, "amelia") or not _check(
			not _has_enabled_dialogue_button(scene.ui.panel, "Vamos fazer isso juntos") and not game.quest_ready(),
			"Amélia mantém a conversa normal antes de Clóvis apresentar a pista."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.cross_portal(_portal_named(world, "exit_" + AmeliaArchive.AREA)) \
			or not await driver.travel("stone") or not await driver.walk_to(ClovisWorkshop.APPROACH[0]) \
			or not await driver.walk_to(ClovisWorkshop.APPROACH[1]):
		return false
	if not await driver.cross_portal(_portal_named(world, "enter_" + ClovisWorkshop.AREA)) \
			or not await _speak_to_resident(driver, "clovis"):
		return false
	if not _check(game.flag(game.LINEAGE_LEAD) and not game.flag("lineage") and not game.quest_ready()
			and _panel_contains(scene, "pacto original está no arquivo de Amélia"),
			"Ouvir Clóvis registra a pista e preserva a escolha.") or not await _capture("01_pista_de_clovis"):
		return false
	if not await driver.activate_button("Vou falar com Amélia"):
		return false
	await driver.tap_key(KEY_J)
	if not _check(_panel_contains(scene, "Leia o pacto com Amélia"), "O Diário aponta Amélia após a pista."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.cross_portal(_portal_named(world, "exit_" + ClovisWorkshop.AREA)) or not await driver.travel("town"):
		return false
	game.minutes = 505.0
	if not await driver.walk_to(Vector2(478, 827)) or not await driver.cross_portal(_portal_named(world, "enter_" + AmeliaArchive.AREA)):
		return false
	if not await _speak_to_resident(driver, "amelia") or not _check(_panel_contains(scene, "Se aceitarem, cuidarão juntos"),
			"Amélia apresenta o pacto e os dois caminhos.") or not await _capture("02_escolha_com_amelia"):
		return false
	if not await driver.activate_button("Preciso me preparar primeiro"):
		return false
	if not _check(not game.flag("lineage") and not game.quest_ready() and not game.reward_receipts.has("quest:13"),
			"Adiar preserva a missão e a recompensa pendente."):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not _check(game.flag(game.LINEAGE_LEAD) and game.lineage_pending()
			and world.region == AmeliaArchive.AREA, "Continuar mantém a pista e permite voltar à decisão."):
		return false
	await driver.advance(0.20)
	if not await _speak_to_resident(driver, "amelia") or not await driver.activate_button("Vamos fazer isso juntos"):
		return false
	if not _check(game.quest_ready() and game.quest_index == 13 and not game.flag("community")
			and _panel_contains(scene, "Agora temos seu nome"), "Só a confirmação com Amélia permite registrar o pacto.") \
			or not await _capture("03_pacto_aceito") or not await driver.activate_button("Até logo"):
		return false
	if not await driver.walk_to(AmeliaArchive.RECORDS_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "data da sua decisão"), "O livro passa a registrar a escolha.") \
			or not await _capture("04_pacto_no_livro") or not await driver.activate_button("Fechar o livro"):
		return false
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Concluir missão e ler a próxima página"):
		return false
	return _check(game.current_quest().condition == "meals" and game.reward_receipts.has("quest:13") and not game.accept_lineage(),
		"O Diário paga uma vez e abre a contribuição da vila.")

func _walk_echo_shrine(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	game.quest_index = 12
	AudioServer.set_bus_mute(0, true)
	if not await driver.travel(Echoes.EXTERIOR) or not await driver.walk_to(Echoes.ARRIVAL_OUTSIDE):
		return false
	var entrance := _portal_named(world, "enter_" + Echoes.AREA)
	if not await _capture("01_arco_pedra_clara") or not await driver.cross_portal(entrance):
		return false
	if not _check(world.region == Echoes.EXTERIOR and scene.denied_portal == entrance.id,
			"O arco aguarda o despertar de Clóvis."):
		return false
	game.clovis = true
	game.set_flag("clovis")
	game.set_flag("boss8")
	game.set_flag(BlueChamber.PHASE_FLAG, BlueChamber.Phase.SENT)
	await driver.advance(0.5)
	if not _check(world.region == Echoes.AREA and not game.flag(Leaves.SIGNAL) and not game.flag(Waters.SIGNAL)
			and world._echo_slate != null and world.interior_renderer.texture(Echoes.RESONATOR_ID) != null
			and world.interior_renderer.texture(Echoes.ALTAR_ID) != null, "As galerias abrem antes dos outros dois selos."):
		return false
	if not await _speak_to_resident(driver, "clovis") or not _check(_panel_contains(scene, "intervalos"),
			"Clóvis indica o papel das três galerias.") or not await driver.activate_button("Continuar no santuário"):
		return false
	if not await driver.walk_to(Echoes.INSCRIPTION):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "primeiro o ressonador de um eco") and _panel_contains(scene, "Triângulo · a examinar"),
			"A inscrição dá a ordem em texto.") or not await _capture("02_inscricao_sem_leituras") \
			or not await driver.activate_button("Voltar ao santuário"):
		return false
	if not await _tap_echo_pedestal(driver, 2, 0) or not _check("Falta ler" in scene.ui.toast_label.text
			and not world.walkable(Echoes.DOOR.get_center()), "A porta não cede antes de ler as pistas."):
		return false
	for index in Echoes.READINGS.size():
		if not await driver.walk_to(Echoes.READINGS[index]):
			return false
		await driver.tap_key(KEY_E)
		var count: int = Echoes.ECHO_COUNTS[index]
		var caption := "%s · %d %s" % [Echoes.GLYPHS[index], count, "eco" if count == 1 else "ecos"]
		if not _check(caption in scene.ui.toast_label.text and scene._echo_count == count and scene.elapsed - scene._echo_at < 0.42,
				"O pulso de %s é legendado e aparece junto à pedra." % Echoes.GLYPHS[index]):
			return false
		if index == 0:
			await driver.advance(0.30)
			if not await _capture("03_dois_ecos_do_losango"):
				return false
	if not await driver.walk_to(Echoes.INSCRIPTION):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Losango · 2 ecos") and _panel_contains(scene, "Círculo · 3 ecos")
			and _panel_contains(scene, "Triângulo · 1 eco"), "As três pistas continuam na inscrição.") \
			or not await _capture("04_leituras_registradas") or not await driver.activate_button("Voltar ao santuário"):
		return false
	if not await _tap_echo_pedestal(driver, 2, 1) or not await _tap_echo_pedestal(driver, 1, 0):
		return false
	if not _check("seguem na inscrição" in scene.ui.toast_label.text and Echoes.recorded(game.flags) == Echoes.ALL_READ,
			"Errar volta à primeira nota e preserva as três leituras.") or not await _capture("05_sequencia_reiniciada"):
		return false
	if not await _tap_echo_pedestal(driver, 2, 1):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, Echoes.NAME), "O mapa vincula o santuário a Pedra Clara.") or not await _resume_from_map(driver):
		return false
	if not _check(world.region == Echoes.AREA and Echoes.chord(game.flags) == 1 and AudioServer.is_bus_mute(0),
			"Continuar preserva a primeira resposta e o teste segue sem áudio."):
		return false
	if not await _tap_echo_pedestal(driver, 0, 2) or not await _tap_echo_pedestal(driver, 1, 3):
		return false
	if not await driver.walk_to(Echoes.DOOR.get_center()) or not await _capture("06_porta_aberta") or not await driver.walk_to(Echoes.ALTAR):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Engrenagem 0/1") and not _has_enabled_dialogue_button(scene.ui.panel, "Restaurar a gravação"),
			"A passagem abre sem materiais e o restauro pede a oferta.") or not await driver.activate_button("Voltar ao santuário"):
		return false
	game.add("gear", 2)
	game.add("crystal", 3)
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not _check(world.walkable(Echoes.DOOR.get_center())
			and scene.hero.distance_to(Echoes.ALTAR) <= 8.0, "Continuar no arquivo conserva a porta aberta e a volta."):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Restaurar a gravação"):
		return false
	if not _check(game.flag(Echoes.SIGNAL) and game.count("gear") == 1 and game.count("crystal") == 1
			and _panel_contains(scene, "Chamamos controle de cuidado."), "A memória restaura o arquivo e consome uma única oferta.") \
			or not await _capture("07_memoria_do_colapso") or not await driver.activate_button("Voltar ao santuário"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(not _has_enabled_dialogue_button(scene.ui.panel, "Restaurar a gravação") and game.count("crystal") == 1,
			"Reabrir o arquivo não duplica a oferta.") or not await driver.activate_button("Voltar ao santuário"):
		return false
	if not await driver.cross_portal(_portal_named(world, "exit_" + Echoes.AREA)) \
			or not _check(world.region == Echoes.EXTERIOR and game.last_save_result.success, "A saída volta a Pedra Clara.") \
			or not await _capture("08_ecos_na_superficie"):
		return false
	game.minutes = 610.0
	await driver.advance(7.0)
	if not await driver.cross_portal(_portal_named(world, "enter_" + MaraWorkshop.AREA)):
		return false
	if not await _speak_to_resident(driver, MaraWorkshop.OWNER) or not await driver.activate_button("Conversar sobre o arquivo dos ecos"):
		return false
	if not _check(_panel_contains(scene, Echoes.MARA_RESTORED), "Mara reconhece os novos intervalos do arquivo.") \
			or not await _capture("09_reacao_da_mara") or not await driver.activate_button("Até logo"):
		return false
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Concluir missão e ler a próxima página"):
		return false
	return _check(game.current_quest().condition == "lineage" and game.reward_receipts.has("quest:12"),
		"O Diário passa aos zeladores. Os três selos continuam independentes.")

func _tap_echo_pedestal(driver: Driver, index: int, expected: int) -> bool:
	if not await driver.walk_to(Echoes.CONTROLS[index]):
		return false
	await driver.tap_key(KEY_E)
	var game := root.get_node("Game")
	return _check(Echoes.chord(game.flags) == expected and int(driver.main.world.interior_data.progress) == expected,
		"O salão aplica e salva o passo %d." % expected)

func _walk_water_shrine(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	game.quest_index = 11
	if not await driver.travel(Waters.EXTERIOR) or not await driver.walk_to(Waters.ARRIVAL_OUTSIDE):
		return false
	var entrance := _portal_named(world, "enter_" + Waters.AREA)
	if not await _capture("01_entrada_no_lago") or not await driver.cross_portal(entrance):
		return false
	if not _check(world.region == Waters.EXTERIOR and scene.denied_portal == entrance.id
			and "A comporta permanece imóvel" in scene.ui.toast_label.text, "A entrada ainda apresenta as marcas da água como pista."):
		return false
	# The previous repair is a fixture. The two shrines remain separate on entry.
	game.clovis = true
	game.set_flag("clovis")
	game.set_flag("boss8")
	game.set_flag("talk_iara")
	game.set_flag(BlueChamber.PHASE_FLAG, BlueChamber.Phase.SENT)
	await driver.advance(0.48)
	if not _check(world.region == Waters.AREA and not game.flag(Leaves.SIGNAL)
			and world._water_textures.size() == 2 and world.interior_renderer.texture(Waters.ALTAR_ID) != null,
			"O arco leva ao santuário sem menu, mesmo antes do selo das Folhas."):
		return false
	if not await driver.walk_to(Waters.METER):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Recado de Nara") and _panel_contains(scene, "Volte ao volante"),
			"A régua mostra como recuperar o nível e o flutuante."):
		return false
	if not await _capture("02_regua_de_nara") or not await driver.activate_button("Voltar ao santuário"):
		return false
	if not await _speak_to_resident(driver, "clovis") or not await driver.activate_button("Continuar no santuário"):
		return false
	if not _check(not world.walkable(Waters.FORD.get_center()) and not world.walkable(Waters.FLOAT.get_center()),
			"Pressão inicial bloqueia as duas travessias."):
		return false
	if not await _use_water_control(driver, Waters.LEVEL, Waters.LOW) or not await driver.walk_to(Waters.FORD.get_center()):
		return false
	var before: Vector2 = scene.hero
	await driver.advance(0.42)
	var pushed: float = scene.hero.y - before.y
	if not _check(pushed > 10.0 and world.walkable(scene.hero) and not scene.walking,
			"A correnteza desloca o jogador parado sem animar um passo voluntário."):
		return false
	if not await _capture("03_corrente_no_leito"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, Waters.NAME), "O mapa identifica o santuário sob Lago Sereno.") or not await _resume_from_map(driver):
		return false
	await driver.advance(0.15)
	if not _check(world.region == Waters.AREA and int(world.interior_data.state) == Waters.LOW and world.walkable(scene.hero),
			"Continuar no leito preserva a vazão e a posição transitável."):
		return false
	if not await _use_water_control(driver, Waters.GATE, Waters.ALL) or not await driver.walk_to(Waters.FORD.get_center()):
		return false
	before = scene.hero
	await driver.advance(0.42)
	var reduced: float = scene.hero.y - before.y
	if not _check(reduced > 2.0 and reduced < pushed * 0.6 and not world.walkable(Waters.FLOAT.get_center()),
			"Abrir o retorno desacelera a corrente, com o flutuante ainda baixo."):
		return false
	if not await _capture("04_retorno_com_nivel_baixo"):
		return false
	if not await _use_water_control(driver, Waters.GATE, Waters.LOW) or not await _use_water_control(driver, Waters.LEVEL, 0):
		return false
	if not _check(not world.walkable(Waters.FORD.get_center()), "Voltar a fechar e subir o nível recupera a situação inicial."):
		return false
	if not await _use_water_control(driver, Waters.LEVEL, Waters.LOW) or not await _use_water_control(driver, Waters.GATE, Waters.ALL) \
			or not await _use_water_control(driver, Waters.LEVEL, Waters.RETURN):
		return false
	if not await _use_water_control(driver, Waters.GATE, Waters.RETURN) or not _check(
			"trava a comporta" in scene.ui.toast_label.text, "O registro da ilha trava em pressão alta e conserva a volta."):
		return false
	if not await driver.walk_to(Waters.FLOAT.get_center()):
		return false
	scene.ui._process(scene.ui.toast_timer)
	if not await _capture("05_flutuante_erguido") or not await driver.walk_to(Waters.ALTAR):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Peixes 0/2") and not _has_enabled_dialogue_button(scene.ui.panel, "Devolver dois peixes ao viveiro"),
			"O viveiro aguarda peixes comuns e não completa sem eles."):
		return false
	if not await driver.activate_button("Voltar ao santuário"):
		return false
	game.add("fish", 3)
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	await driver.advance(0.16)
	if not _check(scene.hero.distance_to(Waters.ALTAR) < 8.0 and world.walkable(Waters.FLOAT.get_center()),
			"Continuar do lado leste preserva acesso ao cais."):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Devolver dois peixes ao viveiro"):
		return false
	if not _check(game.count("fish") == 1 and game.flag(Waters.SIGNAL) and game.quest_ready()
			and _panel_contains(scene, "A corrente não pertencia à margem"), "A oferta única revela a memória e conclui o capítulo."):
		return false
	if not await _capture("06_memoria_do_viveiro") or not await driver.activate_button("Voltar ao santuário"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(not _has_enabled_dialogue_button(scene.ui.panel, "Devolver dois peixes ao viveiro")
			and game.count("fish") == 1 and world.interior_data.restored, "Visitar de novo mantém a restauração e o saldo."):
		return false
	if not await driver.activate_button("Voltar ao santuário") or not await driver.cross_portal(_portal_named(world, "exit_" + Waters.AREA)):
		return false
	if not _check(world.region == Waters.EXTERIOR and game.last_save_result.success, "A saída volta à margem do Lago Sereno."):
		return false
	if not await driver.walk_to(Vector2(1290, 550)) or not await _capture("07_retorno_ao_lago"):
		return false
	game.minutes = 735.0
	await driver.advance(7.0)
	for id: String in ["iara", "nara"]:
		if not await _speak_to_resident(driver, id):
			return false
		if not _has_enabled_dialogue_button(scene.ui.panel, "Conversar sobre a água que voltou"):
			if not await driver.activate_button("Responder"):
				return false
		if not await driver.activate_button("Conversar sobre a água que voltou"):
			return false
		var line := Waters.IARA_RESTORED if id == "iara" else Waters.NARA_RESTORED
		if not _check(_panel_contains(scene, line), "Reação de " + id) or not await _capture("08_reacao_" + id):
			return false
		if not await driver.activate_button("Até logo"):
			return false
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Concluir missão e ler a próxima página"):
		return false
	print("WATERS_DRIFT %.2f -> %.2f px / 0.42 s" % [pushed, reduced])
	return _check(game.current_quest().condition == "echoes" and game.reward_receipts.has("quest:11"),
		"O Diário passa para o capítulo dos Ecos.")

func _use_water_control(driver: Driver, position: Vector2, expected: int) -> bool:
	var game := root.get_node("Game")
	if not await driver.walk_to(position):
		return false
	await driver.tap_key(KEY_E)
	return _check(Waters.mask(game.flags) == expected and int(driver.main.world.interior_data.state) == expected,
		"O comando salva e aplica o estado %d." % expected)

func _walk_leaf_shrine(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	game.quest_index = 10
	if not await driver.travel(Leaves.EXTERIOR) or not await driver.walk_to(Leaves.ARRIVAL_OUTSIDE):
		return false
	var portal := _portal_named(world, "enter_" + Leaves.AREA)
	if not await _capture("01_arco_verdelume") or not await driver.cross_portal(portal):
		return false
	if not _check(world.region == Leaves.EXTERIOR and scene.denied_portal == portal.id
			and "O mecanismo repousa" in scene.ui.toast_label.text, "O arco apresenta uma pista enquanto o mecanismo repousa."):
		return false
	# Previously verified repair and materials are prepared outside the puzzle.
	game.clovis = true
	game.set_flag("clovis")
	game.set_flag("boss8")
	game.set_flag(BlueChamber.PHASE_FLAG, BlueChamber.Phase.SENT)
	await driver.advance(0.45)
	if not _check(world.region == Leaves.AREA and world.visual_terrain_renderer.is_valid()
			and world._leaves_textures.size() == 2 and world.interior_renderer.texture(Leaves.ALTAR_ID) != null, "O arco leva ao santuário sem botão intermediário."):
		return false
	if not await driver.walk_to(Leaves.NOTES_POS):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "canteiro e o dreno"), "A inscrição explica as saídas dos registros."):
		return false
	if not await driver.activate_button("Voltar ao santuário") or not await _speak_to_resident(driver, "clovis"):
		return false
	if not _check(_panel_contains(scene, "dreno") and game.preview_resident_positions.get("clovis", {}).get("area") != Leaves.AREA,
			"Clóvis lê a cisterna e mantém o posto de retorno da oficina."):
		return false
	if not await _capture("02_clovis_na_cisterna") or not await driver.activate_button("Continuar no santuário"):
		return false
	if not await _use_leaf_control(driver, 1, 2) or not await _use_leaf_control(driver, 0, 3) or not await _use_leaf_control(driver, 2, 7):
		return false
	if not await driver.walk_to(Vector2(512, 363)):
		return false
	driver.steer(Vector2.UP)
	await driver.advance(0.55)
	driver.release_all()
	if not _check(scene.hero.y > Leaves.BRIDGE.end.y and not world.walkable(Leaves.BRIDGE.get_center())
			and Leaves.branches_watered(Leaves.mask(game.flags)) == 2, "O canal escuro bloqueia a passagem com os canteiros já regados."):
		return false
	scene.ui._process(scene.ui.toast_timer)
	if not await _capture("03_canal_sem_luz") or not await _use_leaf_control(driver, 3, Leaves.ALL):
		return false
	if not await _use_leaf_control(driver, 1, 13) or not _check(not world.walkable(Leaves.BRIDGE.get_center())
			and not game.flag(Leaves.SIGNAL), "Desviar para o dreno recolhe a travessia."):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Santuário das Folhas"), "O mapa identifica a sala vinculada a Verdelume."):
		return false
	if not await _resume_from_map(driver):
		return false
	await driver.advance(0.15)
	if not _check(world.region == Leaves.AREA and int(world.interior_data.state) == 13 and not world.walkable(Leaves.BRIDGE.get_center()),
			"Continuar preserva o desvio e a colisão do canal."):
		return false
	if not await _use_leaf_control(driver, 1, Leaves.ALL) or not await driver.walk_to(Leaves.BRIDGE.get_center()):
		return false
	scene.ui._process(scene.ui.toast_timer)
	if not await _capture("04_ponte_de_raizes") or not await driver.walk_to(Leaves.ALTAR_POS):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Nabos 0/3") and not _has_enabled_dialogue_button(scene.ui.panel, "Replantar a nascente"),
			"O altar conta o que falta e aguarda a oferta."):
		return false
	if not await driver.activate_button("Voltar ao santuário"):
		return false
	game.add("turnip", 5)
	game.add("flower", 4)
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	await driver.advance(0.15)
	if not _check(scene.hero.distance_to(Leaves.ALTAR_POS) < 8.0 and world.walkable(Leaves.BRIDGE.get_center()),
			"Continuar no altar preserva a travessia de volta."):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Replantar a nascente"):
		return false
	if not _check(_panel_contains(scene, "Antes de ordenar, observávamos") and game.flag(Leaves.SIGNAL)
			and world.interior_data.restored and game.quest_ready() and game.count("turnip") == 2 and game.count("flower") == 2,
			"A oferta única restaura o lugar e libera o capítulo."):
		return false
	if not await _capture("05_memoria_restaurada") or not await driver.activate_button("Voltar ao santuário"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(not _has_enabled_dialogue_button(scene.ui.panel, "Replantar a nascente")
			and game.count("turnip") == 2, "Revisitar o altar conserva o saldo."):
		return false
	if not await driver.activate_button("Voltar ao santuário"):
		return false
	scene.ui._process(scene.ui.toast_timer)
	await driver.advance(0.18)
	if not await _capture("06_nascente_replantada") or not await driver.cross_portal(_portal_named(world, "exit_" + Leaves.AREA)):
		return false
	if not _check(world.region == Leaves.EXTERIOR and game.last_save_result.success,
			"A saída a pé devolve o jogador a Verdelume e salva."):
		return false
	if not await _capture("07_retorno_verdelume") or not await driver.walk_to(Vector2(473, 754)) \
			or not await driver.walk_to(Vector2(506, 653)):
		return false
	if not _check(world.region == Leaves.EXTERIOR, "A trilha contorna o vão do arco ao voltar ao viveiro."):
		return false
	game.minutes = 710.0
	for moment in range(28):
		if scene.npc_states.get("flora", {}).get("area") == Leaves.EXTERIOR:
			break
		await driver.advance(0.5)
	if not await _speak_to_resident(driver, "flora"):
		return false
	if _has_enabled_dialogue_button(scene.ui.panel, "Perguntar pela nascente"):
		if not await driver.activate_button("Perguntar pela nascente"):
			return false
	if not await _capture("08_reacao_de_flora"):
		return false
	if not _check(_panel_contains(scene, "As duas margens receberam água"), "Flora percebe a restauração."):
		return false
	if not await driver.activate_button("Até logo"):
		return false
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Concluir missão e ler a próxima página"):
		return false
	return _check(game.current_quest().condition == "water" and game.reward_receipts.has("quest:10"),
		"O Diário registra a Folha e apresenta o capítulo das Águas.")

func _use_leaf_control(driver: Driver, index: int, expected: int) -> bool:
	var game := root.get_node("Game")
	if not await driver.walk_to(Leaves.CONTROL_POINTS[index]):
		return false
	await driver.tap_key(KEY_E)
	return _check(Leaves.mask(game.flags) == expected and int(driver.main.world.interior_data.state) == expected,
		"O registro %d grava e atualiza o estado %d." % [index + 1, expected])

func _walk_verdelume(driver: Driver) -> bool:
	var scene := driver.main
	if not await driver.travel("forest") or not await driver.walk_to(Vector2(164, 549)):
		return false
	if not await _capture("01_trilha_oeste") or not await driver.travel("grove"):
		return false
	var world: Node = scene.world
	var conservatory: Dictionary = {}
	for prop: Dictionary in world.props:
		if prop.get("visual_id") == "verdelume_conservatory":
			conservatory = prop
		if not _check(prop.get("asset", "") not in ["treehouse", "greenhouse", "spring"],
				"Verdelume não carrega as peças antigas."):
			return false
	if not _check(world.visual_terrain_renderer.is_valid() and not conservatory.is_empty(),
			"Terreno e viveiro da expansão carregados."):
		return false
	var foot: Vector2 = conservatory.pos
	if not _check(not world.walkable(foot - Vector2(0, 12)) and world.walkable(foot - Vector2(0, 72)),
			"A base bloqueia o movimento e a projeção do telhado permite passar atrás."):
		return false
	if not await driver.walk_to(foot + Vector2(49, 60)) or not await _capture("02_viveiro"):
		return false
	if not await driver.walk_to(foot - Vector2(0, 72)) or not await _capture("03_atras_do_viveiro"):
		return false
	var shrine := Vector2(384, 736)
	if not _check(world.walkable(shrine - Vector2(0, 41)), "O vão do arco comporta o corpo do jogador."):
		return false
	if not await driver.walk_to(shrine - Vector2(0, 82)):
		return false
	if not await driver.walk_to(shrine + Vector2(0, 19)) or not await _capture("04_santuario"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Santuário das Folhas") and scene.world.region == "grove",
			"A entrada do santuário continua acessível."):
		return false
	if not await driver.activate_button("Voltar"):
		return false
	await driver.tap_key(KEY_M)
	var connections := scene.ui.panel.find_child("MapConnections", true, false) as Label
	if not _check(connections != null and "Leste · Bosque" in connections.text,
			"O mapa mostra a volta pelo leste na região atual."):
		return false
	if not _check(_panel_contains(scene, "viveiro até o Santuário das Folhas"), "O mapa liga o viveiro ao santuário."):
		return false
	if not await _capture("05_mapa"):
		return false
	if not await _resume_from_map(driver):
		return false
	if not _check(scene.world.region == "grove" and scene.hero.distance_to(shrine + Vector2(0, 19)) < 8.0,
			"Continuar restaura a região e o ponto salvo."):
		return false
	return await driver.travel("forest") and await driver.travel("town")

func _walk_e4_market_craft(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var kit := {"copper":1, "wood":7, "fiber":7, "herb":3, "apple":4, "crystal":1}
	for item: String in kit:
		game.add(item, kit[item])
	if not await _campaign_town_resident(driver, "bento", ["town", "bento_workshop"]):
		return false
	while _has_enabled_dialogue_button(scene.ui.panel, "Continuar"):
		if not await driver.activate_button("Continuar"):
			return false
	if _has_enabled_dialogue_button(scene.ui.panel, "Responder") and not await driver.activate_button("Responder"):
		return false
	var shop := "Ver a ferraria" if _has_enabled_dialogue_button(scene.ui.panel, "Ver a ferraria") else "Ver mercadorias e serviços"
	var money: int = game.money
	if not await driver.activate_button(shop) or not await driver.activate_button("1 × Minério de cobre — 24 ouros"):
		return false
	if not _check(game.money == money - 24 and game.count("copper") == 2, "O preço da ferraria corresponde à transação."):
		return false
	if not await driver.activate_button("Fundir chapa de cobre") or not await driver.activate_button("Até logo"):
		return false
	if not _check(game.count("copper_fitting") == 1 and game.count("copper") == 0,
			"A fundição usa o cobre adquirido."):
		return false
	if not await driver.travel("marsh") or not await driver.cross_portal(_portal_named(scene.world, "enter_" + DaviWorkshop.AREA)):
		return false
	if not await driver.walk_to(DaviWorkshop.CRAFT_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	for label: String in ["Fabricar banco de carvalho", "Fabricar tapete trançado", "Fabricar luminária de cobre"]:
		if not await driver.activate_button(label):
			return false
	if not _check(game.count("copper_fitting") == 0 and game.count("wood_bench") == 1
			and game.count("woven_rug") == 1 and game.count("copper_lamp") == 1,
			"A oficina produz as três peças e usa a chapa na luminária."):
		return false
	if not await driver.activate_button("Voltar à oficina") \
			or not await driver.cross_portal(_portal_named(scene.world, "exit_" + DaviWorkshop.AREA)) \
			or not await driver.travel("farm") or not await driver.travel("farm_house") \
			or not await driver.walk_to(Vector2(528, 356)):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Compota de maçã") or not await driver.activate_button("Cozinhar Compota de maçã"):
		return false
	var apple: int = game.count("apple")
	var herbs: int = game.count("herb")
	if not _check(apple == 2 and game.count("apple_compote") == 1 and not game.craft("apple_compote", 2)
			and game.count("apple") == apple and game.count("herb") == herbs,
			"O lote recusado não consome ingredientes."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	game.hp = 20.0
	game.energy = 20.0
	game.hunger = 20.0
	return _check(game.eat("apple_compote") and game.hp == 60.0 and game.energy == 60.0 and game.hunger == 60.0,
		"A compota entrega os efeitos indicados na cozinha.") and _audit_market_prices()

func _audit_market_prices() -> bool:
	var costs := {}
	for seller: String in ["nilo", "flora", "iara", "bento", "mara", "dora"]:
		for offer: Array in MarketOffers.for_resident(seller):
			var unit: float = float(offer[2]) / int(offer[1])
			costs[offer[0]] = minf(unit, costs.get(offer[0], INF))
			if not _check(unit >= float(MarketContent.ITEMS[offer[0]].price), "Revenda não supera a compra de %s." % offer[0]):
				return false
	# Relax the cost of crafted inputs to include every affordable chain of vendors.
	for _pass_index in MarketRecipes.ids().size():
		for id: String in MarketRecipes.ids():
			var recipe := MarketRecipes.definition(id)
			var total := 0.0
			for ingredient: String in recipe.ingredients:
				total += float(costs.get(ingredient, INF)) * int(recipe.ingredients[ingredient])
			var unit := total / int(recipe.output_amount)
			if not _check(unit >= float(MarketContent.ITEMS[recipe.output_item].price),
					"A cadeia comprada de %s não gera arbitragem." % recipe.output_item):
				return false
			costs[recipe.output_item] = minf(unit, costs.get(recipe.output_item, INF))
	return true

func _walk_home_decor(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	if not _audit_home_decor_clearance(scene.world):
		return false
	for item: String in HomeDecor.PIECES:
		game.add(item)
	game.money = 500
	game.add("wood", 26)
	game.add("stone", 12)
	game.add("fish")
	game.set_flag("boss4")
	if not _check(game.adopt_pet(), "A segunda casa abre com o acolhimento de Lume."):
		return false
	if not await driver.travel("farm_house") or not await driver.walk_to(Vector2(568, 540)):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Reformar casa") or not await driver.activate_button("Reformar casa"):
		return false
	if not _check(game.house_level == 2 and scene.world.walkable(Vector2(647, 193)), "As duas reformas abrem sala e escritório."):
		return false
	if not await driver.activate_button("Organizar móveis") or not await driver.activate_button("Lado oeste da sala") \
			or not await driver.activate_button("Colocar Banco de carvalho"):
		return false
	if not await driver.activate_button("Escritório ao norte") or not await driver.activate_button("Colocar Luminária de cobre"):
		return false
	var bench: Vector2 = HomeDecor.SLOTS.farm_house.west_wall.at
	if not _check(not scene.world.walkable(bench - Vector2(0, 4)) and game.count("wood_bench") == 0
			and scene.world.props.any(func(prop: Dictionary) -> bool: return prop.get("id") == "decor_study"),
			"O banco bloqueia apenas a base e a luminária ocupa o escritório."):
		return false
	if not await driver.activate_button("Voltar ao cômodo") or not await driver.walk_to_marker("computer",Vector2(0,8)):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Ligar o computador") or not await driver.activate_button("Guardar a lembrança"):
		return false
	if not _check(game.flag("e2_computer_memory"), "O computador continua acessível e registra a lembrança."):
		return false
	if not await driver.travel("farm") or not await driver.travel("marsh") \
			or not await driver.cross_portal(_portal_named(scene.world, "enter_marsh_house")):
		return false
	if not await driver.walk_to(HomeDecor.MARKERS.marsh_house):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Canto junto aos juncos") or not await driver.activate_button("Colocar Tapete trançado"):
		return false
	if not _check(scene.world.walkable(HomeDecor.SLOTS.marsh_house.reed_corner.at)
			and scene.world.walkable(Vector2(670, 520)), "O tapete deixa livres o piso e a passagem para Lume."):
		return false
	if not await driver.activate_button("Voltar ao cômodo"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	if not _check(game.home_decor.farm_house.study == "copper_lamp" and game.home_decor.marsh_house.reed_corner == "woven_rug",
			"Continuar mantém as duas casas e os encaixes distintos."):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Canto junto aos juncos") or not await driver.activate_button("Guardar Tapete trançado"):
		return false
	if not _check(game.count("woven_rug") == 1 and not game.home_decor.has("marsh_house"),
			"Guardar a peça devolve uma única unidade à mochila."):
		return false
	return await driver.activate_button("Voltar ao cômodo") and await driver.travel("marsh")

func _audit_home_decor_clearance(world: Node) -> bool:
	for layout: Array in [["farm_house", 0], ["farm_house", 1], ["farm_house", 2], ["marsh_house", 0]]:
		var plan: Dictionary = world.build_interior_plan(layout[0], layout[1])
		var slots := HomeDecor.slots_for(layout[0], layout[1])
		var full := {}
		for id: String in slots:
			for item: String in HomeDecor.PIECES:
				if not _check(HomeDecor.can_install(plan, slots[id], item), "%s aceita %s no encaixe %s." % [layout[0], item, id]):
					return false
			full[id] = "wood_bench"
		var furnished := HomeDecor.furnish(plan, full, layout[1])
		var reached := _sample_home_paths(furnished)
		for marker: Dictionary in furnished.markers:
			if not _check(reached.has(Vector2i(marker.pos.snapped(Vector2(8, 8)))),
					"Os bancos deixam caminho livre para %s." % marker.label):
				return false
		for portal: Dictionary in furnished.portals:
			var center: Vector2 = portal.trigger.get_center()
			if not _check(reached.has(Vector2i(center.snapped(Vector2(8, 8)))), "A saída continua alcançável pelo interior."):
				return false
	return true

func _sample_home_paths(plan: Dictionary) -> Dictionary:
	var first := Vector2i(plan.spawn.snapped(Vector2(8, 8)))
	var queue: Array[Vector2i] = [first]
	var reached := {first:true}
	var cursor := 0
	while cursor < queue.size():
		var from := queue[cursor]
		cursor += 1
		for offset: Vector2i in [Vector2i(8, 0), Vector2i(-8, 0), Vector2i(0, 8), Vector2i(0, -8)]:
			var point := from + offset
			if not reached.has(point) and HomePlan.walkable(plan, Vector2(point)):
				reached[point] = true
				queue.append(point)
	return reached

func _walk_field_exhibits(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	for species: String in ["bug_borboleta_manteiga", "bug_borboleta_nabo", "bug_vagalume_lago"]:
		if not game.catch_insect_result("collection-test-" + species, species).success:
			return false
	for species: String in ["fish_lambari_cobre", "fish_carpa_espelho", "fish_bagre_barro", "fish_cascudo_junco"]:
		if not game.fishing_result(species, "collection-test-" + species).success:
			return false
	game.add("relic")
	if not game.sell("fish", game.count("fish")) or not game.sell("butterfly", game.count("butterfly")):
		return false
	await driver.tap_key(KEY_I)
	if not await driver.activate_button("Coleções"):
		return false
	if not _check(_panel_contains(scene, "Lambari-de-cobre") and not _panel_contains(scene, "Peixe-lanterna lunar")
			and _panel_contains(scene, "Arquivo de Amélia"), "O caderno conserva encontros vendidos e dá pistas de busca."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_I)
	if not await driver.travel("town") or not await driver.cross_portal(_portal_named(scene.world, "enter_" + AmeliaArchive.AREA)):
		return false
	if not await driver.walk_to(FieldExhibits.APPROACH):
		return false
	await driver.tap_key(KEY_E)
	var before: int = game.money
	for series: String in FieldExhibits.SERIES:
		if not await driver.activate_button("Expor " + FieldExhibits.SERIES[series].title):
			return false
	if not _check(game.money == before + 320 and game.count("relic") == 0 and int(game.collection.relic) == 1
			and not game.archive_exhibit("memory").success, "As três exposições pagam uma vez e a vitrine recebe a peça."):
		return false
	await driver.activate_button("Voltar ao arquivo")
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	await driver.tap_key(KEY_E)
	return _check(_panel_contains(scene, "Em exposição no arquivo.") and game.money == before + 320
			and game.reward_receipts.has(FieldExhibits.receipt("wings")),
		"Continuar preserva as exposições e os pagamentos.")

func _walk_insect_escape(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	game.set_flag(Story.TOOL_MASK, 1 << 6)
	scene.world.bugs = [{"id":"insect-flight-test", "kind":"butterfly", "phase":0.0,
		"pos":scene.hero + Vector2(62, 0),
		"species":{"id":"bug_borboleta_manteiga", "category":"butterfly", "time":"any", "weather":"any"}}]
	var bug: Dictionary = scene.world.bugs[0]
	driver.press_key(KEY_SHIFT)
	driver.press_key(KEY_D)
	await driver.advance(0.34)
	driver.release_all()
	if not _check(bug.has("flight_target") and not game.removed.has(bug.id)
			and scene.particles.any(func(mark: Dictionary) -> bool: return mark.text == "Assustou!"),
			"Correr até o inseto provoca fuga legível e preserva o alvo."):
		return false
	await driver.advance(1.1)
	if not _check(scene.insect_available(bug) and scene.bug_position(bug).distance_to(bug.pos) > 45.0,
			"O inseto pousa mais adiante e continua disponível."):
		return false
	var stop: Vector2 = scene.hero
	var wall := Rect2(stop + Vector2(15, -18), Vector2(8, 36))
	scene.world.obstacles.append(wall)
	scene.world.bugs = [{"id":"insect-behind-wall", "kind":"butterfly", "phase":0.0,
		"pos":stop + Vector2(32, 0),
		"species":{"id":"bug_borboleta_manteiga", "category":"butterfly", "time":"any", "weather":"any"}}]
	await driver.tap_key(KEY_7)
	await driver.mouse_click_world(stop + Vector2(32, 0))
	await driver.advance(0.45)
	return _check(not game.removed.has("insect-behind-wall")
			and scene.particles.any(func(mark: Dictionary) -> bool: return mark.text == "Rede vazia"),
			"Ouse o gesto junto à parede: a rede fica vazia e o alvo continua vivo.")

func _walk_insect_shifts(driver: Driver) -> bool:
	if not await driver.travel("lake"):
		return false
	var scene := driver.main
	var game := root.get_node("Game")
	game.minutes = 720
	var assigned := {}
	var fireflies := 0
	for insect: Dictionary in scene.world.bugs:
		var species: Dictionary = scene.bug_species(insect)
		assigned[insect.id] = species.id
		if species.id == "bug_vagalume_lago":
			fireflies += 1
			if not _check(not scene.insect_available(insect), "O vaga-lume aguarda o anoitecer."):
				return false
	if not _check(fireflies > 0 and fireflies < assigned.size(), "Lago tem borboletas e vaga-lumes."):
		return false
	game.minutes = 1200
	for insect: Dictionary in scene.world.bugs:
		if not _check(scene.insect_available(insect) and scene.bug_species(insect).id == assigned[insect.id],
				"A mudança de horário preserva a espécie de cada inseto."):
			return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	for insect: Dictionary in scene.world.bugs:
		if not _check(scene.insect_available(insect) and scene.bug_species(insect).id == assigned.get(insect.id),
				"A recarga conserva as espécies disponíveis à noite."):
			return false
	return _check(scene.world.bugs.size() == assigned.size(), "A recarga preserva o mesmo conjunto de insetos.")

func _walk_fishing_conditions(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var states := {
		"lake": {
			"day": ["fish_lambari_cobre", "fish_carpa_espelho", "fish_acara_vidro"],
			"night": ["fish_lambari_cobre", "fish_lanterna_lunar", "fish_acara_vidro", "fish_traira_sereno"],
		},
		"marsh": {
			"day": ["fish_bagre_barro", "fish_cascudo_junco", "fish_folha_brejo"],
			"night": ["fish_bagre_barro", "fish_enguia_fita"],
		},
	}
	for region in states:
		if not await driver.travel(region):
			return false
		for day in [1, 4, 15, 29, 43]:
			game.day = day
			for period in ["day", "night"]:
				game.minutes = 720 if period == "day" else 1200
				var expected: Array = states[region][period].duplicate()
				if region == "lake" and period == "day" and game.season_index() == 0:
					expected.append("fish_pirapitinga_ipe")
				if region == "marsh" and game.season_index() == 2:
					expected.append("fish_piaba_ambar")
				if region == "marsh" and game.is_raining():
					expected.append("fish_douradinho_chuva")
				var actual := []
				for species: Dictionary in scene.eligible_species(true):
					if species.id not in actual:
						actual.append(species.id)
				actual.sort()
				expected.sort()
				if not _check(actual == expected, "%s • %s • dia %d: espécies conforme o caderno." % [region, period, day]):
					return false
	var cast: AudioStreamWAV = scene.music._sounds.get("fishing_cast")
	var nibble: AudioStreamWAV = scene.music._sounds.get("fishing_nibble")
	var bite: AudioStreamWAV = scene.music._sounds.get("fishing_bite")
	return _check(cast != null and nibble != null and bite != null
			and nibble.get_length() < cast.get_length() and cast.get_length() < bite.get_length(),
			"Lançamento, beliscada e fisgada têm sinais sonoros próprios.")

func _walk_lakeshore(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var bait_test := "--herbal-bait" in OS.get_cmdline_user_args()
	if not await driver.travel("town") or not await driver.walk_to(Vector2(1398, 542)):
		return false
	if not await _capture("01_saida_leste") or not await driver.travel("lake"):
		return false
	var world: Node = scene.world
	var shop: Dictionary = {}
	for prop: Dictionary in world.props:
		if prop.get("visual_id") == Lakeshore.FISHING_SHOP:
			shop = prop
		if not _check(prop.get("asset", "") not in ["bridge", "home_1", "house", "ruins_arch"],
				"O lago carrega o conjunto visual da expansão."):
			return false
	if not _check(not shop.is_empty() and world.visual_terrain_renderer.is_valid() and world.decks == [Lakeshore.DECK],
			"O píer desenhado e a superfície transitável usam a mesma extensão."):
		return false
	var foot: Vector2 = shop.pos
	if not _check(not world.walkable(foot - Vector2(0, 10)) and world.walkable(foot - Vector2(0, 57)),
			"A cobertura da banca não estende a área sólida."):
		return false
	if not await driver.walk_to(Vector2(532, 471)) or not await _capture("02_redes"):
		return false
	if not await driver.walk_to(foot + Vector2(-32, 68)) or not await _capture("03_banca"):
		return false
	if not await _borrow_rod(driver):
		return false
	var herb_count: int = game.count("herb")
	if bait_test:
		game.set_flag(scene.HERBAL_BAIT_FLAG)
		if not await driver.walk_to(Vector2(532, 471)):
			return false
		await driver.tap_key(KEY_6)
		await driver.mouse_click_world(scene.hero + Vector2.LEFT * 65)
		await driver.advance(0.7)
		if not _check(game.flag(scene.HERBAL_BAIT_FLAG) and game.count("herb") == herb_count and scene.fishing == null,
				"Escolher isca e ensaiar longe da água conserva as ervas."):
			return false
	var casting_spot := Vector2(1220, 666)
	var beside_pier := Vector2(1220, 704)
	if not _check(world.water_at(casting_spot) and world.walkable(casting_spot)
			and world.water_at(beside_pier) and not world.walkable(beside_pier),
			"O jogador cruza a água pelo piso do píer."):
		return false
	if not _check(not world.water_at(Vector2(1728, 688)) and not world.walkable(Vector2(1728, 688)),
			"A continuação visual da água não amplia o mapa jogável."):
		return false
	if not await driver.walk_to(casting_spot) or not await _capture("04_pier"):
		return false
	if not await _fish_from_pier(driver):
		return false
	if bait_test and not _check(game.count("herb") == herb_count - 1,
			"Um lançamento com isca gasta uma única erva."):
		return false
	if not await driver.walk_to(Vector2(1280, 492)) or not await _capture("06_santuario"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Santuário das Águas"), "O santuário mantém sua interação."):
		return false
	if not await driver.activate_button("Voltar"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "O Santuário das Águas fica ao norte do píer."),
			"O mapa relaciona os marcos da margem."):
		return false
	if not await _capture("07_mapa"):
		return false
	if not await _resume_from_map(driver):
		return false
	if bait_test and not _check(game.flag(scene.HERBAL_BAIT_FLAG) and game.count("herb") == herb_count - 1,
			"Continuar recupera a escolha de isca e o estoque."):
		return false
	if not _check(scene.world.region == "lake" and scene.has_tool_slot(5) and game.count("fish") == 2,
			"Continuar mantém a região, a vara e os peixes da incursão."):
		return false
	game.minutes = 20.0 * 60.0
	if not await driver.walk_to(casting_spot) or not await _capture("08_lago_ao_anoitecer"):
		return false
	return await driver.travel("town")

func _walk_woods(driver: Driver) -> bool:
	var scene := driver.main
	if not await driver.travel("forest") or not await driver.walk_to(Vector2(800, 230)):
		return false
	var world: Node = scene.world
	if not _check(world.walkable(Vector2(800, 318)) and not world.walkable(Vector2(835, 318)),
			"O vão passa entre os apoios sólidos do arco."):
		return false
	if not await driver.walk_to(Vector2(800, 353)) or not await _capture("01_arco_norte"):
		return false
	if not _check(not world.walkable(Woods.TREE_FOOT - Vector2(0, 6))
			and world.walkable(Woods.TREE_FOOT - Vector2(0, 72))
			and not world.walkable(Woods.TRAILPOST)
			and not world.walkable(Vector2(-25, 544)),
			"Tronco, copa e cenário além da borda mantêm contatos distintos."):
		return false
	if not await driver.walk_to(Woods.FORK + Vector2(0, 37)) or not await _capture("02_encruzilhada"):
		return false
	if not await driver.walk_to(Woods.TREE_FOOT - Vector2(0, 72)) or not await _capture("03_copa"):
		return false
	if not await _speak_to_resident(driver, "lia") or not await driver.activate_button("Pegar a rede"):
		return false
	if not _check(scene.has_tool_slot(6), "Lia entrega a rede na clareira."):
		return false
	if not await driver.walk_to(Vector2(168, 546)) or not await _capture("04_verdelume"):
		return false
	if not await driver.travel("grove") or not await driver.travel("forest"):
		return false
	if not await driver.walk_to(Vector2(1415, 546)) or not await _capture("05_brejo"):
		return false
	if not await driver.travel("marsh") or not await _speak_to_resident(driver, "rony"):
		return false
	if not _check(root.get_node("Game").flag("talk_rony"), "O caminho leste leva à conversa com Rony no brejo."):
		return false
	if not await driver.activate_button("Até logo") or not await driver.travel("forest"):
		return false
	if not await driver.walk_to(Woods.FORK):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Na figueira, siga a trilha sob o arco")
			and _panel_contains(scene, "Norte · Lunavale") and _panel_contains(scene, "Oeste · Verdelume")
			and _panel_contains(scene, "Leste · Brejo Manso"), "O mapa identifica as três saídas."):
		return false
	if not await _capture("06_mapa") or not await _resume_from_map(driver):
		return false
	if not _check(scene.world.region == "forest" and scene.has_tool_slot(6) and scene.hero.distance_to(Woods.FORK) < 8.0,
			"Continuar conserva a posição no bosque e a rede."):
		return false
	return await driver.travel("town")

func _walk_marsh(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var test_cottage := "--ema" in OS.get_cmdline_user_args()
	if not await driver.travel("lake") or not await _borrow_rod(driver):
		return false
	if not await driver.travel("marsh") or not await driver.walk_to(Vector2(220, 549)):
		return false
	if not await _capture("01_entrada") or not await _speak_to_resident(driver, "rony"):
		return false
	if not _check(game.flag("talk_rony"), "A patrulha mantém a pista de Rony."):
		return false
	if not await driver.activate_button("Até logo") or not await _capture("02_patrulha"):
		return false
	var world: Node = scene.world
	var casting_spot := Vector2(1225, 705)
	var beside_pier := Vector2(1225, 749)
	if not _check(world.decks == [Marsh.DECK] and world.water_at(casting_spot) and world.walkable(casting_spot)
			and world.water_at(beside_pier) and not world.walkable(beside_pier),
			"O piso do Remanso sustenta o jogador sobre a água."):
		return false
	if not _check(not world.walkable(Marsh.DECK_LANTERN), "A base da lanterna tem contato próprio."):
		return false
	if not await driver.walk_to(casting_spot) or not await _capture("03_remanso"):
		return false
	if not await _fish_from_pier(driver, Marsh.DECK):
		return false
	var front := Vector2(1216, 447)
	if test_cottage:
		game.minutes = 540.0
		var nav_world: Node2D = scene._village_routines.geometry["marsh"]
		if not _check(_portal_named(nav_world, "enter_marsh_house").is_empty()
				and scene.npc_states.ema.area == "marsh", "Ema atende do lado de fora antes da adoção."):
			return false
		if not await _speak_to_resident(driver, "ema") or not await _capture("06_ema_antes_da_adocao"):
			return false
		if not await driver.activate_button("Até logo"):
			return false
	if not await driver.walk_to(front) or not await _capture("06_casa_das_mares"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Casa das Marés") and not game.pet, "A primeira visita apresenta Lume."):
		return false
	# Stage gathered wood and then the completed guardian to exercise the lock
	# and adoption independently. The fish came from the Remanso.
	game.inventory["wood"] = 6
	if not await driver.activate_button("Reparar o abrigo e acolher Lume"):
		return false
	if not _check(not game.pet and game.count("wood") == 6 and game.count("fish") == 2
			and _portal_named(world, "enter_marsh_house").is_empty()
			and not _portal_named(world, "enter_" + RonyShelter.AREA).is_empty(),
			"A porta permanece fechada e os materiais permanecem na mochila antes do guardião."):
		return false
	game.set_flag("boss4")
	if not await driver.activate_button("Reparar o abrigo e acolher Lume"):
		return false
	if not _check(game.pet and game.count("wood") == 0 and game.count("fish") == 1
			and game.count("pet_token") == 1 and world.decks == [Marsh.DECK],
			"A adoção paga uma vez e a reconstrução preserva a passarela."):
		return false
	if test_cottage:
		return await _walk_tidal_cottage(driver)
	if not await driver.activate_button("Continuar explorando") or not await driver.travel("marsh_house"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Casa das Marés") and _panel_contains(scene, "Volte ao bosque pelo oeste."),
			"O mapa situa a casa no Brejo Manso."):
		return false
	if not await _capture("07_mapa") or not await _resume_from_map(driver):
		return false
	if not _check(scene.world.region == "marsh_house" and game.pet and game.count("fish") == 1,
			"A Casa das Marés e Lume persistem depois de recarregar."):
		return false
	await driver.advance(0.4)
	if not await driver.travel("marsh"):
		return false
	game.minutes = 1200.0
	if not await driver.walk_to(casting_spot):
		return false
	if not capture_dir.is_empty():
		await create_timer(5.0).timeout
	if not await _capture("08_lanternas"):
		return false
	return await driver.travel("forest")

func _walk_lume(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("marsh") or not _check(
			world.walkable(Lume.TRAIL_SITE) and world.walkable(Lume.SCENT_STANCE) and not scene.lume_feet().is_finite(),
			"O musgo é alcançável e Lume fica ausente antes da adoção."):
		return false
	if "--lume-cache-solo" in OS.get_cmdline_user_args():
		return await _collect_lume_trail(driver)
	game.set_flag("boss4")
	game.add("wood", 6)
	game.add("fish", 1)
	if not await driver.walk_to(Vector2(1216, 447)):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Reparar o abrigo e acolher Lume") \
			or not await driver.activate_button("Continuar explorando") \
			or not await driver.walk_to(Vector2(1167, 467)) \
			or not await driver.travel(TidalCottage.AREA):
		return false
	if not _check(game.pet and game.count("pet_token") == 1, "O laço continua ligado à adoção da Casa das Marés."):
		return false
	if not await driver.walk_to(Vector2(670, 520)):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Deixar Lume em casa"):
		return false
	await driver.advance(1.0)
	if not _check(game.flag(Lume.HOME_FLAG) and scene.lume_feet().distance_to(Lume.REST_STANCE) < 3.0,
			"Lume repousa perto da cesta a pedido do jogador."):
		return false
	if not await _capture("01_perto_da_cesta") or not await driver.travel("marsh"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	await driver.advance(0.32)
	if not _check(game.pet and game.flag(Lume.HOME_FLAG) and not scene.lume_feet().is_finite(),
			"Continuar preserva a adoção e a escolha de ficar em casa."):
		return false
	if not await driver.walk_to(Vector2(1167, 467)) or not await driver.travel(TidalCottage.AREA) \
			or not await driver.walk_to(Vector2(670, 520)):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Chamar Lume para acompanhar") or not await driver.travel("marsh"):
		return false
	await driver.advance(0.25)
	var exit_position: Vector2 = scene.lume_feet()
	if not await driver.walk_to(Vector2(1062, 556)):
		return false
	await driver.advance(0.35)
	if not _check(not game.flag(Lume.HOME_FLAG) and world.walkable(scene.lume_feet())
			and scene.lume_feet().distance_to(exit_position) > 42.0, "Lume percorre a passarela com o jogador."):
		return false
	if not await _capture("02_na_passarela"):
		return false
	if not await driver.walk_to(Lume.TRAIL_SITE + Vector2(-62, 14)):
		return false
	await driver.advance(1.5)
	if not _check(scene._lume.sniffing and scene.lume_feet().distance_to(Lume.SCENT_STANCE) <= 2.5
			and not game.reward_receipts.has(Lume.TRAIL_RECEIPT), "Lume se aproxima do musgo e aponta a pista sem recolher o item."):
		return false
	if not await _capture("03_farejando"):
		return false
	return await _collect_lume_trail(driver)

func _collect_lume_trail(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var objects: int = game.count("relic")
	var money: int = game.money
	if not await driver.walk_to(Lume.TRAIL_SITE):
		return false
	await driver.tap_key(KEY_E)
	if not _check(game.count("relic") == objects + 1 and game.reward_receipts.has(Lume.TRAIL_RECEIPT)
			and game.money == money and game.last_save_result.success, "Examinar a pista recolhe uma única relíquia e salva o recibo."):
		return false
	if not await _capture("04_reliquia_recolhida"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	await driver.advance(0.2)
	await driver.tap_key(KEY_E)
	return _check(game.count("relic") == objects + 1 and game.reward_receipts.has(Lume.TRAIL_RECEIPT)
		and not scene._lume.sniffing, "Recarregar conserva o saque único e encerra o sinal do musgo.")

func _walk_tidal_cottage(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	var nav_world: Node2D = scene._village_routines.geometry["marsh"]
	var entrance := _portal_named(world, "enter_marsh_house")
	if not await driver.activate_button("Continuar explorando") or not await driver.walk_to(Vector2(1167, 467)):
		return false
	if not _check(not entrance.is_empty() and entrance == _portal_named(nav_world, "enter_marsh_house"),
			"A adoção libera o mesmo batente para Ema e para o jogador no mapa ativo."):
		return false
	if not await _observe_resident_crossing(driver, "ema", entrance) or not await _capture("07_soleira"):
		return false
	if not await driver.cross_portal(entrance):
		return false
	var behind := TidalCottage.CABINET_FOOT - Vector2(0, 45)
	if not _check(world.region == TidalCottage.AREA and world.walkable(behind)
			and not world.walkable(TidalCottage.CABINET_FOOT - Vector2(0, 10))
			and not world.walkable(TidalCottage.BASKET_FOOT - Vector2(0, 8))
			and world.walkable(TidalCottage.BED_CHECK),
			"O armário e a cesta têm base sólida e espaço livre para o jogador e Ema."):
		return false
	if not await driver.walk_to(behind) or not await driver.walk_to(Vector2(480, 430)):
		return false
	await driver.advance(3.0)
	if not _check(scene.npc_states.ema.pos.distance_to(TidalCottage.FOLDING) < 1.0,
			"Ema chega a pé ao armário.") or not await _capture("08_interior"):
		return false
	if not await driver.walk_to(Vector2(670, 520)):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "O canto de Lume"), "A cesta original abre o cantinho de Lume."):
		return false
	if not await _capture("09_cesta") or not await driver.activate_button("Ficar por perto"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Casa das Marés"), "O mapa identifica o interior."):
		return false
	if not await _resume_from_map(driver):
		return false
	await driver.advance(0.1)
	if not _check(scene.npc_states.get("ema", {}).get("area", "") == TidalCottage.AREA and world.region == TidalCottage.AREA
			and game.pet and game.count("fish") == 1, "Continuar preserva Ema, o jogador e a adoção."):
		return false
	if not await driver.approach_npc("ema"):
		return false
	# Stage gathered wood for the side delivery separately from adoption.
	game.inventory["wood"] = 10
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Pedidos desta moradora") or not await driver.activate_button("Aceitar · Um canto seco"):
		return false
	var before: int = game.money
	if not await driver.activate_button("Entregar a Ema"):
		return false
	if not _check(game.money == before + 130 and game.count("wood") == 0 and game.reward_receipts.has("side:s08"),
			"O pedido voluntário entrega dez madeiras e paga 130 ouros uma vez."):
		return false
	if not await _capture("10_entrega") or not await driver.activate_button("Voltar"):
		return false
	if not _check(_panel_contains(scene, "A manta passou a noite seca"), "A conversa reconhece a entrega das madeiras."):
		return false
	if not await driver.activate_button("Até logo") or not await driver.walk_to(Vector2(470, 441)):
		return false
	game.minutes = 705.0
	var exit := _portal_named(world, "exit_marsh_house")
	if not await _observe_resident_crossing(driver, "ema", exit) or not await driver.cross_portal(exit):
		return false
	if not _check(world.region == "marsh" and scene.hero.distance_to(exit.arrival) < 5.0,
			"A saída recoloca o jogador e Ema além da soleira."):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 690.0
	if not _check(game.is_raining() and game.last_save_result.get("success", false), "O quarto dia de calendário tem chuva."):
		return false
	if not await driver.walk_to(Vector2(1162, 473)) or not await _observe_resident_crossing(driver, "ema", entrance):
		return false
	if not await _capture("11_retorno_na_chuva") or not await driver.cross_portal(entrance):
		return false
	if not await driver.walk_to(Vector2(480, 430)):
		return false
	await driver.advance(4.0)
	if not _check(game.is_raining() and scene.npc_states.ema.pos.distance_to(TidalCottage.FOLDING) < 1.0,
			"Na chuva Ema volta ao armário no horário da pausa externa."):
		return false
	return await _observe_resident_work(driver, "ema", TidalCottage.FOLDING) and await _capture("12_panos_na_chuva")

func _walk_quarry(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	if not await driver.travel("stone") or not await driver.walk_to(Vector2(849, 527)):
		return false
	var world: Node = scene.world
	var hoist: Dictionary = {}
	var ledges := 0
	for prop: Dictionary in world.props:
		if prop.get("visual_id") == Quarry.HOIST_ID:
			hoist = prop
		if prop.get("furnishing") == Quarry.LEDGE_ID:
			ledges += 1
	if not _check(not hoist.is_empty() and ledges > 0 and world.visual_terrain_renderer.is_valid(),
			"Guincho, blocos de calcário e terreno carregam juntos."):
		return false
	if not _check(not world.walkable(Quarry.HOIST_FOOT - Vector2(0, 6))
			and world.walkable(Quarry.HOIST_FOOT - Vector2(0, 62)),
			"O contato do guincho fica no apoio."):
		return false
	if not _check(world.walkable(Quarry.SHRINE) and not world.walkable(Quarry.ECHO_STONES[0]),
			"Os marcos de calcário cercam um piso transitável."):
		return false
	if not await _capture("01_guincho") or not await driver.walk_to(Quarry.SHRINE + Vector2(0, 18)):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Ecos"), "A trilha sudoeste alcança o Santuário dos Ecos."):
		return false
	if not await driver.activate_button("Voltar") or not await _capture("02_santuario"):
		return false
	var entrance := _portal_named(world, "enter_mine")
	if not _check(not entrance.is_empty(), "A Aurora tem uma entrada física."):
		return false
	var trigger: Rect2 = entrance.trigger
	var approach := Vector2(trigger.get_center().x, trigger.end.y + 20)
	if not await driver.walk_to(approach) or not await driver.walk_to(trigger.get_center()):
		return false
	if not _check(scene.world.region == "stone" and scene.denied_portal == "enter_mine"
			and "Rony" in scene.ui.toast_label.text, "A entrada fechada aponta Rony antes da primeira incursão."):
		return false
	if not await _capture("03_aurora_fechada") or not await driver.travel("marsh"):
		return false
	if not await _speak_to_resident(driver, "rony") or not await driver.activate_button("Até logo"):
		return false
	if not _check(game.flag("talk_rony"), "A conversa no Brejo libera a Aurora."):
		return false
	if not await driver.travel("stone") or not await driver.walk_to(Vector2(1198, 326)):
		return false
	if not await _capture("04_aurora_aberta") or not await driver.cross_portal(_portal_named(world, "enter_mine")):
		return false
	if not _check(world.region == "mine" and world.floor_index == 1, "O percurso entra no primeiro piso a pé."):
		return false
	await driver.advance(0.4)
	var stairs := _portal_named(world, "mine_ascend")
	if not _check(not stairs.is_empty() and stairs.get("confirm_surface", false),
			"A escadaria do primeiro piso pede confirmação."):
		return false
	if not await driver.cross_portal(stairs):
		return false
	if not _check(world.region == "stone", "A escadaria devolve o jogador a Pedra Clara."):
		return false
	if not await _capture("05_retorno"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Os trilhos saem do guincho")
			and _panel_contains(scene, "Nordeste · Aurora"), "O mapa relaciona o guincho e a entrada."):
		return false
	if not await _capture("06_mapa") or not await _resume_from_map(driver):
		return false
	if not _check(scene.world.region == "stone" and game.flag("talk_rony"),
			"Continuar preserva o retorno e a passagem da Aurora."):
		return false
	var station := _portal_named(world, "enter_" + OtavioStation.AREA)
	if not await driver.cross_portal(station) or not await driver.walk_to(OtavioStation.LEDGER_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "A entrada está aberta") and _panel_contains(scene, "parede norte"),
			"O livro reflete a abertura real e explica a escadaria de retorno."):
		return false
	if not await _capture("07_livro_aurora_aberta") or not await driver.activate_button("Fechar o livro"):
		return false
	if not await driver.cross_portal(_portal_named(world, "exit_" + OtavioStation.AREA)):
		return false
	return await driver.travel("town")

func _portal_named(world: Node, id: String) -> Dictionary:
	for entry: Dictionary in world.portals:
		if entry.id == id:
			return entry
	return {}

func _walk_farm_hen(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var approach := Vector2(1152, 448)
	game.add("seed", 1)
	if not await driver.walk_to(approach):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Acolher uma galinha") or not await driver.activate_button("Acariciar a galinha"):
		return false
	if not _check(scene.farm_hen.sample().phase == "care" and int(game.flags.get(FarmHen.CARE_LEVEL,0)) == 1,
			"O carinho muda a pose e registra confiança uma vez por dia."):
		return false
	await driver.advance(1.25)
	if not _check(scene.farm_hen.sample().phase == "rest", "A galinha volta ao repouso."):
		return false
	var left: Vector2 = scene.farm_hen.sample().feet
	await driver.advance(3.5)
	var walking: Dictionary = scene.farm_hen.sample()
	if not _check(walking.phase == "walk" and walking.feet.distance_to(left) > 8.0 and scene.world.walkable(walking.feet),
			"Ela caminha no terreiro com passos próprios."):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Alimentar • 1 semente"):
		return false
	if not _check(game.animal_fed and game.count("seed") == 0 and scene.farm_hen.sample().phase == "feed",
			"A ração é consumida uma vez e a galinha cisca."):
		return false
	if not await driver.walk_to(Vector2(800, 510)) or not await _sleep(driver):
		return false
	if not _check(game.eggs_in_nest() == 2 and game.count("egg") == 0 and not game.animal_fed,
			"Os ovos aparecem no ninho no dia seguinte."):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not await driver.walk_to(FarmHen.NEST):
		return false
	await driver.tap_key(KEY_E)
	if not _check(game.eggs_in_nest() == 0 and game.count("egg") == 2, "O ninho conserva a produção até a coleta."):
		return false
	var markers: Array = scene.world.interactions.filter(func(marker: Dictionary) -> bool:
		return marker.get("kind") == "woodland")
	if not _check(markers.size() == 3 and scene.world.walkable(markers[0].pos), "A fazenda tem três pontos de galhos."):
		return false
	var wood: int = game.count("wood")
	if not await driver.walk_to(markers[0].pos):
		return false
	await driver.tap_key(KEY_E)
	await driver.tap_key(KEY_E)
	if not _check(game.count("wood") == wood + 2 and not game.woodland_branches_ready(markers[0].tree),
			"Juntar galhos mantém a árvore e respeita a data de renovação."):
		return false
	for day in range(Farmstead.BRANCH_REGROW_DAYS):
		game.sleep_day()
	return _check(game.woodland_branches_ready(markers[0].tree) and game.count("egg") == 2
			and game.eggs_in_nest() == 0, "Os galhos se renovam e dias sem ração conservam a galinha.")

func _walk_crop_calendar(_driver: Driver) -> bool:
	var game := root.get_node("Game")
	var cell := Vector2i(16, 18)
	var cycles := {
		"turnip":[0, 2, 0], "carrot":[0, 3, 0], "tomato":[1, 4, 2],
		"corn":[1, 5, 3], "pumpkin":[2, 5, 0], "moonberry":[3, 4, 3],
	}
	for id: String in cycles:
		var crop := FarmCrops.definition(id)
		var cycle: Array = cycles[id]
		game.new_game()
		game.day = int(cycle[0]) * 14 + 1
		game.add(crop.seed_item)
		if not _check(game.farm_action_result(cell, 0).success
				and game.farm_action_result(cell, 1, crop.seed_item).success, "Plantio no calendário de %s." % id):
			return false
		if not _grow_crop_for_nights(game, cell, cycle[1]):
			return false
		if not _check(game.farm_action_result(cell, 0).success and game.count(crop.harvest_item) == 1,
				"Colheita de %s no número previsto de dias regados." % id):
			return false
		if cycle[2] == 0:
			if not _check(not game.plot_status(cell).planted, "%s deixa espaço para novo plantio." % id):
				return false
		elif not _grow_crop_for_nights(game, cell, cycle[2]) or not _check(
				game.farm_action_result(cell, 0).success and game.count(crop.harvest_item) >= 2,
				"%s volta a produzir no prazo de rebrote." % id):
			return false
	game.new_game()
	game.add("seed_tomato")
	game.farm_action_result(cell, 0)
	if not _check(game.farm_action_result(cell, 1, "seed_tomato").reason_code == "out_of_season"
			and game.count("seed_tomato") == 1, "O plantio fora de época preserva a semente."):
		return false
	game.day = 28
	game.farm_action_result(cell, 1, "seed_tomato")
	game.sleep_day()
	var autumn_age: int = game.plot_status(cell).age
	game.sleep_day()
	if not _check(autumn_age == 1 and game.plot_status(cell).dormant and game.plot_status(cell).age == autumn_age,
			"A chuva rega no verão e a dormência suspende crescimento no outono."):
		return false
	game.day = 15 + 56
	return _grow_crop_for_nights(game, cell, 3) and _check(game.plot_status(cell).ready,
		"O tomate retoma o crescimento ao voltar o verão.")

func _grow_crop_for_nights(game: Node, cell: Vector2i, nights: int) -> bool:
	for index in range(nights):
		var before: Dictionary = game.plot_status(cell)
		if not _check(not before.ready, "A planta precisa completar todos os dias regados."):
			return false
		if not before.effective_watered and not _check(game.farm_action_result(cell, 2).success, "Rega em um dia seco."):
			return false
		game.sleep_day()
	return _check(game.plot_status(cell).ready, "A planta amadurece no último dia previsto.")

func _walk_orchard(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var markers: Array = scene.world.interactions.filter(func(marker: Dictionary) -> bool:
		return marker.get("kind") == "orchard")
	if not _check(markers.size() == 4, "As quatro macieiras têm pontos próprios de colheita."):
		return false
	for marker: Dictionary in markers:
		if not _check(scene.world.walkable(marker.pos), "A frente da macieira permanece transitável."):
			return false
	if not await driver.walk_to(markers[0].pos):
		return false
	await driver.tap_key(KEY_E)
	if not _check(game.count(Farmstead.APPLE_ITEM) == 0 and "verão" in scene.ui.toast_label.text,
			"Na primavera há uma indicação de estação e a coleta mantém a mochila."):
		return false
	while game.season_index() == 0:
		var before: int = game.day
		game.sleep_day()
		if not _check(game.day == before + 1, "O calendário avança até a temporada do pomar."):
			return false
	await driver.tap_key(KEY_E)
	await driver.tap_key(KEY_E)
	if not _check(game.count(Farmstead.APPLE_ITEM) == 1 and not game.orchard_status(markers[0].tree).success,
			"A árvore colhida fica sem fruto até rebrotar."):
		return false
	if not await driver.walk_to(markers[1].pos):
		return false
	await driver.tap_key(KEY_E)
	if not _check(game.count(Farmstead.APPLE_ITEM) == 2, "As árvores frutificam de forma independente."):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	if not _check(game.count(Farmstead.APPLE_ITEM) == 2 and not game.orchard_status(markers[0].tree).success,
			"Continuar preserva o estoque e a data de colheita."):
		return false
	for day in range(Farmstead.APPLE_REGROW_DAYS):
		game.sleep_day()
	if not await driver.walk_to(markers[0].pos):
		return false
	await driver.tap_key(KEY_E)
	var money_before: int = game.money
	return _check(game.count(Farmstead.APPLE_ITEM) == 3 and game.sell(Farmstead.APPLE_ITEM)
			and game.money == money_before + 26 and game.count(Farmstead.APPLE_ITEM) == 2,
		"A macieira volta a produzir e a caixa de vendas reconhece a fruta.")

func _walk_farm_supplies(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	game.set_flag(Story.TOOL_MASK, 1 << 0)
	var materials := {"seed":2, "fiber":3, "herb":1, "copper":3, "iron":2, "stone":4}
	var stock := {}
	for item: String in materials:
		stock[item] = game.count(item)
		game.add(item, materials[item])
	if not await driver.walk_to(FarmSupplies.WELL_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	for label: String in ["Fabricar composto", "Fabricar aspersor de cruz", "Fabricar aspersor de anel"]:
		if not await driver.activate_button(label):
			return false
	await driver.activate_button("Voltar à fazenda")
	if not _check(game.count(FarmSupplies.COMPOST) == 2 and game.count(FarmSupplies.CROSS) == 1
			and game.count(FarmSupplies.RING) == 1, "A bancada fabrica composto e os dois aspersores."):
		return false
	for item: String in ["fiber", "herb", "copper", "iron", "stone"]:
		if not _check(game.count(item) == stock[item], "A receita consome o custo declarado de %s." % item):
			return false
	await driver.tap_key(KEY_I)
	if not _check(scene.ui.screen_id == "inventory", "A mochila abre os atalhos e a grade no mesmo painel."):
		return false
	for assignment: Array in [[FarmSupplies.CROSS, 4], [FarmSupplies.RING, 5], [FarmSupplies.COMPOST, 6]]:
		var source: int = game.inventory_positions().find(assignment[0])
		if not await _activate_inventory_position(driver, source) or not await _activate_inventory_position(driver, assignment[1]):
			return false
	await driver.tap_key(KEY_I)
	var device := Vector2i(13, 20)
	var cardinal := device + Vector2i.UP
	var diagonal := cardinal + Vector2i.RIGHT
	var stand := TileGrid.center(device) + Vector2(0, -32)
	if not await driver.walk_to(stand):
		return false
	for crop_cell: Vector2i in [cardinal, diagonal]:
		var point := TileGrid.center(crop_cell)
		if not await driver.walk_to(point + Vector2(0, -32)):
			return false
		await _use_field_slot(driver, KEY_1, point)
		await _use_field_slot(driver, KEY_2, point)
	if not _check(game.plot_status(cardinal).planted and game.plot_status(diagonal).planted,
			"As duas células vizinhas estão plantadas."):
		return false
	await _use_field_slot(driver, KEY_5, TileGrid.center(diagonal))
	if not _check(game.farm_sprinklers.is_empty() and game.count(FarmSupplies.CROSS) == 1
			and game.plot_status(diagonal).planted, "Uma célula plantada recusa o dispositivo e conserva o estoque."):
		return false
	if not await driver.walk_to(stand):
		return false
	await _use_field_slot(driver, KEY_5, TileGrid.center(device))
	if not _check(game.farm_sprinklers.get(FarmSupplies.key(device)) == FarmSupplies.CROSS
			and not scene.is_farm_cell(device) and game.plot_status(cardinal).effective_watered
			and not game.plot_status(diagonal).effective_watered,
			"O aspersor de cruz ocupa sua célula e rega somente os quatro lados."):
		return false
	await driver.tap_key(KEY_E)
	if not _check(game.count(FarmSupplies.CROSS) == 1 and game.farm_sprinklers.is_empty()
			and game.plot_status(cardinal).effective_watered and scene.is_farm_cell(device),
			"Recolher o dispositivo preserva o item e a rega do dia."):
		return false
	await _use_field_slot(driver, KEY_6, TileGrid.center(device))
	if not _check(game.farm_sprinklers.get(FarmSupplies.key(device)) == FarmSupplies.RING
			and game.plot_status(diagonal).effective_watered,
			"O aspersor de anel também cobre a diagonal."):
		return false
	await _use_field_slot(driver, KEY_7, TileGrid.center(diagonal))
	await _use_field_slot(driver, KEY_7, TileGrid.center(diagonal))
	if not _check(game.plot_status(diagonal).fertilized and game.count(FarmSupplies.COMPOST) == 1,
			"Aplicar composto duas vezes na mesma planta consome somente uma unidade."):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	if not _check(game.plot_status(diagonal).fertilized and game.plot_status(diagonal).effective_watered
			and game.farm_sprinklers.get(FarmSupplies.key(device)) == FarmSupplies.RING,
			"O save restaura o equipamento, a cobertura e o composto."):
		return false
	var corrupt: Dictionary = game.pack().duplicate(true)
	corrupt.farm_sprinklers[FarmSupplies.key(diagonal)] = FarmSupplies.CROSS
	if not _check(not game.unpack(corrupt) and game.plot_status(diagonal).planted
			and game.farm_sprinklers.size() == 1, "Uma sobreposição inválida no save é recusada sem alterar a partida."):
		return false
	for night in range(2):
		if not await driver.walk_to(Vector2(800, 510)) or not await _sleep(driver):
			return false
	if not _check(game.plot_status(cardinal).ready and game.plot_status(diagonal).ready,
			"As plantas amadurecem em dois dias de irrigação."):
		return false
	return await _verify_compost_yield(driver, diagonal)

func _verify_compost_yield(driver: Driver, cell: Vector2i) -> bool:
	var game := root.get_node("Game")
	var probability: float = game.extra_crop_chance()
	var ready_roll := false
	for seed_value in range(200):
		game.rng.seed = seed_value
		var rng_state: int = game.rng.state
		var roll: float = game.rng.randf()
		if roll >= probability and roll < probability + FarmSupplies.COMPOST_BONUS:
			game.rng.state = rng_state
			ready_roll = true
			break
	if not _check(ready_roll, "A rolagem de teste cai exclusivamente no bônus do composto."):
		return false
	var point := TileGrid.center(cell)
	if not await driver.walk_to(point + Vector2(0, -32)):
		return false
	await _use_field_slot(driver, KEY_1, point)
	return _check(game.count("turnip") == 2 and not game.plot_status(cell).get("fertilized", false),
		"A colheita ganha uma unidade extra e gasta o adubo aplicado.")

func _walk_open_farm_soil(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var cell := Vector2i(13, 19)
	var point := TileGrid.center(cell)
	var stand := point + Vector2(0, 32)
	game.set_flag(Story.TOOL_MASK, (1 << 0) | (1 << 2))
	game.add("seed", 2)
	if not _check(scene.is_farm_cell(cell) and scene.is_farm_cell(Vector2i(23, 18))
			and not scene.is_farm_cell(TileGrid.cell_at(Farmstead.SHIPPING_FOOT))
			and not scene.is_farm_cell(TileGrid.cell_at(Vector2(800, 460)))
			and not scene.is_farm_cell(Vector2i(0, 19)),
			"Grama e canteiro original aceitam cultivo. Caixa, pátio e limite da fazenda ficam livres."):
		return false
	if not await _clear_field_resource(driver):
		return false
	if not await driver.walk_to(stand):
		return false
	await _use_field_slot(driver, KEY_1, point)
	await _use_field_slot(driver, KEY_2, point)
	if not _check(game.plot_status(cell).planted and game.count("seed") == 1,
			"O clique seleciona a mesma célula para preparar e plantar."):
		return false
	for day in range(2):
		await _use_field_slot(driver, KEY_3, point)
		if not _check(game.plot_status(cell).effective_watered, "O regador encontra o canteiro aberto."):
			return false
		if not await _sleep(driver) or not await driver.walk_to(stand):
			return false
	if not _check(game.plot_status(cell).ready and scene.is_farm_cell(cell),
			"O cultivo amadurece depois de regado e conserva sua célula na troca de dia."):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	await driver.tap_key(KEY_3)
	var hover := InputEventMouseMotion.new()
	hover.position = driver.world_to_screen(point)
	hover.global_position = hover.position
	Input.parse_input_event(hover)
	Input.flush_buffered_events()
	await driver.tap_key(KEY_E)
	return _check(game.count("turnip") >= 1 and not game.plot_status(cell).planted,
		"Interagir colhe no terreno aberto recarregado.")

func _use_field_slot(driver: Driver, slot: Key, point: Vector2) -> void:
	await driver.tap_key(slot)
	await driver.mouse_click_world(point)
	await driver.advance(0.65)

func _clear_field_resource(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	for resource: Dictionary in scene.world.resources:
		if resource.kind not in ["herb", "flower", "fiber"] or not scene.world.walkable(resource.pos):
			continue
		var cell := TileGrid.cell_at(resource.pos)
		if scene.is_farm_cell(cell):
			return driver.fail("O recurso vivo não reservou a célula.")
		game.removed[resource.id] = true
		var cultivable: bool = scene.is_farm_cell(cell)
		game.removed.erase(resource.id)
		if not cultivable:
			continue
		if not await driver.walk_to(resource.pos):
			return false
		await driver.tap_key(KEY_E)
		return _check(game.removed.has(resource.id) and scene.is_farm_cell(cell),
			"Recolher o recurso torna cultivável a célula que ele ocupava.")
	return driver.fail("A fazenda de teste não gerou um recurso em terreno livre.")

func _walk_farm(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	var orchard: Array[Dictionary] = []
	var shipping: Dictionary = {}
	for prop: Dictionary in world.props:
		if prop.get("visual_id") == Farmstead.APPLE_ID:
			orchard.append(prop)
		if prop.get("visual_id") == Farmstead.SHIPPING_ID:
			shipping = prop
		if not _check(prop.get("asset", "") != "apple_tree", "A fazenda usa as árvores do próprio kit."):
			return false
	if not _check(orchard.size() == Farmstead.ORCHARD_SITES.size() and not shipping.is_empty(),
			"O pomar e a caixa de vendas carregam na partida nova."):
		return false
	if not await driver.walk_to(Vector2(400, 391)) or not await _capture("01_pomar"):
		return false
	var trunk: Vector2 = orchard[0].pos
	if not _check(not world.walkable(trunk - Vector2(0, 5)) and world.walkable(trunk - Vector2(0, 48)),
			"Os pés contornam o tronco e passam sob a copa."):
		return false
	if not await driver.walk_to(trunk - Vector2(0, 48)) or not await _capture("02_sob_a_copa"):
		return false
	if not await driver.travel("farm_house") or not await driver.walk_to(Vector2(400, 350)):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Pegar a enxada"):
		return false
	if not await driver.travel("farm") or not await driver.walk_to(Vector2(752, 560)):
		return false
	var plot := Vector2i(23, 18)
	await driver.tap_key(KEY_1)
	await driver.mouse_click_world(Vector2(752, 592))
	await driver.advance(0.55)
	if not _check(game.plot_status(plot).tilled and scene.has_tool_slot(0),
			"A enxada encontrada em casa prepara uma célula do canteiro."):
		return false
	if not await _capture("03_canteiro") or not await driver.walk_to(Farmstead.SHIPPING_APPROACH):
		return false
	if not _check(not world.walkable(Farmstead.SHIPPING_FOOT - Vector2(0, 6))
			and world.walkable(Farmstead.SHIPPING_APPROACH), "A caixa tem base sólida e acesso pela frente."):
		return false
	if not await _capture("04_caixa_de_vendas"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Caixa de venda"), "A placa leva à caixa de vendas interativa."):
		return false
	if not await _capture("05_interface_de_venda"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.walk_to(Vector2(1390, 544)) or not await _capture("06_estrada_leste"):
		return false
	if not await driver.travel("town") or not await driver.travel("farm"):
		return false
	if not await driver.walk_to(Farmstead.SHIPPING_APPROACH):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "O pomar fica a oeste da casa")
			and _panel_contains(scene, "Leste · Lunavale"), "O mapa indica pomar, canteiro, caixa e praça."):
		return false
	if not await _capture("07_mapa") or not await _resume_from_map(driver):
		return false
	return _check(scene.world.region == "farm" and scene.hero.distance_to(Farmstead.SHIPPING_APPROACH) < 8
		and game.plot_status(plot).tilled, "Continuar preserva o pátio e o canteiro preparado.")

func _walk_aurora_ordinary_foes(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	game.set_flag("talk_rony")
	game.set_flag("deepest", 8)
	game.set_flag("boss4")
	game.set_flag(Story.TOOL_MASK, Story.MINE_KIT)
	game.quest_index = 7
	if not await driver.travel("stone") or not await _open_aurora_lift(driver, 8) or not await driver.activate_button("Piso 8"):
		return false
	var roster: Dictionary = {}
	for enemy: Dictionary in scene.enemies:
		if AuroraFoe.PROFILES.has(enemy.kind) and not roster.has(enemy.kind):
			roster[enemy.kind] = enemy
	if not _check(world.floor_index == 8 and roster.size() == 2, "O piso 8 contém os dois tipos originais."):
		return false
	scene.enemies.clear()
	await driver.advance(0.46)
	var lane := _find_combat_test_lane(world, scene.hero, 115.0)
	if not _check(not lane.is_empty(), "O piso permite comparar os ataques fora da área de perigo."):
		return false
	for kind: String in ["bat", "machine"]:
		if not await _exercise_aurora_foe(driver, roster[kind], lane):
			return false
	return await driver.cross_portal(_portal_named(world, "mine_ascend")) and world.region == "stone"

func _exercise_aurora_foe(driver: Driver, enemy: Dictionary, lane: Dictionary) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var kind: String = enemy.kind
	var profile: Dictionary = AuroraFoe.PROFILES[kind]
	scene.hurt_timer = 0.0
	game.hp = game.max_hp()
	game.energy = game.max_energy()
	if not await driver.walk_to(lane.at):
		return false
	var start: Vector2 = scene.hero
	if scene.dash_cooldown > 0.0:
		await driver.advance(scene.dash_cooldown + 0.03)
	_stage_combat_foe(scene, enemy, start + Vector2(lane.forward) * 37.0)
	await driver.advance(0.14)
	var action: Dictionary = enemy.get("aurora_attack", {})
	var first_pose: Dictionary = scene.enemy_draw_sample(enemy, kind, 36.0)
	if not _check(action.get("phase") == "windup" and first_pose.frame == 3 and not action.contact,
			"%s anuncia o ataque com uma pose própria." % kind) or not await _capture(kind + "_01_preparo"):
		return false
	await driver.advance(float(profile.windup) * 0.40)
	var next_pose: Dictionary = scene.enemy_draw_sample(enemy, kind, 36.0)
	if not _check(next_pose.frame == 4 and first_pose.source != next_pose.source,
			"%s tem uma segunda pose antes do contato." % kind):
		return false
	var area: PackedVector2Array = action.area.duplicate()
	var heading: Vector2 = action.heading
	driver.steer(lane.side)
	await driver.tap_key(KEY_CTRL)
	await driver.advance(0.20)
	driver.release_all()
	await driver.advance(float(profile.active) + 0.22)
	var recovery_pose: Dictionary = scene.enemy_draw_sample(enemy, kind, 36.0)
	if not _check(game.hp == game.max_hp() and not action.contact and action.area == area and action.heading == heading
			and action.phase == "recover" and recovery_pose.frame == 6,
			"%s preserva o alvo e mostra a recuperação após a esquiva." % kind) or not await _capture(kind + "_02_esquiva"):
		return false

	scene.enemies.clear()
	if not await driver.walk_to(start):
		return false
	_stage_combat_foe(scene, enemy, scene.hero + Vector2(lane.forward) * 37.0)
	await driver.advance(float(profile.windup) + float(profile.active) * 0.78)
	action = enemy.get("aurora_attack", {})
	var attack_pose: Dictionary = scene.enemy_draw_sample(enemy, kind, 36.0)
	var damage: float = game.max_hp() - float(game.hp)
	if not _check(action.get("phase") == "attack" and action.contact and is_equal_approx(damage, float(profile.damage))
			and attack_pose.frame == 5, "%s bate uma vez no ponto dentro do aviso." % kind) or not await _capture(kind + "_03_impacto"):
		return false
	await driver.advance(float(profile.recover) + 0.20)
	if not _check(is_equal_approx(game.max_hp() - game.hp, damage), "%s não repete o dano no mesmo ataque." % kind):
		return false

	_stage_combat_foe(scene, enemy, scene.hero + Vector2(lane.forward) * 33.0)
	enemy.cooldown = 10.0
	driver.steer(lane.forward)
	await driver.advance(0.045)
	driver.release_all()
	await driver.tap_key(KEY_5)
	var hit_count := 0
	while scene.enemies.has(enemy) and hit_count < 8:
		await driver.tap_key(KEY_SPACE)
		await driver.advance(0.19)
		if hit_count == 0:
			var hit_pose: Dictionary = scene.enemy_draw_sample(enemy, kind, 36.0)
			if not _check(hit_pose.frame == 7 and enemy.hp < enemy.max_hp, "%s tem uma pose de recuo." % kind) \
					or not await _capture(kind + "_04_reacao"):
				return false
		hit_count += 1
		if scene.enemies.has(enemy):
			await driver.advance(0.54)
			if Vector2(enemy.pos).distance_to(scene.hero) > 52.0:
				driver.steer(Vector2(scene.hero).direction_to(enemy.pos))
				await driver.advance(0.10)
				driver.release_all()
	if not _check(not scene.enemies.has(enemy) and scene._foe_remains.size() == 1
			and game.visible_ground_rewards().size() == 1, "%s tem um fim visível e só um saque." % kind) \
			or not await _capture(kind + "_05_derrota"):
		return false
	var point: Vector2 = game.visible_ground_rewards()[0].position
	await driver.advance(0.60)
	if not await driver.walk_to(point):
		return false
	await driver.advance(0.18)
	return _check(game.visible_ground_rewards().is_empty(), "O saque de %s é recolhido ao passar perto." % kind)

func _stage_combat_foe(scene: Node, enemy: Dictionary, at: Vector2) -> void:
	enemy.pos = at
	enemy.cooldown = 0.0
	enemy.hurt = 0.0
	enemy.erase("aurora_attack")
	scene.enemies = [enemy]

func _walk_aurora_deep_slime(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	game.set_flag("talk_rony")
	game.set_flag("deepest", 4)
	game.set_flag("boss4")
	game.set_flag(Story.TOOL_MASK, Story.MINE_KIT)
	if not await driver.travel("stone") or not await _open_aurora_lift(driver, 4) or not await driver.activate_button("Piso 4"):
		return false
	scene.enemies.clear()
	await driver.advance(0.44)
	if not await driver.cross_portal(_portal_named(world, "mine_descend")) or not _check(world.floor_index == 5, "A escada chega ao piso 5."):
		return false
	var slime: Dictionary = {}
	for enemy: Dictionary in scene.enemies:
		if enemy.kind == "slime":
			slime = enemy
			break
	if not _check(not slime.is_empty() and scene.enemy_has_custom_attack(slime),
			"O piso 5 usa o salto anunciado do lodo."):
		return false
	# Isolate a real enemy from the generated roster and keep its original health.
	# A clear lane exposes the attack geometry independently of the area hazard.
	scene.enemies.clear()
	var lane := _find_combat_test_lane(world, scene.hero)
	if not _check(not lane.is_empty(), "O piso permite isolar a geometria do salto.") or not await driver.walk_to(lane.at):
		return false
	var start: Vector2 = scene.hero
	slime.pos = start + Vector2(lane.forward) * 38.0
	slime.cooldown = 0.0
	scene.enemies = [slime]
	var health: float = game.hp
	await driver.advance(0.18)
	if not _check(AuroraSlime.pose(slime) == "windup" and game.hp == health,
			"O lodo prepara o salto antes de causar dano.") or not await _capture("01_antecipacao_piso_5"):
		return false
	var fixed_target: Vector2 = slime.attack_target
	driver.steer(lane.side)
	await driver.tap_key(KEY_CTRL)
	await driver.advance(0.20)
	driver.release_all()
	await driver.advance(0.46)
	if not _check(game.hp == health and slime.attack_target == fixed_target and AuroraSlime.pose(slime) == "recover",
			"A esquiva lateral evita o salto sem mudar seu alvo.") or not await _capture("02_recuperacao_piso_5"):
		return false

	slime.cooldown = 20.0
	if not await driver.walk_to(start):
		return false
	slime.pos = scene.hero + Vector2(lane.forward) * 37.0
	slime.attack_phase = ""
	slime.cooldown = 0.0
	await driver.advance(AuroraSlime.WINDUP + AuroraSlime.FLIGHT * 0.85)
	if not _check(game.hp == health - AuroraSlime.DAMAGE and slime.attack_hit,
			"Ficar no trajeto aplica o dano uma vez.") or not await _capture("03_contato_piso_5"):
		return false
	await driver.advance(AuroraSlime.RECOVERY + 0.16)
	if not _check(game.hp == health - AuroraSlime.DAMAGE, "A recuperação não repete o dano."):
		return false

	slime.pos = scene.hero + Vector2(lane.forward) * 36.0
	slime.cooldown = 15.0
	driver.steer(lane.forward)
	await driver.advance(0.05)
	driver.release_all()
	await driver.tap_key(KEY_5)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.19)
	if not _check(scene.enemies.has(slime) and AuroraSlime.pose(slime) == "hurt" and slime.hp < slime.max_hp,
			"Golpear mostra uma reação própria.") or not await _capture("04_reacao_piso_5"):
		return false
	for attempt in range(4):
		if not scene.enemies.has(slime):
			break
		await driver.advance(0.49)
		await driver.tap_key(KEY_SPACE)
		await driver.advance(0.20)
	if not _check(not scene.enemies.has(slime) and scene._slime_remains.size() == 1
			and game.visible_ground_rewards().size() == 1, "A derrota deixa uma única recompensa física.") \
			or not await _capture("05_derrota_piso_5"):
		return false
	var drop: Vector2 = game.visible_ground_rewards()[0].position
	await driver.advance(0.42)
	if not await driver.walk_to(drop):
		return false
	await driver.advance(0.15)
	if not _check(game.visible_ground_rewards().is_empty(), "Passar perto recolhe a recompensa."):
		return false
	return await driver.cross_portal(_portal_named(world, "mine_ascend")) and world.region == "stone"

func _find_combat_test_lane(world: Node, entrance: Vector2, approach_depth: float = 47.0) -> Dictionary:
	var router := NPCRoutine.new()
	router.configure(world, true)
	var hazard: Vector2 = world.aurora_hazard.get("position", Vector2.INF)
	for offset_y in range(-68, 145, 24):
		for offset_x in range(-64, 73, 16):
			var at := entrance + Vector2(offset_x, offset_y)
			if at.distance_to(hazard) < 100.0 or at.distance_to(entrance) < 32.0 or not world.walkable(at):
				continue
			if router.route(entrance, at).is_empty():
				continue
			for forward: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
				if not world.has_line_of_sight(at, at + forward * approach_depth) or not world.has_line_of_sight(at, at - forward * 12.0):
					continue
				for side: Vector2 in [forward.orthogonal(), -forward.orthogonal()]:
					if world.has_line_of_sight(at, at + side * 63.0):
						return {"at": at, "forward": forward, "side": side}
	return {}

func _walk_aurora_hazards(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	game.set_flag("talk_rony")
	game.set_flag("deepest", 12)
	game.set_flag("boss4")
	game.set_flag("boss8")
	game.clovis = true
	game.set_flag("community")
	if not await driver.travel("stone") or not await driver.cross_portal(_portal_named(world, "enter_mine")):
		return false
	for floor: int in [1, 5, 9]:
		if floor > 1:
			if not await _open_aurora_lift(driver, 12) or not await driver.activate_button("Piso %d" % (floor - 1)):
				return false
			scene.enemies.clear()
			await driver.advance(0.44)
			if not await driver.cross_portal(_portal_named(world, "mine_descend")):
				return false
		if not _check(world.floor_index == floor, "Chegada à faixa de perigo do piso %d." % floor):
			return false
		scene.enemies.clear()
		game.hp = game.max_hp()
		await driver.advance(0.44)
		if not await _exercise_aurora_hazard(driver, floor):
			return false
		if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
			return false
	return _check(world.region == "stone" and world.aurora_hazard.is_empty(),
		"Subir encerra os perigos e o estado do piso.")

func _exercise_aurora_hazard(driver: Driver, floor: int) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var site: Dictionary = world.aurora_hazard
	if not _check(not site.is_empty() and site.band == floori((floor - 1) / 4.0),
			"O piso %d tem o perigo previsto." % floor):
		return false
	var profile: Dictionary = AuroraHazard.PROFILES[site.band]
	var at: Vector2 = site.position
	var cell: Vector2i = site.cell
	var band: int = site.band
	var room_edge := at + (Vector2.RIGHT if site.vertical and site.band == 1 else Vector2.DOWN) * 38.0
	if not await driver.walk_to(room_edge):
		return false
	if not site.armed:
		await driver.advance(float(profile.warning) + AuroraHazard.REARM + 0.2)
	if not _check(site.armed and not AuroraHazard.contains(site, scene.hero),
			"O piso %d permite se preparar fora da área." % floor):
		return false
	var health: float = game.hp
	var energy: float = game.energy
	if not await driver.walk_to(at):
		return false
	if not _check(is_finite(site.started) and game.hp == health and game.energy == energy,
			"O aviso precede qualquer dano no piso %d." % floor):
		return false
	if not await _capture("piso_%02d_aviso" % floor) or not await driver.walk_to(room_edge):
		return false
	await driver.advance(float(profile.warning) + 0.2)
	if not _check(game.hp == health and game.energy == energy and is_finite(site.burst),
			"Sair da marca evita a consequência no piso %d." % floor):
		return false
	await driver.advance(AuroraHazard.REARM)
	if not await driver.walk_to(at):
		return false
	var recorded_burst: float = site.burst
	while site.burst == recorded_burst and is_finite(site.started):
		await driver.advance(1.0 / 60.0)
	if not _check(site.burst > recorded_burst and is_equal_approx(game.hp, health - float(profile.health))
			and is_equal_approx(game.energy, energy - float(profile.energy)),
			"O perigo do piso %d aplica sua consequência uma vez." % floor):
		return false
	if not await _capture("piso_%02d_impacto" % floor):
		return false
	await driver.advance(AuroraHazard.REARM + 1.0)
	if not _check(not site.armed and game.hp == health - float(profile.health)
			and site.burst > recorded_burst and not is_finite(site.started),
			"Permanecer dentro da marca não repete o ataque no piso %d." % floor):
		return false
	if not await driver.walk_to(room_edge):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	scene.enemies.clear()
	print("AURORA_HAZARD floor=%d band=%d warning=%.2fs health=%.0f energy=%.0f cell=%s"
		% [floor, band, profile.warning, profile.health, profile.energy, cell])
	return _check(world.aurora_hazard.get("cell") == cell and world.aurora_hazard.armed
		and not is_finite(world.aurora_hazard.started), "Continuar conserva a posição e exige um novo aviso.")

func _walk_aurora_ore(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	# A mine checkpoint isolates the mining loop from the earlier campaign.
	game.set_flag("talk_rony")
	game.set_flag("deepest", BlueChamber.FLOOR)
	game.set_flag(Story.TOOL_MASK, Story.MINE_KIT)
	if not await driver.travel("stone") or not await driver.cross_portal(_portal_named(world, "enter_mine")):
		return false
	scene.enemies.clear()
	if not await _mine_aurora_ore(driver, "copper", true):
		return false
	if not await driver.cross_portal(_portal_named(world, "mine_ascend")) \
			or not await _open_aurora_lift(driver, BlueChamber.FLOOR) \
			or not await driver.activate_button("Piso 8"):
		return false
	scene.enemies.clear()
	for kind: String in ["iron", "crystal"]:
		var goal := 7 if kind == "iron" else 6
		for vein in goal:
			if not await _mine_aurora_ore(driver, kind, vein == 0):
				return false
	if not _check(game.count("copper") == 1 and game.count("iron") == 7 and game.count("crystal") == 6
			and game.equipment == 0, "A picareta inicial fornece ferro para a engrenagem e o reparo, com dois cristais de reserva."):
		return false
	print("AURORA_ORE floor_1 copper=1 floor_8 iron=7 crystal=6 equipment=0")
	if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
		return false
	# The chamber route is tested separately. Prepare its handoff and the
	# non-mineral materials so only mined items can supply the repair.
	game.set_flag("boss8")
	game.set_flag(BlueChamber.PHASE_FLAG, BlueChamber.Phase.SENT)
	game.quest_index = 8
	game.inventory["wood"] = 2
	game.inventory["fiber"] = 6
	game.inventory["pet_token"] = 1
	game.inventory["old_chip"] = 1
	if not _check(game.craft("gear"), "A receita usa três unidades do ferro recém-minerado."):
		return false
	if not await driver.walk_to(Quarry.LIFT_APPROACH + Vector2(0, 42)) \
			or not await driver.walk_to(ClovisWorkshop.SILL + Vector2(0, 40)) \
			or not await driver.cross_portal(_portal_named(world, "enter_" + ClovisWorkshop.AREA)) \
			or not await driver.walk_to(ClovisWorkshop.BENCH_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Restaurar Clóvis"):
		return false
	return _check(game.clovis and game.count("iron") == 0 and game.count("gear") == 0
		and game.count("crystal") == 2, "O reparo na oficina usa a produção da mina e deixa a reserva prometida.") \
		and await _capture("13_reparo_com_minerio_da_aurora")

func _mine_aurora_ore(driver: Driver, kind: String, inspect: bool) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var player: Vector2 = scene.hero
	var ordered: Array = scene.world.resources.filter(func(ore: Dictionary) -> bool:
		return ore.kind == kind and not game.removed.has(ore.id))
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return player.distance_squared_to(a.pos) < player.distance_squared_to(b.pos))
	driver._prepare_nav()
	var start: Vector2i = driver._grid_near(player)
	var target: Dictionary = {}
	var stance := Vector2.INF
	var facing := Vector2.ZERO
	for ore: Dictionary in ordered:
		for direction: Vector2 in [Vector2.DOWN, Vector2.RIGHT, Vector2.UP, Vector2.LEFT]:
			var approach: Vector2 = ore.pos - direction * 43.0
			if not scene.world.walkable(approach) \
					or not scene.world.has_line_of_sight(approach, ore.pos, ore.id):
				continue
			var finish: Vector2i = driver._grid_near(approach)
			if finish.x < 0 or driver.nav.get_id_path(start, finish).is_empty():
				continue
			stance = approach
			facing = direction
			target = ore
			break
		if stance.is_finite():
			break
	if not _check(stance.is_finite(), "Existe um veio alcançável de " + kind) or not await driver.walk_to(stance):
		return false
	var base: Dictionary = scene.tile_resource_pose(target)
	var art: Dictionary = scene.aurora_mineral_appearance(base)
	if not _check(not art.is_empty() and art.geometry.source.ends_with("aurora_ore_%s.png" % kind)
			and art.geometry.impact_point == base.impact_point
			and art.geometry.ground_anchor_world == base.ground_anchor_world,
			"A variante de %s preserva impacto e apoio." % kind):
		return false
	driver.steer(facing)
	await driver.advance(0.07)
	driver.release_all()
	await driver.tap_key(KEY_4)
	if inspect and not await _capture(kind + "_01_inteiro"):
		return false
	if game.energy < 16.0:
		await driver.advance(6.0)
	var previous_count: int = game.count(kind)
	var vein_id: String = target.id
	var receipt := "ground-resource:%s:%s" % [game.current_dungeon_namespace(), vein_id] if scene.world.is_abyss_expedition() \
		else "ground-resource:%d:%s" % [game.day, vein_id]
	var initial_hp: int = target.hp
	for remaining in range(initial_hp - 1, -1, -1):
		await driver.tap_key(KEY_SPACE)
		await driver.advance(0.22)
		if not _check(game.get_resource_hp(vein_id, initial_hp) == remaining,
				"Golpe real em %s reduz a resistência a %d (ação %s, alvo %s, da posição %s)." %
				[kind, remaining, scene.tool, target.pos, scene.hero]):
			return false
		if remaining > 0:
			if not _check(target.hp == remaining and game.count(kind) == previous_count
					and not game.pending_rewards.has(receipt), "Veio de %s perde resistência antes de liberar itens." % kind):
				return false
			if inspect and not await _capture("%s_0%d_dano" % [kind, initial_hp - remaining + 1]):
				return false
			await driver.advance(0.43)
			if inspect and kind == "iron" and remaining == initial_hp - 1:
				await driver.tap_key(KEY_M)
				if not await _resume_from_map(driver):
					return false
				scene.enemies.clear()
				target = {}
				for ore: Dictionary in scene.world.resources:
					if ore.id == vein_id:
						target = ore
						break
				if not _check(not target.is_empty() and target.hp == remaining,
						"Resistência intermediária do ferro sobrevive a Salvar e Continuar."):
					return false
				if not await driver.walk_to(stance):
					return false
				driver.steer(facing)
				await driver.advance(0.07)
				driver.release_all()
				await driver.tap_key(KEY_4)
		else:
			if not _check(scene.show_removed_mineral(target) and game.count(kind) == previous_count,
					"A quebra de %s fica visível antes da coleta." % kind):
				return false
			if inspect and not await _capture(kind + "_04_quebra"):
				return false
	var piles: Array = game.visible_ground_rewards().filter(func(pile: Dictionary) -> bool: return pile.id == receipt)
	if not _check(piles.size() == 1 and piles[0].items == {kind: 1}, "A quebra de %s deixa um único item no chão." % kind):
		return false
	var drop: Vector2 = piles[0].position
	await driver.advance(0.29)
	if inspect and not await _capture(kind + "_05_no_chao"):
		return false
	await driver.advance(0.21)
	if game.pending_rewards.has(receipt) and not await driver.walk_to(drop):
		return false
	await driver.advance(0.15)
	return _check(game.count(kind) == previous_count + 1 and not game.pending_rewards.has(receipt),
		"Passar pelo saque de %s recolhe exatamente um item." % kind)

func _walk_aurora_guardian_battles(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	game.set_flag("talk_rony")
	game.set_flag("deepest", 12)
	game.clovis = true
	game.set_flag("community")
	game.set_flag(Story.TOOL_MASK, Story.MINE_KIT)
	if not await driver.travel("stone"):
		return false
	for floor: int in [4, 8, 12]:
		game.quest_index = {4: 5, 8: 7, 12: 15}[floor]
		if not await _open_aurora_lift(driver, 12) or not await driver.activate_button("Piso %d" % floor):
			return false
		var arena: Dictionary = world.guardian_arena
		var guard: Dictionary = {}
		for enemy: Dictionary in scene.enemies:
			if enemy.id == arena.get("guardian_id"):
				guard = enemy
				break
		if not _check(world.floor_index == floor and not guard.is_empty() and scene.enemy_has_custom_attack(guard),
				"Guardião de piso %d com combate próprio." % floor):
			return false
		if floor == 4 and not await _try_guardian_loss_and_recovery(driver, guard, arena):
			return false
		arena = world.guardian_arena
		scene.enemies.clear()
		await driver.advance(0.45)
		var patterns: Array = AuroraFoe.GUARDIANS[floor].patterns
		for index in range(patterns.size()):
			if not await _exercise_guardian_pattern(driver, guard, arena, floor, patterns[index], index):
				return false
		if not await _finish_guardian_duel(driver, guard, arena, floor):
			return false
		if not _check(game.equipment == 0 and game.hp > 0.0, "Piso %d vencido com espada inicial." % floor):
			return false
		if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
			return false
		await driver.tap_key(KEY_M)
		if not await _resume_from_map(driver) or not await _open_aurora_lift(driver, 12):
			return false
		if not await driver.activate_button("Piso %d" % floor):
			return false
		if not _check(scene.enemies.all(func(enemy: Dictionary) -> bool: return enemy.id != guard.id)
				and game.flag("boss%d" % floor), "Recarga preserva a vitória e a identidade no piso %d." % floor):
			return false
		scene.enemies.clear()
		await driver.advance(0.42)
		if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
			return false
	return world.region == "stone"

func _try_guardian_loss_and_recovery(driver: Driver, guard: Dictionary, arena: Dictionary) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	scene.enemies.clear()
	if not await driver.walk_to(arena.spawn - Vector2(47, 0)):
		return false
	var items: Dictionary = game.inventory.duplicate(true)
	var guard_id: String = guard.id
	game.hp = 3.0
	scene.hurt_timer = 0.0
	_stage_combat_foe(scene, guard, arena.spawn)
	await driver.advance(1.18)
	if not _check(world.region == "farm" and scene.ui.modal and not game.flag("boss4")
			and game.inventory == items and game.hp > 0.0 and scene._foe_remains.is_empty(),
			"Perder o duelo devolve o jogador à fazenda com a mochila e o guardião intactos.") \
			or not await _capture("04_recuperacao_do_jogador") or not await driver.activate_button("Respirar e continuar"):
		return false
	if not await driver.travel("stone") or not await _open_aurora_lift(driver, 12) or not await driver.activate_button("Piso 4"):
		return false
	var retry: Array = scene.enemies.filter(func(enemy: Dictionary) -> bool: return enemy.id == guard_id)
	if not _check(retry.size() == 1 and retry[0].hp == retry[0].max_hp and not retry[0].has("aurora_attack"),
			"Voltar pelo elevador reinicia o combate, com o mesmo adversário."):
		return false
	guard.assign(retry[0])
	return true

func _exercise_guardian_pattern(driver: Driver, guard: Dictionary, arena: Dictionary,
		floor: int, profile: Dictionary, index: int) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	var anchor: Vector2 = arena.spawn
	var start := anchor - Vector2(48, 0)
	var name: String = profile.id
	var is_ring := name == "ring"
	scene.enemies.clear()
	game.hp = game.max_hp()
	scene.hurt_timer = 0.0
	if not await driver.walk_to(start):
		return false
	guard.guardian_cycle = index
	_stage_combat_foe(scene, guard, anchor)
	scene.ui._process(scene.ui.toast_timer)
	if is_ring:
		scene.ui.toast("Jornada salva.")
	await driver.advance(0.16)
	if is_ring and not _check(not scene.ui.toast_label.visible and scene.ui.toast_timer > 0.0,
			"O aviso de salvamento espera enquanto a área do anel precisa ficar visível."):
		return false
	var action: Dictionary = guard.get("aurora_attack", {})
	var first_pose: Dictionary = scene.enemy_draw_sample(guard, "guardian", 72.0)
	if not _check(action.get("phase") == "windup" and action.profile.id == name and first_pose.frame == 3
			and action.has("hole") == is_ring, "Padrão %s do piso %d tem aviso e primeira pose." % [name, floor]):
		return false
	var texture: Texture2D = scene.art.motion_texture(first_pose.path)
	if not _check(texture != null and texture.get_size() == Vector2(336, 336),
			"Piso %d tem nove poses de arte própria." % floor) or not await _capture("%02d_%s_aviso" % [floor, name]):
		return false
	# Use ordinary movement and the ground indicator, with no invulnerability.
	var escape := Vector2.ZERO
	match name:
		"ring": escape = Vector2.RIGHT
		"pulse": escape = Vector2.LEFT
		_: escape = Vector2.DOWN
	var distance := 32.0
	if name == "sweep":
		distance = 55.0 if floor == 12 else 70.0
		if floor == 12:
			escape = Vector2.LEFT
	var target: Vector2 = scene.hero + escape * distance
	if not _check(world.enemy_can_engage(guard, target) and world.has_line_of_sight(scene.hero, target),
			"A arena permite sair do aviso de %s sem sair da luta." % name) or not _walk_guard_lane(driver, target):
		return false
	await driver.advance(float(profile.windup) + float(profile.active) - 0.34)
	print("GUARDIAN dodge %d %s phase=%s contact=%s hp=%.0f from=%s player=%s" % [floor, name,
		action.phase, action.contact, game.hp, action.from, scene.hero])
	if is_ring and not _check(scene.ui.toast_label.visible and scene.ui.toast_label.text == "Jornada salva.",
			"O aviso reaparece durante a recuperação com a mensagem intacta."):
		return false
	if not _check(action.phase == "recover" and not action.contact and game.hp == game.max_hp()
			and world.enemy_can_engage(guard, scene.hero) and guard.guardian_cycle == index + 1,
			"O jogador evita %s a pé dentro da arena e o ciclo avança." % name) \
			or not await _capture("%02d_%s_esquiva" % [floor, name]):
		return false

	scene.enemies.clear()
	if not await driver.walk_to(start):
		return false
	guard.guardian_cycle = index
	_stage_combat_foe(scene, guard, anchor)
	await driver.advance(float(profile.windup) + float(profile.active) * 0.70)
	action = guard.get("aurora_attack", {})
	var attack_pose: Dictionary = scene.enemy_draw_sample(guard, "guardian", 72.0)
	if not _check(action.get("phase") == "attack" and attack_pose.frame == 5 and action.contact
			and is_equal_approx(game.max_hp() - game.hp, float(profile.damage)), "%s acerta uma vez no chão marcado." % name) \
			or not await _capture("%02d_%s_contato" % [floor, name]):
		return false
	await driver.advance(float(profile.recover) + 0.18)
	return _check(is_equal_approx(game.max_hp() - game.hp, float(profile.damage))
		and AuroraArena.contains(arena, guard.pos, world.BODY_HALF), "%s mantém o contato único e o guardião dentro da arena." % name)

func _finish_guardian_duel(driver: Driver, guard: Dictionary, arena: Dictionary, floor: int) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	game.hp = game.max_hp()
	game.energy = game.max_energy()
	scene.hurt_timer = 0.0
	scene.enemies.clear()
	if not await driver.walk_to(arena.spawn - Vector2(43, 0)):
		return false
	guard.guardian_cycle = 0
	_stage_combat_foe(scene, guard, arena.spawn)
	guard.cooldown = 0.25
	if not _check(guard.hp == guard.max_hp and guard.hp > 20.0, "O duelo começa com o guardião com vida cheia."):
		return false
	if not await _duel_with_inputs(driver, guard, floor):
		return false
	var receipt: String = "combat:" + game.current_dungeon_namespace() + ":" + str(guard.id)
	var piles: Array[Dictionary] = game.visible_ground_rewards()
	if not _check(piles.size() == 1 and piles[0].id == receipt and scene._foe_remains.size() == 1,
			"A derrota produz uma pose e uma recompensa física no piso %d." % floor) \
			or not await _capture("%02d_derrota" % floor):
		return false
	var money: int = game.money
	if not await driver.walk_to(piles[0].position):
		return false
	await driver.advance(0.52)
	return _check(game.money == money + 25 and game.visible_ground_rewards().is_empty(),
		"A recompensa do piso %d é recolhida por proximidade." % floor)

func _duel_with_inputs(driver: Driver, guard: Dictionary, floor: int, provisions := false) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	await driver.tap_key(KEY_5)
	var stew_before: int = game.count("stew")
	var swings := 0
	var struck_back := false
	for exchange in range(240):
		if not scene.enemies.has(guard) or world.region != "mine":
			break
		var action: Dictionary = guard.get("aurora_attack", {})
		if action.get("phase") == "windup":
			var evade := _guardian_evade_spot(world, guard, scene.hero, action)
			if not _walk_guard_lane(driver, evade):
				return false
		if action.get("phase") in ["windup", "attack"]:
			await driver.advance(0.08)
			continue
		if scene.sword_active or scene.attack_timer > 0.0:
			await driver.advance(0.10)
			continue
		if provisions and game.hp < 43.0:
			await driver.tap_key(KEY_Q)
		var feet: Vector2 = guard.pos
		var approach := _guardian_sword_spot(world, guard, scene.hero)
		if not await driver.walk_to(approach):
			return false
		var aim := Vector2(scene.hero).direction_to(feet)
		driver.steer(aim)
		await driver.advance(0.035)
		driver.release_all()
		await driver.tap_key(KEY_SPACE)
		await driver.advance(0.22)
		swings += 1
		if scene.hurt_timer > 0.0:
			struck_back = true
	var receipt: String = "combat:" + game.current_dungeon_namespace() + ":" + str(guard.id)
	var defeated: bool = (world.is_abyss_expedition() or game.flag("boss%d" % floor)) \
		and game.removed.has(guard.id) and game.reward_receipts.has(receipt)
	if not _check(defeated and world.region == "mine" and swings > 1 and (provisions or game.count("stew") == stew_before),
			"A espada derrota o guardião do piso %d em %d golpes tentados." % [floor, swings]):
		return false
	print("GUARDIAN floor=%d swings=%d hp=%.0f retaliated=%s" % [floor, swings, game.hp, struck_back])
	return true

func _walk_guard_lane(driver: Driver, target: Vector2) -> bool:
	var stalled := 0
	for tick in range(86):
		var position: Vector2 = driver.main.hero
		if position.distance_to(target) <= 3.2:
			driver.release_all()
			return true
		driver.steer(target - position)
		driver.step()
		stalled = stalled + 1 if Vector2(driver.main.hero).distance_squared_to(position) < 0.0001 else 0
		if driver.main.ui.modal or stalled > 20:
			break
	driver.release_all()
	return driver.fail("A linha direta da arena ficou bloqueada em %s antes de %s" % [driver.main.hero, target])

func _guardian_evade_spot(world: Node, guard: Dictionary, at: Vector2, action: Dictionary) -> Vector2:
	if _outside_guard_warning(at, action):
		return at
	var best := at
	var penalty := INF
	for radius: float in [17, 29, 42, 57, 71, 88, 104]:
		for spoke in range(8):
			var probe := at + Vector2.from_angle(TAU * spoke / 8.0) * radius
			var distance := at.distance_squared_to(probe)
			if distance >= penalty or not world.enemy_can_engage(guard, probe) or not world.has_line_of_sight(at, probe):
				continue
			if _outside_guard_warning(probe, action):
				penalty = distance
				best = probe
	return best

func _outside_guard_warning(at: Vector2, action: Dictionary) -> bool:
	for sample: Vector2 in [at, at + Vector2(5, 0), at - Vector2(5, 0), at + Vector2(0, 5), at - Vector2(0, 5)]:
		if Geometry2D.is_point_in_polygon(sample, action.area) \
				and (not action.has("hole") or not Geometry2D.is_point_in_polygon(sample, action.hole)):
			return false
	return true

func _guardian_sword_spot(world: Node, guard: Dictionary, at: Vector2) -> Vector2:
	var feet: Vector2 = guard.pos
	if at.distance_to(feet) < 47.0 and world.has_line_of_sight(at, feet):
		return at
	var best := at
	var distance := INF
	for spoke in range(8):
		var probe := feet + Vector2.from_angle(TAU * spoke / 8.0) * 38.0
		if at.distance_squared_to(probe) < distance and world.enemy_can_engage(guard, probe) \
				and world.has_line_of_sight(probe, feet) and world.boundary_transition(probe).is_empty():
			best = probe
			distance = at.distance_squared_to(probe)
	return best

func _walk_aurora_arenas(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	game.set_flag("talk_rony")
	game.set_flag("deepest", 12)
	game.set_flag(Story.TOOL_MASK, Story.MINE_KIT)
	if not await driver.travel("stone"):
		return false
	for floor: int in [4, 8, 12]:
		game.hp = game.max_hp()
		game.energy = game.max_energy()
		if not await _open_aurora_lift(driver, 12) or not await driver.activate_button("Piso %d" % floor):
			return false
		var arena: Dictionary = world.guardian_arena.duplicate(true)
		if not _check(world.floor_index == floor and not arena.is_empty()
				and arena.rows == AuroraArena.PROFILES[floor].rows, "O piso %d usa a planta prevista." % floor):
			return false
		var guard: Dictionary = {}
		for enemy: Dictionary in scene.enemies:
			if enemy.id == arena.guardian_id:
				guard = enemy
				break
		var canonical: Dictionary = world.dungeon_view.roster[arena.guardian_id]
		var original: Dictionary = game.prepare_dungeon_floor(floor, false)
		if not _check(not guard.is_empty() and guard.pos == arena.spawn and canonical.kind == "guardian"
				and original.valid and world.dungeon_view.data.tiles == original.data.tiles,
				"A arena reposiciona o guardião e preserva a planta canônica."):
			return false
		# Ambient enemies are separate. Keep the original guardian and its AI.
		scene.enemies = [guard]
		await driver.advance(0.45)
		var refuge := TileGrid.center(arena.entrance)
		if not await driver.walk_to(refuge):
			return false
		await driver.advance(3.1)
		if not _check(not guard.has("aurora_attack") and not world.enemy_can_engage(guard, scene.hero)
				and Vector2(guard.pos).distance_to(arena.spawn) < 1.0, "O acesso ao piso %d deixa espaço para se preparar." % floor):
			return false

		if not await _measure_arena_dash(driver, arena, Vector2.RIGHT) or not await _measure_arena_dash(driver, arena, Vector2.UP):
			return false
		if not await driver.walk_to(arena.spawn + Vector2(-51, 24)):
			return false
		for tick: int in range(145):
			if guard.get("aurora_attack", {}).get("phase") == "windup":
				break
			driver.step()
		if not _check(guard.get("aurora_attack", {}).get("phase") == "windup" and AuroraArena.contains(arena, guard.pos, world.BODY_HALF),
				"O guardião do piso %d anuncia um ataque dentro da arena." % floor):
			return false
		scene.ui._process(scene.ui.toast_timer)
		if not await _capture("arena_piso_%02d" % floor):
			return false
		if not await driver.walk_to(refuge):
			return false
		var safe_hp: float = game.hp
		await driver.advance(3.1)
		if not _check(game.hp == safe_hp and not guard.has("aurora_attack")
				and Vector2(guard.pos).distance_to(arena.spawn) < 1.0,
				"O guardião do piso %d volta para o centro e a retirada fica segura." % floor):
			return false
		print("Arena | piso %02d | dois eixos de esquiva, antecipação e retirada confirmados." % floor)

		if floor == 4 and not await _finish_arena_sample_guardian(driver, arena, guard):
			return false
		var floor_key: String = game.current_dungeon_namespace()
		if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
			return false
		await driver.tap_key(KEY_M)
		if not await _resume_from_map(driver) or not await _open_aurora_lift(driver, 12):
			return false
		if not await driver.activate_button("Piso %d" % floor):
			return false
		if not _check(world.guardian_arena == arena and game.current_dungeon_namespace() == floor_key,
				"Elevador e recarga preservam a planta e a identidade do piso %d." % floor):
			return false
		var undefeated: bool = scene.enemies.any(func(enemy: Dictionary) -> bool: return enemy.id == arena.guardian_id)
		if not _check(undefeated == (floor != 4), "A presença após recarga respeita o resultado do guardião."):
			return false
		scene.enemies.clear()
		await driver.advance(0.42)
		if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
			return false
	return true

func _measure_arena_dash(driver: Driver, arena: Dictionary, direction: Vector2) -> bool:
	var scene := driver.main
	if not await driver.walk_to(arena.spawn - direction * 64.0):
		return false
	if scene.dash_cooldown > 0.0:
		await driver.advance(scene.dash_cooldown + 0.03)
	var from: Vector2 = scene.hero
	driver.steer(direction)
	await driver.tap_key(KEY_CTRL)
	driver.release_all()
	await driver.advance(0.28)
	var moved: Vector2 = scene.hero - from
	return _check(absf(moved.dot(direction) - 100.8) < 0.6 and absf(moved.dot(direction.orthogonal())) < 0.6
		and AuroraArena.contains(arena, scene.hero, scene.world.BODY_HALF),
		"A esquiva real percorre 100,8 px no eixo %s dentro da arena." % direction)

func _finish_arena_sample_guardian(driver: Driver, arena: Dictionary, guard: Dictionary) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	if not await driver.walk_to(arena.spawn - Vector2(37, 0)):
		return false
	# Exercise the real sword contact, reward and save with a final hit.
	guard.hp = 1.0
	driver.steer(scene.hero.direction_to(guard.pos))
	driver.step()
	driver.release_all()
	await driver.tap_key(KEY_5)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.48)
	var receipt: String = "combat:" + game.current_dungeon_namespace() + ":" + str(guard.id)
	var descent := _portal_named(scene.world, "mine_descend")
	if not _check(game.flag("boss4") and game.removed.has(guard.id) and game.reward_receipts.has(receipt)
			and not descent.is_empty() and scene.dungeon_gate_reason(descent).is_empty(),
			"A derrota usa o ID original do guardião e libera a descida."):
		return false
	var pile := {}
	for drop: Dictionary in game.visible_ground_rewards():
		if drop.id == receipt:
			pile = drop
			break
	if not _check(not pile.is_empty() and scene.world.walkable(pile.position),
			"A recompensa cai em um ponto transitável da arena."):
		return false
	var money: int = game.money
	if not await driver.walk_to(pile.position):
		return false
	return _check(game.money == money + 25 and game.visible_ground_rewards().is_empty(),
		"A recompensa do guardião é recolhida a pé.")

func _walk_clovis_core_guide(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	# Previously earned workshop parts and elevator stops are fixtures.
	game.quest_index = 16
	game.set_flag("talk_rony")
	game.set_flag("boss8")
	game.set_flag(BlueChamber.PHASE_FLAG, BlueChamber.Phase.SENT)
	game.set_flag("deepest", AuroraCore.FLOOR)
	if not await driver.travel("stone") or not await driver.walk_to(ClovisWorkshop.APPROACH[0]) \
			or not await driver.walk_to(ClovisWorkshop.APPROACH[1]):
		return false
	if not await driver.cross_portal(_portal_named(world, "enter_" + ClovisWorkshop.AREA)) \
			or not await driver.walk_to(ClovisWorkshop.BENCH_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(not game.clovis and not game.flag(ClovisCoreGuide.INVITED)
			and not _has_enabled_dialogue_button(scene.ui.panel, "Restaurar Clóvis"),
			"A oficina ainda exige o reparo."):
		return false
	if not await driver.activate_button("Voltar"):
		return false
	for id: String in game.CLOVIS_REPAIR_COST:
		game.add(id, game.CLOVIS_REPAIR_COST[id])
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Restaurar Clóvis") or not await _speak_to_resident(driver, "clovis"):
		return false
	if not _check(game.flag("awake_talk") and _panel_contains(scene, "Obrigado por ficar"),
			"A ajuda sucede ao diálogo em que Clóvis desperta."):
		return false
	if not await driver.activate_button("Até logo") or not await _speak_to_resident(driver, "clovis") \
			or not await driver.activate_button("Combinar a inspeção do Núcleo Azul"):
		return false
	if not _check(not game.flag(ClovisCoreGuide.INVITED) and _panel_contains(scene, "guincho de serviço"),
			"Clóvis explica o encontro antes de aceitar."):
		return false
	if not await _capture("01_convite_na_oficina") or not await driver.activate_button("Convidar Clóvis para ler os condutos"):
		return false
	var supplies: Dictionary = game.inventory.duplicate()
	if not _check(game.clovis and game.flag(ClovisCoreGuide.INVITED) and game.last_save_result.success,
			"O convite é voluntário e fica salvo."):
		return false
	if not await driver.cross_portal(_portal_named(world, "exit_" + ClovisWorkshop.AREA)) \
			or not await driver.walk_to(ClovisWorkshop.APPROACH[1]) \
			or not await driver.walk_to(Quarry.LIFT_APPROACH + Vector2(0, 42)) \
			or not await _open_aurora_lift(driver, AuroraCore.FLOOR) \
			or not await driver.activate_button("Piso 12"):
		return false
	var layout: Dictionary = world.core_layout.duplicate(true)
	await driver.advance(0.44)
	if not _check(scene._clovis_core_guide.actor.is_empty() and not layout.is_empty(),
			"Clóvis aguarda a liberação do Núcleo."):
		return false
	# The guardian fight is covered separately. Preserve both actual gates.
	scene.enemies.clear()
	game.set_flag("boss12")
	await driver.advance(0.1)
	if not _check(scene._clovis_core_guide.actor.is_empty(), "Clóvis também aguarda os sinais da comunidade."):
		return false
	game.set_flag("community")
	await driver.advance(0.1)
	if not _check(scene.npc_states.get("clovis", {}).get("area") == "mine"
			and game.preview_resident_positions.clovis.area == ClovisWorkshop.AREA,
			"Clóvis está junto à raiz. O save mantém a posição de retorno da oficina."):
		return false
	if not await _speak_to_resident(driver, "clovis") or not await driver.activate_button("Ler conduto · Vínculo"):
		return false
	await driver.advance(0.38)
	if not _check(scene.npc_states.clovis.moving and game.core_channels() == 0,
			"Clóvis caminha até o conduto de Vínculo antes de interpretá-lo."):
		return false
	if not await _capture("02_seguindo_o_cobre"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	scene.enemies.clear()
	await driver.advance(0.44)
	if not _check(game.flag(ClovisCoreGuide.INVITED) and game.flags.get(ClovisCoreGuide.TARGET) == 3
			and game.core_channels() == 0 and world.core_layout == layout, "Continuar retoma a leitura escolhida."):
		return false
	if not await _wait_for_clovis_reading(driver, 3) or not await _speak_to_resident(driver, "clovis"):
		return false
	if not _check(_panel_contains(scene, "reúne os sinais") and _panel_contains(scene, "encaixe 3")
			and game.core_channels() == 0, "A leitura mostra o traçado e explica o encaixe sem ativá-lo."):
		return false
	if not await _capture("03_leitura_do_vinculo") or not await driver.activate_button("Continuar no piso"):
		return false
	if not await driver.walk_to(layout.stations[2].pos):
		return false
	await driver.tap_key(KEY_E)
	if not _check(game.core_channels() == 4 and not game.flag("restored"),
			"O jogador acessa e liga o encaixe mesmo com Clóvis ao lado."):
		return false
	if not await _speak_to_resident(driver, "clovis") or not _check(_panel_contains(scene, "já responde"),
			"Clóvis reconhece o sinal restaurado."):
		return false
	if not await driver.activate_button("Ler conduto · Retorno") or not await _wait_for_clovis_reading(driver, 2):
		return false
	if not await _speak_to_resident(driver, "clovis") or not await driver.activate_button("Pode voltar à oficina"):
		return false
	await driver.advance(0.1)
	if not _check(scene._clovis_core_guide.actor.is_empty() and not game.flag(ClovisCoreGuide.INVITED),
			"Dispensar retira Clóvis e conserva o trecho já ligado."):
		return false
	for index: int in [0, 1]:
		if not await driver.walk_to(layout.stations[index].pos):
			return false
		await driver.tap_key(KEY_E)
	if not _check(game.core_channels() == AuroraCore.ALL_CHANNELS and not game.flag("restored"),
			"A ajuda é opcional e os três sinais ainda exigem confirmação."):
		return false
	if not await driver.walk_to(layout.approach):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Estabilizar a conexão") or not await driver.activate_button("Voltar ao piso"):
		return false
	var same_stock: bool = game.inventory.size() == supplies.size() and supplies.keys().all(
		func(id: String) -> bool: return game.count(id) == int(supplies[id]))
	if not _check(same_stock and game.flag("restored") and game.last_save_result.success,
			"A leitura preserva recursos e o jogador decide a estabilização."):
		return false
	if not await driver.cross_portal(_portal_named(world, "mine_ascend")) \
			or not await driver.walk_to(Quarry.LIFT_APPROACH + Vector2(0, 42)) \
			or not await driver.walk_to(ClovisWorkshop.SILL + Vector2(0, 40)) \
			or not await driver.cross_portal(_portal_named(world, "enter_" + ClovisWorkshop.AREA)):
		return false
	await driver.advance(0.36)
	return _check(game.clovis and scene.npc_states.clovis.area == ClovisWorkshop.AREA,
		"Clóvis continua desperto e acessível na oficina.") and await _capture("04_volta_a_oficina")

func _wait_for_clovis_reading(driver: Driver, selection: int) -> bool:
	var scene := driver.main
	for index in range(48):
		if scene._clovis_core_guide.socket_ready(selection):
			return true
		await driver.advance(0.25)
	return _check(false, "Clóvis percorreu o chão livre até o conduto %d." % selection)

func _walk_aurora_core(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	# Isolate the final objective from the preceding campaign and companion arcs.
	game.quest_index = 16
	game.clovis = true
	game.set_flag("community")
	game.set_flag("talk_rony")
	game.set_flag("boss8")
	game.set_flag("deepest", AuroraCore.FLOOR)
	var supplies: Dictionary = game.inventory.duplicate()
	if not await driver.travel("stone") or not await _open_aurora_lift(driver, AuroraCore.FLOOR):
		return false
	if not await driver.activate_button("Piso 12"):
		return false
	var layout: Dictionary = world.core_layout.duplicate(true)
	if not _check(world.floor_index == AuroraCore.FLOOR and not layout.is_empty() and world._core_texture != null
			and not layout.trail.is_empty() and layout.stations.size() == 3,
			"O piso 12 tem a Raiz-Mãe, um percurso visível e três encaixes."):
		return false
	scene.enemies = scene.enemies.filter(func(enemy: Dictionary) -> bool: return enemy.kind == "guardian")
	await driver.advance(0.42)
	if not await driver.walk_to(layout.approach) or not await _capture("01_aproximacao_do_nucleo"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "guardião mantém")
			and not _has_enabled_dialogue_button(scene.ui.panel, "Estabilizar a conexão"),
			"O núcleo anuncia a contenção enquanto o guardião está ativo."):
		return false
	if not await driver.activate_button("Voltar ao piso"):
		return false
	if not await driver.walk_to(layout.stations[2].pos):
		return false
	await driver.tap_key(KEY_E)
	if not _check(game.core_channels() == 0 and not game.flag("restored")
			and "guardião ainda" in scene.ui.toast_label.text,
			"A interação com o terceiro conduto fica bloqueada antes da vitória."):
		return false

	# Combat validation belongs to BL-038. Continue with the recorded outcome.
	game.set_flag("boss12")
	scene.enemies.clear()
	game.set_flag("community", false)
	await driver.tap_key(KEY_E)
	if not _check(game.core_channels() == 0 and "comunidade" in scene.ui.toast_label.text,
			"A vitória sozinha não substitui os sinais reunidos na vila."):
		return false
	game.set_flag("community")
	await driver.tap_key(KEY_E)
	if not _check(game.core_channels() == 4 and not game.quest_ready(), "O Vínculo pode ser reconectado primeiro."):
		return false
	scene.ui._process(scene.ui.toast_timer)
	await driver.advance(0.12)
	if not await _capture("02_primeiro_conduto_conectado"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(game.core_channels() == 4 and "já conduz" in scene.ui.toast_label.text,
			"Um segundo toque no mesmo encaixe mantém um único conduto ativo."):
		return false

	if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not await _open_aurora_lift(driver, AuroraCore.FLOOR):
		return false
	if not await driver.activate_button("Piso 12"):
		return false
	scene.enemies.clear()
	await driver.advance(0.42)
	if not _check(world.core_layout == layout and game.core_channels() == 4 and not game.flag("restored"),
			"Subir, salvar e retomar pelo elevador preserva o primeiro conduto e as posições."):
		return false
	if not await driver.walk_to(layout.stations[0].pos):
		return false
	await driver.tap_key(KEY_E)
	if not _check(game.core_channels() == 5, "O conduto de Escuta se soma ao Vínculo."):
		return false
	if not await driver.walk_to(layout.approach):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "2 de 3 condutos conectados")
			and not _has_enabled_dialogue_button(scene.ui.panel, "Estabilizar a conexão"),
			"O núcleo mostra o progresso e aguarda o último conduto."):
		return false
	if not await driver.activate_button("Voltar ao piso") or not await driver.walk_to(layout.stations[1].pos):
		return false
	await driver.tap_key(KEY_E)
	if not _check(game.core_channels() == AuroraCore.ALL_CHANNELS and not game.quest_ready(),
			"Completar os três condutos habilita ouvir a raiz."):
		return false
	# JSON number types may change on load. The quantities and item IDs must match.
	var same_stock: bool = game.inventory.size() == supplies.size() and supplies.keys().all(
		func(id: String) -> bool: return game.count(id) == int(supplies[id]))
	if not _check(same_stock, "Os condutos conservam todos os itens da mochila."):
		return false
	if not await driver.walk_to(layout.approach):
		return false
	await driver.tap_key(KEY_E)
	if not await _capture("03_pronto_para_escutar") or not await driver.activate_button("Voltar ao piso"):
		return false
	if not _check(not game.flag("restored") and game.core_channels() == AuroraCore.ALL_CHANNELS,
			"Voltar conserva os condutos e permite escolher o momento da confirmação."):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Estabilizar a conexão"):
		return false
	if not _check(world.region == "mine" and world.floor_index == AuroraCore.FLOOR
			and game.quest_ready() and _panel_contains(scene, "A terra respira"),
			"A restauração acontece no Núcleo e abre o desfecho do capítulo."):
		return false
	if not await driver.activate_button("Voltar ao piso"):
		return false
	scene.ui._process(scene.ui.toast_timer)
	await driver.advance(0.12)
	if not await _capture("04_raiz_estavel"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	scene.enemies.clear()
	await driver.advance(0.42)
	await driver.tap_key(KEY_E)
	if not _check(game.flag("restored") and world.core_layout == layout and _panel_contains(scene, "voltou a escutar")
			and not _has_enabled_dialogue_button(scene.ui.panel, "Estabilizar a conexão"),
			"A recarga mantém a aparência estável e uma única confirmação."):
		return false
	if not await driver.activate_button("Voltar ao piso"):
		return false
	var money: int = game.money
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Concluir missão e ler a próxima página"):
		return false
	if not _check(game.quest_index == 17 and game.reward_receipts.has("quest:16") and game.money == money + 40,
			"O Diário paga uma vez e mantém a volta para Lunavale como próximo objetivo."):
		return false
	if not await driver.activate_button("Continuar a jornada"):
		return false
	return await driver.cross_portal(_portal_named(world, "mine_ascend")) and world.region == "stone"

func _walk_aurora_progression(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("stone") or not await _open_aurora_lift(driver, 0):
		return false
	if not _check(_panel_contains(scene, "Rony conhece a abertura"),
			"O elevador explica a trava inicial de Rony."):
		return false
	if not await _capture("01_guincho_travado") or not await driver.activate_button("Voltar a Pedra Clara"):
		return false
	if not await driver.travel("marsh") or not await _speak_to_resident(driver, "rony") \
			or not await driver.activate_button("Até logo") or not await driver.travel("stone"):
		return false
	if not await _open_aurora_lift(driver, 0):
		return false
	if not _check(_panel_contains(scene, "Siga os trilhos até a entrada"),
			"O elevador aponta a entrada quando ainda não há marco de retorno."):
		return false
	if not await driver.activate_button("Voltar a Pedra Clara"):
		return false
	if not await driver.cross_portal(_portal_named(world, "enter_mine")):
		return false

	for level in range(1, 13):
		await driver.advance(0.44)
		if not _check(world.floor_index == level and world.region == "mine" and int(game.flags.get("deepest", 0)) == level,
				"O piso %d só entra na lista ao ser alcançado." % level):
			return false
		if not _check(world.visual_terrain_renderer.is_valid(), "O piso %d usa o terreno da Aurora." % level):
			return false
		if level in [1, 5, 9] and not capture_dir.is_empty():
			scene.ui._process(scene.ui.toast_timer)
			if not await _capture("04_terreno_piso_%02d" % level):
				return false
		# Keep the real guardian for gate checks and isolate the paths from ambient combat.
		scene.enemies = scene.enemies.filter(func(enemy: Dictionary) -> bool: return enemy.kind == "guardian")
		var descent := _portal_named(world, "mine_descend")
		if level in Quarry.LIFT_STOPS:
			var instance: String = world.dungeon_view.identity
			if level < 12 and not await _test_blocked_aurora_descent(driver, descent, level, "guardião precisa repousar"):
				return false
			var opened_chest := ""
			if level == 4:
				opened_chest = await _open_aurora_checkpoint_chest(driver)
				if opened_chest.is_empty():
					return false
			var money_after_loot: int = game.money
			if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
				return false
			await driver.tap_key(KEY_M)
			if not await _resume_from_map(driver):
				return false
			if not await driver.walk_to(Quarry.LIFT_APPROACH):
				return false
			if not capture_dir.is_empty():
				scene.ui._process(scene.ui.toast_timer)
				if not await _capture("02_guincho_piso_%02d" % level):
					return false
			if not await _open_aurora_lift(driver, level) or not await _capture("03_painel_piso_%02d" % level):
				return false
			if not await driver.activate_button("Piso %d" % level):
				return false
			if not _check(world.floor_index == level and world.dungeon_view.identity == instance
					and scene.enemies.any(func(enemy: Dictionary) -> bool: return enemy.kind == "guardian"),
					"O elevador retoma o mesmo piso %d após recarregar, com o guardião ainda presente." % level):
				return false
			if level == 4:
				var roster_entry: Dictionary = world.dungeon_view.roster.get(opened_chest, {})
				if not _check(roster_entry.get("removed", false) and game.money == money_after_loot,
						"O baú aberto continua recolhido ao retornar pelo elevador, com um só pagamento."):
					return false
				print("Aurora | baú no piso 04 | aberto antes da subida e ainda recolhido após o elevador")
			await driver.advance(0.44)
			# Guardian fights and the campaign all happen separately. Set the results
			# only after the path proved that an undefeated guardian blocks it.
			scene.enemies.clear()
			game.set_flag("boss%d" % level)
			if level == 8:
				if not await _test_blocked_aurora_descent(driver, descent, level, "Clóvis restaurado"):
					return false
				if not await driver.walk_to(TileGrid.center(world.data.spawn)):
					return false
				game.clovis = true
				game.set_flag("community")
			print("Aurora | marco %02d | elevador, recarga e identidade verificados" % level)
		else:
			scene.enemies.clear()
		if level < 12:
			if not await driver.cross_portal(descent):
				return false
		else:
			var core: Dictionary = {}
			for point: Dictionary in world.interactions:
				if point.id == "core":
					core = point
					break
			if not _check(descent.is_empty() and not core.is_empty(), "O Núcleo é o último destino da Aurora."):
				return false
			if not await driver.walk_to(core.pos):
				return false
			await driver.tap_key(KEY_E)
			if not _check(_panel_contains(scene, "O Núcleo Azul"), "O Núcleo pode ser alcançado a pé no piso 12."):
				return false
		print("Aurora | piso %02d | alcançado pelo caminho da expedição" % level)
	return true

func _open_aurora_checkpoint_chest(driver: Driver) -> String:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	var from := TileGrid.cell_at(scene.hero)
	for resource: Dictionary in world.resources:
		if resource.kind != "chest" or not world.walkable(resource.pos):
			continue
		if world.navigation.get_id_path(from, TileGrid.cell_at(resource.pos)).is_empty():
			continue
		if not await driver.walk_to(resource.pos):
			return ""
		var money: int = game.money
		await driver.tap_key(KEY_E)
		if _check(game.removed.has(resource.id) and game.money == money + 30,
				"O primeiro baú alcançável do piso 4 abre pela interação normal."):
			return resource.id
		return ""
	_check(false, "O piso 4 oferece pelo menos um baú alcançável.")
	return ""

func _open_aurora_lift(driver: Driver, deepest: int) -> bool:
	if not await driver.walk_to(Quarry.LIFT_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	var scene := driver.main
	if not _check(_panel_contains(scene, "Elevador da Aurora"), "O painel abre pelo guincho em Pedra Clara."):
		return false
	for level: int in Quarry.LIFT_STOPS:
		var label := "Piso %d" % level
		if not _check(_has_enabled_dialogue_button(scene.ui.panel, label) == (level <= deepest),
				"Disponibilidade do elevador para o piso %d, após alcançar %d." % [level, deepest]):
			return false
	return true

func _test_blocked_aurora_descent(driver: Driver, portal: Dictionary, current: int, reason: String) -> bool:
	if not await driver.walk_to(portal.trigger.get_center()):
		return false
	var scene := driver.main
	return _check(scene.world.floor_index == current and scene.denied_portal == "mine_descend"
		and scene.ui.toast_label.text.contains(reason), "A escada anuncia a trava no piso %d." % current)

func _walk_aurora_returns(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	game.set_flag("talk_rony")
	if not await driver.travel("stone") or not await driver.cross_portal(_portal_named(world, "enter_mine")):
		return false
	for level in range(1, 13):
		if not _check(world.region == "mine" and world.floor_index == level, "Chegada ao piso %d da Aurora." % level):
			return false
		# This route checks geometry and transitions. Combat has separate coverage.
		scene.enemies.clear()
		await driver.advance(0.45)
		var stairs := _portal_named(world, "mine_ascend")
		if not _check(stairs.get("confirm_surface", false), "O piso %d exige confirmação de retorno." % level):
			return false
		var center: Vector2 = stairs.trigger.get_center()
		var cell := TileGrid.cell_at(center)
		var front := TileGrid.center(cell + Vector2i.DOWN)
		var spawn: Vector2i = world.data.spawn
		var exit_cell: Vector2i = world.data.exit
		var north := cell + Vector2i.UP
		if not _check(north.y >= 0 and int(world.data.tiles[north.y][north.x]) == 0 and world.walkable(front),
				"Parede norte e aproximação livres no piso %d." % level):
			return false
		if not _check(not world.navigation.get_id_path(spawn, cell).is_empty(), "Escada alcançável no piso %d." % level):
			return false
		world.navigation.set_point_solid(cell, true)
		var portal_free: bool = not world.navigation.get_id_path(spawn, exit_cell).is_empty()
		world.navigation.set_point_solid(cell, false)
		if not _check(portal_free, "O retorno deixa livre a rota ao fundo do piso %d." % level):
			return false
		if not await driver.walk_to(front) or not await driver.walk_to(center, 3.0, "aurora_exit"):
			return false
		if not _check(scene.ui.screen_id == "aurora_exit", "Pisar na escada abre a confirmação do piso %d." % level):
			return false
		if level in [4, 8, 12] and not await _capture("30_confirmacao_piso_%02d" % level):
			return false
		if not await driver.activate_button("Continuar na mina"):
			return false
		if not _check(world.floor_index == level and not scene.ui.modal, "Cancelar mantém o piso %d." % level):
			return false
		if level in [4, 8, 12]:
			await driver.tap_key(KEY_M)
			if not await _resume_from_map(driver):
				return false
			scene.enemies.clear()
			if not _check(world.floor_index == level and _portal_named(world, "mine_ascend").trigger == stairs.trigger
					and stairs.trigger.has_point(scene.hero), "Continuar preserva o piso %d e a soleira." % level):
				return false
		if not await driver.walk_to(front) or not await driver.cross_portal(stairs):
			return false
		if not _check(world.region == "stone" and world.walkable(scene.hero)
				and game.flag("e2_aurora_returned"), "O piso %d retorna a um ponto seguro em Pedra Clara." % level):
			return false
		print("Aurora | piso %02d | parede norte, cancelamento e retorno confirmados" % level)
		if level < 12:
			scene.set_region("mine", Vector2.ZERO, true, level + 1)
	return true

func _walk_well_repair(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	if not await driver.travel("town") or not await driver.walk_to(TownSquare.WELL_REPAIR_APPROACH):
		return false
	if not await _capture("01_balde_com_alca_partida"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "A alça está partida")
			and not _has_enabled_dialogue_button(scene.ui.panel, "Prender a abraçadeira")
			and not game.flag(TownSquare.WELL_KIT_ACCEPTED), "Examinar o balde mostra o defeito e deixa o pedido por aceitar."):
		return false
	if not await driver.activate_button("Voltar à praça"):
		return false

	# Isolate the follow-up using ore gathered before this particular errand.
	game.inventory["copper"] = 6
	var money: int = game.money
	var experience: int = game.skills.mining
	game.minutes = 525.0
	await driver.advance(14.0)
	if not await driver.cross_portal(_portal_named(world, "enter_bento_workshop")) or not await _speak_to_resident(driver, "bento"):
		return false
	if not await driver.activate_button("Continuar") or not await driver.activate_button("Responder"):
		return false
	if not _check(not _has_enabled_dialogue_button(scene.ui.panel, "Balde da praça"),
			"A abraçadeira só aparece depois de Bento receber o cobre."):
		return false
	if not await driver.activate_button("Perguntar por pedidos") or not await driver.activate_button("Aceitar · Cobre honesto") \
			or not await driver.activate_button("Entregar a Bento"):
		return false
	if not _check(game.count("copper") == 0 and game.money == money + 140 and game.reward_receipts.has("side:s02"),
			"A entrega de cobre mantém seu próprio recibo."):
		return false
	if not await driver.activate_button("Voltar") or not await driver.activate_button("Balde da praça"):
		return false
	if not _check(_panel_contains(scene, "80 ouros") and not game.flag(TownSquare.WELL_KIT_ACCEPTED),
			"Bento apresenta o reparo e o pagamento antes do aceite."):
		return false
	if not await _capture("02_oferta_de_bento") or not await driver.activate_button("Aceitar a abraçadeira de Bento"):
		return false
	if not await driver.activate_button("Até logo") or not await _read_requests_journal(driver, "Em andamento · Balde de volta ao poço"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not _check(game.flag(TownSquare.WELL_KIT_ACCEPTED)
			and not game.reward_receipts.has(TownSquare.WELL_REPAIR_RECEIPT), "Continuar conserva a peça sem aplicar o reparo."):
		return false
	if not await driver.cross_portal(_portal_named(world, "exit_bento_workshop")) \
			or not await driver.walk_to(TownSquare.WELL_REPAIR_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Prender a abraçadeira na alça"):
		return false
	if not _check(game.reward_receipts.has(TownSquare.WELL_REPAIR_RECEIPT)
			and game.money == money + 140 + TownSquare.WELL_REPAIR_FARE
			and game.skills.mining == experience + 25 + TownSquare.WELL_REPAIR_XP
			and game.count("copper") == 0 and game.quest_index == chapter
			and _panel_contains(scene, "O balde volta a servir."),
			"O reparo feito no local usa a peça, rende ouro e XP e preserva a campanha."):
		return false
	if not await driver.activate_button("Voltar à praça") or not await _capture("03_balde_consertado"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not await driver.walk_to(TownSquare.WELL_REPAIR_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "O balde volta a servir.")
			and not _has_enabled_dialogue_button(scene.ui.panel, "Prender a abraçadeira")
			and game.money == money + 140 + TownSquare.WELL_REPAIR_FARE,
			"A alça recuperada e o pagamento sobrevivem à recarga sem repetir a ação."):
		return false
	if not await driver.activate_button("Voltar à praça"):
		return false
	return await _read_requests_journal(driver, "Concluído · Balde de volta ao poço") \
		and await _read_requests_journal(driver, "+80 ouros · 18 XP de Mineração")

func _walk_town(driver: Driver) -> bool:
	var scene := driver.main
	if not await driver.travel("town"):
		return false
	var world: Node = scene.world
	var table: Dictionary = {}
	var signs: Array[String] = []
	for prop: Dictionary in world.props:
		if prop.get("visual_id") == TownSquare.TABLE_ID:
			table = prop
		var furnishing: String = prop.get("furnishing", "")
		if TownSquare.SIGNPOSTS.has(furnishing):
			signs.append(furnishing)
		if not _check(prop.get("asset", "") not in ["oak", "furnishing_table"],
				"A praça usa as árvores e a mesa do próprio kit."):
			return false
	if not _check(not table.is_empty() and signs.size() == TownSquare.SIGNPOSTS.size()
			and world.exits.size() == 4, "Mesa e quatro postes carregam nas estradas da praça."):
		return false
	var behind := TownSquare.TABLE_FOOT - Vector2(0, 33)
	if not _check(world.walkable(behind) and world.walkable(TownSquare.TABLE_APPROACH)
			and not world.walkable(TownSquare.TABLE_FOOT - Vector2(0, 8)),
			"A base da mesa bloqueia o corpo sem impedir passagem atrás e acesso pela frente."):
		return false
	if not await driver.walk_to(behind) or not await driver.walk_to(TownSquare.TABLE_APPROACH):
		return false
	if not await _capture("01_praca_e_mesa"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Uma mesa para todos"), "Aproximar-se da mesa abre a partilha de ensopados."):
		return false
	if not await _capture("02_partilha"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.walk_to(Vector2(640, 570)):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Mural da praça"), "O quadro conserva a lista de pedidos."):
		return false
	if not await driver.activate_button("Voltar ao mundo"):
		return false
	for room: String in ["bento_workshop", "celia_house"]:
		var entrance := _portal_named(world, "enter_" + room)
		if not _check(not entrance.is_empty(), "A fachada tem uma porta física para " + room):
			return false
		if not await driver.walk_to(entrance.trigger.get_center()):
			return false
		if not _check(world.region == room, "O caminho a pé atravessa a soleira de " + room):
			return false
		if not await driver.walk_to(Vector2(400, 350)):
			return false
		if not _check(not scene.world.interior_data.is_empty() and scene.world.walkable(scene.hero),
				"A fachada abre a sala correta em " + room):
			return false
		var door := _portal_named(world, "exit_" + room)
		if not await _capture("03_" + room) or not await driver.walk_to(door.trigger.get_center()):
			return false
		if not _check(world.region == "town" and scene.hero.distance_to(door.arrival) < 5.0,
				"A saída devolve o jogador à mesma fachada."):
			return false
	var routes := [
		["farm", Vector2(477, 576), "04_oeste_fazenda"],
		["stone", Vector2(650, 260), "05_norte_pedra_clara"],
		["lake", Vector2(1124, 546), "06_leste_lago_sereno"],
		["forest", Vector2(765, 820), "07_sul_bosque"],
	]
	for route: Array in routes:
		if not await driver.walk_to(route[1]) or not await _capture(route[2]):
			return false
		if not await driver.travel(route[0]) or not await driver.travel("town"):
			return false
	if not await driver.walk_to(TownSquare.TABLE_APPROACH):
		return false
	await driver.tap_key(KEY_M)
	for label: String in ["mesa comunitária", "ferraria de Bento", "Oeste · Fazenda",
			"Norte · Pedra Clara", "Leste · Lago Sereno", "Sul · Bosque"]:
		if not _check(_panel_contains(scene, label), "O mapa da praça indica " + label):
			return false
	if not await _capture("08_mapa") or not await _resume_from_map(driver):
		return false
	return _check(scene.world.region == "town" and scene.hero.distance_to(TownSquare.TABLE_APPROACH) < 8.0,
		"Continuar restaura a posição na praça.")

func _walk_iara_shop(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("lake") or not await driver.walk_to(Lakeshore.SHOP_FOOT + Vector2(-110, 82)):
		return false
	var entrance := _portal_named(world, "enter_" + IaraShop.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center()),
			"A soleira da fachada está aberta aos pés do jogador."):
		return false
	if not _check(scene.npc_states.iara.area == "lake", "Iara começa a manhã na margem."):
		return false
	if not await _capture("01_fachada"):
		return false
	# Advance the authored schedule without moving either actor or granting a reward.
	game.minutes = 556.0
	if not await _observe_resident_crossing(driver, "iara", entrance):
		return false
	if not await driver.walk_to(entrance.trigger.get_center()):
		return false
	if not _check(world.region == IaraShop.AREA and scene.ui.location_label.text == IaraShop.NAME,
			"Chegar à soleira a pé abre a banca no HUD."):
		return false
	var behind := IaraShop.WORKBENCH_FOOT - Vector2(0, 42)
	if not _check(world.walkable(behind) and world.walkable(IaraShop.WORK_STATION)
			and not world.walkable(IaraShop.WORKBENCH_FOOT - Vector2(0, 10)),
			"A bancada tem base sólida, passagem atrás e estação alcançável."):
		return false
	if not await driver.walk_to(behind) or not await driver.walk_to(Vector2(553, 421)):
		return false
	await driver.advance(3.0)
	if not _check(scene.npc_states.iara.pos.distance_to(IaraShop.WORK_STATION) < 1.0,
			"Iara caminha da porta até o caderno."):
		return false
	if not await _capture("02_interior") or not await _observe_resident_work(driver, "iara", IaraShop.WORK_STATION):
		return false
	if not await _borrow_rod(driver, "banca"):
		return false
	if not _check(scene.has_tool_slot(5) and game.flag("talk_iara"),
			"Iara entrega a vara e registra a pista quando o diálogo é confirmado."):
		return false
	if not await _speak_to_resident(driver, "iara"):
		return false
	driver.step()
	if not _check(scene.resident_work.frames.iara == -1, "Iara baixa o caderno para atender."):
		return false
	if not await driver.activate_button("Ver mercadorias e serviços") or not await _capture("03_atendimento"):
		return false
	if not _check(scene.ui.conversation_speaker.is_empty() and scene.ui.panel.find_child("VillagePortrait", true, false) == null,
			"O gesto termina ao abrir a loja."):
		return false
	var herbs_before: int = game.count("herb")
	if not await driver.activate_button("Usar ervas como isca") \
			or not _check(game.flag(scene.HERBAL_BAIT_FLAG) and game.count("herb") == herbs_before,
				"Iara habilita a isca sem consumir erva na loja."):
		return false
	if not await driver.activate_button("Pescar sem isca") or not _check(not game.flag(scene.HERBAL_BAIT_FLAG),
			"A opção de isca é reversível."):
		return false
	var money_before: int = game.money
	if not await driver.activate_button("1 × Peixe do vale — 80 ouros") or not await driver.activate_button("Até logo"):
		return false
	if not _check(game.money == money_before - 80 and game.count("fish") == 1 and game.collection == {"fish": 1},
			"A compra deve entregar um peixe por 80 ouros, sem descoberta. Ouro %d → %d, peixes %d, caderno %s." %
			[money_before, game.money, game.count("fish"), str(game.collection)]):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Lago Sereno"), "O mapa situa a banca na margem."):
		return false
	if not await _resume_from_map(driver):
		return false
	if not await driver.walk_to(Vector2(405, 451)):
		return false
	if not _check(world.region == IaraShop.AREA and scene.npc_states.iara.area == IaraShop.AREA
			and game.count("fish") == 1 and scene.has_tool_slot(5),
			"Continuar restaura a sala, a moradora e a compra."):
		return false
	if not await _review_resident_family(driver, "iara", Vector2(527, 408)):
		return false
	var exit := _portal_named(world, "exit_" + IaraShop.AREA)
	game.minutes = 705.0
	if not await _observe_resident_crossing(driver, "iara", exit):
		return false
	if not await driver.walk_to(exit.trigger.get_center()):
		return false
	if not _check(world.region == "lake" and scene.hero.distance_to(exit.arrival) <= 5.0,
			"A saída para a margem chega diante da fachada."):
		return false
	if not await _review_iara_pier(driver):
		return false
	# Day four supplies rain in the normal calendar. Iara must use the same door.
	if not await driver.walk_to(Lakeshore.SHOP_FOOT + Vector2(-110, 82)):
		return false
	for night: int in range(3):
		game.sleep_day()
	if not _check(game.day == 4 and game.is_raining() and game.last_save_result.get("success", false),
			"O calendário chega à chuva com progresso válido."):
		return false
	if not await _observe_resident_crossing(driver, "iara", entrance):
		return false
	if not _check(scene.resident_work.frames.iara_fishing == -1, "A chuva guarda a vara e retoma o trabalho na banca."):
		return false
	if not await _capture("05_volta_na_chuva"):
		return false
	if not await driver.travel("town"):
		return false
	return _check(game.last_save_result.get("success", false), "A saída do Lago salva a jornada chuvosa.")

func _walk_iara_pier(driver: Driver) -> bool:
	if not await driver.travel("lake") or not await _borrow_rod(driver):
		return false
	root.get_node("Game").minutes = 705.0
	return await _review_iara_pier(driver)

func _walk_iara_dinner(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	if not await driver.travel("lake") or not await _borrow_rod(driver):
		return false
	game.minutes = 705.0
	await driver.advance(24.0)
	print("Jantar | oferta | minuto %.1f | Iara em %s" % [game.minutes, scene.npc_states.iara.area])
	if not await _speak_to_resident(driver, "iara") or not await driver.activate_button("Pedidos deste morador"):
		return false
	if not _check(_panel_contains(scene, "140 ouros") and _panel_contains(scene, "25 XP de Pesca"),
			"Iara informa o pagamento do jantar antes do aceite."):
		return false
	if not await driver.activate_button("Aceitar · Jantar depois da espera"):
		return false
	if not await driver.activate_button("Voltar") or not await driver.activate_button("Até logo"):
		return false
	if not await _read_requests_journal(driver, "Em andamento · Jantar depois da espera"):
		return false
	if not await driver.walk_to(Vector2(1230, 681)):
		return false
	if not await _fish_from_pier(driver):
		return false
	await driver.advance(0.55)
	if not await _fish_from_pier(driver):
		return false
	var money: int = game.money
	var fish: int = game.count("fish")
	var experience: int = game.skills.fishing
	print("Jantar | entrega | minuto %.1f | Iara em %s" % [game.minutes, scene.npc_states.iara.area])
	if not await _speak_to_resident(driver, "iara") or not await driver.activate_button("Entregar materiais"):
		return false
	if not await driver.activate_button("Entregar a Iara"):
		return false
	if not _check(fish == 4 and game.count("fish") == 1 and game.reward_receipts.has("side:s06")
			and game.money == money + 140 and game.skills.fishing == experience + 25
			and game.quest_index == chapter and _panel_contains(scene, "Concluído · Jantar depois da espera"),
			"A entrega dos três peixes pescados paga a recompensa e deixa um peixe na mochila."):
		return false
	if not await driver.activate_button("Voltar"):
		return false
	if not _check(_panel_contains(scene, "A Dora já recebeu os peixes do jantar."),
			"Iara explica a quem entregou os peixes."):
		return false
	if not await driver.activate_button("Até logo"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	await driver.advance(0.72)
	print("Jantar | recarga | minuto %.1f | Iara em %s" % [game.minutes, scene.npc_states.iara.area])
	if not await _speak_to_resident(driver, "iara"):
		return false
	if not _check(game.reward_receipts.has("side:s06")
			and not _has_enabled_dialogue_button(scene.ui.panel, "Entregar materiais")
			and game.count("fish") == 1 and game.money == money + 140 and game.skills.fishing == experience + 25,
			"O recibo persiste após recarregar e Iara não oferece nova entrega."):
		return false
	if not await driver.activate_button("Até logo"):
		return false
	return await _read_requests_journal(driver, "Concluído · Jantar depois da espera")

func _review_iara_pier(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var pier_views := {}
	for tick: int in range(60 * 24):
		var state: Dictionary = scene.npc_states.iara
		if Vector2(state.pos).distance_to(IaraShop.PIER_STATION) < 0.1:
			break
		driver.step()
		if not _observe_catalog_motion(scene, "iara", scene.npc_states.iara, pier_views):
			return false
		if tick % 120 == 0:
			await process_frame
	if not _check(Vector2(scene.npc_states.iara.pos).distance_to(IaraShop.PIER_STATION) < 0.1
			and not pier_views.is_empty() and scene.resident_work.frames.iara == -1,
			"Iara chega ao píer a pé e guarda o caderno fora da banca."):
		return false
	print("Marcha | iara junto ao píer | vistas %s" % [pier_views.keys()])
	if not _check(Lakeshore.DECK.has_point(IaraShop.PIER_STATION) and world.walkable(IaraShop.PIER_STATION)
			and world.water_at(IaraShop.PIER_FLOAT) and not world.walkable(IaraShop.PIER_FLOAT),
			"O tablado recebe Iara e a boia cai na água fora do píer."):
		return false
	if not await driver.walk_to(IaraShop.PIER_STATION + Vector2(-46, 20)):
		return false
	await driver.advance(0.8)
	if not await _observe_iara_fishing(driver) or not await _speak_to_resident(driver, "iara"):
		return false
	driver.step()
	if not _check(scene.resident_work.pose("iara").is_empty() and scene.resident_work.frames.iara_fishing == -1,
			"A conversa no píer suspende a vara e a linha de Iara."):
		return false
	if not await _observe_village_portrait(driver, "iara", "listen", "píer", "Ver mercadorias e serviços") \
			or not await _capture("04_iara_interrompe_a_pesca"):
		return false
	if not await driver.activate_button("Até logo"):
		return false
	driver.step()
	if not _check(scene.resident_work.pose("iara").get("stage") == "ready",
			"Iara prepara outro lançamento quando a conversa termina."):
		return false
	if not await driver.walk_to(Vector2(1230, 681)) or not await _fish_from_pier(driver):
		return false
	if not _check(scene.resident_work.pose("iara").has("stage"), "Iara continua sua rotina após a pescaria do jogador."):
		return false
	return true

func _observe_iara_fishing(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var artwork: RefCounted = scene.resident_work
	var fish_before: int = root.get_node("Game").count("fish")
	var seen := {}
	var photographed := {}
	var cycle_ticks := ceili(float(artwork.clips.iara_fishing.duration) / driver.dt)
	for tick: int in range(cycle_ticks + 30):
		driver.step()
		var pose: Dictionary = artwork.pose("iara")
		if pose.is_empty() and seen.is_empty() and tick < 8:
			continue
		var state: Dictionary = scene.npc_states.iara
		if not _check(not state.moving and Vector2(state.pos).distance_to(IaraShop.PIER_STATION) < 0.1
				and pose.has("stage") and scene.fishing == null,
				"Iara fisga no horário do píer com os pés no tablado e a pesca do jogador livre."):
			return false
		var progress: float = artwork.progress("iara")
		var phase: String = pose.stage
		var scale: float = 48.0 / artwork.native_height
		var rig := IaraFishing.sample(state.pos, pose, progress, scale)
		var shaft: PackedVector2Array = rig.shaft
		if not _check(shaft[1] == rig.hand and shaft[-1] == rig.tip
				and (not rig.on_water or (world.water_at(rig.bobber) and not Lakeshore.DECK.has_point(rig.bobber))),
				"A vara acompanha a mão e a boia só produz ondas na água."):
			return false
		var samples: Array = [0.15, 0.45, 0.70, 0.92] if phase in ["cast", "reel"] else [0.45]
		for index: int in samples.size():
			var tag := "%s_%02d" % [phase, index]
			if progress >= samples[index] and not photographed.has(tag):
				photographed[tag] = true
				scene.queue_redraw()
				if not await _capture("iara_pesca_" + tag):
					return false
		if not seen.has(phase) and progress >= 0.45:
			seen[phase] = true
			if phase == "cast":
				var release := IaraFishing.sample(state.pos, pose, 0.0, scale)
				var flight := IaraFishing.sample(state.pos, pose, 0.5, scale)
				var landing := IaraFishing.sample(state.pos, pose, 1.0, scale)
				var halfway := Vector2(release.bobber).lerp(landing.bobber, 0.5)
				if not _check(landing.bobber == IaraShop.PIER_FLOAT and world.water_at(landing.bobber)
						and flight.bobber.y < halfway.y - 6.0, "O lançamento desenha um arco até a água."):
					return false
			elif phase == "reel":
				var reeled := IaraFishing.sample(state.pos, pose, 1.0, scale)
				if not _check(Vector2(reeled.bobber).distance_to(reeled.tip) < 8.0 and not reeled.on_water,
						"O recolhimento traz a boia de volta à ponta da vara."):
					return false
		if seen.size() == 6 and photographed.size() == 12:
			print("Pescaria de Iara | poses %s | estação %s | boia %s" % [
				seen.keys(), state.pos, IaraShop.PIER_FLOAT,
			])
			return _check(root.get_node("Game").count("fish") == fish_before,
				"A atividade de Iara não modifica a mochila do jogador.")
	return _check(false, "O ciclo mostra preparo, lançamento, espera e recolhimento no píer.")

func _walk_sisters_home(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("lake") or not await driver.walk_to(Vector2(770, 572)):
		return false
	var home := _portal_named(world, "enter_" + SistersHome.AREA)
	var shop := _portal_named(world, "enter_" + IaraShop.AREA)
	var boats := _portal_named(world, "enter_" + BoatWorkshop.AREA)
	if not _check(not home.is_empty() and world.walkable(home.trigger.get_center())
			and not world.walkable(SistersHome.SILL + Vector2(56, -8))
			and world.walkable(SistersHome.SILL + Vector2(0, -49)),
			"A fachada tem soleira livre e a colisão respeita o embasamento."):
		return false
	game.minutes = 590.0
	if not await _observe_resident_routes(driver, {"iara": [shop], "nara": [boats]}):
		return false
	var geometry: Dictionary = scene._village_routines.geometry
	var shop_exit := _portal_named(geometry[IaraShop.AREA], "exit_" + IaraShop.AREA)
	var boats_exit := _portal_named(geometry[BoatWorkshop.AREA], "exit_" + BoatWorkshop.AREA)
	game.minutes = SistersHome.NARA_BEDTIME
	if not await _observe_resident_routes(driver, {"iara": [shop_exit, home], "nara": [boats_exit, home]}):
		return false
	if not await driver.walk_to(SistersHome.SILL + Vector2(7, 81)) or not await _capture("01_casa_entre_as_oficinas"):
		return false
	if not await driver.cross_portal(home) or not await driver.walk_to(Vector2(314, 459)):
		return false
	await driver.advance(10.0)
	if not _check(world.region == SistersHome.AREA and scene.npc_states.iara.pos.distance_to(SistersHome.IARA_REST) < 1.0
			and scene.npc_states.nara.pos.distance_to(SistersHome.NARA_REST) < 1.0
			and scene.resident_stride.texture_for("nara") != null
			and world.walkable(SistersHome.IARA_DOOR.get_center()) and world.walkable(SistersHome.NARA_DOOR.get_center())
			and not world.walkable(Vector2(512, 205))
			and not world.walkable(SistersHome.IARA_CABINET_FOOT - Vector2(0, 10))
			and world.walkable(SistersHome.IARA_CABINET_FOOT - Vector2(0, 36))
			and not world.walkable(SistersHome.NARA_CHEST_FOOT - Vector2(0, 9))
			and world.walkable(SistersHome.NARA_CHEST_FOOT - Vector2(0, 36))
			and world.interior_renderer.texture(SistersHome.IARA_CABINET) != null
			and world.interior_renderer.texture(SistersHome.NARA_CHEST) != null,
			"As irmãs chegam aos quartos pela sala, com batentes livres e móveis sólidos."):
		return false
	if not await driver.walk_to(Vector2(509, 306)) or not await _capture("02_sala_e_quartos"):
		return false
	if not await driver.walk_to(Vector2(361, 188)) or not await _capture("03_quarto_de_iara"):
		return false
	if not await driver.walk_to(Vector2(666, 191)) or not await _capture("04_quarto_de_nara"):
		return false
	var saved: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Casa de Iara e Nara")
			and _panel_contains(scene, "trilha da margem leva ao píer"), "O mapa situa a casa em relação ao píer."):
		return false
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == SistersHome.AREA and scene.hero.distance_to(saved) < 1.0
			and scene.npc_states.iara.pos.distance_to(SistersHome.IARA_REST) < 1.0
			and scene.npc_states.nara.pos.distance_to(SistersHome.NARA_REST) < 1.0,
			"Continuar restaura os três nas posições da moradia."):
		return false
	if not await _capture("05_recarga_no_quarto") or not await driver.walk_to(Vector2(314, 459)):
		return false
	var exit := _portal_named(world, "exit_" + SistersHome.AREA)
	game.sleep_day()
	game.minutes = 590.0
	if not await _observe_resident_routes(driver, {"iara": [exit, shop], "nara": [exit, boats]}):
		return false
	if not await driver.cross_portal(exit) or not await driver.cross_portal(boats):
		return false
	if not await driver.walk_to(BoatWorkshop.ROSTER_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	return _check(scene.npc_states.nara.area == BoatWorkshop.AREA and scene.npc_states.iara.area == IaraShop.AREA
		and _panel_contains(scene, "Quadro de travessias"), "As duas retomam o trabalho e o quadro de travessias continua acessível.")

func _walk_seed_shop(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("town") or not await driver.walk_to(NiloShop.SILL + Vector2(-52, 77)):
		return false
	var entrance := _portal_named(world, "enter_" + NiloShop.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center()),
			"A porta da loja é transitável no centro do batente."):
		return false
	if not await _capture("01_fachada") or not await driver.walk_to(entrance.trigger.get_center()):
		return false
	if not _check(world.region == NiloShop.AREA and "Loja de sementes" in scene.ui.location_label.text,
			"Atravessar a fachada abre a loja de sementes."):
		return false
	var behind := NiloShop.COUNTER_FOOT - Vector2(0, 48)
	if not _check(world.walkable(behind) and world.walkable(NiloShop.COUNTER_STATION)
			and not world.walkable(NiloShop.COUNTER_FOOT - Vector2(0, 10)),
			"A base do balcão deixa livre a passagem e os acessos laterais."):
		return false
	if not await driver.walk_to(behind) or not await _capture("02a_atras_do_balcao"):
		return false
	if not await _observe_resident_work(driver, "nilo", NiloShop.COUNTER_STATION):
		return false
	if not await driver.walk_to(Vector2(551, 414)) or not await _capture("02_loja") or not await driver.approach_npc("nilo"):
		return false
	var money: int = game.money
	var seeds: int = game.count("seed")
	await driver.tap_key(KEY_E)
	driver.step()
	if not _check(_panel_contains(scene, "Separei os envelopes") and scene.resident_work.pose("nilo").is_empty()
			and game.money == money and game.count("seed") == seeds,
			"O cumprimento de Nilo interrompe o trabalho e aguarda a escolha do jogador."):
		return false
	if not await _observe_village_portrait(driver, "nilo", "seeds", "loja", "Ver mercadorias e serviços"):
		return false
	if not await driver.activate_button("Outros assuntos") or not _check(
			_has_enabled_dialogue_button(scene.ui.panel, "Gostos e lembranças")
			and _has_enabled_dialogue_button(scene.ui.panel, "Oferecer presente")
			and not _has_enabled_dialogue_button(scene.ui.panel, "Pedidos deste morador"),
			"Nilo mantém as opções sociais sem abrir uma lista de pedidos vazia."):
		return false
	if not await driver.activate_button("Entender as safras") or not _check(
			_panel_contains(scene, "A data está no verso."), "O diálogo no balcão desenvolve o assunto das sementes."):
		return false
	if not await driver.activate_button("Até logo"):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Ver mercadorias e serviços") or not await _capture("03_sementes"):
		return false
	if not await driver.activate_button("4 × Semente de nabo — 48 ouros") \
			or not await driver.activate_button("Confirmar compra") or not await driver.activate_button("Até logo"):
		return false
	if not _check(game.money == money - 48 and game.count("seed") == seeds + 4 and not scene.has_tool_slot(0),
			"A compra credita quatro sementes sem antecipar a obtenção de ferramentas."):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Loja de sementes de Nilo") and _panel_contains(scene, "Lunavale"),
			"O mapa situa a loja na praça."):
		return false
	if not await _resume_from_map(driver) or not await driver.walk_to(Vector2(382, 442)):
		return false
	if not _check(world.region == NiloShop.AREA and scene.npc_states.nilo.area == NiloShop.AREA
			and game.count("seed") == seeds + 4, "A recarga preserva a loja, a compra e Nilo no seu turno."):
		return false
	if not await _review_resident_family(driver, "nilo", Vector2(436, 465)):
		return false
	var exit := _portal_named(world, "exit_" + NiloShop.AREA)
	game.minutes = 705.0
	if not await _observe_resident_crossing(driver, "nilo", exit) or not await driver.walk_to(exit.trigger.get_center()):
		return false
	if not _check(world.region == "town" and scene.hero.distance_to(exit.arrival) < 5.0,
			"Sair da loja devolve o jogador à frente da mesma fachada."):
		return false
	if not await driver.walk_to(Vector2(1155, 561)) or not await _capture("04_pausa_na_praca"):
		return false
	await driver.advance(8.0)
	if not await _speak_to_resident(driver, "nilo") or not await driver.activate_button("Perguntar pela lista de compras"):
		return false
	if not _check(_panel_contains(scene, "somando grãos que eram para o jantar"),
			"A pausa na praça oferece outro assunto e uma resposta própria."):
		return false
	if not await _capture("04b_conversa_na_praca") or not await driver.activate_button("Até logo"):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 705.0
	if not _check(game.is_raining() and game.last_save_result.get("success", false), "A chuva usa um dia válido do calendário."):
		return false
	if not await _observe_resident_crossing(driver, "nilo", entrance):
		return false
	if not await driver.walk_to(entrance.trigger.get_center()) or not await driver.walk_to(Vector2(419, 424)):
		return false
	await driver.advance(4.5)
	if not _check(scene.npc_states.nilo.pos.distance_to(NiloShop.COUNTER_STATION) < 1.0,
			"Nilo volta ao balcão durante a chuva, no horário em que faria a pausa fora."):
		return false
	if not await _observe_resident_work(driver, "nilo", NiloShop.COUNTER_STATION) or not await _capture("05_trabalho_abrigado"):
		return false
	return _check(world.region == NiloShop.AREA and game.last_save_result.get("success", false),
		"A loja continua acessível e pode ser salva durante a chuva.")

func _walk_nilo_home(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("town"):
		return false
	var entrance := _portal_named(world, "enter_" + NiloShop.AREA)
	game.minutes = 550.0
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(427, 439)):
		return false
	await driver.advance(3.0)
	if not _check(world.region == NiloShop.AREA and scene.npc_states.nilo.pos.distance_to(NiloShop.COUNTER_STATION) < 1.0
			and world.walkable(NiloShop.HOME_DOOR.get_center())
			and not world.walkable(Vector2(590, NiloShop.HOME_DOOR.get_center().y))
			and world.walkable(NiloShop.LEDGER_FOOT - Vector2(0, 34))
			and not world.walkable(NiloShop.LEDGER_FOOT - Vector2(0, 10))
			and not world.walkable(NiloShop.BED_FOOT - Vector2(0, 20))
			and world.interior_renderer.texture(NiloShop.LEDGER_ID) != null,
			"A porta, as paredes e os móveis do quarto respeitam o piso e a passagem aos fundos."):
		return false
	game.minutes = NiloShop.BEDTIME
	if not await _observe_internal_resident_walk(driver, "nilo", NiloShop.HOME_DOOR, NiloShop.HOME_STATION):
		return false
	if not await driver.walk_to(Vector2(653, 258)) or not await _capture("01_passagem_atras_da_loja"):
		return false
	if not await driver.walk_to(Vector2(646, 176)) or not await _capture("02_nilo_no_quarto"):
		return false
	var saved: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == NiloShop.AREA and scene.hero.distance_to(saved) < 1.0
			and scene.npc_states.nilo.pos.distance_to(NiloShop.HOME_STATION) < 1.0,
			"A recarga preserva a posição do jogador e a de Nilo no quarto."):
		return false
	if not await _capture("03_quarto_apos_recarga") or not await driver.walk_to(Vector2(427, 439)):
		return false
	game.sleep_day()
	if not await _observe_internal_resident_walk(driver, "nilo", NiloShop.HOME_DOOR, NiloShop.COUNTER_STATION):
		return false
	if not await _speak_to_resident(driver, "nilo") or not await driver.activate_button("Ver mercadorias e serviços"):
		return false
	var money: int = game.money
	var seeds: int = game.count("seed")
	if not await driver.activate_button("4 × Semente de nabo — 48 ouros") \
			or not await driver.activate_button("Confirmar compra") or not await driver.activate_button("Até logo"):
		return false
	if not _check(game.money == money - 48 and game.count("seed") == seeds + 4, "A compra funciona após voltar do quarto."):
		return false
	if not await driver.walk_to(NiloShop.FREIGHT_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Recebimento da loja"), "A triagem de encomendas continua disponível."):
		return false
	if not await _capture("04_recebimento_apos_dormir"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.walk_to(Vector2(420, 454)):
		return false
	var exit := _portal_named(world, "exit_" + NiloShop.AREA)
	game.minutes = 705.0
	if not await _observe_resident_crossing(driver, "nilo", exit) or not await driver.cross_portal(exit):
		return false
	return _check(world.region == "town" and scene.hero.distance_to(exit.arrival) < 5.0, "A saída volta à praça pela fachada da loja.")

func _walk_dora_kitchen(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("town") or not await driver.walk_to(Vector2(1092, 862)):
		return false
	var entrance := _portal_named(world, "enter_" + DoraKitchen.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and not world.walkable(DoraKitchen.SILL + Vector2(55, -8))
			and world.walkable(DoraKitchen.SILL + Vector2(55, -48)),
			"O batente abre a passagem e a fachada colide só pelo embasamento."):
		return false
	game.minutes = 610.0
	if not await _capture("01_fachada") or not await driver.cross_portal(entrance):
		return false
	var behind := DoraKitchen.COUNTER_FOOT + Vector2(0, -46)
	if not _check(world.region == DoraKitchen.AREA and scene.ui.location_label.text == "Cozinha de Dora"
			and world.walkable(behind) and world.walkable(DoraKitchen.COUNTER_STATION)
			and world.walkable(DoraKitchen.MEAL_TABLE_FOOT + Vector2(0, -39))
			and not world.walkable(DoraKitchen.MEAL_TABLE_FOOT + Vector2(0, -10))
			and not world.walkable(DoraKitchen.COUNTER_FOOT + Vector2(0, -10))
			and not world.walkable(DoraKitchen.HEARTH_FOOT + Vector2(0, -10)),
			"Fogão, bancada e mesa têm bases sólidas e corredores livres."):
		return false
	if not await driver.walk_to(behind) or not await _capture("02_contorno_da_bancada"):
		return false
	if not await driver.walk_to(Vector2(580, 437)) or not await _observe_resident_work(
			driver, DoraKitchen.OWNER, DoraKitchen.COUNTER_STATION):
		return false
	game.minutes = 460.0
	await driver.advance(6.0)
	if not await _observe_resident_work(driver, DoraKitchen.OWNER, DoraKitchen.COOK_STATION, "dora_hearth"):
		return false
	if not await driver.walk_to(Vector2(389, 329)):
		return false
	# Stage harvested ingredients; the opening regression exercises cultivation.
	game.inventory["turnip"] = 1
	game.inventory["herb"] = 1
	await driver.tap_key(KEY_E)
	if not _check(scene.ui.screen_id == "kitchen" and _panel_contains(scene, "Cozinha de Dora"),
			"O fogão abre o caderno de receitas no interior certo."):
		return false
	var stew: int = game.count("stew")
	if not await driver.activate_button("Cozinhar Ensopado do vale") or not await _capture("03_receita"):
		return false
	if not _check(game.count("stew") == stew + 1 and game.count("turnip") == 0 and game.count("herb") == 0,
			"Cozinhar entrega um ensopado e desconta os dois ingredientes uma vez."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await _speak_to_resident(driver, DoraKitchen.OWNER):
		return false
	driver.step()
	if not _check(_panel_contains(scene, "leva nabo e erva") and scene.resident_work.pose(DoraKitchen.OWNER).is_empty(),
			"Dora interrompe o preparo para oferecer receita e refeição."):
		return false
	if not await _observe_village_portrait(driver, DoraKitchen.OWNER, "ladle", "cozinha", "Ver receitas"):
		return false
	if not await driver.activate_button("Ver receitas") or not _check(scene.ui.screen_id == "kitchen",
			"A receita também está disponível pela conversa."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await _speak_to_resident(driver, DoraKitchen.OWNER):
		return false
	if not await driver.activate_button("Ver mercadorias e serviços") or not await _capture("04_comercio"):
		return false
	var money: int = game.money
	if not await driver.activate_button("1 × Ensopado do vale — 98 ouros") or not await driver.activate_button("Até logo"):
		return false
	if not _check(game.count("stew") == stew + 2 and game.money == money - 98,
			"A compra feita com Dora credita outra refeição pelo preço do menu."):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Cozinha de Dora")
			and _panel_contains(scene, "alameda ao sul do poço"), "O mapa indica a cozinha e a praça."):
		return false
	if not await _resume_from_map(driver) or not await driver.walk_to(Vector2(421, 461)):
		return false
	if not _check(world.region == DoraKitchen.AREA and scene.npc_states.dora.area == DoraKitchen.AREA
			and game.count("stew") == stew + 2, "A recarga preserva posição, Dora e os dois ensopados."):
		return false
	if not await _review_resident_family(driver, DoraKitchen.OWNER, Vector2(633, 461)):
		return false
	var exit := _portal_named(world, "exit_" + DoraKitchen.AREA)
	game.minutes = 735.0
	if not await _observe_resident_crossing(driver, "dora", exit) or not await driver.cross_portal(exit):
		return false
	if not _check(world.region == "town" and scene.hero.distance_to(exit.arrival) < 5.0,
			"Os dois voltam à praça pela mesma porta."):
		return false
	if not await driver.walk_to(TownSquare.TABLE_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Uma mesa para todos"),
			"A mesa comunitária continua independente do comércio e da cozinha."):
		return false
	if not await _capture("05_mesa_comunitaria"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 735.0
	if not _check(game.is_raining() and game.last_save_result.get("success", false), "A chuva vem do calendário."):
		return false
	if not await driver.walk_to(Vector2(1095, 852)) or not await _observe_resident_crossing(driver, "dora", entrance):
		return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(480, 463)):
		return false
	await driver.advance(4.0)
	if not capture_dir.is_empty():
		await create_timer(4.6).timeout
	return await _observe_resident_work(driver, DoraKitchen.OWNER, DoraKitchen.COUNTER_STATION) \
		and await _capture("06_trabalho_na_chuva")

func _walk_dora_home(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("town") or not await driver.walk_to(Vector2(1005, 689)):
		return false
	var entrance := _portal_named(world, "enter_" + DoraKitchen.AREA)
	var geometry: Dictionary = scene._village_routines.geometry
	var school_exit := _portal_named(geometry[School.AREA], "exit_" + School.AREA)
	game.minutes = 1052.0
	if not await _observe_resident_routes(driver, {"teo": [school_exit, entrance]}) or not await driver.cross_portal(entrance):
		return false
	var hall_point := Vector2(845, 443)
	var dora_threshold := DoraKitchen.DORA_DOOR.get_center()
	var teo_threshold := DoraKitchen.TEO_DOOR.get_center()
	if not _check(world.region == DoraKitchen.AREA and world.walkable(hall_point)
			and world.walkable(dora_threshold) and world.walkable(teo_threshold)
			and not world.walkable(dora_threshold + Vector2(44, 0))
			and not world.walkable(teo_threshold + Vector2(44, 0))
			and not world.walkable(DoraKitchen.DORA_BED_FOOT - Vector2(0, 13))
			and not world.walkable(DoraKitchen.TEO_BED_FOOT - Vector2(0, 13))
			and world.interior_renderer.texture(DoraKitchen.RECIPE_BUREAU) != null
			and world.interior_renderer.texture(DoraKitchen.TOY_CUPBOARD) != null,
			"A ala tem corredor, dois batentes livres, paredes e móveis com bases sólidas."):
		return false
	if not await driver.walk_to(Vector2(666, 460)):
		return false
	game.minutes = 1160.0
	await driver.advance(14.0)
	if not _check(scene.npc_states.dora.area == DoraKitchen.AREA
			and scene.npc_states.dora.pos.distance_to(DoraKitchen.COOK_STATION) < 1.0
			and scene.npc_states.teo.pos.distance_to(DoraKitchen.TEO_REST) < 1.0,
			"Téo alcança o quarto enquanto Dora ainda cuida do fogão."):
		return false
	game.minutes = DoraKitchen.DORA_BEDTIME + 2.0
	await driver.advance(16.0)
	if not _check(scene.npc_states.dora.pos.distance_to(DoraKitchen.DORA_REST) < 1.0
			and scene.npc_states.teo.pos.distance_to(DoraKitchen.TEO_REST) < 1.0,
			"À noite, cada morador alcança seu ponto de descanso. Dora: %s. Téo: %s." % [
				scene.npc_states.dora.pos, scene.npc_states.teo.pos]):
		return false
	if not await driver.walk_to(hall_point) or not await _capture("01_corredor"):
		return false
	if not await driver.walk_to(Vector2(863, 350)) or not await _capture("02_quarto_de_dora"):
		return false
	if not await driver.walk_to(Vector2(852, 552)) or not await _capture("03_quarto_de_teo"):
		return false
	var saved_position: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == DoraKitchen.AREA and scene.hero.distance_to(saved_position) < 1.0
			and scene.npc_states.dora.pos.distance_to(DoraKitchen.DORA_REST) < 1.0
			and scene.npc_states.teo.pos.distance_to(DoraKitchen.TEO_REST) < 1.0,
			"Continuar mantém a posição dentro do quarto e os dois moradores em casa."):
		return false
	if not await _capture("04_recarga_no_quarto") or not await driver.walk_to(Vector2(389, 329)):
		return false
	await driver.tap_key(KEY_E)
	if not _check(scene.ui.screen_id == "kitchen", "O fogão ainda abre o serviço da cozinha."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	var exit := _portal_named(world, "exit_" + DoraKitchen.AREA)
	game.minutes = 511.0
	if not await _observe_resident_crossing(driver, "teo", exit):
		return false
	if not await driver.cross_portal(exit):
		return false
	return _check(world.region == "town" and scene.hero.distance_to(exit.arrival) < 5.0,
		"O caminho da casa volta à praça pela entrada da cozinha.")

func _walk_mara_workshop(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("stone") or not await driver.walk_to(Vector2(1012, 447)):
		return false
	var entrance := _portal_named(world, "enter_" + MaraWorkshop.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and not world.walkable(MaraWorkshop.SILL + Vector2(49, -8))
			and world.walkable(MaraWorkshop.SILL + Vector2(51, -65)),
			"O batente abre a passagem e a fachada conserva o contorno pelo fundo."):
		return false
	game.minutes = 582.0
	if not await _capture("01_fachada") or not await driver.cross_portal(entrance):
		return false
	var behind := MaraWorkshop.BENCH_FOOT + Vector2(0, -42)
	if not _check(world.region == MaraWorkshop.AREA and scene.ui.location_label.text == "Ateliê de Mara"
			and world.walkable(behind) and world.walkable(MaraWorkshop.CASE_APPROACH)
			and not world.walkable(MaraWorkshop.BENCH_FOOT + Vector2(0, -11))
			and not world.walkable(MaraWorkshop.CASE_FOOT + Vector2(0, -11)),
			"A bancada e o mostruário mantêm seus apoios e deixam livre a circulação."):
		return false
	if not await driver.walk_to(behind) or not await _capture("02_contorno_da_bancada"):
		return false
	if not await driver.walk_to(Vector2(516, 426)) \
			or not await _observe_resident_work(driver, "mara", MaraWorkshop.WORK_STATION):
		return false
	if not await driver.walk_to(MaraWorkshop.CASE_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	var request := MaraWorkshop.REQUEST_ID
	if not _check(_panel_contains(scene, "quatro cristais azul-claros") and not game.flag(Story.request_flag(request)),
			"O mostruário contextualiza o pedido sem aceitá-lo."):
		return false
	if not await _capture("03_mostruario") or not await driver.activate_button("Fechar o mostruário"):
		return false
	if not await _speak_to_resident(driver, "mara") or not await _observe_village_portrait(
			driver, "mara", "facet", "atelier", "Ver a loja"):
		return false
	var dialog_rect: Rect2 = scene.ui.panel.get_global_rect()
	for button: Button in scene.ui.panel.find_children("*", "Button", true, false):
		if button.is_visible_in_tree() and not _check(dialog_rect.encloses(button.get_global_rect()),
				"O botão «%s» cabe na conversa de Mara." % button.text):
			return false
	var previous_money: int = game.money
	var previous_copper: int = game.count("copper")
	if not await driver.activate_button("Ver a loja") or not await driver.activate_button("1 × Minério de cobre — 24 ouros"):
		return false
	if not _check(game.money == previous_money - 24 and game.count("copper") == previous_copper + 1,
			"Mara vende o minério pelo preço mostrado."):
		return false
	if not await driver.activate_button("Até logo") or not await driver.approach_npc("mara"):
		return false
	# Stage the four gathered pieces to isolate the request in this itinerary.
	game.inventory["crystal"] = 4
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Pedidos de Mara") or not await driver.activate_button("Aceitar · Uma nota rachada"):
		return false
	if not await driver.activate_button("Voltar") or not await driver.activate_button("Até logo"):
		return false
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Meus pedidos") or not _check(
			_panel_contains(scene, "Pronto para entregar · Uma nota rachada")
			and _panel_contains(scene, "Ateliê de Mara ·"),
			"O Diário mostra onde encontrar a destinatária do pedido aceito."):
		return false
	if not await _capture("08_diario_localiza_mara") or not await driver.activate_button("Voltar"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await _speak_to_resident(driver, "mara") or not await driver.activate_button("Pedidos de Mara") \
			or not await driver.activate_button("Entregar a Mara"):
		return false
	if not _check(game.completed_sides.get(request, false) and game.money == previous_money - 24 + 240
			and game.count("crystal") == 0 and game.reward_receipts.has("side:" + request),
			"A entrega voluntária usa quatro cristais e paga 240 ouros uma vez."):
		return false
	if not await _capture("04_entrega") or not await driver.activate_button("Voltar"):
		return false
	if not _check(_panel_contains(scene, "segurou a nota por mais tempo"), "Mara comenta a comparação depois da entrega.") \
			or not await driver.activate_button("Até logo") or not await driver.walk_to(Vector2(525, 457)):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Ateliê de Mara")
			and _panel_contains(scene, "ateliê de Mara a leste"), "O mapa indica o interior e a posição do ateliê."):
		return false
	if not await _resume_from_map(driver) or not await driver.walk_to(Vector2(610, 447)) \
			or not await driver.walk_to(MaraWorkshop.CASE_APPROACH):
		return false
	if not _check(world.region == MaraWorkshop.AREA and scene.npc_states.mara.area == MaraWorkshop.AREA,
			"Continuar conserva Mara e o jogador no ateliê."):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Mara comparou os quatro cristais") and game.reward_receipts.has("side:" + request),
			"A etiqueta e o recibo continuam atualizados depois de recarregar."):
		return false
	if not await _capture("05_etiqueta") or not await driver.activate_button("Fechar o mostruário"):
		return false
	if not await _review_resident_family(driver, "mara", Vector2(533, 458)):
		return false
	var exit := _portal_named(world, "exit_" + MaraWorkshop.AREA)
	game.minutes = 710.0
	if not await _observe_resident_crossing(driver, "mara", exit) or not await driver.cross_portal(exit):
		return false
	if not _check(world.region == "stone" and scene.hero.distance_to(exit.arrival) < 5.0,
			"Mara e o jogador retornam pelo batente pareado."):
		return false
	if not await driver.walk_to(Vector2(1002, 551)):
		return false
	await driver.advance(4.2)
	if not _check(scene.npc_states.mara.pos.distance_to(MaraWorkshop.YARD_BREAK) < 1.0,
			"Mara alcança o pátio no horário da pausa seca."):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 710.0
	if not _check(game.is_raining() and game.last_save_result.get("success", false), "A chuva vem do calendário."):
		return false
	if not await _observe_resident_crossing(driver, "mara", entrance):
		return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(512, 453)):
		return false
	await driver.advance(5.0)
	if not capture_dir.is_empty():
		await create_timer(4.6).timeout
	return _check(scene.npc_states.mara.pos.distance_to(MaraWorkshop.WORK_STATION) < 1.0
			and scene.resident_work.frames.mara >= 0,
			"Na chuva, Mara retoma o gesto na bancada no horário da pausa.") and await _capture("06_lapidacao_na_chuva")

func _walk_mara_home(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	if not await driver.travel("stone"):
		return false
	var entrance := _portal_named(world, "enter_" + MaraWorkshop.AREA)
	game.minutes = 582.0
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(511, 456)):
		return false
	await driver.advance(4.5)
	var request := MaraWorkshop.REQUEST_ID
	var request_flag := Story.request_flag(request)
	if not await _speak_to_resident(driver, "mara") or not await driver.activate_button("Pedidos de Mara"):
		return false
	if not await driver.activate_button("Aceitar · Uma nota rachada") or not await driver.activate_button("Voltar") \
			or not await driver.activate_button("Até logo"):
		return false
	if not _check(game.flag(request_flag) and not game.completed_sides.has(request)
			and not game.reward_receipts.has("side:" + request), "O pedido está ativo e aguarda os cristais."):
		return false
	var exit := _portal_named(world, "exit_" + MaraWorkshop.AREA)
	if not await driver.walk_to(Vector2(450, 452)):
		return false
	game.minutes = 710.0
	if not await _observe_resident_crossing(driver, "mara", exit) or not await driver.cross_portal(exit):
		return false
	if not await driver.walk_to(Vector2(1002, 551)):
		return false
	await driver.advance(4.2)
	if not _check(scene.npc_states.mara.pos.distance_to(MaraWorkshop.YARD_BREAK) < 1.0,
			"Mara chega a pé ao pátio durante a pausa."):
		return false
	game.minutes = 1060.0
	await driver.advance(11.0)
	if not _check(scene.npc_states.mara.pos.distance_to(MaraWorkshop.MINE_LOOKOUT) < 1.0,
			"Mara percorre o pátio até o mirante junto aos trilhos."):
		return false
	game.minutes = 1180.0
	if not await _observe_resident_crossing(driver, "mara", entrance) or not await driver.cross_portal(entrance):
		return false
	if not await driver.walk_to(Vector2(480, 450)):
		return false
	await driver.advance(6.0)
	if not _check(scene.npc_states.mara.pos.distance_to(MaraWorkshop.BACK_STORES) < 1.0
			and world.walkable(MaraWorkshop.HOME_DOOR.get_center()) and not world.walkable(Vector2(521, 210))
			and world.walkable(MaraWorkshop.HOME_CABINET_FOOT - Vector2(0, 35))
			and not world.walkable(MaraWorkshop.HOME_CABINET_FOOT - Vector2(0, 10))
			and world.interior_renderer.texture(MaraWorkshop.HOME_CABINET) != null,
			"Antes de se recolher, Mara separa amostras. Os apoios do quarto preservam a circulação."):
		return false
	game.minutes = MaraWorkshop.BEDTIME
	if not await _observe_internal_resident_walk(driver, "mara", MaraWorkshop.HOME_DOOR, MaraWorkshop.HOME_STATION):
		return false
	if not await driver.walk_to(Vector2(578, 267)) or not await _capture("01_passagem_para_o_quarto"):
		return false
	if not await driver.walk_to(Vector2(585, 183)) or not await _capture("02_quarto_de_mara"):
		return false
	var saved: Vector2 = scene.hero
	var money: int = game.money
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == MaraWorkshop.AREA and scene.hero.distance_to(saved) < 1.0
			and scene.npc_states.mara.pos.distance_to(MaraWorkshop.HOME_STATION) < 1.0
			and game.flag(request_flag) and game.money == money
			and not game.reward_receipts.has("side:" + request), "A recarga mantém o quarto e o pedido ainda sem pagamento."):
		return false
	if not await _capture("03_recarga_com_pedido") or not await driver.walk_to(Vector2(480, 450)):
		return false
	game.sleep_day()
	if not await _observe_internal_resident_walk(driver, "mara", MaraWorkshop.HOME_DOOR, MaraWorkshop.WORK_STATION):
		return false
	# The separate mining tests exercise the source of these four materials.
	game.add("crystal", 4)
	if not await _speak_to_resident(driver, "mara") or not await driver.activate_button("Pedidos de Mara"):
		return false
	if not await driver.activate_button("Entregar a Mara") or not await driver.activate_button("Voltar") \
			or not await driver.activate_button("Até logo"):
		return false
	if not _check(game.money == money + 240 and game.completed_sides.get(request, false)
			and game.count("crystal") == 0 and game.reward_receipts.has("side:" + request),
			"A entrega conclui o mesmo pedido depois de recarregar e paga uma vez."):
		return false
	if not await driver.walk_to(MaraWorkshop.CASE_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Mara comparou os quatro cristais"), "O mostruário reconhece a conclusão."):
		return false
	if not await _capture("04_mostruario_apos_entrega") or not await driver.activate_button("Fechar o mostruário"):
		return false
	if not await driver.cross_portal(exit):
		return false
	return _check(world.region == "stone" and scene.hero.distance_to(exit.arrival) < 5.0,
		"O jogador volta a Pedra Clara pela fachada do ateliê.")

func _walk_amelia_archive(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("town") or not await driver.walk_to(Vector2(478, 827)):
		return false
	var entrance := _portal_named(world, "enter_" + AmeliaArchive.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and not world.walkable(AmeliaArchive.SILL + Vector2(53, -8))
			and world.walkable(AmeliaArchive.SILL + Vector2(53, -59)),
			"O arquivo abre pela soleira e o volume acima da base permite passar atrás."):
		return false
	game.minutes = 575.0
	if not await _capture("01_fachada") or not await driver.cross_portal(entrance):
		return false
	var behind := AmeliaArchive.DESK_FOOT + Vector2(0, -45)
	if not _check(world.region == AmeliaArchive.AREA and world.walkable(behind)
			and world.walkable(AmeliaArchive.RECORDS_APPROACH)
			and not world.walkable(AmeliaArchive.DESK_FOOT + Vector2(0, -10))
			and not world.walkable(AmeliaArchive.SHELF_FOOT + Vector2(0, -10)),
			"O corredor permanece livre e a mesa e a estante colidem pelas bases."):
		return false
	if not await driver.walk_to(behind) or not await _capture("02_contorno_da_mesa"):
		return false
	if not await _observe_resident_work(driver, "amelia", AmeliaArchive.READING_STATION):
		return false
	if not await _speak_to_resident(driver, "amelia") or not await _observe_village_portrait(
			driver, "amelia", "records", "arquivo", "Consultar o livro de registros"):
		return false
	var chapter: int = game.quest_index
	if not await driver.activate_button("Consultar o livro de registros"):
		return false
	if not _check(_panel_contains(scene, "poço como ponto de encontro")
			and _panel_contains(scene, "aguardam identificação")
			and not _panel_contains(scene, "Clóvis") and not _panel_contains(scene, "seu sobrenome")
			and game.quest_index == chapter and not game.flag("lineage"),
			"O registro público abre sem revelar o pacto ou concluir uma missão."):
		return false
	if not await _capture("03_ata_da_praca") or not await driver.activate_button("Fechar o livro"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Arquivo de Amélia")
			and _panel_contains(scene, "arquivo fica a sudoeste"), "O mapa situa o arquivo na praça."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	var exit := _portal_named(world, "exit_" + AmeliaArchive.AREA)
	if not await _review_resident_family(driver, "amelia", Vector2(591, 431)):
		return false
	if not await driver.walk_to(Vector2(570, 449)):
		return false
	game.minutes = 740.0
	if not await _observe_resident_crossing(driver, "amelia", exit) or not await driver.cross_portal(exit):
		return false
	if not await driver.walk_to(Vector2(598, 873)):
		return false
	await driver.advance(8.0)
	if not _check(world.region == "town" and scene.npc_states.amelia.pos.distance_to(AmeliaArchive.SQUARE_BENCH) < 1.0,
			"Amélia sai e alcança o local de leitura na praça. Posição: %s" % str(scene.npc_states.amelia.pos)):
		return false

	# Set preceding chapters, then use both conversations to record the pact.
	game.quest_index = 13
	game.clovis = true
	for flag: String in ["boss8", "clovis", "awake_talk", "shrine_leaves", "shrine_water", "shrine_echoes"]:
		game.set_flag(flag)
	if not await driver.travel("stone") or not _check(not game.flag("lineage"), "O pacto aguarda a conversa."):
		return false
	var clovis_entrance := _portal_named(world, "enter_" + ClovisWorkshop.AREA)
	if not await driver.cross_portal(clovis_entrance) or not await _speak_to_resident(driver, "clovis"):
		return false
	if not _check(game.flag(game.LINEAGE_LEAD) and not game.flag("lineage")
			and _panel_contains(scene, "Sua família mantinha os caminhos abertos"),
			"O encontro com Clóvis indica a leitura do pacto."):
		return false
	var clovis_exit := _portal_named(world, "exit_" + ClovisWorkshop.AREA)
	if not await driver.activate_button("Vou falar com Amélia") or not await driver.cross_portal(clovis_exit) or not await driver.travel("town"):
		return false
	game.minutes = 740.0
	if not await driver.walk_to(Vector2(617, 828)):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 740.0
	if not _check(game.is_raining() and game.last_save_result.get("success", false), "A chuva chega pelo calendário."):
		return false
	if not await _observe_resident_crossing(driver, "amelia", entrance):
		return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(508, 453)):
		return false
	await driver.advance(5.0)
	if not _check(scene.npc_states.amelia.pos.distance_to(AmeliaArchive.READING_STATION) < 1.0,
			"Na chuva, Amélia atravessa e volta à mesa durante a pausa da praça."):
		return false
	if not capture_dir.is_empty():
		await create_timer(4.6).timeout
	if not await _capture("04_arquivo_na_chuva") or not await _speak_to_resident(driver, "amelia"):
		return false
	if not await driver.activate_button("Vamos fazer isso juntos") or not await driver.activate_button("Até logo"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not await driver.walk_to(AmeliaArchive.RECORDS_APPROACH):
		return false
	if not _check(world.region == AmeliaArchive.AREA and scene.npc_states.amelia.area == AmeliaArchive.AREA,
			"Continuar conserva a posição de Amélia e do jogador no arquivo."):
		return false
	await driver.tap_key(KEY_E)
	return _check(_panel_contains(scene, "seu sobrenome") and _panel_contains(scene, "se aceitarem")
			and game.flag("lineage") and game.quest_index == 13,
			"O pacto fica disponível após a conversa e leitura sem alterar o diário.") and await _capture("05_pacto")

func _walk_amelia_home(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	if not await driver.travel("town") or not await driver.walk_to(Vector2(478, 827)):
		return false
	var archive := _portal_named(world, "enter_" + AmeliaArchive.AREA)
	var home := _portal_named(world, "enter_" + AmeliaHome.AREA)
	if not _check(not home.is_empty() and world.walkable(home.trigger.get_center())
			and not world.walkable(AmeliaHome.SILL + Vector2(55, -8))
			and world.walkable(AmeliaHome.SILL + Vector2(55, -52)),
			"A casa tem soleira própria, embasamento sólido e passagem atrás."):
		return false
	game.minutes = 575.0
	if not await driver.cross_portal(archive) or not await driver.walk_to(Vector2(570, 449)):
		return false
	await driver.advance(4.0)
	if not _check(scene.npc_states.amelia.pos.distance_to(AmeliaArchive.READING_STATION) < 1.0,
			"Amélia começa o percurso na mesa do arquivo."):
		return false
	var archive_exit := _portal_named(world, "exit_" + AmeliaArchive.AREA)
	game.minutes = 740.0
	if not await _observe_resident_crossing(driver, "amelia", archive_exit) or not await driver.cross_portal(archive_exit):
		return false
	if not await driver.walk_to(Vector2(598, 873)):
		return false
	await driver.advance(8.0)
	if not _check(scene.npc_states.amelia.pos.distance_to(AmeliaArchive.SQUARE_BENCH) < 1.0,
			"Antes do recolhimento, Amélia passa pelo local de leitura na praça."):
		return false
	game.minutes = AmeliaArchive.BEDTIME
	if not await _observe_resident_crossing(driver, "amelia", home):
		return false
	if not await driver.walk_to(AmeliaHome.SILL + Vector2(28, 49)) or not await _capture("01_casa_na_alameda"):
		return false
	if not await driver.cross_portal(home) or not await driver.walk_to(Vector2(550, 442)):
		return false
	await driver.advance(4.0)
	if not _check(world.region == AmeliaHome.AREA and world.interior_renderer.texture(AmeliaHome.MENDING_ID) != null
			and world.walkable(AmeliaHome.TABLE_FOOT - Vector2(0, 40))
			and not world.walkable(AmeliaHome.TABLE_FOOT - Vector2(0, 10))
			and not world.walkable(AmeliaHome.BED_FOOT - Vector2(0, 18))
			and scene.npc_states.amelia.pos.distance_to(AmeliaHome.REST) < 1.0,
			"A casa tem bases e corredor livres. Amélia chegou ao quarto."):
		return false
	if not await _capture("02_amelia_em_casa"):
		return false
	var saved_position: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Casa de Amélia")
			and _panel_contains(scene, "a sudoeste do arquivo"), "O mapa distingue a casa do arquivo."):
		return false
	if not await _capture("03_mapa_da_moradia") or not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == AmeliaHome.AREA and scene.hero.distance_to(saved_position) < 1.0
			and scene.npc_states.amelia.area == AmeliaHome.AREA
			and scene.npc_states.amelia.pos.distance_to(AmeliaHome.REST) < 1.0,
			"A casa e a posição de Amélia são preservadas pelo progresso salvo."):
		return false
	if not await _capture("04_recarga_na_moradia"):
		return false
	var home_exit := _portal_named(world, "exit_" + AmeliaHome.AREA)
	game.sleep_day()
	if not await _observe_resident_routes(driver, {"amelia": [home_exit, archive]}):
		return false
	if not await driver.cross_portal(home_exit) or not await driver.cross_portal(archive):
		return false
	if not await driver.walk_to(AmeliaArchive.RECORDS_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	return _check(world.region == AmeliaArchive.AREA and _panel_contains(scene, "poço como ponto de encontro")
		and game.quest_index == chapter, "Pela manhã, Amélia e o jogador voltam ao arquivo e o livro continua acessível.")

func _walk_lia_home(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	if not await driver.travel("forest"):
		return false
	game.minutes = LiaFieldRoom.BEDTIME
	if not _check(scene.npc_states.lia.area == "forest" and not scene.has_tool_slot(6),
			"O primeiro encontro com Lia continua disponível no bosque."):
		return false
	if not await _speak_to_resident(driver, "lia") or not await driver.activate_button("Pegar a rede"):
		return false
	if not _check(scene.has_tool_slot(6), "O empréstimo continua disponível por escolha do jogador."):
		return false
	if not await driver.walk_to(Vector2(1018, 561)):
		return false
	var entrance := _portal_named(world, "enter_" + LiaFieldRoom.AREA)
	game.minutes = 590.0
	if not await _observe_resident_crossing(driver, "lia", entrance) or not await driver.cross_portal(entrance):
		return false
	if not await driver.walk_to(Vector2(543, 465)):
		return false
	await driver.advance(6.0)
	if not _check(world.region == LiaFieldRoom.AREA and world.walkable(LiaFieldRoom.HOME_DOOR.get_center())
			and not world.walkable(Vector2(290, 346))
			and world.walkable(LiaFieldRoom.HOME_CHEST_FOOT - Vector2(0, 35))
			and not world.walkable(LiaFieldRoom.HOME_CHEST_FOOT - Vector2(0, 10))
			and world.interior_renderer.texture(LiaFieldRoom.HOME_CHEST) != null
			and scene.npc_states.lia.pos.distance_to(LiaFieldRoom.DESK_STATION) < 1.0,
			"Lia começa à mesa. A parede, o batente e o baú do quarto têm contatos próprios."):
		return false
	game.minutes = LiaFieldRoom.BEDTIME
	if not await _observe_internal_resident_walk(driver, "lia", LiaFieldRoom.HOME_DOOR, LiaFieldRoom.HOME_STATION):
		return false
	if not await driver.walk_to(Vector2(320, 426)) or not await _capture("01_passagem_da_sala"):
		return false
	if not await driver.walk_to(Vector2(231, 445)) or not await _capture("02_quarto_de_lia"):
		return false
	var saved: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == LiaFieldRoom.AREA and scene.hero.distance_to(saved) < 1.0
			and scene.npc_states.lia.pos.distance_to(LiaFieldRoom.HOME_STATION) < 1.0 and scene.has_tool_slot(6),
			"Continuar conserva o quarto e a rede já emprestada."):
		return false
	if not await _capture("03_recarga_com_rede") or not await driver.walk_to(Vector2(543, 465)):
		return false
	game.sleep_day()
	if not await _observe_internal_resident_walk(driver, "lia", LiaFieldRoom.HOME_DOOR, LiaFieldRoom.PLANTS_STATION):
		return false
	if not await driver.walk_to(LiaFieldRoom.NOTES_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Caderno de campo"), "O caderno segue acessível quando Lia volta às plantas."):
		return false
	if not await _capture("04_caderno_pela_manha") or not await driver.activate_button("Fechar o caderno"):
		return false
	var exit := _portal_named(world, "exit_" + LiaFieldRoom.AREA)
	if not await driver.cross_portal(exit):
		return false
	return _check(world.region == "forest" and scene.hero.distance_to(exit.arrival) < 5.0,
		"A passagem de volta à trilha usa a fachada da sala.")

func _walk_lia_field_room(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var request := LiaFieldRoom.REQUEST_ID
	var outside := "--outdoor-delivery" in OS.get_cmdline_user_args()
	if not await driver.travel("forest") or not await _speak_to_resident(driver, "lia"):
		return false
	if not _check(scene.npc_states.lia.area == "forest" and not scene.has_tool_slot(6)
			and not game.flag(Story.request_flag(request)), "A primeira visita permite encontrar Lia sem receber pedido automático."):
		return false
	if not await _observe_village_portrait(driver, "lia", "net", "bosque", "Pegar a rede"):
		return false
	if not await driver.activate_button("Até logo"):
		return false
	if not _check(not scene.has_tool_slot(6) and not game.flag(Story.request_flag(request)),
			"Conversar e sair mantém o empréstimo e o pedido disponíveis."):
		return false
	if not await _speak_to_resident(driver, "lia"):
		return false
	if not await _capture("01_emprestimo") or not await driver.activate_button("Pegar a rede"):
		return false
	if not _check(scene.has_tool_slot(6), "O empréstimo libera a rede por uma escolha do jogador."):
		return false
	var entrance := _portal_named(world, "enter_" + LiaFieldRoom.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and not world.walkable(LiaFieldRoom.SILL + Vector2(55, -8))
			and world.walkable(LiaFieldRoom.SILL + Vector2(55, -52)),
			"A fachada permite entrar pelo batente e contornar pelos fundos."):
		return false
	game.minutes = 590.0
	if not await driver.walk_to(Vector2(1018, 561)) or not await _capture("02_fachada"):
		return false
	if not await driver.cross_portal(entrance):
		return false
	var behind := LiaFieldRoom.DESK_FOOT + Vector2(0, -45)
	if not _check(world.region == LiaFieldRoom.AREA and world.walkable(behind)
			and not world.walkable(LiaFieldRoom.DESK_FOOT + Vector2(0, -11))
			and not world.walkable(LiaFieldRoom.PLANTS_FOOT + Vector2(0, -11)),
			"Os pés da mesa e do suporte de plantas têm contato, com corredor livre."):
		return false
	if not await driver.walk_to(behind) or not await driver.walk_to(Vector2(480, 444)):
		return false
	await driver.advance(5.0)
	if not await _capture("02b_sala"):
		return false
	if not await _observe_resident_work(driver, "lia", LiaFieldRoom.DESK_STATION):
		return false
	if not await _speak_to_resident(driver, "lia"):
		return false
	driver.step()
	if not _check(scene.resident_work.pose("lia").is_empty() and _panel_contains(scene, "desenhos das asas")
			and not game.flag(Story.request_flag(request)), "A oferta interrompe a anotação e espera o aceite."):
		return false
	if not await _observe_village_portrait(driver, "lia", "notebook", "sala", "Pedidos deste morador"):
		return false
	if not await driver.activate_button("Pedidos deste morador") or not await driver.activate_button("Aceitar · Asas no caderno"):
		return false
	if not await driver.activate_button("Voltar") or not _check(_panel_contains(scene, "flores da trilha"),
			"A conversa orienta onde procurar após o aceite."):
		return false
	if not await driver.activate_button("Até logo"):
		return false
	if not await driver.walk_to(LiaFieldRoom.NOTES_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Caderno de campo") and game.count("butterfly") == 0,
			"Consultar o caderno antes da captura mostra as instruções."):
		return false
	if not await driver.activate_button("Fechar o caderno"):
		return false
	if not outside and not await _review_resident_family(driver, "lia", Vector2(620, 460)):
		return false
	var exit := _portal_named(world, "exit_" + LiaFieldRoom.AREA)
	if not await driver.cross_portal(exit):
		return false
	await driver.tap_key(KEY_7)
	for index: int in range(3):
		if not await _catch_field_bug(driver, "butterfly", "03_captura" if index == 0 else ""):
			return _check(false, "A rede não alcançou uma borboleta em sua rota natural.")
		if not _check(game.count("butterfly") == index + 1, "Cada captura acrescenta uma borboleta."):
			return false
	if outside:
		if not await driver.walk_to(Vector2(950, 632)):
			return false
		game.minutes = 740.0
		if not await _observe_resident_crossing(driver, "lia", exit):
			return false
		await driver.advance(5.0)
	elif not await driver.cross_portal(entrance):
		return false
	if not await _speak_to_resident(driver, "lia"):
		return false
	if not outside and not _check(_panel_contains(scene, "Você trouxe as três") and game.count("butterfly") == 3,
			"A conversa reconhece a coleta e aguarda a escolha de entregar."):
		return false
	if not await driver.activate_button("Pedidos deste morador"):
		return false
	var money: int = game.money
	if not await driver.activate_button("Entregar a Lia"):
		return false
	if not _check(game.money == money + 130 and game.count("butterfly") == 0
			and int(game.collection.get("butterfly", 0)) == 3 and game.reward_receipts.has("side:" + request)
			and world.region == ("forest" if outside else LiaFieldRoom.AREA),
			"Entregar libera 130 ouros uma vez e preserva os registros de campo."):
		return false
	if not await _capture("04_entrega") or not await driver.activate_button("Voltar ao mundo" if outside else "Voltar"):
		return false
	if not outside and (not _check(_panel_contains(scene, "desenhadas no caderno"), "Lia indica o registro após a entrega.")
			or not await driver.activate_button("Até logo")):
		return false
	if outside and not await driver.cross_portal(entrance):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Sala de Lia")
			and _panel_contains(scene, "sala de Lia fica junto à trilha leste"), "O mapa situa a sala no Bosque."):
		return false
	if not await _resume_from_map(driver) or not await driver.walk_to(LiaFieldRoom.NOTES_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Lia desenhou as três borboletas")
			and _panel_contains(scene, "Borboleta-") and game.reward_receipts.has("side:" + request),
			"Continuar conserva a espécie anotada e a observação publicada depois do pedido."):
		return false
	if not await _capture("05_registros") or not await driver.activate_button("Fechar o caderno"):
		return false
	if outside:
		if not await driver.cross_portal(exit) or not await driver.walk_to(Vector2(1175, 561)):
			return false
		for _night: int in range(3):
			game.sleep_day()
		game.minutes = 740.0
		if not _check(game.is_raining(), "A chuva vem do calendário.") or not await _observe_resident_crossing(driver, "lia", entrance):
			return false
		if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(480, 445)):
			return false
		await driver.advance(4.0)
		return await _observe_resident_work(driver, "lia", LiaFieldRoom.DESK_STATION)
	return await driver.cross_portal(exit) and await driver.travel("town")

func _catch_field_bug(driver: Driver, category: String, photo: String = "") -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var motion: RefCounted = scene._net_motion
	if not _check(motion != null, "A rede usa a abertura da animação publicada."):
		return false
	for bug: Dictionary in world.bugs:
		if game.removed.has(bug.id) or scene.bug_species(bug).category != category:
			continue
		for view: String in NET_VIEWS:
			var stance: Vector2 = Vector2(bug.pos) - motion.opening_center(view)
			if not world.walkable(stance) or not world.has_line_of_sight(stance, bug.pos):
				continue
			if not await driver.walk_to(stance):
				return false
			for tick: int in range(560):
				var when: float = scene.elapsed + FieldActions.contact_time("net")
				var forecast: Array[Dictionary] = []
				for other: Dictionary in world.bugs:
					var phase := float(other.phase)
					var point := Vector2(other.pos) + Vector2(sin(when * 0.8 + phase) * 20.0, cos(when + phase) * 9.0)
					forecast.append({"id": other.id, "position": point, "removed": game.removed.has(other.id),
						"LOS": world.has_line_of_sight(scene.hero, point)})
				var opening: Dictionary = motion.choose(view, scene.hero, forecast)
				if opening.get("id", "") == bug.id:
					await driver.mouse_click_world(scene.hero + Vector2(NET_VIEWS[view]) * 52.0)
					await driver.advance(FieldActions.contact_time("net") + driver.dt)
					var captured: bool = game.removed.has(bug.id)
					if captured and not photo.is_empty() and not await _capture(photo):
						return false
					await driver.advance(0.35)
					if captured:
						return true
				driver.step()
				if tick % 120 == 0:
					await process_frame
	return false

func _walk_boat_workshop(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await _gather_resources(driver, "fiber", 8, ["farm", "town", "forest"]):
		return false
	game.minutes = 430.0
	if not await driver.travel("lake") or not await driver.walk_to(Vector2(657, 486)):
		return false
	var entrance := _portal_named(world, "enter_" + BoatWorkshop.AREA)
	var iara := _portal_named(world, "enter_" + IaraShop.AREA)
	if not _check(not entrance.is_empty() and not iara.is_empty()
			and world.walkable(entrance.trigger.get_center())
			and not world.walkable(BoatWorkshop.SILL + Vector2(48, -8))
			and world.walkable(BoatWorkshop.SILL + Vector2(48, -54))
			and scene.npc_states.nara.area == "lake" and scene.npc_states.gaspar.area == "lake",
			"A oficina tem batente, apoio, fundos transitáveis e dois moradores na margem."):
		return false
	if not capture_dir.is_empty():
		await create_timer(4.6).timeout
	if not await _capture("01_fachada"):
		return false
	game.minutes = 525.0
	if not await _observe_resident_crossing(driver, "gaspar", entrance):
		return false
	game.minutes = 585.0
	if not await _observe_resident_crossing(driver, "nara", entrance) or not await driver.cross_portal(entrance):
		return false
	var behind := BoatWorkshop.BOAT_FOOT + Vector2(0, -54)
	if not _check(world.region == BoatWorkshop.AREA and world.walkable(behind)
			and not world.walkable(BoatWorkshop.BOAT_FOOT + Vector2(0, -15))
			and not world.walkable(BoatWorkshop.NET_FOOT + Vector2(0, -11))
			and world.walkable(BoatWorkshop.ROSTER_APPROACH),
			"As bases do casco e do quadro de redes preservam os corredores."):
		return false
	if not await driver.walk_to(behind) or not await driver.walk_to(Vector2(517, 450)):
		return false
	await driver.advance(4.0)
	if not _check(scene.npc_states.nara.pos.distance_to(BoatWorkshop.BOAT_STATION) < 1.0
			and scene.npc_states.gaspar.pos.distance_to(BoatWorkshop.NET_STATION) < 1.0,
			"Nara cuida do casco e Gaspar alcança os nós da rede."):
		return false
	if not await _observe_resident_work(driver, "nara", BoatWorkshop.BOAT_STATION) \
			or not await _observe_resident_work(driver, "gaspar", BoatWorkshop.NET_STATION):
		return false
	if not await _capture("02_estacoes") or not await driver.walk_to(BoatWorkshop.ROSTER_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	var request := BoatWorkshop.REQUEST_ID
	if not _check(_panel_contains(scene, "As amarras do barco precisam de fibras")
			and not game.flag(Story.request_flag(request)), "Consultar o quadro esclarece o reparo sem aceitar o pedido."):
		return false
	if not await driver.activate_button("Fechar o quadro") or not await _speak_to_resident(driver, "gaspar"):
		return false
	if not await _observe_village_portrait(driver, "gaspar", "knots", "redes", "Ler o quadro de travessias"):
		return false
	if not await driver.activate_button("Ler o quadro de travessias"):
		return false
	if not _check(_panel_contains(scene, "As amarras do barco precisam de fibras")
			and not game.flag(Story.request_flag(request)), "Gaspar abre o quadro e mantém a oferta de Nara intacta."):
		return false
	if not await driver.activate_button("Fechar o quadro") or not await _speak_to_resident(driver, "nara"):
		return false
	driver.step()
	if not _check(scene.resident_work.frames.nara == -1 and _panel_contains(scene, "Com oito fibras")
			and not game.flag(Story.request_flag(request)), "A conversa explica a amarra antes da escolha de aceitar."):
		return false
	if not await _observe_village_portrait(driver, "nara", "fray", "oficina", "Pedidos deste morador"):
		return false
	if not await driver.activate_button("Outros assuntos"):
		return false
	if not _check(_has_enabled_dialogue_button(scene.ui.panel, "Gostos e lembranças"),
			"Nara também oferece as ações sociais habituais."):
		return false
	if not await driver.activate_button("Até logo") or not await _speak_to_resident(driver, "nara"):
		return false
	var fiber: int = game.count("fiber")
	var money: int = game.money
	if not await driver.activate_button("Pedidos deste morador") or not await driver.activate_button("Aceitar · O barco que volta"):
		return false
	if not await driver.activate_button("Voltar"):
		return false
	if not _check(_panel_contains(scene, "Essas fibras servem") and game.count("fiber") == fiber,
			"Nara reconhece as fibras e aguarda a entrega confirmada."):
		return false
	if not await driver.activate_button("Pedidos deste morador"):
		return false
	if not await driver.activate_button("Entregar a Nara"):
		return false
	if not _check(game.count("fiber") == fiber - 8 and game.money == money + 120
			and game.reward_receipts.has("side:" + request), "Nara recebe oito fibras do mundo e entrega 120 ouros uma vez."):
		return false
	if not await _capture("03_entrega") or not await driver.activate_button("Voltar"):
		return false
	if not _check(_panel_contains(scene, "lado leste do píer"), "Nara indica o local da corda reforçada."):
		return false
	if not await _observe_village_portrait(driver, "nara", "knot", "oficina", "Até logo"):
		return false
	if not await driver.activate_button("Até logo"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Oficina de barcos e redes")
			and _panel_contains(scene, "O Santuário das Águas fica ao norte do píer."), "O mapa situa a oficina junto ao Lago Sereno."):
		return false
	if not await _resume_from_map(driver) or not await driver.walk_to(BoatWorkshop.ROSTER_APPROACH):
		return false
	if not _check(world.region == BoatWorkshop.AREA and scene.npc_states.nara.area == BoatWorkshop.AREA
			and scene.npc_states.gaspar.area == BoatWorkshop.AREA, "A recarga preserva os dois moradores na oficina."):
		return false
	if not await _speak_to_resident(driver, "nara"):
		return false
	if not _check(_panel_contains(scene, "lado leste do píer")
			and game.money == money + 120 and game.count("fiber") == fiber - 8,
			"O reparo e o pagamento permanecem registrados após recarregar."):
		return false
	if not await driver.activate_button("Até logo") or not await driver.walk_to(BoatWorkshop.ROSTER_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Amarras reforçadas") and game.reward_receipts.has("side:" + request),
			"O quadro mantém o registro do reparo depois de recarregar."):
		return false
	if not await _capture("04_quadro") or not await driver.activate_button("Fechar o quadro"):
		return false
	if not await driver.walk_to(Vector2(350, 492)) or not await _review_resident_family(driver, "nara", Vector2(552, 433)):
		return false
	if not await _review_resident_family(driver, "gaspar", Vector2(552, 433)):
		return false
	var exit := _portal_named(world, "exit_" + BoatWorkshop.AREA)
	if not await driver.walk_to(Vector2(535, 447)):
		return false
	game.minutes = 705.0
	if not await _observe_resident_crossing(driver, "nara", exit) or not await driver.cross_portal(exit):
		return false
	if not await driver.walk_to(Vector2(657, 486)):
		return false
	game.minutes = 752.0
	if not await _observe_resident_crossing(driver, "gaspar", exit):
		return false
	var pier := BoatWorkshop.BELAY + Vector2(-18, -15)
	if not await driver.walk_to(pier) or not _check(world.water_at(pier)
			and world.walkable(BoatWorkshop.BELAY) and not world.walkable(pier + Vector2(0, 44)),
			"A corda fica no píer sem alargar ou bloquear suas tábuas."):
		return false
	await driver.advance(1.0)
	if not _check(scene.npc_states.nara.pos.distance_to(BoatWorkshop.PIER_EDGE) < 0.1
			and scene.resident_work.frames.nara == -1 and scene.resident_stride.texture_for("nara") != null,
			"Nara chega ao cais a pé e a corda fica guardada fora da oficina."):
		return false
	if not await _capture("05_amarra_no_pier") or not await driver.walk_to(Vector2(700, 416)):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 752.0
	if not _check(game.is_raining(), "A chuva chega pelo calendário.") or not await _observe_resident_crossing(driver, "gaspar", entrance):
		return false
	if not await _observe_resident_crossing(driver, "nara", entrance) or not await driver.cross_portal(entrance):
		return false
	if not await driver.walk_to(Vector2(517, 450)):
		return false
	await driver.advance(4.0)
	if not _check(scene.npc_states.nara.pos.distance_to(BoatWorkshop.BOAT_STATION) < 1.0
			and scene.npc_states.gaspar.pos.distance_to(BoatWorkshop.NET_STATION) < 1.0,
			"Na chuva os dois voltam à oficina durante seus horários da margem."):
		return false
	if not capture_dir.is_empty():
		await create_timer(4.6).timeout
	if not await _observe_resident_work(driver, "nara", BoatWorkshop.BOAT_STATION) \
			or not await _observe_resident_work(driver, "gaspar", BoatWorkshop.NET_STATION) \
			or not await _capture("06_oficina_na_chuva"):
		return false
	if not await driver.cross_portal(exit) or not await driver.travel("town"):
		return false
	return _check(scene.resident_stride.texture_for("nara") == null and scene.resident_stride.texture_for("gaspar") == null
		and not scene.resident_stride.actors.has("nara") and not scene.resident_stride.actors.has("gaspar"),
		"Os atlas da oficina saem da memória fora da região visível.")

func _walk_gaspar_home(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("lake") or not await driver.walk_to(Vector2(458, 552)):
		return false
	var tavern := _portal_named(world, "enter_" + Tavern.AREA)
	var boat := _portal_named(world, "enter_" + BoatWorkshop.AREA)
	if not _check(not tavern.is_empty() and world.walkable(tavern.trigger.get_center())
			and not world.walkable(Tavern.SILL + Vector2(53, -8)) and world.walkable(Tavern.SILL + Vector2(0, -47)),
			"A taverna deixa o batente e os fundos livres, com colisão na base."):
		return false
	game.minutes = 545.0
	if not await _observe_resident_crossing(driver, "gaspar", boat) or not await driver.cross_portal(boat):
		return false
	if not await driver.walk_to(Vector2(420, 472)):
		return false
	await driver.advance(5.0)
	if not _check(scene.npc_states.gaspar.pos.distance_to(BoatWorkshop.NET_STATION) < 1.0,
			"Gaspar começa à mesa de redes."):
		return false
	var boat_exit := _portal_named(world, "exit_" + BoatWorkshop.AREA)
	game.minutes = Tavern.GASPAR_SALON_TIME
	if not await _observe_resident_routes(driver, {"gaspar": [boat_exit, tavern]}):
		return false
	if not await driver.cross_portal(boat_exit) or not await driver.walk_to(Tavern.SILL + Vector2(0, 95)):
		return false
	if not await _capture("01_fachada_da_taverna") or not await driver.cross_portal(tavern) or not await driver.walk_to(Vector2(411, 458)):
		return false
	await driver.advance(5.0)
	if not _check(world.region == Tavern.AREA and scene.npc_states.gaspar.pos.distance_to(Tavern.GASPAR_EVENING) < 1.0
			and world.walkable(Tavern.GASPAR_DOOR.get_center()) and not world.walkable(Vector2(545, 215))
			and not world.walkable(Tavern.BENCH_FOOT - Vector2(0, 9))
			and world.walkable(Tavern.BENCH_FOOT - Vector2(0, 34))
			and world.interior_renderer.texture(Tavern.BENCH_ID) != null
			and world.interior_renderer.texture(Tavern.TABLE_ID) != null
			and world.walkable(Tavern.TABLE_FOOT - Vector2(0, 50))
			and not world.walkable(Tavern.TABLE_FOOT - Vector2(0, 10)),
			"Gaspar chega ao salão. Quarto, parede, banco e mesa respeitam as bases e os corredores."):
		return false
	if not await driver.walk_to(Tavern.TABLE_FOOT - Vector2(0, 50)) or not await _capture("02_gaspar_no_salao"):
		return false
	if not await driver.walk_to(Vector2(411, 458)):
		return false
	game.minutes = Tavern.GASPAR_BEDTIME
	if not await _observe_internal_resident_walk(driver, "gaspar", Tavern.GASPAR_DOOR, Tavern.GASPAR_REST):
		return false
	if not await driver.walk_to(Vector2(430, 182)) or not await _capture("03_quarto_de_gaspar"):
		return false
	var saved: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Taverna do Lago")
			and _panel_contains(scene, "a oeste da oficina de barcos"), "O mapa identifica a taverna e a ligação com a oficina."):
		return false
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == Tavern.AREA and scene.hero.distance_to(saved) < 1.0
			and scene.npc_states.gaspar.pos.distance_to(Tavern.GASPAR_REST) < 1.0,
			"A recarga restaura o quarto e a posição de Gaspar."):
		return false
	if not await _capture("04_recarga_na_taverna") or not await driver.walk_to(Vector2(411, 458)):
		return false
	var exit := _portal_named(world, "exit_" + Tavern.AREA)
	game.sleep_day()
	game.minutes = 545.0
	if not await _observe_resident_routes(driver, {"gaspar": [exit, boat]}):
		return false
	if not await driver.cross_portal(exit) or not await driver.cross_portal(boat) or not await driver.walk_to(BoatWorkshop.ROSTER_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	return _check(scene.npc_states.gaspar.area == BoatWorkshop.AREA and _panel_contains(scene, "Quadro de travessias"),
		"Gaspar volta às redes e a oficina continua acessível.")

func _walk_sora_home(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("lake"):
		return false
	var entrance := _portal_named(world, "enter_" + SoraObservatory.AREA)
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(535, 455)):
		return false
	game.minutes = 1200.0
	await driver.advance(7.0)
	if not _check(world.region == SoraObservatory.AREA and scene.npc_states.sora.pos.distance_to(SoraObservatory.SCOPE_STATION) < 1.0
			and world.walkable(SoraObservatory.HOME_DOOR.get_center())
			and not world.walkable(Vector2(740, 340))
			and not world.walkable(SoraObservatory.HOME_CABINET_FOOT - Vector2(0, 9))
			and world.walkable(SoraObservatory.HOME_CABINET_FOOT - Vector2(0, 36))
			and world.interior_renderer.texture(SoraObservatory.HOME_CABINET) != null,
			"Sora ainda usa a luneta à noite. A passagem e os móveis do quarto têm contatos próprios."):
		return false
	game.minutes = SoraObservatory.BEDTIME
	if not await _observe_internal_resident_walk(driver, "sora", SoraObservatory.HOME_DOOR, SoraObservatory.HOME_STATION):
		return false
	if not await driver.walk_to(Vector2(716, 409)) or not await _capture("01_passagem_da_luneta"):
		return false
	if not await driver.walk_to(Vector2(832, 441)) or not await _capture("02_quarto_de_sora"):
		return false
	var saved: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == SoraObservatory.AREA and scene.hero.distance_to(saved) < 1.0
			and scene.npc_states.sora.pos.distance_to(SoraObservatory.HOME_STATION) < 1.0,
			"Continuar preserva o quarto, a posição e Sora após a vigília."):
		return false
	if not await _capture("03_recarga_no_observatorio") or not await driver.walk_to(Vector2(535, 455)):
		return false
	game.sleep_day()
	if not await _observe_internal_resident_walk(driver, "sora", SoraObservatory.HOME_DOOR, SoraObservatory.DESK_STATION):
		return false
	if not await driver.walk_to(SoraObservatory.NOTES_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "A água segue para o sul"), "O caderno está acessível pela manhã."):
		return false
	if not await _capture("04_caderno_pela_manha") or not await driver.activate_button("Fechar o caderno"):
		return false
	var exit := _portal_named(world, "exit_" + SoraObservatory.AREA)
	if not await driver.cross_portal(exit):
		return false
	return _check(world.region == "lake" and scene.hero.distance_to(exit.arrival) < 5.0, "A saída volta à trilha do observatório.")

func _walk_sora_observatory(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	if not await driver.travel("lake") or not await driver.walk_to(Vector2(1460, 511)):
		return false
	var entrance := _portal_named(world, "enter_" + SoraObservatory.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and world.walkable(SoraObservatory.SILL + Vector2(50, -53))
			and not world.walkable(SoraObservatory.SILL + Vector2(50, -8)),
			"O posto tem passagem pelo centro do batente e pelos fundos."):
		return false
	game.minutes = 540.0
	if not await _capture("01_fachada") or not await driver.cross_portal(entrance):
		return false
	var behind := SoraObservatory.DESK_FOOT + Vector2(0, -44)
	if not _check(world.region == SoraObservatory.AREA and world.walkable(behind)
			and not world.walkable(SoraObservatory.DESK_FOOT + Vector2(0, -10))
			and not world.walkable(SoraObservatory.SCOPE_FOOT + Vector2(0, -10))
			and world.walkable(SoraObservatory.SCOPE_STATION),
			"A luneta e a mesa têm contato pelo apoio e deixam passagem."):
		return false
	if not await driver.walk_to(behind) or not await driver.walk_to(Vector2(501, 437)):
		return false
	if not await _capture("02_interior") or not await _observe_resident_work(driver, "sora", SoraObservatory.DESK_STATION):
		return false
	if not await _speak_to_resident(driver, "sora") or not await _observe_village_portrait(
			driver, "sora", "waves", "mesa", "Abrir o caderno de observações"):
		return false
	if not await driver.activate_button("Abrir o caderno de observações"):
		return false
	if not _check(_panel_contains(scene, "0 de 3 condições") and _panel_contains(scene, "A água segue para o sul")
			and not game.flag(SoraObservatory.note_flag("day")), "A primeira leitura mostra a corrente sem registrar sozinha."):
		return false
	if not await driver.activate_button("Anotar · Corrente diurna"):
		return false
	if not _check(game.flag(SoraObservatory.note_flag("day")) and _panel_contains(scene, "1 de 3 condições"),
			"Anotar a corrente acrescenta a primeira entrada."):
		return false
	if not await _capture("03_registro_diurno") or not await driver.activate_button("Fechar o caderno"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Observatório de Sora")
			and _panel_contains(scene, "observatório a leste do santuário"), "O mapa situa o observatório no Lago Sereno."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await _review_resident_family(driver, "sora", Vector2(565, 449)):
		return false
	if not await driver.walk_to(Vector2(550, 430)):
		return false
	game.minutes = 1200.0
	await driver.advance(4.0)
	if not await _observe_resident_work(driver, "sora", SoraObservatory.SCOPE_STATION, "sora_scope"):
		return false
	if not await driver.walk_to(Vector2(574, 449)):
		return false
	var exit := _portal_named(world, "exit_" + SoraObservatory.AREA)
	game.minutes = 706.0
	if not await _observe_resident_crossing(driver, "sora", exit) or not await driver.cross_portal(exit):
		return false
	for light: Vector2 in SoraObservatory.LIGHTS:
		if not _check(world.water_at(light) and not world.walkable(light), "A luz está sobre água fora do piso jogável."):
			return false
	game.minutes = 1090.0
	if not await driver.walk_to(Vector2(1055, 808)):
		return false
	await driver.advance(8.0)
	if not _check(scene.npc_states.sora.pos.distance_to(SoraObservatory.EVENING_POST) < 1.0,
			"Sora acompanha as luzes da margem ao anoitecer."):
		return false
	if not await driver.walk_to(SoraObservatory.LOOKOUT) or not await _capture("04_luzes"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Algumas sobem contra a corrente"), "O ponto de observação reconhece a noite seca."):
		return false
	if not await driver.activate_button("Anotar · Luzes ao anoitecer") or not await driver.activate_button("Fechar o caderno"):
		return false
	if not _check(game.flag(SoraObservatory.note_flag("night")), "A margem registra a segunda entrada."):
		return false
	if not await driver.walk_to(Vector2(1014, 810)):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 1090.0
	if not _check(game.is_raining(), "O quarto dia usa a chuva do calendário.") or not await _observe_resident_crossing(driver, "sora", entrance):
		return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(564, 447)):
		return false
	await driver.advance(4.0)
	if not _check(scene.npc_states.sora.pos.distance_to(SoraObservatory.DESK_STATION) < 1.0,
			"Sora retorna à mesa no horário das luzes durante a chuva."):
		return false
	if not await _speak_to_resident(driver, "sora") or not _check(_panel_contains(scene, "a chuva parte o reflexo"),
			"Sora fala da chuva no mesmo horário em que observa as luzes em céu limpo."):
		return false
	if not await driver.activate_button("Abrir o caderno de observações"):
		return false
	if not _check(_panel_contains(scene, "A chuva corta o reflexo") and _panel_contains(scene, "2 de 3 condições"),
			"A chuva tem leitura própria mesmo ao anoitecer."):
		return false
	if not await driver.activate_button("Anotar · Chuva no lago") or not await driver.activate_button("Fechar o caderno"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not await driver.walk_to(SoraObservatory.NOTES_APPROACH):
		return false
	driver.step()
	await driver.tap_key(KEY_E)
	return _check(world.region == SoraObservatory.AREA
			and scene.npc_states.get("sora", {}).get("area") == SoraObservatory.AREA
			and _panel_contains(scene, "3 de 3 condições") and game.quest_index == chapter,
			"Continuar preserva o local, Sora e as três entradas de observação.") and await _capture("05_caderno_na_chuva")

func _walk_davi_workshop(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	var survey := "--davi-survey" in OS.get_cmdline_user_args()
	if not await driver.travel("marsh"):
		return false
	if survey:
		var point: Dictionary = DaviWorkshop.SURVEY_POINTS.davi_patrol_joint
		if not await driver.walk_to(point.pos):
			return false
		await driver.tap_key(KEY_E)
		if not _check(_panel_contains(scene, "A faixa azul marca um ponto") and not game.flag(DaviWorkshop.SURVEY_ACCEPTED)
				and DaviWorkshop.surveyed_count(game) == 0, "Examinar o encaixe antes da oferta não começa a vistoria."):
			return false
		if not await driver.activate_button("Voltar à passarela"):
			return false
	if not await driver.walk_to(Vector2(742, 492)):
		return false
	var entrance := _portal_named(world, "enter_" + DaviWorkshop.AREA)
	var facade: Dictionary = {}
	for prop: Dictionary in world.props:
		if prop.get("visual_id") == DaviWorkshop.FACADE_ID:
			facade = prop
			break
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and not facade.is_empty() and facade.door_sill == DaviWorkshop.SILL,
			"A proteção da fachada respeita o batente de entrada."):
		return false
	game.minutes = 510.0
	if not await _capture("01_clareira") or not await driver.cross_portal(entrance):
		return false
	var blocked := DaviWorkshop.BENCH_FOOT - Vector2(0, 12)
	var behind := DaviWorkshop.BENCH_FOOT - Vector2(0, 53)
	if not _check(world.walkable(behind) and not world.walkable(blocked)
			and world.walkable(DaviWorkshop.MODEL_APPROACH) and world.walkable(DaviWorkshop.BENCH_STATION),
			"A oficina protege os pés dos móveis e mantém livres os corredores e o ponto de uso."):
		return false
	if not await driver.walk_to(behind) or not await driver.walk_to(Vector2(527, 426)):
		return false
	if not _check(scene.npc_states.get("davi", {}).get("area") == DaviWorkshop.AREA,
			"Davi trabalha na oficina no começo da manhã.") or not await _capture("02_bancada"):
		return false
	if not await _observe_resident_work(driver, "davi", DaviWorkshop.BENCH_STATION):
		return false
	if not await _speak_to_resident(driver, "davi") or not await _observe_village_portrait(
			driver, "davi", "joinery", "bancada", "Examinar a maquete"):
		return false
	if not await driver.activate_button("Examinar a maquete"):
		return false
	if not _check(_panel_contains(scene, "Maquete da passarela")
			and not game.flag(DaviWorkshop.DRAWING_FLAG), "A primeira visita apresenta as peças sem registrar uma escolha."):
		return false
	if not await driver.activate_button("Testar com uma base inteira"):
		return false
	if not _check(_panel_contains(scene, "A folha encalha no apoio")
			and not game.flag(DaviWorkshop.DRAWING_FLAG), "A base inteira retém a água e ainda permite testar outra peça."):
		return false
	if not await driver.activate_button("Voltar às peças") or not await driver.activate_button("Testar com um vão no meio"):
		return false
	if not _check(_panel_contains(scene, "A folha passa por baixo") and not game.flag(DaviWorkshop.DRAWING_FLAG),
			"O vão deixa a água passar. O esboço só entra no registro por escolha explícita."):
		return false
	if not await driver.activate_button("Prender o esboço") or not await _capture("03_planta"):
		return false
	if not await driver.activate_button("Sair da maquete"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Oficina de Davi")
			and _panel_contains(scene, "fica na clareira junto à passarela"), "O mapa situa a oficina em Brejo Manso."):
		return false
	if not await _resume_from_map(driver) or not await driver.walk_to(DaviWorkshop.MODEL_APPROACH):
		return false
	driver.step()
	await driver.tap_key(KEY_E)
	if not _check(world.region == DaviWorkshop.AREA and _panel_contains(scene, "Seu esboço está preso")
			and game.flag(DaviWorkshop.DRAWING_FLAG) and game.quest_index == chapter,
			"Continuar preserva a oficina e seu esboço, com o capítulo no mesmo ponto."):
		return false
	if not await driver.activate_button("Sair da maquete") or not await _capture("06_esboco_apos_retomar"):
		return false
	if not await _speak_to_resident(driver, "davi") or not _check(_panel_contains(scene, "Prendi seu esboço"),
			"Davi reconhece no diálogo o desenho preservado após a recarga."):
		return false
	if survey:
		return await _walk_davi_survey(driver)
	if not await driver.activate_button("Até logo") or not await _review_resident_family(driver, "davi", Vector2(529, 443)):
		return false
	if not await driver.walk_to(Vector2(587, 449)):
		return false
	var exit := _portal_named(world, "exit_" + DaviWorkshop.AREA)
	game.minutes = 610.0
	if not await _observe_resident_crossing(driver, "davi", exit) or not await driver.cross_portal(exit):
		return false
	if not await driver.walk_to(Vector2(961, 748)):
		return false
	await driver.advance(10.0)
	if not _check(scene.npc_states.davi.pos.distance_to(DaviWorkshop.INSPECTION) < 1.0,
			"Davi chega a pé ao posto de inspeção antes da água.") or not await _capture("04_inspecao"):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 610.0
	if not _check(game.is_raining(), "A chuva toma o lugar da ronda no mesmo horário.") or not await _observe_resident_crossing(driver, "davi", entrance):
		return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(568, 430)):
		return false
	await driver.advance(5.0)
	return _check(scene.npc_states.davi.pos.distance_to(DaviWorkshop.BENCH_STATION) < 1.0,
		"Davi volta à bancada no horário que passaria no Remanso.") and await _capture("05_bancada_na_chuva")

func _walk_davi_survey(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	if not await driver.activate_button(DaviWorkshop.SURVEY_TITLE) or not _check(
			_panel_contains(scene, "120 ouros") and _panel_contains(scene, "estaca no píer")
			and not game.flag(DaviWorkshop.SURVEY_ACCEPTED),
			"A oferta apresenta local, propósito e pagamento sem aceitar pelo jogador."):
		return false
	if not await _capture("07_oferta_davi"):
		return false
	if not await driver.activate_button("Até logo") or not await _read_requests_journal(driver, "Vistoria do Remanso", false):
		return false
	if not await _speak_to_resident(driver, "davi") or not await driver.activate_button(DaviWorkshop.SURVEY_TITLE):
		return false
	if not await driver.activate_button("Aceitar a vistoria") or not _check(
			game.flag(DaviWorkshop.SURVEY_ACCEPTED), "A escolha de aceitar abre o relatório."):
		return false
	if not await driver.activate_button("Até logo") or not await _read_requests_journal(driver, "0/2 pontos anotados"):
		return false
	var money: int = game.money
	var xp: int = game.skills.nature
	var exit := _portal_named(world, "exit_" + DaviWorkshop.AREA)
	if not await driver.cross_portal(exit):
		return false
	var first: Dictionary = DaviWorkshop.SURVEY_POINTS.davi_patrol_joint
	if not _check(world.walkable(first.pos) and not world.walkable(first.foot - Vector2(0, 5)),
			"A estaca tem contato próprio e o ponto de inspeção fica livre sobre a passarela."):
		return false
	if not await driver.walk_to(first.pos) or not await _capture("08_estaca_com_faixa"):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Anotar no relatório") or not _check(
			DaviWorkshop.surveyed_count(game) == 1 and _panel_contains(scene, "Este ponto já está no seu relatório."),
			"Anotar confirma um único ponto identificável."):
		return false
	if not await driver.activate_button("Voltar à passarela"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not _check(
			DaviWorkshop.surveyed_count(game) == 1 and world.region == "marsh" and game.money == money,
			"Continuar recompõe o relatório parcial sem concluir ou pagar a vistoria."):
		return false
	if not await driver.walk_to(first.pos):
		return false
	await driver.tap_key(KEY_E)
	if not _check(not _has_enabled_dialogue_button(scene.ui.panel, "Anotar no relatório")
			and DaviWorkshop.surveyed_count(game) == 1, "Revisitar o ponto conferido não repete o registro."):
		return false
	if not await driver.activate_button("Voltar à passarela") or not await _read_requests_journal(driver, "1/2 pontos anotados"):
		return false
	var second: Dictionary = DaviWorkshop.SURVEY_POINTS.davi_remanso_post
	if not _check(world.walkable(second.pos) and Marsh.DECK.has_point(second.pos),
			"O ponto do Remanso é alcançável andando no píer."):
		return false
	if not await driver.walk_to(second.pos) or not await _capture("09_pier_do_remanso"):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Anotar no relatório") or not await driver.activate_button("Voltar à passarela"):
		return false
	if not await _read_requests_journal(driver, "Pronto para entregar · Vistoria do Remanso"):
		return false
	if not _check(game.money == money and not game.reward_receipts.has(DaviWorkshop.SURVEY_RECEIPT),
			"Conferir o último ponto prepara a entrega sem pagar à distância."):
		return false

	game.minutes = 610.0
	await driver.advance(22.0)
	if not await _speak_to_resident(driver, "davi"):
		return false
	if not await _capture("10_entrega_no_remanso") or not await driver.activate_button("Entregar o relatório a Davi"):
		return false
	if not _check(game.money == money + DaviWorkshop.SURVEY_FARE and game.skills.nature == xp + DaviWorkshop.SURVEY_XP
			and game.reward_receipts.has(DaviWorkshop.SURVEY_RECEIPT) and game.quest_index == chapter
			and _panel_contains(scene, "Instalei as réguas nos dois pontos"),
			"Davi recebe o relatório em pessoa, paga uma só vez e confirma a instalação."):
		return false
	if not await driver.activate_button("Até logo") or not await driver.walk_to(second.pos):
		return false
	if not await _capture("11_regua_instalada"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not await driver.walk_to(second.pos):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Davi fixou uma régua de cheia aqui")
			and game.money == money + DaviWorkshop.SURVEY_FARE
			and not _has_enabled_dialogue_button(scene.ui.panel, "Anotar no relatório"),
			"A régua instalada e o pagamento sobrevivem à recarga."):
		return false
	if not await driver.activate_button("Voltar à passarela"):
		return false
	return await _read_requests_journal(driver, "Concluído · Vistoria do Remanso") \
		and await _read_requests_journal(driver, "+120 ouros · 24 XP de Natureza")

func _read_requests_journal(driver: Driver, label: String, expected: bool = true) -> bool:
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Meus pedidos"):
		return false
	if not _check(_panel_contains(driver.main, label) == expected, "O Diário %s «%s»." % ["mostra" if expected else "oculta", label]):
		return false
	if not await driver.activate_button("Voltar"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	return not driver.main.ui.modal

func _walk_davi_home(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("marsh") or not await driver.walk_to(Vector2(742, 492)):
		return false
	game.minutes = 495.0
	if not await driver.cross_portal(_portal_named(world, "enter_" + DaviWorkshop.AREA)):
		return false
	if not await driver.walk_to(Vector2(484, 468)):
		return false
	await driver.advance(4.0)
	var threshold := DaviWorkshop.HOME_DOOR.get_center()
	if not _check(world.region == DaviWorkshop.AREA and world.walkable(threshold)
			and not world.walkable(Vector2(threshold.x, 330))
			and not world.walkable(DaviWorkshop.HOME_CHEST_FOOT - Vector2(0, 10))
			and world.walkable(DaviWorkshop.HOME_CHEST_FOOT - Vector2(0, 47))
			and not world.walkable(DaviWorkshop.HOME_BED_FOOT - Vector2(0, 24))
			and world.interior_renderer.texture(DaviWorkshop.CHEST_ID) != null
			and scene.npc_states.davi.pos.distance_to(DaviWorkshop.BENCH_STATION) < 1.0,
			"O quarto tem batente, parede, móvel com colisão e corredor livre ao fundo. Davi está na bancada."):
		return false
	game.minutes = DaviWorkshop.BEDTIME
	if not await _observe_internal_resident_walk(driver, "davi", DaviWorkshop.HOME_DOOR, DaviWorkshop.HOME_STATION):
		return false
	if not await driver.walk_to(Vector2(306, 423)) or not await _capture("01_passagem"):
		return false
	if not await driver.walk_to(Vector2(190, 432)) or not await _capture("02_quarto"):
		return false
	var saved_position: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == DaviWorkshop.AREA and scene.hero.distance_to(saved_position) < 1.0
			and scene.npc_states.davi.pos.distance_to(DaviWorkshop.HOME_STATION) < 1.0,
			"Continuar restaura os dois dentro do quarto."):
		return false
	if not await _capture("03_quarto_apos_recarga"):
		return false
	var day: int = game.day
	game.sleep_day()
	if not _check(game.day == day + 1, "A rotina volta ao horário da manhã pelo calendário."):
		return false
	if not await _observe_internal_resident_walk(driver, "davi", DaviWorkshop.HOME_DOOR, DaviWorkshop.BENCH_STATION):
		return false
	if not await driver.walk_to(DaviWorkshop.MODEL_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Maquete da passarela"), "A maquete continua disponível após voltar do quarto."):
		return false
	if not await _capture("04_maquete_de_manha") or not await driver.activate_button("Sair da maquete"):
		return false
	var exit := _portal_named(world, "exit_" + DaviWorkshop.AREA)
	if not await driver.cross_portal(exit):
		return false
	return _check(world.region == "marsh" and scene.hero.distance_to(exit.arrival) < 5.0,
		"A saída da oficina leva à passarela.")

func _observe_internal_resident_walk(driver: Driver, resident: String, threshold: Rect2, destination: Vector2) -> bool:
	var scene := driver.main
	var area: String = scene.world.region
	var passed_threshold := false
	for frame: int in range(60 * 16):
		var previous: Vector2 = scene.npc_states[resident].pos
		driver.step()
		var state: Dictionary = scene.npc_states[resident]
		var feet: Vector2 = state.pos
		if not _check(state.area == area and feet.distance_to(previous) < 0.80
				and scene.world.walkable(feet), "%s percorre somente piso livre a passo contínuo." % resident):
			return false
		passed_threshold = passed_threshold or threshold.has_point(feet)
		if feet.distance_to(destination) < 0.5:
			return _check(passed_threshold, "%s chega ao destino pelo batente interno." % resident)
		if frame % 120 == 0:
			await process_frame
	return _check(false, "%s não chegou ao destino. Posição: %s." % [resident, scene.npc_states[resident].pos])

func _walk_ema_home(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("marsh") or not await driver.walk_to(Vector2(1338, 494)):
		return false
	var nav_world: Node2D = scene._village_routines.geometry["marsh"]
	var entrance := _portal_named(world, "enter_" + EmaHome.AREA)
	if not _check(not entrance.is_empty() and entrance == _portal_named(nav_world, "enter_" + EmaHome.AREA)
			and world.walkable(entrance.trigger.get_center())
			and not world.walkable(EmaHome.SILL + Vector2(49, -6))
			and world.walkable(EmaHome.SILL + Vector2(49, -44))
			and _portal_named(world, "enter_marsh_house").is_empty(),
			"A casa de Ema tem soleira e passagem pelos fundos próprias. A Casa das Marés segue fechada."):
		return false
	if not await _capture("01_fachada"):
		return false
	game.minutes = EmaHome.BEDTIME
	if not await _observe_resident_crossing(driver, "ema", entrance) or not await driver.cross_portal(entrance):
		return false
	var exit := _portal_named(world, "exit_" + EmaHome.AREA)
	if not await driver.walk_to(Vector2(566, 428)):
		return false
	await driver.advance(4.0)
	if not _check(scene.npc_states.ema.pos.distance_to(EmaHome.REST) < 1.0
			and world.walkable(EmaHome.SEWING_FOOT - Vector2(0, 35))
			and not world.walkable(EmaHome.SEWING_FOOT - Vector2(0, 9))
			and not world.walkable(EmaHome.BED_FOOT - Vector2(0, 28))
			and world.interior_renderer.texture(EmaHome.SEWING_ID) != null,
			"Ema vai até a cama. O móvel de costura tem base sólida e passagem livre atrás."):
		return false
	if not await _capture("02_costura_e_descanso"):
		return false
	var saved_position: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Casa de Ema")
			and _panel_contains(scene, "a leste da Casa das Marés"), "O mapa distingue as duas moradias."):
		return false
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == EmaHome.AREA and not game.pet
			and scene.hero.distance_to(saved_position) < 1.0
			and scene.npc_states.ema.pos.distance_to(EmaHome.REST) < 1.0,
			"Continuar restaura Ema e o jogador sem desbloquear Lume."):
		return false
	if not await _capture("03_recarga_no_quarto"):
		return false
	game.sleep_day()
	game.minutes = 540.0
	if not await _observe_resident_crossing(driver, "ema", exit) or not await driver.cross_portal(exit):
		return false
	if not await driver.walk_to(Vector2(1216, 447)):
		return false
	game.inventory["wood"] = 6
	game.inventory["fish"] = 1
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Reparar o abrigo e acolher Lume"):
		return false
	if not _check(not game.pet and game.count("wood") == 6 and game.count("fish") == 1
			and _portal_named(world, "enter_marsh_house").is_empty()
			and _portal_named(nav_world, "enter_marsh_house").is_empty(),
			"A aproximação pelo lado da casa de Ema não contorna o pré-requisito do guardião."):
		return false
	game.set_flag("boss4")
	if not await driver.activate_button("Reparar o abrigo e acolher Lume") or not await driver.activate_button("Continuar explorando"):
		return false
	driver.step()
	var cottage := _portal_named(world, "enter_marsh_house")
	if not _check(game.pet and game.count("pet_token") == 1 and game.count("wood") == 0 and game.count("fish") == 0
			and not cottage.is_empty() and cottage == _portal_named(nav_world, "enter_marsh_house")
			and entrance == _portal_named(world, "enter_" + EmaHome.AREA),
			"A adoção libera só a nova soleira e consome os materiais uma vez."):
		return false
	if not await driver.walk_to(Vector2(1167, 467)):
		return false
	if scene.npc_states.ema.area != TidalCottage.AREA and not await _observe_resident_crossing(driver, "ema", cottage):
		return false
	if not await driver.cross_portal(cottage) or not await driver.walk_to(Vector2(480, 430)):
		return false
	await driver.advance(4.0)
	if not _check(scene.npc_states.ema.pos.distance_to(TidalCottage.FOLDING) < 1.0,
			"Ema usa a estação de panos na Casa das Marés após a adoção."):
		return false
	if not await _capture("04_ema_na_casa_das_mares"):
		return false
	if not await _observe_resident_work(driver, "ema", TidalCottage.FOLDING):
		return false
	if not await _speak_to_resident(driver, "ema") or not await _observe_village_portrait(
			driver, "ema", "linen", "casa_das_mares", "Pedidos desta moradora"):
		return false
	var acceptance := Story.request_flag(TidalCottage.REQUEST_ID)
	if not await driver.activate_button("Pedidos desta moradora") or not _check(
			_panel_contains(scene, "Disponível · Um canto seco") and not game.flag(acceptance)
			and game.count("wood") == 0 and game.count("pet_token") == 1,
			"A adoção e a conversa preservam a escolha de aceitar o pedido da madeira."):
		return false
	if not await driver.activate_button("Voltar") or not await driver.activate_button("Até logo"):
		return false
	if not await _review_resident_family(driver, "ema", Vector2(460, 439)):
		return false
	var cottage_exit := _portal_named(world, "exit_marsh_house")
	game.minutes = EmaHome.BEDTIME
	if not await _observe_resident_routes(driver, {"ema": [cottage_exit, entrance]}):
		return false
	if not await driver.cross_portal(cottage_exit) or not await driver.cross_portal(entrance):
		return false
	await driver.advance(4.0)
	return _check(game.pet and scene.npc_states.ema.area == EmaHome.AREA
			and scene.npc_states.ema.pos.distance_to(EmaHome.REST) < 1.0,
			"Mesmo após adotar Lume, a rotina de Ema volta para a própria casa à noite.") and await _capture("05_volta_para_casa")

func _walk_joana_home(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("marsh"):
		return false
	var entrance := _portal_named(world, "enter_" + JoanaPost.AREA)
	game.minutes = 1080.0
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(519, 471)):
		return false
	await driver.advance(12.0)
	var threshold := JoanaPost.HOME_DOOR.get_center()
	if not _check(scene.npc_states.joana.pos.distance_to(JoanaPost.REST) < 1.0
			and world.walkable(threshold) and not world.walkable(Vector2(threshold.x, 366))
			and world.walkable(JoanaPost.TEA_FOOT - Vector2(0, 34))
			and not world.walkable(JoanaPost.TEA_FOOT - Vector2(0, 9))
			and not world.walkable(JoanaPost.BED_FOOT - Vector2(0, 28))
			and world.interior_renderer.texture(JoanaPost.TEA_ID) != null,
			"O quarto tem batente, parede e duas bases sólidas. Joana faz a pausa no posto."):
		return false
	if not await _capture("01_pausa_no_posto"):
		return false
	game.minutes = JoanaPost.BEDTIME
	if not await _observe_internal_resident_walk(driver, "joana", JoanaPost.HOME_DOOR, JoanaPost.HOME_STATION):
		return false
	if not await driver.walk_to(Vector2(249, 449)) or not await _capture("02_quarto"):
		return false
	var saved_position: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(scene.hero.distance_to(saved_position) < 1.0 and world.region == JoanaPost.AREA
			and scene.npc_states.joana.pos.distance_to(JoanaPost.HOME_STATION) < 1.0,
			"Continuar restaura Joana e o jogador no quarto."):
		return false
	if not await _capture("03_quarto_apos_recarga") or not await driver.walk_to(Vector2(500, 451)):
		return false
	game.sleep_day()
	if not await _observe_internal_resident_walk(driver, "joana", JoanaPost.HOME_DOOR, JoanaPost.SORTING):
		return false
	if not await driver.walk_to(JoanaPost.STOCK_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "terra firme ao sul da passarela"), "Joana volta ao serviço e o caderno continua disponível."):
		return false
	if not await _capture("04_caderno_de_manha") or not await driver.activate_button("Fechar o caderno"):
		return false
	var exit := _portal_named(world, "exit_" + JoanaPost.AREA)
	return await driver.cross_portal(exit) and _check(world.region == JoanaPost.EXTERIOR
		and scene.hero.distance_to(exit.arrival) < 5.0, "A porta do posto devolve à passarela.")



func _walk_joana_post(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	var request := JoanaPost.REQUEST_ID
	var acceptance := Story.request_flag(request)
	var receipt := "side:" + request
	if not await driver.travel("marsh") or not await driver.walk_to(Vector2(988, 477)):
		return false
	var entrance := _portal_named(world, "enter_" + JoanaPost.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and not world.walkable(JoanaPost.SILL + Vector2(51, -6))
			and world.walkable(JoanaPost.SILL + Vector2(51, -52)), "A porta e a retaguarda respeitam a base da fachada."):
		return false
	if not await _capture("01_posto_na_passarela") or not await driver.cross_portal(entrance):
		return false
	var exit := _portal_named(world, "exit_" + JoanaPost.AREA)
	var behind := JoanaPost.RACK_FOOT + Vector2(0, -57)
	if not _check(world.region == JoanaPost.AREA and world.walkable(behind)
			and not world.walkable(JoanaPost.RACK_FOOT + Vector2(0, -12))
			and not world.walkable(JoanaPost.SEAT_FOOT + Vector2(0, -14)),
			"A bancada e o banco têm bases sólidas e a passagem pelos fundos é livre."):
		return false
	game.minutes = 575.0
	if not await driver.walk_to(behind) or not await driver.walk_to(JoanaPost.STOCK_APPROACH) or not await _capture("02_bancada"):
		return false
	if not await _observe_resident_work(driver, "joana", JoanaPost.SORTING):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "terra firme ao sul da passarela") and not game.flag(acceptance),
			"O caderno dá a pista de coleta sem aceitar pedido."):
		return false
	if not await driver.activate_button("Fechar o caderno") or not await _speak_to_resident(driver, "joana"):
		return false
	if not await _observe_village_portrait(driver, "joana", "herbs", "oferta", "Pedidos deste morador"):
		return false
	if not await driver.activate_button("Pedidos deste morador"):
		return false
	if not _check(_panel_contains(scene, "Disponível · Aromas do caminho") and not game.flag(acceptance),
			"Conversar e examinar a oferta preservam a escolha do jogador."):
		return false
	if not await driver.activate_button("Aceitar · Aromas do caminho") or not await driver.activate_button("Voltar") \
			or not await driver.activate_button("Até logo"):
		return false
	if not _check(game.flag(acceptance), "O aceite explícito libera a etapa de coleta.") or not await driver.cross_portal(exit):
		return false
	if not await _gather_resources(driver, "herb", 5, ["marsh", "forest"]):
		return false
	if not _check(not game.completed_sides.has(request) and not game.reward_receipts.has(receipt),
			"Recolher os materiais não encerra o pedido antes da entrega."):
		return false
	game.minutes = 575.0
	if not await driver.travel("marsh") or not await driver.cross_portal(entrance) or not await _speak_to_resident(driver, "joana"):
		return false
	if not _check(_panel_contains(scene, "Quer me entregar os cinco ramos agora?"),
			"A conversa reconhece as ervas e espera a entrega.") \
			or not await _observe_village_portrait(driver, "joana", "herbs", "retorno", "Pedidos deste morador"):
		return false
	var initial_herbs: int = game.count("herb")
	var initial_money: int = game.money
	if not await driver.activate_button("Pedidos deste morador") or not await driver.activate_button("Entregar a Joana"):
		return false
	if not _check(game.count("herb") == initial_herbs - 5 and game.money == initial_money + 150
			and game.reward_receipts.has(receipt) and _panel_contains(scene, "Concluído · Aromas do caminho"),
			"A entrega presencial consome cinco ervas, paga 150 ouros uma vez e confirma a conclusão."):
		return false
	if not await _capture("03_entrega") or not await driver.activate_button("Voltar") \
			or not await driver.activate_button("Até logo"):
		return false
	if not await driver.walk_to(JoanaPost.STOCK_APPROACH):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Posto comunitário de Joana")
			and _panel_contains(scene, "entre a oficina e a Casa das Marés"), "O mapa situa o posto no Brejo Manso."):
		return false
	if not await _resume_from_map(driver) or not await driver.walk_to(JoanaPost.STOCK_APPROACH):
		return false
	driver.step()
	await driver.tap_key(KEY_E)
	if not _check(world.region == JoanaPost.AREA and _panel_contains(scene, "As cinco ervas que você trouxe")
			and game.reward_receipts.has(receipt) and game.money == initial_money + 150 and game.quest_index == chapter,
			"O caderno e o pagamento sobrevivem à recarga com o capítulo no mesmo ponto."):
		return false
	if not await _capture("04_caderno") or not await driver.activate_button("Fechar o caderno"):
		return false
	if not await _review_resident_family(driver, "joana", Vector2(562, 446)):
		return false
	if not await driver.walk_to(Vector2(576, 447)):
		return false
	game.minutes = 719.0
	if not await _observe_resident_crossing(driver, "joana", exit) or not await driver.cross_portal(exit):
		return false
	if not await driver.walk_to(Vector2(1083, 575)):
		return false
	await driver.advance(8.0)
	if not _check(scene.npc_states.joana.pos.distance_to(JoanaPost.VISIT) < 1.0,
			"Joana chega à passarela da Casa das Marés.") or not await _capture("05_visita"):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 719.0
	if not _check(game.is_raining(), "A chuva segue o calendário no quarto dia.") or not await _observe_resident_crossing(driver, "joana", entrance):
		return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(566, 451)):
		return false
	await driver.advance(5.0)
	return _check(scene.npc_states.joana.pos.distance_to(JoanaPost.SORTING) < 1.0,
		"Joana volta à estação de ervas no horário da visita quando chove.") and await _capture("06_chuva_no_posto")

func _walk_rui_depot(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	var payment := RuiDepot.DELIVERY_RECEIPT
	var start_money: int = game.money
	if not await driver.travel("town") or not await driver.cross_portal(_portal_named(world, "enter_" + NiloShop.AREA)):
		return false
	if not await driver.walk_to(NiloShop.FREIGHT_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "ainda no depósito de Rui")
			and not _has_rui_delivery_button(scene) and not game.reward_receipts.has(payment)
			and game.money == start_money, "Visitar o recebimento antes da coleta não aceita nem paga frete."):
		return false
	if not await driver.activate_button("Fechar") or not await driver.cross_portal(_portal_named(world, "exit_" + NiloShop.AREA)):
		return false
	if not await driver.travel("stone") or not await driver.walk_to(Vector2(1146, 739)):
		return false
	var sample_id := "stone:%d:sample_copper" % game.day
	if not _check(world.resources.any(func(resource: Dictionary) -> bool:
		return (resource.id == sample_id and resource.tile_origin == Vector2i(29, 18)
			and resource.tile_size == Vector2i(2, 2))), "O pátio preserva a reserva de cobre da pedreira."):
		return false
	var entrance := _portal_named(world, "enter_" + RuiDepot.AREA)
	var sill := RuiDepot.SILL
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and not world.walkable(sill + Vector2(45, -6)) and world.walkable(sill + Vector2(45, -56)),
			"O depósito deixa a soleira e o espaço atrás transitáveis e mantém a base sólida."):
		return false
	game.minutes = 518.0
	if not await _capture("01_patio") or not await driver.cross_portal(entrance):
		return false
	if not _check(world.region == RuiDepot.AREA and scene.npc_states.rui.area == RuiDepot.AREA
			and not world.walkable(RuiDepot.PALLET_FOOT - Vector2(0, 11))
			and not world.walkable(RuiDepot.DESK_FOOT - Vector2(0, 10)), "Bancada e estrado têm contato de piso e Rui atende dentro de manhã."):
		return false
	if not await driver.walk_to(RuiDepot.DESK_FOOT - Vector2(0, 53)) or not await driver.walk_to(RuiDepot.BOARD_APPROACH):
		return false
	if not await _capture("02_bancada") or not await _observe_resident_work(driver, "rui", RuiDepot.DISPATCH_STATION):
		return false
	if not await _speak_to_resident(driver, "rui") or not await _observe_village_portrait(
			driver, "rui", "freight", "deposito", "Abrir o livro de fretes"):
		return false
	if not await driver.activate_button("Abrir o livro de fretes"):
		return false
	if not _check(_panel_contains(scene, "faixa azul") and not game.flag(RuiDepot.PICKED_UP),
			"O livro aponta o destino e deixa a escolha nas mãos do jogador."):
		return false
	if not await driver.activate_button("Fechar o livro") or not await driver.walk_to(RuiDepot.PALLET_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Aceitar o frete e levar a caixa"):
		return false
	if not _check(game.flag(RuiDepot.PICKED_UP) and not game.reward_receipts.has(payment), "Aceitar reserva uma caixa de Nilo em trânsito."):
		return false
	if not await driver.activate_button("Fechar") or not await _check_rui_journal(driver, "Em andamento"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Depósito de Rui") and _panel_contains(scene, "na estrada sul"),
			"O mapa situa o depósito na estrada de Pedra Clara.") or not await _resume_from_map(driver):
		return false
	if not await driver.walk_to(RuiDepot.BOARD_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Você está levando uma caixa de sementes") and game.flag(RuiDepot.PICKED_UP),
			"Salvar e continuar mantém a caixa em trânsito.") or not await _capture("03_carga_em_transito"):
		return false
	if not await driver.activate_button("Fechar o livro") or not await driver.walk_to(Vector2(580, 445)):
		return false
	if not await driver.walk_to(Vector2(391, 451)) \
			or not await _review_resident_family(driver, "rui", Vector2(548, 450)):
		return false
	if not await driver.walk_to(Vector2(580, 445)):
		return false
	var exit := _portal_named(world, "exit_" + RuiDepot.AREA)
	game.minutes = 598.0
	if not await _observe_resident_crossing(driver, "rui", exit) or not await driver.cross_portal(exit):
		return false
	if not await driver.walk_to(Vector2(911, 857)):
		return false
	await driver.advance(9.0)
	if not _check(scene.npc_states.rui.pos.distance_to(RuiDepot.ROAD_POST) < 1.0,
			"Rui chega à estrada a pé.") or not await _capture("04_estrada"):
		return false
	game.minutes = 718.0
	if not await driver.travel("town") or not await driver.cross_portal(_portal_named(world, "enter_" + NiloShop.AREA)):
		return false
	if not _check(scene.npc_states.nilo.area == "town", "O recebimento funciona enquanto Nilo está na pausa na praça."):
		return false
	if not await driver.walk_to(NiloShop.FREIGHT_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Entregar a caixa de sementes"):
		return false
	if not _check(not game.flag(RuiDepot.PICKED_UP) and game.reward_receipts.has(payment)
			and game.money == start_money + RuiDepot.FARE and game.quest_index == chapter
			and _panel_contains(scene, "caixa de sementes de Rui está registrada")
			and not _has_rui_delivery_button(scene), "A loja recebe e paga a caixa só uma vez."):
		return false
	if not await _capture("05_entrega") or not await driver.activate_button("Fechar") or not await _check_rui_journal(driver, "Concluído"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not await driver.walk_to(NiloShop.FREIGHT_APPROACH):
		return false
	driver.step()
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "caixa de sementes de Rui está registrada")
			and not _has_rui_delivery_button(scene)
			and game.money == start_money + RuiDepot.FARE and game.reward_receipts.has(payment),
			"Após recarregar, o mesmo frete continua concluído e não oferece outra recompensa."):
		return false
	if not await driver.activate_button("Fechar") or not await driver.cross_portal(_portal_named(world, "exit_" + NiloShop.AREA)):
		return false
	if not await driver.travel("stone") or not await driver.walk_to(Vector2(893, 762)):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 598.0
	if not _check(game.is_raining(), "A chuva do calendário muda o destino de Rui.") or not await _observe_resident_crossing(driver, "rui", entrance):
		return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(565, 446)):
		return false
	await driver.advance(5.0)
	if not _check(scene.npc_states.rui.pos.distance_to(RuiDepot.DISPATCH_STATION) < 1.0
			and scene.resident_work.frames.rui >= 0, "Rui retoma as etiquetas durante a chuva."):
		return false
	if not await _capture("06_deposito_na_chuva") or not await _speak_to_resident(driver, "rui"):
		return false
	return _check(_panel_contains(scene, "Nilo deu baixa") and not game.flag(RuiDepot.PICKED_UP),
		"Rui comenta a entrega já paga.") and await driver.activate_button("Até logo")

func _has_rui_delivery_button(scene: Node) -> bool:
	for button: Button in scene.ui.panel.find_children("*", "Button", true, false):
		if button.text == "Entregar a caixa de sementes" and not button.disabled and button.is_visible_in_tree():
			return true
	return false

func _check_rui_journal(driver: Driver, status: String) -> bool:
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Meus pedidos"):
		return false
	if not _check(_panel_contains(driver.main, status + " · Frete de Rui"), "O diário registra o frete como " + status + "."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	return true

func _walk_quarry_boarding_house(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	if not await driver.travel("stone") or not await driver.walk_to(Vector2(572, 989)):
		return false
	var entrance := _portal_named(world, "enter_" + BoardingHouse.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and not world.walkable(BoardingHouse.SILL + Vector2(55, -7))
			and world.walkable(BoardingHouse.SILL + Vector2(55, -54)),
			"A fachada preserva o batente, o apoio sólido e a passagem atrás."):
		return false
	if not await _capture("01_pensao") or not await driver.cross_portal(entrance):
		return false
	var exit := _portal_named(world, "exit_" + BoardingHouse.AREA)
	if not _check(world.region == BoardingHouse.AREA and not world.walkable(BoardingHouse.TABLE_FOOT - Vector2(0, 12))
			and world.walkable(BoardingHouse.TABLE_FOOT - Vector2(0, 51))
			and not world.walkable(BoardingHouse.GUEST_BED - Vector2(0, 40))
			and world.walkable(BoardingHouse.GUEST_APPROACH), "A pensão tem mesa, camas e corredores com bases próprias."):
		return false
	if not await driver.walk_to(Vector2(678, 503)):
		return false
	if "--card-table" in OS.get_cmdline_user_args():
		game.minutes = 963.0
		await driver.advance(36.0)
		for id: String in BoardingHouse.CARD_SEATS:
			var state: Dictionary = scene.npc_states[id]
			if not _check(state.area == BoardingHouse.AREA and state.pos.distance_to(BoardingHouse.CARD_SEATS[id]) < 0.1
					and not state.moving and state.facing.y < 0.0,
					"%s caminha da sua estação até a mesa e se vira para o jogo." % id):
				return false
		if not await driver.walk_to(Vector2(548, 498)) or not await _capture("02_cartas_na_pensao"):
			return false
		if "--card-dialogue" in OS.get_cmdline_user_args():
			if not await _speak_to_resident(driver, "rui") or not _check(_panel_contains(scene, "Sobrou uma carta"),
					"Rui comenta a rodada em andamento."):
				return false
			if not await _capture("02_rui_na_mesa") or not await driver.activate_button("Até logo"):
				return false
			if not await _speak_to_resident(driver, "otavio") or not _check(_panel_contains(scene, "virada junto à caneca"),
					"Otávio responde do seu ponto de vista sobre a partida."):
				return false
			if not await driver.activate_button("Pedidos deste morador") or not await driver.activate_button("Aceitar · Corrimão primeiro"):
				return false
			if not await driver.activate_button("Voltar") or not _check(_panel_contains(scene, "A parte baixa do trilho"),
					"Otávio menciona o pedido depois de ser aceito voluntariamente."):
				return false
			if not await _capture("02_otavio_e_corrimao") or not await driver.activate_button("Até logo"):
				return false
			# Provide the gathered wood here to isolate delivery at the table.
			game.inventory["wood"] = 12
			var coins: int = game.money
			if not await _speak_to_resident(driver, "otavio") or not _check(_panel_contains(scene, "A partida espera"),
					"Otávio reconhece que a madeira está pronta para entrega."):
				return false
			if not await driver.activate_button("Pedidos deste morador") or not await driver.activate_button("Entregar a Otávio"):
				return false
			if not _check(game.count("wood") == 0 and game.money == coins + 160 and game.reward_receipts.has("side:s04"),
					"A entrega na pensão recolhe a madeira e paga pelo corrimão uma vez."):
				return false
			if not await driver.activate_button("Voltar") or not _check(_panel_contains(scene, "O corrimão já está firme"),
					"Otávio comenta o corrimão concluído."):
				return false
			if not await driver.activate_button("Até logo"):
				return false
	game.minutes = 1060.0
	await driver.advance(22.0)
	if not _check(scene.npc_states.rui.area == RuiDepot.AREA and scene.npc_states.otavio.area == OtavioStation.AREA,
			"O fim do turno começa nos dois locais de trabalho."):
		return false
	var geometry: Dictionary = scene._village_routines.geometry
	var rui_exit := _portal_named(geometry[RuiDepot.AREA], "exit_" + RuiDepot.AREA)
	var rui_entrance := _portal_named(geometry["stone"], "enter_" + RuiDepot.AREA)
	var otavio_exit := _portal_named(geometry[OtavioStation.AREA], "exit_" + OtavioStation.AREA)
	game.minutes = 1125.0
	var evening := {"rui": [rui_exit, entrance], "otavio": [otavio_exit, entrance]}
	if not await _observe_resident_routes(driver, evening):
		return false
	await driver.advance(9.0)
	if not _check(scene.npc_states.rui.pos.distance_to(BoardingHouse.RUI_QUARTERS) < 1.0
			and scene.npc_states.otavio.pos.distance_to(BoardingHouse.OTAVIO_QUARTERS) < 1.0,
			"Cada morador chega ao lado de sua cama. Rui em %s e Otávio em %s." % [
				scene.npc_states.rui.pos, scene.npc_states.otavio.pos]):
		return false
	if not await driver.walk_to(Vector2(512, 475)) or not await _capture("02_fim_do_turno"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Pensão dos Trabalhadores")
			and _panel_contains(scene, "pensão fica a oeste dessa estrada"), "O mapa registra a pensão.") or not await _resume_from_map(driver):
		return false
	if not await driver.walk_to(BoardingHouse.GUEST_APPROACH):
		return false
	if not _check(scene.npc_states.rui.area == BoardingHouse.AREA and scene.npc_states.otavio.area == BoardingHouse.AREA,
			"Continuar retoma os dois moradores no mesmo interior."):
		return false
	var previous_day: int = game.day
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Uma noite de descanso"), "A cama abre o descanso do calendário."):
		return false
	if not await driver.activate_button("Ainda não") or not _check(game.day == previous_day, "Cancelar mantém o mesmo dia."):
		return false
	game.hp = game.max_hp() - 17
	game.energy = game.max_energy() - 23
	await driver.tap_key(KEY_E)
	if not await _capture("03_cama_de_hospedes") or not await driver.activate_button("Descansar até amanhã"):
		return false
	if not _check(game.day == previous_day + 1 and game.hp == game.max_hp() and game.energy == game.max_energy()
			and world.region == BoardingHouse.AREA and game.quest_index == chapter,
			"Descansar começa o dia seguinte na pensão e recupera vida e energia."):
		return false
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
	if not _check(saved is Dictionary and int(saved.day) == game.day and saved.region == BoardingHouse.AREA,
			"A cama salva o dia e a localização antes de qualquer salvamento manual."):
		return false
	if not await driver.walk_to(Vector2(678, 503)):
		return false
	var opening := {"rui": [exit, rui_entrance], "otavio": [exit]}
	if not await _observe_resident_routes(driver, opening):
		return false
	if not await _capture("04_amanhecer"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not await driver.cross_portal(exit):
		return false
	return _check(world.region == "stone" and game.day == previous_day + 1 and scene.hero.distance_to(exit.arrival) < 5.0,
		"Continuar mantém o dia e a porta devolve à fachada correta.") and await _capture("05_saida")

func _observe_resident_routes(driver: Driver, routes: Dictionary) -> bool:
	var scene := driver.main
	var visited := {}
	var views := {}
	for id: String in routes:
		visited[id] = 0
		if id in AUTHORED_GAITS:
			views[id] = {}
	for frame: int in range(60 * 48):
		var before := {}
		for id: String in routes:
			before[id] = {"area": scene.npc_states[id].area, "pos": scene.npc_states[id].pos}
		driver.step()
		var pending := false
		for id: String in routes:
			var index: int = visited[id]
			var state: Dictionary = scene.npc_states[id]
			if index >= routes[id].size():
				continue
			var step_limit := _resident_step_limit(driver, before[id].area)
			if state.area == before[id].area:
				pending = true
				if views.has(id) and scene.world.region == state.area and not _observe_catalog_motion(scene, id, state, views[id]):
					return false
				if not _check(state.pos.distance_to(before[id].pos) <= step_limit, "A rotina de " + id + " respeita a distância simulada."):
					return false
				continue
			var door: Dictionary = routes[id][index]
			if not _check(state.area == door.target and (door.trigger as Rect2).grow(step_limit).has_point(before[id].pos)
					and state.pos.distance_to(door.arrival) < 0.1, "A travessia de " + id + " usa a soleira e a chegada pareada."):
				return false
			visited[id] = index + 1
			pending = pending or visited[id] < routes[id].size()
		if not pending:
			for id: String in views:
				if not views[id].is_empty():
					print("Marcha | %s na rotina | vistas %s" % [id, views[id].keys()])
			return true
		if frame % 120 == 0:
			await process_frame
	var details := PackedStringArray()
	for id: String in routes:
		var state: Dictionary = scene.npc_states[id]
		details.append("%s em %s %s, %d travessias" % [id, state.area, state.pos, visited[id]])
	return _check(false, "Travessias ainda pendentes. " + ". ".join(details))

func _walk_verdelume_rest(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("grove") or not await driver.walk_to(FloraShop.SILL + Vector2(54, 74)):
		return false
	var nursery := _portal_named(world, "enter_" + FloraShop.AREA)
	game.minutes = 560.0
	if scene.npc_states.flora.area == "grove" and not await _observe_resident_crossing(driver, "flora", nursery):
		return false
	if not await driver.cross_portal(nursery) or not await driver.walk_to(Vector2(540, 445)):
		return false
	await driver.advance(6.0)
	var flora_threshold := FloraShop.HOME_DOOR.get_center()
	if not _check(scene.npc_states.flora.pos.distance_to(FloraShop.POTTING_STATION) < 1.0
			and world.walkable(flora_threshold) and not world.walkable(Vector2(flora_threshold.x, 390))
			and world.walkable(FloraShop.HOME_CHEST - Vector2(0, 34))
			and not world.walkable(FloraShop.HOME_CHEST - Vector2(0, 9))
			and not world.walkable(FloraShop.HOME_BED - Vector2(0, 24))
			and world.interior_renderer.texture(FloraShop.HOME_CHEST_ID) != null,
			"A bancada de Flora e o novo quarto preservam batente, paredes e passagem por trás do móvel."):
		return false
	game.minutes = FloraShop.BEDTIME
	if not await _observe_internal_resident_walk(driver, "flora", FloraShop.HOME_DOOR, FloraShop.HOME_STATION):
		return false
	if not await driver.walk_to(Vector2(239, 452)) or not await _capture("01_quarto_de_flora"):
		return false
	var saved_position: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == FloraShop.AREA and scene.hero.distance_to(saved_position) < 1.0
			and scene.npc_states.flora.pos.distance_to(FloraShop.HOME_STATION) < 1.0,
			"Continuar restaura Flora e o jogador no quarto."):
		return false
	if not await driver.walk_to(Vector2(540, 445)):
		return false
	game.sleep_day()
	game.minutes = 560.0
	if not await _observe_internal_resident_walk(driver, "flora", FloraShop.HOME_DOOR, FloraShop.POTTING_STATION):
		return false
	if not await _speak_to_resident(driver, "flora") or not await driver.activate_button("Ver mercadorias e serviços"):
		return false
	var money: int = game.money
	if not await driver.activate_button("1 × Semente de cenoura — 18 ouros") or not await driver.activate_button("Até logo"):
		return false
	if not _check(game.money == money - 18 and game.count("seed_carrot") == 1,
			"A loja funciona no viveiro após Flora voltar do quarto.") or not await _capture("02_flora_no_viveiro"):
		return false
	if not await driver.cross_portal(_portal_named(world, "exit_" + FloraShop.AREA)):
		return false

	var apiary := _portal_named(world, "enter_" + Apiary.AREA)
	if not await driver.cross_portal(apiary) or not await driver.walk_to(Vector2(523, 483)):
		return false
	var caio_threshold := Apiary.HOME_DOOR.get_center()
	if not _check(scene.npc_states.caio.pos.distance_to(Apiary.CAIO_STATION) < 1.0
			and world.walkable(caio_threshold) and not world.walkable(Vector2(caio_threshold.x, 401))
			and world.walkable(Apiary.HOME_CHEST - Vector2(0, 32))
			and not world.walkable(Apiary.HOME_CHEST - Vector2(0, 10))
			and not world.walkable(Apiary.HOME_BED - Vector2(0, 23))
			and world.interior_renderer.texture(Apiary.HOME_CHEST_ID) != null,
			"O quarto de Caio abre pelo batente a leste, com bases sólidas e corredor livre."):
		return false
	game.minutes = Apiary.BEDTIME
	if not await _observe_internal_resident_walk(driver, "caio", Apiary.HOME_DOOR, Apiary.HOME_STATION):
		return false
	if not await driver.walk_to(Vector2(889, 464)) or not await _capture("03_quarto_de_caio"):
		return false
	saved_position = scene.hero
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == Apiary.AREA and scene.hero.distance_to(saved_position) < 1.0
			and scene.npc_states.caio.pos.distance_to(Apiary.HOME_STATION) < 1.0 and game.count("seed_carrot") == 1,
			"Continuar restaura o quarto de Caio e a compra no viveiro."):
		return false
	if not await driver.walk_to(Vector2(534, 480)):
		return false
	game.sleep_day()
	if not await _observe_internal_resident_walk(driver, "caio", Apiary.HOME_DOOR, Apiary.CAIO_STATION):
		return false
	if not await driver.walk_to(Apiary.LESSON_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Brejo Manso"), "O caderno da aula continua acessível depois do retorno."):
		return false
	if not await _capture("04_caderno_de_caio") or not await driver.activate_button("Fechar o caderno"):
		return false
	return await driver.cross_portal(_portal_named(world, "exit_" + Apiary.AREA))

func _walk_ines_home(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("grove"):
		return false
	var apiary := _portal_named(world, "enter_" + Apiary.AREA)
	var home := _portal_named(world, "enter_" + InesHome.AREA)
	if not _check(not home.is_empty() and world.walkable(home.trigger.get_center())
			and not world.walkable(InesHome.SILL + Vector2(53, -6))
			and world.walkable(InesHome.SILL + Vector2(53, -40))
			and world.walkable(InesHome.PORCH), "A fachada tem zona de contato na base, passagem no fundo e soleira livre."):
		return false
	if not await driver.cross_portal(apiary) or not await driver.walk_to(Apiary.SORT_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Examinar as vagens secas") or not await driver.activate_button("Separar as sementes maduras"):
		return false
	if not _check(game.flag(Apiary.SEED_FLAG), "O registro de sementes começa pela triagem.") or not await driver.activate_button("Fechar a triagem"):
		return false
	if not await driver.walk_to(Vector2(523, 417)):
		return false
	var apiary_exit := _portal_named(world, "exit_" + Apiary.AREA)
	game.minutes = InesHome.PORCH_TIME
	if not await _observe_resident_crossing(driver, "ines", apiary_exit) or not await driver.cross_portal(apiary_exit):
		return false
	if not await driver.walk_to(Vector2(1292, 529)):
		return false
	await driver.advance(12.0)
	if not _check(scene.npc_states.ines.pos.distance_to(InesHome.PORCH) < 1.0,
			"Inês chega à varanda pela trilha em tempo seco.") or not await _capture("01_varanda_de_ines"):
		return false
	game.minutes = InesHome.BEDTIME
	if not await _observe_resident_crossing(driver, "ines", home) or not await driver.cross_portal(home):
		return false
	var exit := _portal_named(world, "exit_" + InesHome.AREA)
	if not await driver.walk_to(Vector2(587, 449)):
		return false
	await driver.advance(4.0)
	if not _check(scene.npc_states.ines.pos.distance_to(InesHome.REST) < 1.0
			and world.walkable(InesHome.CHEST_FOOT - Vector2(0, 35))
			and not world.walkable(InesHome.CHEST_FOOT - Vector2(0, 10))
			and not world.walkable(InesHome.BED_FOOT - Vector2(0, 26))
			and world.interior_renderer.texture(InesHome.CHEST_ID) != null,
			"Inês chega à cama e o baú tem contato somente na base.") or not await _capture("02_bau_e_descanso"):
		return false
	var saved_position: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Casa de Inês")
			and _panel_contains(scene, "a leste do apiário"), "O mapa indica a casa e a trilha de retorno."):
		return false
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == InesHome.AREA and scene.hero.distance_to(saved_position) < 1.0
			and scene.npc_states.ines.pos.distance_to(InesHome.REST) < 1.0 and game.flag(Apiary.SEED_FLAG),
			"Continuar mantém a casa, as posições e o registro da triagem."):
		return false
	game.sleep_day()
	if not await _observe_resident_routes(driver, {"ines": [exit, apiary]}):
		return false
	if not await driver.cross_portal(exit) or not await driver.cross_portal(apiary) or not await driver.walk_to(Apiary.SORT_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(scene.npc_states.ines.pos.distance_to(Apiary.INES_STATION) < 1.0
			and _panel_contains(scene, "ficaram no pano para a próxima semeadura"), "Inês voltou à triagem e o registro continua acessível."):
		return false
	return await _capture("03_triagem_de_manha") and await driver.activate_button("Fechar a triagem")



func _walk_verdelume_apiary(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	var request := Apiary.REQUEST_ID
	var receipt := "side:" + request
	if not await driver.travel("forest") or not await _speak_to_resident(driver, "lia") or not await driver.activate_button("Pegar a rede"):
		return false
	if not await driver.travel("grove") or not await driver.walk_to(Vector2(935, 578)):
		return false
	var entrance := _portal_named(world, "enter_" + Apiary.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and not world.walkable(Apiary.HIVE_FOOT - Vector2(0, 6))
			and world.walkable(Apiary.HIVE_FOOT - Vector2(0, 53)),
			"O galpão abre pela soleira e as colmeias têm contato no estrado."):
		return false
	if not capture_dir.is_empty():
		await create_timer(4.5).timeout
	if not await _capture("01_apiario") or not await driver.cross_portal(entrance):
		return false
	var exit := _portal_named(world, "exit_" + Apiary.AREA)
	if not _check(not world.walkable(Apiary.SORT_FOOT - Vector2(0, 13))
			and world.walkable(Apiary.SORT_FOOT - Vector2(0, 53))
			and scene.npc_states.caio.area == Apiary.AREA and scene.npc_states.ines.area == Apiary.AREA,
			"As duas estações abrem juntas e a passagem atrás da triagem fica livre."):
		return false
	if not await driver.walk_to(Vector2(520, 431)) or not await _capture("02_estacoes"):
		return false
	if not await _observe_resident_work(driver, Apiary.CAIO, Apiary.CAIO_STATION) \
			or not await _observe_resident_work(driver, Apiary.INES, Apiary.INES_STATION):
		return false
	if not await _speak_to_resident(driver, Apiary.INES):
		return false
	driver.step()
	if not _check(_panel_contains(scene, "sacode a vagem") and not game.flag(Apiary.SEED_FLAG)
			and scene.resident_work.pose(Apiary.INES).is_empty(), "Inês apresenta a triagem sem fazer a escolha pelo jogador."):
		return false
	if not await _observe_village_portrait(driver, Apiary.INES, "sorting", "apiario", "Examinar as bandejas") \
			or not await driver.activate_button("Examinar as bandejas"):
		return false
	if not await driver.activate_button("Examinar as vagens verdes"):
		return false
	if not _check(_panel_contains(scene, "O grão ainda está mole") and not game.flag(Apiary.SEED_FLAG),
			"Examinar o lote verde ensina a aguardar e preserva a escolha."):
		return false
	if not await driver.activate_button("Voltar às bandejas") or not await driver.activate_button("Examinar as vagens secas"):
		return false
	if not await driver.activate_button("Separar as sementes maduras") or not _check(game.flag(Apiary.SEED_FLAG), "A triagem registra o lote maduro."):
		return false
	if not await _capture("03_triagem") or not await driver.activate_button("Fechar a triagem") or not await driver.walk_to(Apiary.LESSON_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Brejo Manso") and not game.flag(Story.request_flag(request)),
			"O caderno indica a margem sem aceitar o pedido."):
		return false
	if not await driver.activate_button("Fechar o caderno") or not await _speak_to_resident(driver, Apiary.CAIO):
		return false
	driver.step()
	if not _check(_panel_contains(scene, "três vaga-lumes") and scene.resident_work.pose(Apiary.CAIO).is_empty(),
			"Caio interrompe o trabalho para oferecer a aula."):
		return false
	if not await _observe_village_portrait(driver, Apiary.CAIO, "comb", "apiario", "Pedidos deste morador"):
		return false
	if not await driver.activate_button("Pedidos deste morador") or not await driver.activate_button("Aceitar · Luz entre os juncos"):
		return false
	if not await driver.activate_button("Voltar") or not _check(_panel_contains(scene, "depois das 18h"),
			"Caio lembra a hora e os locais depois do aceite."):
		return false
	if not await driver.activate_button("Até logo") or not await driver.cross_portal(exit):
		return false
	if not await driver.travel("marsh"):
		return false
	game.minutes = 1096.0
	await driver.tap_key(KEY_7)
	for region: String in ["marsh", "lake"]:
		if not await driver.travel(region):
			return false
		while game.count("firefly") < 3:
			var photo := "04_vaga_lume" if game.count("firefly") == 0 else ""
			if not await _catch_field_bug(driver, "firefly", photo):
				break
		if game.count("firefly") >= 3:
			break
	if not _check(game.count("firefly") == 3 and game.collection.get("firefly", 0) == 3
			and not game.reward_receipts.has(receipt), "Três capturas naturais deixam o pedido pronto para entregar."):
		return false
	game.sleep_day()
	if not await driver.travel("grove") or not await driver.cross_portal(entrance) or not await _speak_to_resident(driver, "caio"):
		return false
	if not _check(_panel_contains(scene, "Encontrou os três") and game.count("firefly") == 3,
			"Caio reconhece a coleta e aguarda a entrega."):
		return false
	var before: int = game.money
	if not await driver.activate_button("Pedidos deste morador") or not await driver.activate_button("Entregar a Caio"):
		return false
	if not _check(game.count("firefly") == 0 and game.money == before + 200 and game.reward_receipts.has(receipt)
			and game.collection.get("firefly", 0) == 3 and _panel_contains(scene, "Concluído · Luz entre os juncos"),
			"A aula recebe os três exemplares e paga 200 ouros uma vez, preservando a coleção."):
		return false
	if not await _capture("05_entrega") or not await driver.activate_button("Voltar"):
		return false
	if not _check(_panel_contains(scene, "Anotei o ritmo"), "A conversa mostra o resultado após a entrega."):
		return false
	if not await driver.activate_button("Até logo"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Apiário de Verdelume")
			and _panel_contains(scene, "apiário fica ao norte da trilha central"), "O mapa situa o galpão.") or not await _resume_from_map(driver):
		return false
	if not await driver.walk_to(Apiary.LESSON_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Anotei os intervalos de brilho") and game.flag(Apiary.SEED_FLAG)
			and game.reward_receipts.has(receipt) and game.quest_index == chapter, "A triagem e o caderno da aula sobrevivem à recarga."):
		return false
	if not await driver.activate_button("Fechar o caderno") or not await driver.walk_to(Vector2(675, 461)):
		return false
	game.minutes = 600.0
	await driver.advance(17.0)
	if not _check(scene.npc_states.caio.pos.distance_to(Apiary.CAIO_STATION) < 1.0
			and scene.npc_states.ines.pos.distance_to(Apiary.INES_STATION) < 1.0,
			"Caio e Inês retomam a rotina do apiário depois do descanso."):
		return false
	if not await _speak_to_resident(driver, Apiary.INES) or not _check(_panel_contains(scene, "Guardei as sementes"),
			"A fala de Inês reconhece a triagem após recarregar."):
		return false
	if not await driver.activate_button("Até logo") or not await driver.walk_to(Vector2(675, 461)):
		return false
	if not await _review_resident_family(driver, Apiary.CAIO, Vector2(510, 465)) \
			or not await _review_resident_family(driver, Apiary.INES, Vector2(510, 465)):
		return false
	game.minutes = 706.0
	if not await _observe_resident_routes(driver, {"caio": [exit], "ines": [exit]}) or not await driver.cross_portal(exit):
		return false
	if not await driver.walk_to(Vector2(972, 642)):
		return false
	await driver.advance(10.0)
	if not _check(scene.npc_states.caio.pos.distance_to(Apiary.CAIO_OUTSIDE) < 1.0
			and scene.npc_states.ines.pos.distance_to(Apiary.INES_OUTSIDE) < 1.0,
			"Caio e Inês alcançam as colmeias e a clareira em tempo seco."):
		return false
	for _night: int in range(game.day, 4):
		game.sleep_day()
	game.minutes = 706.0
	if not _check(game.is_raining(), "O quarto dia traz chuva.") or not await _observe_resident_routes(driver, {"caio": [entrance], "ines": [entrance]}):
		return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(516, 450)):
		return false
	await driver.advance(5.0)
	if not _check(scene.npc_states.caio.pos.distance_to(Apiary.CAIO_STATION) < 1.0
		and scene.npc_states.ines.pos.distance_to(Apiary.INES_STATION) < 1.0,
		"Os dois voltam pelo batente e alcançam suas bancadas na chuva."):
		return false
	return await _observe_resident_work(driver, Apiary.CAIO, Apiary.CAIO_STATION) \
		and await _observe_resident_work(driver, Apiary.INES, Apiary.INES_STATION) and await _capture("06_regresso_na_chuva")

func _walk_community_school(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	var well: Vector2 = School.MARKS.teo_well_mark.pos
	if not await driver.travel("town") or not await driver.walk_to(well):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "O caderno da Escola Comunitária") and not game.flag(School.STARTED)
			and not game.flag(School.mark_flag("teo_well_mark")), "Uma marca descoberta por acaso só indica o caderno."):
		return false
	if not await driver.activate_button("Voltar à praça") or not await driver.walk_to(Vector2(1040, 462)):
		return false
	var entrance := _portal_named(world, "enter_" + School.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and not world.walkable(School.SILL + Vector2(48, -8)) and world.walkable(School.SILL + Vector2(48, -52)),
			"A soleira e o corredor atrás da escola ficam livres."):
		return false
	if not await _capture("01_escola") or not await driver.cross_portal(entrance):
		return false
	var exit := _portal_named(world, "exit_" + School.AREA)
	var behind := School.TABLE_FOOT - Vector2(0, 51)
	if not _check(world.region == School.AREA and scene.npc_states.teo.area == School.AREA
			and world.walkable(behind) and not world.walkable(School.TABLE_FOOT - Vector2(0, 12)),
			"Téo trabalha na escola, e a mesa permite passagem atrás dos apoios."):
		return false
	if not await driver.walk_to(behind) or not await driver.walk_to(Vector2(535, 433)) or not await _capture("02_sala"):
		return false
	if not await _observe_resident_work(driver, School.OWNER, School.DRAWING_STATION):
		return false
	if not await _speak_to_resident(driver, School.OWNER):
		return false
	driver.step()
	if not _check(_panel_contains(scene, "círculo do poço") and scene.resident_work.pose(School.OWNER).is_empty()
			and not game.flag(School.STARTED), "Téo apresenta os desenhos e espera a decisão de aceitar."):
		return false
	if not await _observe_village_portrait(driver, School.OWNER, "observation", "escola", "Abrir o caderno da praça") \
			or not await driver.activate_button("Abrir o caderno da praça"):
		return false
	if not _check(_panel_contains(scene, "Uma tarefa de observação deixada por Téo") and not game.flag(School.STARTED),
			"A escola oferece uma atividade que o jogador aceita por escolha."):
		return false
	if not await driver.activate_button("Aceitar a observação da praça") or not await driver.activate_button("Fechar o caderno"):
		return false
	if not await _read_requests_journal(driver, "Em andamento · Observação da praça"):
		return false
	if not await driver.cross_portal(exit):
		return false
	var labels := {"teo_well_mark": "O aro do balde", "teo_chalk_mark": "As setas de giz"}
	for id: String in School.MARKS:
		if not await driver.walk_to(School.MARKS[id].pos):
			return false
		await driver.tap_key(KEY_E)
		if not _check(_panel_contains(scene, labels[id]) and not game.flag(School.mark_flag(id)),
				"Encontrar a marca ainda pede que a observação seja anotada."):
			return false
		if id == "teo_well_mark" and not await _capture("03_marca_do_poco"):
			return false
		if not await driver.activate_button("Anotar a observação") or not await driver.activate_button("Voltar à praça"):
			return false
		if not _check(game.flag(School.mark_flag(id)) and not game.flag(School.FINISHED),
				"A nota fica registrada até o retorno à escola."):
			return false
		if id == "teo_well_mark":
			var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
			if not _check(saved is Dictionary and saved.flags.get(School.mark_flag(id), false)
					and not saved.flags.get(School.FINISHED, false), "A primeira observação é salva antes da entrega."):
				return false
			await driver.tap_key(KEY_M)
			if not await _resume_from_map(driver) or not _check(game.flag(School.mark_flag(id))
					and not game.flag(School.FINISHED), "Continuar retoma a atividade a meio caminho."):
				return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(School.JOURNAL_POS):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Deixar as anotações para Téo"):
		return false
	if not _check(game.flag(School.FINISHED) and _panel_contains(scene, "O desenho ganhou a alça")
			and game.quest_index == chapter, "A entrega completa o desenho e preserva o capítulo."):
		return false
	if not await _capture("04_caderno_completo") or not await driver.activate_button("Fechar o caderno"):
		return false
	if not await _read_requests_journal(driver, "Concluído · Observação da praça"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Escola Comunitária")
			and _panel_contains(scene, "entre a casa de Célia e a loja de Nilo"), "O mapa situa a escola.") or not await _resume_from_map(driver):
		return false
	if not await driver.walk_to(School.JOURNAL_POS):
		return false
	driver.step()
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "As setas de giz") and _panel_contains(scene, "O desenho ganhou a alça")
			and game.flag(School.FINISHED), "A recarga mantém as duas notas e o caderno concluído."):
		return false
	if not await driver.activate_button("Fechar o caderno") or not await driver.walk_to(Vector2(512, 450)):
		return false
	if not _check(world.interior_data.get("notes_recorded", false), "A folha corrigida aparece na parede após recarregar."):
		return false
	if not await _speak_to_resident(driver, School.OWNER) or not _check(_panel_contains(scene, "folha corrigida na parede"),
			"Téo reconhece a entrega quando o jogador volta à escola."):
		return false
	if not await driver.activate_button("Até logo") or not await driver.walk_to(Vector2(512, 450)):
		return false
	if not await _review_resident_family(driver, School.OWNER, Vector2(561, 452)):
		return false
	if not await _capture("07_folha_na_parede") or not await driver.walk_to(Vector2(677, 466)):
		return false
	game.minutes = 703.0
	if not await _observe_resident_crossing(driver, "teo", exit) or not await driver.cross_portal(exit):
		return false
	if not await driver.walk_to(Vector2(1005, 689)):
		return false
	await driver.advance(8.0)
	if not _check(scene.npc_states.teo.pos.distance_to(School.SQUARE_STATION) < 1.0
			and world.region == "town", "Téo observa a praça em tempo seco."):
		return false
	if not await _capture("05_praca"):
		return false
	var home := _portal_named(world, "enter_" + DoraKitchen.AREA)
	var archive := _portal_named(world, "enter_" + AmeliaArchive.AREA)
	game.minutes = 1052.0
	if not await _observe_resident_crossing(driver, "teo", home):
		return false
	var geometry: Dictionary = scene._village_routines.geometry
	var home_exit := _portal_named(geometry[DoraKitchen.AREA], "exit_" + DoraKitchen.AREA)
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 703.0
	if not _check(game.is_raining(), "A chuva do calendário muda o destino de Téo.") or not await _observe_resident_routes(driver, {"teo": [home_exit, archive]}):
		return false
	if not await driver.cross_portal(archive) or not await driver.walk_to(Vector2(555, 454)):
		return false
	await driver.advance(7.0)
	return _check(scene.npc_states.teo.pos.distance_to(School.ARCHIVE_STATION) < 1.0,
		"Téo chega ao arquivo na chuva.") and await _capture("06_arquivo_na_chuva")

func _walk_resident_post_route(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	if not await driver.travel("town"):
		return false
	var entrance := _portal_named(world, "enter_" + PostOffice.AREA)
	for _night: int in range(PostOffice.DELIVERY_DAY - 1):
		game.sleep_day()
	game.minutes = PostOffice.DELIVERY_START - 20.0
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(546, 463)):
		return false
	var baltazar: Dictionary = scene._person(PostOffice.OWNER)
	var state: Dictionary = scene.npc_states.baltazar
	if not _check(state.area == PostOffice.AREA and not game.is_raining(), "Baltazar inicia o sexto dia no correio."):
		return false
	var exit := _portal_named(world, "exit_" + PostOffice.AREA)
	game.minutes = PostOffice.DELIVERY_START
	if not await _observe_resident_crossing(driver, PostOffice.OWNER, exit) or not await driver.cross_portal(exit):
		return false
	var outgoing := _road_named(world, "lake")
	var contact: Vector2 = outgoing.contact
	# Save during the last leg of the road, inside the old navigation margin.
	if not await driver.walk_to(contact - Vector2(54, 16)):
		return false
	for frame: int in 60 * 24:
		if state.area != "town" or state.pos.x >= contact.x - 10.0:
			break
		driver.step()
		if frame % 120 == 0:
			await process_frame
	if not _check(state.area == "town" and state.pos.x >= contact.x - 10.0 and state.pos.x < contact.x
			and scene.npc_presence(baltazar).activity.begins_with("A caminho de Lago Sereno"),
			"Baltazar caminha até o limite e o diretório indica o lago como destino."):
		return false
	if not await _capture("01_ultimo_trecho_da_estrada"):
		return false
	await driver.tap_key(KEY_M)
	var before: Vector2 = state.pos
	if not await _resume_from_map(driver):
		return false
	driver.step()
	state = scene.npc_states.baltazar
	if not _check(state.area == "town" and state.pos.distance_to(before) < 5.0,
			"Continuar restaura os pés no trecho final de estrada."):
		return false
	if not await _observe_resident_road(driver, PostOffice.OWNER, outgoing) or not await driver.travel("lake"):
		return false
	if not await driver.walk_to(PostOffice.DROP_APPROACH + Vector2(-72, 26)):
		return false
	await driver.advance(16.0)
	if not _check(state.area == "lake" and state.pos.distance_to(PostOffice.LAKE_STOP) < 1.0
			and scene.npc_presence(baltazar).activity.begins_with("Conferindo a caixa postal"),
			"Baltazar chega a pé à caixa postal e permanece trabalhando no lago."):
		return false
	if not await _capture("02_baltazar_na_caixa"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	state = scene.npc_states.baltazar
	if not _check(state.area == "lake" and state.pos.distance_to(PostOffice.LAKE_STOP) < 1.0 and game.day == 6,
			"Continuar mantém a jornada e a parada de Baltazar no outro distrito."):
		return false
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Moradores e aniversários") or not await driver.activate_button("Baltazar"):
		return false
	if not _check(
			_panel_contains(scene, "Pedidos e carimbos no livro do correio"), "O diretório indica o atendimento alternativo."):
		return false
	if not await _capture("03_livro_como_alternativa"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if scene.ui.modal:
		await driver.tap_key(KEY_ESCAPE)

	# Leave Baltazar in the other district and start the request at his ledger.
	if not await driver.travel("town") or not await driver.cross_portal(entrance) \
			or not await driver.walk_to(PostOffice.LEDGER_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Levar a carta de Gaspar") or not _check(
			game.flag(PostOffice.ACCEPTED) and state.area == "lake",
			"O livro oferece a carta mesmo enquanto Baltazar trabalha em outro distrito."):
		return false
	if not await driver.activate_button("Fechar o livro"):
		return false

	var homebound := _road_named(scene._village_routines.geometry["lake"], "town")
	game.minutes = PostOffice.DELIVERY_END
	if not await _observe_resident_road(driver, PostOffice.OWNER, homebound) \
			or not await _observe_resident_crossing(driver, PostOffice.OWNER, entrance):
		return false
	await driver.advance(6.0)
	if not _check(state.area == PostOffice.AREA and state.pos.distance_to(PostOffice.POST_STATION) < 1.0,
			"No fim da rota Baltazar retorna pela estrada, pela porta e ao balcão."):
		return false
	for _night: int in range(14):
		game.sleep_day()
	game.minutes = PostOffice.DELIVERY_START
	await driver.advance(1.0)
	return _check(game.day == 20 and game.is_raining() and scene._resident_goal(baltazar, true).area == PostOffice.AREA
			and state.area == PostOffice.AREA, "No mesmo dia da semana chuvoso, Baltazar fica no correio.") \
		and await _capture("04_chuva_no_correio")

func _walk_resident_survey_route(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("forest"):
		return false
	var entrance := _portal_named(world, "enter_" + SolShelter.AREA)
	for _night: int in range(SolShelter.FIELD_VISIT_DAY - 1):
		game.sleep_day()
	game.minutes = SolShelter.FIELD_VISIT_START - 28.0
	if not await driver.cross_portal(entrance):
		return false
	await driver.advance(5.0)
	var state: Dictionary = scene.npc_states.sol
	if not _check(state.area == SolShelter.AREA and not game.is_raining(), "Sol começa o quinto dia no abrigo."):
		return false
	var exit := _portal_named(world, "exit_" + SolShelter.AREA)
	game.minutes = SolShelter.FIELD_VISIT_START
	if not await _observe_resident_crossing(driver, SolShelter.OWNER, exit):
		return false
	if not await driver.walk_to(SolShelter.MAP_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Carta de Sol") and state.area != SolShelter.AREA,
			"A carta de Sol pode ser consultada no abrigo enquanto a cartógrafa está fora."):
		return false
	if not await driver.activate_button("Levar a folha de campo") or not _check(
			game.flag(SolShelter.SURVEY_STARTED), "O pedido da folha de campo pode começar durante a viagem."):
		return false
	if not await driver.activate_button("Fechar a carta"):
		return false
	var geometry: Dictionary = scene._village_routines.geometry
	if not await _observe_resident_road(driver, SolShelter.OWNER, _road_named(geometry.forest, "town")) \
			or not await _observe_resident_road(driver, SolShelter.OWNER, _road_named(geometry.town, "lake")):
		return false
	if not await driver.cross_portal(exit) or not await driver.travel("lake") \
			or not await driver.walk_to(SolShelter.LAKE_SURVEY + Vector2(-28, 20)):
		return false
	await driver.advance(22.0)
	if not _check(state.area == "lake" and state.pos.distance_to(SolShelter.LAKE_SURVEY) < 1.0,
			"Sol chega ao posto de observação depois de atravessar os dois limites."):
		return false
	if not await _capture("01_sol_no_caminho_do_pier"):
		return false
	game.minutes = SolShelter.FIELD_VISIT_END
	return await _observe_resident_road(driver, SolShelter.OWNER, _road_named(world, "town")) \
		and await _observe_resident_road(driver, SolShelter.OWNER, _road_named(geometry.town, "forest")) \
		and await _observe_resident_crossing(driver, SolShelter.OWNER, entrance)

func _road_named(world: Node2D, destination: String) -> Dictionary:
	for road: Dictionary in world.exits:
		if road.target == destination:
			return road
	return {}

func _observe_resident_road(driver: Driver, id: String, road: Dictionary) -> bool:
	var state: Dictionary = driver.main.npc_states[id]
	var from: String = state.area
	var step_limit := _resident_step_limit(driver, from)
	for frame: int in 60 * 70:
		var previous: Vector2 = state.pos
		driver.step()
		if state.area != from:
			var contact: Vector2 = road.contact
			return _check(state.area == road.target and previous.distance_to(contact) <= step_limit
					and state.pos.distance_to(road.arrival) < 0.1, "A estrada usa a fronteira e a chegada pareada.")
		if not _check(previous.distance_to(state.pos) <= step_limit, "O morador se desloca a pé na estrada."):
			return false
		if frame % 120 == 0:
			await process_frame
	return _check(false, "%s não alcançou a estrada para %s: %s" % [id, road.target, str(state.pos)])

func _walk_resident_simulation(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("marsh"):
		return false
	var routines = scene._village_routines
	var area := DaviWorkshop.AREA
	var start := Vector2(455, 451)
	var goal := {"area": area, "target": Vector2(653, 451), "key": "simulation_sample", "label": "Voltando à bancada"}
	var saved := {"day": game.day, "area": area, "x": start.x, "y": start.y}
	var hidden: Dictionary = routines.restore("davi", goal, saved, game.day)
	var visible: Dictionary = routines.restore("davi", goal, saved, game.day)
	var passes := 0
	for _tick: int in range(120):
		var dt: float = routines.elapsed_for_step(hidden, driver.dt, "marsh")
		if dt > 0.0:
			var previous: Vector2 = hidden.pos
			routines.step(hidden, goal, dt, "marsh", Vector2.ZERO)
			passes += 1
			if not _check(previous.distance_to(hidden.pos) <= routines.PACE * dt + 0.06
					and routines.geometry[area].walkable(hidden.pos), "O cálculo fora da região respeita distância e colisão."):
				return false
		routines.step(visible, goal, driver.dt, area, Vector2(610, 494))
	var residue: float = routines.elapsed_for_step(hidden, driver.dt, area)
	routines.step(hidden, goal, residue, area, Vector2(610, 494))
	routines.step(visible, goal, driver.dt, area, Vector2(610, 494))
	if not _check(passes >= 14 and passes <= 16 and hidden.pos.distance_to(visible.pos) < 0.1,
			"A entrada resolve a fração pendente e conserva a distância caminhada."):
		return false
	print("Simulação | %d passos fora da região em 120 quadros | diferença %.3f px ao retornar" % [
		passes, hidden.pos.distance_to(visible.pos),
	])

	var passing: Dictionary = routines.restore("davi", goal, saved, game.day)
	var obstacle := start + Vector2(11, 0)
	routines.step(passing, goal, driver.dt, area, obstacle)
	if not _check(passing.pos == start, "Davi cede uma vez quando o jogador está na frente."):
		return false
	for _tick: int in range(45):
		routines.step(passing, goal, driver.dt, area, obstacle)
	if not _check(passing.pos.x > obstacle.x + 10.0, "Permanecer perto não congela a rota de Davi."):
		return false

	var entrance := _portal_named(world, "enter_" + area)
	game.minutes = 510.0
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(570, 448)):
		return false
	await driver.advance(3.0)
	var existing: Dictionary = scene.npc_states.davi
	if not _check(existing.area == area and existing.pos.distance_to(DaviWorkshop.BENCH_STATION) < 1.0,
			"O percurso real começa na estação de Davi."):
		return false
	game.minutes = 610.0
	await driver.advance(0.25)
	if not _check(existing.moving and not existing.route.is_empty(), "Davi iniciou a inspeção a pé."):
		return false
	var davi_presence: Dictionary = scene.npc_presence(scene._person("davi"))
	if not _check(davi_presence.location == "Oficina de Davi" and davi_presence.activity == "A caminho de Brejo Manso",
			"O diretório indica o local atual e o destino durante a caminhada."):
		return false
	if not await _capture("01_trajeto_antes_da_recarga"):
		return false
	await driver.tap_key(KEY_M)
	var feet_before_reload: Vector2 = scene.npc_states.davi.pos
	if not await _resume_from_map(driver):
		return false
	driver.step()
	var reloaded: Dictionary = scene.npc_states.davi
	if not _check(reloaded.area == area and reloaded.pos.distance_to(feet_before_reload) < 5.0
			and not reloaded.route.is_empty(), "Continuar retoma o trajeto a partir dos pés gravados."):
		return false
	if not await _capture("02_trajeto_retomado"):
		return false
	var exit := _portal_named(world, "exit_" + area)
	var feet_before_exit: Vector2 = reloaded.pos
	var route_before_exit: PackedVector2Array = reloaded.route.duplicate()
	scene.set_region(DaviWorkshop.EXTERIOR, exit.arrival, false)
	if not _check(reloaded.area == area and reloaded.pos == feet_before_exit and reloaded.route == route_before_exit,
			"A travessia do jogador conserva o trajeto já calculado do morador."):
		return false
	if not await _observe_resident_crossing(driver, "davi", exit):
		return false
	if not await driver.walk_to(Vector2(961, 748)):
		return false
	await driver.advance(12.0)
	return _check(scene.npc_states.davi.pos.distance_to(DaviWorkshop.INSPECTION) < 1.0,
		"Davi termina o itinerário real entre a oficina e o Remanso.") and await _capture("03_davi_no_remanso")

func _market_activity() -> String:
	return "Arrumando os pães na feira"

func _enter_common_talk(_driver:Driver,_id:String)->bool:
	return true

func _market_greeting(person: String) -> String:
	return "O pão menor é o de canela" if person=="celia" else "Pode largar a dobradiça aqui"

func _walk_resident_market(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	if not await driver.travel("town") or not await driver.walk_to(Vector2(820, 673)):
		return false
	var bento: Dictionary = scene._person("bento")
	var celia: Dictionary = scene._person("celia")
	game.minutes = 583.0
	if not _check(scene._resident_goal(bento, false).area == "bento_workshop",
			"No dia comum Bento trabalha na ferraria nesse horário."):
		return false
	await driver.advance(14.0)
	if not _check(scene.npc_states.bento.area == "bento_workshop", "Bento chegou pelo batente."):
		return false

	for _night: int in range(6):
		game.sleep_day()
	game.minutes = 569.9
	var fair_goal: Dictionary = scene._resident_goal(celia, false)
	if not _check(game.day == 7 and not game.is_raining() and not fair_goal.key.begins_with("market:"),
			"O calendário chega ao primeiro dia de feira com a janela ainda fechada."):
		return false
	game.minutes = 570.0
	var goal_celia: Dictionary = scene._resident_goal(celia, false)
	var goal_bento: Dictionary = scene._resident_goal(bento, false)
	var exit := _portal_named(scene._village_routines.geometry["bento_workshop"], "exit_bento_workshop")
	if not _check(goal_celia.key == "market:bread" and goal_bento.key == "market:repairs"
			and goal_celia.target.distance_to(goal_bento.target) > 80.0,
			"No início da janela os dois têm estações de feira separadas na praça."):
		return false
	if not await _observe_resident_crossing(driver, "bento", exit):
		return false
	await driver.advance(17.0)
	if not _check(scene.npc_states.celia.pos.distance_to(goal_celia.target) < 1.0
			and scene.npc_states.bento.pos.distance_to(goal_bento.target) < 1.0
			and scene.npc_presence(celia).activity == _market_activity(),
			"Os moradores chegam às estações a pé e a atividade aparece no diretório."):
		return false
	if not await _capture("01_moradores_na_feira"):
		return false
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Moradores e aniversários"):
		return false
	if not _check(_panel_contains(scene, _market_activity()), "O diário mostra a atividade de Célia."):
		return false
	if not await _capture("02_diretorio_no_dia_da_feira"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if scene.ui.modal:
		await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(scene.npc_states.bento.pos.distance_to(goal_bento.target) < 1.0 and game.day == 7,
			"Continuar preserva o dia, a feira e os pés de Bento."):
		return false
	game.minutes = 780.0
	if not _check(not scene._resident_goal(bento, false).key.begins_with("market:"),
			"A agenda comum volta no fim exclusivo da janela."):
		return false
	game.day = 28
	game.minutes = 590.0
	return _check(game.is_raining() and scene._resident_goal(celia, true).area == "celia_house"
			and scene._resident_goal(bento, true).area == "bento_workshop",
		"No dia de feira chuvoso, Célia e Bento usam a rotina coberta.")

func _walk_request_guards(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var content := preload("res://scripts/content.gd")
	var money: int = game.money
	var experience: Dictionary = game.skills.duplicate()
	var inventory: Dictionary = game.inventory.duplicate()
	var checked := 0
	if not _check(scene.world.region == "farm", "A conferência começa longe dos destinatários."):
		return false
	for request: Dictionary in content.SIDE_QUESTS:
		var receipt := "side:" + str(request.id)
		var accepted := Story.request_flag(request.id)
		game.inventory[request.item] = request.amount
		if not _check(Story.request_status(game, request) == "offered",
				"Ter o item de %s não registra aceite." % request.id):
			return false
		# Stage eligibility to invoke the same callback a stale delivery button
		# could hold. The positive hand-ins use a real resident conversation.
		game.set_flag(accepted)
		if not _check(Story.request_status(game, request) == "ready", "O pedido %s ficou apto para entrega." % request.id):
			return false
		scene._deliver_request(request, request.npc, Callable())
		if not _check(not game.reward_receipts.has(receipt) and not game.completed_sides.has(request.id)
				and game.count(request.item) == request.amount,
				"A tentativa distante de %s preserva materiais e recibo." % request.id):
			return false
		game.reward_receipts[receipt] = true
		if not _check(not game.deliver_side(request) and game.count(request.item) == request.amount,
				"Um recibo já registrado de %s impede outro desconto de materiais." % request.id):
			return false
		game.reward_receipts.erase(receipt)
		game.flags.erase(accepted)
		checked += 1
	game.inventory = inventory
	print("AUDIT: %d pedidos revisados quanto a aceite, entrega à distância e recibo repetido." % checked)
	return _check(checked == 12 and game.money == money and game.skills == experience,
			"Os doze pedidos preservaram ouro e experiência quando a entrega foi recusada.")

func _walk_resident_context_audit(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var residents := preload("res://scripts/content.gd")
	var catalogue := preload("res://scripts/social_catalog.gd")
	var dialogue := preload("res://scripts/e3_resident_dialogue.gd")
	game.sleep_day() # Spring day two has no birthday and avoids special greetings.
	game.clovis = true
	game.set_flag(ClovisWorkshop.GATE_FLAG)
	driver.step()
	var topics := {}
	var reactions := {}
	for npc: Dictionary in residents.NPCS:
		var id: String = npc.id
		game.relations[id] = 80
		var state: Dictionary = scene.npc_states[id]
		var original_shift: String = state.routine_key
		var original_moving: bool = state.moving
		# Project three routine states into the conversation UI. Separate
		# in-world walks exercise these screens through normal interaction.
		for shift: String in ["work_morning", "break", "road:town"]:
			state.routine_key = shift
			state.moving = false
			scene._show_resident_topics(npc)
			var entry := dialogue.everyday(id, shift, false, false)
			var choice: String = entry.topic[0]
			var response: String = entry.topic[1]
			if not _check(_panel_contains(scene, entry.line) and not topics.has(choice) and not reactions.has(response),
					"%s oferece fala, assunto e resposta próprios no contexto %s." % [id, shift]):
				return false
			if not await driver.activate_button(choice) or not _check(
					_panel_contains(scene, response), "%s chega à resposta por um comando real." % id):
				return false
			if not await driver.activate_button("Voltar à conversa") or not _check(
					_panel_contains(scene, entry.line), "Voltar preserva o assunto de %s." % id):
				return false
			if not _dialogue_buttons_fit(scene):
				return false
			topics[choice] = true
			reactions[response] = true
		state.routine_key = original_shift
		state.moving = original_moving
		scene._show_resident_topics(npc)
		for event: Dictionary in catalogue.events(id):
			if not await driver.activate_button("Ouvir · " + str(event.title)):
				return false
			for line: String in event.lines:
				if not _check(_panel_contains(scene, line), "O relato %s mostra cada fala em ordem." % event.id):
					return false
				if not await driver.activate_button("Continuar"):
					return false
			var choice_index: int = 0 if event.friendship == 40 else 1
			var branch: Dictionary = event.choices[choice_index]
			if not await driver.activate_button(branch.label) or not _check(
					game.social_events.get(event.id, -1) == choice_index and _panel_contains(scene, branch.response),
					"A escolha de %s abre a resposta e registra a lembrança." % event.id):
				return false
			if not await driver.activate_button("Guardar esta lembrança"):
				return false
		if not _check(game.relations[id] == 80, "Consultar assuntos e lembranças não concede amizade extra a %s." % id):
			return false
	print("AUDIT: %d assuntos, %d respostas, %d lembranças registradas." % [
		topics.size(), reactions.size(), game.social_events.size(),
	])
	return _check(topics.size() == 72 and game.social_events.size() == 48,
			"A prévia cobre os três contextos e as duas lembranças de cada morador.")

func _dialogue_buttons_fit(scene: Node) -> bool:
	var bounds: Rect2 = scene.ui.panel.get_global_rect()
	for button: Button in scene.ui.panel.find_children("*", "Button", true, false):
		if button.is_visible_in_tree() and not _check(bounds.encloses(button.get_global_rect()),
				"O botão «%s» permanece dentro da caixa de conversa." % button.text):
			return false
	return true

func _walk_resident_personal(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	if not await driver.travel("town"):
		return false
	for _night: int in range(7):
		game.sleep_day()
	game.minutes = 515.0
	game.relations.nilo = 0
	game.inventory.turnip = 2
	await driver.advance(25.0)
	if not await driver.cross_portal(_portal_named(scene.world, "enter_" + NiloShop.AREA)) \
			or not await _speak_to_resident(driver, "nilo"):
		return false
	if not await driver.activate_button("Outros assuntos") or not _check(
			game.birthday("nilo") and _panel_contains(scene, "Eu anotei no calendário do caixa")
			and not _has_enabled_dialogue_button(scene.ui.panel, "Pedidos deste morador"),
			"O aniversário abre uma fala de Nilo e ações disponíveis para ele."):
		return false
	if not await _capture("01_aniversario_no_balcao"):
		return false
	if not await driver.activate_button("Ver mercadorias e serviços") or not await driver.activate_button("Voltar à conversa"):
		return false
	if not _check(_panel_contains(scene, "Eu anotei no calendário do caixa"), "A loja devolve ao assunto aberto."):
		return false
	var friendship: int = game.relations.nilo
	if not await driver.activate_button("Dar presente de aniversário") or not await driver.activate_button("Nabo ×"):
		return false
	if not _check(_panel_contains(scene, "O carinho vale em dobro"),
			"A prévia do presente mostra o bônus de aniversário."):
		return false
	if not await driver.activate_button("Entregar Nabo"):
		return false
	if not _check(game.count("turnip") == 1 and game.relations.nilo == friendship + 36
			and _panel_contains(scene, "Eu ia perguntar o preço"),
			"Nilo recebe um nabo, soma a amizade de aniversário e reage em sua própria voz."):
		return false
	if not await _capture("02_reacao_de_nilo") or not await driver.activate_button("Continuar a conversa"):
		return false
	if not _check(not _has_enabled_dialogue_button(scene.ui.panel, "Dar presente de aniversário")
			and _has_enabled_dialogue_button(scene.ui.panel, "Ouvir · A coluna sem preço"),
			"A reação retorna ao assunto com o presente diário gasto e a primeira lembrança liberada."):
		return false
	if not await driver.activate_button("Ouvir · A coluna sem preço"):
		return false
	for _beat: int in range(3):
		if not await driver.activate_button("Continuar"):
			return false
	if not await _capture("03_escolha_na_lembranca") or not await driver.activate_button("Você gosta de cultivar esse nabo?"):
		return false
	if not _check(game.social_events.get("nilo_coluna", -1) == 1 and _panel_contains(scene, "justificativa comercial"),
			"A escolha da conversa registra o desfecho correspondente."):
		return false
	if not await driver.activate_button("Guardar esta lembrança") or not await driver.activate_button("Gostos e lembranças"):
		return false
	if not await driver.activate_button("Relembrar · A coluna sem preço"):
		return false
	for _beat: int in range(3):
		if not await driver.activate_button("Continuar"):
			return false
	if not _check(_panel_contains(scene, "Você gosta de cultivar esse nabo?") and game.relations.nilo == friendship + 36,
			"Relembrar reproduz a escolha original sem cobrar outro presente nem conceder amizade."):
		return false
	return await _capture("04_releitura_da_escolha") and await driver.activate_button("Voltar às lembranças")

func _walk_resident_dialogue(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	if not await driver.travel("town"):
		return false
	for _night: int in range(6):
		game.sleep_day()
	# The opening is covered separately. This route verifies ordinary visits
	# after hearing the clues and accepting Bento's equipment.
	game.quest_index = 4
	game.set_flag(Story.TOOL_MASK, 31)
	game.set_flag("talk_celia")
	game.set_flag("talk_bento")
	var outings := [
		[572.0, "celia", _market_greeting("celia"), "01_celia_na_feira"],
		[595.0, "bento", _market_greeting("bento"), "02_bento_na_feira"],
		[733.0, "celia", "Esse banco ficou no sol de manhã", "03_celia_na_pausa"],
		[773.0, "bento", "Meu almoço esfriou", "04_bento_na_pausa"],
		[1081.0, "celia", "Sobrou pão do almoço", "05_celia_ao_entardecer"],
		[1121.0, "bento", "Hoje já fiz barulho suficiente", "06_bento_ao_entardecer"],
	]
	for index in outings.size():
		# The Return Fair now runs through lunch on day 7. Inspect regular
		# afternoon and evening dialogue on the next clear, ordinary day.
		if index == 2:
			game.sleep_day()
			game.sleep_day()
		var outing: Array = outings[index]
		game.minutes = outing[0]
		await driver.advance(22.0)
		if not await _speak_to_resident(driver, outing[1]) or not _check(_panel_contains(scene, outing[2]),
				"A conversa de %s reconhece a atividade que está acontecendo." % outing[1]):
			return false
		if not await _capture(outing[3]):
			return false
		if index<2 and not await _enter_common_talk(driver,outing[1]):
			return false
		if not await driver.activate_button("Continuar") or not await driver.activate_button("Responder"):
			return false
		if outing[1] == "bento" and not game.gifted_today.has("bento"):
			if not _check(_has_enabled_dialogue_button(scene.ui.panel, "Ver a ferraria")
					and _has_enabled_dialogue_button(scene.ui.panel, "Oferecer presente"),
					"Comércio e presente continuam acessíveis na mesma conversa."):
				return false
		if not await driver.activate_button("Até logo"):
			return false

	while not game.is_raining():
		game.sleep_day()
	game.minutes = 541.0
	await driver.advance(25.0)
	var visits := [
		["celia", "celia_house", "Acabei de pôr a água no fogo", "Dei baixa nas duas toalhas"],
		["bento", "bento_workshop", "Fechei o respiro por causa da chuva", "Guardei o ferro molhado"],
	]
	for visit: Array in visits:
		var door := _portal_named(scene.world, "enter_" + str(visit[1]))
		if not await driver.cross_portal(door) or not await _speak_to_resident(driver, visit[0]):
			return false
		if not _check(game.is_raining() and (_panel_contains(scene, visit[2]) or _panel_contains(scene, visit[3])),
				"A conversa de %s reconhece o trabalho coberto na chuva." % visit[0]):
			return false
		if not await _capture("07_%s_na_chuva" % visit[0]) or not await driver.activate_button("Encerrar"):
			return false
		if not await driver.cross_portal(_portal_named(scene.world, "exit_" + str(visit[1]))):
			return false
	return true

func _walk_resident_farm(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	driver.step()
	if not _check(scene.world.region == "farm" and scene.npc_states.has("davi"),
			"Nova história começa a simular Davi antes da primeira viagem do jogador."):
		return false
	var davi: Dictionary = scene.npc_states.davi
	var original: Vector2 = davi.pos
	game.minutes = 610.0
	await driver.advance(3.0)
	if not _check(scene.world.region == "farm" and davi.moving and davi.pos.distance_to(original) > 20.0,
			"Davi sai a pé da bancada enquanto o jogador ainda está na fazenda."):
		return false
	await driver.tap_key(KEY_M)
	var before: Vector2 = davi.pos
	var area: String = davi.area
	if not await _resume_from_map(driver):
		return false
	driver.step()
	davi = scene.npc_states.davi
	if not _check(scene.world.region == "farm" and davi.area == area and davi.pos.distance_to(before) < 5.0,
			"Continuar na fazenda retoma a caminhada a partir dos pés gravados de Davi."):
		return false
	await driver.advance(25.0)
	if not _check(scene.world.region == "farm" and davi.area == "marsh"
			and davi.pos.distance_to(DaviWorkshop.INSPECTION) < 0.1,
			"Davi cruza a porta e chega ao Remanso antes da primeira visita ao brejo."):
		return false
	return await driver.travel("marsh") and _check(davi.pos.distance_to(DaviWorkshop.INSPECTION) < 0.1,
			"O jogador encontra Davi onde a rotina chegou antes dele.")

func _walk_iara_rain_meeting(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	if not await driver.travel("lake"):
		return false
	# Isolate the meeting after Célia's harvest and Bento's equipment.
	game.quest_index = 2
	game.set_flag("talk_bento")
	game.set_flag(Story.TOOL_MASK, 31)
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 721.0
	var door := _portal_named(scene.world, "enter_" + IaraShop.AREA)
	if scene.npc_states.iara.area != IaraShop.AREA:
		if not await _observe_resident_crossing(driver, "iara", door):
			return false
	await driver.tap_key(KEY_J)
	if not _check(game.is_raining() and _panel_contains(scene, "Converse com Iara na Banca de Iara."),
			"O Diário indica a banca quando Iara se abriga da chuva."):
		return false
	if not await _capture("01_banca_no_diario"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.cross_portal(door) or not await _speak_to_resident(driver, "iara"):
		return false
	if not await driver.activate_button("Continuar") or not _check(_panel_contains(scene, "Brejo Manso"),
			"Iara conta a pista dos rastros na banca."):
		return false
	if not await driver.activate_button("Responder") or not await driver.activate_button("Pegar a vara de pesca"):
		return false
	await driver.advance(0.25)
	if not _check(game.quest_index == 3 and scene.has_tool_slot(5) and game.flag("talk_iara"),
			"A conversa na banca dá a vara após a escolha e abre a procura por Rony."):
		return false
	if not await _speak_to_resident(driver, "iara"):
		return false
	if not _check(not _has_enabled_dialogue_button(scene.ui.panel, "Dá para pescar na Aurora?"),
			"Iara guarda a pista subterrânea enquanto a mina está fechada."):
		return false
	if not await driver.activate_button("O que anda mordendo a isca?") or not _panel_contains(scene, "pirapitinga"):
		return _check(false, "Na primavera Iara indica a pesca de dia entre as pétalas.")
	if not await driver.activate_button("Até logo"):
		return false
	# Revisit the same rainy shop with Rony's access already earned.
	game.set_flag("talk_rony")
	if not await _speak_to_resident(driver, "iara") or not await driver.activate_button("Dá para pescar na Aurora?"):
		return false
	return _check(_panel_contains(scene, "terceiro piso") and _panel_contains(scene, "mussum"),
			"A pista leva da banca ao piso certo e distingue manhã e noite no poço.")

func _walk_resident_downtime(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	if not await driver.travel("town"):
		return false
	var routines = scene._village_routines
	game.set_flag(ClovisWorkshop.GATE_FLAG)
	game.clovis = true
	var phases := {
		"celia": [542.0, 759.0, 1110.0], "bento": [542.0, 759.0, 1110.0],
		"iara": [580.0, 781.0, 1091.0], "nilo": [543.0, 710.0, 1081.0],
		"dora": [548.0, 740.0, 1090.0], "amelia": [550.0, 740.0, 1080.0],
		"lia": [620.0, 771.0, 1081.0], "teo": [510.0, 789.0, 962.0],
		"otavio": [575.0, 699.0, 964.0], "mara": [578.0, 740.0, 1031.0],
		"rui": [580.0, 789.0, 964.0], "nara": [600.0, 773.0, 1093.0],
		"gaspar": [600.0, 821.0, 1120.0], "sora": [595.0, 699.0, 1050.0],
		"ema": [600.0, 731.0, 880.0], "davi": [531.0, 746.0, 1081.0],
		"rony": [590.0, 699.0, 1091.0], "joana": [547.0, 807.0, 1082.0],
		"flora": [565.0, 710.0, 1056.0], "caio": [581.0, 813.0, 1082.0],
		"sol": [575.0, 801.0, 1131.0], "ines": [572.0, 786.0, 1171.0],
		"baltazar": [592.0, 777.0, 1151.0], "clovis": [700.0, 795.0, 1079.0],
	}
	var content := preload("res://scripts/content.gd")
	var downtime := preload("res://scripts/e3_resident_downtime.gd")
	var count := 0
	for npc: Dictionary in content.NPCS:
		var visited := {}
		var goals: Array[Dictionary] = []
		for minute: float in [390.0] + phases[npc.id]:
			game.minutes = minute
			var goal: Dictionary = scene._resident_goal(npc, false)
			var coordinate := "%s %s" % [goal.area, goal.target]
			if not _check(not visited.has(coordinate) and routines.geometry[goal.area].walkable(goal.target),
					"%s às %.0f tem estação distinta e livre: %s (%s)." % [npc.id, minute, coordinate, goal.key]):
				continue
			visited[coordinate] = true
			goals.append(goal)
			count += 1
		if goals.size() == 4:
			var cycle: Dictionary = routines.restore(npc.id, goals[0], {}, game.day)
			for goal: Dictionary in [goals[1], goals[2], goals[3], goals[0]]:
				if not await _run_downtime_leg(routines, cycle, goal, 65.0):
					break
		for shifts: Dictionary in [downtime.BREAKS, downtime.EVENINGS]:
			if not shifts.has(npc.id):
				continue
			var shift: Array = shifts[npc.id]
			game.minutes = shift[0] - 0.1
			var before: Dictionary = scene._resident_goal(npc, false)
			game.minutes = shift[0]
			var during: Dictionary = scene._resident_goal(npc, false)
			game.minutes = shift[1]
			var after: Dictionary = scene._resident_goal(npc, false)
			if not _check(during.target == shift[3] and during.key != before.key and during.key != after.key,
					"%s muda a atividade nos dois limites do horário." % npc.id):
				continue
			var state: Dictionary = routines.restore(npc.id, before, {}, game.day)
			var limit: float = (shift[1] - shift[0]) / 1.35
			if await _run_downtime_leg(routines, state, during, limit) and await _run_downtime_leg(routines, state, after, 60.0):
				print("AGENDA | %s | %s → %s → %s" % [npc.id, before.key, during.key, after.key])
	print("AUDIT: %d estações de casa, trabalho, pausa e lazer em %d moradores." % [count, phases.size()])
	return _check(count == phases.size() * 4 and failures.is_empty(), "O ciclo seco tem quatro estações distintas para cada morador.")

func _run_downtime_leg(routines: RefCounted, resident: Dictionary, goal: Dictionary, max_seconds: float) -> bool:
	var interval := 0.125
	for tick: int in ceili(max_seconds / interval):
		var previous: Vector2 = resident.pos
		var area: String = resident.area
		routines.step(resident, goal, interval, "farm", Vector2.ZERO)
		if not _check(resident.area != area or previous.distance_to(resident.pos) <= 44.0 * interval + 0.05,
				"O trecho de %s caminha à velocidade de rotina." % resident.id):
			return false
		if resident.area == goal.area and resident.pos.distance_to(goal.target) < 0.1:
			return true
		if tick % 180 == 0:
			await process_frame
	return _check(false, "%s não alcançou %s %s em %.1fs (ficou em %s %s)." % [
		resident.id, goal.area, goal.target, max_seconds, resident.area, resident.pos,
	])

func _walk_interior_audit(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	if not await driver.travel("town"):
		return false
	var routines = scene._village_routines
	var geometry: Dictionary = routines.geometry
	var nav: Dictionary = routines.navigation
	var parents := {"farm_house": "farm", "celia_house": "town", "bento_workshop": "town"}
	var catalog := preload("res://scripts/e3_shop_interiors.gd")
	for profile: GDScript in catalog.PROFILES.values():
		parents[profile.AREA] = profile.EXTERIOR
	routines.configure(scene.world.get_script(), ["farm", "farm_house"])
	if not _check(_portal_named(geometry["marsh"], "enter_marsh_house").is_empty(),
			"A auditoria começa com a Casa das Marés fechada."):
		return false
	# Isolate both physical gates here. Their quest requirements have their own journeys.
	game.pet = true
	game.set_flag(ClovisWorkshop.GATE_FLAG)
	driver.step()
	for room: String in parents:
		if not _audit_interior(room, parents[room], geometry, nav):
			return false
	var content := preload("res://scripts/content.gd")
	var minutes: Array[float] = [390.0, 440.0, 539.9, 540.0, 565.0, 569.9, 570.0, 659.9, 660.0,
		713.0, 839.9, 840.0, 854.9, 855.0, 1088.0, 1173.0, 1260.0]
	var checks := 0
	# Sample the whole calendar cycle and both weather branches, independently
	# of the live four-day rain cycle, including both sides of overlapping shifts.
	for day: int in range(1, 8):
		game.day = day
		for rain: bool in [false, true]:
			for minute: float in minutes:
				game.minutes = minute
				for resident: Dictionary in content.NPCS:
					var goal: Dictionary = scene._resident_goal(resident, rain)
					if not _check(geometry.has(goal.area) and geometry[goal.area].walkable(goal.target)
							and goal.area in game.PREVIEW_RESIDENT_AREAS[resident.id],
							"Destino válido e gravável de %s no dia %d às %.1f, chuva %s: %s %s." % [
								resident.id, day, minute, rain, goal.area, goal.target,
							]):
						return false
					checks += 1
	print("AUDIT: %d interiores nas sete regiões, %d moradores e %d destinos verificados." % [
		parents.size(), content.NPCS.size(), checks,
	])
	return true

func _audit_interior(room: String, parent: String, geometry: Dictionary, nav: Dictionary) -> bool:
	var exterior: Node2D = geometry[parent]
	var interior: Node2D = geometry[room]
	var entrance: Dictionary = {}
	var exit: Dictionary = {}
	for door: Dictionary in exterior.portals:
		if door.target == room:
			entrance = door
			break
	for door: Dictionary in interior.portals:
		if door.target == parent:
			exit = door
			break
	if not _check(not entrance.is_empty() and not exit.is_empty(), "Soleiras pareadas para " + room):
		return false
	var entry_at: Vector2 = entrance.trigger.get_center()
	var exit_at: Vector2 = exit.trigger.get_center()
	if not _check(exterior.walkable(entry_at) and exterior.walkable(exit.arrival)
			and interior.walkable(entrance.arrival) and interior.walkable(exit_at),
			"As soleiras e chegadas deixam área livre em " + room):
		return false
	var exit_approach := Vector2(exit_at.x, (exit.trigger as Rect2).position.y - 5.0)
	var exit_route: PackedVector2Array = nav[room].route(entrance.arrival, exit_approach)
	if not _check(not exit_route.is_empty() and interior.interior_data.spawn.distance_to(entrance.arrival) <= 1.0
			and (entrance.trigger as Rect2).grow_individual(8.0, 0.0, 8.0, 64.0).has_point(exit.arrival)
			and interior.move_actor(exit_approach, exit_at - exit_approach).distance_to(exit_at) < 0.1
			and interior.boundary_transition(exit_at).get("target", "") == parent,
			"A soleira devolve à mesma fachada e o interior tem caminho de saída em " + room):
		return false
	for prop: Dictionary in interior.interior_data.props:
		# The exhibit is drawn from saved collections by the campaign, not read from an atlas.
		if prop.asset != FieldExhibits.MARKER and not _check(interior.interior_renderer.texture(prop.asset) != null,
				"O móvel %s carrega sua textura em %s." % [prop.id, room]):
			return false
		for footprint: Rect2 in prop.footprints:
			if not _check(not interior.walkable(footprint.get_center()),
					"A base de %s está ocupada em %s." % [prop.id, room]):
				return false
	return true



func _walk_sol_guest_room(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("forest") or not await driver.cross_portal(_portal_named(world, "enter_" + SolShelter.AREA)):
		return false
	var threshold := SolShelter.GUEST_DOOR.get_center()
	if not _check(world.walkable(threshold) and not world.walkable(Vector2(threshold.x, 397))
			and not world.walkable(SolShelter.TRUNK_FOOT - Vector2(0, 9))
			and world.walkable(SolShelter.TRUNK_FOOT - Vector2(0, 32))
			and not world.walkable(SolShelter.BED_FOOT - Vector2(0, 26))
			and world.interior_renderer.texture(SolShelter.TRUNK_ID) != null,
			"O quarto de hóspedes abre pelo batente e respeita os apoios do baú e da cama."):
		return false
	if not await driver.walk_to(SolShelter.MAP_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Levar a folha de campo") or not await driver.activate_button("Fechar a carta"):
		return false
	if not await driver.walk_to(Vector2(543, 460)):
		return false
	game.minutes = 1100.0
	await driver.advance(7.0)
	if not _check(scene.npc_states.sol.pos.distance_to(SolShelter.RACK_STATION) < 1.0,
			"Sol guarda os mapas no secador antes de se recolher."):
		return false
	game.minutes = SolShelter.BEDTIME
	if not await _observe_internal_resident_walk(driver, "sol", SolShelter.GUEST_DOOR, SolShelter.GUEST_REST):
		return false
	if not await driver.walk_to(Vector2(243, 453)) or not await _capture("01_quarto_de_hospedes"):
		return false
	var saved_position: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == SolShelter.AREA and scene.hero.distance_to(saved_position) < 1.0
			and scene.npc_states.sol.pos.distance_to(SolShelter.GUEST_REST) < 1.0 and game.flag(SolShelter.SURVEY_STARTED),
			"Continuar preserva Sol, o jogador e a folha de campo."):
		return false
	if not await driver.walk_to(Vector2(539, 461)):
		return false
	game.sleep_day()
	if not await _observe_internal_resident_walk(driver, "sol", SolShelter.GUEST_DOOR, SolShelter.DESK_STATION):
		return false
	if not await driver.walk_to(SolShelter.MAP_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "0 de 2 marcos"), "A carta mantém a atividade aberta e permite retomá-la de manhã."):
		return false
	if not await _capture("02_folha_de_campo") or not await driver.activate_button("Fechar a carta"):
		return false
	var exit := _portal_named(world, "exit_" + SolShelter.AREA)
	return await driver.cross_portal(exit) and _check(world.region == SolShelter.EXTERIOR
		and scene.hero.distance_to(exit.arrival) < 5.0, "O abrigo devolve à trilha do bosque.")

func _walk_baltazar_night_room(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("town") or not await driver.cross_portal(_portal_named(world, "enter_" + PostOffice.AREA)):
		return false
	var threshold := PostOffice.NIGHT_DOOR.get_center()
	if not _check(world.walkable(threshold) and not world.walkable(Vector2(threshold.x, 403))
			and world.walkable(PostOffice.TRUNK_FOOT - Vector2(0, 32))
			and not world.walkable(PostOffice.TRUNK_FOOT - Vector2(0, 10))
			and not world.walkable(PostOffice.BED_FOOT - Vector2(0, 29))
			and world.interior_renderer.texture(PostOffice.TRUNK_ID) != null,
			"O quarto abre por uma passagem lateral e mantém as bases sólidas."):
		return false
	if not await driver.walk_to(PostOffice.LEDGER_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Levar a carta de Gaspar") or not await driver.activate_button("Fechar o livro"):
		return false
	if not await driver.walk_to(Vector2(527, 467)):
		return false
	game.minutes = 1110.0
	await driver.advance(8.0)
	if not _check(scene.npc_states.baltazar.pos.distance_to(PostOffice.SORT_STATION) < 1.0,
			"Baltazar prepara as cartas da rota antes do descanso."):
		return false
	game.minutes = PostOffice.BEDTIME
	if not await _observe_internal_resident_walk(driver, "baltazar", PostOffice.NIGHT_DOOR, PostOffice.NIGHT_REST):
		return false
	if not await driver.walk_to(Vector2(874, 462)) or not await _capture("01_quarto_no_correio"):
		return false
	var saved_position: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == PostOffice.AREA and scene.hero.distance_to(saved_position) < 1.0
			and scene.npc_states.baltazar.pos.distance_to(PostOffice.NIGHT_REST) < 1.0
			and game.flag(PostOffice.ACCEPTED) and not game.flag(PostOffice.POSTED),
			"A recarga preserva Baltazar, o jogador e o envelope lacrado em trânsito."):
		return false
	if not await driver.walk_to(Vector2(527, 467)):
		return false
	game.sleep_day()
	if not await _observe_internal_resident_walk(driver, "baltazar", PostOffice.NIGHT_DOOR, PostOffice.POST_STATION):
		return false
	if not await driver.walk_to(PostOffice.LEDGER_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "um envelope lacrado para Gaspar"), "O livro continua indicando a entrega ao amanhecer."):
		return false
	if not await _capture("02_carta_em_transito") or not await driver.activate_button("Fechar o livro"):
		return false
	var exit := _portal_named(world, "exit_" + PostOffice.AREA)
	return await driver.cross_portal(exit) and _check(world.region == PostOffice.EXTERIOR
		and scene.hero.distance_to(exit.arrival) < 5.0, "O correio devolve ao caminho da praça.")



func _walk_sol_shelter(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	var fork: Vector2 = SolShelter.SURVEY_MARKS.sol_fork_survey.pos
	if not await driver.travel("forest") or not await driver.walk_to(fork):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "O abrigo de Sol tem uma folha")
			and not game.flag(SolShelter.SURVEY_STARTED) and not game.flag(SolShelter.observed_flag("sol_fork_survey")),
			"A pedra indica o serviço sem iniciar a atividade sozinha."):
		return false
	if not await driver.activate_button("Voltar à trilha") or not await driver.walk_to(Vector2(716, 774)):
		return false
	var entrance := _portal_named(world, "enter_" + SolShelter.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and not world.walkable(SolShelter.SILL + Vector2(52, -8)) and world.walkable(SolShelter.SILL + Vector2(52, -57)),
			"O ramal chega ao batente e os fundos continuam transitáveis."):
		return false
	game.minutes = 540.0
	if not await _capture("01_abrigo") or not await driver.cross_portal(entrance):
		return false
	var exit := _portal_named(world, "exit_" + SolShelter.AREA)
	if not _check(scene.npc_states.sol.area == SolShelter.AREA
			and world.walkable(SolShelter.DESK_FOOT - Vector2(0, 53))
			and not world.walkable(SolShelter.DESK_FOOT - Vector2(0, 12))
			and not world.walkable(SolShelter.RACK_FOOT - Vector2(0, 10)),
			"Sol está no abrigo e os dois móveis respeitam suas bases."):
		return false
	if not await driver.walk_to(Vector2(528, 434)) or not await _capture("02_cartografia") \
			or not await _observe_resident_work(driver, "sol", SolShelter.DESK_STATION):
		return false
	if not await _speak_to_resident(driver, "sol") or not await _observe_village_portrait(
			driver, "sol", "chart", "abrigo", "Abrir a carta do Bosque"):
		return false
	if not await driver.activate_button("Abrir a carta do Bosque") \
			or not _check(not game.flag(SolShelter.SURVEY_STARTED), "A conversa não recolhe a folha pelo jogador."):
		return false
	if not await driver.activate_button("Levar a folha de campo"):
		return false
	if not _check(game.flag(SolShelter.SURVEY_STARTED) and _panel_contains(scene, "0 de 2 marcos"), "A folha começa sem marcos."):
		return false
	if not await driver.activate_button("Fechar a carta") or not await _read_requests_journal(driver, "Em andamento · Carta do Bosque"):
		return false
	if not await driver.cross_portal(exit):
		return false
	for id: String in SolShelter.SURVEY_MARKS:
		if not await driver.walk_to(SolShelter.SURVEY_MARKS[id].pos):
			return false
		await driver.tap_key(KEY_E)
		if not _check(game.flag(SolShelter.observed_flag(id)) and _panel_contains(scene, "Você registrou a direção"),
				"Ler o marco registra apenas aquela observação."):
			return false
		if id == "sol_fork_survey" and not await _capture("03_marco"):
			return false
		if not await driver.activate_button("Voltar à trilha"):
			return false
	await driver.tap_key(KEY_M)
	if not _check(not game.flag(SolShelter.CHART_READY) and not _panel_contains(scene, "Carta revisada"),
			"As observações aguardam revisão na mesa."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.cross_portal(entrance) or not await driver.walk_to(SolShelter.MAP_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Atualizar a legenda do mapa"):
		return false
	if not _check(game.flag(SolShelter.CHART_READY) and _panel_contains(scene, "Sol deixou em branco"), "A nova legenda conserva a área por conhecer."):
		return false
	if not await driver.activate_button("Fechar a carta") or not await _read_requests_journal(driver, "Concluído · Carta do Bosque"):
		return false
	if not capture_dir.is_empty():
		await create_timer(4.5).timeout
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Abrigo cartográfico de Sol")
			and _panel_contains(scene, "Carta revisada · Arco ao norte da figueira"),
			"O mapa regional mostra a legenda revisada.") or not await _capture("04_legenda"):
		return false
	if not await _resume_from_map(driver):
		return false
	driver.step()
	await driver.tap_key(KEY_M)
	if not _check(world.region == SolShelter.AREA and game.quest_index == chapter
			and _panel_contains(scene, "Carta revisada · Arco ao norte da figueira"),
			"Continuar conserva a carta na interface e o capítulo no mesmo ponto."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await _review_resident_family(driver, "sol", Vector2(551, 448)):
		return false
	if not await driver.walk_to(Vector2(672, 468)):
		return false
	game.minutes = 706.0
	if not await _observe_resident_crossing(driver, "sol", exit) or not await driver.cross_portal(exit):
		return false
	if not await driver.walk_to(Vector2(1002, 697)):
		return false
	await driver.advance(9.0)
	if not _check(scene.npc_states.sol.pos.distance_to(SolShelter.FIELD_STATION) < 1.0, "Sol chega à encruzilhada a pé. Posição atual %s." % scene.npc_states.sol.pos):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 706.0
	if not _check(game.is_raining(), "O quarto dia traz chuva ao Bosque.") or not await _observe_resident_crossing(driver, "sol", entrance):
		return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(572, 442)):
		return false
	await driver.advance(6.0)
	if not _check(scene.npc_states.sol.pos.distance_to(SolShelter.DESK_STATION) < 1.0
			and scene.resident_work.frames.sol >= 0, "Sol volta ao traçado de mapas na chuva."):
		return false
	if not await _capture("05_retorno_na_chuva") or not await _speak_to_resident(driver, "sol"):
		return false
	return _check(_panel_contains(scene, "a legenda mostra onde as duas trilhas se separam"),
		"Sol comenta a carta revisada depois da recarga.") and await driver.activate_button("Até logo")

func _walk_lunavale_post(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var chapter: int = game.quest_index
	if not await driver.travel("lake") or not await driver.walk_to(PostOffice.DROP_APPROACH):
		return false
	if not _check(not world.walkable(PostOffice.DROP_FOOT - Vector2(0, 5))
			and world.walkable(PostOffice.DROP_FOOT - Vector2(0, 36)), "A caixa tem base própria e passagem atrás."):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "O correio na praça de Lunavale")
			and not game.flag(PostOffice.ACCEPTED) and not game.flag(PostOffice.POSTED), "A primeira visita à caixa indica a origem da carta."):
		return false
	if not await driver.activate_button("Fechar a caixa") or not await driver.travel("town") or not await driver.walk_to(Vector2(1304, 731)):
		return false
	var entrance := _portal_named(world, "enter_" + PostOffice.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and not world.walkable(PostOffice.SILL + Vector2(50, -8)) and world.walkable(PostOffice.SILL + Vector2(50, -52)),
			"A soleira e a passagem atrás da fachada funcionam."):
		return false
	game.minutes = 540.0
	if not await _capture("01_correio") or not await driver.cross_portal(entrance):
		return false
	var exit := _portal_named(world, "exit_" + PostOffice.AREA)
	if not _check(scene.npc_states.baltazar.area == PostOffice.AREA and world.walkable(PostOffice.COUNTER_FOOT - Vector2(0, 49))
			and not world.walkable(PostOffice.COUNTER_FOOT - Vector2(0, 12)), "Baltazar recebe no balcão com corredor livre atrás dos apoios."):
		return false
	if not await driver.walk_to(Vector2(531, 445)) or not await _capture("02_balcao") \
			or not await _observe_resident_work(driver, "baltazar", PostOffice.POST_STATION):
		return false
	if not await _speak_to_resident(driver, "baltazar") or not await _observe_village_portrait(
			driver, "baltazar", "seal", "correio", "Abrir o livro do correio"):
		return false
	if not await driver.activate_button("Abrir o livro do correio") or not _check(
			not game.flag(PostOffice.ACCEPTED), "Ver o envelope e o livro não aceita a entrega."):
		return false
	if not await driver.activate_button("Levar a carta de Gaspar"):
		return false
	if not _check(_panel_contains(scene, "um envelope lacrado para Gaspar") and game.flag(PostOffice.ACCEPTED)
			and not game.flag(PostOffice.POSTED), "A escolha registra o envelope em trânsito."):
		return false
	if not await driver.activate_button("Fechar o livro"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Correio de Lunavale")
			and _panel_contains(scene, "correio a sudeste"), "O mapa situa o correio.") or not await _resume_from_map(driver):
		return false
	if not _check(game.flag(PostOffice.ACCEPTED) and not game.flag(PostOffice.POSTED),
			"Continuar mantém a carta em trânsito.") or not await driver.cross_portal(exit):
		return false
	if not await driver.travel("lake") or not await driver.walk_to(PostOffice.DROP_APPROACH):
		return false
	if not await _capture("03_caixa_na_margem"):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Depositar o envelope lacrado"):
		return false
	if not _check(_panel_contains(scene, "Envelope de Gaspar recebido") and game.flag(PostOffice.POSTED)
			and not game.flag(PostOffice.ACKNOWLEDGED), "O depósito entrega a carta e gera o carimbo registrado."):
		return false
	if not await _capture("04_carimbo") or not await driver.activate_button("Fechar a caixa"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not _check(game.flag(PostOffice.POSTED) and not game.flag(PostOffice.ACKNOWLEDGED),
			"Continuar preserva o carimbo ainda sem baixa."):
		return false
	if not await driver.travel("town") or not await driver.cross_portal(entrance) or not await driver.walk_to(PostOffice.LEDGER_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Registrar o carimbo do lago"):
		return false
	if not _check(_panel_contains(scene, "Baixa registrada") and game.flag(PostOffice.ACKNOWLEDGED)
			and game.quest_index == chapter, "O livro confirma a entrega e preserva o capítulo."):
		return false
	if not await _capture("05_baixa") or not await driver.activate_button("Fechar o livro"):
		return false
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Meus pedidos"):
		return false
	if not _check(_panel_contains(scene, "Concluído · Carta para Gaspar"), "O diário preserva a confirmação."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	if not await _review_resident_family(driver, "baltazar", Vector2(561, 456)):
		return false
	if not await driver.walk_to(Vector2(677, 469)):
		return false
	game.minutes = 721.0
	if not await _observe_resident_crossing(driver, "baltazar", exit) or not await driver.cross_portal(exit):
		return false
	if not await driver.walk_to(Vector2(1069, 770)):
		return false
	await driver.advance(9.0)
	if not _check(scene.npc_states.baltazar.pos.distance_to(PostOffice.PLAZA_POST) < 1.0,
			"Baltazar segue até a praça. Posição atual %s." % scene.npc_states.baltazar.pos):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 721.0
	if not _check(game.is_raining(), "A chuva vem do quarto dia.") or not await _observe_resident_crossing(driver, "baltazar", entrance):
		return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(570, 448)):
		return false
	await driver.advance(6.0)
	if not _check(scene.npc_states.baltazar.pos.distance_to(PostOffice.POST_STATION) < 1.0
			and scene.resident_work.frames.baltazar >= 0, "Baltazar volta aos envelopes na chuva."):
		return false
	if not await _capture("06_correio_na_chuva") or not await _speak_to_resident(driver, "baltazar"):
		return false
	return _check(_panel_contains(scene, "O carimbo do lago já está junto da carta"),
		"Baltazar comenta a baixa registrada no correio.") and await driver.activate_button("Até logo")

func _walk_blue_chamber(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	# Begin with the quest and checkpoint of a journey that has reached floor 8.
	game.quest_index = 7
	game.set_flag("talk_rony")
	game.set_flag("deepest", BlueChamber.FLOOR)
	if not await driver.travel("stone") or not await _open_aurora_lift(driver, BlueChamber.FLOOR):
		return false
	if not await driver.activate_button("Piso 8"):
		return false
	var chamber: Dictionary = world.blue_chamber.duplicate()
	if not _check(world.floor_index == 8 and game.flags.has(BlueChamber.PHASE_FLAG)
			and scene.enemies.any(func(enemy: Dictionary) -> bool: return enemy.kind == "guardian")
			and not chamber.is_empty() and chamber.inspection.distance_to(chamber.lever) == 64.0
			and not chamber.trail.is_empty() and world.walkable(chamber.inspection) and world.walkable(chamber.lever)
			and world.boundary_transition(chamber.inspection).is_empty()
			and world.boundary_transition(chamber.lever).is_empty(),
			"A Câmara Azul tem dois pontos físicos, separados dos portais e do guardião."):
		return false
	# This route exercises the recovery; BL-038 tests the actual fight.
	scene.enemies.clear()
	await driver.advance(0.4)
	if not await driver.walk_to(chamber.inspection) or not await _capture("01_capsula_selada"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(not scene.ui.modal and "guardião mantém" in scene.ui.toast_label.text
			and not game.quest_ready(), "O exame fica bloqueado até a vitória do piso 8."):
		return false
	game.set_flag("boss8")
	if not await driver.walk_to(chamber.lever):
		return false
	await driver.tap_key(KEY_E)
	if not _check("Examine a cápsula" in scene.ui.toast_label.text
			and not game.quest_ready() and not game.take_computer_chip_result().success,
			"A vitória sozinha não aciona o guincho, o Diário ou a peça."):
		return false
	if not await driver.walk_to(chamber.inspection):
		return false
	scene.ui._process(scene.ui.toast_timer)
	if not await _capture("02_clovis_no_berco"):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Unidade de Mediação"), "O encontro identifica Clóvis como mediador."):
		return false
	if not await driver.activate_button("Voltar") or not _check(
			BlueChamber.phase(game.flags) == BlueChamber.Phase.SEALED, "Voltar deixa as duas travas fechadas."):
		return false
	await driver.tap_key(KEY_E)
	if not await _capture("03_placa_do_mediador") or not await driver.activate_button("Soltar as travas do berço"):
		return false
	if not _check(BlueChamber.phase(game.flags) == BlueChamber.Phase.IDENTIFIED and not game.quest_ready()
			and not game.clovis_workshop_ready(), "Liberar o berço prepara o transporte sem abrir a oficina."):
		return false

	if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
		return false
	if not await driver.walk_to(Quarry.LIFT_APPROACH + Vector2(0, 42)) \
			or not await driver.walk_to(ClovisWorkshop.SILL + Vector2(0, 40)):
		return false
	var entrance := _portal_named(world, "enter_" + ClovisWorkshop.AREA)
	if not await driver.walk_to(entrance.trigger.get_center()):
		return false
	if not _check(world.region == "stone" and scene.denied_portal == entrance.id
			and "Envie Clóvis" in scene.ui.toast_label.text and not scene.npc_states.has("clovis"),
			"A oficina continua fechada até a chegada do berço."):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not await _open_aurora_lift(driver, BlueChamber.FLOOR):
		return false
	if not await driver.activate_button("Piso 8"):
		return false
	if not _check(world.blue_chamber == chamber and BlueChamber.phase(game.flags) == BlueChamber.Phase.IDENTIFIED,
			"Continuar preserva a localização e a preparação do berço."):
		return false
	scene.enemies.clear()
	await driver.advance(0.4)
	if not await driver.walk_to(chamber.lever):
		return false
	await driver.tap_key(KEY_E)
	scene.ui._process(scene.ui.toast_timer)
	await driver.advance(0.36)
	if not _check(game.clovis_workshop_ready() and game.quest_ready() and not game.clovis
			and is_finite(world.blue_chamber_hoist_start), "Acionar a alavanca levanta o berço e abre a oficina."):
		return false
	if not await _capture("04_berco_em_transito"):
		return false
	await driver.advance(0.6)
	if not await _capture("05_berco_vazio"):
		return false
	await driver.tap_key(KEY_E)
	if not _check("já levou o berço" in scene.ui.toast_label.text,
			"A segunda tentativa não despacha outro Clóvis."):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	scene.enemies.clear()
	await driver.advance(0.42)
	if not _check(world.blue_chamber == chamber and world.blue_chamber_hoist_start == -INF
			and game.clovis_workshop_ready(), "Continuar conserva a transferência sem repetir a animação."):
		return false
	if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
		return false
	if not await driver.walk_to(Quarry.LIFT_APPROACH + Vector2(0, 42)) \
			or not await driver.walk_to(ClovisWorkshop.SILL + Vector2(0, 40)):
		return false
	if not await driver.cross_portal(_portal_named(world, "enter_" + ClovisWorkshop.AREA)):
		return false
	await driver.advance(0.5)
	if not await driver.walk_to(ClovisWorkshop.BENCH_APPROACH):
		return false
	if not _check(scene.npc_states.clovis.pos == ClovisWorkshop.DORMANT_STATION
			and not scene.npc_states.clovis.moving and not world.interior_data.awakened,
			"O Clóvis transportado está dormente na oficina."):
		return false
	scene.ui._process(scene.ui.toast_timer)
	if not await _capture("06_clovis_na_oficina"):
		return false
	var money: int = game.money
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Concluir missão e ler a próxima página"):
		return false
	if not _check(game.quest_index == 8 and game.money == money + 40 and game.reward_receipts.has("quest:7")
			and _panel_contains(scene, "O guincho levou Clóvis à Oficina"),
			"O Diário confirma o destino, paga uma vez e aponta o reparo."):
		return false
	if not await driver.activate_button("Continuar a jornada"):
		return false
	if not await driver.cross_portal(_portal_named(world, "exit_" + ClovisWorkshop.AREA)) \
			or not await driver.travel("farm_house") or not await driver.walk_to_marker("computer",Vector2(18,8)):
		return false
	await driver.tap_key(KEY_E)
	if not await _capture("07_circuito_disponivel") or not await driver.activate_button("Reaproveitar o circuito para Clóvis"):
		return false
	if not _check(game.count("old_chip") == 1 and game.flag("chip_taken") and game.quest_index == 8,
			"O circuito do computador é recolhido depois da transferência, sem concluir o reparo."):
		return false
	await driver.tap_key(KEY_E)
	if not _check(not _has_enabled_dialogue_button(scene.ui.panel, "Reaproveitar o circuito"),
			"O computador permanece visitável após a retirada, com uma única peça."):
		return false
	return await driver.activate_button("Guardar a lembrança")

func _walk_clovis_workshop(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("stone"):
		return false
	var entrance := _portal_named(world, "enter_" + ClovisWorkshop.AREA)
	if not _check(not entrance.is_empty(), "A oficina tem batente em Pedra Clara."):
		return false
	if not await driver.walk_to(entrance.trigger.get_center()):
		return false
	if not _check(world.region == "stone" and scene.denied_portal == entrance.id
			and "Oficina fechada" in scene.ui.toast_label.text and not scene.npc_states.has("clovis"),
			"A porta informa o bloqueio antes do guardião e Clóvis ainda não aparece."):
		return false
	if not await driver.walk_to(ClovisWorkshop.SILL + Vector2(0, 42)):
		return false
	await driver.advance(0.36)
	if not await _capture("01_oficina_fechada"):
		return false

	# Isolate the service from the future campaign pass through Aurora floor 8.
	game.set_flag(ClovisWorkshop.GATE_FLAG)
	if not await driver.cross_portal(entrance):
		return false
	game.minutes = 673.0
	await driver.advance(2.0)
	if not _check(scene.npc_states.clovis.pos == ClovisWorkshop.DORMANT_STATION
			and not scene.npc_states.clovis.moving and not world.interior_data.awakened
			and scene.resident_work.frames.clovis == -1
			and not world.walkable(ClovisWorkshop.BENCH_FOOT - Vector2(0, 15))
			and world.walkable(ClovisWorkshop.BENCH_APPROACH),
			"Clóvis aguarda imóvel e o corredor permite chegar à bancada."):
		return false
	if not await driver.walk_to(ClovisWorkshop.BENCH_APPROACH):
		return false
	if not capture_dir.is_empty():
		await create_timer(4.6).timeout
	if not await _capture("02_clovis_dormente"):
		return false
	for id: String in game.CLOVIS_REPAIR_COST:
		if id != "old_chip":
			game.add(id, game.CLOVIS_REPAIR_COST[id])
	await driver.tap_key(KEY_E)
	var repair_button: Button
	for button: Button in scene.ui.panel.find_children("*", "Button", true, false):
		if button.text == "Restaurar Clóvis":
			repair_button = button
	if not _check(scene.ui.modal and is_instance_valid(repair_button) and repair_button.disabled
			and _panel_contains(scene, "Peça do computador antigo · 0/1") and not game.clovis,
			"A lista conta as peças e bloqueia a ação enquanto faltar o chip."):
		return false
	if not await _capture("03_peca_pendente") or not await driver.activate_button("Voltar"):
		return false
	for id: String in game.CLOVIS_REPAIR_COST:
		var required: int = game.CLOVIS_REPAIR_COST[id]
		if not _check(game.count(id) == (0 if id == "old_chip" else required), "A inspeção conserva " + id):
			return false
	game.add("old_chip", 1)
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Restaurar Clóvis"):
		return false
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
	if not _check(game.clovis and game.flag("clovis") and not game.flag("awake_talk")
			and world.interior_data.awakened and saved is Dictionary and saved.clovis and saved.region == ClovisWorkshop.AREA,
			"O reparo atualiza a bancada, salva o despertar e aguarda uma conversa."):
		return false
	for id: String in game.CLOVIS_REPAIR_COST:
		if not _check(game.count(id) == 0, "O reparo consome a cota exata de " + id):
			return false
	var step_views := {}
	for tick: int in range(180):
		driver.step()
		var clovis: Dictionary = scene.npc_states.clovis
		if not _observe_catalog_motion(scene, "clovis", clovis, step_views):
			return false
		if tick % 9 == 0 and tick < 36 and clovis.moving:
			scene.queue_redraw()
			if not await _capture("clovis_caminhada_%02d" % tick):
				return false
		if clovis.pos.distance_to(ClovisWorkshop.INSPECTION_STATION) < 0.1 and not clovis.moving:
			break
	if not _check(scene.npc_states.clovis.pos.distance_to(ClovisWorkshop.INSPECTION_STATION) < 2.0,
			"Depois de despertar, Clóvis se desloca até os instrumentos."):
		return false
	if not _check(not step_views.is_empty(), "O trajeto de Clóvis até os instrumentos passa pelo catálogo em movimento."):
		return false
	print("Marcha | clovis | vistas %s" % [step_views.keys()])
	if not await _observe_resident_work(driver, "clovis", ClovisWorkshop.INSPECTION_STATION):
		return false
	if not await driver.walk_to(ClovisWorkshop.BENCH_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "pulso estável") and not _panel_contains(scene, "0/1"),
			"A bancada concluída mostra o novo estado sem oferecer outro reparo."):
		return false
	if not await driver.activate_button("Voltar") or not await _capture("04_clovis_desperto"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Menu principal") or not await driver.activate_button("Continuar"):
		return false
	if not _check(world.region == ClovisWorkshop.AREA and game.clovis and world.interior_data.awakened
			and not game.flag("awake_talk"), "Continuar restaura o despertar na oficina."):
		return false
	driver.step()
	if not await _speak_to_resident(driver, "clovis"):
		return false
	driver.step()
	if not _check(scene.resident_work.frames.clovis == -1, "Clóvis baixa a peça para conversar."):
		return false
	saved = JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
	if not _check(game.flag("awake_talk") and _panel_contains(scene, "Esse pulso no mostrador é meu?")
			and saved is Dictionary and saved.flags.get("awake_talk", false),
			"O primeiro encontro registra e salva o diálogo de despertar."):
		return false
	if not await _observe_village_portrait(driver, "clovis", "awakening", "oficina", "Até logo"):
		return false
	if not await _capture("05_conversa_depois_da_recarga") or not await driver.activate_button("Até logo"):
		return false
	if not await _speak_to_resident(driver, "clovis"):
		return false
	if not _check(not _panel_contains(scene, "Esse pulso no mostrador é meu?"), "As conversas seguintes usam as falas habituais."):
		return false
	if not await driver.activate_button("Até logo"):
		return false
	if not await driver.walk_to(Vector2(429, 482)):
		return false
	if not await _review_resident_family(driver, "clovis", Vector2(552, 453)):
		return false
	return await driver.cross_portal(_portal_named(world, "exit_" + ClovisWorkshop.AREA))

func _walk_bento_review(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	if not _check(scene.bento_idle.size() == 8 and scene.bento_walk.size() == 8 and scene.forge_frames.size() == 4,
			"A revisão carrega oito vistas de marcha e repouso e quatro poses da bigorna."):
		return false
	if not await driver.travel("town") or not await driver.walk_to(Vector2(469, 536)):
		return false
	game.minutes = 468.1
	await driver.advance(4.0)
	var bento: Dictionary = scene.npc_states.bento
	if not _check(bento.area == "town" and not bento.moving, "Bento termina seu trabalho na praça antes de abrir a ferraria."):
		return false
	var last_facing: Vector2 = bento.facing
	for facing: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		bento.facing = facing.normalized()
		var heading: String = scene.actor_direction(bento.facing)
		scene.queue_redraw()
		if not _check(scene.bento_idle.has(heading), "A pose diagonal é própria de Bento em " + heading) \
				or not await _capture("repouso_" + heading):
			return false
	bento.facing = last_facing

	var door := _portal_named(world, "enter_bento_workshop")
	game.minutes = 576.1
	if not await _observe_resident_crossing(driver, "bento", door) or not await driver.cross_portal(door):
		return false
	if not await driver.walk_to(Vector2(510, 441)):
		return false
	await driver.advance(5.5)
	if not _check(world.region == "bento_workshop" and world.walkable(scene.forge_station)
			and bento.pos.distance_to(scene.forge_station) < 0.1 and not bento.moving,
			"Bento se posiciona ao lado da bigorna sem entrar na colisão da base."):
		return false
	var seen := {}
	for _tick: int in range(110):
		var frame: int = scene.forge_frame
		if not _check(frame in [0, 1, 2, 3] and not bento.moving and bento.pos.distance_to(scene.forge_station) < 0.1,
				"A sequência da bigorna conserva o pivô em toda a martelada."):
			return false
		if not seen.has(frame):
			seen[frame] = true
			scene.queue_redraw()
			if not await _capture("bigorna_%02d" % frame):
				return false
		if seen.size() == 4:
			break
		driver.step()
	var mark: Array = scene.forge_frames[2].contact
	if not _check(seen.size() == 4 and (Vector2(bento.pos) + Vector2(mark[0], mark[1])).distance_to(scene.ANVIL_CONTACT) < 0.1,
			"Quatro poses aparecem e o contato registrado coincide com o tampo da bigorna."):
		return false
	if not await _speak_to_resident(driver, "bento"):
		return false
	if not await _observe_village_portrait(driver, "bento", "greet", "ferraria", "Encerrar"):
		return false
	driver.step()
	if not _check(scene.forge_frame == -1, "O golpe pausa ao iniciar a conversa com Bento."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	await driver.advance(0.4)
	if not _check(not scene.ui.modal and scene.forge_frame >= 0, "A bigorna volta à rotina depois de fechar a conversa."):
		return false
	game.minutes = 600.0
	await driver.advance(5.0)
	if not _check(scene.forge_frame == -1 and bento.pos.distance_to(scene.Routines.HOME_POINTS.bento[2]) < 0.1,
			"A mudança de turno encerra a martelada e leva Bento à bancada."):
		return false
	print("Bento | trajeto normal %s | bigorna %s | ponto de contato %s" % [
		scene.bento_walk_views.keys(), seen.keys(), scene.ANVIL_CONTACT,
	])
	if not _check(scene.bento_walk_views.size() >= 3, "A rotina normal usa várias vistas novas em movimento.") \
			or not await _capture("bancada_apos_bigorna"):
		return false
	var hero_position: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == "bento_workshop" and game.save_override == _expansion_test_save() \
			and scene.hero.distance_to(hero_position) < 1.0 \
			and scene.npc_states.bento.pos.distance_to(scene.Routines.HOME_POINTS.bento[2]) < 0.1,
			"Continuar restaura o jogador e Bento na ferraria no mesmo progresso."):
		return false
	return await _review_bento_walk(driver)

func _review_bento_walk(driver: Driver) -> bool:
	var scene := driver.main
	var exit := _portal_named(scene.world, "exit_bento_workshop")
	if not await driver.cross_portal(exit) or not await driver.walk_to(Vector2(535, 805)):
		return false
	var routines: RefCounted = scene._village_routines
	var maximum := Vector2.ZERO
	var stride: int = scene.stride_pixels
	for leg: int in CELIA_CIRCUIT_VIEWS.size():
		var heading: String = CELIA_CIRCUIT_VIEWS[leg]
		var origin: Vector2 = CELIA_CIRCUIT[leg]
		var destination: Vector2 = CELIA_CIRCUIT[leg + 1]
		var direction := origin.direction_to(destination)
		origin -= direction * 4.0
		var target := {"area": "town", "key": "bento_walk_%d" % leg, "target": destination,
			"label": "Caminhada pela praça"}
		var state: Dictionary = routines.restore("bento", target,
			{"day": 1, "area": "town", "x": origin.x, "y": origin.y}, 1)
		scene.npc_states.bento = state
		scene._clear_bento_motion()
		var frames := {}
		var opening := {}
		var stance_min := {}
		var stance_max := {}
		for tick: int in range(65):
			routines.step(state, target, driver.dt, "town", scene.hero)
			if not state.moving:
				break
			scene._update_bento_motion(state, driver.dt)
			var distance: int = floori(float(scene.bento_gait_distance))
			var cell: Dictionary = scene._bento_pose
			var frame: int = scene.bento_walk_index
			var entry: int = scene.bento_start_index
			var stance := floori(float(distance) / stride) * 2 + int(cell.foot)
			var world_sole: Vector2 = scene.bento_ground_contact
			stance_min[stance] = (stance_min.get(stance, world_sole) as Vector2).min(world_sole)
			stance_max[stance] = (stance_max.get(stance, world_sole) as Vector2).max(world_sole)
			var expected: Dictionary
			if entry >= 0:
				opening[entry] = true
				expected = scene.bento_start[heading][entry]
			else:
				frames[frame] = true
				expected = scene.bento_walk[heading][frame]
			if not _check(scene.actor_direction(state.facing) == heading and cell == expected,
					"A caminhada usa o quadro registrado no rumo " + heading):
				return false
			if heading in ["down_right", "up_right"] and tick < 39 and tick % 3 == 0:
				scene.queue_redraw()
				if not await _capture("marcha_%s_%02d" % [heading, tick]):
					return false
		var drift := Vector2.ZERO
		for stance: int in stance_min:
			drift = drift.max(Vector2(stance_max[stance] - stance_min[stance]))
		maximum = maximum.max(drift)
		print("Bento | %s | %d partida e %d marcha | sola X %.2f px, Y %.2f px" % [
			heading, opening.size(), frames.size(), drift.x, drift.y,
		])
		if not _check(frames.size() == stride and opening.size() == 11 and drift.x <= 1.01 and drift.y <= 1.01,
				"A passada completa mantém o apoio registrado em " + heading):
			return false
		if not await _review_bento_stop(driver, state, target, heading):
			return false
		if not _review_bento_resume(driver, origin, direction, heading):
			return false
	print("Bento | oito vistas em marcha | apoio máximo %s" % maximum)
	return _review_bento_turns(driver)

func _review_bento_stop(driver: Driver, state: Dictionary, target: Dictionary, heading: String) -> bool:
	var scene := driver.main
	var planted: Vector2 = scene.bento_ground_contact
	var mark: Vector2 = state.pos
	var last_frame: int = scene.bento_walk_index
	var record := heading in ["down_right", "up_right"]
	if record:
		scene.queue_redraw()
		if not await _capture("parada_bento_%s_marcha" % heading):
			return false
	var seen: Array[int] = []
	for tick: int in range(9):
		scene._village_routines.step(state, target, driver.dt, "town", scene.hero)
		scene._update_bento_motion(state, driver.dt)
		var stage: int = scene.bento_stop_stage
		if not _check(not state.moving and Vector2(state.pos).distance_to(mark) < 0.05
				and scene.actor_direction(state.facing) == heading,
				"A parada mantém posição e direção em " + heading):
			return false
		if stage >= 0:
			if not _check(scene._bento_pose == scene.bento_stop[heading][last_frame][stage]
					and (stage == 2 or scene.bento_ground_contact == planted),
					"A parada recolhe os pés sem deslocar o apoio em " + heading):
				return false
		if seen.is_empty() or seen.back() != stage:
			seen.append(stage)
			if record:
				scene.queue_redraw()
				if not await _capture("parada_bento_%s_%d" % [heading, stage]):
					return false
	return _check(seen == [0, 1, 2, -1], "A parada usa três poses antes do repouso em " + heading)

func _review_bento_resume(driver: Driver, origin: Vector2, direction: Vector2, heading: String) -> bool:
	var scene := driver.main
	var routines: RefCounted = scene._village_routines
	var goal := {"area": "town", "target": origin + direction * 3.5, "key": "bento_short_stop",
		"label": "Caminhada pela praça"}
	var state: Dictionary = routines.restore("bento", goal,
		{"day": 1, "area": "town", "x": origin.x, "y": origin.y}, 1)
	scene.npc_states.bento = state
	scene._clear_bento_motion()
	for tick: int in range(6):
		routines.step(state, goal, driver.dt, "town", scene.hero)
		scene._update_bento_motion(state, driver.dt)
	var contact: Vector2 = scene.bento_ground_contact
	var prior: float = scene.bento_gait_distance
	if not _check(scene.bento_stop_stage == 0 and scene.bento_start_index == 3,
			"Bento pode interromper a própria partida em " + heading):
		return false
	goal.key = "bento_resumed"
	goal.target = origin + direction * 12.0
	routines.step(state, goal, driver.dt, "town", scene.hero)
	scene._update_bento_motion(state, driver.dt)
	return _check(state.moving and scene.bento_resumed_recovery and scene.bento_start_index == -1
		and scene.bento_gait_distance > prior and scene.bento_ground_contact == contact,
		"Bento retoma a fase do pé apoiado sem voltar à pose inicial em " + heading)

func _review_bento_turns(driver: Driver) -> bool:
	var scene := driver.main
	var routines: RefCounted = scene._village_routines
	var start := CELIA_CIRCUIT[0]
	var state: Dictionary = routines.restore("bento", {"area": "town", "target": start,
		"label": "Caminhada pela praça"}, {}, 1)
	scene.npc_states.bento = state
	scene._clear_bento_motion()
	var previous_stance := -1
	var previous_contact := Vector2.INF
	var held := 0
	var released := 0
	var swaps := 0
	for leg: int in CELIA_CIRCUIT_VIEWS.size():
		var finish: Vector2 = CELIA_CIRCUIT[leg + 1]
		var goal := {"area": "town", "target": finish, "key": "bento_turn_%d" % leg,
			"label": "Caminhada pela praça"}
		for tick: int in range(60):
			routines.step(state, goal, driver.dt, "town", scene.hero)
			scene._update_bento_motion(state, driver.dt)
			var distance: float = scene.bento_gait_distance
			var half_stride: float = float(scene.stride_pixels) / 2.0
			var stance := floori(distance / half_stride)
			if tick == 0 and leg > 0:
				if stance != previous_stance:
					swaps += 1
				elif scene.bento_released_support:
					released += 1
				else:
					held += 1
					if not _check(scene.bento_ground_contact == previous_contact,
							"O mesmo pé de Bento mantém a posição quando muda de rumo."):
						return false
			previous_stance = stance
			previous_contact = scene.bento_ground_contact
			if Vector2(state.pos).distance_to(finish) < 0.05:
				break
		if not _check(state.moving and Vector2(state.pos).distance_to(finish) < 0.05,
				"Bento completa cada trecho do circuito com fase contínua."):
			return false
	print("Bento | sete viradas | %d apoios mantidos | %d trocas | %d liberações fora do alcance" % [held, swaps, released])
	return _check(held + swaps + released == 7 and held >= 4, "O circuito usa o apoio corrigido nas viradas de Bento.")

func _walk_celia_activities(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	if not _check(scene.gestures.size() == 2 and scene.resting.size() == 8, "Os dois gestos e as oito vistas de repouso carregam."):
		return false
	if not await driver.travel("town") or not await driver.walk_to(Vector2(736, 586)):
		return false
	var station := Vector2(736, 480)
	game.minutes = 447.1
	await driver.advance(5.5)
	if scene.npc_states.celia.pos.distance_to(station) >= 1.0:
		game.minutes = 447.1
		await driver.advance(2.5)
	if not _check(not game.is_raining() and scene.npc_states.celia.pos.distance_to(station) < 1.0,
			"Célia chega ao ponto da praça pelo trajeto diurno. Posição %s." % [scene.npc_states.celia.pos]):
		return false
	game.minutes = 447.1
	var first_entries: int = scene.gesture_entries.greet
	if not await driver.walk_to(Vector2(736, 545)):
		return false
	if not _check(scene.gesture_mode == "greet" and scene.gesture_entries.greet == first_entries + 1,
			"A aproximação pela frente inicia o cumprimento."):
		return false
	if not await _observe_celia_gesture(driver, "greet", station):
		return false
	await driver.advance(1.0)
	if not _check(scene.gesture_mode.is_empty() and scene.gesture_entries.greet == first_entries + 1,
			"Célia volta ao repouso e não repete o cumprimento enquanto o jogador fica perto."):
		return false
	if not await _capture("05_repouso_apos_cumprimento") or not await driver.walk_to(Vector2(736, 520)):
		return false
	await driver.tap_key(KEY_E)
	if not _check(scene.ui.modal and scene.ui.screen_id == "village_conversation",
			"A conversa continua acessível pelo comando de interação."):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not _check(not scene.ui.modal, "É possível fechar a conversa e retomar o controle."):
		return false
	if not await driver.walk_to(Vector2(736, 586)) or not await driver.walk_to(Vector2(736, 545)):
		return false
	if not _check(scene.gesture_entries.greet == first_entries + 2,
			"Uma nova aproximação depois de sair da área pode receber outro cumprimento."):
		return false

	if not await driver.walk_to(Vector2(849, 422)):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 576.1
	var entrance := _portal_named(world, "enter_celia_house")
	if not _check(game.is_raining() and not entrance.is_empty(), "O quarto dia chuvoso conserva a soleira da casa."):
		return false
	if scene.npc_states.celia.area != "celia_house" and not await _observe_resident_crossing(driver, "celia", entrance):
		return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(500, 475)):
		return false
	var family_review := scene.has_method("_update_celia_walking_pose")
	if family_review:
		for tick: int in range(120):
			if scene.npc_states.celia.moving:
				break
			driver.step()
		if not _check(scene.npc_states.celia.moving and scene.reviewed_walk_frames > 0,
				"A malha de caminhada aparece no percurso normal até o balcão."):
			return false
		for tick: int in range(60):
			if not scene.npc_states.celia.moving:
				break
			if tick % 5 == 0 and not await _capture("caminho_ate_o_balcao_%02d" % tick):
				return false
			driver.step()
	game.minutes = 576.1
	await driver.advance(7.5)
	var tea_station := Vector2(638, 373)
	if not _check(scene.gesture_mode == "tea" and scene.npc_states.celia.pos.distance_to(tea_station) < 1.0,
			"Célia inicia o preparo quando chega ao balcão em seu turno de chuva."):
		return false
	if not await _observe_celia_gesture(driver, "tea", tea_station):
		return false
	var tea_cycles: int = scene.gesture_entries.tea
	game.minutes = 595.0
	await driver.advance(4.0)
	if not _check(scene.gesture_mode != "tea" and scene.gesture_entries.tea == tea_cycles
			and scene.npc_states.celia.pos.distance_to(Vector2(518, 435)) < 1.0,
			"O gesto termina no balcão e Célia caminha ao caderno no horário seguinte."):
		return false
	if not await _capture("06_caderno_depois_do_cha"):
		return false
	if not family_review:
		return true
	print("Revisão jogável | vistas %s | %d atualizações de caminhada | %d correções de apoio" % [
		scene.walking_views.keys(), scene.reviewed_walk_frames, scene.corrected_walk_frames,
	])
	if not _check(scene.walking_views.size() >= 4 and scene.reviewed_walk_frames >= 60 and scene.corrected_walk_frames > 0,
			"A agenda caminha em várias vistas e usa o apoio corrigido na revisão jogável."):
		return false
	var player_feet: Vector2 = scene.hero
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	driver.step()
	if not _check(world.region == "celia_house" and scene.hero.distance_to(player_feet) < 1.0
			and scene.npc_states.celia.pos.distance_to(Vector2(518, 435)) < 1.0 and game.day == 4
			and game.save_override == _expansion_test_save(),
			"Continuar restaura Célia e o jogador dentro da cozinha no progresso da revisão."):
		return false
	if not await _capture("cozinha_apos_continuar"):
		return false
	return await _review_celia_circuit(driver)

func _review_celia_circuit(driver: Driver) -> bool:
	var scene := driver.main
	var exit := _portal_named(scene.world, "exit_celia_house")
	if not await driver.cross_portal(exit) or not await driver.walk_to(Vector2(535, 805)):
		return false
	var routines: RefCounted = scene._village_routines
	var origin: Vector2 = CELIA_CIRCUIT[0] - Vector2(5, 0)
	var state: Dictionary = routines.restore("celia",
		{"area": "town", "target": origin, "label": "Caminhada pela praça"}, {}, 4)
	scene.npc_states.celia = state
	scene._clear_walk_pose()
	var reviewed := {}
	var corrections_before: int = scene.corrected_walk_frames
	for leg: int in CELIA_CIRCUIT_VIEWS.size():
		var heading: String = CELIA_CIRCUIT_VIEWS[leg]
		var finish: Vector2 = CELIA_CIRCUIT[leg + 1]
		var target := {"area": "town", "key": "celia_review_%d" % leg, "target": finish,
			"label": "Caminhada pela praça"}
		var frames := {}
		var last_phase: float = state.time
		for tick: int in range(75):
			routines.step(state, target, driver.dt, "town", scene.hero)
			scene._update_celia_walking_pose()
			var phase: float = state.time
			var frame: int = scene._last_index
			var in_start: bool = scene._last_start_index >= 0
			var expected: Dictionary = scene._start[heading][scene._last_start_index] if in_start else scene._walk[heading][frame]
			if not _check(state.moving and scene.actor_direction(state.facing) == heading
					and phase > last_phase and scene._walk_cell == expected,
					"A revisão caminha na vista e na fase certas em " + heading):
				return false
			last_phase = phase
			if not in_start:
				frames[frame] = true
			if tick == 5:
				scene.queue_redraw()
				if not await _capture("circuito_" + heading):
					return false
			if state.pos.distance_to(finish) < 0.05:
				break
		if not _check(state.pos.distance_to(finish) < 0.05 and frames.size() == 30,
				"A revisão percorre todos os 30 quadros em " + heading):
			return false
		reviewed[heading] = frames.size()
	var corrected: int = scene.corrected_walk_frames - corrections_before
	print("Circuito da revisão | %s | %d correções de apoio" % [reviewed, corrected])
	if not _check(reviewed.size() == 8 and corrected > 0, "As oito vistas novas e a correção nas curvas aparecem na praça."):
		return false
	return await _review_celia_stops(driver)

func _review_celia_stops(driver: Driver) -> bool:
	var scene := driver.main
	var routines: RefCounted = scene._village_routines
	var count := 0
	for leg: int in CELIA_CIRCUIT_VIEWS.size():
		var heading: String = CELIA_CIRCUIT_VIEWS[leg]
		var start: Vector2 = CELIA_CIRCUIT[leg]
		var direction: Vector2 = start.direction_to(CELIA_CIRCUIT[leg + 1])
		for distance: float in [3.5, 23.5]:
			var target := {"area": "town", "key": "celia_stop_test", "target": start + direction * distance,
				"label": "Caminhada pela praça"}
			var state: Dictionary = routines.restore("celia", target,
				{"day": 4, "area": "town", "x": start.x, "y": start.y}, 4)
			scene.npc_states.celia = state
			scene._clear_walk_pose()
			for _tick: int in range(39):
				routines.step(state, target, driver.dt, "town", scene.hero)
				scene._update_celia_walking_pose(driver.dt)
				if Vector2(state.pos).distance_to(target.target) < 0.05:
					break
			if not _check(state.moving and Vector2(state.pos).distance_to(target.target) < 0.05
					and scene.actor_direction(state.facing) == heading \
					and scene._last_index == posmod(floori(distance) + scene._start_phase, 30),
					"Célia chega ao ponto de parada na fase e vista esperadas: " + heading):
				return false
			var record := (heading == "right" or heading == "down_right") and distance < 10.0
			if record:
				scene.queue_redraw()
				if not await _capture("parada_%s_marcha" % heading):
					return false
			var stages: Array[int] = []
			var last_start: int = scene._last_start_index
			var last_frame: int = scene._last_index
			for _tick: int in range(9):
				routines.step(state, target, driver.dt, "town", scene.hero)
				scene._update_celia_walking_pose(driver.dt)
				var pose: int = scene._stop_stage
				if not _check(not state.moving and Vector2(state.pos).distance_to(target.target) < 0.05
						and scene.actor_direction(state.facing) == heading,
						"A parada mantém posição e orientação em " + heading):
					return false
				if pose >= 0:
					var expected: Dictionary = scene._start_stop[heading][last_start][pose] if last_start >= 0 \
						else scene._stop[heading][last_frame][pose]
					if not _check(scene._walk_cell == expected, "A parada recolhe a pose exibida em " + heading):
						return false
				if stages.is_empty() or stages.back() != pose:
					stages.append(pose)
					if record:
						scene.queue_redraw()
						if not await _capture("parada_%s_%d" % [heading, pose]):
							return false
			if not _check(stages == [0, 1, 2, -1] and scene._walk_cell.is_empty() and scene.resting.has(heading),
					"A passada termina em três poses e repouso na vista " + heading):
				return false
			target.key = "celia_start_test"
			target.target += direction * 12.0
			if not await _review_celia_departure(driver, state, target, heading, record):
				return false
			count += 1
	print("Partidas e paradas | %d sequências completas em oito direções" % count)
	return _review_celia_stop_after_turn(driver)

func _review_celia_departure(driver: Driver, state: Dictionary, target: Dictionary, heading: String, record: bool) -> bool:
	var scene := driver.main
	var first_contact := Vector2.INF
	var max_drift := 0.0
	var seen := {}
	for tick: int in range(20):
		scene._village_routines.step(state, target, driver.dt, "town", scene.hero)
		scene._update_celia_walking_pose(driver.dt)
		var index: int = scene._last_start_index
		if not _check(state.moving and scene._stop_stage == -1 and scene.actor_direction(state.facing) == heading,
				"A nova partida move Célia na vista " + heading):
			return false
		if index < 0:
			return _check(seen.size() == 10 and max_drift <= 1.01
					and scene._last_index == 20 and scene._walk_cell == scene._walk[heading][20],
					"Os dez quadros de partida mantêm o apoio e entregam a passada normal em %s. Oscilação %.2f px." % [heading, max_drift])
		var frame: Dictionary = scene._start[heading][index]
		if not _check(scene._walk_cell == frame, "A partida aplica a pose correta de " + heading):
			return false
		if index < 5:
			var sole := Vector2(frame.sole[0], frame.sole[1])
			var grounded := (Vector2(state.pos) - Vector2(32, 60)).round() + sole
			if not first_contact.is_finite():
				first_contact = grounded
			var difference := (grounded - first_contact).abs()
			max_drift = maxf(max_drift, maxf(difference.x, difference.y))
		if record and not seen.has(index):
			scene.queue_redraw()
			if not await _capture("partida_%s_%02d" % [heading, index]):
				return false
		seen[index] = true
	return _check(false, "A partida deve terminar na caminhada em " + heading)

func _review_celia_stop_after_turn(driver: Driver) -> bool:
	var scene := driver.main
	var routines: RefCounted = scene._village_routines
	var start: Vector2 = CELIA_CIRCUIT[0]
	var corner: Vector2 = CELIA_CIRCUIT[1]
	var goal := {"area": "town", "target": corner, "key": "celia_before_short_turn",
		"label": "Caminhada pela praça"}
	var state: Dictionary = routines.restore("celia", goal,
		{"day": 4, "area": "town", "x": start.x, "y": start.y}, 4)
	scene.npc_states.celia = state
	scene._clear_walk_pose()
	for tick: int in range(56):
		routines.step(state, goal, driver.dt, "town", scene.hero)
		scene._update_celia_walking_pose(driver.dt)
		if Vector2(state.pos).distance_to(corner) < 0.05:
			break
	if not _check(state.moving and Vector2(state.pos).distance_to(corner) < 0.05, "Célia chega à quina ainda em marcha."):
		return false
	goal.key = "celia_short_turn"
	goal.target = corner.move_toward(CELIA_CIRCUIT[2], 1.8)
	for tick: int in range(3):
		routines.step(state, goal, driver.dt, "town", scene.hero)
		scene._update_celia_walking_pose(driver.dt)
	var shift: Vector2i = scene._last_shift
	if not _check(state.moving and shift != Vector2i.ZERO and Vector2(state.pos).distance_to(goal.target) < 0.05,
			"A parada depois da curva começa com um pé corrigido."):
		return false
	var anchored_stages := {}
	for tick: int in range(8):
		routines.step(state, goal, driver.dt, "town", scene.hero)
		scene._update_celia_walking_pose(driver.dt)
		var stage: int = scene._stop_stage
		if not _check(not state.moving, "O pivô fica parado durante a recuperação depois da curva."):
			return false
		if stage in [0, 1]:
			if not _check(scene._walk_visual.get("shift") == shift and scene._walk_visual.get("stop_stage") == stage,
					"A correção do pé persiste até o outro tocar o chão."):
				return false
			anchored_stages[stage] = true
	print("Parada após curva | ajuste %s | %d poses com o mesmo apoio" % [shift, anchored_stages.size()])
	return _check(anchored_stages.size() == 2 and scene._walk_cell.is_empty(), "A recuperação após a curva chega ao repouso.")

func _observe_celia_gesture(driver: Driver, mode: String, station: Vector2) -> bool:
	var scene := driver.main
	var seen := {}
	var timeline: Array[int] = []
	for tick: int in range(110):
		if scene.gesture_mode != mode:
			break
		var pose: int = scene.gesture_frame()
		if not _check(pose in [0, 1, 2, 3] and not scene.npc_states.celia.moving
				and scene.npc_states.celia.pos.distance_to(station) < 1.0,
				"O gesto mantém os pés na estação de " + mode):
			return false
		if timeline.is_empty() or timeline.back() != pose:
			timeline.append(pose)
			if not seen.has(pose):
				seen[pose] = true
				scene.queue_redraw()
				print("Gesto %s quadro %d | pixel %s" % [mode, pose,
					(root.get_canvas_transform() * Vector2(scene.npc_states.celia.pos)).round()])
				if not await _capture("%s_%02d" % [mode, pose]):
					return false
		if seen.size() == 4:
			break
		driver.step()
	return _check(seen.size() == 4, "O gesto %s exibe quatro poses. Sequência %s." % [mode, timeline])



func _walk_celia_motion_family(driver: Driver) -> bool:
	var scene := driver.main
	if not await driver.travel("town") or not await driver.walk_to(Vector2(535, 805)):
		return false
	var args := OS.get_cmdline_user_args()
	var lock_turns := "--celia-turn-lock" in args
	var complete := lock_turns or "--celia-walk-family" in args
	var footing: CeliaTurn
	if lock_turns:
		footing = CeliaTurn.new()
		if not _check(footing.configure(), "A folha registra as camadas usadas nas viradas."):
			return false
	var base := "res://docs/evidence/e3_bl025_celia_diagonal01/"
	var folders: Array[String] = ["caminhada_costas01"]
	var headings: Array[String] = ["up", "up_right", "up_left"]
	if complete:
		folders.append_array(["leste_sola02", "sudeste_sola02", "caminhada_frente01"])
		headings = ActorMotionCatalog.DIRECTIONS
	var textures := {}
	var sources := {}
	for folder: String in folders:
		if not _load_celia_walk_source(base + folder + "/", textures, sources):
			return false
	if not _check(sources.size() == headings.size(), "Cada rumo tem um único clipe diagnóstico."):
		return false

	var idle_directory := base + "repouso_familia01/"
	var idle_plan: Variant = JSON.parse_string(FileAccess.get_file_as_string(idle_directory + "registro.json"))
	if not _check(idle_plan is Dictionary, "A folha de repouso tem registro."):
		return false
	var idle_path := idle_directory + str(idle_plan.path)
	var rest := Image.load_from_file(idle_path)
	if not _check(rest != null and rest.get_size() == Vector2i(512, 64), "A folha de repouso contém oito vistas."):
		return false
	textures[idle_path] = rest

	var old_catalog := ActorMotionCatalog.visual("celia")
	var saved_state: Dictionary = scene.npc_states.celia
	var candidate := old_catalog.duplicate(true)
	var states: Dictionary = candidate.get_or_add("states", {})
	var walking: Dictionary = states.get_or_add("walk", {})
	var resting: Dictionary = states.get_or_add("idle", {})
	for heading: String in headings:
		var source: Dictionary = sources[heading]
		var idle: Dictionary = idle_plan.frames[heading]
		walking[heading] = {"frames": source.frames, "phase_starts": source.phases}
		resting[heading] = {"frames": [{"rect": idle.rect, "pivot": idle.pivot, "path": idle_path}]}
	candidate["scale_height"] = 48
	for path: String in textures:
		scene.art.textures[path] = ImageTexture.create_from_image(textures[path])
	ActorMotionCatalog._data["celia"] = candidate

	var passed := true
	for heading: String in headings:
		var source: Dictionary = sources[heading]
		var atlas: Image = textures[source.path]
		var layer := atlas.get_region(Rect2i(0, source.atlas_y, atlas.get_width(), 64))
		passed = await _check_celia_continuous_support(driver, heading, layer, source.support)
		if not passed:
			break
	if passed:
		passed = await _observe_celia_family_turns(driver, sources, idle_path, complete, footing)
	if footing != null:
		footing.release(scene)
		if passed:
			passed = _check_celia_turn_release(scene)
	if old_catalog.is_empty():
		ActorMotionCatalog._data.erase("celia")
	else:
		ActorMotionCatalog._data["celia"] = old_catalog
	for path: String in textures:
		scene.art.textures.erase(path)
	scene.npc_states.celia = saved_state
	return passed

func _load_celia_walk_source(directory: String, textures: Dictionary, sources: Dictionary) -> bool:
	var plan: Variant = JSON.parse_string(FileAccess.get_file_as_string(directory + "registro.json"))
	if not _check(plan is Dictionary and plan.phase_starts.size() == 30, "A caminhada tem 30 fases registradas."):
		return false
	var groups: Dictionary = plan.views if plan.has("views") else {plan.heading: plan.frames}
	var atlas_path := directory + str(plan.path)
	var atlas := Image.load_from_file(atlas_path)
	if not _check(atlas != null and atlas.get_size() == Vector2i(1920, 64 * groups.size()),
			"A folha de caminhada tem células de 64 px e uma linha por vista."):
		return false
	textures[atlas_path] = atlas
	for heading: String in groups:
		var tiles: Array = groups[heading]
		if not _check(tiles.size() == 30 and not sources.has(heading), "As 30 poses são exclusivas da vista " + heading):
			return false
		var frames: Array[Dictionary] = []
		var sole_centers: Array[Vector2] = []
		for cell: Dictionary in tiles:
			frames.append({"rect": cell.rect, "pivot": cell.pivot, "path": atlas_path})
			if cell.has("sole_pixels"):
				var row: Array = cell.sole_pixels
				sole_centers.append(Vector2((float(row[0][0]) + float(row[-1][0])) * 0.5, float(row[0][1])))
			else:
				# The east manifest gives the boot anchor, half a pixel left of the drawn span center.
				sole_centers.append(Vector2(float(cell.sole_center[0]) + 0.5, float(cell.sole_center[1])))
		var support := {}
		if plan.has("sole_outline_rgba"):
			support = {"frames": tiles, "sole_outline_rgba": plan.sole_outline_rgba,
				"minimum_visible_frames": 24 if groups.size() > 1 else 25,
				"sole_span": 8 if heading == "left" else 4}
		sources[heading] = {"path": atlas_path, "atlas_y": int(tiles[0].rect[1]), "frames": frames,
			"phases": plan.phase_starts, "support": support, "sole_centers": sole_centers}
	return true

func _observe_celia_family_turns(driver: Driver, sources: Dictionary, idle_path: String, complete: bool, footing: CeliaTurn) -> bool:
	var scene := driver.main
	var routines: RefCounted = scene._village_routines
	var points := [Vector2(674, 831), Vector2(702, 803), Vector2(702, 773), Vector2(673, 744)]
	var headings: Array[String] = ["up_right", "up", "up_left"]
	if complete:
		points = CELIA_CIRCUIT
		headings.assign(CELIA_CIRCUIT_VIEWS)
	var state: Dictionary = routines.restore("celia", {"area": "town", "target": points[0], "label": "Caminhada pela praça"}, {}, 1)
	scene.npc_states.celia = state
	var last_goal: Dictionary
	var last_natural := Vector2.ZERO
	var last_contact := Vector2.ZERO
	var checked_turns := 0
	var corrected_samples := 0
	var visible_samples := 0
	var maximum_shift := 0.0
	var last_support := -1
	# The routine consumes a waypoint once it is within 0.05 world pixels.
	for leg: int in headings.size():
		var heading := headings[leg]
		var finish: Vector2 = points[leg + 1]
		var path: PackedVector2Array = routines.navigation.town.route(points[leg], finish)
		if not _check(path == PackedVector2Array([points[leg], finish]), "O segmento é livre para a virada " + heading):
			return false
		last_goal = {"area": "town", "key": "celia_family_leg_%d" % leg, "target": finish, "label": "Caminhada pela praça"}
		for tick: int in range(75):
			var previous: Vector2 = state.pos
			var earlier_phase: float = state.time
			routines.step(state, last_goal, driver.dt, "town", scene.hero)
			var look: String = scene.actor_direction(state.facing)
			if footing != null:
				footing.restore_frame()
			var sample := ActorMotionCatalog.sample("celia", "walk", look, state.time)
			if not _check(look == heading and state.moving and state.pos.distance_to(previous) <= 0.80
					and float(state.time) > earlier_phase and sample.get("path") == sources[heading].path
					and sample.get("pivot") == Vector2(32, 60),
					"A marcha mantém fase, passo e pivô na direção %s. Atualização %d, posição %s, falta %.4f, vista %s, movimento %s." % [heading, tick, state.pos, state.pos.distance_to(finish), look, state.moving]):
				return false
			if complete:
				var natural: Vector2 = (Vector2(state.pos) - Vector2(sample.pivot)).round() + sources[heading].sole_centers[sample.frame]
				var contact := natural
				var support := floori(float(state.time)) * 2 + int(sample.frame >= 15)
				if footing != null:
					var solved: Dictionary = footing.pose(scene, heading, sample, float(state.time), natural)
					contact = solved.contact
					corrected_samples += int(solved.shift != Vector2i.ZERO)
					visible_samples += int(solved.visible_pixels > 0)
					maximum_shift = maxf(maximum_shift, Vector2(solved.shift).length())
					if not _check(not solved.released, "A volta ampla mantém o pé dentro do alcance da perna."):
						return false
					if solved.held and support == last_support and not _check(contact.distance_to(last_contact) <= 0.01,
							"A sola continua no ponto de apoio até a próxima troca de pé."):
						return false
				if tick == 0 and leg > 0:
					if support == last_support:
						checked_turns += 1
						print("Contato %s → %s | mesmo pé | original %.2f px | medido %.2f px" % [
							headings[leg - 1], heading, natural.distance_to(last_natural), contact.distance_to(last_contact),
						])
						if footing != null and not _check(contact.distance_to(last_contact) <= 0.01,
								"A virada conserva a posição do pé que está no chão."):
							return false
					else:
						print("Contato %s → %s | troca de pé" % [headings[leg - 1], heading])
				last_natural = natural
				last_contact = contact
				last_support = support
			if tick == 0:
				scene.queue_redraw()
				print("Curva %s | pixel %s | fase %.3f" % [heading, (root.get_canvas_transform() * Vector2(state.pos)).round(), fposmod(float(state.time), 1.0)])
				if not await _capture("curva_" + heading):
					return false
			if footing != null and leg in [1, 2] and tick < 20 and tick % 2 == 0 and not capture_dir.is_empty():
				scene.queue_redraw()
				if not await _capture("apoio_%s_%02d" % [heading, tick]):
					return false
			if state.pos.distance_to(finish) < 0.05:
				break
		if not _check(state.pos.distance_to(finish) < 0.05, "Chegada ao fim do segmento " + heading):
			return false
	if footing != null:
		footing.restore_frame()
		print("Apoio nas curvas | %d viradas com o mesmo pé | %d poses corrigidas | %d com sola visível | correção máxima %.2f px" % [
			checked_turns, corrected_samples, visible_samples, maximum_shift,
		])
		if not _check(checked_turns == 7 and corrected_samples > 0 and visible_samples > 0, "As sete viradas foram medidas com a correção ativa."):
			return false
	for tick: int in range(60):
		routines.step(state, last_goal, driver.dt, "town", scene.hero)
		var heading: String = scene.actor_direction(state.facing)
		var pose := ActorMotionCatalog.sample("celia", "idle", heading, state.idle_time)
		if not _check(not state.moving and heading == headings.back() and pose.get("path") == idle_path
				and pose.get("pivot") == Vector2(32, 60), "A parada mantém o repouso no último rumo."):
			return false
	scene.queue_redraw()
	return await _capture("repouso_final")


func _check_celia_turn_release(scene: Node) -> bool:
	var footing := CeliaTurn.new()
	if not _check(footing.configure(), "A prova de alcance usa as mesmas camadas do circuito."):
		return false
	footing.pose(scene, "right", {"frame": 0}, 0.0, Vector2(100, 100))
	var reverse := footing.pose(scene, "left", {"frame": 1}, 0.04, Vector2(120, 100))
	var next := footing.pose(scene, "left", {"frame": 2}, 0.08, Vector2(119, 100))
	footing.release(scene)
	return _check(reverse.released and not reverse.held and reverse.shift == Vector2i.ZERO
		and not next.held and next.contact == Vector2(119, 100),
		"Uma reversão fora de alcance solta o apoio e conserva o próximo desenho normal.")

func _walk_celia_idle_family(driver: Driver) -> bool:
	var scene := driver.main
	if not await driver.travel("town") or not await driver.walk_to(Vector2(535, 805)):
		return false
	var directory := "res://docs/evidence/e3_bl025_celia_diagonal01/repouso_familia01/"
	var plan: Variant = JSON.parse_string(FileAccess.get_file_as_string(directory + "registro.json"))
	var directions := ActorMotionCatalog.DIRECTIONS
	if not _check(plan is Dictionary and plan.frames.size() == directions.size(),
			"O ensaio reúne as oito vistas com registros próprios."):
		return false
	var atlas_path := directory + str(plan.path)
	var sheet := Image.load_from_file(atlas_path)
	if not _check(sheet != null and sheet.get_size() == Vector2i(512, 64),
			"A folha de repouso contém oito células de 64 px."):
		return false
	var idle := {}
	var used_frames := {}
	for heading: String in directions:
		var tile: Dictionary = plan.frames.get(heading, {})
		if not _check(not tile.is_empty(), "A vista está registrada. " + heading):
			return false
		var xywh: Array = tile.rect
		var region := Rect2i(xywh[0], xywh[1], xywh[2], xywh[3])
		var source := sheet.get_region(region)
		var alpha := source.get_used_rect()
		var key := source.get_data().hex_encode()
		if not _check(alpha.position.y == 12 and alpha.size.y == 48 and Vector2(tile.pivot[0], tile.pivot[1]) == Vector2(32, 60)
				and not used_frames.has(key), "A vista tem desenho próprio, mesma altura e mesmo pivô. " + heading):
			return false
		used_frames[key] = true
		idle[heading] = {"frames": [{"rect": tile.rect, "pivot": tile.pivot, "path": atlas_path}]}
	var original := ActorMotionCatalog.visual("celia")
	var original_state: Dictionary = scene.npc_states.celia
	var candidate := original.duplicate(true)
	candidate["scale_height"] = 48
	candidate.get_or_add("states", {})["idle"] = idle
	scene.art.textures[atlas_path] = ImageTexture.create_from_image(sheet)
	var passed := true
	for index: int in directions.size():
		passed = await _observe_celia_idle(driver, index, directions[index], candidate, atlas_path)
		if not passed:
			break
	if original.is_empty():
		ActorMotionCatalog._data.erase("celia")
	else:
		ActorMotionCatalog._data["celia"] = original
	scene.art.textures.erase(atlas_path)
	scene.npc_states.celia = original_state
	return passed

func _observe_celia_idle(driver: Driver, index: int, heading: String, candidate: Dictionary, atlas_path: String) -> bool:
	var scene := driver.main
	var routines: RefCounted = scene._village_routines
	var start := Vector2(705, 800)
	var finish := (start + Vector2.from_angle(PI / 2.0 - index * PI / 4.0) * 42.0).round()
	var path: PackedVector2Array = routines.navigation.town.route(start, finish)
	if not _check(path == PackedVector2Array([start, finish]), "O rumo tem um segmento livre na praça. " + heading):
		return false
	var goal := {"area": "town", "key": "celia_idle_family", "target": finish, "label": "Parada na praça"}
	var state: Dictionary = routines.restore("celia", goal, {"day": 1, "area": "town", "x": start.x, "y": start.y}, 1)
	scene.npc_states.celia = state
	for frame: int in range(90):
		routines.step(state, goal, driver.dt, "town", scene.hero)
		if not state.moving:
			break
	if not _check(not state.moving and state.pos.distance_to(finish) < 0.1
			and scene.actor_direction(state.facing) == heading, "O movimento termina na direção analisada. " + heading):
		return false
	ActorMotionCatalog._data["celia"] = candidate
	for frame: int in range(60):
		routines.step(state, goal, driver.dt, "town", scene.hero)
		var look: String = scene.actor_direction(state.facing)
		var idle := ActorMotionCatalog.sample("celia", "idle", look, float(state.idle_time))
		if not _check(not state.moving and state.pos.distance_to(finish) < 0.1 and look == heading
				and idle.get("state") == "idle" and idle.get("path") == atlas_path
				and idle.get("rect") == Rect2(index * 64, 0, 64, 64) and idle.get("pivot") == Vector2(32, 60),
				"O desenho permanece na direção e no ponto de apoio corretos após parar. " + heading):
			return false
	scene.queue_redraw()
	print("Repouso %s | posição %s | pixel %s | 60 atualizações" % [
		heading, finish, (root.get_canvas_transform() * finish).round(),
	])
	return await _capture("repouso_" + heading)



func _walk_celia_se_pilot(driver: Driver) -> bool:
	var scene := driver.main
	if not await driver.travel("town") or not await driver.walk_to(Vector2(578, 770)):
		return false
	var reference := "res://docs/evidence/e3_bl025_celia_diagonal01/"
	var args := OS.get_cmdline_user_args()
	var diagonal_ground := "--celia-se-ground" in args
	var diagonal_ref := reference + "sudeste_sola02/"
	var atlas_path := diagonal_ref + "celia_sudeste_atlas.png" if diagonal_ground else reference + "celia_se_piloto_atlas.png"
	var plan: Variant = JSON.parse_string(FileAccess.get_file_as_string(reference + "registro_piloto_se.json"))
	var sheet := Image.load_from_file(atlas_path)
	var diagonal_count := 30 if diagonal_ground else 4
	if not _check(plan is Dictionary and sheet != null and sheet.get_size() == Vector2i(diagonal_count * 64, 64)
			and not ActorMotionCatalog.has_clip("celia", "walk", "down_right"),
			"A folha isolada abre e a diagonal ainda pertence ao ensaio."):
		return false
	var rest_path: String = reference + str(plan.idle.name)
	var rest_image := Image.load_from_file(rest_path)
	if not _check(rest_image != null and rest_image.get_size() == Vector2i(64, 64)
			and not ActorMotionCatalog.has_clip("celia", "idle", "down_right"),
			"O repouso SE pertence ao mesmo ensaio isolado."):
		return false
	var support_revision := "--celia-east-support" in args
	var ground_revision := diagonal_ground or "--celia-east-ground" in args
	var include_east := ground_revision or support_revision or "--celia-east" in args
	var east_ref := reference + ("leste_apoio01/" if support_revision else "caminhada_leste01/")
	if ground_revision:
		east_ref = reference + "leste_sola02/"
	var east_path := east_ref + "celia_leste_atlas.png"
	var east_idle_path := reference + "referencia_leste01/celia_leste_repouso.png"
	var east_atlas: Image
	var east_idle: Image
	var east_frames: Array[Dictionary] = []
	var east_phases: Array = []
	var support_sole_x: Array = []
	if include_east:
		east_atlas = Image.load_from_file(east_path)
		east_idle = Image.load_from_file(east_idle_path)
		var east_plan: Variant = JSON.parse_string(FileAccess.get_file_as_string(east_ref + "registro.json"))
		var count := 5 if support_revision else 4
		if ground_revision:
			count = 30
		if not _check(east_plan is Dictionary and east_plan.frames.size() == count
				and east_atlas != null and east_atlas.get_size() == Vector2i(count * 64, 64)
				and east_idle != null and east_idle.get_size() == Vector2i(64, 64),
				"A folha leste e a pose de repouso respeitam o registro."):
			return false
		if support_revision or ground_revision:
			east_phases = east_plan.get("phase_starts", [])
			if not _check(east_phases.size() == count, "A cadência tem uma entrada para cada pose leste."):
				return false
		if support_revision:
			support_sole_x = east_plan.get("stance_b_sole_x", [])
			if not _check(support_sole_x.size() == 3,
					"Os marcos e as três amostras da sola B estão registrados."):
				return false
		for cell: Dictionary in east_plan.frames:
			east_frames.append({"rect": cell.rect, "pivot": cell.pivot, "path": east_path})
	var diagonal_plan: Dictionary = {}
	if diagonal_ground:
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(diagonal_ref + "registro.json"))
		if not _check(parsed is Dictionary and parsed.frames.size() == diagonal_count
				and parsed.phase_starts.size() == diagonal_count, "O sudeste tem uma fase e um pivô por pose."):
			return false
		diagonal_plan = parsed
	var old_catalog := ActorMotionCatalog.visual("celia")
	var old_state: Dictionary = scene.npc_states.celia
	var frames: Array[Dictionary] = []
	var source_frames: Array = diagonal_plan.frames if diagonal_ground else plan.frames
	for frame: Dictionary in source_frames:
		frames.append({"rect":frame.rect, "pivot":frame.pivot, "path":atlas_path})
	scene.art.textures[atlas_path] = ImageTexture.create_from_image(sheet)
	scene.art.textures[rest_path] = ImageTexture.create_from_image(rest_image)
	var idle_frame: Dictionary = {"rect": plan.idle.rect, "pivot": plan.idle.pivot, "path": rest_path}
	var diagnostic := old_catalog.duplicate(true)
	var states: Dictionary = diagnostic.get_or_add("states", {})
	var walking: Dictionary = states.get_or_add("walk", {})
	var resting: Dictionary = states.get_or_add("idle", {})
	walking["down_right"] = {"frames": frames}
	if diagonal_ground:
		walking.down_right["phase_starts"] = diagonal_plan.phase_starts
	resting["down_right"] = {"frames": [idle_frame]}
	if include_east:
		scene.art.textures[east_path] = ImageTexture.create_from_image(east_atlas)
		scene.art.textures[east_idle_path] = ImageTexture.create_from_image(east_idle)
		walking["right"] = {"frames": east_frames}
		if not east_phases.is_empty():
			walking.right["phase_starts"] = east_phases
		resting["right"] = {"frames": [{"rect": [0, 0, 64, 64], "pivot": [32, 60], "path": east_idle_path}]}
	diagnostic["scale_height"] = 48
	ActorMotionCatalog._data["celia"] = diagnostic
	var tested := await _check_celia_controller(driver)
	if tested:
		tested = await _check_celia_turns(driver, east_path if include_east else "", support_sole_x, atlas_path)
	if tested and ground_revision:
		tested = await _check_celia_continuous_support(driver, "right", east_atlas)
	if tested and diagonal_ground:
		tested = await _check_celia_continuous_support(driver, "down_right", sheet, diagonal_plan)
	if old_catalog.is_empty():
		ActorMotionCatalog._data.erase("celia")
	else:
		ActorMotionCatalog._data["celia"] = old_catalog
	scene.art.textures.erase(atlas_path)
	scene.art.textures.erase(rest_path)
	if include_east:
		scene.art.textures.erase(east_path)
		scene.art.textures.erase(east_idle_path)
	scene.npc_states.celia = old_state
	return tested

func _check_celia_controller(driver: Driver) -> bool:
	var scene := driver.main
	var routes: RefCounted = scene._village_routines
	var start := Vector2(673, 754)
	var finish := Vector2(739, 820)
	var goal := {"area":"town", "key":"pilot_se", "target":finish, "label":"Caminhada diurna"}
	var path: PackedVector2Array = routes.navigation.town.route(start, finish)
	if not _check(path == PackedVector2Array([start, finish]), "O trecho diagnóstico permite caminhar na diagonal contínua."):
		return false
	var state: Dictionary = routes.restore("celia", goal, {"day":1, "area":"town", "x":start.x, "y":start.y}, 1)
	scene.npc_states.celia = state
	var observed: Array[int] = []
	var maximum_step := 0.0
	for tick: int in range(180):
		var previous: Vector2 = state.pos
		routes.step(state, goal, driver.dt, "town", scene.hero)
		maximum_step = maxf(maximum_step, previous.distance_to(state.pos))
		if not state.moving:
			break
		var heading: String = scene.actor_direction(state.facing)
		var sample := ActorMotionCatalog.sample("celia", "walk", heading, float(state.time))
		if not _check(heading == "down_right" and not sample.is_empty() and sample.pivot == Vector2(32, 60),
				"O controlador usa a vista e os pivôs registrados."):
			return false
		var frame: int = sample.frame
		if observed.is_empty() or observed[-1] != frame:
			observed.append(frame)
			if observed.size() <= 4:
				scene.queue_redraw()
				if not await _capture("quadro_%d" % frame):
					return false
	var sequence: Array[int] = []
	var frame_count := ActorMotionCatalog.frame_count("celia", "walk", "down_right")
	for index: int in frame_count * 2:
		sequence.append(index % frame_count)
	if not _check(observed.size() >= sequence.size() and observed.slice(0, sequence.size()) == sequence
			and not state.moving and state.pos.distance_to(finish) < 0.1 and maximum_step < 0.80,
			"Dois ciclos completos alternam os quadros e terminam no destino. Sequência %s." % [observed]):
		return false
	for tick: int in range(60):
		routes.step(state, goal, driver.dt, "town", scene.hero)
		var heading: String = scene.actor_direction(state.facing)
		var rest := ActorMotionCatalog.sample("celia", "idle", heading, state.idle_time)
		if not _check(not state.moving and state.pos.distance_to(finish) < 0.1 and heading == "down_right"
				and rest.get("state") == "idle" and rest.get("pivot") == Vector2(32, 60)
				and str(rest.get("path", "")).ends_with("celia_se_repouso.png"),
				"A parada mantém a diagonal e o pivô ao longo do repouso."):
			return false
	scene.queue_redraw()
	return await _capture("repouso_sudeste")

func _check_celia_turns(driver: Driver, east_path: String, support_sole_x: Array, diagonal_path: String) -> bool:
	var scene := driver.main
	var routines: RefCounted = scene._village_routines
	var points := [Vector2(627, 754), Vector2(673, 754), Vector2(739, 820), Vector2(739, 866)]
	var headings := ["right", "down_right", "down"]
	var start: Vector2 = points[0]
	var state: Dictionary = routines.restore("celia", {"area": "town", "target": start, "label": "Caminhada pela praça"}, {}, 1)
	scene.npc_states.celia = state
	var east_frames := {}
	for leg: int in headings.size():
		var target: Vector2 = points[leg + 1]
		var goal := {"area": "town", "key": "pilot_turn_%d" % leg, "target": target, "label": "Caminhada pela praça"}
		var path: PackedVector2Array = routines.navigation.town.route(points[leg], target)
		if not _check(path == PackedVector2Array([points[leg], target]), "O trecho %s tem rota retilínea na praça." % headings[leg]):
			return false
		for tick: int in 150:
			var last: Vector2 = state.pos
			var phase_before: float = state.time
			routines.step(state, goal, driver.dt, "town", scene.hero)
			var feet: Vector2 = state.pos
			if not _check(state.moving and feet.distance_to(last) < 0.80 and float(state.time) > phase_before
					and scene.actor_direction(state.facing) == headings[leg],
					"Na vista %s a rotina conserva fase e velocidade durante a virada." % headings[leg]):
				return false
			if leg == 1:
				var frame := ActorMotionCatalog.sample("celia", "walk", "down_right", state.time)
				if not _check(frame.get("path") == diagonal_path and frame.get("pivot") == Vector2(32, 60),
						"A virada usa o desenho sudeste registrado sem alterar o pivô."):
					return false
			if leg == 0 and not east_path.is_empty():
				if not support_sole_x.is_empty() and not capture_dir.is_empty() and tick % 2 == 0 and state.time < 1.0:
					scene.queue_redraw()
					if not await _capture("ciclo_leste_%03d" % tick):
						return false
				var frame := ActorMotionCatalog.sample("celia", "walk", "right", state.time)
				if not _check(frame.get("state") == "walk" and frame.get("path") == east_path
						and frame.get("pivot") == Vector2(32, 60), "A passada leste usa seu próprio desenho e pivô."):
					return false
				var index: int = frame.frame
				if not east_frames.has(index):
					east_frames[index] = feet.x
					scene.queue_redraw()
					print("Quadro leste %d | posição %s | pixel %s" % [index, feet, (root.get_canvas_transform() * feet).round()])
					if (ActorMotionCatalog.frame_count("celia", "walk", "right") < 30 or index in [0, 6, 15, 25]) \
							and not await _capture("passo_leste_%d" % index):
						return false
			var first_step := tick == 0
			var last_step := feet.distance_to(target) < 0.001
			if first_step or last_step:
				scene.queue_redraw()
				var suffix := "entrada" if first_step else "saida"
				print("Célia %s %s | posição %s | pixel %s | fase %.3f" % [headings[leg], suffix, feet, (root.get_canvas_transform() * feet).round(), fposmod(float(state.time), 1.0)])
				if not await _capture("virada_%s_%s" % [headings[leg], suffix]):
					return false
			if last_step:
				break
		if not _check(state.pos.distance_to(target) < 0.001, "A sequência chega ao fim do trecho " + headings[leg]):
			return false
	if east_path.is_empty():
		return true
	var expected_frames := ActorMotionCatalog.frame_count("celia", "walk", "right")
	if not _check(east_frames.size() == expected_frames, "A caminhada leste apresenta todos os quadros antes da virada."):
		return false
	if support_sole_x.is_empty():
		return true
	var contact: float = float(east_frames[2]) + float(support_sole_x[0])
	for index: int in [3, 4]:
		var offset := float(east_frames[index]) + float(support_sole_x[index - 2]) - contact
		print("Apoio B quadro %d | desvio %.3f px" % [index, offset])
		if not _check(absf(offset) < 0.80, "A sola B fica na mesma posição nas três entradas de quadro."):
			return false
	return true

func _celia_sole_centers(atlas: Image, plan: Dictionary) -> Array[Vector2]:
	var result: Array[Vector2] = []
	if plan.is_empty():
		for index: int in 30:
			var pixels := PackedInt32Array()
			for x: int in 64:
				if atlas.get_pixel(index * 64 + x, 59).a > 0.5:
					pixels.append(x)
			if not _check(pixels.size() == 8 and pixels[-1] - pixels[0] == 7,
					"Cada quadro leste tem uma sola contínua."):
				return []
			result.append(Vector2((float(pixels[0]) + float(pixels[-1])) * 0.5, 59))
		return result
	var rgba: Array = plan.sole_outline_rgba
	var outline := Color8(rgba[0], rgba[1], rgba[2], rgba[3])
	var visible_frames := 0
	for index: int in plan.frames.size():
		var source: Dictionary = plan.frames[index]
		var sole: Array = source.sole_pixels
		if not _check(sole.size() == int(plan.get("sole_span", 4)), "Cada quadro tem a largura de apoio registrada."):
			return []
		var visible: Array = []
		for point: Array in sole:
			if atlas.get_pixel(index * 64 + int(point[0]), int(point[1])) == outline:
				visible.append(point)
		if not _check(visible == source.visible_sole_pixels, "O atlas preserva a oclusão da sola pelo avental."):
			return []
		visible_frames += int(not visible.is_empty())
		result.append(Vector2((float(sole[0][0]) + float(sole[-1][0])) * 0.5, float(sole[0][1])))
	print("Sola visível em %d de %d desenhos." % [visible_frames, result.size()])
	return result if _check(visible_frames >= int(plan.get("minimum_visible_frames", 25)), "A maior parte da silhueta mostra o apoio sob o avental.") else []

func _check_celia_continuous_support(driver: Driver, heading: String, atlas: Image, plan: Dictionary = {}) -> bool:
	var scene := driver.main
	var routines: RefCounted = scene._village_routines
	var routes := {
		"right": {"start": Vector2(627, 754), "finish": Vector2(715, 754), "label": "Leste", "photo": "solo"},
		"down_right": {"start": Vector2(673, 754), "finish": Vector2(739, 820), "label": "Sudeste", "photo": "solo_sudeste"},
		"up": {"start": Vector2(705, 843), "finish": Vector2(705, 760), "label": "Norte", "photo": "solo_norte"},
		"up_right": {"start": Vector2(674, 831), "finish": Vector2(737, 768), "label": "Nordeste", "photo": "solo_nordeste"},
		"up_left": {"start": Vector2(735, 830), "finish": Vector2(670, 765), "label": "Noroeste", "photo": "solo_noroeste"},
		"down": {"start": Vector2(705, 758), "finish": Vector2(705, 842), "label": "Sul", "photo": "solo_sul"},
		"down_left": {"start": Vector2(735, 770), "finish": Vector2(674, 831), "label": "Sudoeste", "photo": "solo_sudoeste"},
		"left": {"start": Vector2(747, 800), "finish": Vector2(663, 800), "label": "Oeste", "photo": "solo_oeste"},
	}
	var route: Dictionary = routes[heading]
	var start: Vector2 = route.start
	var finish: Vector2 = route.finish
	var path: PackedVector2Array = routines.navigation.town.route(start, finish)
	if not _check(path == PackedVector2Array([start, finish]), "A praça tem espaço para duas passadas na vista " + heading):
		return false
	var args := OS.get_cmdline_user_args()
	var photo_interval := 5 if "--celia-walk-family" in args or "--celia-turn-lock" in args else 1
	var soles := _celia_sole_centers(atlas, plan)
	if soles.size() != 30:
		return false
	var goal := {"area": "town", "key": "celia_continuous_support", "target": finish, "label": "Caminhada pela praça"}
	for rate: int in [30, 60, 144]:
		var state: Dictionary = routines.restore("celia", goal, {"day": 1, "area": "town", "x": start.x, "y": start.y}, 1)
		scene.npc_states.celia = state
		var stance_min := {}
		var stance_max := {}
		var last_frame := -1
		var last_cycle := -1
		var seams := 0
		var samples := 0
		for tick: int in range(rate * 2):
			routines.step(state, goal, 1.0 / rate, "town", scene.hero)
			if float(state.distance) >= 60.0:
				break
			var frame := ActorMotionCatalog.sample("celia", "walk", heading, state.time)
			var index: int = frame.frame
			var cycle := floori(float(state.time))
			var stance := cycle * 2 + int(index >= 15)
			if not _check(state.moving and scene.actor_direction(state.facing) == heading and frame.pivot == Vector2(32, 60),
					"A marcha usa a vista esperada e o mesmo pivô."):
				return false
			var sole := (Vector2(state.pos) - Vector2(frame.pivot)).round() + soles[index]
			stance_min[stance] = (stance_min.get(stance, sole) as Vector2).min(sole)
			stance_max[stance] = (stance_max.get(stance, sole) as Vector2).max(sole)
			if last_frame >= 0:
				var advance := (cycle - last_cycle) * 30 + index - last_frame
				if not _check(advance >= 0 and advance <= ceili(44.0 / rate),
						"A fase percorre as poses em ordem durante a emenda."):
					return false
				if cycle > last_cycle:
					seams += 1
			last_frame = index
			last_cycle = cycle
			samples += 1
			if rate == 60 and tick < 43 and tick % photo_interval == 0 and not capture_dir.is_empty():
				scene.queue_redraw()
				if tick == 0:
					print("Início %s | pixel %s" % [route.label, (root.get_canvas_transform() * Vector2(state.pos)).round()])
				if not await _capture("%s_%03d" % [route.photo, tick]):
					return false
		var maximum_drift := Vector2.ZERO
		for stance: int in stance_min:
			maximum_drift = maximum_drift.max(Vector2(stance_max[stance] - stance_min[stance]))
		print("%s %d Hz | %d amostras | %d apoios | %d emenda | oscilação máxima X %.2f px Y %.2f px" % [
			route.label, rate, samples, stance_min.size(), seams, maximum_drift.x, maximum_drift.y,
		])
		if not _check(stance_min.size() == 4 and seams == 1 and maximum_drift.x <= 1.01 and maximum_drift.y <= 1.01,
				"Os quatro apoios mantêm a base no chão durante a passada, incluindo as amostras entre trocas."):
			return false
	return true


func _walk_conservatory(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	if not await driver.travel("grove") or not await driver.walk_to(FloraShop.SILL + Vector2(54, 74)):
		return false
	var entrance := _portal_named(world, "enter_" + FloraShop.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and scene.npc_states.flora.area == "grove", "A porta abre pelo batente e Flora começa nos canteiros."):
		return false
	if not await _capture("01_exterior"):
		return false
	game.minutes = 556.0
	if not await _observe_resident_crossing(driver, "flora", entrance):
		return false
	if not await driver.walk_to(entrance.trigger.get_center()):
		return false
	if not _check(world.region == FloraShop.AREA and scene.ui.location_label.text == "Viveiro de Verdelume",
			"Atravessar a fachada abre a estufa no mesmo ponto previsto para Flora."):
		return false
	var behind := FloraShop.BENCH_FOOT - Vector2(0, 49)
	if not _check(world.walkable(behind) and world.walkable(FloraShop.POTTING_STATION)
			and not world.walkable(FloraShop.BENCH_FOOT - Vector2(0, 12)),
			"A bancada mantém o apoio físico e deixa o corredor traseiro livre."):
		return false
	if not await driver.walk_to(behind) or not await _capture("02a_contorno_da_bancada"):
		return false
	if not await driver.walk_to(Vector2(530, 446)):
		return false
	await driver.advance(4.5)
	if not _check(scene.npc_states.flora.pos.distance_to(FloraShop.POTTING_STATION) < 1.0,
			"Flora alcança a bancada sem atravessar os móveis.") or not await _capture("02_estufa"):
		return false
	if not await _observe_resident_work(driver, "flora", FloraShop.POTTING_STATION):
		return false

	if not await _speak_to_resident(driver, "flora"):
		return false
	driver.step()
	if not _check(_panel_contains(scene, "cor aos jardins") and scene.resident_work.pose("flora").is_empty()
			and not game.flag(Story.request_flag(FloraShop.REQUEST_ID)),
			"Flora interrompe o trabalho e apresenta a oferta sem iniciar o pedido."):
		return false
	if not await _observe_village_portrait(driver, "flora", "flower", "viveiro", "Pedidos deste morador"):
		return false
	if not await driver.activate_button("Pedidos deste morador"):
		return false
	if not _check(not game.flag(Story.request_flag("s11")), "Consultar Flora preserva o pedido como oferta."):
		return false
	if not await driver.activate_button("Aceitar · Cores de volta") or not await driver.activate_button("Voltar"):
		return false
	if not _check(_panel_contains(scene, "Separei os vasos"), "A conversa volta com a orientação do pedido aceito."):
		return false
	if not await driver.activate_button("Ver mercadorias e serviços"):
		return false
	var money: int = game.money
	if not await driver.activate_button("1 × Semente de cenoura — 18 ouros") or not await driver.activate_button("Até logo"):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Verdelume"), "O mapa associa a estufa à região correta.") or not await _resume_from_map(driver):
		return false
	if not await driver.walk_to(Vector2(544, 427)):
		return false
	if not _check(world.region == FloraShop.AREA and scene.npc_states.flora.area == FloraShop.AREA
			and game.money == money - 18 and game.count("seed_carrot") == 1 and game.flag(Story.request_flag("s11")),
			"Continuar preserva a estufa, Flora, a compra e o aceite explícito."):
		return false
	if not await _review_resident_family(driver, "flora", Vector2(518, 469)):
		return false

	var exit := _portal_named(world, "exit_" + FloraShop.AREA)
	game.minutes = 705.0
	if not await _observe_resident_crossing(driver, "flora", exit) or not await driver.walk_to(exit.trigger.get_center()):
		return false
	if not _check(world.region == "grove" and scene.hero.distance_to(exit.arrival) < 5.0, "A saída devolve aos canteiros."):
		return false
	if not await driver.walk_to(Vector2(384, 752)):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Santuário das Folhas") and _panel_contains(scene, "O mecanismo repousa"),
			"O santuário está acessível pela trilha e conserva seu requisito narrativo."):
		return false
	if not await _capture("03_santuario") or not await driver.activate_button("Voltar"):
		return false

	if not await _gather_resources(driver, "flower", 5, ["grove", "forest"]) or not await driver.travel("grove"):
		return false
	game.minutes = 600.0
	if scene.npc_states.flora.area == "grove":
		if not await driver.walk_to(FloraShop.SILL + Vector2(54, 74)):
			return false
		if scene.npc_states.flora.area == "grove" and not await _observe_resident_crossing(driver, "flora", entrance):
			return false
	if not await driver.walk_to(entrance.trigger.get_center()):
		return false
	if not await _speak_to_resident(driver, "flora"):
		return false
	if not _check(_panel_contains(scene, "Essas cinco servem") and game.count("flower") == 5,
			"Flora reconhece a coleta e aguarda a entrega escolhida pelo jogador."):
		return false
	if not await driver.activate_button("Pedidos deste morador") or not await driver.activate_button("Entregar a Flora"):
		return false
	if not _check(game.completed_sides.get("s11", false) and game.reward_receipts.has("side:s11")
			and game.money == money - 18 + 160 and game.count("flower") == 0,
			"Entregar as cinco flores conclui o pedido, consome os materiais e paga uma vez."):
		return false
	if not await _capture("04_entrega_das_flores") or not await driver.activate_button("Voltar"):
		return false
	if not _check(_panel_contains(scene, "já estão aqui na estufa"), "Flora explica o destino das flores entregues."):
		return false
	if not await _capture("04a_fala_apos_entrega") or not await driver.activate_button("Até logo"):
		return false
	if not await driver.walk_to(Vector2(544, 425)):
		return false
	game.minutes = 705.0
	if not await _observe_resident_crossing(driver, "flora", exit) or not await driver.walk_to(exit.trigger.get_center()):
		return false
	if not await driver.walk_to(FloraShop.SILL + Vector2(54, 74)):
		return false
	for _night: int in range(3):
		game.sleep_day()
	game.minutes = 705.0
	if not _check(game.is_raining() and game.last_save_result.get("success", false),
			"A nova data chuvosa preserva o pedido concluído no calendário."):
		return false
	if not await _observe_resident_crossing(driver, "flora", entrance) or not await _capture("05_abrigo_na_chuva"):
		return false
	if not await driver.cross_portal(entrance) or not await driver.walk_to(Vector2(531, 430)):
		return false
	await driver.advance(4.5)
	if not await _observe_resident_work(driver, "flora", FloraShop.POTTING_STATION):
		return false
	if not await _speak_to_resident(driver, "flora") or not _check(_panel_contains(scene, "já estão aqui na estufa"),
			"O próximo turno retoma o trabalho e conserva a conclusão no diálogo."):
		return false
	if not await driver.activate_button("Até logo") or not await driver.cross_portal(exit):
		return false
	if not await driver.travel("town"):
		return false
	return _check(game.last_save_result.get("success", false) and game.reward_receipts.has("side:s11"),
		"Voltar a Lunavale mantém a compra e o recibo da entrega.")

func _walk_mining_station(driver: Driver) -> bool:
	var scene := driver.main
	var world: Node = scene.world
	var game := root.get_node("Game")
	var approach := Vector2(570, 517)
	if not await driver.travel("stone") or not await driver.walk_to(approach):
		return false
	var entrance := _portal_named(world, "enter_" + OtavioStation.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and scene.npc_states.otavio.area == "stone", "O posto abre pelo batente e Otávio começa no pátio."):
		return false
	if not _check(not _find_handrail(world), "A passagem aguarda o corrimão no início da jornada."):
		return false
	if not await _capture("01_fachada"):
		return false
	game.minutes = 555.0
	if not await _observe_resident_crossing(driver, "otavio", entrance) or not await driver.cross_portal(entrance):
		return false
	if not _check(world.region == OtavioStation.AREA and scene.ui.location_label.text == "Posto dos Mineiros",
			"Caminhar pela porta abre o posto de Pedra Clara."):
		return false
	var behind := OtavioStation.DESK_FOOT - Vector2(0, 49)
	if not _check(world.walkable(behind) and not world.walkable(OtavioStation.DESK_FOOT - Vector2(0, 10)),
			"Há passagem atrás da mesa e contato físico nos apoios."):
		return false
	if not await driver.walk_to(behind) or not await driver.walk_to(OtavioStation.LEDGER_APPROACH):
		return false
	await driver.advance(2.0)
	if not await _capture("02_posto") or not await _observe_resident_work(driver, "otavio", OtavioStation.WORK_STATION):
		return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene, "Rony, em Brejo Manso") and _panel_contains(scene, "elevador")
			and not game.flag("talk_rony"), "O livro orienta o acesso e preserva a etapa de Rony."):
		return false
	if not await _capture("03_livro_fechada") or not await driver.activate_button("Fechar o livro"):
		return false
	if not await _speak_to_resident(driver, "otavio") or not await _observe_village_portrait(
			driver, "otavio", "survey", "posto", "Consultar o livro da Aurora"):
		return false
	if not await driver.activate_button("Consultar o livro da Aurora") or not _check(
			_panel_contains(scene, "A entrada está fechada") and not game.flag("talk_rony")
			and not game.flag(Story.request_flag(OtavioStation.REQUEST_ID)),
			"Consultar Otávio mantém o encontro com Rony e o pedido como escolhas separadas."):
		return false
	if not await driver.activate_button("Fechar o livro") or not await _speak_to_resident(driver, "otavio"):
		return false
	if not await driver.activate_button("Pedidos deste morador") or not await driver.activate_button("Aceitar · Corrimão primeiro"):
		return false
	if not await driver.activate_button("Voltar") or not await driver.activate_button("Até logo"):
		return false
	if not await _review_resident_family(driver, "otavio", Vector2(562, 460)):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Pedra Clara") and _panel_contains(scene, "posto fica a oeste"), "O mapa situa o posto perto do guincho."):
		return false
	if not await _resume_from_map(driver) or not await driver.walk_to(Vector2(395, 475)):
		return false
	var request := OtavioStation.REQUEST_ID
	if not _check(world.region == OtavioStation.AREA and scene.npc_states.otavio.area == OtavioStation.AREA
			and game.flag(Story.request_flag(request)) and not game.reward_receipts.has("side:" + request),
			"Continuar preserva a posição, Otávio e o pedido ainda pendente."):
		return false
	var exit := _portal_named(world, "exit_" + OtavioStation.AREA)
	game.minutes = 705.0
	if not await _observe_resident_crossing(driver, "otavio", exit) or not await driver.cross_portal(exit):
		return false
	if not _check(world.region == "stone" and scene.hero.distance_to(exit.arrival) < 5.0,
			"A saída devolve os pés à frente da fachada correta."):
		return false
	if not await _gather_resources(driver, "wood", 12, ["stone", "forest", "farm"]) or not await driver.travel("stone"):
		return false
	if not await driver.walk_to(approach):
		return false
	var outdoor_handover := "--outdoor-handover" in OS.get_cmdline_user_args()
	if outdoor_handover:
		game.minutes = 705.0
		if scene.npc_states.otavio.area == OtavioStation.AREA and not await _observe_resident_crossing(driver, "otavio", exit):
			return false
	else:
		game.minutes = 580.0
		if scene.npc_states.otavio.area == "stone" and not await _observe_resident_crossing(driver, "otavio", entrance):
			return false
		if not await driver.cross_portal(entrance):
			return false
	if not await driver.approach_npc("otavio"):
		return false
	await driver.tap_key(KEY_E)
	var money_before: int = game.money
	if not await driver.activate_button("Pedidos deste morador") or not await driver.activate_button("Entregar a Otávio"):
		return false
	if not _check(game.completed_sides.get(request, false) and game.reward_receipts.has("side:" + request)
			and game.money == money_before + 160 and game.count("wood") == 0,
			"A entrega de doze madeiras paga 160 ouros uma vez."):
		return false
	var route_world: Node2D = scene._village_routines.geometry.get("stone")
	if not _check(is_instance_valid(route_world) and not route_world.walkable(OtavioStation.RAIL_FOOT),
			"As rotas dos moradores incorporam a base do corrimão quando a entrega conclui."):
		return false
	if not await _capture("04_conclusao"):
		return false
	if outdoor_handover:
		if not await driver.activate_button("Voltar ao mundo"):
			return false
	else:
		if not await driver.activate_button("Voltar") or not _check(_panel_contains(scene, "O corrimão ficou firme"),
				"Otávio comenta a instalação depois da entrega.") or not await driver.activate_button("Até logo"):
			return false
	if outdoor_handover:
		if not _check(world.region == "stone" and _find_handrail(world), "Entregar no pátio instala o corrimão na hora."):
			return false
	elif not await driver.cross_portal(exit):
		return false
	if not await driver.walk_to(Vector2(584, 472)):
		return false
	if not _check(_find_handrail(world) and not world.walkable(OtavioStation.RAIL_FOOT)
			and world.walkable(OtavioStation.RAIL_FOOT - Vector2(0, 32))
			and world.walkable(Vector2(584, 472)), "O corrimão aparece com base sólida e passagem livre ao lado."):
		return false
	if not await _capture("05_corrimao_instalado"):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):
		return false
	return _check(world.region == "stone" and _find_handrail(world) and game.reward_receipts.has("side:" + request),
		"A recarga preserva o corrimão e o recibo do pedido.")

func _walk_rony_escort(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	# The meeting itself, escort choice, crossings and entrance use normal controls.
	game.quest_index = 3
	game.minutes = 472.0
	if not await driver.travel("marsh") or not await _speak_to_resident(driver, "rony"):
		return false
	var guide: Dictionary = scene.npc_states.rony
	if not _check(game.flag("talk_rony") and not RonyEscort.active(game)
			and _has_enabled_dialogue_button(scene.ui.panel, "Pedir que Rony mostre o caminho"),
			"A primeira conversa oferece a caminhada sem iniciar sozinha."):
		return false
	var inventory: Dictionary = JSON.parse_string(JSON.stringify(game.inventory))
	if not await _capture("01_convite") or not await driver.activate_button("Pedir que Rony mostre o caminho"):
		return false
	if not await _speak_to_resident(driver, "rony") or not await driver.activate_button("Seguir por conta própria"):
		return false
	if not _check(not RonyEscort.active(game) and game.flag("talk_rony") and JSON.parse_string(JSON.stringify(game.inventory)) == inventory,
			"Desistir mantém a entrada liberada e a mochila."):
		return false
	if not await _speak_to_resident(driver, "rony") or not await driver.activate_button("Pedir que Rony mostre o caminho"):
		return false
	var walked: float = 0.0
	var initial: Vector2 = guide.pos
	for index in range(20):
		await driver.advance(0.1)
		if guide.moving and guide.area == "marsh":
			walked = Vector2(guide.pos).distance_to(initial)
			if walked > 62 and Vector2(guide.pos).distance_to(scene.hero) > 55:
				break
	if not _check(walked > 62 and guide.moving and RonyEscort.active(game),
			"Rony usa a animação de andar ao tomar a frente no Brejo."):
		return false
	if not await _capture("02_andando_no_brejo"):
		return false
	await driver.advance(5.0)
	var paused: Vector2 = guide.pos
	if not _check((guide.area != world.region or guide.routine_key == "escort_wait") and not guide.moving,
			"Rony espera quando o jogador fica para trás."):
		return false
	await driver.advance(1.0)
	if not _check(guide.pos == paused, "Esperar mantém a posição."):
		return false

	for area: String in ["forest", "town", "stone"]:
		if not await driver.travel(area) or not await _rony_reaches_area(driver, area):
			return false
		await driver.advance(0.76)
		if not await _capture("03_estrada_" + area):
			return false
		if area in ["forest", "stone"]:
			await driver.tap_key(KEY_M)
			var position: Vector2 = scene.npc_states.rony.pos
			if not _check(game.save_game(), "É possível salvar com Rony a caminho em " + area):
				return false
			if not await _resume_from_map(driver):
				return false
			await driver.advance(0.10)
			var resumed: Dictionary = scene.npc_states.get("rony", {})
			if not _check(RonyEscort.active(game) and resumed.get("area") == area
					and Vector2(resumed.pos).distance_to(position) < 16.0,
					"Salvar e Continuar retoma Rony na mesma área e perto do ponto do caminho."):
				return false

	if not await driver.walk_to(RonyEscort.LOOKOUT + Vector2(0, 42)):
		return false
	for index in range(24):
		if RonyEscort.is_at_lookout(scene.npc_states.rony):
			break
		await driver.advance(0.5)
	if not _check(RonyEscort.is_at_lookout(scene.npc_states.rony), "Rony chega ao mirante junto aos trilhos."):
		return false
	if not await _speak_to_resident(driver, "rony") or not await driver.activate_button("Olhar a entrada com Rony"):
		return false
	if not _check(_panel_contains(scene, "lanterna fica acesa"), "Rony aponta a lanterna e a escadaria."):
		return false
	if not await _capture("04_a_boca_da_aurora") or not await driver.activate_button("Seguir pelos trilhos"):
		return false
	if not _check(game.flag(RonyEscort.SHOWN_ENTRANCE) and not RonyEscort.active(game)
			and game.last_save_result.get("success", false) and JSON.parse_string(JSON.stringify(game.inventory)) == inventory,
			"A orientação salva a chegada sem tomar itens ou concluir a incursão."):
		return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver) or not _check(game.flag(RonyEscort.SHOWN_ENTRANCE) and not RonyEscort.active(game),
			"Continuar conserva a orientação dada e a patrulha liberada."):
		return false
	if not await driver.cross_portal(_portal_named(world, "enter_mine")):
		return false
	await driver.advance(0.5)
	if not _check(world.region == "mine" and game.flag(Story.AURORA_ENTERED),
			"O jogador segue a orientação e atravessa a entrada a pé."):
		return false
	await driver.tap_key(KEY_M)
	var chart: Control = scene.ui.panel.find_child("DungeonChart", true, false)
	var surface := _portal_named(world, "mine_ascend")
	if not _check(chart != null and _panel_contains(scene, "Mina da Aurora") and surface.confirm_surface
			and chart.stairs.mine_ascend.cell == TileGrid.cell_at(surface.trigger.get_center()),
			"O mapa da Aurora marca a escadaria física que pede confirmação de retorno."):
		return false
	if not await _capture("05_planta_aurora"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	return await driver.cross_portal(_portal_named(world, "mine_ascend")) and world.region == "stone"

func _rony_reaches_area(driver: Driver, area: String) -> bool:
	var scene := driver.main
	for index in range(32):
		var reached: bool = scene.npc_states.rony.area == area
		if reached:
			return true
		await driver.advance(1.0)
	return _check(false, "Rony cruza fisicamente para " + area)

func _walk_rony_shelter(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var world: Node = scene.world
	if not await driver.travel("marsh") or not await driver.walk_to(Vector2(323, 546)):
		return false
	var entrance := _portal_named(world, "enter_" + RonyShelter.AREA)
	if not _check(not entrance.is_empty() and world.walkable(entrance.trigger.get_center())
			and scene.npc_states.rony.area == "marsh" and not game.flag("talk_rony"),
			"A entrada do abrigo usa o batente e Rony começa na patrulha."):
		return false
	if not _check(_portal_named(world, "enter_marsh_house").is_empty(),
			"O abrigo é acessível enquanto a Casa das Marés aguarda a adoção."):
		return false
	var route_world: Node2D = scene._village_routines.geometry.get("marsh")
	var landing := Marsh.DECK.get_center()
	if not _check(is_instance_valid(route_world) and not route_world.visual_terrain_renderer.is_valid()
			and route_world.water_at(landing) == world.water_at(landing)
			and route_world.walkable(landing) == world.walkable(landing),
			"Os trajetos usam a mesma margem e o mesmo píer sem rasterizar terreno invisível."):
		return false
	if not await _capture("01_chegada"):
		return false
	for _night: int in range(3):
		game.sleep_day()
	if not _check(game.is_raining() and game.last_save_result.get("success", false), "A chuva começa no calendário normal."):
		return false
	if not await _observe_resident_crossing(driver, "rony", entrance) or not await _capture("02_chuva"):
		return false
	if not await driver.cross_portal(entrance):
		return false
	if not _check(world.region == RonyShelter.AREA and scene.ui.location_label.text == "Abrigo de Rony",
			"O jogador atravessa a mesma porta que Rony."):
		return false
	var behind := RonyShelter.TABLE_FOOT - Vector2(0, 51)
	if not _check(world.walkable(behind) and world.walkable(RonyShelter.LOG_STATION)
			and not world.walkable(RonyShelter.TABLE_FOOT - Vector2(0, 15)),
			"A mesa tem apoio físico e corredores em ambos os lados."):
		return false
	if not await driver.walk_to(behind) or not await driver.walk_to(Vector2(477, 411)):
		return false
	await driver.advance(4.0)
	if not _check(scene.npc_states.rony.pos.distance_to(RonyShelter.LOG_STATION) < 1.0,
			"Rony anda da soleira até as anotações do abrigo.") or not await _capture("03_interior"):
		return false
	if not await _observe_resident_work(driver, "rony", RonyShelter.LOG_STATION):
		return false
	await driver.tap_key(KEY_M)
	if not _check(_panel_contains(scene, "Você está aqui · Abrigo de Rony")
			and _panel_contains(scene, "entrada oeste"), "O mapa localiza o abrigo perto da entrada do Brejo."):
		return false
	if not await _capture("04_mapa") or not await _resume_from_map(driver) or not await driver.walk_to(Vector2(431, 442)):
		return false
	if not _check(world.region == RonyShelter.AREA and scene.npc_states.rony.area == RonyShelter.AREA,
			"A recarga conserva o jogador e Rony dentro do abrigo."):
		return false
	var exit := _portal_named(world, "exit_" + RonyShelter.AREA)
	if "--escort-shelter" in OS.get_cmdline_user_args():
		game.quest_index = 3
		if not await _speak_to_resident(driver, "rony") or not await driver.activate_button("Pedir que Rony mostre o caminho"):
			return false
		await driver.advance(0.35)
		if not _check(RonyEscort.active(game) and scene.npc_states.rony.route.size() > 0,
				"Rony sai do posto e caminha até a porta do abrigo."):
			return false
		if not await driver.cross_portal(exit) or not await _rony_reaches_area(driver, "marsh"):
			return false
		return _check(game.last_save_result.get("success", false) and world.region == "marsh",
			"O acompanhamento pode partir do abrigo durante a chuva.")
	if "--rainy-patrol" in OS.get_cmdline_user_args():
		return await _check_rainy_story_meeting(driver)
	if not await driver.approach_npc("rony"):
		return false
	await driver.tap_key(KEY_E)
	driver.step()
	if not _check(scene.resident_work.frames.rony == -1, "Rony interrompe a escrita para conversar."):
		return false
	if not _check(game.flag("talk_rony") and _panel_contains(scene, "boca da Aurora"),
			"Conversar no abrigo revela a pista principal."):
		return false
	if not await _observe_village_portrait(driver, "rony", "warning", "abrigo", "Perguntar por pedidos"):
		return false
	if not await driver.activate_button("Perguntar por pedidos") or not await driver.activate_button("Aceitar · Patrulha de barriga cheia"):
		return false
	var previous_money: int = game.money
	var previous_stew: int = game.count("stew")
	if not await driver.activate_button("Entregar a Rony"):
		return false
	if not _check(game.money == previous_money + 240 and game.count("stew") == previous_stew - 2
			and game.reward_receipts.has("side:s09"), "O pedido entregou dois ensopados e pagou 240 ouros uma vez."):
		return false
	if not await _capture("05_entrega") or not await driver.activate_button("Voltar ao mundo"):
		return false
	if not await driver.walk_to(Vector2(610, 446)):
		return false
	if not await _review_resident_family(driver, "rony", Vector2(445, 379)):
		return false
	if not await driver.walk_to(Vector2(431, 442)):
		return false
	game.sleep_day()
	if not _check(not game.is_raining(), "O quinto dia volta a abrir o tempo."):
		return false
	if not await _observe_resident_crossing(driver, "rony", exit) or not await driver.cross_portal(exit):
		return false
	if not _check(world.region == "marsh" and scene.hero.distance_to(exit.arrival) < 5,
			"Sair do abrigo devolve o jogador junto à passarela."):
		return false
	if not await driver.travel("stone") or not await driver.cross_portal(_portal_named(world, "enter_mine")):
		return false
	if not _check(world.region == "mine" and world.floor_index == 1, "A conversa dentro do abrigo permite entrar na Aurora."):
		return false
	await driver.advance(0.4)
	if not await driver.cross_portal(_portal_named(world, "mine_ascend")):
		return false
	return _check(world.region == "stone" and game.reward_receipts.has("side:s09"),
		"A escadaria retorna à superfície e o recibo do pedido permanece.")

func _check_rainy_story_meeting(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	# Keep the live rainy calendar, but stage the chapter after the earlier clues.
	game.quest_index = 3
	game.minutes = 505.0
	var rony: Dictionary = scene._person("rony")
	if not _check(scene._resident_goal(rony, false).key.begins_with("track_patrol:"),
			"Em manhã seca Rony ainda investiga as duas marcas da passarela."):
		return false
	await driver.advance(8.0)
	await driver.tap_key(KEY_J)
	if not _check(_panel_contains(scene, "Procure Rony no Abrigo de Rony.")
			and _panel_contains(scene, "perto da entrada oeste do brejo"),
			"O Diário indica o abrigo de Rony como ponto de encontro na chuva."):
		return false
	if not await _capture("06_diario_na_chuva"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await _speak_to_resident(driver, "rony") or not _check(
			game.is_raining() and _panel_contains(scene, "Anotei no caderno os rastros"),
			"Rony explica a descoberta durante a conversa abrigada."):
		return false
	if not await _capture("07_pista_no_abrigo") or not await driver.activate_button("Até logo"):
		return false
	await driver.advance(0.25)
	return _check(game.flag("talk_rony") and game.quest_index == 4,
		"A conversa no abrigo registra a pista e encaminha o jogador à Aurora. Pista %s, capítulo %d, modal %s." % [
			game.flag("talk_rony"), game.quest_index + 1, scene.ui.screen_id,
		])

func _find_handrail(world: Node) -> bool:
	for prop: Dictionary in world.props:
		if prop.get("furnishing") == OtavioStation.RAIL_ID:
			return true
	return false

func _gather_resources(driver: Driver, kind: String, amount: int, route: Array[String]) -> bool:
	var game := root.get_node("Game")
	for region: String in route:
		if not await driver.travel(region):
			return false
		for resource: Dictionary in driver.main.world.resources.duplicate():
			if resource.kind != kind or game.removed.has(resource.id):
				continue
			if not await driver.walk_to(resource.pos):
				return false
			await driver.tap_key(KEY_E)
			if game.count(kind) >= amount:
				return true
	return _check(game.count(kind) >= amount, "A rota recolhe %d unidades de %s no mundo." % [amount, kind])

func _observe_resident_work(driver: Driver, id: String, station: Vector2, clip: String = "") -> bool:
	var scene := driver.main
	var seen := {}
	var work_id := id if clip.is_empty() else clip
	for tick: int in range(130):
		driver.step()
		var state: Dictionary = scene.npc_states[id]
		var frame: int = scene.resident_work.frames[work_id]
		if not _check(not state.moving and Vector2(state.pos).distance_to(station) < 0.1,
				"O residente mantém os pés firmes na estação: " + id):
			return false
		if frame == -1 and tick < 8 and scene.resident_stride.active.has(id):
			continue
		if not _check(frame in [0, 1, 2, 3], "O morador começa o ofício ao terminar a parada: " + id):
			return false
		if not seen.has(frame):
			seen[frame] = true
			scene.queue_redraw()
			if not await _capture("%s_trabalho_%02d" % [work_id, frame]):
				return false
		if seen.size() == 4:
			print("Trabalho | %s | poses %s | pés em %s" % [work_id, seen.keys(), station])
			return true
	return _check(false, "O horário mostra as quatro poses de trabalho de " + id)

func _observe_resident_crossing(driver: Driver, id: String, door: Dictionary) -> bool:
	var scene := driver.main
	var target: String = door.target
	var from: String = scene.npc_states[id].area
	var displacement := 0.0
	var step_views := {}
	var reviewed: bool = scene.world.region == from and (id == "rony" or id in AUTHORED_GAITS)
	var step_limit := _resident_step_limit(driver, from)
	for frame: int in 60 * 24:
		var previous: Vector2 = scene.npc_states[id].pos
		driver.step()
		var current: Dictionary = scene.npc_states[id]
		if current.area != from:
			if reviewed:
				print("Marcha | %s | %s → %s | vistas %s" % [id, from, current.area, step_views.keys()])
			return _check(current.area == target and displacement > 1.0
				and (door.trigger as Rect2).grow(step_limit).has_point(previous)
				and current.pos.distance_to(door.arrival) < 0.1 and (not reviewed or not step_views.is_empty()),
				"%s atravessa a soleira a pé e reaparece apenas na chegada pareada." % id)
		var step_size := previous.distance_to(current.pos)
		if not _check(step_size <= step_limit, "O deslocamento de %s respeita a velocidade de caminhada." % id):
			return false
		if reviewed and not _observe_catalog_motion(scene, id, current, step_views):
			return false
		displacement += step_size
		if frame % 120 == 0:
			await process_frame
	var state: Dictionary = scene.npc_states[id]
	return _check(false, "%s não alcançou a soleira para %s: %s em %s" % [id, target, str(state.pos), str(state.activity)])

func _resident_step_limit(driver: Driver, area: String) -> float:
	var routine = driver.main._village_routines
	var elapsed := driver.dt if driver.main.world.region == area else driver.dt + float(routine.BACKGROUND_INTERVAL)
	return float(routine.PACE) * elapsed + 0.06

func _observe_catalog_motion(scene: Node, id: String, state: Dictionary, seen: Dictionary) -> bool:
	if not state.moving:
		return true
	var heading: String = scene.actor_direction(state.facing)
	var repair: Dictionary = scene.resident_stride.active.get(id, {})
	if not repair.is_empty():
		if not _check(repair.heading == heading and not scene.resident_stride.pose(id).is_empty(),
				"A marcha revisada acompanha a direção do residente " + id):
			return false
		seen[heading + " (revisada)"] = true
		return true
	if id in AUTHORED_GAITS:
		return _check(false, "A travessia usa a marcha própria de " + id)
	var pose := ActorMotionCatalog.sample(id, "walk", heading, state.time)
	if not _check(pose.get("state") == "walk" and pose.get("direction") == heading
			and not str(pose.get("path", "")).is_empty(),
			"O catálogo fornece uma pose de caminhada na direção do residente " + id):
		return false
	seen[heading] = true
	return true

func _review_resident_family(driver: Driver, id: String, center: Vector2) -> bool:
	var scene := driver.main
	var saved: Dictionary = scene.npc_states[id]
	for hz: int in [30, 60, 144]:
		for direction: int in CELIA_CIRCUIT_VIEWS.size():
			var ray := Vector2.RIGHT.rotated(direction * PI / 4.0)
			var heading: String = CELIA_CIRCUIT_VIEWS[direction]
			if not await _review_resident_stride(driver, id, center - ray * 24.5, center + ray * 24.5, heading, hz):
				return false
		if not await _review_resident_turns(driver, id, center, hz):
			return false
	if not _review_resident_resume(driver, id, center):
		return false
	scene.npc_states[id] = saved
	scene.resident_stride.active.erase(id)
	return true

func _review_resident_resume(driver: Driver, id: String, center: Vector2) -> bool:
	var scene := driver.main
	var region: String = scene.world.region
	var routines: RefCounted = scene._village_routines
	var controller: RefCounted = scene.resident_stride
	var day: int = root.get_node("Game").day
	var origin := center - Vector2(15, 0)
	var goal := {"area": region, "target": origin + Vector2(3.5, 0), "key": "short_step", "label": "Caminhada"}
	var state: Dictionary = routines.restore(id, goal, {"day": day, "area": region, "x": origin.x, "y": origin.y}, day)
	controller.active.erase(id)
	for tick: int in range(6):
		routines.step(state, goal, driver.dt, region, scene.hero)
		controller.update_resident(id, state, scene.actor_direction(state.facing), driver.dt)
	var stopped: Dictionary = controller.active[id]
	var previous_distance: float = stopped.cycle_distance
	var previous_contact: Vector2 = stopped.contact
	var previous_foot: int = stopped.pose.foot
	if not _check(stopped.stop == 0 and stopped.start >= 0, "O morador consegue parar antes de completar a partida."):
		return false
	goal.key = "resumed_step"
	goal.target = center + Vector2(15, 0)
	routines.step(state, goal, driver.dt, region, scene.hero)
	controller.update_resident(id, state, scene.actor_direction(state.facing), driver.dt)
	var resumed: Dictionary = controller.active[id]
	if not _check(state.moving and resumed.start < 0 and resumed.pose.foot == previous_foot
			and float(resumed.cycle_distance) > previous_distance and not resumed.released
			and previous_contact.distance_to(resumed.contact) <= 1.5,
			"A retomada de %s conserva a fase e o contato após uma parada curta." % id):
		return false
	print("Retomada | %s | fase %.2f -> %.2f | apoio %.2f px" % [
		id, previous_distance, resumed.cycle_distance, previous_contact.distance_to(resumed.contact),
	])
	return true

func _review_resident_turns(driver: Driver, id: String, center: Vector2, hz: int) -> bool:
	var scene := driver.main
	var region: String = scene.world.region
	var routines: RefCounted = scene._village_routines
	var controller: RefCounted = scene.resident_stride
	var dt := 1.0 / hz
	var corners := [Vector2(-11, -25), Vector2(11, -25), Vector2(25, -11), Vector2(25, 11),
		Vector2(11, 25), Vector2(-11, 25), Vector2(-25, 11), Vector2(-25, -11), Vector2(-11, -25)]
	var origin: Vector2 = center + corners[0]
	var day: int = root.get_node("Game").day
	var state: Dictionary = routines.restore(id, {"area": region, "target": origin, "label": "Caminhada"},
		{"day": day, "area": region, "x": origin.x, "y": origin.y}, day)
	scene.npc_states[id] = state
	controller.active.erase(id)
	var held := 0
	var swapped := 0
	var released := 0
	var drift := 0.0
	for leg: int in CELIA_CIRCUIT_VIEWS.size():
		var finish: Vector2 = center + corners[leg + 1]
		var goal := {"area": region, "target": finish, "key": "stride_turn_%d" % leg, "label": "Caminhada"}
		var heading: String = CELIA_CIRCUIT_VIEWS[leg]
		for tick: int in range(ceili(hz)):
			var previous: Dictionary = controller.active.get(id, {})
			var last_contact: Vector2 = previous.get("contact", Vector2.INF)
			var last_stance := int(previous.get("stance", -100))
			var last_phase := float(previous.get("cycle_distance", -100.0))
			routines.step(state, goal, dt, region, scene.hero)
			controller.update_resident(id, state, scene.actor_direction(state.facing), dt)
			var pose: Dictionary = controller.active.get(id, {})
			if not _check(state.moving and not pose.is_empty() and pose.heading == heading
					and float(pose.cycle_distance) > last_phase,
					"Trecho de %s em %s mantém rumo e fase a %d Hz." % [id, heading, hz]):
				return false
			if leg > 0 and tick == 0:
				if pose.stance != last_stance:
					swapped += 1
				elif pose.released:
					released += 1
				else:
					held += 1
					drift = maxf(drift, last_contact.distance_to(pose.contact))
			if hz == 60 and leg > 0 and tick in [0, 3, 7]:
				scene.queue_redraw()
				if not await _capture("%s_virada_%s_%02d" % [id, heading, tick]):
					return false
			if Vector2(state.pos).distance_to(finish) < 0.04:
				break
		if not _check(Vector2(state.pos).distance_to(finish) < 0.04, "Curva alcança o fim do trecho."):
			return false
	print("Curvas | %s a %d Hz | mantidos %d | alternados %d | liberados %d | diferença %.2f px" % [
		id, hz, held, swapped, released, drift,
	])
	return _check(held + swapped + released == 7 and held >= 3 and drift <= 1.5,
		"O circuito conserva os apoios no alcance de %s." % id)

func _review_resident_stride(driver: Driver, id: String, origin: Vector2, finish: Vector2, heading: String, hz: int) -> bool:
	var scene := driver.main
	var region: String = scene.world.region
	var routines: RefCounted = scene._village_routines
	var game := root.get_node("Game")
	var route: PackedVector2Array = routines.navigation[region].route(origin, finish)
	if not _check(route == PackedVector2Array([origin, finish]), "O trecho de revisão da marcha está livre."):
		return false
	var goal := {"area": region, "target": finish, "key": "stride_review_" + heading, "label": "Caminhada"}
	var state: Dictionary = routines.restore(id, goal,
		{"day": game.day, "area": region, "x": origin.x, "y": origin.y}, game.day)
	scene.npc_states[id] = state
	var controller: RefCounted = scene.resident_stride
	controller.active.erase(id)
	var dt := 1.0 / hz
	var record := hz == 60
	var start := {}
	var loop_frames := {}
	var min_contact := {}
	var max_contact := {}
	for tick: int in range(ceili(1.3 * hz)):
		routines.step(state, goal, dt, region, scene.hero)
		if not state.moving:
			break
		controller.update_resident(id, state, scene.actor_direction(state.facing), dt)
		var animation: Dictionary = controller.active.get(id, {})
		if not _check(not animation.is_empty() and animation.heading == heading
				and not controller.pose(id).is_empty(), "A marcha revisada aparece em " + id + " " + heading):
			return false
		if animation.start >= 0:
			start[animation.start] = true
		else:
			loop_frames[animation.frame] = true
		var pose: Dictionary = animation.pose
		var stance: int = animation.stance
		var pixel: Vector2 = animation.contact
		if not _check(posmod(stance, 2) == pose.foot, "A fase identifica o mesmo pé em todas as vistas."):
			return false
		min_contact[stance] = (min_contact.get(stance, pixel) as Vector2).min(pixel)
		max_contact[stance] = (max_contact.get(stance, pixel) as Vector2).max(pixel)
		if record and tick == 30:
			scene.queue_redraw()
			if not await _capture("%s_%s_marcha_%02d" % [id, heading, tick]):
				return false
	var drift := Vector2.ZERO
	for key: int in min_contact:
		drift = drift.max(Vector2(max_contact[key] - min_contact[key]))
	# At 30 Hz a simulation update can advance two source pixels at once.
	var minimum_start := 6 if hz == 30 else 11
	var minimum_cycle: int = 17 if hz == 30 else controller.stride
	if not _check(start.size() >= minimum_start and loop_frames.size() >= minimum_cycle
			and drift.x <= 2.01 and drift.y <= 2.01, "Marcha e apoio de %s %s a %d Hz" % [id, heading, hz]):
		return false
	var stopping: Array[int] = []
	for tick: int in range(ceili(0.17 * hz)):
		routines.step(state, goal, dt, region, scene.hero)
		controller.update_resident(id, state, scene.actor_direction(state.facing), dt)
		var stage: int = controller.active.get(id, {}).get("stop", -1)
		if stopping.is_empty() or stopping.back() != stage:
			stopping.append(stage)
	print("Marcha revisada | %s %s a %d Hz | partida %d | ciclo %d | parada %s | oscilação %s" % [
		id, heading, hz, start.size(), loop_frames.size(), stopping, drift,
	])
	return _check(stopping == [0, 1, 2, -1] and not state.moving, "Três poses encerram a marcha de " + id + ".")

func _observe_village_portrait(driver: Driver, id: String, cue: String, location: String, action: String) -> bool:
	var scene := driver.main
	var ui: Node = scene.ui
	var portrait := ui.panel.find_child("VillagePortrait", true, false) as DialoguePortrait
	var expected: Array[Dictionary] = scene.village_portrait_frames(id, cue)
	if not _check(ui.screen_id == "village_conversation" and ui.conversation_speaker == id
			and portrait != null and expected.size() == (1 if cue == "listen" else 3)
			and _has_enabled_dialogue_button(ui.panel, action),
			"O gesto e os comandos estão disponíveis na conversa de " + id):
		return false
	var seen: Array[int] = []
	var deadline := Time.get_ticks_msec() + 2000
	while Time.get_ticks_msec() < deadline:
		if not _check(is_instance_valid(portrait) and ui.conversation_speaker == id, "A conversa segue aberta durante o gesto."):
			return false
		var index: int = portrait.frame_index
		if not _check(portrait.texture == expected[index].texture,
				"O retrato mostra a imagem da fala e do quadro atual de " + id):
			return false
		if seen.is_empty() or seen.back() != index:
			seen.append(index)
			if not await _capture("%s_retrato_%s_%s_%d" % [id, location, cue, index]):
				return false
		if not portrait.is_processing():
			break
		await process_frame
	var count := 1 if cue == "listen" else 3
	print("Conversa | %s | %s | %s | quadros %s" % [id, location, cue, seen])
	return _check(seen.size() == count and not portrait.is_processing() and portrait.frame_index == count - 1,
		"O gesto de %s passa por todos os quadros e mantém a última pose." % id)

func _has_enabled_dialogue_button(panel: Control, prefix: String) -> bool:
	for button: Button in panel.find_children("*", "Button", true, false):
		if button.text.begins_with(prefix) and button.is_visible_in_tree() and not button.disabled:
			return true
	return false

func _borrow_rod(driver: Driver, review_location: String = "") -> bool:
	if not await _speak_to_resident(driver, "iara"):
		return false
	if not review_location.is_empty() and not await _observe_village_portrait(driver, "iara", "greet", review_location, "Continuar"):
		return false
	if not await driver.activate_button("Continuar"):
		return false
	if not review_location.is_empty() and not await _observe_village_portrait(driver, "iara", "listen", review_location, "Responder"):
		return false
	if not await driver.activate_button("Responder"):
		return false
	if not review_location.is_empty() and not await _observe_village_portrait(driver, "iara", "lend", review_location, "Pegar a vara de pesca"):
		return false
	return await driver.activate_button("Pegar a vara de pesca")

func _speak_to_resident(driver: Driver, id: String) -> bool:
	if not await driver.approach_npc(id):
		return false
	await driver.tap_key(KEY_E)
	return _check(driver.main.ui.modal, "O encontro com " + id + " abre o diálogo.")

func _resume_from_map(driver: Driver) -> bool:
	await driver.tap_key(KEY_ESCAPE)
	if not driver.main.ui.modal:
		await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Salvar") or not await driver.activate_button("Menu principal"):
		return false
	return await driver.activate_button("Continuar")

func _fish_from_pier(driver: Driver, deck: Rect2 = Lakeshore.DECK) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var fish_before: int = game.count("fish")
	await driver.tap_key(KEY_6)
	await driver.mouse_click_world(scene.hero + Vector2(64, 0))
	if not _check(scene.fishing != null and scene.world.water_at(scene.bobber)
			and not deck.has_point(scene.bobber), "A boia caiu fora do píer, na água."):
		return false
	var receipt := "fishing:" + str(scene.fishing_session_id)
	for tick: int in 18 * 60:
		if scene.fishing == null or scene.fishing.state == "bite":
			break
		driver.step()
		if tick % 120 == 0:
			await process_frame
	if not _check(scene.fishing != null and scene.fishing.state == "bite" and not game.reward_receipts.has(receipt),
			"A fisgada espera a entrada do jogador."):
		return false
	if not await _capture("05_boia"):
		return false
	await driver.tap_key(KEY_SPACE)
	driver.step()
	return _check(scene.fishing == null and game.reward_receipts.has(receipt) and game.count("fish") == fish_before + 2,
		"Recolher no instante da fisgada concede uma recompensa.")

func _panel_contains(scene: Node, text: String) -> bool:
	if not scene.ui.modal:
		return false
	for label: Label in scene.ui.panel.find_children("*", "Label", true, false):
		if text in label.text:
			return true
	return false

func _check(condition: bool, message: String) -> bool:
	if not condition:
		failures.append(message)
	return condition

func _capture(name: String) -> bool:
	if capture_dir.is_empty():
		return true
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	return _check(image != null and not image.is_empty() and image.save_png(capture_dir.path_join(name + ".png")) == OK,
		"Captura gráfica: " + name)
