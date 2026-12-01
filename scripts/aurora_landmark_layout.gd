extends RefCounted

const Grid := preload("res://scripts/world_grid.gd")

static func reserve(data: Dictionary, roster: Dictionary, return_cell: Vector2i) -> Dictionary:
	var occupied := {data.spawn: true, data.exit: true, return_cell: true}
	var nav := AStarGrid2D.new()
	nav.region = Rect2i(0, 0, int(data.width), int(data.height))
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	nav.update()
	for y in range(int(data.height)):
		for x in range(int(data.width)):
			var cell := Vector2i(x, y)
			if not has_floor(data, cell) or cell == return_cell or cell == data.exit:
				nav.set_point_solid(cell)
	# Use the original roster so mining and looting can never relocate a landmark.
	for entry: Dictionary in roster.values():
		var extent := Rect2i(entry.tile_origin, entry.tile_size)
		for y in range(extent.position.y, extent.end.y):
			for x in range(extent.position.x, extent.end.x):
				var cell := Vector2i(x, y)
				occupied[cell] = true
				if entry.group == "ores":
					nav.set_point_solid(cell)
	return {"occupied": occupied, "nav": nav}

static func trail_markers(path: Array[Vector2i], unavailable: Dictionary) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	for index in range(1, path.size() - 1):
		var step := path[index + 1] - path[index]
		var corner := path[index] - path[index - 1] != step
		if unavailable.has(path[index]) or (index % 3 != 1 and not corner):
			continue
		marks.append({"at": Grid.center(path[index]), "forward": Vector2(step)})
	return marks

static func has_floor(data: Dictionary, cell: Vector2i) -> bool:
	return cell.y >= 0 and cell.x >= 0 and cell.y < int(data.height) and cell.x < int(data.width) \
		and int(data.tiles[cell.y][cell.x]) == 1
