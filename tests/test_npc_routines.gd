extends SceneTree
## Real world geometry and real movement, no mocks, graphics or save writes.
const Routine := preload("res://scripts/npc_routine.gd")
const Content := preload("res://scripts/content.gd")
const TIMES := [360.0,719.0,720.0,839.0,840.0,1079.0,1080.0,1380.0]
var checks := 0
var routes := 0
var movement_steps := 0
var continuous_frames := 0
var continuous_actor_steps := 0
var longest_route_us := 0
var timings: Dictionary = {}
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var world: Node2D = load("res://scripts/world.gd").new()
	root.add_child(world)
	var game: Node = root.get_node("Game")
	if game == null:
		world.free()
		quit(1)
		return
	var old_pet: bool = game.pet
	game.pet = true # Include the repaired house portal as an obstacle to routines.
	var routine := Routine.new()
	var total := 0
	var clock_started := Time.get_ticks_msec()
	for region: String in ["farm","town","forest","lake","stone","marsh","grove"]:
		world.configure(region)
		var started := Time.get_ticks_msec()
		routine.configure(world)
		var cold_ms := Time.get_ticks_msec()-started
		timings[region] = {"cold_ms":cold_ms}
		print("Routine navcache %s: %dms"%[region,cold_ms])
		var built_graph: AStar2D = routine._graph
		started = Time.get_ticks_msec()
		routine.configure(world)
		var warm_ms := Time.get_ticks_msec()-started
		timings[region]["warm_ms"] = warm_ms
		print("Routine navcache reentry %s: %dms"%[region,warm_ms])
		if region != "farm": _check(built_graph == routine._graph,region+" reentry reuses geometry graph")
		else: _check(routine._graph.get_point_count() == 0,"Farm without residents creates no navigation graph")
		for npc: Dictionary in Content.NPCS:
			if npc.region != region: continue
			total += 1
			_test_resident(world,routine,npc)
		if region != "farm": _test_continuity(world,routine)
	_test_detours(world,routine)
	_check(total == 24,"All 24 authored residents tested across their original regions")
	_test_phase_boundaries()
	_check(routine.route(Vector2(-1,-1),Vector2(800,544)).is_empty(),"Invalid origin cannot cause a teleport")
	_check(routine.route(Vector2(800,544),Vector2(-1,-1)).is_empty(),"Invalid target is not returned as a route")
	var wrong: Dictionary = routine.destination(Content.NPCS[0],360,false)
	_check(not bool(wrong.available),"A resident from another map is not assigned a local destination")
	game.pet = old_pet
	world.free()
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var report := {"checks":checks,"routes":routes,"movement_steps":movement_steps,"continuous_frames":continuous_frames,"continuous_actor_steps":continuous_actor_steps,"simulated_seconds_per_region":1200,"hz":30,"max_route_us":longest_route_us,"timings":timings,"failures":failures}
	var output := FileAccess.open("res://test-results/npc_routines.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	if failures.is_empty():
		print("PASS: %d NPC routine checks, %d routes, %d route movement steps, %d continuous actor steps in20min/region at30Hz; max route%.3fms. 24 residents, seven regions, all hour/rain phases. %dms. No saves touched."%[checks,routes,movement_steps,continuous_actor_steps,longest_route_us/1000.0,Time.get_ticks_msec()-clock_started])
	else:
		for failure: String in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)

func _test_resident(world: Node2D, routine: RefCounted, npc: Dictionary) -> void:
	var base := Vector2(npc.pos[0],npc.pos[1])*32.0
	var previous := base
	var unique: Dictionary = {}
	for raining: bool in [false,true]:
		for minute: float in TIMES:
			var name: String = "%s %d %s"%[npc.id,minute,"rain" if raining else "clear"]
			var planned: Dictionary = Routine.schedule(npc,minute,raining)
			var dest: Dictionary = routine.destination(npc,minute,raining)
			_check(bool(dest.available),name+" destination is available")
			_check(world.walkable(dest.target) and world.boundary_transition(dest.target).is_empty(),name+" standing point avoids geometry, water and doors")
			_check(dest.target == planned.target,name+" authored destination needs no safety correction")
			_check(dest == routine.destination(npc,minute,raining),name+" repeated selection is deterministic")
			_check(not str(dest.label).is_empty(),name+" diary has a concrete activity label")
			var key: String = dest.key
			if not unique.has(key):
				unique[key] = dest.target
				_test_route(world,routine,base,dest.target,name+" from initial service")
				_test_route(world,routine,dest.target,base,name+" return to initial service")
			_test_route(world,routine,previous,dest.target,name+" phase transition")
			previous = dest.target
	if npc.id == "clovis":
		_check(unique.size() == 1 and unique.workshop == base,"Clóvis always remains at the workshop")
	else:
		_check(unique.size() == 5,npc.id+" has five stable schedule phases")
		_check(unique.work_morning != unique.work_afternoon,npc.id+" has distinct morning/afternoon work stations")
		_check(unique.shelter != unique.work_morning,npc.id+" actually seeks a separate rain shelter")
		for other: Dictionary in Content.NPCS:
			if other.region != npc.region or other.id == npc.id: continue
			for phase: int in range(5):
				var time := 360.0 if phase == 0 else 750.0 if phase == 1 else 900.0 if phase == 2 else 1200.0
				var peer: Dictionary = routine.destination(other,time,phase == 4)
				var mine: Dictionary = routine.destination(npc,time,phase == 4)
				_check(mine.target.distance_to(peer.target) >= 24,npc.id+" / "+str(other.id)+" keep separate standing positions in phase%d"%phase)

