extends "res://docs/evidence/e8_festivais/narrativa/turnos/conversa.gd"
const Old=preload("res://scripts/festivals/roles/traditions.gd")
const Fair=Old.Fair
const Seasons=Old.Seasons
var dates:=Old.Dates.EVENTS
var visited:Array[String]=[]
var mesh:Dictionary={}

func run()->void:
	if not occasion in Old.PEOPLE:
		quit(2)
		return
	for i:int in range(4):
		if dates[i].id==occasion:
			meta=dates[i].duplicate()
			meta["season"]=i
	scene_cast=Old.PEOPLE[occasion].keys()
	meta["game_pos"]=Old.PEOPLE[occasion][scene_cast[0]].at
	meta["stall_pos"]=Old.PEOPLE[occasion][scene_cast[1]].at
	await start_probe()

func narrative(id:String)->Dictionary:
	return Old.dialogue(occasion,id,scene._roster_context(occasion))

func exercise()->void:
	records.append({"reach":"private trial" if trial else "normal campaign","id":occasion})
	if screen:sheet=Image.create_empty(480,160,false,Image.FORMAT_RGBA8)
	setup()
	advance(meta.opens-2)
	var arrivals:Dictionary={}
	var ok:=true
	for id:String in scene_cast:
		arrivals[id]=scene._resident_at_festival(id)
		if not check(arrivals[id],"Já chegou antes de abrir • "+id):
			ok=false
			continue
		var voice:Dictionary=Old.PEOPLE[occasion][id]
		if await approach(id):
			await see("montagem_"+id,voice.setup)
			await button("Até mais")
	advance(meta.opens+1)
	await group("grupo_postos")
	for id:String in scene_cast:
		var row:=measure(id)
		mesh[id]=row
		check(row.south,"Falar de frente com "+id)
		check(row.person>=row.open*.89,"Alvo nítido no raio de 24 px • "+id)
		check(row.open>=65,"Espaço para se aproximar de "+id)
	records.append({"arrival":arrivals,"minute":int(game.minutes),"mesh":mesh})
	if not ok:return
	var base_flags:Dictionary=game.flags.duplicate()
	for id:String in scene_cast:
		await converse(id)
	check(game.flags==base_flags,"Papo não move a campanha")
	play()
	check(game.reward_receipts.has(Old.receipt(occasion,game.day)),"Recibo original disponível")
	check(game.save_game() and game.load_game(),"Recibo salvo e carregado")
	for id:String in scene_cast:
		await converse(id,true)
	await group("grupo_obra")
	if screen:
		sheet.resize(sheet.get_width()*2,sheet.get_height()*2,Image.INTERPOLATE_NEAREST)
		sheet.save_png(output.path_join("gestos.png"))
	await later()
	await conditions()

func play()->void:
	if occasion==Fair.ID:
		for i:int in [2,0,1]:
			check(Fair.pick_up(game,i),"Retirar do banco")
			check(Fair.place(game,i).success,"Levar à distribuição")
	else:
		Seasons.join(game,occasion)
		for i:int in range(1 if occasion==Seasons.LIGHTS else 3):
			check(Seasons.record(game,occasion,i).success,"Marco de estação")

func later()->void:
	advance(meta.closes+4)
	for id:String in scene_cast:
		check(not scene._resident_near_festival(id),"Termina o turno • "+id)
	game.sleep_day()
	scene.npc_states.clear()
	scene.update_npcs(.002)
	for id:String in scene_cast:
		var voice:Dictionary=Old.PEOPLE[occasion][id]
		if await approach(id):
			await see("lembrança_"+id,voice.morning)
			await button(voice.next_ask)
			await see("lembrança_detalhe_"+id,voice.next_aside)
			await button("Até mais")
	var receipt:=Old.receipt(occasion,game.day-1)
	game.reward_receipts.erase(receipt)
	for id:String in scene_cast:
		check(Old.morning(game,id).is_empty(),"No retorno sem participar • "+id)
	game.reward_receipts[receipt]=true
	set_date(2,390)
	advance(meta.opens+1)
	for id:String in scene_cast:
		var voice:Dictionary=Old.PEOPLE[occasion][id]
		if await approach(id):
			await see("edição_"+id,voice.annual)
			await button("Até mais")
	game.reward_receipts.erase(receipt)
	for id:String in scene_cast:
		var voice:Dictionary=Old.PEOPLE[occasion][id]
		if await approach(id):
			await see("primeira_tardia_"+id,voice.late)
			await button("Até mais")

func conditions()->void:
	setup()
	game.flags[scene.Story.TOOL_MASK]=0
	game.flags.erase("boss4")
	game.flags.erase("boss8")
	game.clovis=false
	if occasion==Seasons.ROOTS:
		for i:int in range(20):
			game.quest_index=i
			if game.current_quest().condition=="meals":break
		game.flags["lineage"]=true
		check(game.community_meal_pending(),"Dora aguardada na cozinha")
	advance(meta.opens+13)
	if occasion==Seasons.VIGIL:
		check(not scene._resident_at_festival("rony"),"Rony segue na investigação")
		check(scene._resident_at_festival("ema"),"Ema cuida do posto")
		var talk:=narrative("ema")
		check("Rony" not in talk.line and "Rony" not in talk.aside,"Sem anunciar Rony ausente")
	if occasion==Seasons.LIGHTS:
		if await approach("iara"):
			await see("emprestimo","vara pra emprestar")
			await button("Perguntar pela vara")
			scene.ui.close()
	if occasion==Seasons.ROOTS:
		check(not scene._resident_at_festival("dora"),"A refeição segue com Dora")
		check("Dora" not in narrative("celia").aside,"Sem pressupor Dora junto ao poço")
	if occasion==Fair.ID:
		var target:Vector2=scene.npc_states.celia.pos
		scene.hero=target+Vector2(0,20)
		scene.find_nearest()
		await keys.tap_key(KEY_E)
		await see("frente_celia",narrative("celia").line)
		await button("Até mais")
		game.flags["restored"]=true
		check(scene._festival_priority("celia"),"Prioridade do desfecho")

func measure(id:String)->Dictionary:
	var backup:Vector2=scene.hero
	var foot:=Vector2(scene.npc_states[id].pos)
	var actual:=Vector2(scene._roster_goals[id].target)
	var row:= {"open":0,"person":0,"south":false,"conflicts":{},"at":[foot.x,foot.y],"wanted":[actual.x,actual.y]}
	for x:int in range(-24,25,4):
		for y:int in range(-24,25,4):
			var pos:=foot+Vector2(x,y)
			if pos.distance_to(foot)>24 or not scene.world.walkable(pos):continue
			row.open+=1
			scene.hero=pos
			scene.find_nearest()
			if scene.nearest.get("kind")=="npc" and scene.nearest.get("id")==id:
				row.person+=1
				if x==0 and y==20:row.south=true
			else:
				var kind:String=scene.nearest.get("kind","floor")
				row.conflicts[kind]=int(row.conflicts.get(kind,0))+1
	scene.hero=backup
	return row
