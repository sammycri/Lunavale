extends RefCounted
## Aurora materials follow the generated floor mask and leave its geometry intact.
const Grid := preload("res://scripts/world_grid.gd")
const LandmarkLayout := preload("res://scripts/aurora_landmark_layout.gd")
const SURFACES := {
	"slate": {
		"texture": "res://assets/art/e2_route/aurora_slate.png",
		"void": Color("142020"), "floor": Color("bec2b9"), "light": Color("f1deb2"),
		"face": Color("818e83"), "lip": Color("626b5e"), "lip_shadow": Color("414e45"),
		"edge": Color("363f39"), "south_trim": Color("455449"), "side_trim": Color("435147"),
	},
	"masonry": {
		"texture": "res://assets/art/e4_aurora/aurora_masonry.png",
		"void": Color("152027"), "floor": Color("c2c7bf"), "light": Color("d6dcc0"),
		"face": Color("827f75"), "lip": Color("71695a"), "lip_shadow": Color("4b4a43"),
		"edge": Color("424741"), "south_trim": Color("585b50"), "side_trim": Color("50574e"),
	},
	"bedrock": {
		"texture": "res://assets/art/e4_aurora/aurora_bedrock.png",
		"void": Color("0f1c26"), "floor": Color("c5d2cf"), "light": Color("ebe2c4"),
		"face": Color("8e9ca1"), "lip": Color("53676a"), "lip_shadow": Color("344951"),
		"edge": Color("374a55"), "south_trim": Color("476069"), "side_trim": Color("405960"),
	},
}
const SIZE := Grid.SIZE
const PATCH := 8
const SEARCH_ORDER := [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]
const ARRIVAL_RELIEF_RADIUS := 176.0
const ARRIVAL_LIGHT_SIZE := Vector2(168, 136)
static var _arrival_light: GradientTexture2D

static func north_return_cell(data: Dictionary, roster: Dictionary) -> Vector2i:
	var blocked := {}
	var reserved := {data.spawn:true,data.exit:true}
	for entry: Dictionary in roster.values():
		var footprint := Rect2i(entry.tile_origin,entry.tile_size)
		for y in range(footprint.position.y,footprint.end.y):
			for x in range(footprint.position.x,footprint.end.x):
				var tile := Vector2i(x,y)
				reserved[tile] = true
				if entry.group == "ores":
					blocked[tile] = true
	# Use the original roster so removing entities cannot relocate the stairs.
	var cells: Array = data.tiles
	var size := Vector2i(data.width,data.height)
	var spawn: Vector2i = data.spawn
	var pending: Array[Vector2i] = [spawn]
	var visited := {spawn:0}
	var parents := {}
	var index := 0
	while index < pending.size():
		var tile := pending[index]
		index += 1
		var distance: int = visited[tile]
		for direction: Vector2i in SEARCH_ORDER:
			var neighbor := tile + direction
			if not visited.has(neighbor) and not blocked.has(neighbor) and _floor(cells,size,neighbor):
				visited[neighbor] = distance + 1
				parents[neighbor] = tile
				pending.append(neighbor)
	# Leave at least one route from the arrival to the down stairs clear of
	# the return prompt, even when two generated rooms overlap.
	var descent_route := {}
	var cursor: Vector2i = data.exit
	while parents.has(cursor):
		descent_route[cursor] = true
		cursor = parents[cursor]
	var best := Grid.INVALID_CELL
	var best_score := 1000000
	for tile in pending:
		var front := tile + Vector2i.DOWN
		if not descent_route.has(tile) and not reserved.has(tile) and not reserved.has(front) and _floor(cells,size,front) and not _floor(cells,size,tile+Vector2i.UP):
			var score := int(visited[tile]) * 4 + absi(tile.x-spawn.x) + (8 if tile.y >= spawn.y else 0)
			if score < best_score and _south_approach(data, roster, parents, tile, front):
				best_score = score
				best = tile
	return best

