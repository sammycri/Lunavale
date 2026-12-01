extends RefCounted
## Authored room masks are projected into the live map. The instance's original
## terrain, roster, earned loot and entity IDs remain the authority on disk.
const Grid := preload("res://scripts/world_grid.gd")
const Layout := preload("res://scripts/aurora_landmark_layout.gd")
const DIRECTIONS := [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]
const PROFILES := {
	4: {"rows": [7, 7, 7, 7, 7], "name": "Câmara das Vigas"},
	8: {"rows": [3, 5, 7, 7, 7, 5, 3], "name": "Átrio da Câmara Azul"},
	12: {"rows": [5, 7, 9, 9, 9, 7, 5], "name": "Anel da Raiz"},
}
const COMPACT := [5, 5, 5, 5, 5]

static func place(data: Dictionary, roster: Dictionary, floor: int, return_cell: Vector2i,
		story_protection: Array[Rect2i]) -> Dictionary:
	var profile: Dictionary = PROFILES.get(floor, {})
	if profile.is_empty() or return_cell == Grid.INVALID_CELL:
		return {}
	var geometry := Layout.reserve(data, roster, return_cell)
	var guardian_id := ""
	var guardian_cell := Grid.INVALID_CELL
	for id: String in roster:
		var enemy: Dictionary = roster[id]
		if enemy.kind == "guardian":
			guardian_id = id
			guardian_cell = enemy.tile_origin
			break
	if guardian_id.is_empty():
		return {}
	var occupied: Dictionary = geometry.occupied
	occupied.erase(guardian_cell)
	for point: Vector2i in [data.spawn, data.exit, return_cell]:
		_reserve(occupied, Rect2i(point - Vector2i.ONE, Vector2i(3, 3)))
	for protection: Rect2i in story_protection:
		_reserve(occupied, protection)
	var nav: AStarGrid2D = geometry.nav
	var reachable := _reachable(nav, data.spawn)
	var reservations := _row_prefix(nav.region.size, occupied)
	var accesses := _row_prefix(nav.region.size, reachable)
	var plan := _fit(profile.rows, nav.region.size, reservations, accesses, guardian_cell)
	if plan.is_empty():
		plan = _fit(COMPACT, nav.region.size, reservations, accesses, guardian_cell)
	if plan.is_empty():
		return {}
	var entry := _entry(plan.cells, reachable)
	if entry == Grid.INVALID_CELL:
		return {}
	plan["floor"] = floor
	plan["name"] = profile.name
	plan["guardian_id"] = guardian_id
	plan["spawn"] = Grid.center(plan.center)
	plan["entrance"] = entry
	plan["trail"] = Layout.trail_markers(nav.get_id_path(data.spawn, entry), occupied)
	return plan

static func _reserve(occupied: Dictionary, rect: Rect2i) -> void:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			occupied[Vector2i(x, y)] = true

static func _reachable(nav: AStarGrid2D, start: Vector2i) -> Dictionary:
	var distances := {start: 0}
	var queue: Array[Vector2i] = [start]
	var index := 0
	while index < queue.size():
		var at := queue[index]
		index += 1
		for direction: Vector2i in DIRECTIONS:
			var next := at + direction
			if distances.has(next) or not nav.is_in_boundsv(next) or nav.is_point_solid(next):
				continue
			distances[next] = int(distances[at]) + 1
			queue.append(next)
	return distances

static func _row_prefix(size: Vector2i, values: Dictionary) -> PackedInt32Array:
	var prefix := PackedInt32Array()
	var stride := size.x + 1
	prefix.resize(stride * size.y)
	for y in size.y:
		var row := y * stride
		for x in size.x:
			prefix[row + x + 1] = prefix[row + x] + int(values.has(Vector2i(x, y)))
	return prefix

