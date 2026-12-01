extends SceneTree
## Diagnostic fixture for the interrupted campaign's day3/floor1 geometry.
## Fresh resources differ from the campaign's already mined subset; this probe
## distinguishes authored face availability from navigation, not earned progress.
const Approach=preload("res://tests/work_contact_approach.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")

func _initialize() -> void: _run.call_deferred()

func _run() -> void:
	var game:=root.get_node("Game")
	var directory: String="user://work_access_probe_%d"%OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	var main: Node=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	game.day=3
	main.set_region("mine",Vector2(1066,458),false,1)
	main.enemies.clear()
	var driver:=Driver.new(main)
	driver._prepare_nav()
	var source: Vector2i=driver._grid_near(main.hero)
	var portals: Array[Dictionary]=[]
	for portal: Dictionary in main.world.portals:
		portals.append({"id":portal.id,"trigger":str(portal.trigger),"latched":main.portal_latches.has(str(portal.id))})
		if main.portal_latches.has(str(portal.id)) and (portal.trigger as Rect2).has_point(main.hero): continue
		var volume: Rect2=(portal.trigger as Rect2).grow(2)
		var minimum:=Vector2i((volume.position/8).floor())
		var maximum:=Vector2i((volume.end/8).ceil())
		for y in range(minimum.y,maximum.y+1):
			for x in range(minimum.x,maximum.x+1):
				var cell:=Vector2i(x,y)
				if driver.nav.is_in_boundsv(cell) and volume.has_point(Vector2(cell)*8): driver.nav.set_point_solid(cell,true)
	var entries: Array[Dictionary]=[]
	for resource: Dictionary in main.world.resources:
		if resource.kind not in ["stone","copper","iron","crystal"]: continue
		if not str(resource.id).ends_with(":9"): continue
		var candidates:=Approach.candidates(main.world,resource)
		var reachable:=0
		for candidate: Dictionary in candidates:
			for anchor: Vector2 in Approach.anchors(main.world,candidate.feet,8):
				if not driver.nav.get_id_path(source,Vector2i((anchor/8).round())).is_empty(): reachable+=1; break
		entries.append({"id":str(resource.id),"position":str(resource.pos),"faces":candidates.size(),"connected_faces":reachable})
	var rounded:=Vector2i((main.hero/8).round())
	var report: Dictionary={"scope":"Fresh isolated day3/floor1 geometry with campaign-equivalent automatic-portal nav mask; campaign prior removals are not reconstructed","hero":str(main.hero),"rounded_cell":str(rounded),"rounded_solid":driver.nav.is_point_solid(rounded),"rounded_world_walkable":main.world.walkable(Vector2(rounded)*8),"connected_source_cell":str(source),"source_solid":driver.nav.is_point_solid(source),"source_connection":Approach.connected(main.world,main.hero,Vector2(source)*8),"portals":portals,"entries":entries}
	var output:=FileAccess.open("res://test-results/work_access_probe.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")); output.close()
	print(JSON.stringify(report))
	driver.main=null; driver.tree=null; driver=null
	await Shutdown.shutdown(self,main)
	main=null; game.save_override=""
	for file: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+file)
	DirAccess.remove_absolute(directory)
	quit()
