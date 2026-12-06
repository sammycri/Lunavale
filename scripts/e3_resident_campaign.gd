extends "res://scripts/e3_celia_campaign.gd"
## Drives authored resident motion and interaction in the expanded campaign.

const BentoArt := "res://assets/art/e3_bento_review/"
const ANVIL_CONTACT := Vector2(416, 347)
const WORKSHOP := "bento_workshop"
const STRIKE_FRAME := 2
const BENTO_STOP_TIMES := [0.042, 0.083, 0.125]
const ResidentWork := preload("res://scripts/e3_resident_work.gd")
const ResidentStride := preload("res://scripts/e3_resident_stride.gd")
const IaraFishing := preload("res://scripts/e3_iara_fishing.gd")
const IaraWork := preload("res://scripts/e3_iara_shop.gd")
const FloraShop := preload("res://scripts/e3_flora_conservatory.gd")
const DoraKitchen := preload("res://scripts/e3_dora_kitchen.gd")
const TraditionStreet = preload("res://scripts/festivals/tradition_street.gd")
const TraditionBoard = preload("res://scripts/festivals/tradition_board.gd")
var _traditions := TraditionStreet.new()
const FestivalCalendar := preload("res://scripts/e3_festival_calendar.gd")
const ReturnFair := preload("res://scripts/e3_return_fair.gd")
const SeasonalFestivals := preload("res://scripts/e3_seasonal_festivals.gd")
const DialoguePortrait := preload("res://scripts/dialogue_portrait.gd")
const REQUEST_DIALOGUE := {
	OtavioStation.REQUEST_ID: OtavioStation.REQUEST_LINES,
	MaraWorkshop.REQUEST_ID: MaraWorkshop.REQUEST_LINES,
	BoatWorkshop.REQUEST_ID: BoatWorkshop.REQUEST_LINES,
	TidalCottage.REQUEST_ID: TidalCottage.REQUEST_LINES,
	JoanaPost.REQUEST_ID: JoanaPost.REQUEST_LINES,
	LiaFieldRoom.REQUEST_ID: LiaFieldRoom.REQUEST_LINES,
	FloraShop.REQUEST_ID: FloraShop.REQUEST_LINES,
}
## An atlas may contain gestures for several people. Restrict a resident's
## lookup to their own strip. A missing cue resolves to their own still bust.
const SHARED_PORTRAIT_CUES := {
	"dora":"ladle", "teo":"observation", "caio":"comb", "ines":"sorting",
	"joana":"herbs", "amelia":"records", "gaspar":"knots", "sora":"waves",
	"davi":"joinery", "ema":"linen", "rui":"freight", "sol":"chart",
	"baltazar":"seal", "otavio":"survey", "mara":"facet",
}
const PORTRAIT_FOLDERS := {
	"amelia": "e3_joana_amelia",
	"baltazar": "e3_rui_sol_baltazar",
	"bento": "e3_bento_review",
	"caio": "e3_apiary",
	"davi": "e3_davi_ema",
	"dora": "e3_dora_teo",
	"ema": "e3_davi_ema",
	"flora": "e3_flora",
	"gaspar": "e3_gaspar_sora",
	"iara": "e3_iara",
	"ines": "e3_apiary",
	"joana": "e3_joana_amelia",
	"lia": "e3_lia",
	"mara": "e3_otavio_mara",
	"nara": "e3_nara",
	"nilo": "e3_nilo",
	"otavio": "e3_otavio_mara",
	"rony": "e3_resident_dialogue/rony",
	"rui": "e3_rui_sol_baltazar",
	"sol": "e3_rui_sol_baltazar",
	"sora": "e3_gaspar_sora",
	"teo": "e3_dora_teo",
	"clovis": "e3_resident_dialogue/clovis",
}

var bento_idle: Dictionary = {}
var bento_walk: Dictionary = {}
var bento_start: Dictionary = {}
var bento_stop: Dictionary = {}
var bento_start_stop: Dictionary = {}
var stride_pixels := 0
var bento_start_phase := 0
var bento_first_contact := 0
var bento_walk_index := -1
var bento_start_index := -1
var bento_stop_stage := -1
var bento_gait_distance := 0.0
var bento_resumed_recovery := false
var _festival_observation: Dictionary = {}
var bento_walk_views: Dictionary = {}
var bento_ground_contact := Vector2.INF
var bento_released_support := false
var forge_frames: Array = []
var forge_station := Vector2.INF
var forge_frame := -1
var _bento_atlas: Texture2D
var _forge_time := 0.0
var _forge_duration := 0.0
var _bento_support := Footing.new()
var _bento_pose: Dictionary = {}
var _walk_visual_bento: Dictionary = {}
var _bento_start_heading := ""
var _bento_heading := ""
var _bento_last_position := Vector2.INF
var _bento_last_shift := Vector2i.ZERO
var _bento_phase_offset := 0.0
var _bento_stop_elapsed := 0.0
var resident_work := ResidentWork.new()
var resident_stride := ResidentStride.new()
var _portrait_clips: Dictionary = {}

func _ready() -> void:
	super._ready()
	resident_work.load_art()
	resident_stride.load_art()
	var portrait_packs := {}
	for id: String in PORTRAIT_FOLDERS:
		var folder := "res://assets/art/%s/" % PORTRAIT_FOLDERS[id]
		if not portrait_packs.has(folder):
			portrait_packs[folder] = DialoguePortrait.load_atlas(folder + "dialogue.json", folder + "dialogue.png")
		if ui.crafted_ui and SHARED_PORTRAIT_CUES.has(id):
			var cue: String = SHARED_PORTRAIT_CUES[id]
			_portrait_clips[id] = {cue: portrait_packs[folder][cue]}
		else:
			_portrait_clips[id] = portrait_packs[folder]
	var plan: Variant = JSON.parse_string(FileAccess.get_file_as_string(BentoArt + "bento.json"))
	var atlas := load(BentoArt + "poses.png") as Texture2D
	var supports := load(BentoArt + "apoios.png") as Texture2D
	if not plan is Dictionary or plan.idle.size() != 8 or plan.walk.size() != 8 or plan.start.size() != 8 \
			or plan.forge.size() != 4 or atlas == null or supports == null \
			or not _bento_support.configure(plan.support, supports.get_image()):
		push_error("A revisão de Bento precisa da locomoção em oito vistas e das poses da bigorna.")
		return
	bento_idle = plan.idle
	bento_walk = plan.walk
	bento_start = plan.start
	bento_stop = plan.stop
	bento_start_stop = plan.start_stop
	bento_start_phase = int(plan.start_phase)
	bento_first_contact = int(plan.first_contact)
	stride_pixels = int(plan.stride_pixels)
	forge_frames = plan.forge
	var contact: Array = forge_frames[STRIKE_FRAME].contact
	forge_station = ANVIL_CONTACT - Vector2(contact[0], contact[1])
	for pose: Dictionary in forge_frames:
		_forge_duration += float(pose.seconds)
	_bento_atlas = atlas

func village_portrait_frames(id: String, cue: String) -> Array[Dictionary]:
	var resident: Dictionary = _portrait_clips.get(id, {})
	if resident.has(cue):
		return resident[cue]
	return super.village_portrait_frames(id, cue)

