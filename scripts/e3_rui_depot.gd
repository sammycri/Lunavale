extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "rui_depot"
const OWNER := "rui"
const EXTERIOR := "stone"
const FACADE_ID := "rui_freight_depot"
const FACADE_SOURCE := "res://assets/art/e3_pedra_clara/rui_freight_depot.geometry.json"
const SILL := Vector2(1149, 667)
const SIGN_ID := "rui_depot_sign"
const SIGN_FOOT := Vector2(1086, 733)
const APPROACH := [Vector2(721, 670), Vector2(825, 714), Vector2(1017, 725), Vector2(1130, 711), SILL]
const YARD := [Vector2(1072, 681), Vector2(1232, 668), Vector2(1260, 708), Vector2(1179, 758), Vector2(1078, 747)]
const ENTRY := Vector2(512, 480)
const ROOM := Rect2(288, 224, 448, 320)
const DISPATCH_ID := "rui_dispatch_table"
const CARGO_ID := "rui_seed_crate_pallet"
const ROOM_ART := {
	DISPATCH_ID: "res://assets/art/e3_pedra_clara/rui_dispatch_table.png",
	CARGO_ID: "res://assets/art/e3_pedra_clara/rui_seed_crate_pallet.png",
}
const DESK_FOOT := Vector2(414, 345)
const PALLET_FOOT := Vector2(626, 359)
const DISPATCH_STATION := DESK_FOOT + Vector2(0, 22)
const DISPATCH_SHIFT := "dispatch"
const TIE_STATION := PALLET_FOOT + Vector2(23, 21)
const BOARD_APPROACH := DESK_FOOT + Vector2(52, 28)
const PALLET_APPROACH := PALLET_FOOT + Vector2(-34, 28)
const ROAD_POST := Vector2(833, 894)
const WORK_SURFACES := {DISPATCH_STATION: DESK_FOOT + Vector2(0, -34), TIE_STATION: PALLET_FOOT + Vector2(18, -31)}
const BOARD_MARKER := "rui_dispatch_board"
const PICKUP_MARKER := "rui_collect_seeds"
const PICKED_UP := "e3_rui_carried_seed_crate"
const DELIVERY_RECEIPT := "story:e3:rui_seed_crate"
const FARE := 85

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(DISPATCH_ID, DISPATCH_ID, DESK_FOOT, Vector2(132, 75), Rect2(-55, -24, 110, 24)),
		Catalog._prop(CARGO_ID, CARGO_ID, PALLET_FOOT, Vector2(111, 112), Rect2(-48, -36, 96, 36)),
		Catalog._prop("rui_window", "window", Vector2(539, 215), Vector2(68, 52), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM], "props": props, "obstacles": obstacles,
		"markers": [
			{"id": BOARD_MARKER, "pos": BOARD_APPROACH, "label": "Livro de fretes", "kind": "interact"},
			{"id": PICKUP_MARKER, "pos": PALLET_APPROACH, "label": "Encomenda de Nilo", "kind": "interact"},
		],
		"outline": PackedVector2Array([ROOM.position, Vector2(ROOM.end.x, ROOM.position.y),
			ROOM.end, Vector2(ROOM.position.x, ROOM.end.y)]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar a Pedra Clara", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("99907d"), Color("9f9681"), Color("918775"), Color("a99d87")],
		"wall_color": Color("a3ada8"), "wall_shade": Color("6e8386"),
		"wood_color": Color("58564b"), "void_color": Color("252e30"),
	}

static func destination(minutes: float, raining: bool) -> Dictionary:
	if raining or minutes < 550.0 or (minutes >= 770.0 and minutes < 1040.0):
		return {"area": AREA, "key": DISPATCH_SHIFT, "target": DISPATCH_STATION, "label": "Conferindo as etiquetas do frete"}
	if minutes < 770.0:
		return {"area": EXTERIOR, "key": "road", "target": ROAD_POST, "label": "Conferindo a estrada das carroças"}
	return {"area": AREA, "key": "tie", "target": TIE_STATION, "label": "Amarrando as últimas caixas"}

static func draw_details(owner: CanvasItem) -> void:
	var side := Rect2(309, 248, 400, 211)
	for y: int in range(int(side.position.y), int(side.end.y), 24):
		for x: int in range(int(side.position.x) + (y % 3) * 11, int(side.end.x), 51):
			owner.draw_rect(Rect2(x, y, 34, 2), Color(0.27, 0.30, 0.30, 0.18))
	var chart := Rect2(319, 174, 84, 29)
	owner.draw_rect(chart, Color("6f6c5e"))
	owner.draw_rect(chart.grow(-2), Color("c9bd96"))
	owner.draw_polyline(PackedVector2Array([Vector2(326, 197), Vector2(340, 189),
		Vector2(367, 191), Vector2(384, 180), Vector2(396, 180)]), Color("6b847e"), 2.0)
	var freight_pad := Rect2(570, 328, 114, 40)
	owner.draw_rect(freight_pad, Color("736b5d"))
	for x: int in range(574, 683, 12):
		owner.draw_line(Vector2(x, 332), Vector2(x, 365), Color("8a8171"), 1.0)
