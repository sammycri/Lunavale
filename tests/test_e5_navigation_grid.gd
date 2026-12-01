extends SceneTree
## Confirms the indexed first scan produces exactly the old scalar graph and paths.

const AREAS := ["town", "marsh", "forest", "stone", "lake", "celia_house", "bento_workshop", "farm_house"]


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	var world_script: GDScript = load("res://scripts/world_expansion.gd")
	var routine_script: GDScript = load("res://scripts/npc_routine.gd")
	if not world_script.can_instantiate() or not routine_script.can_instantiate():
		quit(1)
		return
	var checked_cells := 0
	var checked_routes := 0
	for area: String in AREAS:
		var world: Node2D = world_script.new()
		world.navigation_only = true
		world.configure(area)
		var include_approaches: bool = world.interior_data.is_empty()
		var indexed: RefCounted = routine_script.new()
		var scalar: RefCounted = routine_script.new()
		indexed.configure(world, true, include_approaches)
		scalar._world = world
		scalar._allow_road_approaches = include_approaches
		_build_scalar(scalar, world, routine_script.STEP, routine_script.MARGIN)
		if indexed._cells != scalar._cells:
			push_error("Grid vertex mismatch in " + area)
			world.free()
			quit(1)
			return
		for id: int in indexed._graph.get_point_ids():
			if indexed._graph.get_point_connections(id) != scalar._graph.get_point_connections(id):
				push_error("Grid edge mismatch in %s at vertex %d" % [area, id])
				world.free()
				quit(1)
				return
		checked_cells += indexed._cells.size()
		var pairs := _check_routes(indexed, scalar, world)
		world.free()
		if pairs < 4:
			push_error("Expected at least four matching traversable paths in " + area)
			quit(1)
			return
		print("%s: %d identical points and %d identical paths" % [area, indexed._cells.size(), pairs])
		checked_routes += pairs
	print("PASS: %d points and %d paths match the scalar scan." % [checked_cells, checked_routes])
	quit()


func _build_scalar(routine: RefCounted, world: Node2D, step: int, margin: float) -> void:
	# Scalar scan used before indexing. It queries the world collision for each point.
	for y: int in range(ceili(margin / step), floori((world.bounds.y - margin) / step) + 1):
		for x: int in range(ceili(margin / step), floori((world.bounds.x - margin) / step) + 1):
			var cell := Vector2i(x, y)
			var point := Vector2(cell) * step
			if not routine._safe(point):
				continue
			var id: int = routine._graph.get_point_count()
			routine._cells[cell] = id
			routine._graph.add_point(id, point)
			for offset: Vector2i in [Vector2i.LEFT, Vector2i.UP]:
				if routine._cells.has(cell + offset):
					routine._graph.connect_points(id, routine._cells[cell + offset], true)
	routine._label_components()


func _check_routes(indexed: RefCounted, scalar: RefCounted, world: Node2D) -> int:
	var ids: PackedInt64Array = indexed._graph.get_point_ids()
	ids.sort()
	var checked := 0
	for part in range(1, 10):
		var start_id: int = ids[part * ids.size() / 12]
		var end_id: int = ids[(part + 2) * ids.size() / 12]
		var from: Vector2 = indexed._graph.get_point_position(start_id)
		var to: Vector2 = indexed._graph.get_point_position(end_id)
		var fast: PackedVector2Array = indexed.route(from, to)
		var reference: PackedVector2Array = scalar.route(from, to)
		if fast != reference:
			push_error("Grid path mismatch in %s from %s to %s." % [world.region, from, to])
			return -1
		if not fast.is_empty():
			checked += 1
	return checked

