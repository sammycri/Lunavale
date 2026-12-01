extends RefCounted

const SHIPPING_ID := "farm_harvest_box"
const SHIPPING_SOURCE := "res://assets/art/e3_farm/harvest_box.geometry.json"
const SHIPPING_FOOT := Vector2(944, 638)
const SHIPPING_APPROACH := SHIPPING_FOOT + Vector2(0, 18)
const LEGACY_CRATE := Vector2(970, 640)
const APPLE_ID := "farm_orchard_apple"
const APPLE_SOURCE := "res://assets/art/e3_farm/orchard_apple.geometry.json"
const APPLE_ITEM := "apple"
const APPLE_SEASONS := [1, 2]
const APPLE_REGROW_DAYS := 3
const WOODLAND_SITES := [Vector2(300, 910), Vector2(425, 982), Vector2(1400, 882)]
const BRANCH_REGROW_DAYS := 3
const ORCHARD_SITES := [Vector2(340, 332), Vector2(454, 318), Vector2(352, 480), Vector2(462, 472)]
const ORCHARD_PATH := [Vector2(684, 496), Vector2(584, 504), Vector2(525, 481),
	Vector2(480, 424), Vector2(440, 388), Vector2(362, 388)]
const SHIPPING_YARD := [Vector2(884, 616), Vector2(903, 603), Vector2(989, 604),
	Vector2(1010, 623), Vector2(998, 661), Vector2(959, 678), Vector2(897, 664)]
const SIGN_ID := "farm_lane_post"
const SIGN_FOOT := Vector2(1064, 575)
const SIGN_LABELS: Array[String] = ["← Casa e terra livre", "↙ Caixa de vendas", "Lunavale →"]
const ORCHARD_SIGN_ID := "farm_orchard_post"
const ORCHARD_SIGN_FOOT := Vector2(576, 533)
const ORCHARD_SIGN_LABELS: Array[String] = ["← Pomar"]

# Ground details are grouped by how the courtyard is used. Their positions
# are presentation only; the existing paths, yards and props own collisions
# and planting permissions.
const PORCH_STONES: Array[Rect2i] = [
	Rect2i(770, 444, 18, 7), Rect2i(790, 445, 24, 7), Rect2i(816, 444, 17, 7),
	Rect2i(766, 452, 13, 8), Rect2i(781, 453, 24, 9), Rect2i(808, 453, 24, 8), Rect2i(834, 451, 10, 7),
	Rect2i(772, 462, 18, 8), Rect2i(792, 464, 19, 8), Rect2i(814, 463, 15, 8), Rect2i(829, 460, 12, 7),
	Rect2i(787, 475, 9, 5), Rect2i(798, 474, 16, 6), Rect2i(817, 473, 11, 5),
]
const TRACK_STONES: Array[Rect2i] = [
	Rect2i(857, 491, 8, 4), Rect2i(873, 497, 12, 5), Rect2i(878, 504, 6, 4),
	Rect2i(902, 498, 9, 4), Rect2i(910, 507, 6, 4), Rect2i(928, 510, 10, 4),
	Rect2i(955, 514, 7, 4), Rect2i(969, 522, 11, 6), Rect2i(979, 532, 8, 4),
	Rect2i(966, 548, 7, 4), Rect2i(963, 566, 9, 5), Rect2i(945, 584, 6, 4),
	Rect2i(935, 597, 10, 5), Rect2i(923, 609, 7, 5), Rect2i(955, 608, 10, 5),
	Rect2i(978, 609, 6, 4), Rect2i(985, 617, 7, 4),
]
const SHIPPING_STONES: Array[Rect2i] = [
	Rect2i(903, 635, 16, 8), Rect2i(922, 634, 24, 9), Rect2i(949, 635, 20, 9), Rect2i(971, 636, 13, 7),
	Rect2i(898, 646, 14, 8), Rect2i(914, 646, 21, 8), Rect2i(937, 646, 25, 8), Rect2i(964, 646, 24, 9),
	Rect2i(907, 656, 18, 7), Rect2i(927, 657, 21, 8), Rect2i(950, 657, 20, 8), Rect2i(972, 657, 10, 6),
	Rect2i(934, 667, 11, 3), Rect2i(947, 667, 16, 3),
]
const VERGE_CLUMPS: Array[Vector2] = [
	Vector2(751, 479), Vector2(760, 481), Vector2(767, 476),
	Vector2(850, 473), Vector2(856, 470), Vector2(862, 475),
	Vector2(629, 551), Vector2(623, 559), Vector2(613, 563), Vector2(603, 560),
	Vector2(682, 552), Vector2(689, 551), Vector2(695, 555),
	Vector2(850, 616), Vector2(858, 612), Vector2(864, 617),
	Vector2(990, 671), Vector2(1002, 665), Vector2(1009, 661), Vector2(1014, 664),
]

