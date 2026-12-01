extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "amelia_home"
const EXTERIOR := "town"
const FACADE_ID := "amelia_cottage_front"
const FACADE_SOURCE := "res://assets/art/e3_lunavale/amelia_cottage_front_v2.geometry.json"
const SILL := Vector2(295, 897)
const SIGN_ID := "amelia_home_sign"
const SIGN_FOOT := Vector2(370, 944)
const APPROACH := [Vector2(542, 798), Vector2(503, 850), Vector2(413, 913), Vector2(345, 940), Vector2(295, 940), SILL]
const ENTRY := Vector2(512, 476)
const ROOM := Rect2(304, 224, 416, 312)
const MENDING_ID := "amelia_mending_table"
const ROOM_ART := {MENDING_ID: "res://assets/art/e3_lunavale/amelia_mending_table.png"}
const TABLE_FOOT := Vector2(521, 319)
const BED_FOOT := Vector2(652, 458)
const REST := Vector2(600, 456)

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop("amelia_folio_sideboard", "amelia_folio_sideboard", Vector2(387, 281), Vector2(96, 82), Rect2(-38, -19, 76, 19)),
		Catalog._prop(MENDING_ID, MENDING_ID, TABLE_FOOT, Vector2(102, 63), Rect2(-42, -20, 84, 17)),
		Catalog._prop("amelia_bed", "bed", BED_FOOT, Vector2(69, 104), Rect2(-31, -72, 62, 70)),
		Catalog._prop("amelia_house_chair", "amelia_reading_chair", Vector2(447, 355), Vector2(47, 54), Rect2(-18, -17, 36, 16)),
		Catalog._prop("amelia_entry_stand", "amelia_entry_stand", Vector2(370, 491), Vector2(72, 64), Rect2(-28, -17, 56, 16)),
		Catalog._prop("amelia_home_window", "window", Vector2(526, 216), Vector2(64, 56), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM], "props": props, "obstacles": obstacles, "markers": [],
		"outline": PackedVector2Array([ROOM.position, Vector2(ROOM.end.x, ROOM.position.y), ROOM.end,
			Vector2(ROOM.position.x, ROOM.end.y)]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar a Lunavale", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("b29478"), Color("ab8b73"), Color("ba9a81"), Color("a88a73")],
		"wall_color": Color("bcb2a4"), "wall_shade": Color("8b7d89"),
		"wood_color": Color("64525e"), "void_color": Color("272a2b"),
		"lamp_pools": [Vector2(409, 294)],
	}

static func draw_details(owner: CanvasItem) -> void:
	# The reading carpet relates the folios, repaired bindings and chair.
	var rug := Rect2(338, 261, 236, 120)
	owner.draw_rect(rug, Color("544350"))
	owner.draw_rect(rug.grow(-3), Color("92747d"))
	owner.draw_rect(rug.grow(-11), Color("765e71"))
	owner.draw_rect(rug.grow(-15), Color("bc9d8f"), false)
	for x: int in range(346, 570, 8):
		owner.draw_line(Vector2(x, 378), Vector2(x, 384), Color("9f847f"))
	for x: int in [366, 405, 483, 522, 549]:
		var at := Vector2(x, 360)
		owner.draw_polyline(PackedVector2Array([at - Vector2(7, 0), at - Vector2(0, 5),
			at + Vector2(7, 0), at + Vector2(0, 5), at - Vector2(7, 0)]), Color("b6988b"))
		owner.draw_rect(Rect2(at - Vector2.ONE, Vector2(2, 2)), Color("c8aa92"))
	var bed_runner := Rect2(612, 432, 84, 63)
	owner.draw_rect(bed_runner, Color("655467"))
	owner.draw_rect(bed_runner.grow(-3), Color("938092"))
	owner.draw_rect(bed_runner.grow(-8), Color("bcaaac"), false)
	for x: int in range(620, 690, 7):
		owner.draw_rect(Rect2(x, 492, 1, 5), Color("bda7a1"))
