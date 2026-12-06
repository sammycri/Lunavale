extends SceneTree

const Candidate = "res://docs/evidence/e8_festivais/narrativa/turnos/relogio.gd"
const Schedule = preload("res://docs/evidence/e8_festivais/narrativa/turnos/planos.gd")
const Events = preload("res://scripts/festivals/catalog.gd")
const POSITIONS = {"game_pos":Rect2(-57,-14,114,14),"stall_pos":Rect2(-37,-12,74,12)}
const SAMPLES = [Vector2(0,19),Vector2(0,-19),Vector2(19,0),Vector2(-19,0)]
var out:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var game:Node
var scene:Node
var records:Array[Dictionary]=[]
var photos:=DisplayServer.get_name()!="headless"
var zoom=1.0
var covered:Dictionary={}
var only:=OS.get_environment("LUNAVALE_E8_ROLE")
var runs:=OS.get_environment("LUNAVALE_E8_CAST_FULL")=="1"
var seeds:Array=[81427,2,10139]
var throughput:=0.0

func _initialize()->void:
	run.call_deferred()

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or out.is_empty():
		push_error("Perfil privado obrigatório.")
		quit(2)
		return
	game=root.get_node("Game")
	var local:Node2D=load("res://scenes/release.tscn").instantiate()
	local.set_script(load(Candidate))
	root.add_child(local)
	scene=local
	scene.set_process(false)
	var batches:=range(3 if runs else 1)
	for id:String in ["linen","boats","stones","broth"]:
		if not only.is_empty() and only!=id:continue
		var def:=Events.get_event(id)
		for i:int in batches:
			for year:int in batches:
				var row:=await sample(def,seeds[i],year)
				records.append(row)
				write_results()
	quit()

func write_results()->void:
	var file:=FileAccess.open(out.path_join("ensaio.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"version":Engine.get_version_info().string, "state":"rehearsal",
		"mode":"20 Hz", "substitutions":["geometry of posts","resident shifts","mature story"],
		"outputs":records},"  ")+"\n")
	file.close()

func put_props(area:Node2D,site:Dictionary)->void:
	for role:String in POSITIONS:
		var box:Rect2=POSITIONS[role]
		box.position+=site[role]
		if box not in area.obstacles:area.obstacles.append(box)
		area.interactions.append({"kind":"test","label":"Banca" if role=="stall_pos" else "Atividade",
			"id":role,"pos":site[role]+Vector2(0,12)})

