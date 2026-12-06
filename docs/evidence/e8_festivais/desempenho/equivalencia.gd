extends SceneTree
## Differential test for the conservative probe. Runs on the candidate copy
## only. unmodified_router.gd is the original NPCRoutine, with class_name
## removed to avoid a duplicate global name in the temporary project.
const RNG_SEED := 938762
const RUNS := [1,7,60]
const EDGE_OFFSETS := [-2.001,-0.001,0.0,0.001,2.001]
const Grid := preload("res://scripts/world_grid.gd")
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")
var game: Node
var seed_rng := RandomNumberGenerator.new()
var report := {"seed":RNG_SEED,"days":RUNS,"regions":[],"positions":0,"move":0,"routes":0,
	"free":0,"solid":0,"unknown":0,"differences":0,"examples":[]}
var world: Node2D
var scan: RefCounted
var ref_router: RefCounted
var optimized: RefCounted
var world_script: GDScript
var before: GDScript
var after: GDScript

func _initialize() -> void: run.call_deferred()

func failure(kind: String, p: Vector2, expect: Variant, actual: Variant) -> void:
	report.differences += 1
	if report.examples.size()<20:
		report.examples.append([game.day,world.region,kind,str(p),str(expect),str(actual)])

func check(p: Vector2) -> void:
	var exact: bool = world.walkable(p)
	var actual: bool = scan.walkable(p)
	var state: int = scan.classify(p)
	if state==0:
		report.free += 1
		if not world.boundary_transition(p).is_empty():
			failure("trigger",p,world.boundary_transition(p),state)
	elif state==255: report.solid += 1
	else: report.unknown += 1
	if exact!=actual: failure("floor",p,exact,actual)
	report.positions += 1

func edges(r: Rect2) -> void:
	for offset: float in EDGE_OFFSETS:
		for t: float in [0.0,0.25,0.5,0.75,1.0]:
			var middle := r.position.lerp(r.end,t)
			check(Vector2(r.position.x+offset,middle.y))
			check(Vector2(r.end.x+offset,middle.y))
			check(Vector2(middle.x,r.position.y+offset))
			check(Vector2(middle.x,r.end.y+offset))

func geometry_checks() -> void:
	for obj: Rect2 in world.obstacles: edges(world.expanded_body_obstacle(obj))
	if not world.interior_data.is_empty():
		var half: Vector2 = world.BODY_HALF
		for room: Rect2 in world.interior_data.rooms:
			edges(room)
			edges(room.grow_individual(-half.x,-half.y,-half.x,-half.y))
	for obj: Dictionary in world.portals:
		edges(obj.trigger)
		if obj.has("barrier"): edges(world.expanded_body_obstacle(obj.barrier))
	for obj: Dictionary in world.exits:
		edges(Rect2(obj.contact-Vector2(8,8),Vector2(16,16)))
	for obj: Dictionary in world.resources:
		var cell := Grid.footprint(obj)
		var box := Rect2(Vector2(cell.position)*Grid.SIZE,Vector2(cell.size)*Grid.SIZE)
		if box.has_area(): edges(world.expanded_body_obstacle(box))
	for p: Vector2 in world.water_polygon:
		edges(Rect2(p-Vector2(9,5),Vector2(18,10)))
	for deck: Rect2 in world.decks: edges(deck)
	edges(Rect2(Vector2.ZERO,world.bounds))
	edges(Rect2(Vector2(20,28),world.bounds-Vector2(40,48)))

func simulate_movement(from: Vector2, motion: Vector2) -> void:
	var actual: Vector2 = world.trace_actor(from,motion,scan)
	var expected: Vector2 = world.move_actor(from,motion)
	if actual!=expected:
		failure("motion "+str(motion),from,expected,actual)
	report.move+=1