func show_npc(npc: Dictionary) -> void:
	if npc.id == "celia" and Game.flag("restored") and not Game.flag("home"):
		_show_closing_conversation(npc)
		return
	if npc.id == AmeliaArchive.OWNER and Game.lineage_pending() and Game.flag(Game.LINEAGE_LEAD):
		Game.talk(npc.id)
		_show_lineage_pact(npc)
		return
	var state: Dictionary = npc_states.get(npc.id, {})
	var shift: String = state.get("routine_key", "")
	if world.region == BoardingHouse.AREA and BoardingHouse.CARD_SEATS.has(npc.id) and shift == "leisure" \
			and state.pos.distance_to(BoardingHouse.CARD_SEATS[npc.id]) < 0.1:
		Game.talk(npc.id)
		_show_card_table_conversation(npc)
		return
	if npc.id == RuiDepot.OWNER and world.region == RuiDepot.AREA and shift == RuiDepot.DISPATCH_SHIFT:
		Game.talk(npc.id)
		_show_rui_tags(npc)
		return
	if npc.id == SolShelter.OWNER and world.region == SolShelter.AREA and shift == SolShelter.CARTOGRAPHY_SHIFT:
		Game.talk(npc.id)
		_show_sol_survey(npc)
		return
	if npc.id == PostOffice.OWNER and world.region == PostOffice.AREA and shift == PostOffice.DISPATCH_SHIFT:
		Game.talk(npc.id)
		_show_baltazar_mail(npc)
		return
	if npc.id == OtavioStation.OWNER and world.region == OtavioStation.AREA and shift == OtavioStation.SURVEY_SHIFT:
		Game.talk(npc.id)
		_show_otavio_survey(npc)
		return
	if npc.id == MaraWorkshop.OWNER and world.region == MaraWorkshop.AREA and shift == MaraWorkshop.POLISH_SHIFT:
		Game.talk(npc.id)
		_show_mara_crystal(npc)
		return
	if npc.id == BoatWorkshop.GASPAR and world.region == BoatWorkshop.AREA and shift == BoatWorkshop.NET_SHIFT:
		Game.talk(npc.id)
		_show_gaspar_net(npc)
		return
	if npc.id == SoraObservatory.OWNER and world.region == SoraObservatory.AREA and shift == SoraObservatory.DESK_SHIFT:
		Game.talk(npc.id)
		_show_sora_notes(npc)
		return
	if npc.id == DaviWorkshop.OWNER:
		if DaviWorkshop.survey_status(Game) in ["accepted", "ready"]:
			Game.talk(npc.id)
			_show_davi_survey(npc)
			return
		if world.region == DaviWorkshop.AREA and shift == DaviWorkshop.BENCH_SHIFT:
			Game.talk(npc.id)
			_show_davi_joinery(npc)
			return
	if npc.id == TidalCottage.OWNER and world.region == TidalCottage.AREA and shift == TidalCottage.LINEN_SHIFT:
		Game.talk(npc.id)
		_show_ema_linen(npc)
		return
	if npc.id == JoanaPost.OWNER and world.region == JoanaPost.AREA and shift == JoanaPost.SORT_SHIFT:
		Game.talk(npc.id)
		_show_joana_herbs(npc)
		return
	if npc.id == AmeliaArchive.OWNER and world.region == AmeliaArchive.AREA and shift == AmeliaArchive.READING_SHIFT:
		Game.talk(npc.id)
		_show_amelia_ledger(npc)
		return
	if npc.id == DoraKitchen.OWNER and world.region == DoraKitchen.AREA \
			and shift in [DoraKitchen.HEARTH_SHIFT, DoraKitchen.PREP_SHIFT]:
		Game.talk(npc.id)
		_show_dora_meal(npc)
		return
	if npc.id == School.OWNER and world.region == School.AREA and shift == School.DRAW_SHIFT:
		Game.talk(npc.id)
		_show_teo_observations(npc)
		return
	if world.region == Apiary.AREA:
		if npc.id == Apiary.CAIO and shift == Apiary.COMB_SHIFT:
			Game.talk(npc.id)
			_show_caio_comb(npc)
			return
		if npc.id == Apiary.INES and shift == Apiary.SEED_SHIFT:
			Game.talk(npc.id)
			_show_ines_seeds(npc)
			return
	if npc.id == LiaFieldRoom.OWNER and world.region == LiaFieldRoom.AREA and has_tool_slot(6) \
			and shift == LiaFieldRoom.NOTES_SHIFT:
		Game.talk(npc.id)
		_show_lia_notebook(npc)
		return
	if npc.id == FloraShop.OWNER and world.region == FloraShop.AREA \
			and shift == FloraShop.POTTING_SHIFT:
		Game.talk(npc.id)
		_show_flora_potting(npc)
		return
	if npc.id == BoatWorkshop.NARA and world.region == BoatWorkshop.AREA:
		Game.talk(npc.id)
		_show_nara_rope(npc)
		return
	if npc.id == NiloShop.OWNER and _shop_service_note(npc).is_empty() and expanded_exteriors:
		Game.talk(npc.id)
		_show_nilo_counter(npc)
		return
	super.show_npc(npc)

func _show_card_table_conversation(npc: Dictionary) -> void:
	var line: String
	if npc.id == RuiDepot.OWNER:
		line = "Sobrou uma carta. O Otávio diz que é minha, mas eu contei minhas cartas duas vezes. Quer desempatar?"
		if Game.flag(RuiDepot.PICKED_UP) and not Game.reward_receipts.has(RuiDepot.DELIVERY_RECEIPT):
			line = "Se for levar a caixa hoje, Nilo vai reconhecer a faixa azul. O meu jogo ainda tem duas rodadas."
	else:
		line = "Rui contou as cartas dele. Esqueceu a que deixou virada junto à caneca."
		var request := _resident_request_status(OtavioStation.REQUEST_ID)
		if request == "ready":
			line = "Trouxe madeira para o corrimão? Pode me entregar aqui. A partida espera."
		elif request == "accepted":
			line = "A parte baixa do trilho ainda está sem apoio. Se achar mais madeira pelo caminho, anoto a entrega aqui mesmo."
		elif request == "completed":
			line = "O corrimão já está firme. Dá para subir pelo pátio sem procurar onde pôr a mão."
	var choices: Array[Dictionary] = [
		{"label": "Pedidos deste morador", "callback": func(): show_sides(npc.id, _show_card_table_conversation.bind(npc))},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), line, choices,
		village_portrait_frames(npc.id, "listen"), npc.id)

func _show_rui_tags(npc: Dictionary) -> void:
	var line := "Veja a faixa azul na etiqueta. A caixa é do Nilo e vai para o balcão de recebimento em Lunavale."
	if Game.reward_receipts.has(RuiDepot.DELIVERY_RECEIPT):
		line = "Nilo deu baixa na caixa de faixa azul. Já posso tirar a etiqueta do gancho dos fretes em aberto."
	elif Game.flag(RuiDepot.PICKED_UP):
		line = "A caixa já saiu do estrado. Leve direto ao balcão de recebimento do Nilo. Ele reconhece a faixa azul."
	var choices: Array[Dictionary] = [
		{"label": "Abrir o livro de fretes", "callback": _show_rui_dispatch_book},
		{"label": "Conferir a encomenda", "callback": _show_rui_crate},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), line, choices,
		village_portrait_frames(npc.id, "freight"), npc.id)

