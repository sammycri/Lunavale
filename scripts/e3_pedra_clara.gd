extends RefCounted

const HOIST_ID := "quarry_hoist"
const HOIST_SOURCE := "res://assets/art/e3_pedra_clara/quarry_hoist.geometry.json"
const HOIST_FOOT := Vector2(848, 427)
const LIFT_ID := "aurora_lift"
const LIFT_FOOT := Vector2(908, 447)
const LIFT_APPROACH := LIFT_FOOT + Vector2(23, 22)
const LIFT_STOPS: Array[int] = [4, 8, 12]
const TRAILPOST_ID := "quarry_trailpost"
const TRAILPOST := Vector2(796, 586)
const TRAIL_SIGNS: Array[String] = ["↑ Guincho e elevador", "↙ Santuário dos Ecos", "Lunavale ↓"]
const LEDGE_ID := "quarry_limestone_ledge"
const SHRINE := Vector2(384, 768)
const ECHO_STONE_ID := "quarry_echo_stone"
const ECHO_STONES := [Vector2(340, 754), Vector2(428, 754)]
const RAIL_ROUTE := [
	Vector2(848, 438), Vector2(848, 454), Vector2(852, 469), Vector2(862, 481),
	Vector2(876, 487), Vector2(893, 484), Vector2(911, 478), Vector2(930, 472),
	Vector2(950, 468), Vector2(971, 461), Vector2(991, 454), Vector2(1011, 447),
	Vector2(1030, 440), Vector2(1049, 430), Vector2(1068, 421), Vector2(1088, 414),
	Vector2(1108, 407), Vector2(1127, 400),
]
const CHIP_GROUPS := [Vector2(903, 431), Vector2(950, 420), Vector2(982, 509),
	Vector2(884, 553), Vector2(924, 655), Vector2(1067, 651), Vector2(1014, 282),
	Vector2(1224, 330), Vector2(1336, 286), Vector2(1396, 236)]

static func draw_ground(canvas: Node2D) -> void:
	# The surface line meets the existing rails immediately below the Aurora.
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for index: int in RAIL_ROUTE.size():
		var prior: Vector2 = RAIL_ROUTE[maxi(0, index - 1)]
		var next: Vector2 = RAIL_ROUTE[mini(RAIL_ROUTE.size() - 1, index + 1)]
		var across := prior.direction_to(next).orthogonal()
		var at: Vector2 = RAIL_ROUTE[index]
		left.append((at - across * 13).round())
		right.append((at + across * 13).round())
		canvas.draw_line((at - across * 20).round(), (at + across * 20).round(), Color("664d35"), 3)
	canvas.draw_polyline(left, Color("a5aaa0"), 2)
	canvas.draw_polyline(right, Color("a5aaa0"), 2)
	for group: Vector2 in CHIP_GROUPS:
		for step: int in 7:
			var at := group + Vector2((step * 17) % 36, (step * 11) % 19)
			var size := Vector2(2 + step % 4, 2)
			canvas.draw_rect(Rect2(at + Vector2(0, 1), size), Color("777b6b"))
			canvas.draw_rect(Rect2(at, size), Color("b6b49a") if step % 2 == 0 else Color("a8ac8c"))
	_draw_shrine_floor(canvas)

static func _draw_shrine_floor(canvas: Node2D) -> void:
	var outline := PackedVector2Array([Vector2(-28, -29), Vector2(28, -29), Vector2(48, -15),
		Vector2(48, 15), Vector2(28, 29), Vector2(-28, 29), Vector2(-48, 15), Vector2(-48, -15)])
	for scale: float in [1.0, 0.91, 0.83]:
		var face := PackedVector2Array()
		for corner: Vector2 in outline:
			face.append(SHRINE + (corner * scale).round())
		var shade := Color("7c806c")
		if scale == 0.91:
			shade = Color("bcbaa0")
		elif scale == 0.83:
			shade = Color("9b9e85")
		canvas.draw_colored_polygon(face, shade)
	for x: int in [-27, -19, 19, 27]:
		canvas.draw_rect(Rect2(SHRINE + Vector2(x, 14), Vector2(3, 3)), Color("7a8573"))

static func draw_lift_control(canvas: CanvasItem, at: Vector2, deepest: int) -> void:
	# Narrow mount and a separate sloped face leave room around the controls.
	canvas.draw_rect(Rect2(at + Vector2(-9, -5), Vector2(18, 5)), Color("514b40"))
	canvas.draw_rect(Rect2(at + Vector2(-5, -21), Vector2(10, 19)), Color("3e504e"))
	canvas.draw_rect(Rect2(at + Vector2(-4, -15), Vector2(3, 11)), Color("6e7a6e"))
	canvas.draw_colored_polygon(PackedVector2Array([
		at + Vector2(-12, -21), at + Vector2(-11, -28), at + Vector2(-7, -31),
		at + Vector2(8, -31), at + Vector2(12, -27), at + Vector2(12, -21),
		at + Vector2(9, -18), at + Vector2(-10, -18),
	]), Color("383d39"))
	canvas.draw_rect(Rect2(at + Vector2(-10, -28), Vector2(20, 8)), Color("8c8367"))
	canvas.draw_rect(Rect2(at + Vector2(-8, -27), Vector2(16, 5)), Color("4e4d3c"))
	for index: int in LIFT_STOPS.size():
		var light := Color("dcc381") if deepest >= LIFT_STOPS[index] else Color("6a634d")
		canvas.draw_rect(Rect2(at + Vector2(-6 + index * 5, -26), Vector2(3, 3)), light)
	canvas.draw_rect(Rect2(at + Vector2(-9, -20), Vector2(18, 1)), Color("b2a482"))

static func draw_echo_stone(canvas: CanvasItem, at: Vector2) -> void:
	canvas.draw_rect(Rect2(at - Vector2(13, 10), Vector2(26, 10)), Color("747867"))
	canvas.draw_colored_polygon(PackedVector2Array([
		at + Vector2(-10, -5), at + Vector2(-11, -34), at + Vector2(-4, -45),
		at + Vector2(8, -42), at + Vector2(11, -33), at + Vector2(10, -5),
	]), Color("a5a68b"))
	canvas.draw_rect(Rect2(at - Vector2(10, 33), Vector2(4, 26)), Color("c1bda2"))
	canvas.draw_rect(Rect2(at + Vector2(6, -33), Vector2(4, 26)), Color("838875"))
	canvas.draw_rect(Rect2(at - Vector2(2, 33), Vector2(3, 16)), Color("6b918b"))
	canvas.draw_rect(Rect2(at - Vector2(4, 27), Vector2(7, 3)), Color("7ea39a"))

static func draw_ledge(canvas: CanvasItem, at: Vector2) -> void:
	var base := at - Vector2(32, 10)
	canvas.draw_rect(Rect2(base, Vector2(64, 10)), Color("6b6c5f"))
	for offset: int in [0, 16, 32, 48]:
		canvas.draw_rect(Rect2(base + Vector2(offset + 1, 1), Vector2(15, 7)), Color("96967f"))
		canvas.draw_rect(Rect2(base + Vector2(offset + 1, 7), Vector2(14, 1)), Color("828771"))
	for offset: int in [8, 24, 40]:
		var top := base + Vector2(offset, -11 - (2 if offset == 24 else 0))
		canvas.draw_rect(Rect2(top, Vector2(16, 13)), Color("777968"))
		canvas.draw_rect(Rect2(top + Vector2(1, 1), Vector2(14, 7)), Color("afad96"))
		canvas.draw_rect(Rect2(top + Vector2(2, 1), Vector2(11, 2)), Color("c3c0a4"))
