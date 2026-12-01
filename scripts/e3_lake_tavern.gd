extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "lake_tavern"
const EXTERIOR := "lake"
const FACADE_ID := "lake_tavern_front"
const FACADE_SOURCE := "res://assets/art/e3_lago_sereno/lake_tavern_front.geometry.json"
const SILL := Vector2(320, 421)
const SIGN_ID := "lake_tavern_sign"
const SIGN_FOOT := Vector2(353, 483)
const APPROACH := [Vector2(354, 550), Vector2(320, 494), SILL]
const ENTRY := Vector2(512, 478)
const ROOM := Rect2(272, 239, 480, 305)
const GASPAR_ROOM := Rect2(282, 80, 227, 122)
const GASPAR_DOOR := Rect2(421, 202, 65, 37)
const BENCH_ID := "gaspar_tea_bench"
const TABLE_ID := "lake_tavern_tea_table"
const ROOM_ART := {
	BENCH_ID: "res://assets/art/e3_lago_sereno/gaspar_tea_bench.png",
	TABLE_ID: "res://assets/art/e3_lago_sereno/lake_tavern_tea_table.png",
}
const BENCH_FOOT := Vector2(451, 148)
const BED_FOOT := Vector2(330, 169)
const GASPAR_REST := Vector2(394, 172)
const TABLE_FOOT := Vector2(496, 384)
const GASPAR_EVENING := Vector2(585, 386)
const GASPAR_SALON_TIME := 1110.0
const GASPAR_BEDTIME := 1220.0

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(BENCH_ID, BENCH_ID, BENCH_FOOT, Vector2(96, 58), Rect2(-42, -18, 84, 15)),
		Catalog._prop("gaspar_bed", "bed", BED_FOOT, Vector2(66, 92), Rect2(-28, -66, 56, 64)),
		Catalog._prop("gaspar_window", "window", Vector2(386, 73), Vector2(66, 53), Rect2(), true),
		Catalog._prop(TABLE_ID, TABLE_ID, TABLE_FOOT, Vector2(158, 68), Rect2(-66, -24, 132, 21)),
		Catalog._prop("lake_tavern_chair", "chair", Vector2(618, 388), Vector2(48, 57), Rect2(-19, -16, 38, 15)),
		Catalog._prop("lake_tavern_serving", "kitchen", Vector2(666, 310), Vector2(86, 66), Rect2(-35, -17, 70, 17)),
		Catalog._prop("lake_tavern_window", "window", Vector2(570, 231), Vector2(71, 54), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM, GASPAR_DOOR, GASPAR_ROOM], "props": props, "obstacles": obstacles,
		"markers": [],
		"outline": PackedVector2Array([
			ROOM.position, Vector2(GASPAR_DOOR.position.x, ROOM.position.y), GASPAR_DOOR.position,
			Vector2(GASPAR_ROOM.position.x, GASPAR_ROOM.end.y), GASPAR_ROOM.position,
			Vector2(GASPAR_ROOM.end.x, GASPAR_ROOM.position.y), GASPAR_ROOM.end,
			Vector2(GASPAR_DOOR.end.x, GASPAR_ROOM.end.y), GASPAR_DOOR.end,
			Vector2(ROOM.end.x, ROOM.position.y), ROOM.end, Vector2(ROOM.position.x, ROOM.end.y),
		]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar à margem", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("a98a68"), Color("9e8060"), Color("ad916d"), Color("9d805d")],
		"wall_color": Color("b6a28b"), "wall_shade": Color("8b7264"),
		"wood_color": Color("674d49"), "void_color": Color("2b2727"),
	}

static func draw_details(owner: CanvasItem) -> void:
	var rug := Rect2(411, 336, 226, 103)
	owner.draw_rect(rug, Color("754f50"))
	owner.draw_rect(rug.grow(-2), Color("966d5f"))
	owner.draw_rect(rug.grow(-7), Color("bf9279"), false)
	var bedside := Rect2(376, 155, 96, 38)
	owner.draw_rect(bedside, Color("625d47"))
	owner.draw_rect(bedside.grow(-2), Color("878267"))
	for y: int in [160, 165, 183, 188]:
		owner.draw_line(Vector2(381, y), Vector2(466, y), Color("afa07a"))