static func _fit(rows: Array, size: Vector2i, occupied: PackedInt32Array, reachable: PackedInt32Array,
		near: Vector2i) -> Dictionary:
	var center := Grid.INVALID_CELL
	var best := -INF
	var half_height := rows.size() >> 1
	var width: int = rows.max()
	var half_width := width >> 1
	for y in range(half_height + 1, size.y - half_height - 1):
		for x in range(half_width + 1, size.x - half_width - 1):
			var access := _fit_score(rows, Vector2i(x, y), size.x + 1, occupied, reachable)
			if access <= 0:
				continue
			var distance := Vector2i(x, y).distance_to(near)
			var score := float(access) * 3.0 - distance
			if score > best:
				center = Vector2i(x, y)
				best = score
	if center == Grid.INVALID_CELL:
		return {}
	var area := {}
	for row in rows.size():
		var half: int = int(rows[row]) >> 1
		var y := center.y - half_height + row
		for x in range(center.x - half, center.x + half + 1):
			area[Vector2i(x, y)] = true
	return {"cells": area, "center": center, "rows": rows, "outline": _outline(center, rows)}

static func _outline(center: Vector2i, rows: Array) -> PackedVector2Array:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for row in rows.size():
		var half: int = int(rows[row]) >> 1
		var y := (center.y - (rows.size() >> 1) + row) * Grid.SIZE
		var lo := (center.x - half) * Grid.SIZE
		var hi := (center.x + half + 1) * Grid.SIZE
		left.append(Vector2(lo, y))
		left.append(Vector2(lo, y + Grid.SIZE))
		right.append(Vector2(hi, y))
		right.append(Vector2(hi, y + Grid.SIZE))
	right.reverse()
	left.append_array(right)
	return left

static func _fit_score(rows: Array, center: Vector2i, stride: int, occupied: PackedInt32Array, reachable: PackedInt32Array) -> int:
	var access := 0
	for row in rows.size():
		var half: int = int(rows[row]) >> 1
		var offset := (center.y - (rows.size() >> 1) + row) * stride
		var lo := offset + center.x - half
		var hi := offset + center.x + half + 1
		if occupied[hi] != occupied[lo]:
			return 0
		access += reachable[hi] - reachable[lo]
	return access

static func _entry(cells: Dictionary, reachable: Dictionary) -> Vector2i:
	var result := Grid.INVALID_CELL
	var best := 1000000
	for at: Vector2i in cells:
		for step: Vector2i in DIRECTIONS:
			var neighbor := at + step
			if cells.has(neighbor) or not reachable.has(neighbor):
				continue
			if int(reachable[neighbor]) < best:
				best = int(reachable[neighbor])
				result = neighbor
	return result

static func project_terrain(data: Dictionary, arena: Dictionary) -> Dictionary:
	var projected := data.duplicate()
	var cells: Array = data.tiles.duplicate(true)
	for at: Vector2i in arena.cells:
		cells[at.y][at.x] = 1
	projected["tiles"] = cells
	return projected

static func contains(arena: Dictionary, feet: Vector2, margin: Vector2 = Vector2.ZERO) -> bool:
	if arena.is_empty() or not feet.is_finite():
		return false
	for corner: Vector2 in [margin, -margin, Vector2(-margin.x, margin.y), Vector2(margin.x, -margin.y)]:
		if not arena.cells.has(Grid.cell_at(feet + corner)):
			return false
	return true

static func protected_story(chamber: Dictionary, core: Dictionary) -> Array[Rect2i]:
	var result: Array[Rect2i] = []
	if not chamber.is_empty():
		result.append(_patch(chamber.dock, Vector2(30, 67)))
		result.append(_patch(chamber.control, Vector2(12, 24)))
		result.append(Rect2i(Grid.cell_at(chamber.inspection), Vector2i.ONE))
		result.append(Rect2i(Grid.cell_at(chamber.lever), Vector2i.ONE))
	if not core.is_empty():
		result.append(_patch(core.root, Vector2(float(core.width) * 0.5, 67)))
		result.append(Rect2i(Grid.cell_at(core.approach), Vector2i.ONE))
		for station: Dictionary in core.stations:
			result.append(Rect2i(Grid.cell_at(station.pos), Vector2i.ONE))
	return result

