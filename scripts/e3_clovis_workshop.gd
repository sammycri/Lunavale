extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "clovis_workshop"
const OWNER := "clovis"
const EXTERIOR := "stone"
const FACADE_ID := "clovis_repair_front"
const FACADE_SOURCE := "res://assets/art/e3_pedra_clara/clovis_repair_front.geometry.json"
const SILL := Vector2(691, 392)
const SIGN_ID := "clovis_repair_sign"
const SIGN_FOOT := Vector2(643, 465)
const APPROACH := [Vector2(755, 524), Vector2(699, 473), Vector2(691, 430), SILL]
const ENTRY := Vector2(512, 480)
const ROOM := Rect2(284, 224, 456, 320)
const BENCH_ID := "clovis_repair_cradle"
const RACK_ID := "clovis_instrument_rack"
const ROOM_ART := {
	BENCH_ID: "res://assets/art/e3_pedra_clara/clovis_repair_cradle.png",
	RACK_ID: "res://assets/art/e3_pedra_clara/clovis_instrument_rack.png",
}
const BENCH_FOOT := Vector2(449, 351)
const RACK_FOOT := Vector2(650, 310)
const BENCH_APPROACH := BENCH_FOOT + Vector2(-10, 26)
const DORMANT_STATION := BENCH_FOOT + Vector2(96, 5)
const ACTIVE_STATION := Vector2(622, 396)
const INSPECTION_STATION := Vector2(539, 414)
const BENCH_MARKER := "clovis_repair_bench"
const WORK_SURFACES := {}
const GATE_FLAG := "boss8"

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(BENCH_ID, BENCH_ID, BENCH_FOOT, Vector2(151, 76), Rect2(-56, -22, 112, 13)),
		Catalog._prop(RACK_ID, RACK_ID, RACK_FOOT, Vector2(96, 79), Rect2(-42, -18, 84, 15)),
		Catalog._prop("clovis_window", "window", Vector2(470, 217), Vector2(72, 53), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM], "props": props, "obstacles": obstacles,
		"markers": [{"id": BENCH_MARKER, "pos": BENCH_APPROACH, "label": "Bancada de reparo", "kind": "interact"}],
		"outline": PackedVector2Array([ROOM.position, Vector2(ROOM.end.x, ROOM.position.y),
			ROOM.end, Vector2(ROOM.position.x, ROOM.end.y)]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar a Pedra Clara", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("909084"), Color("9a9789"), Color("8e8e81"), Color("a09b87")],
		"wall_color": Color("a5aaa1"), "wall_shade": Color("758984"),
		"wood_color": Color("665a4d"), "void_color": Color("252f33"),
	}

static func destination(minutes: float, awakened: bool) -> Dictionary:
	if not awakened:
		return {"area": AREA, "key": "dormant", "target": DORMANT_STATION, "label": "Imóvel junto à bancada"}
	if minutes < 410.0 or minutes >= 1205.0:
		return {"area": AREA, "key": "recharge", "target": DORMANT_STATION, "label": "Recarregando junto à bancada"}
	if minutes >= 660.0 and minutes < 906.0:
		return {"area": AREA, "key": "inspection", "target": INSPECTION_STATION, "label": "Observando os instrumentos"}
	return {"area": AREA, "key": "awake", "target": ACTIVE_STATION, "label": "Observando o que muda na oficina"}

static func draw_details(owner: CanvasItem, awakened: bool) -> void:
	var mat := Rect2(374, 338, 153, 65)
	owner.draw_rect(mat, Color("546262"))
	owner.draw_rect(mat.grow(-3), Color("687d7b"))
	for y: int in [344, 348, 394, 398]:
		owner.draw_line(Vector2(380, y), Vector2(520, y), Color("a1a592"))
	var gauge := Rect2(560, 171, 48, 30)
	owner.draw_rect(gauge, Color("564b42"))
	owner.draw_rect(gauge.grow(-2), Color("9e886a"))
	owner.draw_rect(Rect2(566, 177, 35, 15), Color("394e4c"))
	owner.draw_polyline(PackedVector2Array([Vector2(571, 186), Vector2(578, 186), Vector2(584, 181),
		Vector2(589, 188), Vector2(596, 184)]), Color("79c5b5") if awakened else Color("667970"), 2.0)
	owner.draw_rect(Rect2(602, 196, 3, 3), Color("8ee2cf") if awakened else Color("9e6f52"))
