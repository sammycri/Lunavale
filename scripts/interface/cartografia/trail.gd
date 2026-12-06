extends RefCounted
## Bit 1 marks ground, bits 2 and 4 the edges east and south.
## Upper bits encode distance from the centre of a village path, or
## proximity to a gallery wall. Integer costs allow a bounded circular
## queue in place of a sorted array. Compute one tree when opening.
const RING := 10
const INFINITE := 1 << 28
var cells: PackedByteArray
var width: int
var previous: PackedInt32Array
var start: int = -1
var usec: int
var curved := false


func open(ground: PackedByteArray, columns: int, origin: Vector2) -> void:
	var then := Time.get_ticks_usec()
	cells = ground
	width = columns
	previous.resize(cells.size())
	previous.fill(-1)
	start = near(origin)
	if start < 0:
		return
	var weight := PackedInt32Array()
	weight.resize(cells.size())
	weight.fill(INFINITE)
	var buckets: Array = []
	for i: int in RING:
		buckets.append([])
	var next := PackedInt32Array([-1, -1, -1, -1])
	var pending := 1
	var cost := 0
	previous[start] = start
	weight[start] = 0
	buckets[0].append(start)
	while pending > 0:
		var bucket: Array = buckets[cost % RING]
		if bucket.is_empty():
			cost += 1
			continue
		var at: int = bucket.pop_back()
		pending -= 1
		if weight[at] != cost:
			continue
		next[0] = at + 1 if (cells[at] & 2) != 0 else -1
		next[1] = at - 1 if at > 0 and (cells[at - 1] & 2) != 0 else -1
		next[2] = at + width if (cells[at] & 4) != 0 else -1
		next[3] = at - width if at >= width and (cells[at - width] & 4) != 0 else -1
		for v: int in next:
			if v < 0:
				continue
			var turn := 1 if at - previous[at] != v - at else 0
			var total := cost + 2 + (cells[v] >> 3) + turn
			if total >= weight[v]:
				continue
			weight[v] = total
			previous[v] = at
			buckets[total % RING].append(v)
			pending += 1
	usec = Time.get_ticks_usec() - then


## Exclude live bases (new plantings, furnishing, resources and rocks)
## from the archived walk network. Bases use half-grid coordinates.
static func clip(terrain: PackedByteArray, columns: int, blocked: Dictionary) -> PackedByteArray:
	var mask := terrain.duplicate()
	for p: Vector2i in blocked:
		var x := (p.x - 1) >> 1
		var y := (p.y - 1) >> 1
		if x < 0 or x >= columns or y < 0:
			continue
		var ix := x + y * columns
		if ix >= mask.size():
			continue
		if (p.x & 1) and (p.y & 1):
			mask[ix] = 0
			if x > 0:
				mask[ix - 1] &= 0xfd
			if y > 0:
				mask[ix - columns] &= 0xfb
		elif p.x & 1:
			mask[ix] &= 0xfb
		elif p.y & 1:
			mask[ix] &= 0xfd
	return mask


func near(p: Vector2, connected: bool = false) -> int:
	var cell := Vector2i(p.floor())
	var best := -1
	var limit := 4.0
	for y in range(maxi(0, cell.y - 2), mini(cells.size() / width, cell.y + 3)):
		for x in range(maxi(0, cell.x - 2), mini(width, cell.x + 3)):
			var ix := y * width + x
			if (cells[ix] & 1) == 0 or (connected and previous[ix] < 0):
				continue
			var d := p.distance_squared_to(Vector2(x + .5, y + .5))
			if d < limit:
				limit = d
				best = ix
	return best


func route(goal: Vector2) -> PackedVector2Array:
	var result := PackedVector2Array()
	var end := near(goal, true)
	if end < 0 or previous[end] < 0:
		return result
	var at := end
	var last := 0
	while at >= 0:
		var next := previous[at]
		var dir := next - at
		if at == end or dir != last or dir == 0:
			result.append(Vector2(at % width + .5, at / width + .5))
		if next == at:
			break
		last = dir
		at = next
	result.reverse()
	return soften(result) if curved else result


## Keep the trace within one cell of the chosen path and never cut
## across a forbidden edge. This softens diagonal painted lanes.
func soften(line: PackedVector2Array) -> PackedVector2Array:
	if line.size() < 3:
		return line
	var pen := PackedVector2Array([line[0]])
	var start1 := 0
	while start1 < line.size() - 1:
		var last := start1 + 1
		for end1: int in range(line.size() - 1, start1 + 1, -1):
			var a := line[start1]
			var b := line[end1]
			var hugs := true
			for j: int in range(start1 + 1, end1):
				if line[j].distance_squared_to(Geometry2D.get_closest_point_to_segment(line[j], a, b)) > 1.0:
					hugs = false
					break
			if not hugs:
				continue
			if clear_line(a, b):
				last = end1
				break
		pen.append(line[last])
		start1 = last
	return pen


func clear_line(a: Vector2, b: Vector2) -> bool:
	# A smoothed section may cross the side of a cell whose centre was
	# valid. Require the full lane to stay within surveyed ground.
	for margin: Vector2 in [Vector2(-.45, -.45), Vector2(-.45, .45), Vector2(.45, -.45), Vector2(.45, .45)]:
		if not open_edge(a + margin, b + margin):
			return false
	return true


func open_edge(a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) * 3.)
	var old := Vector2i(a.floor())
	for j: int in range(1, n + 1):
		var spot := Vector2i(a.lerp(b, float(j) / n).floor())
		if spot == old:
			continue
		if spot.y == old.y or spot.x == old.x:
			if not through(old, spot):
				return false
		else:
			# Requiring both orthogonal ways to exist protects corners.
			var u := Vector2i(spot.x, old.y)
			var v := Vector2i(old.x, spot.y)
			if not (through(old, u) and through(u, spot) and through(old, v) and through(v, spot)):
				return false
		old = spot
	return true


func through(p: Vector2i, q: Vector2i) -> bool:
	var ix := mini(p.x, q.x) + width * mini(p.y, q.y)
	return (cells[ix] & (2 if p.y == q.y else 4)) != 0