static func _south_approach(data: Dictionary, roster: Dictionary, parents: Dictionary,
		tile: Vector2i, front: Vector2i) -> bool:
	# The first visit may reach the front through the stair itself or through the
	# descent trigger. In that case explicitly seek an alternate approach.
	var cursor := front
	while parents.has(cursor) and cursor != tile and cursor != data.exit:
		cursor = parents[cursor]
	if cursor == data.spawn:
		return true
	var navigation: AStarGrid2D = LandmarkLayout.reserve(data, roster, tile).nav
	return not navigation.get_id_path(data.spawn, front).is_empty()

static func surface_for(floor: int) -> String:
	if floor <= 4:
		return "slate"
	if floor <= 8:
		return "masonry"
	return "bedrock"

static func install(world: Node2D) -> bool:
	var surface := surface_for(world.floor_index)
	var material: Dictionary = SURFACES[surface]
	var texture := load(str(material.texture)) as Texture2D
	var cells: Array = world.data.get("tiles",[])
	if texture == null or texture.get_size() != Vector2(256,256) or cells.is_empty():
		return false
	var entrances: Array[Vector2] = []
	var arrival := Vector2.INF
	for marker: Dictionary in world.interactions:
		if marker.id in ["ascend", "descend", "core"]:
			entrances.append(marker.pos)
		if world.floor_index == 1 and marker.get("north_return", false):
			arrival = marker.pos
	var shape := Vector2i(int(world.data.width),int(world.data.height))
	var lamp_at := _arrival_lamp_at(cells, shape, arrival) if arrival.is_finite() else Vector2.INF
	var draw := func(owner: CanvasItem) -> void:
		_draw_floor(owner, texture, cells, shape, entrances, surface, material, arrival, lamp_at)
	return world.set_visual_terrain(draw, func(_point: Vector2) -> bool: return false)

static func _floor(cells: Array, size: Vector2i, at: Vector2i) -> bool:
	return at.x >= 0 and at.y >= 0 and at.x < size.x and at.y < size.y and int(cells[at.y][at.x]) == 1

