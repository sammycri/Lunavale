extends SceneTree
const Shutdown=preload("res://tests/scene_shutdown.gd")
func _initialize()->void:
	go.call_deferred()

func go()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		quit(2)
		return
	var app:Node=load("res://scenes/release.tscn").instantiate()
	app.save_directory="user://inicio"
	root.add_child(app)
	app.set_process(false)
	var game:Node=root.get_node("Game")
	game.new_game()
	var world_source:GDScript=app.world.get_script()
	var perf:Dictionary={}
	var order:Array=app._managed_areas.duplicate()
	var nav_source:GDScript=load("res://scripts/npc_routine.gd")
	var reference:GDScript=load("res://rotas_base.gd") if "--pair" in OS.get_cmdline_user_args() else null
	var errors:=0
	var count:=6 if reference else 5
	for rep:int in count:
		for area:String in order:
			var start:=Time.get_ticks_usec()
			var room:Node2D=world_source.new()
			room.navigation_only=true
			room.configure(area)
			var graph_start:=Time.get_ticks_usec()
			if not perf.has(area):
				perf[area]={"resources":room.resources.size(),"terrain":[],"router":[],"reference":[]}
			perf[area].terrain.append(graph_start-start)
			var previous:RefCounted
			for script:GDScript in ([reference,nav_source] if rep%2==0 else [nav_source,reference]):
				if script==null:continue
				var tick:=Time.get_ticks_usec()
				var routine:RefCounted=script.new()
				routine.configure(room,true,room.interior_data.is_empty())
				var span:=Time.get_ticks_usec()-tick
				perf[area]["router" if script==nav_source else "reference"].append(span)
				perf[area]["nodes"]=routine._cells.size()
				if previous:
					if previous._cells!=routine._cells or previous._components!=routine._components:errors+=1
					for id:int in previous._graph.get_point_ids():
						if previous._graph.get_point_connections(id)!=routine._graph.get_point_connections(id):errors+=1
				previous=routine
			room.free()
	var file:=FileAccess.open(output.path_join("preparo.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(perf))
	file.close()
	print(order.size()," áreas, ",errors," diferenças")
	var state:=await Shutdown.shutdown(self,app)
	quit(0 if state.released and not errors else 1)