func sample(def:Dictionary,seed_code:int,year:int)->Dictionary:
	scene.ui.close()
	scene.started=true
	game.new_game()
	scene.set_up_new_progress()
	game.world_seed=seed_code
	game.clovis=true
	game.flags["boss4"]=true
	game.flags["boss8"]=true
	game.flags[game.BlueChamber.PHASE_FLAG]=game.BlueChamber.Phase.SENT
	game.flags[scene.Story.TOOL_MASK]=127
	game.day=def.season*14+def.day+year*56
	game.minutes=360
	game.dungeon_state=game.Explorations.empty(game.world_seed,game.day)
	scene.npc_states.clear()
	scene.rehearsal=def
	scene.set_region(def.region,def.game_pos+Vector2(0,56),false)
	scene.update_npcs(.001)
	var nav:Node2D=scene._village_routines.geometry[def.region]
	put_props(scene.world,def)
	if not covered.has(def.id):
		put_props(nav,def)
		covered[def.id]=true
	scene._village_routines.navigation[def.region].configure(nav,true,true)
	var slots:Dictionary={}
	var lineup:Array=[]
	var moments:Array[int]=[int(def.opens),int((def.opens+def.closes)*.5),int(def.closes-10)]
	var nearest_pair={"d":999.0,"names":[],"minute":0}
	var cast:Dictionary=Schedule.ACTORS[def.id]
	var seen:Array=[]
	var limit:=int(def.closes+5)
	var t0:=Time.get_ticks_msec()
	var closest:Dictionary={}
	while game.minutes<limit:
		game.tick(.05)
		scene.update_npcs(.05)
		var on_duty:Dictionary={}
		for id:String in cast:
			var plan:=Schedule.goal(def,id,game.minutes)
			if plan.is_empty():continue
			var state:Dictionary=scene.npc_states.get(id,{})
			if state.is_empty():
				continue
			var goal:Vector2=plan.target
			if not slots.has(plan.key):
				var cell:Dictionary={"id":id,"key":plan.key,"time":roundi(game.minutes),
					"start":xy(state.pos),"from":str(state.area),"goal":xy(goal),
					"walkable":scene.world.walkable(goal),"arrival":-1,"approaches":[],
					"closest":-1,"areas":[state.area],"same_minute":false}
				slots[plan.key]=cell
				lineup.append(cell)
			var record:Dictionary=slots[plan.key]
			if state.area!=record.areas[-1]:
				record.areas.append(state.area)
			if state.area==def.region:
				var d:=goal.distance_to(state.pos)
				if record.closest<0 or d<record.closest:
					record.closest=snappedf(d,.1)
				if d<.15:
					on_duty[id]=state.pos
					if record.arrival==-1:
						record.arrival=roundi(game.minutes)
						record.approaches=approach(state.pos,id)
		for id:String in on_duty:
			for other:String in on_duty:
				if id==other:continue
				var separation:float=on_duty[id].distance_to(on_duty[other])
				if separation<nearest_pair.d:
					nearest_pair={"d":separation,"names":[id,other],"minute":roundi(game.minutes)}
		if not moments.is_empty() and game.minutes>=moments[0]:
			var minute:int=moments.pop_front()
			var snapshot:Dictionary={}
			for id:String in cast:
				var actor:Dictionary=scene.npc_states.get(id,{})
				snapshot[id]={"area":actor.get("area"),"pos":xy(actor.get("pos",Vector2.ZERO)),
					"on_duty":on_duty.has(id),"state":actor.get("routine_key")}
			seen.append({"minute":minute,"actors":snapshot})
			if photos and seed_code==seeds[0] and year==0:
				await picture(def,minute)
	print("%s • semente %d • ano %d • %d ms"%[def.id,seed_code,year+1,Time.get_ticks_msec()-t0])
	return {"id":def.id,"seed":seed_code,"year":year+1,"day":game.day,"weather":game.weather_kind(),
		"region":def.region,"game":xy(def.game_pos),"stall":xy(def.stall_pos),
		"window":[def.opens,def.closes],"arrivals":lineup,"closest_pair":nearest_pair,"snapshots":seen}

func approach(at:Vector2,id:String)->Array:
	var backup:Vector2=scene.hero
	var result:Array=[]
	for offset:Vector2 in SAMPLES:
		scene.hero=at+offset
		if not scene.world.walkable(scene.hero):continue
		scene.find_nearest()
		if scene.nearest.get("kind")=="npc" and scene.nearest.id==id:
			result.append(xy(offset))
	scene.hero=backup
	return result

func picture(def:Dictionary,at:int)->void:
	scene.ui.toast_timer=0
	scene.ui.toast_label.hide()
	var overlay:=Node2D.new()
	scene.add_child(overlay)
	overlay.draw.connect(func():
		for role:String in POSITIONS:
			var rect:Rect2=POSITIONS[role]
			rect.position+=def[role]
			var col:=Color("ffebb2") if role=="game_pos" else Color("77d1c6")
			overlay.draw_rect(rect,col,false,2)
	)
	scene.update_camera(0,true)
	scene.world.queue_redraw()
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join("%s_%d.png"%[def.id,at]))
	overlay.queue_free()

func xy(point:Vector2)->Array:
	return [snappedf(point.x,.1),snappedf(point.y,.1)]
