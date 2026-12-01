extends RefCounted
## The painted top of the pier and its walkable deck share this rectangle.

const Waymark := preload("res://scripts/world_waymark.gd")
const DECK := Rect2(1096, 642, 192, 52)
const FISHING_SHOP := "lake_fishing_shop"
const SHOP_FOOT := Vector2(994, 396)
const SHOP_SOURCE := "res://assets/art/e3_lago_sereno/fishing_shop.geometry.json"
const PLANKS: Array[Color] = [Color("9e825f"), Color("a98d69"), Color("927653"), Color("b0936d")]
const WATER_COLORS: Array[Color] = [Color("a79d77"), Color("739287"), Color("548a94"), Color("38758b")]
const BANK_DETAIL := Rect2(1120, 542, 370, 286)
const BOARDS: Array[int] = [13, 16, 15, 12, 17, 14, 16, 13, 18, 14, 16, 15, 13]
const SHORE_STONES := [Vector2(1129, 626), Vector2(1135, 621), Vector2(1142, 725),
	Vector2(1133, 731), Vector2(1136, 772), Vector2(1140, 777), Vector2(1161, 598),
	Vector2(1182, 582), Vector2(1188, 584), Vector2(1261, 574), Vector2(1267, 571), Vector2(1407, 566)]
const RUSHES := [Vector2(1123, 621), Vector2(1124, 632), Vector2(1132, 620),
	Vector2(1127, 719), Vector2(1133, 725), Vector2(1119, 732), Vector2(1128, 767),
	Vector2(1156, 594), Vector2(1161, 586), Vector2(1216, 570), Vector2(1224, 568),
	Vector2(1377, 554), Vector2(1390, 557)]
const NET_YARD := Vector2(450, 415)
const LANTERN_ID := "lake_shore_lantern"
const LANTERNS := [Vector2(550, 434), Vector2(1167, 643)]
const SIGNPOSTS := {
	"lake_west_post": {"foot": Vector2(167, 587), "label": "Lunavale", "direction": Vector2.LEFT,
		"width": 74, "stones": [Vector2(163, 546)]},
	"lake_pier_post": {"foot": Vector2(978, 698), "label": "Píer", "direction": Vector2.RIGHT,
		"width": 63, "stones": [Vector2(991, 659), Vector2(1082, 667)]},
	"lake_iara_post": {"foot": Vector2(932, 521), "label": "Banca de Iara", "direction": Vector2.UP,
		"width": 105, "stones": [Vector2(989, 516)]},
	"lake_waters_post": {"foot": Vector2(1310, 539), "label": "Santuário das Águas", "direction": Vector2.UP,
		"width": 127, "stones": [Vector2(1280, 488)]},
}

static func draw(canvas: Node2D) -> void:
	_draw_lake_pier(canvas)
	_draw_net_yard(canvas)
	Waymark.draw_direction_inlays(canvas, SIGNPOSTS)

static func draw_lantern(canvas: CanvasItem, at: Vector2, night: bool) -> void:
	canvas.draw_rect(Rect2(at - Vector2(4, 39), Vector2(8, 39)), Color("4b4638"))
	canvas.draw_rect(Rect2(at - Vector2(3, 36), Vector2(2, 34)), Color("97815c"))
	var glass := Rect2(at - Vector2(7, 46), Vector2(14, 13))
	if night:
		canvas.draw_circle(glass.get_center(), 17.0, Color(0.91, 0.78, 0.48, 0.15))
		canvas.draw_circle(glass.get_center(), 11.0, Color(0.98, 0.83, 0.54, 0.18))
	canvas.draw_rect(glass, Color("334949"))
	canvas.draw_rect(glass.grow(-2), Color("f5d17f") if night else Color("77877b"))
	canvas.draw_rect(Rect2(glass.position + Vector2(6, 1), Vector2(2, 11)), Color("536659"))
	canvas.draw_line(glass.position - Vector2(2, 0), glass.position + Vector2(16, 0), Color("4b5751"), 2.0)

