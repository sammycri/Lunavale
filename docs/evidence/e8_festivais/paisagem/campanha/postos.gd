extends SceneTree
## Check all unique station destinations in the annual calendar on real navigation geometry.
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Chamber=preload("res://scripts/aurora_blue_chamber.gd")
const Content=preload("res://scripts/content.gd")
var rows:Dictionary
var errors:Array
func _initialize()->void:
	go.call_deferred()
func go()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not profile or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	var scene:Node=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://postos"
	root.add_child(scene)
	scene.set_process(false)
	var game:=root.get_node("Game")
	game.new_game()
	game.pet=true
	game.clovis=true
	game.quest_index=18
	game.flags["boss8"]=true
	game.flags[Chamber.PHASE_FLAG]=Chamber.Phase.SENT
	scene.started=true
	scene.ui.close()
	scene.set_region("town",Vector2(800,800),false)
	for day in range(1,57):
		game.day=day
		for rain in [false,true]:
			for minute in range(420,1450,10):
				game.minutes=minute
				for npc:Dictionary in Content.NPCS:
					if npc.id not in scene._managed_ids:continue
					var goal:Dictionary=scene._resident_goal(npc,rain)
					var key:="%s/%s/%s/%s"%[goal.area,npc.id,goal.key,goal.target]
					if key in rows:continue
					rows[key]={"area":goal.area,"name":npc.id,"post":goal.key,"first_day":day,"minute":minute,"rain":rain,"x":goal.target.x,"y":goal.target.y}
	var area_keys:Dictionary
	for row:Dictionary in rows.values():area_keys[row.area]=true
	for area:String in area_keys:
		scene.set_region(area,Vector2.ZERO,false)
		for row:Dictionary in rows.values():
			if row.area!=area:continue
			var target:=Vector2(row.x,row.y)
			row["walkable"]=scene.world.walkable(target)
			row["npc"]=scene.world.npc_grid_walkable(target)
			if not row.walkable or not row.npc:
				row["nearest"]=str(scene.world.nearest_walkable(target))
				print("Posto · ",row)
				errors.append(row)
	var file:=FileAccess.open(OS.get_environment("LUNAVALE_E8_OUTPUT").path_join("postos.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"stations":rows,"errors":errors},"  "))
	file.close()
	var done:=await Shutdown.shutdown(self,scene)
	print(rows.size()," postos distintos · ",errors.size()," bloqueios.")
	quit(0 if errors.is_empty() and done.released else 1)
