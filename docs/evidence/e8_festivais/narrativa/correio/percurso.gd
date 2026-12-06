extends SceneTree
## A private, deterministic stage and an ordinary keyboard for every decision.
const Driver = preload("res://tests/real_input_driver.gd")
const ScriptText = preload("res://scripts/festivals/letter_story.gd")
var Stage:Script
var scene:Node
var game:Node
var keys:RefCounted
var checks:Array[String]=[]
var errors:Array[String]=[]
var records:Array[Dictionary]=[]
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var screen:=DisplayServer.get_name()!="headless"
var count:=0

func _initialize()->void:
	run.call_deferred()

func check(ok:bool,message:String)->bool:
	checks.append(message)
	if not ok:
		errors.append(message)
		push_error(message)
	return ok

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		push_error("Forneça perfil e saída isolados.")
		quit(2)
		return
	game=root.get_node("Game")
	Stage=load("res://scripts/festivals/stage.gd")
	scene=load("res://scenes/release.tscn").instantiate()
	if not scene.has_method("_festival_write_letter"):
		push_error("O Correio não foi integrado à campanha de distribuição.")
		scene.free()
		quit(2)
		return
	scene.save_directory="user://e8_correio"
	root.add_child(scene)
	scene.set_process(false)
	keys=Driver.new(scene)
	await exercise()
	finish_run()

func exercise()->void:
	for intent:String in ["coffee","arrived","kept"]:
		if not errors.is_empty():
			break
		setup()
		if intent=="coffee":
			advance(600)
			await meet("baltazar")
			await meet("amelia")
			await meet("teo")
			advance(802)
			await meet("celia")
		else:
			game.minutes=640
		await visit_desk(intent)
		if not errors.is_empty():
			break
		check(game.load_game(),"Reabrir o progresso de "+intent)
		game.sleep_day()
		check(game.day==5,"Dormir após "+intent)
		if intent!="kept":
			await meet_celia(intent)
		else:
			check(scene._pending_memory("celia").is_empty(),"Não há reação à folha guardada")
		await diary(intent)
	if errors.is_empty():
		await annual()

