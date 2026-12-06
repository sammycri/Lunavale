extends "res://docs/evidence/e8_festivais/narrativa/correio/percurso.gd"
## End to end checks for one specified festival. The campaign itself is unaltered.
const Catalog = preload("res://scripts/festivals/catalog.gd")
const Guests = preload("res://scripts/festivals/roles/guests.gd")
const Gestures = preload("res://scripts/festivals/roles/gestures.gd")
const Examples = {
	"linen":{"score":100,"distinction":true,"work":{"motifs":[0,1],"cells":[2,5]}},
	"boats":{"score":100,"distinction":true,"work":{"course":0,"gates":15,"grounded":0,"wake":[-22,44,-48,23]}},
	"stones":{"score":100,"distinction":true,"work":{"notes":[1,2,0,3],"echo":4}},
	"broth":{"score":100,"distinction":true,"work":{"vessel":1,"level":3,"topping":1,"exact":3}},
}
const Topics = {
	"linen":{"id":"flora","snippet":"samambaia"},
	"boats":{"id":"iara","snippet":"quatro passagens"},
	"stones":{"id":"mara","snippet":"dois toques"},
	"broth":{"id":"joana","snippet":"nome no fundo"},
}
var occasion:=OS.get_environment("LUNAVALE_E8_ROLE")
var state_only:=OS.get_environment("LUNAVALE_E8_ROLES_ONLY")=="1"
var seen:Dictionary={}
var sheet:Image
var scene_cast:Array=[]
var meta:Dictionary={}
var positions:Dictionary={}
var found:=0
var trial:=false

func run()->void:
	if occasion not in Guests.AUTHORED:
		push_error("Informe LUNAVALE_E8_ROLE com uma das festas que têm moradores.")
		quit(2)
		return
	meta=Catalog.get_event(occasion)
	if occasion not in Catalog.ids():
		if OS.get_environment("LUNAVALE_E8_TRIAL")!="1":
			push_error("A festa está em ensaio.")
			quit(2)
			return
		var permission=load("res://tests/fixtures/festival_trial.gd")
		if not permission or not permission.include([occasion]):
			push_error("Ativação isolada falhou.")
			quit(2)
			return
		trial=true
	await start_probe()

func start_probe()->void:
	await super.run()

func exercise()->void:
	records.append({"reach":"private trial" if trial else "normal campaign","id":occasion,"only_dialogue":state_only})
	check(not game.festival_display(occasion).get("participated",false),"Perfil limpo")
	setup()
	scene_cast=Guests.cast_members(occasion)
	check(scene_cast.size()>=4,"Ao menos quatro vizinhos previstos")
	if screen:
		sheet=Image.create_empty(6*80,80*(scene_cast.size()+int(occasion=="broth")),false,Image.FORMAT_RGBA8)
	await day_of()
	if not state_only and errors.is_empty():
		await return_visit()
		await second_year()
	if screen:
		sheet.resize(sheet.get_width()*2,sheet.get_height()*2,Image.INTERPOLATE_NEAREST)
		sheet.save_png(output.path_join("gestos.png"))
	await restrictions()

func setup()->void:
	scene.started=true
	scene.ui.close()
	game.new_game()
	scene.set_up_new_progress()
	game.clovis=true
	game.flags["boss4"]=true
	game.flags["boss8"]=true
	game.flags[game.BlueChamber.PHASE_FLAG]=game.BlueChamber.Phase.SENT
	game.flags[scene.Story.TOOL_MASK]=127
	set_date(1,360)
	scene._festival_roster()
	check(scene._roster_event.get("id")==occasion,"Festa no calendário")

func set_date(year:int,minute:int)->void:
	game.day=meta.day+meta.season*14+(year-1)*56
	game.minutes=minute
	game.dungeon_state=game.Explorations.empty(game.world_seed,game.day)
	scene.npc_states.clear()
	scene.set_region(meta.region,meta.game_pos+Vector2(0,63),false)
	scene.update_npcs(.01)
	scene.ui.toast_timer=0
	scene.ui.toast_label.hide()

