extends "res://tests/test_integration.gd"
## Diagnostic subset of the integration harness, preserving inherited mine code.
func _run() -> void:
	game=root.get_node("Game")
	test_directory="user://native_flood_%d"%OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(test_directory)
	game.save_override=test_directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	_floor_eight()
	var released: Dictionary=await SceneShutdown.shutdown(self,main)
	main=null
	game.save_override=""
	for filename: String in DirAccess.get_files_at(test_directory): DirAccess.remove_absolute(test_directory+"/"+filename)
	DirAccess.remove_absolute(test_directory)
	for failure: String in failures: push_error(failure)
	print("Flood subset: checks=%d failures=%d released=%s"%[checks,failures.size(),str(released.released)])
	quit(0 if failures.is_empty() else 1)

func _collision_flood() -> Dictionary:
	var actual: Vector2=main.hero
	var center: Vector2=(actual/GRID).round()*GRID
	var result:=super._collision_flood()
	print("FLOOD: "+JSON.stringify({"size":result.size(),"floor":main.world.floor_index,"actual":str(actual),"actual_walkable":main.world.walkable(actual),"rounded":str(center),"rounded_walkable":main.world.walkable(center),"connected_anchors":str(WorkApproach.anchors(main.world,actual,GRID))}))
	return result

func _floor_eight() -> void:
	main.set_region("mine",Vector2.ZERO,false,8)
	main.enemies.clear()
	main.world.portals.clear()
	var reachable: Dictionary=_collision_flood()
	# Match the inherited staircase route and then use its actual contact planner.
	main.hero=(Vector2(main.world.data.spawn)+Vector2(0.5,0.5))*32
	var path: PackedVector2Array=main.world.navigation.get_point_path(main.world.data.spawn,main.world.data.exit)
	for index: int in range(1,path.size()):
		for step: int in 4: main.hero=main.world.move_actor(main.hero,(path[index]-main.hero).limit_length(8))
	reachable=_collision_flood()
	for attempt: int in main.world.resources.size():
		if _free_floor_reached(reachable): break
		var progressed:=false
		for resource: Dictionary in main.world.resources:
			if resource.kind not in ["stone","copper","iron","crystal"] or game.removed.has(resource.id): continue
			var approach:=_mining_approach(reachable,resource)
			if approach.is_empty(): continue
			print("APPROACH: "+JSON.stringify({"resource":resource.id,"current":str(main.hero),"feet":str(approach.feet),"anchor":str(approach.anchor),"heading":str(approach.heading)}))
			if not _follow_flood_to(approach.anchor) or not _follow_contact_segment(approach.feet): push_error("Probe route failed"); return
			main.facing=approach.heading
			main.tool=3
			for hit: int in 4:
				if game.removed.has(resource.id): break
				game.energy=game.max_energy()
				main.collect_resource(resource)
				_check(NormalClock.capture_matches(main,NormalClock.expected(main,approach.heading)),"Probe captures the independent directional normal clock")
				main._process(0.5)
			if not game.removed.has(resource.id): continue
			reachable=_collision_flood()
			progressed=true
			break
		if not progressed: break
	_check(_free_floor_reached(reachable),"Standalone floor8 room coverage")