static func water_layers(shore: PackedVector2Array, bounds: Vector2, colors: Array[Color] = WATER_COLORS) -> Array[Dictionary]:
	# Keep the authored shoreline vertices and continue its open edges past the camera.
	var view := PackedVector2Array()
	for point: Vector2 in shore:
		if point == bounds:
			view.append(point + Vector2(1024, 1024))
		elif is_equal_approx(point.x, bounds.x):
			view.append(point)
			view.append(point + Vector2(1024, 0))
		elif is_equal_approx(point.y, bounds.y):
			view.append(point + Vector2(0, 1024))
			view.append(point)
		else:
			view.append(point)
	return [
		{"faces": Geometry2D.offset_polygon(view, 16), "shade": colors[0]},
		{"faces": Geometry2D.offset_polygon(view, 8), "shade": colors[1]},
		{"faces": [view], "shade": colors[2]},
		{"faces": Geometry2D.offset_polygon(view, -20), "shade": colors[3]},
	]

static func draw_water(canvas: Node2D, layers: Array[Dictionary],
		ripple: Color = Color("548b9d"), glint: Color = Color("83a8ab")) -> void:
	for band: Dictionary in layers:
		for face: PackedVector2Array in band.faces:
			canvas.draw_colored_polygon(face, band.shade)
	var water: PackedVector2Array = layers[2].faces[0]
	for index: int in range(110):
		var at := Vector2(1156 + posmod(index * 151, 976), 607 + posmod(index * 113, 740))
		var tip := at + Vector2(9 + posmod(index * 7, 14), 0)
		if Geometry2D.is_point_in_polygon(at, water) and Geometry2D.is_point_in_polygon(tip, water):
			canvas.draw_line(at, tip, glint if index % 5 == 0 else ripple, 1)

static func draw_lake_bank(canvas: Node2D, shore: PackedVector2Array, season: int) -> void:
	# Clay and silt follow the same shoreline used by physics. Only this landing
	# gets the closely worked bank and muted reflections.
	for index in shore.size():
		var start := shore[index]
		var finish := shore[(index + 1) % shore.size()]
		var along := start.direction_to(finish)
		var inland := along.orthogonal()
		for step in range(4, roundi(start.distance_to(finish)), 11):
			var at := start + along * step
			if not BANK_DETAIL.has_point(at) or DECK.grow(7).has_point(at):
				continue
			var drift := float(posmod(step + index * 7, 5))
			var wet := at + inland * (3.5 + drift)
			var spread := 4.0 + float(posmod(step * 3 + index, 6))
			canvas.draw_colored_polygon(PackedVector2Array([
				(wet - along * spread).round(), (wet + inland * 3.0 - along * 3.0).round(),
				(wet + inland * (4.0 + drift) + along * 3.0).round(), (wet + along * spread).round(),
				(wet - inland * 1.8 + along * 2.0).round(),
			]), Color("8d8968") if step % 3 == 1 else Color("97936d"))
			var sand := (at + inland * (10.0 + drift)).round()
			canvas.draw_line(sand, (sand + along * (3.0 + drift)).round(), Color("bab18a"), 1.0)
			var silt := (at - inland * (5.0 + drift)).round()
			canvas.draw_rect(Rect2(silt, Vector2(6 + step % 7, 1)), Color("628e87"))
			if step % 3 != 1:
				var reflection := (at - inland * (11.0 + drift * 1.5)).round()
				canvas.draw_rect(Rect2(reflection, Vector2(8 + step % 9, 1)), Color("78a4a2"))
	for index in SHORE_STONES.size():
		var at: Vector2 = SHORE_STONES[index]
		_draw_shore_stone(canvas, at, 7 + index % 5)
	var leaf: Color = [Color("7a8a5d"), Color("7d8e5e"), Color("927f53"), Color("81968b")][season]
	for index in RUSHES.size():
		var at: Vector2 = RUSHES[index]
		canvas.draw_rect(Rect2(at - Vector2(4, 0), Vector2(9, 2)), Color("596647"))
		canvas.draw_line(at - Vector2(2, 0), at - Vector2(4, 6 + index % 5), leaf.darkened(0.12), 1.0)
		canvas.draw_line(at, at - Vector2(1, 10 + index % 5), leaf, 1.0)
		canvas.draw_line(at + Vector2(3, 0), at + Vector2(6, -7), leaf.lightened(0.12), 1.0)