func _show_sol_survey(npc: Dictionary) -> void:
	var line := "A trilha no papel não bate com o que vi perto da figueira. Tem uma folha de campo aqui se você quiser conferir."
	if Game.flag(SolShelter.CHART_READY):
		line = "Agora a legenda mostra onde as duas trilhas se separam. Deixei em branco o que a gente ainda não percorreu."
	elif Game.flag(SolShelter.SURVEY_STARTED):
		line = "Traga as direções dos dois marcos. Uma árvore caída muda o caminho mais depressa do que eu consigo atualizar o mapa."
	var choices: Array[Dictionary] = [
		{"label": "Abrir a carta do Bosque", "callback": _show_sol_chart},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), line, choices,
		village_portrait_frames(npc.id, "chart"), npc.id)

func _show_baltazar_mail(npc: Dictionary) -> void:
	var line := "O lacre é de Gaspar. Se for ao lago, tenho um envelope para deixar na caixa perto da oficina."
	if Game.flag(PostOffice.ACKNOWLEDGED):
		line = "O carimbo do lago já está junto da carta no livro. Agora sei onde a entrega terminou."
	elif Game.flag(PostOffice.POSTED):
		line = "A caixa do lago registrou a entrega. Falta pôr o carimbo no nosso livro."
	elif Game.flag(PostOffice.ACCEPTED):
		line = "Leve o envelope lacrado à caixa ao sul da oficina do lago. A aba de metal protege a carta da chuva."
	var choices: Array[Dictionary] = [
		{"label": "Abrir o livro do correio", "callback": _show_post_ledger},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), line, choices,
		village_portrait_frames(npc.id, "seal"), npc.id)

func _show_otavio_survey(npc: Dictionary) -> void:
	var status := _resident_request_status(OtavioStation.REQUEST_ID)
	if status.is_empty():
		super.show_npc(npc)
		return
	var choices: Array[Dictionary] = [
		{"label": "Pedidos deste morador", "callback": func(): show_sides(npc.id, _show_otavio_survey.bind(npc))},
		{"label": "Consultar o livro da Aurora", "callback": _show_quarry_ledger},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), OtavioStation.REQUEST_LINES[status], choices,
		village_portrait_frames(npc.id, "survey"), npc.id)

func _show_mara_crystal(npc: Dictionary) -> void:
	var status := _resident_request_status(MaraWorkshop.REQUEST_ID)
	if status.is_empty():
		super.show_npc(npc)
		return
	var choices: Array[Dictionary] = [
		{"label": "Pedidos de Mara", "callback": func(): show_sides(npc.id, _show_mara_crystal.bind(npc))},
		{"label": "Ver a loja", "callback": show_shop.bind(npc)},
		{"label": "Ver mostruário", "callback": _show_mara_specimens},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	_add_restored_shrine_topic(npc, choices, _show_mara_crystal.bind(npc))
	ui.show_village_line(npc.name, npc_portrait(npc.id), MaraWorkshop.REQUEST_LINES[status], choices,
		village_portrait_frames(npc.id, "facet"), npc.id)

func _show_gaspar_net(npc: Dictionary) -> void:
	var choices: Array[Dictionary] = [
		{"label": "Ler o quadro de travessias", "callback": _show_boat_routes},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), BoatWorkshop.NET_GREETING, choices,
		village_portrait_frames(npc.id, "knots"), npc.id)

func _show_sora_notes(npc: Dictionary) -> void:
	var condition := SoraObservatory.condition(Game.minutes, Game.is_raining())
	var choices: Array[Dictionary] = [
		{"label": "Abrir o caderno de observações", "callback": _show_sora_observations},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), SoraObservatory.GREETINGS[condition], choices,
		village_portrait_frames(npc.id, "waves"), npc.id)

func _show_davi_joinery(npc: Dictionary) -> void:
	var line := DaviWorkshop.SKETCH_GREETING if Game.flag(DaviWorkshop.DRAWING_FLAG) else DaviWorkshop.BENCH_GREETING
	var choices: Array[Dictionary] = [
		{"label": "Examinar a maquete", "callback": _show_davi_model},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	if Game.flag(DaviWorkshop.DRAWING_FLAG):
		choices.insert(1, {"label": DaviWorkshop.SURVEY_TITLE, "callback": _show_davi_survey.bind(npc)})
	ui.show_village_line(npc.name, npc_portrait(npc.id), line, choices,
		village_portrait_frames(npc.id, "joinery"), npc.id)

func _show_ema_linen(npc: Dictionary) -> void:
	var status := _resident_request_status(TidalCottage.REQUEST_ID)
	if status.is_empty():
		super.show_npc(npc)
		return
	var choices: Array[Dictionary] = [
		{"label": "Pedidos desta moradora", "callback": func(): show_sides(npc.id, _show_ema_linen.bind(npc))},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), TidalCottage.REQUEST_LINES[status], choices,
		village_portrait_frames(npc.id, "linen"), npc.id)

func _show_joana_herbs(npc: Dictionary) -> void:
	var status := _resident_request_status(JoanaPost.REQUEST_ID)
	if status.is_empty():
		super.show_npc(npc)
		return
	var choices: Array[Dictionary] = [
		{"label": "Pedidos deste morador", "callback": func(): show_sides(npc.id, _show_joana_herbs.bind(npc))},
		{"label": "Ler o caderno do posto", "callback": _show_joana_stock},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), JoanaPost.REQUEST_LINES[status], choices,
		village_portrait_frames(npc.id, "herbs"), npc.id)

const EPILOGUE_SCENES := [
	{"resident": "dora", "clip": "dora_hearth", "line": "Dora abaixa o fogo. Ainda cabe mais uma concha para quem demorar a voltar."},
	{"resident": "rony", "clip": "rony", "line": "Rony abre o caderno. A patrulha de amanhã passa pela cozinha, depois pelo poço."},
	{"resident": "clovis", "clip": "clovis", "line": "Clóvis mede um sinal e espera a resposta. Aos poucos, os instrumentos aprendem a escutar a vila."},
]

func _show_lunavale_epilogue() -> void:
	super._show_lunavale_epilogue()
	ui.button("Ver os créditos da vila", _show_epilogue_scene.bind(0))

