extends Control
## A floor plan shares the live dungeon's grid and portal positions.

const PLAYER := Color("f9e1a7")
const UP := Color("a1e3bd")
const DOWN := Color("d5baec")
const LOCKED := Color("f1b688")
const POOL := Color("77c9d2")
const CHART_EDGE := Color("7a6951")
const WALL_EDGE := Color("9b8971")
const FLOOR := Color("627365")
const WALL_SHADOW := Color("41564b")
const BORDER := Vector2(24, 22)

var tiles: Array
var stairs: Dictionary
var player: Vector2i
var pool_bank := Vector2i(-1,-1)
var _bounds := Rect2i()

func configure(snapshot: Dictionary) -> void:
	tiles = snapshot.tiles
	stairs = snapshot.stairs
	player = snapshot.player
	pool_bank = snapshot.get("pool_bank", Vector2i(-1,-1))
	for y: int in tiles.size():
		for x: int in tiles[y].size():
			if _is_floor(x, y):
				var cell := Rect2i(x, y, 1, 1)
				_bounds = _bounds.merge(cell) if _bounds.has_area() else cell
	custom_minimum_size = Vector2(0, 138)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("172723"))
	draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), CHART_EDGE, false)
	if not _bounds.has_area():
		return
	var grid := Vector2(_bounds.size)
	var area := (size - BORDER * 2.0) / grid
	var side := floorf(minf(area.x, area.y))
	if side < 1.0:
		return
	var origin := ((size - grid * side) * 0.5).floor() - Vector2(_bounds.position) * side
	var tile_size := Vector2.ONE * side
	for y: int in tiles.size():
		for x: int in tiles[y].size():
			if int(tiles[y][x]) == 0:
				continue
			var at := origin + Vector2(x, y) * side
			draw_rect(Rect2(at, tile_size), FLOOR)
			if not _is_floor(x, y - 1):
				draw_line(at + Vector2.DOWN, at + Vector2(side, 1), WALL_EDGE)
			if not _is_floor(x - 1, y):
				draw_line(at + Vector2.RIGHT, at + Vector2(1, side), WALL_EDGE)
			if not _is_floor(x, y + 1):
				draw_line(at + Vector2(0, side - 1.0), at + Vector2(side, side - 1.0), WALL_SHADOW)
			if not _is_floor(x + 1, y):
				draw_line(at + Vector2(side - 1.0, 0), at + Vector2(side - 1.0, side), WALL_SHADOW)

	for id: String in stairs:
		var stair: Dictionary = stairs[id]
		var upward := id == "mine_ascend"
		var where := origin + (Vector2(stair.cell) + Vector2(0.5, 0.5)) * side
		var color := UP if upward else (DOWN if str(stair.reason).is_empty() else LOCKED)
		draw_circle(where, 8.0, Color("13221d"))
		_draw_arrow(where, -1.0 if upward else 1.0, color)
		if not str(stair.reason).is_empty():
			draw_line(where + Vector2(-4, 4), where + Vector2(4, -4), color, 2.0)
	if pool_bank.x >= 0:
		var bank := origin + (Vector2(pool_bank) + Vector2(0.5, 0.5)) * side
		draw_circle(bank, 7.0, Color("192e32"))
		draw_polyline(PackedVector2Array([bank+Vector2(-5,1),bank+Vector2(-2,-1),bank+Vector2(1,1),bank+Vector2(4,-1)]), POOL, 2)
	var marker := origin + (Vector2(player) + Vector2(0.5, 0.5)) * side
	if player == pool_bank:
		marker += Vector2(8.0, -9.0)
	for stair: Dictionary in stairs.values():
		if Vector2i(stair.cell) == player:
			marker += Vector2(8.0, -9.0)
			break
	draw_circle(marker, 6.0, Color("18221e"))
	draw_circle(marker, 4.0, PLAYER)
	var compass := Vector2(size.x - 20.0, 23.0)
	_draw_arrow(compass, -1.0, PLAYER)
	draw_string(ThemeDB.fallback_font, compass + Vector2(-4, 17), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, PLAYER)

func _draw_arrow(at: Vector2, direction: float, color: Color) -> void:
	var tip := at + Vector2(0, 5.0 * direction)
	draw_polyline(PackedVector2Array([at + Vector2(-4, 0), tip, at + Vector2(4, 0)]), color, 2.0)
	draw_line(tip, at + Vector2(0, -4.0 * direction), color, 2.0)

func _is_floor(x: int, y: int) -> bool:
	return y >= 0 and y < tiles.size() and x >= 0 and x < tiles[y].size() and int(tiles[y][x]) != 0