func _test_route(world: Node2D, routine: RefCounted, from: Vector2, target: Vector2, label: String) -> void:
	var started := Time.get_ticks_usec()
	var path: PackedVector2Array = routine.route(from,target)
	longest_route_us = maxi(longest_route_us,Time.get_ticks_usec()-started)
	routes += 1
	_check(not path.is_empty(),label+" route exists")
	if path.is_empty(): return
	_check(path[0].distance_to(from)<0.01 and path[-1].distance_to(target)<0.01,label+" retains exact endpoints")
	var at := from
	var safe := true
	var reached := true
	for index: int in range(1,path.size()):
		var next := path[index]
		var segment_start := at
		var samples := maxi(1,ceili(at.distance_to(next)/2.0))
		for sample: int in range(samples+1):
			var p := segment_start.lerp(next,float(sample)/samples)
			if not world.walkable(p) or not world.boundary_transition(p).is_empty(): safe = false
		# Production walks at 26px/s. Verify repeated 1/30s movement as well as
		# the whole segment: a coarse endpoint check can miss corner collisions.
		var limit := ceili(at.distance_to(next)/(26.0/30.0))+8
		for step: int in range(limit):
			if at.distance_to(next)<0.001: break
			var desired := at.direction_to(next)*minf(26.0/30.0,at.distance_to(next))
			var moved: Vector2 = world.move_actor(at,desired)
			movement_steps += 1
			if moved.distance_to(at+desired)>0.02 or not world.walkable(moved): safe = false
			at = moved
		if at.distance_to(next)>0.05: reached = false
	_check(safe,label+" never cuts a base, shoreline, pier or doorway")
	_check(reached and at.distance_to(target)<0.05,label+" real movement reaches destination without sliding or teleporting")

func _test_continuity(world: Node2D, routine: RefCounted) -> void:
	var states: Array[Dictionary] = []
	for npc: Dictionary in Content.NPCS:
		if npc.region != world.region: continue
		states.append({"npc":npc,"pos":Vector2(npc.pos[0],npc.pos[1])*32.0,"path":PackedVector2Array(),"waypoint":0,"key":"","travel":0.0,"safe":true,"changes":0})
	var started := Time.get_ticks_msec()
	# Twenty continuous simulated minutes, fixed30Hz; the real game clock rate
	# traverses every daily phase. Rain starts/stops while some actors are walking.
	for frame: int in range(36000):
		var minute := fposmod(660.0+frame/30.0*1.35,1440.0)
		var rain := frame >= 9000 and frame < 15000
		continuous_frames += 1
		for state: Dictionary in states:
			var destination: Dictionary = routine.destination(state.npc,minute,rain)
			if state.key != destination.key:
				var route_start := Time.get_ticks_usec()
				state.path = routine.route(state.pos,destination.target)
				longest_route_us = maxi(longest_route_us,Time.get_ticks_usec()-route_start)
				state.waypoint = 1
				state.key = destination.key
				state.changes += 1
				if state.path.is_empty(): state.safe = false
			continuous_actor_steps += 1
			if int(state.waypoint) >= state.path.size(): continue
			var at: Vector2 = state.pos
			var goal: Vector2 = state.path[state.waypoint]
			var desired := at.direction_to(goal)*minf(26.0/30.0,at.distance_to(goal))
			var moved: Vector2 = world.move_actor(at,desired)
			if moved.distance_to(at+desired)>0.02 or moved.distance_to(at)>26.0/30.0+0.01 or not world.walkable(moved) or not world.boundary_transition(moved).is_empty(): state.safe = false
			state.pos = moved
			state.travel += at.distance_to(moved)
			if moved.distance_to(goal)<0.001: state.waypoint += 1
	for state: Dictionary in states:
		_check(state.safe,str(state.npc.id)+" continuous20min: no invalid route, collision slide, doorway entry or teleport")
		_check(state.travel>24 if state.npc.id!="clovis" else state.travel<0.01,str(state.npc.id)+" continuous20min: appropriate visible movement")
		_check(state.changes>=5 if state.npc.id!="clovis" else state.changes==1,str(state.npc.id)+" continuous20min: correct phase transitions")
	timings[str(world.region)]["continuous_20min_ms"] = Time.get_ticks_msec()-started
	print("Routine continuous20min %s: %dms"%[world.region,Time.get_ticks_msec()-started])

func _test_detours(world: Node2D, routine: RefCounted) -> void:
	# Explicit obstructions exercise graph routing rather than only open clearings.
	for entry: Array in [
		["town",Vector2(384,276),Vector2(384,410)],
		["town",Vector2(752,584),Vector2(884,584)],
		["forest",Vector2(714,288),Vector2(786,324)],
		["lake",Vector2(1080,668),Vector2(1104,812)],
		["marsh",Vector2(1200,300),Vector2(1180,428)],
		["grove",Vector2(684,360),Vector2(784,390)],
	]:
		world.configure(entry[0])
		routine.configure(world)
		_test_route(world,routine,entry[1],entry[2],"Obstacle detour "+str(entry[0]))

func _test_phase_boundaries() -> void:
	var npc: Dictionary = Content.NPCS[0]
	for entry: Array in [[719,"work_morning"],[720,"break"],[839,"break"],[840,"work_afternoon"],[1079,"work_afternoon"],[1080,"evening"]]:
		_check(Routine.schedule(npc,entry[0],false).key == entry[1],"Exact phase boundary "+str(entry[0]))
	_check(Routine.schedule(npc,360,false) == Routine.schedule(npc,1800,false),"Schedule repeats deterministically on the next day")
	for time: float in TIMES: _check(Routine.schedule(npc,time,true).key == "shelter","Rain overrides work and social phases")

func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition: failures.append(label)
