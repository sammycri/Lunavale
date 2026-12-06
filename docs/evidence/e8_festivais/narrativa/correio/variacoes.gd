extends "res://docs/evidence/e8_festivais/narrativa/correio/percurso.gd"

func exercise()->void:
	await public_history()
	await ledger_order()
	await urgent()
	await saves()
	await accessible()

func public_history()->void:
	for stamp:String in ["roof","leaf","boat"]:
		if not errors.is_empty():
			return
		setup()
		advance(602)
		var composition:={"stamp":stamp,"clean":6,"returned":false}
		var existing:Dictionary=game.festival_record("post",4,{"score":100,"distinction":true,"work":composition})
		check(existing.success,"Preparar carimbo "+stamp)
		var before:Dictionary=game.festival_display("post")
		check(game.festival_write_letter(4,"kept").success,"Guardar sem enviar")
		check(game.festival_display("post")==before,"Marca exposta não revela bilhete")
		await approach("teo")
		await see("carimbo_"+stamp,scene.Residents.STAMP_LINES[stamp])
		await button("Até mais")
		check(scene._pending_memory("teo").is_empty(),"Eco ainda não toca no dia 4")
		game.sleep_day()
		scene.npc_states.clear()
		scene.update_npcs(.05)
		await approach("teo")
		await button("Ouvir Téo")
		await see("retorno_"+stamp,scene.Residents.STAMP_ECHOES[stamp])
		await button("Voltar")
		check(not game.festival_echo_seen("post",4,"teo_postcard"),"Voltar mantém lembrança de Téo")
		await button("Ouvir Téo")
		await button("Guardar lembrança")
		check(game.festival_echo_seen("post",4,"teo_postcard"),"Téo contou do "+stamp)
		check(not game.festival_echo_seen("post",4,"celia_letter"),"Nenhum registro privado no eco público")
		set_day(60)
		var seen:Dictionary=game.festival_display("post")
		var line:String=scene.Residents.dialogue("post","teo",seen).line
		check(line==scene.Residents.STAMP_MEMORIES[stamp],"Téo lembra a marca no segundo ano")

func set_day(day:int)->void:
	game.day=day
	game.minutes=650
	game.dungeon_state=game.Explorations.empty(game.world_seed,day)
	scene.set_region("town",Stage.LETTER+Vector2(0,-21),false)
	scene.find_nearest()

func ledger_order()->void:
	if not errors.is_empty():return
	setup()
	set_day(4)
	check(game.festival_write_letter(4,"arrived").success,"Escrever no primeiro ano")
	set_day(60)
	check(game.festival_write_letter(60,"kept").success,"Guardar no segundo ano")
	set_day(61)
	check(scene._pending_memory("celia").day==4,"Folha guardada não apaga resposta antiga")
	set_day(116)
	check(game.festival_write_letter(116,"arrived").success,"Escrever na terceira edição")
	set_day(117)
	check(scene._pending_memory("celia").day==116,"Primeiro mostra envio recente")
	check(game.festival_read_echo("post",116,"celia_letter").success,"Ler envio recente")
	check(scene._pending_memory("celia").day==4,"Envio antigo continua alcançável")
	scene.show_journal()
	await button("Meu correio")
	await see("terceira","Ainda tô aqui.")
	await button("Mais antiga")
	await button("Mais antiga")
	await see("primeira","Cheguei.")
	scene.ui.close()

func urgent()->void:
	if not errors.is_empty():return
	setup()
	game.minutes=700
	check(game.festival_write_letter(4,"arrived").success,"Escrever antes do encontro de história")
	game.flags[scene.School.STARTED]=true
	var school:Dictionary=scene._resident_goal({"id":"teo"},true)
	check(not str(school.key).begins_with("festival:"),"Téo continua na escola se a atividade da escola estiver pendente")
	game.flags.erase(scene.School.STARTED)
	set_day(5)
	game.flags.restored=true
	scene.npc_states.clear()
	scene.update_npcs(.02)
	await approach("celia")
	var labels:=PackedStringArray()
	for child:Button in scene.ui.panel.find_children("*","Button",true,false):
		labels.append(child.text)
	check("Ficar com Célia" not in labels and "Outros assuntos" in labels,"Desfecho preserva prioridade")
	check(not game.festival_echo_seen("post",4,"celia_letter"),"Desfecho mantém bilhete pendente")
	scene.ui.close()
	game.flags.erase("restored")
	await approach("celia")
	await button("Falar sobre a fazenda")
	check(not game.festival_echo_seen("post",4,"celia_letter"),"Assunto normal conserva o convite")
	scene.ui.close()

