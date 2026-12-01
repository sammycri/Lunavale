extends Node2D
## A wall recess reached from the original floor. All solid tiles, harvested
## ore and generation IDs stay in the save's original coordinate system.
const Grid := preload("res://scripts/world_grid.gd")
const Layout := preload("res://scripts/aurora_landmark_layout.gd")
const SPRING := preload("res://assets/art/e7_aurora_pool/aurora_spring.png")
const FLOOR := 3
const DIRECTIONS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN]
const OUTLINE := [
	Vector2(-0.76, 0.13), Vector2(-0.39, 0.065), Vector2(-0.17, 0.10),
	Vector2(0.32, 0.06), Vector2(0.77, 0.17), Vector2(0.92, 0.35),
	Vector2(0.85, 0.54), Vector2(0.93, 0.67), Vector2(0.67, 0.86),
	Vector2(0.29, 0.85), Vector2(0.04, 0.95), Vector2(-0.42, 0.88),
	Vector2(-0.72, 0.78), Vector2(-0.89, 0.63), Vector2(-0.85, 0.49),
	Vector2(-0.96, 0.39), Vector2(-0.90, 0.22),
]

static func place(data: Dictionary, roster: Dictionary, stairs: Vector2i) -> Dictionary:
	var geometry := Layout.reserve(data, roster, stairs)
	var nav: AStarGrid2D = geometry.nav
	var visited := {data.spawn: 0}
	var queue: Array[Vector2i] = [data.spawn]
	_flood(queue, visited, nav)
	var best := -INF
	var plan := {}
	for bank: Vector2i in queue:
		if geometry.occupied.has(bank) or bank.distance_squared_to(stairs) < 4 or bank.distance_squared_to(data.exit) < 4:
			continue
		for heading: Vector2i in DIRECTIONS:
			if Layout.has_floor(data, bank + heading):
				continue
			var side := Vector2i(heading.y, -heading.x)
			# Prefer a broad grotto. A shorter, narrower recess can fit between
			# particularly dense rooms without consuming any tile of their path.
			for half_width: int in [2, 1, 0]:
				var depth := _wall_depth(data, bank, heading, side, half_width)
				if depth == 0:
					continue
				var score := 8.0 * (half_width * 2 + 1) * depth - absf(float(visited[bank]) - 8.0)
				if heading == Vector2i.UP:
					score += 3.0
				if score > best:
					best = score
					plan = {"bank": Grid.center(bank), "heading": Vector2(heading),
						"half_width": (half_width + 0.5) * Grid.SIZE, "depth": float(depth * Grid.SIZE)}
				if depth == 3:
					break
	if plan.is_empty():
		return {}
	var dir: Vector2 = plan.heading
	var side := Vector2(-dir.y, dir.x)
	var rim: Vector2 = plan.bank + dir * (Grid.SIZE * 0.5)
	plan["rim"] = rim
	plan["water"] = (rim + dir * plan.depth * 0.50).round()
	var outline := PackedVector2Array()
	for uv: Vector2 in OUTLINE:
		outline.append((rim + side * uv.x * plan.half_width + dir * uv.y * plan.depth).round())
	plan["outline"] = outline
	return plan

static func _flood(queue: Array[Vector2i], distances: Dictionary, nav: AStarGrid2D) -> void:
	var index := 0
	while index < queue.size():
		var here := queue[index]
		index += 1
		for step: Vector2i in DIRECTIONS:
			var next := here + step
			if nav.is_in_boundsv(next) and not distances.has(next) and not nav.is_point_solid(next):
				distances[next] = int(distances[here]) + 1
				queue.append(next)

static func _wall_depth(data: Dictionary, bank: Vector2i, direction: Vector2i, side: Vector2i, half_width: int) -> int:
	var limits := Rect2i(1, 1, int(data.width) - 2, int(data.height) - 2)
	for depth in range(1, 4):
		for column in range(-half_width, half_width + 1):
			var cell := bank + direction * depth + side * column
			if not limits.has_point(cell) or Layout.has_floor(data, cell):
				return depth - 1
	return 3

static func cast_target(world: Node, plan: Dictionary, origin: Vector2, facing: Vector2) -> Vector2:
	if plan.is_empty() or not origin.is_finite() or not facing.is_finite() or not world.walkable(origin):
		return Vector2.INF
	var direction := facing.normalized()
	var heading: Vector2 = plan.heading
	if direction.dot(heading) < 0.44:
		return Vector2.INF
	var side := heading.orthogonal()
	var relative: Vector2 = origin - Vector2(plan.rim)
	if relative.dot(heading) > 0.0 or relative.dot(heading) < -112.0:
		return Vector2.INF
	var last_water := Vector2.INF
	for distance in range(3, 161, 3):
		var point := origin + direction * float(distance)
		var offset := point - Vector2(plan.rim)
		var depth := offset.dot(heading)
		if depth < 0.0:
			# Point rays ignore the actor's body padding at the final lip tile.
			if not Layout.has_floor(world.data, Grid.cell_at(point)) or not world._clear_of_resources(point, ""):
				return Vector2.INF
			continue
		if absf(offset.dot(side)) >= plan.half_width * 0.82:
			break
		if Geometry2D.is_point_in_polygon(point, plan.outline):
			if depth >= minf(14.0, plan.depth * 0.36):
				last_water = point
			if depth >= plan.depth * 0.5:
				break
		elif last_water.is_finite() or depth > plan.depth * 0.18:
			break
	return last_water

static func draw_basin(canvas: CanvasItem, plan: Dictionary) -> void:
	var heading: Vector2 = plan.heading
	var cell := [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT].find(heading)
	var scale := Vector2(plan.half_width / 80.0, plan.depth / 96.0)
	if not is_zero_approx(heading.x):
		scale = Vector2(scale.y, scale.x)
	var size := Vector2(208, 208) * scale
	var source := Rect2(Vector2(cell % 2, cell >> 1) * 208, Vector2(208, 208))
	canvas.draw_texture_rect_region(SPRING, Rect2((Vector2(plan.water) - size * 0.5).round(), size), source)

var _plan: Dictionary
var _clock := 0.0

func configure(plan: Dictionary) -> void:
	_plan = plan
	name = "UndergroundRipples"

func _process(delta: float) -> void:
	var previous := floori(_clock * 7.0)
	_clock += delta
	if floori(_clock * 7.0) != previous:
		queue_redraw()

func _draw() -> void:
	if _plan.is_empty():
		return
	var center: Vector2 = _plan.water
	for i in 2:
		var phase := fmod(_clock * 0.52 + i * 0.56, 1.0)
		if phase > 0.84:
			continue
		var anchor := center
		if i == 1:
			anchor = center.lerp(_plan.outline[8], 0.45).round()
		var rx := roundf(2.0 + phase * minf(_plan.half_width * 0.16, 10.0))
		var ry := maxf(1.0, roundf(rx * 0.30))
		var tint := Color(Color("95bfa9"), (1.0-phase)*0.8)
		# Two broken reflections around a drip, with a dark gap in the centre.
		draw_polyline(PackedVector2Array([anchor+Vector2(-rx,0),anchor+Vector2(-rx+2,ry),anchor+Vector2(2,ry)]), tint, 1)
		draw_line(anchor+Vector2(1,-ry),anchor+Vector2(rx-1,-ry),tint,1)