func _show_epilogue_scene(index: int) -> void:
	var moment: Dictionary = EPILOGUE_SCENES[index]
	var id: String = moment.resident
	var atlas := resident_work.texture_for(moment.clip)
	var frames: Array[Dictionary] = []
	if atlas != null:
		var clip: Dictionary = resident_work.clips[moment.clip]
		for source: Dictionary in clip.frames:
			var bounds: Array = source.rect
			var frame := AtlasTexture.new()
			frame.atlas = atlas
			frame.region = Rect2(bounds[0], bounds[1], bounds[2], bounds[3])
			frame.filter_clip = true
			frames.append({"texture": frame, "seconds": float(source.seconds)})
	var choices: Array[Dictionary] = []
	if index + 1 < EPILOGUE_SCENES.size():
		choices.append({"label": "Próxima cena", "callback": _show_epilogue_scene.bind(index + 1)})
	choices.append({"label": "Voltar à carta", "callback": _show_lunavale_epilogue})
	ui.show_village_line("Créditos · " + str(_person(id).name), npc_portrait(id), moment.line,
		choices, frames, "", _show_lunavale_epilogue)

func _show_closing_conversation(npc: Dictionary) -> void:
	Game.talk(npc.id, false)
	var line := "As pedras do poço pararam de vibrar. Anote o que aconteceu lá embaixo. Eu fico aqui para ouvir."
	var choices: Array[Dictionary] = [
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Voltar depois", "callback": ui.close},
	]
	if Game.homecoming_pending():
		line = "Ouvi a água voltar no poço. Você ainda está aqui só por uns dias? Deixei a janela da cozinha aberta para amanhã."
		choices.push_front({"label": "Vou abrir as janelas amanhã também", "callback": _accept_homecoming.bind(npc)})
	ui.show_village_line(npc.name, npc_portrait(npc.id), line,
		choices, village_portrait_frames(npc.id, "listen"), npc.id)

func _accept_homecoming(npc: Dictionary) -> void:
	if not Game.accept_homecoming():
		return
	_save_story_update("Reencontro registrado. Abra o Diário para fechar a última página.")
	ui.show_village_line(npc.name, npc_portrait(npc.id),
		"Então ponho outra xícara na mesa. Venha com calma, a casa já sabe seus passos.",
		[{"label": "Até amanhã", "callback": ui.close}], village_portrait_frames(npc.id, "listen"), npc.id)

func _show_lineage_pact(npc: Dictionary) -> void:
	var choices: Array[Dictionary] = [
		{"label": "Vamos fazer isso juntos", "callback": _accept_lineage_pact.bind(npc)},
		{"label": "Preciso me preparar primeiro", "callback": ui.close},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id),
		"O nome da sua família está na margem, ao lado de quem mantinha os caminhos. Leia a última linha: «Se aceitarem, cuidarão juntos.» Quer pôr o seu nome aqui?",
		choices, village_portrait_frames(npc.id, "listen"), npc.id)

func _accept_lineage_pact(npc: Dictionary) -> void:
	if not Game.accept_lineage():
		return
	_save_story_update("Pacto aceito com Amélia. Registre a decisão no Diário.")
	ui.show_village_line(npc.name, npc_portrait(npc.id),
		"Agora temos seu nome e a data. Dora disse que pode preparar a mesa. Procure por ela quando a vila se reunir.",
		[{"label": "Até logo", "callback": ui.close}], village_portrait_frames(npc.id, "listen"), npc.id)

func _show_amelia_ledger(npc: Dictionary) -> void:
	var choices: Array[Dictionary] = [
		{"label": "Consultar o livro de registros", "callback": _show_amelia_records},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), AmeliaArchive.READING_GREETING, choices,
		village_portrait_frames(npc.id, "records"), npc.id)

func _show_dora_meal(npc: Dictionary) -> void:
	var choices: Array[Dictionary] = [
		{"label": "Ver mercadorias e serviços", "callback": show_shop.bind(npc)},
		{"label": "Ver receitas", "callback": show_kitchen},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	var line := DoraKitchen.GREETING
	if Game.community_meal_pending():
		line = "Separei três lugares junto ao poço. Um nabo e uma erva dão um ensopado. Enquanto você prepara a descida, alguém cuida da ponte e alguém mantém a panela no fogo."
		if not Game.community_ingredients_missing().is_empty() and not Game.reward_receipts.has(_community_pantry_receipt()):
			choices.insert(2, {"label": "Pedir ingredientes do mutirão", "callback": _take_community_ingredients.bind(npc)})
	ui.show_village_line(npc.name, npc_portrait(npc.id), line, choices,
		village_portrait_frames(npc.id, "ladle"), npc.id)

func _community_pantry_receipt() -> String:
	return "story:e3:community_pantry:%d" % Game.day

func _take_community_ingredients(npc: Dictionary) -> void:
	if not Game.community_meal_pending() or world.region != DoraKitchen.AREA:
		return
	var missing := Game.community_ingredients_missing()
	if missing.is_empty() or Game.reward_receipts.has(_community_pantry_receipt()):
		return
	var result := Game.grant_reward(_community_pantry_receipt(),
		{"source": "story", "money": 0, "items": missing}, false)
	if not result.success:
		ui.toast(result.message)
		return
	_save_story_update("Dora separou os ingredientes que faltavam para a mesa.")
	_show_dora_meal(npc)

func _show_teo_observations(npc: Dictionary) -> void:
	var choices: Array[Dictionary] = [
		{"label": "Abrir o caderno da praça", "callback": _show_school_journal},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), School.journal_line(Game), choices,
		village_portrait_frames(npc.id, "observation"), npc.id)

func _show_caio_comb(npc: Dictionary) -> void:
	var status := _resident_request_status(Apiary.REQUEST_ID)
	if status.is_empty():
		super.show_npc(npc)
		return
	var choices: Array[Dictionary] = [
		{"label": "Pedidos deste morador", "callback": func(): show_sides(npc.id, _show_caio_comb.bind(npc))},
		{"label": "Ler o caderno", "callback": _show_caio_lesson},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), Apiary.CAIO_REQUEST_LINES[status], choices,
		village_portrait_frames(npc.id, "comb"), npc.id)

func _show_ines_seeds(npc: Dictionary) -> void:
	var choices: Array[Dictionary] = [
		{"label": "Examinar as bandejas", "callback": _show_ines_sorting},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), Apiary.INES_SORTING_LINES[Game.flag(Apiary.SEED_FLAG)], choices,
		village_portrait_frames(npc.id, "sorting"), npc.id)

func _show_lia_notebook(npc: Dictionary) -> void:
	var status := _resident_request_status(LiaFieldRoom.REQUEST_ID)
	if status.is_empty():
		super.show_npc(npc)
		return
	var choices: Array[Dictionary] = [
		{"label": "Pedidos deste morador", "callback": func(): show_sides(npc.id, _show_lia_notebook.bind(npc))},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), LiaFieldRoom.REQUEST_LINES[status], choices,
		village_portrait_frames(npc.id, "notebook"), npc.id)

func _show_flora_potting(npc: Dictionary) -> void:
	var status := _resident_request_status(FloraShop.REQUEST_ID)
	if status.is_empty():
		super.show_npc(npc)
		return
	var choices: Array[Dictionary] = [
		{"label": "Pedidos deste morador", "callback": func(): show_sides(npc.id, _show_flora_potting.bind(npc))},
		{"label": "Ver mercadorias e serviços", "callback": show_shop.bind(npc)},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), FloraShop.REQUEST_LINES[status], choices,
		village_portrait_frames(npc.id, "flower"), npc.id)