static func _draw_floor(owner: CanvasItem, texture: Texture2D, cells: Array, size: Vector2i,
		entrances: Array[Vector2], surface: String, material: Dictionary, arrival: Vector2, lamp_at: Vector2) -> void:
	var margin := owner.get_viewport_rect().size.ceil()
	owner.draw_rect(Rect2(-margin, Vector2(size * SIZE) + margin * 2.0), material.void)
	var lamp_bounds := Rect2(lamp_at + Vector2(0, 8) - ARRIVAL_LIGHT_SIZE * 0.5, ARRIVAL_LIGHT_SIZE) if lamp_at.is_finite() else Rect2()
	# World retains its draw commands when the camera moves. Submit the complete
	# floor once so camera travel cannot expose cells omitted at room entry.
	for y: int in size.y:
		for x: int in size.x:
			var tile := Vector2i(x,y)
			var box := Grid.rect(tile)
			var sample := Rect2(Vector2(x % PATCH,y % PATCH)*SIZE,Vector2(SIZE,SIZE))
			var relief := clampf(1.0 - box.get_center().distance_to(arrival) / ARRIVAL_RELIEF_RADIUS, 0.0, 1.0) if arrival.is_finite() else 0.0
			var receives_light := false
			if _floor(cells,size,tile):
				receives_light = true
				var light := 0.0
				for entrance: Vector2 in entrances:
					light = maxf(light,1.0 - box.get_center().distance_to(entrance) / 154.0)
				var tint := Color(material.floor).lerp(material.light, light * 0.72)
				# A muted slate bed keeps the silhouettes of ore and actors distinct.
				tint = tint.lerp(Color("838e87"), relief * 0.42)
				owner.draw_texture_rect_region(texture,box,sample,tint)
				if not _floor(cells,size,tile+Vector2i.UP):
					owner.draw_rect(Rect2(box.position,Vector2(SIZE,4)),Color(0.058,0.082,0.080,0.46))
					owner.draw_rect(Rect2(box.position+Vector2(0,4),Vector2(SIZE,3)),Color(0.058,0.082,0.080,0.19))
			elif _floor(cells,size,tile+Vector2i.DOWN):
				receives_light = true
				owner.draw_texture_rect_region(texture,box,sample,material.face)
				owner.draw_rect(Rect2(box.position+Vector2(0,3),Vector2(SIZE,3)),material.lip)
				owner.draw_rect(Rect2(box.position+Vector2(0,6),Vector2(SIZE,2)),material.lip_shadow)
				if surface == "masonry":
					_draw_masonry_courses(owner, box.position, tile)
				elif surface == "bedrock":
					_draw_embedded_channels(owner, box.position, tile)
				elif relief > 0.0:
					_draw_arrival_ledge(owner, box.position, tile, relief)
				owner.draw_rect(Rect2(box.position+Vector2(0,24),Vector2(SIZE,8)),Color(0.025,0.045,0.042,0.48))
			else:
				var west := _floor(cells,size,tile+Vector2i.LEFT)
				var east := _floor(cells,size,tile+Vector2i.RIGHT)
				var north := _floor(cells,size,tile+Vector2i.UP)
				if west or east or north:
					receives_light = true
					owner.draw_texture_rect_region(texture,box,sample,material.edge)
				if north:
					owner.draw_rect(Rect2(box.position,Vector2(SIZE,3)),material.south_trim)
				if west:
					owner.draw_rect(Rect2(box.position,Vector2(4,SIZE)),material.side_trim)
				if east:
					owner.draw_rect(Rect2(box.position+Vector2(28,0),Vector2(4,SIZE)),material.side_trim)
				if relief > 0.0 and (west or east):
					_draw_arrival_sidewall(owner, box.position, tile, west, relief)
			if receives_light and lamp_bounds.intersects(box):
				var area := lamp_bounds.intersection(box)
				owner.draw_texture_rect_region(_arrival_glow(), area,
					Rect2(area.position - lamp_bounds.position, area.size))
	if lamp_at.is_finite():
		_draw_arrival_threshold(owner, arrival)
		_draw_arrival_lamp(owner, lamp_at)

static func _arrival_lamp_at(cells: Array, size: Vector2i, stair: Vector2) -> Vector2:
	var tile := Grid.cell_at(stair)
	for side: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT]:
		var wall := tile + side
		if Rect2i(Vector2i.ZERO, size).has_point(wall) and not _floor(cells, size, wall):
			return Grid.center(wall) - Vector2(7 * side.x, 5)
	for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
		var wall := tile + Vector2i.UP + side
		if Rect2i(Vector2i.ZERO, size).has_point(wall) and not _floor(cells, size, wall):
			return Grid.center(wall) + Vector2(0, 8)
	return stair - Vector2(0, 42)

static func _arrival_glow() -> GradientTexture2D:
	if _arrival_light == null:
		var lamp_gradient := Gradient.new()
		lamp_gradient.offsets = PackedFloat32Array([0.0, 0.22, 0.62, 1.0])
		lamp_gradient.colors = PackedColorArray([
			Color(1.0, 0.80, 0.49, 0.46), Color(0.96, 0.68, 0.37, 0.27),
			Color(0.88, 0.53, 0.27, 0.10), Color(0.86, 0.48, 0.23, 0.0),
		])
		_arrival_light = GradientTexture2D.new()
		_arrival_light.gradient = lamp_gradient
		_arrival_light.fill = GradientTexture2D.FILL_RADIAL
		_arrival_light.fill_from = Vector2(0.5, 0.5)
		_arrival_light.fill_to = Vector2(1.0, 0.5)
		_arrival_light.width = int(ARRIVAL_LIGHT_SIZE.x)
		_arrival_light.height = int(ARRIVAL_LIGHT_SIZE.y)
	return _arrival_light

