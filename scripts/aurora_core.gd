extends RefCounted

const Grid := preload("res://scripts/world_grid.gd")
const Layout := preload("res://scripts/aurora_landmark_layout.gd")
const FLOOR := 12
const ROOT := "aurora_mother_root"
const PREPARATION := "aurora_preparation_notes"
const ART_PATH := "res://assets/art/e4_aurora/aurora_mother_root.png"
const CHANNEL_FLAG := "e3_core_channels"
const CHANNEL_IDS := ["core_listen", "core_return", "core_bond"]
const CHANNEL_NAMES := ["Escuta", "Retorno", "Vínculo"]
const CHANNEL_HINTS := ["recebe o que chega pelos caminhos", "devolve o excesso à terra", "reúne os sinais que ficaram separados"]
const OFFSETS := [Vector2i(-3, 2), Vector2i(3, 2), Vector2i(0, 4)]
const ALL_CHANNELS := 0b111

static func place(data: Dictionary, roster: Dictionary, return_cell: Vector2i) -> Dictionary:
	var geometry := Layout.reserve(data, roster, return_cell)
	var occupied: Dictionary = geometry.occupied
	var nav: AStarGrid2D = geometry.nav
	var anchors: Array[Dictionary] = []
	for y in range(2, int(data.height) - 1):
		for x in range(2, int(data.width) - 2):
			var dock := Vector2i(x, y)
			var stance := dock + Vector2i.DOWN
			if occupied.has(dock) or occupied.has(stance) or nav.is_point_solid(dock) or nav.is_point_solid(stance):
				continue
			var width := _wall_width(data, dock)
			if width > 0:
				anchors.append({"cell": dock, "width": width,
					"score": float(width) - dock.distance_to(data.exit) * 1.5})
	anchors.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a.score != b.score:
			return a.score > b.score
		return a.cell.y < b.cell.y if a.cell.y != b.cell.y else a.cell.x < b.cell.x)
	for anchor: Dictionary in anchors:
		var dock: Vector2i = anchor.cell
		var path := nav.get_id_path(data.spawn, dock)
		if path.is_empty():
			continue
		var stations := _place_stations(nav, dock, occupied)
		if stations.size() == CHANNEL_IDS.size():
			return {"root": Grid.center(dock) - Vector2(0, 12), "width": anchor.width,
				"approach": Grid.center(dock + Vector2i.DOWN), "stations": stations,
				"trail": Layout.trail_markers(path, occupied)}
	return {}

static func _wall_width(data: Dictionary, dock: Vector2i) -> int:
	if Layout.has_floor(data, dock + Vector2i.UP):
		return 0
	for dx: int in [-1, 0, 1]:
		if Layout.has_floor(data, dock + Vector2i(dx, -2)) or Layout.has_floor(data, dock + Vector2i(dx, -1)):
			return 32
	return 88

static func _place_stations(nav: AStarGrid2D, dock: Vector2i, occupied: Dictionary) -> Array[Dictionary]:
	var stations: Array[Dictionary] = []
	var positions: Array[Vector2i] = [dock, dock + Vector2i.DOWN]
	for offset: Vector2i in OFFSETS:
		var target := dock + offset
		var best_score := INF
		var best_path: Array[Vector2i] = []
		for y in range(maxi(1, dock.y - 7), mini(nav.region.end.y - 1, dock.y + 8)):
			for x in range(maxi(1, dock.x - 7), mini(nav.region.end.x - 1, dock.x + 8)):
				var cell := Vector2i(x, y)
				if occupied.has(cell) or nav.is_point_solid(cell) or _too_close(cell, positions):
					continue
				var score := cell.distance_to(target) * 2.0 + cell.distance_to(dock)
				if score >= best_score:
					continue
				var path := nav.get_id_path(dock, cell)
				if not path.is_empty() and path.size() <= 16:
					best_score = score
					best_path = path
		if best_path.is_empty():
			break
		var at: Vector2i = best_path.back()
		var wire := PackedVector2Array()
		for step: Vector2i in best_path:
			wire.append(Grid.center(step))
		stations.append({"pos": Grid.center(at), "wire": wire})
		positions.append(at)
	return stations