func finish_run()->void:
	check(keys.failures.is_empty(),"Teclas atingiram os botões esperados")
	var result:={"scene":scene.get_script().resource_path,"engine":Engine.get_version_info().string,
		"screen":screen,"checks":checks,"errors":errors,"pages":records,"input_events":keys.event_count,
		"input":keys.trace,"failures":keys.failures}
	var file:=FileAccess.open(output.path_join(str(get_script().resource_path).get_file().get_basename()+".json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"  ")+"\n")
	file.close()
	print("Correio • %d verificações e %d falhas"%[checks.size(),errors.size()])
	quit(0 if errors.is_empty() else 1)

func setup()->void:
	scene.started=true
	scene.ui.close()
	game.new_game()
	scene.set_up_new_progress()
	for i in range(3):
		game.sleep_day()
	scene.ui.toast_timer=0
	scene.ui.toast_label.hide()
	scene.npc_states.clear()
	game.minutes=480
	scene.set_region("town",Vector2(128,560),false)
	scene.update_npcs(.01)
	scene.update_camera(.016,true)
	check(game.day==4,"Chegar à primavera 4")
	check(not scene._festival_at_desk(4),"Escrita indisponível na montagem")

func advance(target:int)->void:
	while game.minutes<target:
		game.tick(.05)
		scene.update_npcs(.05)

func meet(id:String)->void:
	check(scene._resident_at_festival(id),"Chegada física de "+id)
	if not await approach(id):
		return
	var talk:Dictionary=scene.Residents.dialogue("post",id,scene._roster_context("post"))
	await see("morador_"+id,talk.line)
	if await button(talk.ask):
		await see("detalhe_"+id,talk.aside)
	await button("Até mais")

func approach(id:String)->bool:
	var state:Dictionary=scene.npc_states[id]
	if scene.world.region!=state.area:
		scene.set_region(state.area,state.pos+Vector2(0,20),false)
	for d:Vector2 in [Vector2(0,14),Vector2(-16,0),Vector2(16,0),Vector2(0,-17)]:
		scene.hero=scene.npc_states[id].pos+d
		scene.find_nearest()
		if scene.nearest.get("kind")=="npc" and scene.nearest.get("id")==id:
			break
	if not check(scene.nearest.get("id")==id,"Seleção de "+id):
		return false
	scene.queue_redraw()
	await keys.tap_key(KEY_E)
	if not check(scene.ui.modal,"E abre conversa com "+id):
		return false
	return true

func visit_desk(intent:String)->void:
	var destination:Vector2=Stage.LETTER+Vector2(0,-23)
	scene.hero=destination
	scene.find_nearest()
	check(scene._festival_at_desk(4),"Acesso pelo norte da mesa")
	await keys.tap_key(KEY_E)
	if not check(scene.ui.screen_id=="festival_letter","E abre a mesa"):
		return
	var before:Array=game.festival_history("post")
	var flags:Dictionary=game.flags.duplicate(true)
	var inv:Dictionary=game.inventory.duplicate(true)
	if intent=="coffee":
		await see("convite","A chave continua")
		await button("Deixar para depois")
		check(game.festival_letter(4).is_empty(),"Recusa deixa folha disponível")
		await keys.tap_key(KEY_E)
	await button("Lembrar da viagem")
	if intent=="coffee":
		await see("rascunho","Não mandei.")
	await button("Pegar papel")
	if intent=="coffee":
		await see("escolha","dizer hoje?")
		await button("Cheguei.")
		await button("Mudar o texto")
		await button("Convidar")
		scene.hero=destination+Vector2(120,0)
		await button("Enviar")
		check(game.festival_letter(4).is_empty(),"Confirmação longe da mesa não escreve")
		scene.hero=destination
		scene.find_nearest()
		await keys.tap_key(KEY_E)
		await button("Lembrar da viagem")
		await button("Pegar papel")
	var name:String={"coffee":"Convidar","arrived":"Cheguei.","kept":"Guardar a folha"}[intent]
	await button(name)
	await see("revisao_"+intent,ScriptText.words(intent,{}))
	check(game.festival_letter(4).is_empty(),"Revisão de "+intent+" ainda não grava")
	await button("Guardar no diário" if intent=="kept" else "Enviar")
	await see("decisao_"+intent,"Meu correio")
	check(game.festival_letter(4).get("intent")==intent,"Carta registrada em "+intent)
	check(game.flags==flags and game.inventory==inv,"Carta não altera itens nem missão")
	check(game.festival_history("post")==before,"Álbum público idêntico após decisão privada")
	check(game.festival_letter(4,"teo").is_empty(),"Téo não sabe a decisão privada")
	check(game.festival_letter(4,"celia").is_empty()==(intent=="kept"),"Célia recebe apenas o que lhe foi enviado")
	check(scene._pending_memory("celia").is_empty(),"Ainda não há resposta no dia 4")
	await button("Voltar à praça")
	await keys.tap_key(KEY_E)
	await button("Voltar à praça")

func meet_celia(intent:String)->void:
	scene.npc_states.clear()
	scene.update_npcs(.02)
	if not await approach("celia"):
		return
	await see("saudacao_"+intent,"Li seu bilhete")
	await button("Outra hora")
	check(not game.festival_echo_seen("post",4,"celia_letter"),"Adiar não consome resposta")
	await keys.tap_key(KEY_E)
	await button("Ficar com Célia")
	if intent=="coffee":
		for idx:int in range(3):
			if idx>0:
				await button("Ficar com Célia")
			await button("Continuar")
			if idx==0:
				await see("acucar","com duas de açúcar?")
			var option:Dictionary=ScriptText.SUGAR[idx]
			await button(option.answer)
			await see("resposta_"+option.id,option.line)
			if idx<2:
				await keys.tap_key(KEY_ESCAPE)
				check(not game.festival_echo_seen("post",4,"celia_letter"),"Pausa preserva reação")
		await button("Continuar")
		await see("saudade",ScriptText.LAST_COFFEE)
	else:
		await button("Continuar")
		await button("Continuar")
		await see("caneca","junto das de todo dia")
	check(not game.festival_echo_seen("post",4,"celia_letter"),"Última fala ainda não marcada")
	await button("Guardar lembrança")
	check(game.festival_echo_seen("post",4,"celia_letter"),"Lembrança confirmada")
	check(game.load_game() and scene._pending_memory("celia").is_empty(),"Recarregar não repete reação")

func diary(intent:String)->void:
	scene.show_journal()
	await button("Meu correio")
	await see("leitura_"+intent,ScriptText.words(intent,{}))
	await button("Voltar ao diário")
	scene.ui.close()

func annual()->void:
	game.day=60
	game.minutes=710
	game.dungeon_state=game.Explorations.empty(game.world_seed,game.day)
	scene.set_region("town",Stage.LETTER+Vector2(0,16),false)
	scene.find_nearest()
	await keys.tap_key(KEY_E)
	await see("retorno","Ainda tenho a folha")
	await button("Pegar papel")
	await button("Cheguei.")
	await button("Enviar")
	await button("Voltar à praça")
	check(game.festival_letters().size()==2,"Duas edições no diário")
	scene.show_journal()
	await button("Meu correio")
	await see("recente","Cheguei.")
	await button("Mais antiga")
	await see("anterior","Hoje, a folha")
	await button("Mais recente")
	await button("Voltar ao diário")
	scene.ui.close()

func button(label:String)->bool:
	if not errors.is_empty():
		return false
	return check(await keys.activate_button(label),"Ativar "+label)

func see(name:String,text:String)->void:
	if not errors.is_empty():
		return
	await keys.settle()
	var words:=PackedStringArray()
	var buttons:=PackedStringArray()
	for n:Node in scene.ui.panel.find_children("*","Label",true,false):
		if n.is_visible_in_tree():
			words.append(n.text)
	for n:Node in scene.ui.panel.find_children("*","Button",true,false):
		if n.is_visible_in_tree():
			buttons.append(n.text)
	check(text in " ".join(words),"Texto em "+name)
	if scene.ui.screen_id in ["festival_letter","festival_letter_echo","festival_mail_diary"]:
		check_layout(name)
	records.append({"name":name,"words":words,"buttons":buttons,"screen":scene.ui.screen_id})
	if screen:
		scene.update_camera(.016,true)
		scene.world.queue_redraw()
		scene.queue_redraw()
		await process_frame
		var image:Control=scene.ui.panel.find_child("LetterPicture",true,false)
		if image and image.get("_scripted"):
			for frame in 85:
				image._process(1.0/60.0)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(output.path_join(name+".png"))

func check_layout(name:String)->void:
	var scroll:ScrollContainer=scene.ui.panel.find_child("LetterPageScroll",true,false)
	var body:Label=scene.ui.panel.find_child("LetterText",true,false)
	check(scroll.get_global_rect().grow(.1).encloses(body.get_global_rect()),"Fala inteira em "+name)
	var sheet:Control=scene.ui.panel.find_child("LetterPicture",true,false)
	var note:Label=sheet.find_child("Inscription",true,false)
	if note:
		var area:Rect2=sheet.paper_rect()
		check(area.grow(.1).encloses(note.get_rect()),"Inscrição dentro da folha em "+name)