static func _patch(foot: Vector2, extent: Vector2) -> Rect2i:
	var top := Grid.cell_at(foot - extent)
	var bottom := Grid.cell_at(foot + Vector2(extent.x, 7))
	return Rect2i(top, bottom - top + Vector2i.ONE)

static func draw_room(canvas: CanvasItem, arena: Dictionary) -> void:
	var edge: Color
	var wash: Color
	match int(arena.floor):
		4:
			edge = Color("8d7853")
			wash = Color(0.49, 0.34, 0.18, 0.16)
		8:
			edge = Color("829491")
			wash = Color(0.52, 0.56, 0.51, 0.16)
		_:
			edge = Color("548a83")
			wash = Color(0.13, 0.36, 0.38, 0.22)
	for cell: Vector2i in arena.cells:
		var tile := Grid.rect(cell)
		canvas.draw_rect(tile, wash)
		for face: Vector2i in DIRECTIONS:
			if arena.cells.has(cell + face):
				continue
			var outward := Vector2(face)
			var cross := outward.orthogonal()
			var position := tile.get_center() + outward * 13.0
			canvas.draw_line(position - cross * 16.0, position + cross * 16.0, edge.darkened(0.38), 4.0)
			canvas.draw_line(position - cross * 14.0, position + cross * 14.0, edge, 1.0)
			if int(arena.floor) == 4 and face.y != 0:
				canvas.draw_rect(Rect2(position - Vector2(13, 5), Vector2(26, 9)), Color("66513c"))
				canvas.draw_line(position + Vector2(-12, -5), position + Vector2(12, -5), Color("9a7c51"), 1.0)
				for pin: float in [-9.0, 9.0]:
					canvas.draw_rect(Rect2(position + Vector2(pin, -1), Vector2(2, 2)), Color("bfac82"))
	var center: Vector2 = arena.spawn
	if int(arena.floor) == 4:
		for rail: float in [-24.0, 24.0]:
			canvas.draw_line(center + Vector2(-36, rail), center + Vector2(36, rail), Color("584b39"), 3.0)
			canvas.draw_line(center + Vector2(-34, rail - 1), center + Vector2(34, rail - 1), edge, 1.0)
	elif int(arena.floor) == 8:
		var crest := PackedVector2Array([center - Vector2(0, 43), center + Vector2(63, 0),
			center + Vector2(0, 43), center - Vector2(63, 0), center - Vector2(0, 43)])
		canvas.draw_polyline(crest, edge.darkened(0.25), 4.0)
		canvas.draw_polyline(crest, edge, 1.0)
	else:
		canvas.draw_arc(center, 50.0, 0.0, TAU, 48, edge.darkened(0.24), 4.0)
		canvas.draw_arc(center, 50.0, 0.0, TAU, 48, edge, 1.0)
		for corner: Vector2 in [Vector2(-41, -41), Vector2(41, -41), Vector2(41, 41), Vector2(-41, 41)]:
			canvas.draw_rect(Rect2(center + corner - Vector2(3, 3), Vector2(7, 7)), Color("78aba0"))
	for mark: Dictionary in arena.trail:
		var at: Vector2 = mark.at
		var cross: Vector2 = Vector2(mark.forward).orthogonal()
		canvas.draw_rect(Rect2((at + cross * 8.0).round() - Vector2(2, 2), Vector2(5, 4)), edge)

static func draw_windup(canvas: CanvasItem, arena: Dictionary, at: Vector2, radius: float) -> void:
	var disc := PackedVector2Array()
	for segment: int in range(64):
		disc.append(at + Vector2.from_angle(TAU * float(segment) / 64.0) * radius)
	for patch: PackedVector2Array in Geometry2D.intersect_polygons(arena.outline, disc):
		canvas.draw_colored_polygon(patch, Color(0.9, 0.32, 0.25, 0.15))
		patch.append(patch[0])
		canvas.draw_polyline(patch, Color("ef9679"), 2.0)