func day_of()->void:
	var ticket:=int(game.day)
	var base_flags:Dictionary=game.flags.duplicate(true)
	advance(meta.opens)
	for id:String in [meta.host,meta.vendor]:
		check(scene._resident_at_festival(id),"Presença na abertura de "+id)
	await shot("abertura")
	while game.minutes<meta.closes-3 and errors.is_empty():
		for id:String in scene_cast:
			if id in seen or not scene._resident_at_festival(id):continue
			seen[id]=int(game.minutes)
			if id==meta.host:
				var job:Dictionary=scene._roster_goals[id].duplicate()
				var step:Vector2=job.target
				scene._roster_goals[id].target=step+Vector2(15,8)
				check(scene._resident_near_festival(id) and not scene._resident_at_festival(id),"O assunto continua ao mudar de posto")
				scene._roster_goals[id]=job
			await group("grupo_"+id)
			await converse(id)
		if seen.size()==scene_cast.size():
			break
		advance(int(game.minutes)+3)
	check(base_flags==game.flags,"Falas públicas não movem objetivos")
	check(seen.size()==scene_cast.size(),"Toda a escala abordada")
	records.append({"people":seen.duplicate(),"year":1,"observed_minutes":int(game.minutes)})
	if state_only:return
	var receipt:Dictionary=game.festival_record(occasion,ticket,Examples[occasion])
	if not check(receipt.success,"Obra preparada para reação • "+str(receipt)):
		return
	var arc_actor:String=Topics[occasion].id
	scene.world.refresh_festival()
	await inspect_book()
	await group("grupo_obra")
	check(scene._pending_memory(arc_actor).is_empty(),"Reação de reencontro não surge no mesmo dia")
	for id:String in scene_cast:
		if scene._resident_at_festival(id):
			await converse(id,true)
	check(game.load_game(),"Retomar obra gravada")
	var work:Dictionary=game.festival_display(occasion).current_work
	scene.world.refresh_festival()
	await inspect_book()
	check(work.hash()==Examples[occasion].work.hash() or work==Examples[occasion].work,"Obra exposta após recarregar")

func inspect_book()->void:
	var points={"linen":Stage.Street.Linen.CONTACT,"boats":Stage.Street.Boats.CONTACT,
		"stones":Stage.Street.Stones.CONTACT,"broth":Stage.Street.Broth.CONTACT}
	var foot:Vector2=points[occasion]
	var closest:=0
	var orig:Vector2=scene.hero
	for offset:Vector2 in [Vector2(0,12),Vector2(-11,0),Vector2(12,0),Vector2(0,-11),Vector2(0,6)]:
		var candidate:=foot+offset
		if not scene.world.walkable(candidate):continue
		scene.hero=candidate
		scene.find_nearest()
		if scene.nearest.get("role")=="shelf":
			closest+=1
			break
	if check(closest==1,"A peça pública é selecionável"):
		await keys.tap_key(KEY_E)
		check(scene.ui.screen_id=="festival_album","Abrir o álbum público pela peça")
		await shot("peca_no_postigo")
		scene.ui.close()
	scene.hero=orig

func return_visit()->void:
	var date:=int(game.day)
	game.sleep_day()
	scene.npc_states.clear()
	scene.update_npcs(.02)
	var id:String=Topics[occasion].id
	var arc:Dictionary=Guests.episode(id)
	check(not scene._pending_memory(id).is_empty(),"Resposta disponível de "+id)
	if not await approach(id):return
	await see("oferta",arc.line)
	await button("Outra hora")
	check(not game.festival_echo_seen(occasion,date,arc.key),"Recusar conserva a reação")
	await keys.tap_key(KEY_E)
	await button(arc.label)
	await see("resposta",Topics[occasion].snippet)
	await button("Voltar")
	check(not game.festival_echo_seen(occasion,date,arc.key),"Sair sem confirmar mantém a reação")
	await button(arc.label)
	await button("Guardar lembrança")
	check(game.festival_echo_seen(occasion,date,arc.key),"Aceite conserva a lembrança")
	check(game.load_game() and scene._pending_memory(id).is_empty(),"Carregar mantém aceite")

func second_year()->void:
	set_date(2,360)
	advance(meta.opens)
	var context:Dictionary=scene._roster_context(occasion)
	check(context.get("had_previous",false),"Edição anterior reconhecida")
	var id:String=meta.host
	var expected:Dictionary=scene.Residents.dialogue(occasion,id,context)
	var unvisited:Dictionary=scene.Residents.dialogue(occasion,id,{"year":2})
	check(expected.line!=unvisited.line,"Sem presumir participação de quem faltou")
	if not await approach(id):return
	await see("segundo_ano",expected.line)
	await button("Até mais")