func _show_nilo_counter(npc: Dictionary) -> void:
	var choices: Array[Dictionary] = [
		{"label": "Ver mercadorias e serviços", "callback": show_shop.bind(npc)},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), NiloShop.COUNTER_GREETING, choices,
		village_portrait_frames(npc.id, "seeds"), npc.id)

func _shop_service_note(npc: Dictionary) -> String:
	if npc.id != NiloShop.OWNER or not expanded_exteriors:
		return ""
	var state: Dictionary = npc_states.get(NiloShop.OWNER, {})
	if world.region == NiloShop.AREA and state.get("area") == NiloShop.AREA \
			and state.get("routine_key") == NiloShop.COUNTER_SHIFT \
			and NiloShop.destination(Game.minutes, Game.is_raining()).key == NiloShop.COUNTER_SHIFT:
		return ""
	return NiloShop.catalog_note(Game.minutes, Game.is_raining())

func _show_nara_rope(npc: Dictionary) -> void:
	var status := _resident_request_status(BoatWorkshop.REQUEST_ID)
	if status.is_empty():
		super.show_npc(npc)
		return
	var cue := "knot" if status == "completed" else "fray"
	var choices: Array[Dictionary] = [
		{"label": "Pedidos deste morador", "callback": func(): show_sides(npc.id, _show_nara_rope.bind(npc))},
		{"label": "Outros assuntos", "callback": _show_resident_topics.bind(npc)},
		{"label": "Até logo", "callback": ui.close},
	]
	_add_restored_shrine_topic(npc, choices, _show_nara_rope.bind(npc))
	ui.show_village_line(npc.name, npc_portrait(npc.id), BoatWorkshop.REQUEST_LINES[status], choices,
		village_portrait_frames(npc.id, cue), npc.id)

func _resident_request_status(request_id: String) -> String:
	for request: Dictionary in Content.SIDE_QUESTS:
		if request.id == request_id:
			return Story.request_status(Game, request)
	return ""

func _add_personal_talk_options(npc: Dictionary, choices: Array[Dictionary], back: Callable) -> void:
	if npc.id == IaraWork.OWNER and has_tool_slot(5):
		var tip: String
		match Game.season_index():
			0: tip = "Já viu as pétalas de ipê boiando no lago? De dia, a pirapitinga vem beliscar por baixo. É ali que eu lanço."
			2: tip = "Se for ao brejo, repare nas sementes de junco que a corrente carrega. No outono a piaba-de-âmbar acompanha o rastro."
			_: tip = "Quando a última luz some do cais, a traíra sai das estacas. No brejo eu faço o contrário. Vou de dia, atrás do peixe-folha."
		choices.append({"label":"O que anda mordendo a isca?", "callback":_show_resident_followup.bind(npc, tip, back)})
		if Game.flag("talk_rony"):
			var cave_tip := "Leve a vara ao terceiro piso da Aurora. Tem uma margem de pedra lá embaixo. De dia o cascudo se agarra à parte clara. Já o mussum espera escurecer."
			choices.append({"label":"Dá para pescar na Aurora?", "callback":_show_resident_followup.bind(npc, cave_tip, back)})
	super._add_personal_talk_options(npc, choices, back)

func _show_casual_resident(npc: Dictionary) -> void:
	Game.talk(npc.id)
	_show_resident_topics(npc)

func _show_resident_topics(npc: Dictionary, previous_request: String = "") -> void:
	var request := _resident_side_request(npc.id)
	var status := "" if request.is_empty() else Story.request_status(Game, request)
	var state: Dictionary = npc_states.get(npc.id, {})
	var shift: String = state.get("routine_key", "")
	var birthday := Game.birthday(npc.id)
	var moving: bool = state.get("moving", false)
	var encounter := ResidentDialogue.everyday(npc.id, shift, moving, birthday)
	if npc.id == IaraWork.OWNER and not birthday and not moving:
		var here := IaraWork.daily_talk(world.region, shift, Game.is_raining())
		if not here.is_empty():
			encounter = here
	var line: String = encounter.line
	var request_line := ""
	if status in ["accepted", "ready"] or (status == "completed" and previous_request in ["accepted", "ready"]):
		var lines: Dictionary = REQUEST_DIALOGUE.get(request.id, ResidentDialogue.REQUEST_LINES.get(request.id, {}))
		request_line = lines.get(status, "")
	if not request_line.is_empty():
		line = request_line
	elif npc.id == FloraShop.OWNER and Game.flag("shrine_leaves") and not birthday:
		line = FloraShop.LEAVES_RESTORED_LINE
	if world.region == "lake" and not state.get("moving", false):
		if shift == "lake_delivery":
			line = "A caixa do lago está seca por dentro. Quando voltar à praça, registro as cartas que vieram por aqui."
		elif shift == "lake_survey":
			line = "Do píer, a curva parece mais curta do que é no papel. Quero ver onde o caminho começa a enganar."

	var back := _show_resident_topics.bind(npc, status)
	var choices: Array[Dictionary] = []
	if line == encounter.line and not encounter.topic.is_empty():
		var topic: Array = encounter.topic
		choices.append({"label": topic[0], "callback": _show_resident_followup.bind(npc, topic[1], back)})
	if status in ["offered", "accepted", "ready"]:
		var action: String = {"offered": "Pedidos deste morador", "accepted": "Acompanhar o pedido", "ready": "Entregar materiais"}[status]
		choices.append({"label": action, "callback": show_sides.bind(npc.id, back)})
	if npc.id == DaviWorkshop.OWNER and Game.flag(DaviWorkshop.DRAWING_FLAG):
		choices.append({"label": DaviWorkshop.SURVEY_TITLE, "callback": _show_davi_survey.bind(npc)})
	_add_well_repair_topic(npc, choices)
	_add_clovis_core_topic(npc, choices)
	_add_restored_shrine_topic(npc, choices, back)
	if npc.id == FloraShop.OWNER and Game.flag("shrine_leaves") and line != FloraShop.LEAVES_RESTORED_LINE:
		choices.push_front({"label": "Perguntar pela nascente",
			"callback": _show_resident_followup.bind(npc, FloraShop.LEAVES_RESTORED_LINE, back)})
	if npc.id in ["nilo", "bento", "dora", "flora", "iara", "mara"]:
		var label := "Ver mercadorias e serviços" if _shop_service_note(npc).is_empty() else "Consultar catálogo"
		choices.append({"label": label, "callback": show_shop.bind(npc, back)})
	if not Game.gifted_today.has(npc.id):
		choices.append({"label": "Dar presente de aniversário" if birthday else "Oferecer presente",
			"callback": show_gifts.bind(npc, back)})
	_add_personal_talk_options(npc, choices, back)
	choices.append({"label": "Até logo", "callback": ui.close})
	ui.show_village_line(npc.name, npc_portrait(npc.id), line, choices,
		village_portrait_frames(npc.id, "listen"), npc.id)

