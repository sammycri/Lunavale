extends SceneTree
## Physical ground contact and connected map boundaries, independent of UI.
const Content = preload("res://scripts/content.gd")
const ResourceGeometry = preload("res://scripts/resource_geometry.gd")
const Grid = preload("res://scripts/world_grid.gd")
const Intent = preload("res://scripts/work_intent.gd")
const REGIONS := ["farm", "town", "forest", "lake", "marsh", "stone", "grove"]
const DIRECTIONS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
var world: Node2D
var checks := 0
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	world = load("res://scripts/world.gd").new()
	root.add_child(world)
	_test_contact_shapes()
	for region: String in REGIONS:
		world.configure(region)
		_test_region(region)
	_test_boundaries()
	_test_mine_sweep()
	world.free()
	if failures.is_empty():
		print("PASS: %d world geometry checks; 7 connected maps, bidirectional edge routes, every NPC/marker/resource, ground contacts, depth anchors, arch passages and swept movement." % checks)
		quit(0)
	else:
		for failure: String in failures: push_error(failure)
		print("FAIL: %d of %d geometry checks" % [failures.size(), checks])
		quit(1)

func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition: failures.append(label)

func _test_contact_shapes() -> void:
	# Isolate each real asset shape, keeping unrelated scenery out of regressions.
	var at := Vector2(800, 700)
	var size := Vector2(200, 200)
	world.region = "farm"
	for asset: String in ["oak", "apple_tree", "treehouse", "house", "home_0", "home_1", "home_2", "greenhouse", "well", "ruins_arch"]:
		world.props.clear()
		world.obstacles.clear()
		world.prop(asset, at, size, true)
		var object: Dictionary = world.props[0]
		_check(is_equal_approx(object.sort_y, 680.0), "Ground sorting anchor: " + asset)
		for rect: Rect2 in world.obstacles:
			_check(not world.walkable(rect.get_center()), "Solid physical base: " + asset)
			_check(is_equal_approx(rect.end.y, object.sort_y), "Contact/occlusion alignment: " + asset)
		_check(world.walkable(at - Vector2(0, 130)), "Can stand behind roof/canopy: " + asset)
		_check(world.walkable(at + Vector2(0, 12)), "Can stand in front of base: " + asset)
		if asset in ["oak", "apple_tree", "treehouse"]:
			_check(world.walkable(at + Vector2(50, -34)), "Can walk beside trunk below canopy: " + asset)
			var start := at + Vector2(-120, -34)
			var end: Vector2 = world.move_actor(start, Vector2(240, 0))
			_check(end.x < at.x and world.walkable(end), "Large movement cannot tunnel through trunk: " + asset)
		elif asset == "ruins_arch":
			_check(world.obstacles.size() == 2, "Arch has two independent pillars")
			var start := at + Vector2(0, 30)
			var end: Vector2 = world.move_actor(start, Vector2(0, -140))
			_check(end.distance_to(start + Vector2(0, -140)) < 0.01, "Arch doorway is open throughout traversal")
			var side_start := at + Vector2(-110, -34)
			_check(world.move_actor(side_start, Vector2(220, 0)).x < at.x, "Large movement cannot tunnel through arch pillar")
		else:
			var rect: Rect2 = world.obstacles[0]
			var start := Vector2(rect.get_center().x, rect.position.y - 30)
			_check(world.move_actor(start, Vector2(0, 200)).y < rect.position.y, "Large movement cannot tunnel through base: " + asset)
	world.obstacles.clear()
	world.props.clear()
	world.obstacles.append(Rect2(750, 600, 50, 150))
	var slide: Vector2 = world.move_actor(Vector2(725, 620), Vector2(70, 100))
	_check(slide.x < 741 and slide.y > 715, "Diagonal movement slides along a wall")
	_check(world.move_actor(Vector2(800, 800), Vector2(0, 2000)).y <= world.bounds.y - 20, "Oversized movement respects map bounds")

