extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "rony_shelter"
const OWNER := "rony"
const EXTERIOR := "marsh"
const FACADE_ID := "marsh_warden_shelter"
const FACADE_SOURCE := "res://assets/art/e2_route/marsh_warden_shelter.geometry.json"
const SILL := Vector2(449, 389)
const ENTRY := Vector2(512, 454)
const ROOM := Rect2(336, 224, 352, 288)
const TABLE_ID := "rony_patrol_table"
const CLOAK_ID := "rony_cloak_stand"
const COT_ID := "rony_patrol_cot"
const ROOM_ART := {
	TABLE_ID: "res://assets/art/e3_brejo_manso/rony_patrol_table.png",
	CLOAK_ID: "res://assets/art/e3_brejo_manso/rony_cloak_stand.png",
	COT_ID: "res://assets/art/e3_brejo_manso/rony_patrol_cot.png",
}
const TABLE_FOOT := Vector2(565, 373)
const LOG_STATION := Vector2(511, 355)
const LOG_PAGE := Vector2(527, 326)
const WORK_SURFACES := {LOG_STATION: LOG_PAGE}
const REST_STATION := Vector2(422, 323)
const FIRST_POST := Vector2(713, 465)
const SECOND_POST := Vector2(839, 548)
const PAUSE := Vector2(742, 569)
const SIGN_ID := "rony_shelter_sign"
const SIGN_FOOT := Vector2(355, 515)
const FLOOR: Array[Color] = [Color("967b55"), Color("a2845c"), Color("906f4f"), Color("9d8057")]

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(TABLE_ID, TABLE_ID, TABLE_FOOT, Vector2(96, 89), Rect2(-42, -32, 84, 32)),
		Catalog._prop(CLOAK_ID, CLOAK_ID, Vector2(629, 291), Vector2(51, 97), Rect2(-16, -14, 34, 14)),
		Catalog._prop(COT_ID, COT_ID, Vector2(384, 322), Vector2(55, 95), Rect2(-23, -71, 46, 71)),
		Catalog._prop("marsh_window", "window", Vector2(501, 217), Vector2(66, 51), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM], "props": props, "obstacles": obstacles, "markers": [],
		"outline": PackedVector2Array([ROOM.position, Vector2(ROOM.end.x, ROOM.position.y),
			ROOM.end, Vector2(ROOM.position.x, ROOM.end.y)]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar à passarela", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0, "floor_palette": FLOOR,
		"wall_color": Color("a79872"), "wall_shade": Color("6d7a61"),
		"wood_color": Color("65543c"), "void_color": Color("1b2823"),
	}

static func destination(minutes: float, raining: bool) -> Dictionary:
	if minutes < 415.0 or minutes >= 1160.0:
		return _task(AREA, "rest", REST_STATION, "Preparando o descanso")
	if raining or minutes >= 1030.0:
		return _task(AREA, "log", LOG_STATION, "Anotando o estado das passarelas")
	if minutes < 680.0:
		var phase := posmod(floori(minutes / 13.0), 2)
		return _task(EXTERIOR, "patrol:%d" % phase, FIRST_POST if phase == 0 else SECOND_POST, "Patrulhando o brejo")
	if minutes < 776.0:
		return _task(EXTERIOR, "break", PAUSE, "Descansando perto das passarelas")
	return _task(EXTERIOR, "check", SECOND_POST, "Conferindo as passarelas")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem) -> void:
	var wall := Rect2(ROOM.position + Vector2(0, -56), Vector2(ROOM.size.x, 48))
	for x: int in range(int(wall.position.x) + 4, int(wall.end.x), 13):
		var tint := Color("9b8a66") if x % 3 == 0 else Color("9f926f")
		owner.draw_rect(Rect2(x, wall.position.y + 3, 10, wall.size.y - 5), tint)
	var rug := Rect2(468, 416, 88, 58)
	owner.draw_rect(rug, Color("56594b"))
	owner.draw_rect(rug.grow(-2), Color("776a4d"))
	for y: int in range(421, 474, 6):
		owner.draw_line(Vector2(473, y), Vector2(550, y), Color("8a7753"))
	for x: int in range(474, 550, 7):
		owner.draw_line(Vector2(x, 414), Vector2(x, 416), Color("b29768"))
	var boots := Vector2(609, 453)
	for offset: Vector2 in [Vector2.ZERO, Vector2(12, 2)]:
		var at := boots + offset
		owner.draw_rect(Rect2(at, Vector2(7, 9)), Color("514638"))
		owner.draw_rect(Rect2(at + Vector2(-2, 7), Vector2(10, 4)), Color("5e4e3b"))