func _add_restored_shrine_topic(npc: Dictionary, choices: Array[Dictionary], back: Callable) -> void:
	if npc.id == MaraWorkshop.OWNER and Game.flag(Echoes.SIGNAL):
		choices.push_front({"label": "Conversar sobre o arquivo dos ecos",
			"callback": _show_resident_followup.bind(npc, Echoes.MARA_RESTORED, back)})
		return
	if not Game.flag(Waters.SIGNAL) or npc.id not in ["iara", BoatWorkshop.NARA]:
		return
	var line := Waters.IARA_RESTORED if npc.id == "iara" else Waters.NARA_RESTORED
	choices.push_front({"label": "Conversar sobre a água que voltou", "callback": _show_resident_followup.bind(npc, line, back)})

func _show_resident_followup(npc: Dictionary, line: String, back: Callable) -> void:
	var choices: Array[Dictionary] = [
		{"label": "Voltar à conversa", "callback": back},
		{"label": "Até logo", "callback": ui.close},
	]
	ui.show_village_line(npc.name, npc_portrait(npc.id), line, choices,
		village_portrait_frames(npc.id, "listen"), npc.id, back)

func social_calendar_festivals(season: int) -> Array[Dictionary]:
	var day := posmod(Game.day - 1, 14) + 1 if season == Game.season_index() else 0
	return FestivalCalendar.for_season(season, day, Game.minutes)

func _festival() -> Dictionary:
	return FestivalCalendar.active_event(Game.season_index(), Game.day, Game.minutes)

func _local_festival() -> Dictionary:
	var event := _festival()
	return event if world != null and event.get("region") == world.region else {}

func _prepare_seasonal_scenery(ordered: Array) -> void:
	if started and world != null:
		_traditions.prepare(self, _local_festival(), ordered)

func interact_at_pointer(point: Vector2) -> bool:
	if started and point.is_finite() and not ui.modal and dash_timer<=0 and tool_action_timer<=0 and not sword_active and net_timer<=0 and fishing==null:
		var event:=_local_festival()
		if not event.is_empty():
			var hit:=ReturnFair.target(Game,world,hero) if event.id==ReturnFair.ID else SeasonalFestivals.target(Game,world,hero,event.id)
			if _traditions.pointer(event,hit,point):
				if event.id==ReturnFair.ID:_use_fair_station(hit.index)
				else:_use_seasonal_station(event.id,hit.index)
				return true
	return super.interact_at_pointer(point)

func draw_visual_prop(object: Dictionary) -> void:
	if object.has("tradition"):
		_traditions.draw(self,object)
		return
	super.draw_visual_prop(object)

func find_nearest() -> void:
	super.find_nearest()
	var event := _local_festival()
	if event.is_empty():
		return
	var target := ReturnFair.target(Game, world, hero) if event.id == ReturnFair.ID \
		else SeasonalFestivals.target(Game, world, hero, event.id)
	if target.is_empty():
		return
	var position := Vector2.INF
	match nearest.get("kind"):
		"npc": position = npc_position(nearest.data)
		"resource": position = nearest.data.pos
		_: position = nearest.get("pos", Vector2.INF)
	if hero.distance_squared_to(target.pos) >= hero.distance_squared_to(position):
		return
	target.kind = "festival"
	target.id = event.id
	nearest = target

func interact() -> void:
	if not _local_festival().is_empty() and dash_timer <= 0 and tool_action_timer <= 0 and not sword_active and net_timer <= 0 and fishing == null:
		find_nearest()
		if nearest.get("kind") == "festival":
			if nearest.id == ReturnFair.ID:
				_use_fair_station(nearest.index)
			else:
				_use_seasonal_station(nearest.id, nearest.index)
			return
	super.interact()

func play_tradition_gesture(_kind: String) -> void:
	sfx("action")


func _use_fair_station(index: int) -> void:
	if index < 0:
		_show_fair_board()
		return
	var name: String = ReturnFair.GOODS[index].name
	if ReturnFair.displayed(Game) & (1 << index):
		ui.toast("Na banca · " + name)
	elif ReturnFair.carried(Game) < 0:
		ui.toast("Bancada de %s. As cestas estão na mesa de distribuição." % name.to_lower())
	else:
		var result := ReturnFair.place(Game, index)
		if result.success:
			_traditions.gesture(self, "place", index)
			play_tradition_gesture("fair_place")
			_save_story_update(result.message)
		else:
			ui.toast(result.message)

func _show_fair_board() -> void:
	TraditionBoard.new().read(self, _local_festival())

func _take_fair_basket(slot: int) -> void:
	if _local_festival().get("id") != ReturnFair.ID or hero.distance_to(ReturnFair.BOARD) >= 29.0:
		return
	if ReturnFair.pick_up(Game, slot):
		_traditions.gesture(self, "pick", slot)
		ui.close()
		play_tradition_gesture("fair_pick")
		_save_story_update("O nome no tecido indica onde deixar a cesta de %s." % str(ReturnFair.GOODS[slot].name).to_lower())

func _use_seasonal_station(id: String, index: int) -> void:
	var event := _local_festival()
	var site: Dictionary = SeasonalFestivals.SITES[id]
	if index < 0:
		TraditionBoard.new().read(self,event)
		return
	if not SeasonalFestivals.enrolled(Game, id):
		ui.toast("Passe primeiro pelo ponto de encontro do festival.")
	elif SeasonalFestivals.progress(Game, id) & (1 << index):
		ui.toast("Registrado · " + str(site.names[index]))
	elif id == SeasonalFestivals.VIGIL:
		if _festival_observation.is_empty():
			_festival_observation = {"origin": hero, "index": index, "elapsed": 0.0}
			ui.toast("Fique quieto por um instante.")
	else:
		_record_seasonal_activity(id, index)

func _join_seasonal_activity(id: String) -> void:
	var site: Dictionary = SeasonalFestivals.SITES[id]
	if _local_festival().get("id") != id or hero.distance_to(site.board) >= 28.0 or SeasonalFestivals.enrolled(Game, id):
		return
	SeasonalFestivals.join(Game, id)
	if id == SeasonalFestivals.LIGHTS: _traditions.gesture(self, "light", -1)
	if id == SeasonalFestivals.ROOTS: _traditions.gesture(self, "receive", -1)
	ui.close()
	match id:
		SeasonalFestivals.LIGHTS: play_tradition_gesture("lights_light")
		SeasonalFestivals.VIGIL: play_tradition_gesture("vigil_book")
		SeasonalFestivals.ROOTS: play_tradition_gesture("roots_receive")
	var cue: String = {
		SeasonalFestivals.LIGHTS: "As luzes refletem além do fim do píer.",
		SeasonalFestivals.VIGIL: "Procure as três marcas na passarela.",
		SeasonalFestivals.ROOTS: "Três mudas prontas. Procure os viveiros ao redor do poço.",
	}[id]
	_save_story_update(cue)

func _record_seasonal_activity(id: String, index: int) -> void:
	var result := SeasonalFestivals.record(Game, id, index)
	if result.success:
		if id == SeasonalFestivals.ROOTS:
			_traditions.gesture(self, "plant", index)
			play_tradition_gesture("roots_plant")
		elif id == SeasonalFestivals.VIGIL:
			play_tradition_gesture("vigil_record")
		# The qualifying light-night catch is already voiced by finish_fishing.
		_save_story_update(result.message)
	else:
		ui.toast(result.message)