static func _too_close(cell: Vector2i, positions: Array[Vector2i]) -> bool:
	for other: Vector2i in positions:
		if cell.distance_squared_to(other) < 4:
			return true
	return false

static func draw_approach(canvas: CanvasItem, layout: Dictionary, mask: int) -> void:
	for mark: Dictionary in layout.trail:
		var at: Vector2 = mark.at
		var forward: Vector2 = mark.forward
		var across := forward.orthogonal()
		canvas.draw_line(at - across * 6.0, at + across * 6.0, Color("3b5757"), 3.0)
		canvas.draw_rect(Rect2((at + forward * 3.0).round() - Vector2.ONE, Vector2(3, 3)), Color("8d9b77"))
	var throat := PackedVector2Array([layout.root, layout.stations[0].wire[0]])
	canvas.draw_polyline(throat, Color("27353b"), 9.0)
	canvas.draw_polyline(throat, Color("70664e"), 5.0)
	for station: Dictionary in layout.stations:
		canvas.draw_polyline(station.wire, Color("27353b"), 5.0)
		canvas.draw_polyline(station.wire, Color("635c45"), 2.0)
	for index: int in CHANNEL_IDS.size():
		if mask & (1 << index):
			canvas.draw_polyline(layout.stations[index].wire, Color("386b66"), 3.0)
			canvas.draw_polyline(layout.stations[index].wire, Color("8bcbc0"), 1.0)
	if mask != 0:
		canvas.draw_polyline(throat, Color("436965"), 5.0)
		canvas.draw_polyline(throat, Color("a5d2c3"), 1.0)

static func draw_root(canvas: CanvasItem, texture: Texture2D, at: Vector2, width: float, restored: bool, unlocked: bool, seconds: float) -> void:
	var aspect := float(texture.get_height()) / float(texture.get_width())
	width = minf(width, 66.0 / aspect)
	var height := width * aspect
	var origin := (at - Vector2(width * 0.5, height)).round()
	var hue := Color("a8b6b0")
	if unlocked:
		hue = Color("e7e4ca") if restored else Color("b9cfc8").lerp(Color.WHITE, (sin(seconds * 4.0) + 1.0) * 0.26)
	var knot := origin + Vector2(width * 0.51, height * 0.60)
	var light := Color(0.22, 0.67, 0.57, 0.08)
	if restored:
		light = Color(0.42, 0.84, 0.66, 0.16)
	canvas.draw_circle(knot, width * 0.32, light)
	canvas.draw_circle(knot, width * 0.21, light)
	canvas.draw_texture_rect(texture, Rect2(origin, Vector2(width, height).round()), false, hue)

static func draw_socket(canvas: CanvasItem, at: Vector2, index: int, active: bool, unlocked: bool) -> void:
	var base := Rect2(at - Vector2(14, 10), Vector2(28, 20))
	canvas.draw_rect(Rect2(base.position + Vector2(-1, 2), base.size + Vector2(2, 0)), Color("202b31"))
	canvas.draw_rect(base, Color("465953"))
	canvas.draw_rect(Rect2(base.position + Vector2(1, 1), Vector2(26, 2)), Color("7b8070"))
	canvas.draw_rect(Rect2(base.position + Vector2(1, 17), Vector2(26, 2)), Color("303d3c"))
	canvas.draw_rect(base.grow(-5), Color("243b43"))
	for side: float in [-11.0, 10.0]:
		canvas.draw_rect(Rect2(at + Vector2(side, -3), Vector2(2, 2)), Color("a09576"))
		canvas.draw_rect(Rect2(at + Vector2(side, 1), Vector2(2, 1)), Color("354038"))
	var lamp := Color("825a4b")
	if active:
		lamp = Color("afddd0")
	elif unlocked:
		lamp = Color("c19c66")
	var font := ThemeDB.fallback_font
	canvas.draw_string(font, at + Vector2(-13, 4), "%d" % (index + 1), HORIZONTAL_ALIGNMENT_CENTER, 26, 12, lamp)