func cases(points: Array[Vector2], number: int) -> void:
	if points.is_empty():failure("no points",Vector2.ZERO,"many","zero");return
	for i: int in number:
		var from := points[seed_rng.randi_range(0,points.size()-1)]
		var to := points[seed_rng.randi_range(0,points.size()-1)]
		var expected: PackedVector2Array=ref_router.route(from,to)
		var actual: PackedVector2Array=optimized.route(from,to)
		if expected!=actual: failure("path "+str(to),from,expected,actual)
		if optimized._scan!=null: failure("lifetime",from,"released","held")
		report.routes+=1

func sample(region: String) -> void:
	world=world_script.new()
	world.navigation_only=true
	world.configure(region)
	if game.day==7:
		# Dynamic changes after configure. A later scan must see the new
		# obstacle footprints, depleted resources and unlocked doors.
		for i: int in range(0,world.resources.size(),2):
			game.removed[world.resources[i].id]=true
		for p: Dictionary in world.portals:
			if p.has("requires"): game.set_flag(p.requires)
		if world.interior_data.is_empty():
			world.obstacles.append(Rect2(224.19,508.98,61.41,16.05))
			world.obstacles.append(Rect2(477.2,516.1,16.0,9.0))
	var bounds: Vector2=world.bounds
	scan=world.route_clearance(Vector2.ZERO,bounds - Vector2.ONE)
	if not scan:
		failure("mask",Vector2.ZERO,"created","null")
		world.free()
		return
	geometry_checks()
	var a:=Rect2(Vector2.ZERO,bounds)
	if not world.interior_data.is_empty():
		var rooms: Array=world.interior_data.rooms
		a=rooms[0]
		for r: Rect2 in rooms: a=a.merge(r)
	var open: Array[Vector2]=[]
	for i: int in 1500:
		var p:=a.position+Vector2(seed_rng.randf(),seed_rng.randf())*a.size
		check(p)
		if i%12==0:
			simulate_movement(p,Vector2.from_angle(seed_rng.randf()*TAU)*seed_rng.randf_range(0,64))
		if scan.walkable(p) and world.boundary_transition(p).is_empty():
			open.append(p)
	# Matched probes: exact graph/segment validation, no oracle injected.
	ref_router=before.new()
	optimized=after.new()
	for router: RefCounted in [ref_router,optimized]:
		router.configure(world,true,world.interior_data.is_empty())
	cases(open,12)
	# Change a gate and the geometry after the graph and first probe.
	world.obstacles.append(Rect2(431.2,412,10.9,45.4))
	if not world.resources.is_empty():
		game.removed[world.resources[0].id]=true
	for p: Dictionary in world.portals:
		if p.has("requires"): game.set_flag(p.requires,not game.flag(p.requires))
	cases(open,4)
	scan=null
	ref_router=null
	optimized=null
	world.free()

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		quit(2);return
	seed_rng.seed=RNG_SEED
	game=root.get_node("Game")
	world_script=load("res://scripts/world_expansion.gd")
	before=load("res://unmodified_router.gd")
	after=load("res://scripts/npc_routine.gd")
	var scene: Node=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://e8_diferencial"
	root.add_child(scene)
	scene.set_process(false)
	var areas: Array=scene._managed_areas.duplicate()
	if not "farm" in areas: areas.append("farm")
	report.regions=areas
	for day: int in RUNS:
		for region: String in areas:
			game.new_game()
			game.day=day
			sample(region)
			print(day," ",region)
			await process_frame
	var file:=FileAccess.open(output.path_join("diferencial.json"),FileAccess.WRITE)
	if file==null:quit(1);return
	file.store_string(JSON.stringify(report,"  "))
	file.close()
	print("Verificação ", report.positions, " posições, ",report.routes," caminhos, ",report.differences," falhas")
	var shutdown: RefCounted=load("res://tests/scene_shutdown.gd").new()
	var result: Dictionary=await shutdown.shutdown(self,scene)
	quit(0 if result.released and report.differences==0 else 1)

