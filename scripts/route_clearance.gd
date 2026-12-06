extends RefCounted
## Broad phase for a *single synchronous route request* in resident geometry.
## Classify only provably free/solid cells. Everything else, including water
## and fractional silhouette edges, goes through the ordinary world query.
## No renderer resource or retained cache. Gates, removals and new scenery
## are read again for each route. The world keeps its standard movement rule.

const Grid := preload("res://scripts/world_grid.gd")
const ResourceGeometry := preload("res://scripts/resource_geometry.gd")
const CELL_SHIFT := 1
const CELL_SIZE := 1 << CELL_SHIFT
const DETOUR_PAD := 144.0
const WORLD_LIMIT := 4096.0
const MAX_CELLS := 600000
const EDGE_BAND := 40.0
# More than the float32 rounding uncertainty at WORLD_LIMIT. Border tests
# and resource rectangles touching feet must stay in the exact path.
const ROUNDING_PAD := Vector2(0.002, 0.002)
const FREE := 0
const SOLID := 255
const UNKNOWN := 127
const UNCERTAIN_COLOR := Color(0.5, 0.5, 0.5)

var _world: Node2D
var _cells: PackedByteArray
var _offset: Vector2i
var _size: Vector2i


func classify(point: Vector2) -> int:
	var x := (int(point.x) >> CELL_SHIFT) - _offset.x
	var y := (int(point.y) >> CELL_SHIFT) - _offset.y
	if x < 0 or y < 0 or x >= _size.x or y >= _size.y:
		return UNKNOWN
	return _cells[y * _size.x + x]


func walkable(point: Vector2) -> bool:
	match classify(point):
		FREE: return true
		SOLID: return false
	return _world.walkable(point)


func capture(world: Node2D, game: Node, start: Vector2, end: Vector2) -> bool:
	if world.region == "mine" or world.visual_terrain_water.is_valid():
		return false
	var bounds: Vector2 = world.bounds
	if maxf(bounds.x, bounds.y) > WORLD_LIMIT or not _standard_exits(world, bounds):
		return false
	var area := Rect2(Vector2.ZERO, bounds)
	if not area.has_point(start) or not area.has_point(end):
		return false
	# Limit allocation to the potential route plus a little detour space.
	# Searches leaving this rectangle retain exact movement and sight tests.
	var work := Rect2(start, Vector2.ZERO).expand(end).grow(DETOUR_PAD).intersection(area)
	_offset = Vector2i((work.position / CELL_SIZE).floor())
	_size = Vector2i((work.end / CELL_SIZE).ceil()) - _offset
	if _size.x < 1 or _size.y < 1 or _size.x * _size.y > MAX_CELLS:
		return false
	_world = world
	var field := Image.create_empty(_size.x, _size.y, false, Image.FORMAT_L8)
	if not world.interior_data.is_empty():
		_room_floor(field)
	_terrain_edges(field, bounds)
	var blocks := _obstructions(game)
	for box: Rect2 in blocks:
		field.fill_rect(_touched_cells(box), UNCERTAIN_COLOR)
	for box: Rect2 in blocks:
		field.fill_rect(_inside_cells(box), Color.WHITE)
	_cells = field.get_data()
	return true


func _touched_cells(box: Rect2) -> Rect2i:
	var first := Vector2i(((box.position - ROUNDING_PAD) / CELL_SIZE).floor())
	var last := Vector2i(((box.end + ROUNDING_PAD) / CELL_SIZE).ceil())
	return Rect2i(first - _offset, last - first)


func _inside_cells(box: Rect2) -> Rect2i:
	var first := Vector2i(((box.position + ROUNDING_PAD) / CELL_SIZE).ceil())
	var last := Vector2i(((box.end - ROUNDING_PAD) / CELL_SIZE).floor())
	return Rect2i(first - _offset, (last - first).max(Vector2i.ZERO))


func _room_floor(field: Image) -> void:
	# Support requires each foot corner to fall inside some room. An
	# inset room is sufficient. Joints and corners use the full predicate.
	field.fill(Color.WHITE)
	for room: Rect2 in _world.interior_data.rooms:
		field.fill_rect(_touched_cells(_world.expanded_body_obstacle(room)), UNCERTAIN_COLOR)
	var half: Vector2 = _world.BODY_HALF
	for room: Rect2 in _world.interior_data.rooms:
		var inner := room.grow_individual(-half.x, -half.y, -half.x, -half.y)
		if inner.has_area():
			field.fill_rect(_inside_cells(inner), Color.BLACK)


func _standard_exits(world: Node2D, bounds: Vector2) -> bool:
	for exit: Dictionary in world.exits:
		var p: Vector2 = exit.contact
		match Vector2(exit.outward):
			Vector2.LEFT:
				if p.x > EDGE_BAND: return false
			Vector2.RIGHT:
				if p.x < bounds.x - EDGE_BAND: return false
			Vector2.UP:
				if p.y > EDGE_BAND: return false
			Vector2.DOWN:
				if p.y < bounds.y - EDGE_BAND: return false
			_: return false
	return true


func _terrain_edges(field: Image, bounds: Vector2) -> void:
	field.fill_rect(_touched_cells(Rect2(0, 0, bounds.x, EDGE_BAND)), UNCERTAIN_COLOR)
	field.fill_rect(_touched_cells(Rect2(0, 0, EDGE_BAND, bounds.y)), UNCERTAIN_COLOR)
	field.fill_rect(_touched_cells(Rect2(0, bounds.y - EDGE_BAND, bounds.x, EDGE_BAND)), UNCERTAIN_COLOR)
	field.fill_rect(_touched_cells(Rect2(bounds.x - EDGE_BAND, 0, EDGE_BAND, bounds.y)), UNCERTAIN_COLOR)
	for door: Dictionary in _world.portals:
		field.fill_rect(_touched_cells(door.trigger), UNCERTAIN_COLOR)
	# The whole expanded bounding box is uncertain. This preserves both
	# irregular shorelines and exact support on narrow piers.
	var water: PackedVector2Array = _world.water_polygon
	if not water.is_empty():
		var box := Rect2(water[0], Vector2.ZERO)
		for p: Vector2 in water:
			box = box.expand(p)
		field.fill_rect(_touched_cells(_world.expanded_body_obstacle(box)), UNCERTAIN_COLOR)


func _obstructions(game: Node) -> Array[Rect2]:
	var boxes: Array[Rect2] = []
	for base: Rect2 in _world.obstacles:
		boxes.append(_world.expanded_body_obstacle(base))
	for door: Dictionary in _world.portals:
		if door.has("barrier") and not game.flag(str(door.get("requires", ""))):
			boxes.append(_world.expanded_body_obstacle(door.barrier))
	for resource: Dictionary in _world.resources:
		if str(resource.id).is_empty() or game.removed.has(resource.id):
			continue
		if not ResourceGeometry.supports(str(resource.kind)):
			continue
		var tiles := Grid.footprint(resource)
		if tiles.size == Vector2i.ZERO:
			continue
		var box := Rect2(Vector2(tiles.position) * Grid.SIZE, Vector2(tiles.size) * Grid.SIZE)
		boxes.append(_world.expanded_body_obstacle(box))
	return boxes
