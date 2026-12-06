extends "res://scripts/dungeon_chart.gd"
## The mining ledger. Tiles and stair contacts are copied from the
## active expedition. The drawing never regenerates a floor.
const K = preload("kit.gd")
const Transfer = preload("res://assets/art/interface/cartografia/geologia.res")
const Sand = Color("d5ad7a")
const Edge = Color("fff0c3")
const Depth = Color("805338")
const Ink = Color("163444")
var marks := preload("annotations.gd").new()
var tree := preload("trail.gd").new()
signal oriented(id: String)


func configure(snapshot: Dictionary) -> void:
	super.configure(snapshot)
	custom_minimum_size.y = 52
	mouse_filter = MOUSE_FILTER_STOP
	texture_filter = TEXTURE_FILTER_NEAREST
	clip_contents = true
	accessibility_name = "Corredores do piso"
	marks.actor = snapshot.get("feet", Vector2(player) + Vector2(.5, .5))
	for id: String in ["mine_ascend", "mine_descend"]:
		if not stairs.has(id):
			continue
		var locked := not str(stairs[id].reason).is_empty()
		var name1 := "Próximo piso"
		var ink := "locked" if locked else "down"
		if id == "mine_ascend":
			name1 = "Para Pedra Clara"
			ink = "up"
		marks.targets[id] = {
			"point": stairs[id].get("contact", Vector2(stairs[id].cell) + Vector2(.5, .5)),
			"title": name1,
			"symbol": ink,
			"reason": str(stairs[id].reason)
		}
	if pool_bank.x >= 0:
		marks.targets["pool"] = {
			"point": snapshot.get("bank", Vector2(pool_bank) + Vector2(.5, .5)),
			"title": "Margem do poço",
			"symbol": "pool",
			"reason": ""
		}
	var width: int = tiles[0].size()
	var cells := PackedByteArray()
	cells.resize(width * tiles.size())
	for y in tiles.size():
		for x in width:
			if not _is_floor(x, y):
				continue
			var cost := 0
			for d: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
				if not _is_floor(x + d.x, y + d.y):
					cost = 3
			cells[x + y * width] = (
				1 | (2 if _is_floor(x + 1, y) else 0) | (4 if _is_floor(x, y + 1) else 0) | (cost << 3)
			)
	var live: Callable = snapshot.get("obstacles", Callable())
	if live.is_valid():
		cells = tree.clip(cells, width, live.call())
	tree.open(cells, width, marks.actor)


func select(id: String) -> void:
	marks.chosen = id
	marks.ground = tree.route(marks.targets[id].point) if marks.targets.has(id) else PackedVector2Array()
	if not marks.ground.is_empty():
		marks.ground.insert(0, marks.actor)
		marks.ground.append(marks.targets[id].point)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var mark := marks.click(event)
	if not mark.is_empty():
		oriented.emit(mark)
		accept_event()


func _draw() -> void:
	if tiles.is_empty():
		return
	var page := Rect2(Vector2.ZERO, size)
	draw_texture_rect(Transfer, page, false)
	K.pins(self, page.grow(-2))
	var n := Vector2(_bounds.size)
	var space := (size - Vector2(20, 22)) / n
	var side := maxf(1.0, floorf(minf(space.x, space.y)))
	var start_at := ((size - n * side) * .5).floor() - Vector2(_bounds.position) * side
	var footprint := Vector2.ONE * side
	var tall := clampf(roundf(side * .3), 1, 4)
	for y in tiles.size():
		for x: int in tiles[y].size():
			if not _is_floor(x, y):
				continue
			var pt := Vector2(x, y) * side + start_at
			if not _is_floor(x, y + 1):
				draw_rect(Rect2(pt + Vector2(1, 1 + side), Vector2(side, tall)), Color(Ink, .68))
				draw_rect(Rect2(pt + Vector2(0, side), Vector2(side, tall)), Depth)
				if side > 5:
					draw_line(pt + Vector2(2, side + tall - 1), pt + Vector2(tall + 1, side), Sand, 1.0)
			var blend := (sin(float(x + y) / 5.) + cos(float(x - y * .55) / 3.)) * 0.075 + .15
			draw_rect(Rect2(pt, footprint), Sand.lerp(Edge, blend))
			var detail := ((x + 9) * (x + y) * 47 + (y + 11) * (y + 3) * 19) % 44
			if side > 5 and detail % 5 < 2:
				var rock := pt + Vector2(1 + detail % 4, 2 + (detail * 7) % 3)
				draw_rect(Rect2(rock, Vector2(2, 1)), Color(Depth, .24))
				if detail % 3 == 0:
					draw_line(rock + Vector2(1, 0), rock + Vector2(3, -2), Color(Depth, .24))
			if side > 8 and detail % 9 == 0:
				draw_line(pt + Vector2(4, 5), pt + Vector2(7, 6), Color(Edge, .38))
			if not _is_floor(x, y - 1):
				draw_rect(Rect2(pt, Vector2(side, 1)), Edge)
			if not _is_floor(x - 1, y):
				draw_rect(Rect2(pt, Vector2(1, side)), Edge)
	if size.x > 300 and size.y > 170:
		K.rose(self, Vector2(25, 34), 24)
	marks.compose(page, start_at, footprint)
	marks.draw(self)