static func _draw_arrival_ledge(owner: CanvasItem, origin: Vector2, tile: Vector2i, relief: float) -> void:
	var joint := 9 + posmod(tile.x * 13 + tile.y * 7, 14)
	var shelf := 6 + posmod(tile.x * 5 + tile.y * 3, 4)
	var band := PackedVector2Array([
		origin + Vector2(0, 7), origin + Vector2(joint - 4, shelf),
		origin + Vector2(joint, shelf + 4), origin + Vector2(32, 10),
		origin + Vector2(32, 15), origin + Vector2(joint + 2, shelf + 9),
		origin + Vector2(joint - 5, shelf + 4), origin + Vector2(0, 12),
	])
	owner.draw_colored_polygon(band, Color(0.45, 0.50, 0.45, relief * 0.58))
	owner.draw_polyline(band.slice(0, 4), Color(0.61, 0.61, 0.51, relief * 0.72), 1.0)
	var crack := PackedVector2Array([
		origin + Vector2(joint - 4, shelf), origin + Vector2(joint - 4, shelf + 6),
		origin + Vector2(joint + 2, 17), origin + Vector2(joint, 24),
		origin + Vector2(joint + 2, 31),
	])
	owner.draw_polyline(crack, Color(0.10, 0.14, 0.16, relief * 0.86), 2.0)
	var underside := PackedVector2Array([
		origin + Vector2(0, 25), origin + Vector2(joint - 2, 25),
		origin + Vector2(joint + 5, 23), origin + Vector2(32, 26),
		origin + Vector2(32, 32), origin + Vector2(0, 32),
	])
	owner.draw_colored_polygon(underside, Color(0.08, 0.12, 0.13, relief * 0.72))

static func _draw_arrival_sidewall(owner: CanvasItem, origin: Vector2, tile: Vector2i, west: bool, relief: float) -> void:
	# The wall taper stays inside the solid tile. Scattered chamfers show thickness.
	var x := origin.x if west else origin.x + SIZE - 1
	var sign_x := 1 if west else -1
	var a := 9 + posmod(tile.x * 7 + tile.y * 11, 8)
	var b := 18 + posmod(tile.x * 11 + tile.y * 7, 8)
	var face := PackedVector2Array([
		Vector2(x, origin.y), Vector2(x + 21 * sign_x, origin.y),
		Vector2(x + 26 * sign_x, origin.y + a), Vector2(x + 19 * sign_x, origin.y + b),
		Vector2(x + 21 * sign_x, origin.y + SIZE), Vector2(x, origin.y + SIZE),
	])
	owner.draw_colored_polygon(face, Color(0.20, 0.26, 0.285, relief * 0.72))
	owner.draw_polyline(face.slice(1, 5), Color(0.12, 0.20, 0.22, relief * 0.78), 2.0)
	var bevel := PackedVector2Array([
		face[0], Vector2(x + 6 * sign_x, origin.y),
		Vector2(x + 11 * sign_x, origin.y + a), Vector2(x + 6 * sign_x, origin.y + b),
		Vector2(x + 6 * sign_x, origin.y + SIZE), face[5],
	])
	owner.draw_colored_polygon(bevel, Color(0.42, 0.47, 0.43, relief * 0.60))
	owner.draw_polyline(PackedVector2Array([bevel[2], face[2], face[3]]),
		Color(0.38, 0.42, 0.37, relief * 0.43), 1.0)
	owner.draw_rect(Rect2(Vector2(x, origin.y + a), Vector2(1, b - a)), Color(0.53, 0.55, 0.48, relief * 0.60))

