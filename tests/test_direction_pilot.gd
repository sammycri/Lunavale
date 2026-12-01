extends SceneTree
## Isolated direction bench geometry, not campaign or art acceptance.
const Catalog := preload("res://assets/art/pilot_v1/pilot_catalog.gd")
const Terrain := preload("res://assets/art/pilot_v1/pilot_terrain.gd")
var checks := 0
var failures: Array[String] = []
var scene: Node2D

func _initialize() -> void: _run.call_deferred()

func _check(condition: bool, label: String) -> void:
	checks+=1
	if not condition: failures.append(label)

func _run() -> void:
	scene=load("res://scenes/art_direction_pilot.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	for id: String in ["house","workshop","tree","arch","well"]:
		var entry := Catalog.definition(id)
		_check(not entry.is_empty(),"Required pilot asset: "+id)
		if entry.is_empty(): continue
		var texture := Catalog.texture(id)
		_check(texture!=null,"Import of "+id)
		if texture==null: continue
		_check(texture.get_size()==Vector2(entry.native_canvas[0],entry.native_canvas[1]),"Original native dimensions: "+id)
		var used: Rect2i=texture.get_image().get_used_rect()
		var expected_bounds := Rect2i(int(entry.alpha_bbox[0]),int(entry.alpha_bbox[1]),int(entry.alpha_bbox[2]),int(entry.alpha_bbox[3]))
		_check(used==expected_bounds,"Measured alpha bounds: "+id+" / "+str(used))
		_check(not entry.footprints_native.is_empty(),"Authored contact bases: "+id)
		_check(FileAccess.get_sha256(str(entry.path))==str(entry.sha256),"Preserved source hash: "+id)
		if id in ["house","workshop"]:
			_check(entry.door_native[2]>=28 and entry.door_native[3]>=60,"Adult doorway minimum: "+id)
		if id=="arch":
			_check(entry.passage_native[2]>=28 and entry.passage_native[3]>=60,"Adult arch passage")
	for id: String in ["path_tiles","water_tiles"]:
		var rectangles := Terrain.tile_rects(id)
		_check(rectangles.size()==16,"All16 Wang corner combinations: "+id)
		for mask in 16:
			_check(rectangles.has(mask),"Corner lookup "+id+"/"+str(mask))
			if rectangles.has(mask): _check(rectangles[mask].size==Vector2(32,32),"Native32 tile "+id+"/"+str(mask))
	for prop: Dictionary in scene.objects:
		var feet: Vector2=prop.feet
		_check(scene.walkable(feet+Vector2(0,12)),"Accessible approach: "+str(prop.id))
		_check(scene.walkable(feet+Vector2(0,-50)),"Roof/canopy has no ground contact: "+str(prop.id))
		if prop.id=="arch":
			var start := feet+Vector2(0,25)
			var end: Vector2=scene.move_actor(start,Vector2(0,-105))
			_check(end.distance_to(start+Vector2(0,-105))<0.01,"Full swept arch passage")
			for box: Rect2 in Catalog.footprints("arch",feet): _check(not scene.walkable(box.get_center()),"Arch pillars block body")
		else:
			for box: Rect2 in Catalog.footprints(str(prop.id),feet): _check(not scene.walkable(box.get_center()),"Base blocks body: "+str(prop.id))
	_check(Terrain.wet(Vector2(30,10)*Terrain.STEP),"Pond center is water")
	_check(not scene.walkable(Vector2(30,10)*Terrain.STEP),"Pond blocks body")
	_check(not Terrain.wet(Vector2(12,15)*Terrain.STEP),"Ground is dry")
	_test_water_masks()
	var before := Vector2(680,268)
	var after: Vector2=scene.move_actor(before,Vector2(230,0))
	_check(after.x<800 and scene.walkable(after),"Swept shore contact does not cross pond")
	_test_routes()
	await _test_well_input()
	var report := {"suite":"isolated_art_direction_geometry","checks":checks,"failures":failures,"scope":"No campaign, no human input claim, no art approval or platform certification","scale":Catalog.WORLD_SCALE}
	var file := FileAccess.open("res://assets/art/pilot_v1/evidence/geometry.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  ")+"\n")
	scene.free()
	if failures.is_empty(): print("PASS: ",checks," isolated direction pilot checks")
	else:
		for failure in failures: push_error(failure)
		print("FAIL: ",failures.size()," / ",checks)
	quit(0 if failures.is_empty() else 1)

