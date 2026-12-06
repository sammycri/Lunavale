extends "../visita.gd"
## Provision only the prerequisites and a position outside the two portals.
## All region changes, exploration, mining, combat and retreat happen in-game.
func run()->void:
	silent=DisplayServer.get_name()=="headless"
	record="--film" in OS.get_cmdline_user_args() and not silent
	if not await populate():
		quit(2)
		return
	if not silent:resize_to(PLAYER_VIEW)
	actor=Driver.new(scene)
	game.set_flag("talk_rony")
	game.set_flag("home")
	game.quest_index=Content.QUESTS.size()
	scene.set_region("stone",Vector2(1184,312),false)
	for abyss:bool in [false,true]:
		camera_name="abismo" if abyss else "aurora"
		if not wanted(camera_name):continue
		if not await explore(abyss):
			errors.append(camera_name+" "+scene.world.region+" "+str(scene.hero)+" "+scene.ui.screen_id)
			break
	if frame_file:
		frame_file.close()
		frame_file=null
	calls.append({"errors":Array(errors),"keys":actor.event_count,"ticks":actor.frame_count})
	actor.release_all()
	actor=null
	FileAccess.open(output.path_join("percurso.json"),FileAccess.WRITE).store_string(JSON.stringify(calls,"  "))
	if errors:printerr(errors)
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)

func record_path(point:Vector2,confirm:bool=false)->bool:
	if not frame_file:return await actor.walk_to(point,3.,"aurora_exit" if confirm else "")
	actor._prepare_nav()
	var origin:String=scene.world.region
	var index:int=scene.world.floor_index
	var route:=actor.nav.get_point_path(actor._grid_near(scene.hero),actor._grid_near(point))
	if route.is_empty():return false
	if scene.world.walkable(point):route.append(point)
	for p:Vector2 in route:
		var turns:=0
		while scene.hero.distance_to(p)>3.:
			if scene.ui.modal or turns>90:return false
			actor.steer((p-scene.hero)*(100. if turns>7 else 1.))
			actor.step()
			scene.ui._process(1./60.)
			if actor.frame_count%3==0:await capture_frame()
			turns+=1
			if scene.world.region!=origin or scene.world.floor_index!=index or (confirm and scene.ui.screen_id=="aurora_exit"):
				actor.release_all()
				return true
	actor.release_all()
	await process_frame
	return true

func transit(gate:String)->bool:
	var way:=portal(gate)
	if way.is_empty():return false
	var confirm:bool=way.get("confirm_surface",false)
	if not await record_path(way.trigger.get_center(),confirm):return false
	if confirm:
		await beat(32)
		return await actor.activate_button("Subir para Pedra Clara")
	return true

func portal(id:String)->Dictionary:
	for link:Dictionary in scene.world.portals:
		if link.id==id:return link
	return {}

func explore(abyss:bool)->bool:
	var gate:="enter_endless" if abyss else "enter_mine"
	scene.ui.hud.hide()
	if record:
		frame_count=0
		frame_file=FileAccess.open(output.path_join(camera_name+".rgb"),FileAccess.WRITE)
	await beat(30)
	if not await transit(gate) or scene.world.region!="mine" or scene.world.floor_index!=1:return false
	await snap("entrada")
	await beat(45)
	if not abyss and not await mine_vein():return false
	if not await fight():return false
	var exit:=portal("mine_ascend")
	if exit.is_empty():return false
	var center:Vector2=exit.trigger.get_center()
	if not await reach(center+Vector2(0,20)):return false
	await snap("escada")
	await beat(28)
	actor.steer(Vector2.UP)
	for k:int in 30:
		if scene.ui.modal:break
		await beat(2)
	actor.release_all()
	if scene.ui.screen_id!="aurora_exit":return false
	await beat(45)
	await snap("pergunta")
	if not await actor.activate_button("Continuar na mina") or scene.world.region!="mine":return false
	await beat(24)
	await snap("cancelou")
	# Walk away to clear the landing guard. Cross the first downward
	# portal, then return from the new landing via the upper stair.
	if not await record_path(center+Vector2(0,27)):return false
	if not await transit("mine_descend"):return false
	await beat(45)
	if scene.world.floor_index!=2:return false
	await snap("segundo")
	exit=portal("mine_ascend")
	if not await record_path(exit.trigger.get_center()+Vector2(0,30)):return false
	if not await transit("mine_ascend") or scene.world.region!="stone":return false
	await beat(18)
	await snap("superficie")
	if frame_file:
		frame_file.close()
		frame_file=null
	return true

func blow()->void:
	actor.press_key(KEY_SPACE)
	await beat(3)
	actor.release_key(KEY_SPACE)
	await beat(40)

func mine_vein()->bool:
	var ores:Array=scene.world.resources.filter(func(x:Dictionary)->bool:return x.kind=="copper")
	var vein:=_near_entry(actor,ores,42.)
	if vein.is_empty() or not await reach(vein.stance):return false
	actor.steer(vein.facing)
	await beat(4)
	actor.release_all()
	if not scene.select_tool_slot(3):return false
	await blow()
	if game.removed.has(vein.item.id):return false
	await snap("primeiro")
	await blow()
	if not game.removed.has(vein.item.id):return false
	var loot:Array=game.visible_ground_rewards()
	if loot.is_empty():return false
	var before:int=game.count("copper")
	if not await reach(loot[0].position):return false
	await beat(18)
	await snap("recolheu")
	return game.count("copper")>before

func fight()->bool:
	var enemy:=_near_entry(actor,scene.enemies,51.)
	if enemy.is_empty():return false
	if not scene.select_tool_slot(4) or not await reach(enemy.stance):return false
	await snap("encontro")
	var foe:Dictionary=enemy.item
	for i in 12:
		if game.removed.has(foe.id):break
		if scene.world.region!="mine" or scene.ui.modal:return false
		var aim:Vector2=foe.pos-scene.hero
		actor.steer(aim.normalized())
		await beat(9 if aim.length()>49. else 3)
		actor.release_all()
		await blow()
	await snap("desfecho")
	return game.removed.has(foe.id)

func _near_entry(driver: RefCounted, entries: Array, distance: float) -> Dictionary:
	var scene: Node = driver.main
	var hero: Vector2 = scene.hero
	var ordered := entries.duplicate()
	ordered.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		return hero.distance_squared_to(a.pos) < hero.distance_squared_to(b.pos))
	driver._prepare_nav()
	var from: Vector2i = driver._grid_near(hero)
	for item: Dictionary in ordered:
		for direction: Vector2 in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
			var point: Vector2 = item.pos - direction * distance
			var to: Vector2i = driver._grid_near(point)
			if to.x < 0 or not scene.world.walkable(point) or not scene.world.boundary_transition(point).is_empty():
				continue
			if scene.world.has_line_of_sight(point,item.pos,str(item.id)) and not driver.nav.get_id_path(from,to).is_empty():
				return {"stance":point,"facing":direction,"item":item}
	return {}