static func _draw_arrival_threshold(owner: CanvasItem, at: Vector2) -> void:
	# Coping and sill join the existing stair artwork to the terrace and rock.
	var lintel := PackedVector2Array([
		at + Vector2(-17, -31), at + Vector2(-15, -38), at + Vector2(-7, -42),
		at + Vector2(6, -42), at + Vector2(15, -38), at + Vector2(17, -31),
	])
	owner.draw_colored_polygon(lintel, Color("505e57"))
	owner.draw_polyline(lintel.slice(1, 5), Color("798275"), 1.0)
	owner.draw_rect(Rect2(at + Vector2(-16, 15), Vector2(32, 6)), Color("313b36"))
	owner.draw_rect(Rect2(at + Vector2(-13, 16), Vector2(26, 3)), Color("818275"))
	owner.draw_rect(Rect2(at + Vector2(-11, 19), Vector2(22, 1)), Color("4e594e"))

static func _draw_arrival_lamp(owner: CanvasItem, at: Vector2) -> void:
	var cap := Color("a87549")
	var outline := Color("211d1b")
	owner.draw_rect(Rect2(at + Vector2(-8, -12), Vector2(17, 24)), Color(0.10, 0.10, 0.11, 0.68))
	owner.draw_rect(Rect2(at + Vector2(-4, -12), Vector2(8, 5)), outline)
	owner.draw_rect(Rect2(at + Vector2(-6, -7), Vector2(12, 15)), outline)
	owner.draw_rect(Rect2(at + Vector2(-5, -8), Vector2(10, 3)), cap)
	owner.draw_rect(Rect2(at + Vector2(-4, -5), Vector2(8, 10)), Color("e4a058"))
	owner.draw_rect(Rect2(at + Vector2(-3, -5), Vector2(5, 8)), Color("ffe6ad"))
	owner.draw_rect(Rect2(at + Vector2(0, -5), Vector2(1, 10)), cap)
	owner.draw_rect(Rect2(at + Vector2(-5, 5), Vector2(10, 3)), cap.darkened(0.22))
	owner.draw_rect(Rect2(at + Vector2(-2, 8), Vector2(4, 2)), outline)

static func _draw_masonry_courses(owner: CanvasItem, origin: Vector2, tile: Vector2i) -> void:
	var mortar := Color(0.12, 0.12, 0.10, 0.72)
	var edge := Color(0.52, 0.49, 0.40, 0.34)
	for course: int in range(3):
		var row := 7 + course * 8
		var joint := 4 + posmod(tile.x * 13 + tile.y * 5 + course * 11, 24)
		owner.draw_rect(Rect2(origin + Vector2(0, row), Vector2(SIZE, 1)), edge)
		owner.draw_rect(Rect2(origin + Vector2(0, row + 1), Vector2(SIZE, 1)), mortar)
		owner.draw_rect(Rect2(origin + Vector2(joint, row + 2), Vector2(1, 6)), mortar)
		owner.draw_rect(Rect2(origin + Vector2(joint + 1, row + 2), Vector2(1, 5)), edge)
	if posmod(tile.x + tile.y * 3, 5) == 1:
		var base := origin + Vector2(10, 2)
		owner.draw_rect(Rect2(base + Vector2(3, 2), Vector2(12, 28)), Color(0.08, 0.09, 0.08, 0.48))
		owner.draw_rect(Rect2(base, Vector2(12, 27)), Color("605e4f"))
		owner.draw_rect(Rect2(base + Vector2(2, 0), Vector2(8, 2)), Color("837b62"))
		owner.draw_rect(Rect2(base + Vector2(2, 4), Vector2(6, 17)), Color("716956"))
		owner.draw_rect(Rect2(base + Vector2(-1, 24), Vector2(13, 3)), Color("575344"))

static func _draw_embedded_channels(owner: CanvasItem, origin: Vector2, tile: Vector2i) -> void:
	owner.draw_rect(Rect2(origin + Vector2(0, 13), Vector2(SIZE, 8)), Color("24343b"))
	owner.draw_rect(Rect2(origin + Vector2(0, 14), Vector2(SIZE, 1)), Color("607872"))
	owner.draw_rect(Rect2(origin + Vector2(0, 18), Vector2(SIZE, 1)), Color("416465"))
	if posmod(tile.x + tile.y * 2, 4) == 0:
		owner.draw_rect(Rect2(origin + Vector2(11, 11), Vector2(9, 13)), Color("425357"))
		owner.draw_rect(Rect2(origin + Vector2(13, 13), Vector2(5, 10)), Color("273c42"))
		var cable := PackedVector2Array([
			origin + Vector2(15, 19), origin + Vector2(16, 24),
			origin + Vector2(23, 27), origin + Vector2(25, 31),
		])
		owner.draw_polyline(cable, Color("5c8981"), 2.0)
		owner.draw_rect(Rect2(origin + Vector2(14, 14), Vector2(3, 3)), Color("85aea0"))