func _flood() -> Dictionary:
	var declared := Vector2i(50, 50)
	var start := declared
	var found := false
	var nearest_squared := 37
	# The declared800,800 fixture point can now lie inside an occupied tile.
	# Pick the nearest valid16px anchor within96px, never seed a solid point or
	# search the whole map for a more convenient disconnected exploration area.
	for y: int in range(-6,7):
		for x: int in range(-6,7):
			var offset:=Vector2i(x,y)
			var distance_squared:=offset.length_squared()
			if distance_squared>36 or distance_squared>=nearest_squared: continue
			var candidate:=declared+offset
			if not world.walkable(Vector2(candidate)*16): continue
			start=candidate
			nearest_squared=distance_squared
			found=true
	_check(found,"Exploration flood has a valid16px starting anchor within96px: "+str(world.region))
	if not found:
		print("Geometry flood origin %s: declared=%s; no valid nearby grid16 anchor"%[world.region,Vector2(declared)*16])
		return {}
	print("Geometry flood origin %s: declared=%s; selected=%s; distance=%.2f"%[world.region,Vector2(declared)*16,Vector2(start)*16,(Vector2(start-declared)*16).length()])
	var visited := {start: true}
	var queue: Array[Vector2i] = [start]
	var index := 0
	while index < queue.size():
		var cell := queue[index]
		index += 1
		for direction: Vector2i in DIRECTIONS:
			var next := cell + direction
			if visited.has(next): continue
			var p := Vector2(next) * 16
			if not world.walkable(p): continue
			if world.move_actor(Vector2(cell)*16, Vector2(direction)*16).distance_to(p) > 0.01: continue
			visited[next] = true
			queue.append(next)
	return visited

func _reachable_near(visited: Dictionary, p: Vector2, radius: float) -> bool:
	for cell: Vector2i in visited:
		if (Vector2(cell)*16).distance_to(p) < radius: return true
	return false

func _reachable_mineral_tile(visited: Dictionary, resource: Dictionary) -> bool:
	var occupied:=Grid.footprint(resource)
	var game: Node=world.get_node("/root/Game")
	for index: int in Grid.DIRECTIONS.size():
		for y: int in range(occupied.position.y,occupied.end.y):
			for x: int in range(occupied.position.x,occupied.end.x):
				var target:=Vector2i(x,y)
				var origin_cell: Vector2i=target-Vector2i(Grid.CELL_STEPS[index])
				if occupied.has_point(origin_cell): continue
				# The exploration flood uses a16px lattice. Inspect its four points
				# inside this neighbouring32px cell, never a radial reach shortcut.
				for offset: Vector2i in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]:
					var flood_cell:=origin_cell*2+offset
					if not visited.has(flood_cell): continue
					var feet:=Vector2(flood_cell)*16
					var intent:=Intent.preview(feet,Grid.DIRECTIONS[index])
					if intent.is_empty() or intent.cell!=target: continue
					var selected:=Grid.resource_at(world.resources,intent.cell,game.removed)
					if not selected.valid or selected.status!="found" or str(selected.resource.id)!=str(resource.id): continue
					if world.has_line_of_sight(feet,Grid.center(intent.cell),str(resource.id)): return true
	return false

func _test_region(region: String) -> void:
	var visited := _flood()
	_check(visited.size() > 1000, "Open exploration area: " + region)
	for object: Dictionary in world.props:
		_check(object.has("sort_y") and float(object.sort_y) <= object.pos.y, "Depth metadata: %s/%s" % [region, object.asset])
		for shape: Rect2 in object.footprints:
			_check(not world.walkable(shape.get_center()), "Actual map contact: %s/%s" % [region, object.asset])
		if object.asset == "ruins_arch":
			var start: Vector2 = object.pos + Vector2(0, 20)
			var end: Vector2 = world.move_actor(start, Vector2(0, -100))
			_check(end.distance_to(start + Vector2(0, -100)) < 0.01, "Actual map arch passage: " + region)
	for npc: Dictionary in Content.NPCS:
		if npc.region != region: continue
		var p := Vector2(npc.pos[0], npc.pos[1])*32
		_check(world.walkable(p), "NPC stands on navigable ground: " + str(npc.id))
		_check(_reachable_near(visited, p, 50), "NPC reachable: " + str(npc.id))
	for marker: Dictionary in world.interactions:
		_check(_reachable_near(visited, marker.pos, 50), "Interaction reachable: %s/%s" % [region, marker.id])
	for resource: Dictionary in world.resources:
		if ResourceGeometry.supports(str(resource.kind)):
			var occupied:=Grid.footprint(resource)
			_check(occupied.has_area(),"Mineral has a valid full-cell footprint: "+str(resource.id))
			for y: int in range(occupied.position.y,occupied.end.y):
				for x: int in range(occupied.position.x,occupied.end.x):
					var cell:=Vector2i(x,y)
					_check(not world.walkable(Grid.center(cell)),"Occupied mineral cell blocks its center: "+str(resource.id))
					for corner: Vector2 in [Vector2(1,1),Vector2(31,1),Vector2(1,31),Vector2(31,31)]:
						_check(not world.walkable(Grid.rect(cell).position+corner),"Mineral footprint blocks corners independently of sprite alpha: "+str(resource.id))
			_check(_reachable_mineral_tile(visited,resource),"Solid mineral has a flood-reachable neighbouring target cell and unobstructed mining LOS: "+str(resource.id))
		else:
			_check(world.walkable(resource.pos) and _reachable_near(visited, resource.pos, 32), "Resource reachable: " + str(resource.id))
	for bug: Dictionary in world.bugs:
		_check(world.walkable(bug.pos) and _reachable_near(visited, bug.pos, 32), "Bug reachable: " + str(bug.id))
	for exit_route: Dictionary in world.exits:
		_check(_reachable_near(visited, exit_route.pos, 20), "Exit corridor reachable: %s/%s" % [region, exit_route.target])
	if region in ["lake", "marsh"]:
		_check(not world.walkable(Vector2(1450, 1000)), "Water blocks feet at south shoreline: " + region)
		_check(world.move_actor(Vector2(1100, 750), Vector2(400, 0)).x < 1132, "Cannot tunnel across water: " + region)
	if region == "lake":
		_check(world.decks.size() == 1, "Lake has one physical plank deck")
		var bridge: Dictionary = {}
		for object: Dictionary in world.props:
			if object.asset == "bridge": bridge = object
		_check(bridge.get("ground",false) and float(bridge.get("sort_y",0)) < 0, "Bridge flooring stays behind actors")
		_check(world.walkable(Vector2(1200,670)), "Bridge supports feet over lake")
		_check(not world.walkable(Vector2(1200,620)), "Bridge transparent margin is not a walkable deck")
		_check(not world.walkable(Vector2(1200,700)), "Water immediately below deck remains blocked")
		_check(world.move_actor(Vector2(1100,670),Vector2(130,0)).distance_to(Vector2(1230,670))<0.01, "Continuous shore-to-deck traversal")
		_check(world.move_actor(Vector2(1200,670),Vector2(100,0)).x < 1260, "Cannot step off far end of deck into water")
		_check(world.move_actor(Vector2(1200,670),Vector2(0,100)).y < 684, "Cannot step sideways from deck into water")

