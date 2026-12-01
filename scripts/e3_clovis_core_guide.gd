extends RefCounted

const Grid := preload("res://scripts/world_grid.gd")
const Layout := preload("res://scripts/aurora_landmark_layout.gd")
const Core := preload("res://scripts/aurora_core.gd")

const INVITED := "e3_clovis_core_invited"
const TARGET := "e3_clovis_core_target"
const PACE := 69.0
const SIDES := [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

var actor: Dictionary = {}
var _navigation: AStarGrid2D
var _stands: Array[Vector2] = []
var _route := PackedVector2Array()
var _target := -1

func clear() -> void:
	actor = {}
	_navigation = null
	_stands.clear()
	_route.clear()
	_target = -1

func deploy(world: Node) -> void:
	if not actor.is_empty():
		return
	var root_cell := Grid.cell_at(world.core_layout.approach)
	var return_cell := Grid.INVALID_CELL
	for portal: Dictionary in world.portals:
		if portal.id == "mine_ascend":
			return_cell = Grid.cell_at(portal.trigger.get_center())
			break
	var geometry := Layout.reserve(world.data, world.dungeon_view.roster, return_cell)
	_navigation = geometry.nav
	var occupied: Dictionary = geometry.occupied
	var anchors: Array[Vector2] = [world.core_layout.approach]
	for station: Dictionary in world.core_layout.stations:
		anchors.append(station.pos)
	for anchor: Vector2 in anchors:
		occupied[Grid.cell_at(anchor)] = true
	occupied[Grid.cell_at(world.core_layout.root)] = true
	for cell: Vector2i in world.guardian_arena.get("cells", {}):
		occupied[cell] = true
	for anchor: Vector2 in anchors:
		_stands.append(_stand_beside(anchor, root_cell, occupied))
	actor = {"id": "clovis", "area": "mine", "pos": _stands[0], "facing": Vector2.DOWN,
		"moving": false, "time": 0.0, "idle_time": 0.0, "distance": 0.0,
		"routine_key": "core_survey", "activity": "Aguardando junto à Raiz-Mãe"}

func _stand_beside(anchor: Vector2, root_cell: Vector2i, occupied: Dictionary) -> Vector2:
	var cell := Grid.cell_at(anchor)
	for side: Vector2i in SIDES:
		var flank := cell + side
		if occupied.has(flank) or not _navigation.is_in_boundsv(flank) or _navigation.is_point_solid(flank):
			continue
		if not _navigation.get_id_path(root_cell, flank).is_empty():
			occupied[flank] = true
			return Grid.center(flank)
	# The socket cell itself is walkable. A small offset leaves its interaction
	# point closer to the player standing directly at the socket.
	return anchor + Vector2(0, 10)

func socket_ready(selection: int) -> bool:
	return selection > 0 and selection == _target and not actor.is_empty() and _route.is_empty()

func update(world: Node, delta: float, selection: int, player: Vector2) -> void:
	if selection != _target:
		_target = clampi(selection, 0, _stands.size() - 1)
		_route.clear()
		var destination := _stands[_target]
		var from := Grid.cell_at(actor.pos)
		for cell: Vector2i in _navigation.get_id_path(from, Grid.cell_at(destination)):
			if cell != from:
				_route.append(Grid.center(cell))
		_route.append(destination)

	var previous: Vector2 = actor.pos
	while not _route.is_empty() and previous.distance_to(_route[0]) < 0.05:
		_route.remove_at(0)
	if not _route.is_empty():
		var waypoint := previous.move_toward(_route[0], delta * PACE)
		actor.pos = world.move_actor(previous, waypoint - previous)
	var motion: Vector2 = actor.pos - previous
	actor.moving = motion.length_squared() > 0.0001
	if actor.moving:
		actor.facing = motion.normalized()
		actor.distance = float(actor.distance) + motion.length()
		actor.time = float(actor.distance) / 30.0
		actor.idle_time = 0.0
	else:
		actor.idle_time = float(actor.idle_time) + delta
		actor.distance = 0.0
		actor.time = 0.0
		if socket_ready(selection):
			actor.facing = previous.direction_to(world.core_layout.stations[selection - 1].pos)
		elif player.distance_to(previous) < 95.0:
			actor.facing = previous.direction_to(player)
	var activity := "Aguardando junto à Raiz-Mãe"
	if not _route.is_empty():
		activity = "Seguindo a linha de cobre"
	elif socket_ready(selection):
		activity = "Lendo o conduto de " + Core.CHANNEL_NAMES[selection - 1]
	actor.activity = activity

func draw_reading(canvas: CanvasItem, station: Dictionary, connected: bool, elapsed: float) -> void:
	var wire: PackedVector2Array = station.wire
	var position: Vector2 = station.pos
	var color := Color("8bbfb7") if connected else Color("a2c5e0")
	canvas.draw_polyline(wire, Color(color, 0.30), 3.0)
	canvas.draw_arc(position, 20.0, 0.0, TAU, 32, Color(color, 0.72), 1.0)
	for index in range(1, wire.size()):
		var phase := fposmod(elapsed * 0.85 - float(index) * 0.15, 1.0)
		var point := wire[index - 1].lerp(wire[index], phase).round()
		canvas.draw_rect(Rect2(point - Vector2.ONE, Vector2(2, 2)), Color(color, 0.7))