static func _draw_shore_stone(canvas: Node2D, at: Vector2, width: int) -> void:
	canvas.draw_rect(Rect2(at + Vector2(0, 2), Vector2(width + 2, 3)), Color("666750"))
	var face := PackedVector2Array([at + Vector2(1, 0), at + Vector2(3, -2),
		at + Vector2(width - 2, -2), at + Vector2(width, 0), at + Vector2(width - 1, 3), at + Vector2(1, 3)])
	canvas.draw_colored_polygon(face, Color("94917a"))
	canvas.draw_rect(Rect2(at + Vector2(3, -2), Vector2(width - 5, 1)), Color("b1ac8e"))
	canvas.draw_rect(Rect2(at + Vector2(2, 2), Vector2(width - 3, 1)), Color("7a7861"))

static func _draw_lake_pier(canvas: Node2D) -> void:
	var origin := DECK.position
	var deck_height := DECK.size.y
	var shadow_outline := PackedVector2Array([origin + Vector2(38, 43), origin + Vector2(191, 46),
		origin + Vector2(205, 58), origin + Vector2(201, 68), origin + Vector2(68, 73), origin + Vector2(39, 63)])
	canvas.draw_colored_polygon(shadow_outline, Color(0.10, 0.25, 0.28, 0.32))
	for x: int in [70, 117, 170]:
		var at := origin + Vector2(x, deck_height - 3)
		canvas.draw_rect(Rect2(at, Vector2(11, 20)), Color("4c3d35"))
		canvas.draw_rect(Rect2(at + Vector2(2, 4), Vector2(7, 13)), Color("806349"))
		canvas.draw_rect(Rect2(at + Vector2(2, 7), Vector2(2, 8)), Color("947754"))
		canvas.draw_rect(Rect2(at + Vector2(-3, 19), Vector2(17, 1)), Color("477c82"))
		canvas.draw_rect(Rect2(at + Vector2(0, 21), Vector2(11, 1)), Color("548b91"))
	var landing := PackedVector2Array([origin + Vector2(-27, 10), origin + Vector2(-11, 3),
		origin + Vector2(8, 3), origin + Vector2(9, 45), origin + Vector2(-14, 48), origin + Vector2(-29, 38)])
	canvas.draw_colored_polygon(landing, Color("9b845e"))
	for offset: Vector2 in [Vector2(-16, 8), Vector2(-22, 38), Vector2(-10, 43)]:
		_draw_shore_stone(canvas, origin + offset, 11)
	canvas.draw_rect(DECK, Color("524438"))
	var board_offset := 0
	for index in BOARDS.size():
		var width := BOARDS[index]
		var at := origin + Vector2(board_offset + 1, 1)
		var tone := PLANKS[(index * 3 + index / 3) % PLANKS.size()]
		canvas.draw_rect(Rect2(at, Vector2(width - 1, deck_height - 4)), tone)
		canvas.draw_rect(Rect2(at + Vector2(1, 1), Vector2(1, deck_height - 9)), tone.lightened(0.12))
		for notch in range(4):
			var stripe := Vector2(3 + posmod(index * 9 + notch * 7, width - 5), 5 + posmod(index * 17 + notch * 9, 29))
			canvas.draw_rect(Rect2(at + stripe, Vector2(1, 4 + posmod(index + notch * 7, 10))),
				tone.darkened(0.18) if notch % 2 == 1 else tone.lightened(0.09))
		if index % 3 != 1:
			var knot := at + Vector2(width / 2, 12 + posmod(index * 5, 22))
			canvas.draw_rect(Rect2(knot - Vector2(1, 2), Vector2(3, 5)), tone.darkened(0.12))
			canvas.draw_rect(Rect2(knot, Vector2(1, 3)), tone.darkened(0.28))
		for y: float in [5.0, deck_height - 10.0]:
			var nail := at + Vector2(width - 4, y)
			canvas.draw_rect(Rect2(nail, Vector2(2, 2)), Color("62513f"))
			canvas.draw_rect(Rect2(nail, Vector2.ONE), Color("a29073"))
		board_offset += width
	var beam := Rect2(origin + Vector2(0, deck_height - 3), Vector2(DECK.size.x, 7))
	canvas.draw_rect(beam, Color("604c3b"))
	canvas.draw_rect(Rect2(beam.position, Vector2(DECK.size.x, 2)), Color("b0966d"))
	canvas.draw_rect(Rect2(beam.position + Vector2(3, 4), Vector2(DECK.size.x - 7, 1)), Color("8d7154"))
	for x: int in [74, 121, 174]:
		canvas.draw_rect(Rect2(beam.position + Vector2(x, 2), Vector2(4, 3)), Color("4b4338"))
		canvas.draw_rect(Rect2(beam.position + Vector2(x + 1, 2), Vector2(2, 1)), Color("b4a083"))
	# Mooring line at the back edge leaves the whole central run of boards open.
	var eye := origin + Vector2(173, 7)
	canvas.draw_rect(Rect2(eye - Vector2(5, 3), Vector2(11, 5)), Color("5b5341"))
	canvas.draw_line(eye - Vector2(5, 3), eye + Vector2(5, -3), Color("d0bd94"), 1.0)
	var rope := PackedVector2Array([eye + Vector2(2, 1), eye + Vector2(-3, 4), eye + Vector2(-8, 5),
		eye + Vector2(-12, 3), eye + Vector2(-14, 1), eye + Vector2(-12, -1), eye + Vector2(-8, 0),
		eye + Vector2(-7, 2), eye + Vector2(-10, 3)])
	canvas.draw_polyline(rope, Color("6e593f"), 2.0)
	canvas.draw_polyline(rope, Color("c8b48c"), 1.0)