func _update_festival_observation(delta: float) -> void:
	if _festival_observation.is_empty() or ui.modal:
		return
	if _local_festival().get("id") != SeasonalFestivals.VIGIL:
		_festival_observation.clear()
		return
	if hero.distance_to(_festival_observation.origin) > SeasonalFestivals.OBSERVE_RADIUS:
		_festival_observation.clear()
		ui.toast("O inseto se escondeu. Volte à marca e fique quieto.")
		return
	_festival_observation.elapsed += delta
	if _festival_observation.elapsed >= SeasonalFestivals.OBSERVE_SECONDS:
		var index: int = _festival_observation.index
		_festival_observation.clear()
		_record_seasonal_activity(SeasonalFestivals.VIGIL, index)

func finish_fishing(session: ValeFishingSession, success: bool, reason: String) -> void:
	var event := _local_festival()
	var qualifying: bool = fishing == session and success and reason == "caught" and event.get("id") == SeasonalFestivals.LIGHTS \
		and SeasonalFestivals.LIGHTS_SHORE.has_point(bobber) and SeasonalFestivals.enrolled(Game, SeasonalFestivals.LIGHTS) \
		and not SeasonalFestivals.complete(Game, SeasonalFestivals.LIGHTS)
	var catch_receipt := "fishing:" + fishing_session_id
	super.finish_fishing(session, success, reason)
	if qualifying and Game.reward_receipts.has(catch_receipt):
		_record_seasonal_activity(SeasonalFestivals.LIGHTS, 0)

func _resident_goal(npc: Dictionary, raining: bool) -> Dictionary:
	var destination := super._resident_goal(npc, raining)
	var event := _festival()
	if not raining and event.get("id") == ReturnFair.ID:
		match str(npc.id):
			"celia":
				return {"area": "town", "key": "market:bread", "target": Routines.WORK_POINTS.celia[2].target,
					"label": "Arrumando os pães na feira"}
			"bento":
				return {"area": "town", "key": "market:repairs", "target": Routines.WORK_POINTS.celia[0].target,
					"label": "Conferindo as ferragens da feira"}
	elif not raining and not event.is_empty() and SeasonalFestivals.SITES.has(event.id):
		var site: Dictionary = SeasonalFestivals.SITES[event.id]
		var target: Vector2 = site.hosts.get(npc.id, Vector2.INF)
		if target.is_finite():
			var guiding: bool = npc.id == "rony" and (not Game.flag("boss4") or RonyEscort.active(Game))
			var preparing_meals: bool = npc.id == DoraKitchen.OWNER and Game.community_meal_pending()
			if not guiding and not preparing_meals:
				return {"area": event.region, "key": "festival:" + str(event.id), "target": target, "label": site.role}
	if npc.id == "bento" and forge_station.is_finite() and destination.area == WORKSHOP \
			and destination.target == Routines.HOME_POINTS.bento[1]:
		destination.target = forge_station
	return destination

func _process(delta: float) -> void:
	super._process(delta)
	_update_festival_observation(delta)
	if not started:
		resident_stride.clear()
	elif not ui.modal:
		resident_stride.update(npc_states, world.region, delta, actor_direction)
	resident_work.update(delta, npc_states, world.region, started and not ui.modal, Game.clovis, resident_stride.active)
	var bento: Dictionary = npc_states.get("bento", {})
	_update_bento_motion(bento, delta)
	var ready_to_forge: bool = not forge_frames.is_empty() and started and world.region == WORKSHOP \
		and bento.get("area", "") == WORKSHOP and not bento.get("moving", true) \
		and Vector2(bento.pos).distance_to(forge_station) < 0.1 and not ui.modal and bento_stop_stage < 0
	if not ready_to_forge:
		_forge_time = 0.0
		forge_frame = -1
		return
	_forge_time = fposmod(_forge_time + delta, _forge_duration)
	var until := _forge_time
	for index: int in forge_frames.size():
		until -= float(forge_frames[index].seconds)
		if until < 0.0:
			forge_frame = index
			return

## The enhanced resident controller loads its own sheet on arrival. The
## alternate catalog remains available on demand for exceptional poses.
func prepare_base_resident_art(id: String) -> bool:
	if not expanded_exteriors or id not in _managed_ids:
		return true
	return not (ResidentStride.OPTIONAL_ART.has(id) or resident_stride.actors.has(id) or id in ["celia", "bento"])

func draw_character(id: String, at: Vector2, direction: Vector2, state: String, phase: float,
		height: float = 47.0, tint: Color = Color.WHITE, equipment_kind: String = "",
		tier: int = 0, action_target: Vector2 = Vector2.INF) -> void:
	if ui.conversation_speaker == id and _portrait_clips.has(id):
		state = "idle"
		direction = at.direction_to(hero)
	if state == "idle" and not ui.modal:
		var work := resident_work.pose(id)
		if not work.is_empty():
			if id == "iara" and work.has("grip"):
				var progress := resident_work.progress(id)
				var rig := IaraFishing.sample(at, work, progress, height / resident_work.native_height)
				IaraFishing.draw(self, rig, progress, tint)
			_draw_registered(resident_work.texture_for(id), work, at, height * 48.0 / resident_work.native_height, tint)
			return
	# Keep the planted step under a pause overlay. A conversation speaker
	# already switched to an idle pose facing the player above.
	if state == "walk" or (state == "idle" and not ui.modal):
		var repaired := resident_stride.pose(id)
		if not repaired.is_empty():
			_draw_resident_stride(id, repaired, at, height, tint)
			return
	if state == "idle":
		var standing := resident_stride.idle_pose(id, actor_direction(direction))
		if not standing.is_empty():
			_draw_resident_stride(id, standing, at, height, tint, not ui.modal)
			return
	if id == "bento":
		var heading := actor_direction(direction)
		var cell := {}
		if state == "idle" and forge_frame >= 0 and not ui.modal:
			cell = forge_frames[forge_frame]
		elif state == "walk" or (state == "idle" and bento_stop_stage >= 0):
			if not _walk_visual_bento.is_empty():
				var scale := height / 48.0
				var anchor := (Vector2(32, 60) + Vector2(Footing.MARGIN)) * scale
				var destination := Rect2((at - anchor).round(), (Vector2(Footing.SIZE) * scale).round())
				draw_texture_rect(_walk_visual_bento.texture, destination, false, tint)
				return
			cell = _bento_pose
		elif state == "idle":
			cell = bento_idle.get(heading, {})
		if not cell.is_empty():
			_draw_registered(_bento_atlas, cell, at, height, tint)
			return
	var active:=id=="hero" and state in ["idle","run","walk"] and _traditions.has_object(self)
	var pose:=held_hand_pose(at,{"state":state,"direction":actor_direction(direction),"vector":direction,"phase":phase}) if active else {}
	if active and pose.behind:
		_traditions.carry(self,pose.position)
	super.draw_character(id, at, direction, state, phase, height, tint, equipment_kind, tier, action_target)
	if active and not pose.behind:
		_traditions.carry(self,pose.position)

