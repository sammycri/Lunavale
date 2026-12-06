extends "res://docs/evidence/e8_festivais/narrativa/turnos/conversa.gd"

const NEAR=[Vector2(17,0),Vector2(-17,0),Vector2(0,-17),Vector2(0,17)]
const Legacy=preload("res://scripts/festivals/roles/traditions.gd")
var route:Dictionary={}
var roster:Dictionary={}
var samples:=0
var turns:Array[Dictionary]=[]
var best_distance:=INF
var batches:=OS.get_environment("LUNAVALE_E8_CAST_FULL")=="1"

func run()->void:
	if not Legacy.owns(occasion):
		await super.run()
		return
	if not occasion in Legacy.PEOPLE:
		quit(2)
		return
	for i:int in range(4):
		if Legacy.Dates.EVENTS[i].id==occasion:
			meta=Legacy.Dates.EVENTS[i].duplicate()
			meta["season"]=i
	scene_cast=Legacy.PEOPLE[occasion].keys()
	meta["game_pos"]=Legacy.PEOPLE[occasion][scene_cast[0]].at
	meta["stall_pos"]=Legacy.PEOPLE[occasion][scene_cast[1]].at
	meta["host"]=scene_cast[0]
	meta["vendor"]=scene_cast[1]
	await start_probe()

func exercise()->void:
	var count_profiles:=3 if batches else 1
	for seed_code:int in [81427,2,10139].slice(0,count_profiles):
		for age:int in range(1,count_profiles+1):
			setup()
			game.world_seed=seed_code
			scene._village_routines.release()
			set_date(age,360)
			if not Legacy.owns(occasion):scene_cast=Guests.cast_members(occasion)
			sample_trip(seed_code,age)
			await process_frame

func sample_trip(seed_code:int,age:int)->void:
	turns.clear()
	roster.clear()
	route.clear()
	best_distance=INF
	for id:String in scene_cast:
		route[id]=[]
		if id in scene.npc_states:
			route[id].append(scene.npc_states[id].area)
	var saved:=0
	var full_save:=seed_code==81427 and age==1
	var day:=int(game.day)
	var ready:=false
	while game.minutes<minf(meta.closes+96,1400):
		game.tick(.05)
		scene.update_npcs(.05)
		if game.minutes>=meta.opens and not ready:
			ready=true
			for id:String in [meta.host,meta.vendor]:
				check(scene._resident_at_festival(id),"Na abertura • "+id)
		var transferred:=observe()
		if transferred:
			saved+=1
			verify(day,full_save)
	for slot:Dictionary in turns:
		check(slot.arrived>0,"%s • chegou a %s"%[slot.name,slot.goal])
		check(slot.near>0,"%s • alcançável"%slot.name)
	check(best_distance>=33,"Moradores têm espaço para conversar")
	verify(day,full_save)
	records.append({"id":occasion,"seed":seed_code,"year":age,"day":day,"trial":trial,
		"slots":turns.duplicate(true),"paths":route.duplicate(true),"distance":best_distance,
		"checks_after_region_change":saved,"saved_to_disk":full_save,"weather":game.weather_kind()})

func verify(day:int,write:bool)->void:
	samples+=1
	var doc:Dictionary=JSON.parse_string(JSON.stringify(game.pack(),"",true,true))
	check(game._validate_save_data(doc),"Progresso válido no minuto %d"%game.minutes)
	if write:
		if check(game.save_game(),"Gravação em disco no dia %d, minuto %d"%[day,game.minutes]) and check(game.load_game(),"Leitura do disco"):
			check(doc.preview_resident_positions==game.preview_resident_positions,"As posições de todos os visitantes sobreviveram")
			for id:String in scene_cast:
				var saved:Dictionary=game.preview_resident_positions.get(id,{})
				if saved.is_empty():continue
				var g:Dictionary=scene._roster_goals.get(id,{})
				if g.is_empty():continue
				var world:Node2D=scene._village_routines.geometry[saved.area]
				var sole:=Vector2(saved.x,saved.y)
				if world.walkable(sole):
					var repl:Dictionary=scene._village_routines.restore(id,g,saved,day)
					check(repl.area==saved.area and repl.pos==sole,"Retoma o trajeto de "+id)

func observe()->bool:
	var peers:Array[Vector2]=[]
	var change:=false
	for id:String in scene_cast:
		var state:Dictionary=scene.npc_states.get(id,{})
		if state.is_empty():continue
		if route[id].is_empty() or route[id][-1]!=state.area:
			route[id].append(state.area)
			change=true
		if id not in scene._roster_goals:continue
		var chosen:Dictionary=scene._roster_goals[id]
		var key:=id+":"+str(chosen.key)
		if key not in roster:
			roster[key]={"name":id,"planned":roundi(game.minutes),"arrived":-1,"near":0,
				"goal":[chosen.target.x,chosen.target.y],"start_region":state.area}
			turns.append(roster[key])
		if not scene._resident_at_festival(id):continue
		for p:Vector2 in peers:
			best_distance=minf(p.distance_to(state.pos),best_distance)
		peers.append(state.pos)
		var entry:Dictionary=roster[key]
		if entry.arrived==-1:
			entry.arrived=roundi(game.minutes)
			entry.near=contact_count(id,state.pos)
	return change

func contact_count(id:String,at:Vector2)->int:
	var original:Vector2=scene.hero
	var n:=0
	for delta:Vector2 in NEAR:
		scene.hero=at+delta
		if not scene.world.walkable(scene.hero):continue
		scene.find_nearest()
		if scene.nearest.get("kind")=="npc" and scene.nearest.id==id:
			n+=1
	scene.hero=original
	return n
