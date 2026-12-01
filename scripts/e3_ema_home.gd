extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "ema_home"
const EXTERIOR := "marsh"
const FACADE_ID := "ema_cottage_front"
const FACADE_SOURCE := "res://assets/art/e3_brejo_manso/ema_cottage_front_v2.geometry.json"
const SILL := Vector2(1400, 438)
const SIGN_ID := "ema_home_sign"
const SIGN_FOOT := SILL + Vector2(53, 53)
const APPROACH := [Vector2(1190, 480), Vector2(1274, 491), Vector2(1328, 489), SILL + Vector2(0, 37), SILL]
const ENTRY := Vector2(512, 476)
const ROOM := Rect2(300, 224, 424, 312)
const SEWING_ID := "ema_sewing_chest"
const ROOM_ART := {SEWING_ID: "res://assets/art/e3_brejo_manso/ema_sewing_chest.png"}
const SEWING_FOOT := Vector2(376, 362)
const BED_FOOT := Vector2(649, 349)
const REST := Vector2(598, 361)
const BEDTIME := 1225.0

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop("ema_blanket_chest", "ema_blanket_chest", Vector2(369, 264), Vector2(88, 64), Rect2(-36, -21, 72, 21)),
		Catalog._prop(SEWING_ID, SEWING_ID, SEWING_FOOT, Vector2(89, 61), Rect2(-38, -19, 76, 16)),
		Catalog._prop("ema_home_bed", "bed", BED_FOOT, Vector2(68, 103), Rect2(-30, -72, 60, 70)),
		Catalog._prop("ema_home_window", "window", Vector2(634, 216), Vector2(67, 54), Rect2(), true),
		Catalog._prop("ema_sewing_chair", "ema_sewing_chair", Vector2(434, 401), Vector2(39, 57), Rect2(-15, -17, 30, 16)),
		Catalog._prop("ema_washstand", "ema_washstand", Vector2(657, 492), Vector2(78, 70), Rect2(-33, -18, 66, 17)),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM], "props": props, "obstacles": obstacles, "markers": [],
		"outline": PackedVector2Array([ROOM.position, Vector2(ROOM.end.x, ROOM.position.y), ROOM.end,
			Vector2(ROOM.position.x, ROOM.end.y)]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar à passarela", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("a78965"), Color("9e835d"), Color("a68d6e"), Color("a18762")],
		"wall_color": Color("b1b9a4"), "wall_shade": Color("6e8c7d"),
		"wood_color": Color("5e5944"), "void_color": Color("25302c"),
		"lamp_pools": [SEWING_FOOT + Vector2(-19, -6)],
		"work_lamp": SEWING_ID,
	}

static func draw_details(owner: CanvasItem) -> void:
	# Long woven bands follow the work aisle from the blankets to the chair.
	var quilt := Rect2(323, 285, 142, 146)
	owner.draw_rect(quilt, Color("556455"))
	owner.draw_rect(quilt.grow(-3), Color("a59c79"))
	owner.draw_rect(quilt.grow(-8), Color("6f7d62"))
	for column: int in 6:
		var at := quilt.position + Vector2(10 + column * 20, 12)
		var fabric: Color = [Color("9b7158"), Color("b89265"), Color("658379")][column % 3]
		owner.draw_rect(Rect2(at, Vector2(19, 122)), fabric)
		for row: int in 5:
			var stitch := at + Vector2(1, 11 + row * 23)
			owner.draw_polyline(PackedVector2Array([stitch, stitch + Vector2(8, 5), stitch + Vector2(16, 0)]),
				Color("d3b58e"), 1)
		owner.draw_rect(Rect2(at + Vector2(4, 133), Vector2(11, 5)), Color("83694f"))
	var mat := Rect2(607, 451, 99, 57)
	owner.draw_rect(mat, Color("75654c"))
	owner.draw_rect(mat.grow(-3), Color("9b8561"))
	for y: int in range(458, 503, 4):
		owner.draw_line(Vector2(611, y), Vector2(701, y), Color("b29a6f"))