func restrictions()->void:
	setup()
	if occasion=="stones":
		game.flags.erase("boss8")
		game.clovis=false
		scene.npc_states.erase("clovis")
		advance(1030)
		check(not scene._resident_at_festival("clovis") and scene._festival_priority("clovis"),"Clóvis só depois do reparo e do envio à oficina")
		check("clovis" not in scene._roster_context(occasion).on_duty,"O segredo permanece fora da roda")
	if occasion=="broth":
		game.flags.erase("boss4")
		advance(1080)
		check(not scene._resident_at_festival("rony"),"Rony continua na investigação inicial")
		check("rony" not in scene._roster_context(occasion).on_duty,"Rony ausente da roda")
	var guest:String={"boats":"iara","linen":"lia"}.get(occasion,"")
	if not guest.is_empty():
		game.flags[scene.Story.TOOL_MASK]=0
		advance(687 if occasion=="linen" else meta.opens)
		check(scene._resident_at_festival(guest),"Moradora disponível para empréstimo")
		if not await approach(guest):return
		await button("Perguntar pela rede" if guest=="lia" else "Perguntar pela vara")
		check(scene.ui.modal,"A conversa de empréstimo continua disponível")
		scene.ui.close()

func converse(id:String,after:bool=false)->void:
	var view:Dictionary=narrative(id)
	if not check(not view.is_empty(),"Conversa própria de "+id):return
	if id=="joana":
		check(scene._festival_sprite_id(id)==("joana_sentada" if after else "joana"),"Joana puxa seu banco só após servir")
	if not after or id=="joana":
		check(view.cue in scene._portrait_clips.get(id,{}) or not scene.village_portrait_frames(id,view.cue).is_empty(),"Retrato em movimento de "+id)
		await sequence(id)
	if not await approach(id):return
	var prefix:="obra_" if after else "fala_"
	await see(prefix+id,view.line)
	await button(view.ask)
	await see(prefix+"detalhe_"+id,view.aside)
	await button("Até mais")
	scene.hero=meta.game_pos+Vector2(0,63)
	scene.find_nearest()

func narrative(id:String)->Dictionary:
	return scene.Residents.dialogue(occasion,id,scene._roster_context(occasion))

func sequence(id:String)->void:
	if not screen:return
	var paint_id:String=scene._festival_sprite_id(id)
	var timing:Array=Gestures.DURATION[paint_id]
	var row:=scene_cast.size() if paint_id=="joana_sentada" else scene_cast.find(id)
	var tick:=0.0
	var unique:Dictionary={}
	var real:float=scene.npc_states[id].idle_time
	scene.npc_states[id].moving=false
	var focus:Vector2=scene.npc_states[id].pos
	scene.hero=focus+Vector2(0,110)
	scene.elapsed+=.2
	scene.find_nearest()
	var directory:=output.path_join("quadros")
	DirAccess.make_dir_recursive_absolute(directory)
	for k:int in range(6):
		scene.npc_states[id].idle_time=tick+.01
		tick+=float(timing[k])
		await render()
		var foot:Vector2i=(scene.get_global_transform_with_canvas()*focus).round()
		var area:=Rect2i(foot-Vector2i(40,64),Vector2i(80,80))
		var img:=root.get_texture().get_image().get_region(area)
		img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img,Rect2i(Vector2i.ZERO,area.size),Vector2i(k*80,row*80))
		unique[hash(img.get_data())]=true
		img.save_png(directory.path_join("%s_%d.png"%[paint_id,k]))
	scene.npc_states[id].idle_time=real
	records.append({"kind":"motion","id":paint_id,"timing":timing,"poses":unique.size(),"foot":[focus.x,focus.y]})
	check(unique.size()>=5,"Ao menos cinco gestos distintos visíveis em "+id)

func render()->void:
	scene.update_camera(.016,true)
	scene.world.queue_redraw()
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw

func shot(label:String)->void:
	if not screen:return
	await render()
	root.get_texture().get_image().save_png(output.path_join(label+".png"))

func group(label:String)->void:
	if not screen:return
	var names:Array[String]=[]
	for id:String in scene_cast:
		if scene._resident_at_festival(id):names.append(id)
	var hero:Vector2=scene.hero
	var center:Vector2=(meta.stall_pos+meta.game_pos)*.5
	scene.elapsed+=.2
	for off in [Vector2(12,135),Vector2(84,103),Vector2(30,97),Vector2(-58,95)]:
		if scene.world.walkable(center+off):
			scene.hero=center+off
			break
	scene.find_nearest()
	await shot(label)
	records.append({"kind":"scene","file":label+".png","present":names,"minute":int(game.minutes)})
	scene.hero=hero