func _test_boundaries() -> void:
	for region: String in REGIONS:
		world.configure(region)
		var routes: Array = world.exits.duplicate(true)
		for exit_route: Dictionary in routes:
			world.configure(region)
			var edge: Vector2 = exit_route.pos
			match str(exit_route.edge):
				"west": edge.x = 20
				"east": edge.x = world.bounds.x - 20
				"north": edge.y = 28
				"south": edge.y = world.bounds.y - 20
			var moved: Vector2 = world.move_actor(exit_route.pos, edge - exit_route.pos)
			_check(moved.distance_to(edge) < 0.01, "Can walk to actual edge: %s/%s" % [region, exit_route.target])
			var route: Dictionary = world.boundary_transition(moved)
			_check(route.get("target", "") == exit_route.target, "Automatic boundary route: %s/%s" % [region, exit_route.target])
			_check(world.boundary_transition(exit_route.pos).is_empty(), "Signpost itself does not trigger early transition: " + region)
			var outside: Vector2 = edge + (Vector2(0, 100) if exit_route.edge in ["west", "east"] else Vector2(100, 0))
			_check(world.boundary_transition(outside).is_empty(), "No transition outside path corridor: " + region)
			world.configure(exit_route.target)
			_check(world.walkable(exit_route.arrival), "Arrival is walkable: " + str(exit_route.target))
			_check(world.boundary_transition(exit_route.arrival).is_empty(), "Arrival cannot bounce back: " + str(exit_route.target))
			var has_return := false
			for reverse: Dictionary in world.exits:
				if reverse.target == region: has_return = true
			_check(has_return, "Bidirectional route: %s/%s" % [region, exit_route.target])

func _test_mine_sweep() -> void:
	for floor_index in range(1, 13):
		world.configure("mine", floor_index)
		var spawn: Vector2 = (Vector2(world.data.spawn) + Vector2(0.5, 0.5))*32
		_check(world.walkable(spawn), "Mine entrance fits actor on floor %d" % floor_index)
		_check(world.boundary_transition(Vector2(20, 544)).is_empty(), "Mine never triggers outdoor routes")
		var path: PackedVector2Array = world.navigation.get_point_path(world.data.spawn, world.data.exit)
		var actor := spawn
		for index in range(1, path.size()): actor = world.move_actor(actor, path[index] - actor)
		_check(actor.distance_to(path[-1]) < 0.01, "Actor can traverse mine path on floor %d" % floor_index)
		for direction: Vector2i in DIRECTIONS:
			var moved: Vector2 = world.move_actor(spawn, Vector2(direction)*800)
			_check(world.walkable(moved) and world.has_line_of_sight(spawn, moved), "Swept mine movement stops at first wall on floor %d" % floor_index)