static func draw_north_return(owner: CanvasItem, position: Vector2) -> void:
	var sill := position.round()
	owner.draw_rect(Rect2(sill-Vector2(16,35),Vector2(32,52)),Color("424e45"))
	owner.draw_rect(Rect2(sill-Vector2(11,30),Vector2(22,45)),Color("192624"))
	for step in 6:
		var width := 17.0 + step
		var at := sill + Vector2(-floorf(width/2),-23 + step * 6)
		var stone := Color("827b59").lerp(Color("bcb186"),float(step)/5)
		owner.draw_rect(Rect2(at,Vector2(width,6)),stone.darkened(0.24))
		owner.draw_rect(Rect2(at,Vector2(width,3)),stone)
	for side: float in [-16.0,11.0]:
		for block in 5:
			var edge := sill + Vector2(side,-27 + block * 9)
			owner.draw_rect(Rect2(edge,Vector2(5,8)),Color("657267"))
			owner.draw_rect(Rect2(edge,Vector2(5,1)),Color("839085"))
	_draw_direction_plate(owner,sill-Vector2(0,30),true)

static func draw_stair(owner: CanvasItem, position: Vector2, ascend: bool) -> void:
	var base := position.round() - Vector2(15,15)
	owner.draw_rect(Rect2(base + Vector2(-2,3),Vector2(34,30)),Color(0.03,0.06,0.05,0.48))
	owner.draw_rect(Rect2(base,Vector2(30,30)),Color("303932"))
	owner.draw_rect(Rect2(base + Vector2(4,3),Vector2(22,24)),Color("182321"))
	var step_light := Color("b3a779") if ascend else Color("919889")
	for step: int in 4:
		var progress := float(step) / 3.0
		var front := progress if ascend else 1.0 - progress
		var y := 3.0 + step * 5.0
		var inset := roundf(5.0 - front * 2.0)
		var face := step_light.darkened(0.32 - front * 0.23)
		owner.draw_rect(Rect2(base + Vector2(inset,y),Vector2(30 - inset * 2,4)),face)
		owner.draw_line(base + Vector2(inset + 1,y),base + Vector2(29 - inset,y),face.lightened(0.15))
	for x: float in [-2.0,28.0]:
		for step: int in 3:
			var edge := base + Vector2(x,2 + 8 * step)
			owner.draw_rect(Rect2(edge,Vector2(4,7)),Color("4d594c"))
			owner.draw_rect(Rect2(edge,Vector2(4,1)),Color("778478"))
	_draw_direction_plate(owner,base + Vector2(15,26),ascend)

static func _draw_direction_plate(owner: CanvasItem, at: Vector2, ascend: bool) -> void:
	var metal := Color("d8ba7b") if ascend else Color("aabcb8")
	var direction := -1.0 if ascend else 1.0
	owner.draw_rect(Rect2(at - Vector2(10,4),Vector2(20,9)),Color("25332e"))
	owner.draw_rect(Rect2(at - Vector2(10,4),Vector2(20,1)),Color("636d5c"))
	owner.draw_line(at + Vector2(-3,direction * -1),at + Vector2(0,direction * 2),metal,1.0)
	owner.draw_line(at + Vector2(0,direction * 2),at + Vector2(3,direction * -1),metal,1.0)
	owner.draw_line(at + Vector2(0,direction * 2),at + Vector2(0,direction * -3),metal,1.0)