func _press_e() -> void:
	var event := InputEventKey.new()
	event.keycode=KEY_E
	event.physical_keycode=KEY_E
	event.pressed=true
	Input.parse_input_event(event)
	await process_frame
	event=InputEventKey.new()
	event.keycode=KEY_E
	event.physical_keycode=KEY_E
	event.pressed=false
	Input.parse_input_event(event)
	await process_frame

func _test_well_input() -> void:
	# Explicit isolated position fixtures, real key dispatch, no Game or reward mutations.
	scene.hero=Vector2(282,454)
	await _press_e()
	_check(scene.well_state=="inspecting","E starts nearby well inspection")
	scene._process(1.3)
	_check(scene.well_state=="observed" and scene.well_inspections==1,"Inspection completes once with result")
	scene._process(3.0)
	_check(scene.well_inspections==1,"Idle updates do not repeat completion")
	await _press_e()
	await _press_e()
	_check(scene.well_state=="idle" and scene.well_inspections==1,"E cancels unfinished inspection")
	await _press_e()
	scene.hero=Vector2(400,454)
	scene._process(0.1)
	_check(scene.well_state=="idle","Walking away cancels well inspection")
	await _press_e()
	_check(scene.well_state=="idle","Remote E does not operate well")

func _test_water_masks() -> void:
	# Native raster classification, cached once. No dry holes in the pure water tile.
	Terrain._build_water_masks()
	var pure: PackedByteArray=Terrain._water_masks[0]
	var full_water := true
	for value: int in pure:
		if value!=1: full_water=false
	_check(full_water,"Pure water tile has no dry ripple holes")
	var pure_land: PackedByteArray=Terrain._water_masks[15]
	var full_land := true
	for value: int in pure_land:
		if value!=0: full_land=false
	_check(full_land,"Pure grass tile remains entirely dry")
	var texture := Catalog.texture("water_tiles").get_image()
	for mask: int in [1,2,4,8,3,5,10,12]:
		var rect: Rect2=Terrain.tile_rects("water_tiles")[mask]
		var contacts: PackedByteArray=Terrain._water_masks[mask]
		var changes := 0
		var within_one_pixel := true
		for y in 32:
			for x in 32:
				var source_water := texture.get_pixel(int(rect.position.x)+x,int(rect.position.y)+y) in Terrain.WATER_COLORS
				if (contacts[y*32+x]!=0)==source_water: continue
				changes+=1
				var nearby_opposite := false
				for dy in range(-1,2):
					for dx in range(-1,2):
						var pixel := Vector2i(clampi(x+dx,0,31),clampi(y+dy,0,31))
						var neighbor_water := texture.get_pixel(int(rect.position.x)+pixel.x,int(rect.position.y)+pixel.y) in Terrain.WATER_COLORS
						if neighbor_water!=source_water: nearby_opposite=true
				if not nearby_opposite: within_one_pixel=false
		_check(within_one_pixel,"Shore classification within1native pixel: corner mask "+str(mask)+" / changes "+str(changes))
	for segment: Array in [[Vector2(680,268),Vector2(810,268)],[Vector2(926,268),Vector2(810,268)],[Vector2(810,180),Vector2(810,268)],[Vector2(810,370),Vector2(810,268)]]:
		_check(scene.walkable(segment[0]),"Valid shoreline approach origin "+str(segment[0]))
		var reached: Vector2=scene.move_actor(segment[0],segment[1]-segment[0])
		_check(scene.walkable(reached) and reached.distance_to(segment[1])>12,"Four-side swept shoreline contact "+str(segment[0]))

func _test_routes() -> void:
	var frontier: Array[Vector2i] = [Vector2i(22,26)]
	var visited: Dictionary = {frontier[0]:true}
	var index := 0
	while index<frontier.size():
		var cell := frontier[index]
		index+=1
		for offset: Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var candidate := cell+offset
			if visited.has(candidate): continue
			var from := Vector2(cell)*16
			var target := Vector2(candidate)*16
			if not scene.walkable(target): continue
			if scene.move_actor(from,target-from).distance_to(target)>0.01: continue
			visited[candidate]=true
			frontier.append(candidate)
	for prop: Dictionary in scene.objects:
		var target: Vector2=prop.feet+Vector2(0,16)
		var reachable := false
		for cell: Vector2i in visited:
			var from := Vector2(cell)*16
			if from.distance_to(target)<=24 and scene.move_actor(from,target-from).distance_to(target)<0.01:
				reachable=true
				break
		_check(reachable,"Continuous route to "+str(prop.id))