func _draw_resident_stride(id: String, cell: Dictionary, at: Vector2, height: float, tint: Color, use_visual: bool = true) -> void:
	var scale := height / resident_stride.native_height
	var margin := Vector2(Footing.MARGIN)
	var origin := (at - (Vector2(32, 60) + margin) * scale).round()
	var visual: Dictionary = resident_stride.active.get(id, {}).get("visual", {}) if use_visual else {}
	if not visual.is_empty():
		var destination := Rect2(origin, (Vector2(Footing.SIZE) * scale).round())
		draw_texture_rect(visual.texture, destination, false, tint)
		return
	var bounds: Array = cell.rect
	var offset := Vector2(cell.offset[0], cell.offset[1])
	var size := (Vector2(bounds[2], bounds[3]) * scale).round()
	var destination := Rect2(origin + ((offset + margin) * scale).round(), size)
	draw_texture_rect_region(resident_stride.texture_for(id), destination, Rect2(bounds[0], bounds[1], bounds[2], bounds[3]), tint)

func _update_bento_motion(bento: Dictionary, delta: float) -> void:
	if bento_walk.is_empty() or not started or bento.get("area", "") != world.region:
		_clear_bento_motion()
		return
	if ui.modal:
		return
	var heading := actor_direction(bento.facing)
	if not bento.moving:
		_update_bento_stop(bento, heading, delta)
		return
	var distance: float = bento.distance
	if distance < 1.0 and bento_stop_stage >= 0 and _bento_heading == heading:
		_bento_phase_offset = bento_gait_distance
		bento_resumed_recovery = true
		_bento_start_heading = ""
	elif distance < 1.0 and (bento_walk_index < 0 or bento_stop_stage >= 0):
		_bento_support.reset()
		_bento_phase_offset = float(bento_start_phase)
		_bento_start_heading = heading
		bento_resumed_recovery = false
	elif heading != _bento_start_heading:
		_bento_start_heading = ""
	bento_gait_distance = distance + _bento_phase_offset
	bento_walk_index = posmod(floori(bento_gait_distance), stride_pixels)
	bento_start_index = floori(distance)
	if _bento_start_heading.is_empty() or bento_start_index >= bento_start[heading].size():
		bento_start_index = -1
	_bento_pose = bento_start[heading][bento_start_index] if bento_start_index >= 0 else bento_walk[heading][bento_walk_index]
	var heel: Array = _bento_pose.sole
	var anchor := (Vector2(bento.pos) - Vector2(32, 60)).round() + Vector2(heel[0], heel[1])
	var solution := _bento_support.solve(heading, bento_walk_index, bento_gait_distance / stride_pixels, anchor, bento_start_index)
	_bento_last_shift = solution.shift
	_walk_visual_bento = {} if _bento_last_shift == Vector2i.ZERO \
		else _bento_support.compose(heading, bento_walk_index, _bento_last_shift, -1, bento_start_index)
	bento_ground_contact = solution.contact
	bento_released_support = solution.released
	bento_walk_views[heading] = true
	_bento_heading = heading
	_bento_last_position = bento.pos
	_bento_stop_elapsed = 0.0
	bento_stop_stage = -1

func _clear_bento_motion() -> void:
	_bento_support.reset()
	_bento_pose = {}
	_walk_visual_bento = {}
	_bento_start_heading = ""
	_bento_phase_offset = 0.0
	bento_walk_index = -1
	bento_start_index = -1
	bento_stop_stage = -1
	bento_resumed_recovery = false

func _update_bento_stop(bento: Dictionary, heading: String, delta: float) -> void:
	if bento_walk_index < 0 or heading != _bento_heading \
			or Vector2(bento.pos).distance_squared_to(_bento_last_position) > 0.01:
		_clear_bento_motion()
		return
	_bento_stop_elapsed += delta
	if _bento_stop_elapsed >= BENTO_STOP_TIMES.back():
		_clear_bento_motion()
		return
	bento_stop_stage = 0 if _bento_stop_elapsed < BENTO_STOP_TIMES[0] else (1 if _bento_stop_elapsed < BENTO_STOP_TIMES[1] else 2)
	_bento_pose = bento_stop[heading][bento_walk_index][bento_stop_stage] if bento_start_index < 0 \
		else bento_start_stop[heading][bento_start_index][bento_stop_stage]
	# The final pose has already traveled 72% toward its new resting heel.
	var shift := _bento_last_shift if bento_stop_stage < 2 else Vector2i((Vector2(_bento_last_shift) * 0.28).round())
	_walk_visual_bento = {} if shift == Vector2i.ZERO \
		else _bento_support.compose(heading, bento_walk_index, shift, bento_stop_stage, bento_start_index)

func npc_name_lift(id: String) -> float:
	if id == "iara" and not ui.modal and resident_work.pose(id).has("grip"):
		return 86.0
	return super.npc_name_lift(id)

func draw_npc_work(npc: Dictionary, state: Dictionary) -> void:
	if not resident_work.claims_station(npc.id, state) and (npc.id != "bento" or forge_frame < 0):
		super.draw_npc_work(npc, state)

func draw_interior_prop(object: Dictionary) -> void:
	super.draw_interior_prop(object)
	if object.get("asset", "") == RonyShelter.TABLE_ID:
		_draw_rony_log()
	if object.get("asset", "") != "bento_anvil" or forge_frame < 0 or ui.modal:
		return
	var foreground: Dictionary = forge_frames[forge_frame].get("over_anvil", {})
	if not foreground.is_empty():
		_draw_registered(_bento_atlas, foreground, forge_station, 48.0, Color.WHITE)
	if forge_frame == STRIKE_FRAME:
		var hit_elapsed := _forge_time - float(forge_frames[0].seconds) - float(forge_frames[1].seconds)
		var lifetime := float(forge_frames[STRIKE_FRAME].seconds)
		var fraction := clampf(hit_elapsed / lifetime, 0.0, 1.0)
		for direction: Vector2 in [Vector2(-8, -7), Vector2(3, -10), Vector2(8, -5)]:
			var pixel := (ANVIL_CONTACT + direction * fraction).round()
			draw_rect(Rect2(pixel, Vector2(2, 2)), Color(1.0, 0.64, 0.24, 1.0 - fraction))

func _draw_rony_page() -> void:
	var corner := RonyShelter.LOG_PAGE - Vector2(4, 2)
	draw_rect(Rect2(corner, Vector2(8, 5)), Color("8d663d"))
	draw_rect(Rect2(corner, Vector2(7, 4)), Color("ddc59b"))
	draw_line(corner + Vector2(1, 2), corner + Vector2(5, 2), Color("8e7354"))

func _draw_rony_log() -> void:
	_draw_rony_page()
	var work := resident_work.pose("rony")
	if not work.is_empty() and not ui.modal:
		if resident_work.frames.rony == 2:
			draw_rect(Rect2(RonyShelter.LOG_PAGE, Vector2(2, 1)), Color("463329"))
		_draw_registered(resident_work.texture_for("rony"), work.over_table, RonyShelter.LOG_STATION,
			52.0 * 48.0 / resident_work.native_height, Color.WHITE)
