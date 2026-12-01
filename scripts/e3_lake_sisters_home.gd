extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "lake_sisters_home"
const EXTERIOR := "lake"
const FACADE_ID := "lake_sisters_cottage"
const FACADE_SOURCE := "res://assets/art/e3_lago_sereno/lake_sisters_cottage_v2.geometry.json"
const SILL := Vector2(796, 382)
const SIGN_ID := "lake_sisters_home_sign"
const SIGN_FOOT := SILL + Vector2(-42, 42)
const APPROACH := [Vector2(767, 593), Vector2(807, 558), Vector2(803, 487), SILL + Vector2(0, 47), SILL]
const ENTRY := Vector2(512, 476)
const LIVING_ROOM := Rect2(272, 256, 480, 280)
const IARA_ROOM := Rect2(272, 80, 200, 128)
const IARA_DOOR := Rect2(327, 208, 68, 48)
const NARA_ROOM := Rect2(552, 80, 200, 128)
const NARA_DOOR := Rect2(625, 208, 68, 48)
const IARA_CABINET := "iara_lake_journal_cabinet"
const NARA_CHEST := "nara_compass_chest"
const ROOM_ART := {
	IARA_CABINET: "res://assets/art/e3_lago_sereno/iara_lake_journal_cabinet.png",
	NARA_CHEST: "res://assets/art/e3_lago_sereno/nara_compass_chest.png",
}
const IARA_CABINET_FOOT := Vector2(416, 154)
const NARA_CHEST_FOOT := Vector2(610, 151)
const IARA_BED_FOOT := Vector2(322, 181)
const NARA_BED_FOOT := Vector2(703, 182)
const IARA_REST := Vector2(375, 178)
const NARA_REST := Vector2(651, 178)
const TABLE_FOOT := Vector2(508, 385)
const IARA_BEDTIME := 1190.0
const NARA_BEDTIME := 1210.0

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(IARA_CABINET, IARA_CABINET, IARA_CABINET_FOOT, Vector2(89, 100), Rect2(-36, -19, 72, 16)),
		Catalog._prop(NARA_CHEST, NARA_CHEST, NARA_CHEST_FOOT, Vector2(90, 63), Rect2(-37, -20, 74, 17)),
		Catalog._prop("iara_bed", "bed", IARA_BED_FOOT, Vector2(63, 90), Rect2(-27, -65, 54, 63)),
		Catalog._prop("nara_bed", "bed", NARA_BED_FOOT, Vector2(63, 90), Rect2(-27, -65, 54, 63)),
		Catalog._prop("iara_window", "window", Vector2(345, 73), Vector2(58, 49), Rect2(), true),
		Catalog._prop("nara_window", "window", Vector2(677, 73), Vector2(58, 49), Rect2(), true),
		Catalog._prop("sisters_chart_sideboard", "sisters_chart_sideboard", Vector2(518, 286), Vector2(100, 81), Rect2(-42, -20, 84, 19)),
		Catalog._prop("sisters_shared_table", "table", TABLE_FOOT, Vector2(108, 50), Rect2(-44, -19, 88, 19)),
		Catalog._prop("sisters_chair_west", "chair", Vector2(445, 401), Vector2(43, 48), Rect2(-16, -17, 32, 16)),
		Catalog._prop("sisters_chair_east", "chair", Vector2(571, 401), Vector2(43, 48), Rect2(-16, -17, 32, 16)),
		Catalog._prop("sisters_window", "window", Vector2(451, 247), Vector2(58, 45), Rect2(), true),
		Catalog._prop("sisters_entry_bench", "sisters_entry_bench", Vector2(338, 500), Vector2(88, 65), Rect2(-36, -18, 72, 17)),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [LIVING_ROOM, IARA_DOOR, IARA_ROOM, NARA_DOOR, NARA_ROOM],
		"props": props, "obstacles": obstacles, "markers": [],
		"outline": _outline(),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar à margem", "target": EXTERIOR,
			"trigger": Rect2(480, LIVING_ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("ad9778"), Color("a48b6d"), Color("b09a7d"), Color("a48e73")],
		"wall_color": Color("c0b9a4"), "wall_shade": Color("81999a"),
		"wood_color": Color("616454"), "void_color": Color("232d2d"),
		"lamp_pools": [Vector2(443, 150), Vector2(544, 300)],
	}

static func _outline() -> PackedVector2Array:
	return PackedVector2Array([
		LIVING_ROOM.position, Vector2(IARA_DOOR.position.x, LIVING_ROOM.position.y), IARA_DOOR.position,
		Vector2(IARA_ROOM.position.x, IARA_ROOM.end.y), IARA_ROOM.position, Vector2(IARA_ROOM.end.x, IARA_ROOM.position.y),
		IARA_ROOM.end, Vector2(IARA_DOOR.end.x, IARA_ROOM.end.y), IARA_DOOR.end,
		Vector2(NARA_DOOR.position.x, LIVING_ROOM.position.y), NARA_DOOR.position,
		Vector2(NARA_ROOM.position.x, NARA_ROOM.end.y), NARA_ROOM.position, Vector2(NARA_ROOM.end.x, NARA_ROOM.position.y),
		NARA_ROOM.end, Vector2(NARA_DOOR.end.x, NARA_ROOM.end.y), NARA_DOOR.end,
		Vector2(LIVING_ROOM.end.x, LIVING_ROOM.position.y), LIVING_ROOM.end,
		Vector2(LIVING_ROOM.position.x, LIVING_ROOM.end.y),
	])

static func draw_details(owner: CanvasItem) -> void:
	var shared_rug := Rect2(421, 336, 175, 90)
	owner.draw_rect(shared_rug, Color("526d65"))
	owner.draw_rect(shared_rug.grow(-3), Color("7c9485"))
	for y: int in [344, 349, 413, 418]:
		owner.draw_line(Vector2(430, y), Vector2(586, y), Color("a1ab92"))
	var iara_rug := Rect2(359, 160, 96, 35)
	owner.draw_rect(iara_rug, Color("54767b"))
	owner.draw_rect(iara_rug.grow(-2), Color("74979a"))
	owner.draw_rect(iara_rug.grow(-6), Color("aec2af"), false)
	var nara_rug := Rect2(572, 164, 95, 31)
	owner.draw_rect(nara_rug, Color("835b49"))
	owner.draw_rect(nara_rug.grow(-2), Color("b58a61"))
	for x: int in range(579, 663, 8):
		owner.draw_line(Vector2(x, 168), Vector2(x, 191), Color("c6a56f"))
