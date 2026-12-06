extends "res://tests/test_e3_exteriors.gd"
## Visit an actual birthday. Walk, gather flowers, sleep and deliver in
## person. Only the actions sent to the game change the ledger.
const Session=preload("res://docs/evidence/e9_interface/escrita/sessao.gd")
var compact:="--compact" in OS.get_cmdline_user_args()
var social:Node
var economy:Node
var inputs_log:Array[Dictionary]
var mode:="teclado"
var tracker:Driver

func _start()->void:
	social=Session.attach(self)
	if not social:return
	economy=root.get_node("Game")
	tracker=Driver.new(social)
	if DisplayServer.get_name()!="headless":capture_dir=OS.get_environment(Session.OUTPUT)
	Input.emulate_mouse_from_touch=compact
	var ok:=await _begin()
	var f:=FileAccess.open(OS.get_environment(Session.OUTPUT).path_join("visitas.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(inputs_log))
	f.close()
	await Session.finish(self,social,tracker,"aniversário",ok,PackedStringArray(failures))

func _read_button(title:String)->Button:
	if not social.ui.panel:return null
	for button:Button in social.ui.panel.find_children("*","Button",true,false):
		if button.is_visible_in_tree() and button.text.begins_with(title) and not button.disabled:return button
	return null

func _point(what:String)->bool:
	await tracker.settle(4)
	var button:=_read_button(what)
	if not button:return _check(false,"Botão indisponível "+what)
	var location:=root.get_final_transform()*button.get_global_rect().get_center()
	if compact:
		mode="toque simulado"
		for down:bool in [true,false]:
			var tap:=InputEventScreenTouch.new()
			tap.index=0;tap.position=location;tap.pressed=down
			Input.parse_input_event(tap)
			Input.flush_buffered_events()
			await tracker.settle()
	else:
		mode="ponteiro"
		await tracker.mouse_click(location)
	return true

func _controller(id:JoyButton)->void:
	mode="controle simulado"
	for down:bool in [true,false]:
		var hit:=InputEventJoypadButton.new()
		hit.button_index=id
		hit.pressed=down
		Input.parse_input_event(hit)
		Input.flush_buffered_events()
		await tracker.settle()

func capture(key:String)->void:
	await tracker.settle(6)
	var focus:=root.gui_get_focus_owner()
	inputs_log.append({"at":key,"device":mode,"day":economy.day,"area":social.world.region,
		"screen":social.ui.screen_id,"focus":str(focus.name) if focus else "",
		"flowers":economy.count("flower"),"affinity":int(economy.relations.get("celia",0)),
		"gifted":economy.gifted_today.has("celia"),"choice":economy.social_events.get("celia_banco",-1),
		"quest":economy.quest_index,"inputs":tracker.event_count})
	print("Etapa ",key)
	await _capture(key)
	mode="teclado"

func _begin()->bool:
	if not await tracker.activate_button("Nova história") or not await tracker.activate_button("Abrir a porta"):return false
	if not await _index_flow():return false
	if not await _campaign_gather(tracker,"flower",2,["farm","town","forest","grove","stone"]):return false
	await capture("04-flores")
	if not await _gift(false):return false
	mode="teclado"
	if not await _sleep_at_home() or not await _sleep_at_home():return false
	await capture("07-aniversario")
	if not await _gift(true):return false
	if not await _exchange():return false
	if not await _remember():return false
	return failures.is_empty()

func _index_flow()->bool:
	var money:int=economy.money
	await tracker.tap_key(KEY_J)
	var minute:float=economy.minutes
	if not await tracker.activate_button("Moradores e aniversários"):return false
	if not await tracker.activate_button("Bento"):return false
	if not await tracker.activate_button("Calendário do vale"):return false
	await tracker.settle(6)
	await _controller(JOY_BUTTON_DPAD_RIGHT)
	await _controller(JOY_BUTTON_DPAD_RIGHT)
	await _controller(JOY_BUTTON_A)
	if not _check(int(social.social_view.selected)==3,"Duas casas à direita selecionam o dia 3"):return false
	await capture("01-calendario")
	if not await tracker.activate_button("Célia ·"):return false
	await capture("02-perfil")
	if not _check(social.social_view.selected=="celia","A data abre a aniversariante"):return false
	await tracker.tap_key(KEY_ESCAPE)
	if not _check(int(social.social_view.selected)==3,"Voltar preserva a data visitada"):return false
	await tracker.tap_key(KEY_ESCAPE)
	if not _check(social.social_view.selected=="bento","Voltar preserva o morador de origem"):return false
	await tracker.tap_key(KEY_ESCAPE)
	await tracker.settle()
	if not _check(str(root.gui_get_focus_owner().name)=="Action_people","Voltar preserva o marca-páginas"):return false
	await capture("03-diario")
	if not await tracker.activate_button("Meus pedidos"):return false
	if not _check(_panel_contains(social,"Nenhum pedido anotado aqui."),"Consultar a lista não aceita pedidos"):return false
	await tracker.tap_key(KEY_ESCAPE)
	if not _check(economy.minutes==minute and economy.money==money and economy.relations.is_empty(),"Navegar não concede moedas ou amizade nem passa o tempo"):return false
	await tracker.tap_key(KEY_ESCAPE)
	return true

func _sleep_at_home()->bool:
	if not await tracker.travel("farm_house") or not await tracker.walk_to_marker("bed",Vector2(3,20)):return false
	await tracker.tap_key(KEY_E)
	return await tracker.activate_button("Descansar até amanhã")

func _talk(want:Array)->bool:
	if not social.ui.modal:
		if not await tracker.travel("town") or not await tracker.approach_npc("celia"):return false
		await tracker.tap_key(KEY_E)
	for i:int in 6:
		for label_:String in want:
			if _read_button(label_):return await tracker.activate_button(label_)
		var moved:=false
		for label_:String in ["Continuar","Responder","Outros assuntos"]:
			if _read_button(label_):
				moved=true
				if not await tracker.activate_button(label_):return false
				break
		if not moved:break
	return _check(false,"Assunto não encontrado · "+str(want))

func _gift(birthday:bool)->bool:
	if not _check(economy.birthday("celia")==birthday,"Dia da entrega confere"):return false
	if not await _talk(["Oferecer presente","Dar presente de aniversário"]):return false
	var count:int=economy.count("flower")
	var name_:String=economy.item_name("flower")
	var before:int=economy.relations.get("celia",0)
	if not await tracker.activate_button(name_):return false
	if not _check(economy.count("flower")==count and int(economy.relations.celia)==before,"Prévia de entrega sem gasto"):return false
	await capture("08-presente" if birthday else "05-previa")
	if not birthday:
		await tracker.tap_key(KEY_ESCAPE)
		if not _check(economy.count("flower")==count and not economy.gifted_today.has("celia"),"Voltar guarda a flor"):return false
		if not await _talk(["Oferecer presente"]):return false
		if not await tracker.activate_button(name_):return false
	var value:int=economy.gift_status("celia","flower").points
	if not await _point("Entregar "+name_):return false
	await capture("09-resposta" if birthday else "06-resposta")
	if not _check(economy.count("flower")==count-1 and economy.gifted_today.has("celia") and int(economy.relations.celia)==mini(100,before+value),"Uma flor entregue e benefício único"):return false
	if not _check(value==(36 if birthday else 18) and social.ui.screen_id=="social_reaction","Aniversário vale em dobro e tem resposta pessoal"):return false
	for i:int in 4:
		if not social.ui.modal:break
		await tracker.tap_key(KEY_ESCAPE)
	return true

func _exchange()->bool:
	var event:Dictionary=economy.available_social_event("celia")
	if not _check(str(event.get("id"))=="celia_banco","Primeira conversa disponível após duas visitas"):return false
	if not await _talk(["Ouvir · "+str(event.title)]):return false
	await tracker.tap_key(KEY_ESCAPE)
	if not _check(not economy.social_events.has(event.id),"Sair preserva a escolha em aberto"):return false
	if not await _talk(["Ouvir · "+str(event.title)]):return false
	for i:int in event.lines.size():
		if not await tracker.activate_button("Continuar"):return false
	await capture("10-escolha")
	if not await tracker.activate_button(event.choices[1].label):return false
	await capture("11-lembranca")
	if not _check(economy.social_events.get(event.id)==1 and _panel_contains(social,event.choices[1].response),"Ramo escolhido conferido"):return false
	if not await tracker.activate_button("Guardar esta lembrança"):return false
	for attempt:int in 4:
		if not social.ui.modal:break
		await tracker.tap_key(KEY_ESCAPE)
	return true

func _remember()->bool:
	var amount:int=economy.relations.celia
	await tracker.tap_key(KEY_ESCAPE)
	if not await tracker.activate_button("Menu principal") or not await tracker.activate_button("Continuar"):return false
	await tracker.tap_key(KEY_J)
	if not await tracker.activate_button("Moradores e aniversários"):return false
	if not await tracker.activate_button("Relembrar · "):return false
	var event:Dictionary=social.Social.events("celia")[0]
	for i:int in event.lines.size():
		if not await tracker.activate_button("Continuar"):return false
	await capture("12-releitura")
	if not _check(economy.social_events[event.id]==1 and amount==economy.relations.celia and _panel_contains(social,event.choices[1].response),"Reabrir e reler preservam a resposta e a amizade"):return false
	if not await tracker.activate_button("Voltar às lembranças"):return false
	return _check(social.social_view.selected=="celia","A releitura retorna à moradora")