static func draw_pier(canvas: Node2D, deck: Rect2, planks: Array[Color] = PLANKS,
		edge_light: Color = Color("b9a27b")) -> void:
	var root := deck.position
	var shadow := deck.grow_individual(-4, -3, 8, 16)
	canvas.draw_rect(shadow, Color(0.12, 0.23, 0.25, 0.25))
	for x: float in [73.0, 122.0, 174.0]:
		canvas.draw_rect(Rect2(root + Vector2(x, deck.size.y - 6), Vector2(8, 20)), Color("554438"))
		canvas.draw_rect(Rect2(root + Vector2(x + 1, deck.size.y + 2), Vector2(2, 10)), Color("81624a"))
	canvas.draw_rect(deck, Color("574738"))
	for index: int in range(roundi(deck.size.x / 8.0)):
		var at := root + Vector2(index * 8 + 1, 2)
		canvas.draw_rect(Rect2(at, Vector2(7, deck.size.y - 5)), planks[index % planks.size()])
		canvas.draw_rect(Rect2(at + Vector2(1, 1), Vector2(1, deck.size.y - 8)), edge_light)
		if index % 4 == 0:
			canvas.draw_rect(Rect2(at + Vector2(3, 6), Vector2(2, 2)), Color("6a5944"))
			canvas.draw_rect(Rect2(at + Vector2(3, deck.size.y - 13), Vector2(2, 2)), Color("6a5944"))
	canvas.draw_rect(Rect2(root + Vector2(0, deck.size.y - 3), Vector2(deck.size.x, 3)), Color("755a44"))

static func _draw_net_yard(canvas: Node2D) -> void:
	# A net spread on boards marks Gaspar's work beside the road.
	var top := Rect2(NET_YARD, Vector2(68, 34))
	canvas.draw_rect(top, Color("70593f"))
	canvas.draw_rect(top.grow(-2), Color("958062"))
	for x: int in range(4, 68, 8):
		canvas.draw_rect(Rect2(NET_YARD + Vector2(x, 3), Vector2(1, 28)), Color("74644a"))
	for y: int in range(4, 29, 4):
		for x: int in range(8, 61, 7):
			var knot := NET_YARD + Vector2(x + y % 3, y)
			canvas.draw_rect(Rect2(knot, Vector2(6, 1)), Color("c1ad86"))
			canvas.draw_rect(Rect2(knot, Vector2(1, 4)), Color("af9c79"))
	for x: int in [11, 29, 47, 56]:
		canvas.draw_rect(Rect2(NET_YARD + Vector2(x, 7), Vector2(3, 3)), Color("b88251"))