func saves()->void:
	if not errors.is_empty():return
	setup()
	set_day(4)
	check(game.save_game(),"Criar arquivo válido para ensaio de falha")
	await keys.tap_key(KEY_E)
	await button("Lembrar da viagem")
	await button("Pegar papel")
	await button("Cheguei.")
	var original:String=game.save_override
	game.save_override=original+"/bloqueado"
	await button("Enviar")
	check(scene.ui.panel.find_child("LetterSaveError",true,false)!=null,"Aviso de gravação na revisão")
	check(game.festival_letter(4).is_empty(),"Gravação falhou, carta preservada como rascunho")
	game.save_override=original
	await button("Enviar")
	check(game.festival_letter(4).get("intent")=="arrived","Repetir envia uma vez")
	await button("Voltar à praça")
	game.sleep_day()
	scene.npc_states.clear()
	scene.update_npcs(.02)
	await approach("celia")
	await button("Ficar com Célia")
	await button("Continuar")
	await button("Continuar")
	game.save_override=original+"/bloqueado"
	await button("Guardar lembrança")
	check(not game.festival_echo_seen("post",4,"celia_letter"),"Falha ao gravar reação não a consome")
	check(scene.ui.panel.find_child("LetterSaveError",true,false)!=null,"Aviso na confirmação da reação")
	game.save_override=original
	await button("Guardar lembrança")
	check(game.festival_echo_seen("post",4,"celia_letter"),"Repetir guarda resposta")

func accessible()->void:
	if not errors.is_empty():return
	setup()
	set_day(4)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.size=Vector2i(480,270)
	await keys.settle()
	scene.ui.large_story_text=true
	scene.preferences.values.reduced_effects=true
	await keys.tap_key(KEY_E)
	await see("compacta_mensagem","A chave continua")
	await controller(JOY_BUTTON_A)
	await see("compacta_viagem","Não mandei.")
	await controller(JOY_BUTTON_A)
	await bounds()
	await controller(JOY_BUTTON_DPAD_RIGHT)
	await controller(JOY_BUTTON_A)
	await see("compacta_carta","Posso tomar um café")
	var art:Node=scene.ui.panel.find_child("LetterPicture",true,false)
	check(not art.is_processing() and not art.get("_scripted"),"Texto ampliado de imprensa e sem movimento")
	await controller(JOY_BUTTON_B)
	await see("compacta_escolha","dizer hoje?")
	await bounds()
	await touch("Convidar")
	await touch("Enviar")
	check(game.festival_letter(4).get("intent")=="coffee","Toque confirma envio")
	await touch("Voltar à praça")
	game.sleep_day()
	scene.npc_states.clear()
	scene.update_npcs(.02)
	await approach("celia")
	await button("Ficar com Célia")
	await controller(JOY_BUTTON_A)
	await see("compacta_acucar","duas de açúcar?")
	await bounds()
	art=scene.ui.panel.find_child("LetterPicture",true,false)
	check(not art.is_processing(),"Canecas sem vapor para movimento reduzido")
	await touch("Uma só")
	await see("compacta_colher","Ainda bem que eu perguntei.")
	await controller(JOY_BUTTON_A)
	await touch("Guardar lembrança")
	check(game.festival_echo_seen("post",4,"celia_letter"),"Resposta confirmada com controle e toque")

func controller(btn:JoyButton)->void:
	if not errors.is_empty():return
	for down:bool in [true,false]:
		var e:=InputEventJoypadButton.new()
		e.button_index=btn
		e.pressed=down
		root.push_input(e)
		await keys.settle(2)

func touch(prefix:String)->void:
	if not errors.is_empty():return
	for child:Button in scene.ui.panel.find_children("*","Button",true,false):
		if not child.text.begins_with(prefix):continue
		var center:=child.get_global_rect().get_center()
		for down:bool in [true,false]:
			var e:=InputEventScreenTouch.new()
			e.position=center
			e.index=0
			e.pressed=down
			Input.parse_input_event(e)
			await keys.settle(2)
		return
	check(false,"Sem botão táctil "+prefix)

func bounds()->void:
	await keys.settle()
	var frame:Rect2=scene.ui.panel.get_global_rect().grow(.1)
	for child:Button in scene.ui.panel.find_children("*","Button",true,false):
		var dimensions:=child.get_global_rect()
		check(frame.encloses(dimensions) and dimensions.size.y>=36,"Cabe na moldura e tem altura de toque: "+child.text)