static func orchard_harvest_flag(tree: int) -> String:
	return "orchard_last_harvest_%d" % tree

static func woodland_harvest_flag(tree: int) -> String:
	return "woodland_last_harvest_%d" % tree

static func draw_soil_details(canvas: Node2D, season: int) -> void:
	_draw_stones(canvas, PORCH_STONES, Color("9d9278"))
	_draw_stones(canvas, TRACK_STONES, Color("9d865e"))
	var apron := PackedVector2Array([
		Vector2(894, 634), Vector2(904, 626), Vector2(932, 624), Vector2(976, 627),
		Vector2(990, 636), Vector2(995, 650), Vector2(985, 665), Vector2(965, 671),
		Vector2(924, 672), Vector2(901, 663), Vector2(894, 651),
	])
	canvas.draw_colored_polygon(apron, Color("8f734e"))
	_draw_stones(canvas, SHIPPING_STONES, Color("a29577"))
	var leaf := Color("78844c") if season < 2 else Color("8c7d50") if season == 2 else Color("82917d")
	for index in VERGE_CLUMPS.size():
		var at: Vector2 = VERGE_CLUMPS[index]
		canvas.draw_rect(Rect2(at - Vector2(3, 0), Vector2(9, 2)), Color("50593d"))
		canvas.draw_line(at, at + Vector2(-3, -4), leaf, 1.0)
		canvas.draw_line(at + Vector2(1, 0), at + Vector2(2, -6), leaf.lightened(0.16), 1.0)
		canvas.draw_line(at + Vector2(3, 1), at + Vector2(6, -2), leaf, 1.0)
		if index % 3 == 1:
			canvas.draw_rect(Rect2(at + Vector2(-4, -5), Vector2(2, 2)), Color("c6b675"))

static func _draw_stones(canvas: Node2D, stones: Array[Rect2i], palette: Color) -> void:
	for index in stones.size():
		var stone := Rect2(stones[index])
		var top := stone.position
		var right := stone.end.x
		var bottom := stone.end.y
		var bevel := minf(2.0, floorf((stone.size.y - 1.0) * 0.5))
		var face := PackedVector2Array([
			top + Vector2(0, bevel), top + Vector2(bevel, 0), Vector2(right - bevel, top.y),
			Vector2(right, top.y + bevel), Vector2(right - 1.0, bottom - 1.0),
			Vector2(top.x + bevel, bottom), Vector2(top.x, bottom - bevel),
		])
		canvas.draw_colored_polygon(face, palette.lightened(0.02 * float(index % 4)))
		canvas.draw_line(top + Vector2(bevel, 0), Vector2(right - bevel, top.y), palette.lightened(0.17), 1.0)
		canvas.draw_line(Vector2(top.x + bevel, bottom), Vector2(right - 2, bottom - 1), palette.darkened(0.23), 1.0)
		if stone.size.x >= 12.0:
			canvas.draw_rect(Rect2(top + Vector2(3 + index % 4, 2), Vector2(2, 1)), palette.darkened(0.12))
