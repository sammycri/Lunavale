extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "quarry_boarding_house"
const EXTERIOR := "stone"
const FACADE_ID := "quarry_boarding_front"
const FACADE_SOURCE := "res://assets/art/e3_pedra_clara/quarry_boarding_front.geometry.json"
const SILL := Vector2(570, 929)
const SIGN_ID := "quarry_boarding_sign"
const SIGN_FOOT := Vector2(676, 966)
const APPROACH := [Vector2(791, 928), Vector2(708, 960), Vector2(576, 960), SILL]
const ENTRY := Vector2(512, 496)
const ROOM := Rect2(272, 224, 480, 336)
const TABLE_ID := "quarry_boarding_table"
const BED_ID := "quarry_boarding_bed"
const ROOM_ART := {
	TABLE_ID: "res://assets/art/e3_pedra_clara/quarry_boarding_table.png",
	BED_ID: "res://assets/art/e3_pedra_clara/quarry_boarding_bed.png",
}
const TABLE_FOOT := Vector2(514, 388)
const CARD_SEATS := {"otavio": Vector2(493, 416), "rui": Vector2(539, 416)}
const GUEST_BED := Vector2(354, 487)
const GUEST_APPROACH := Vector2(409, 474)
const RUI_BED := Vector2(662, 326)
const OTAVIO_BED := Vector2(366, 326)
const RUI_QUARTERS := RUI_BED + Vector2(-52, 3)
const OTAVIO_QUARTERS := OTAVIO_BED + Vector2(52, 3)
const RUI_NIGHT := 1130.0
const OTAVIO_NIGHT := 1155.0

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(TABLE_ID, TABLE_ID, TABLE_FOOT, Vector2(160, 79), Rect2(-68, -29, 136, 29)),
		Catalog._prop("rui_bed", BED_ID, RUI_BED, Vector2(66, 128), Rect2(-26, -86, 52, 86)),
		Catalog._prop("otavio_bed", BED_ID, OTAVIO_BED, Vector2(66, 128), Rect2(-26, -86, 52, 86)),
		Catalog._prop("guest_bed", BED_ID, GUEST_BED, Vector2(66, 128), Rect2(-26, -86, 52, 86)),
		Catalog._prop("boarding_window", "window", Vector2(511, 219), Vector2(74, 51), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM], "props": props, "obstacles": obstacles,
		"markers": [{"id": "bed", "pos": GUEST_APPROACH, "label": "Cama de hóspedes", "kind": "interact"}],
		"outline": PackedVector2Array([ROOM.position, Vector2(ROOM.end.x, ROOM.position.y),
			ROOM.end, Vector2(ROOM.position.x, ROOM.end.y)]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar a Pedra Clara", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("9f8e72"), Color("a49577"), Color("a38e6f"), Color("97866b")],
		"wall_color": Color("b2a381"), "wall_shade": Color("7e8a7f"),
		"wood_color": Color("665038"), "void_color": Color("292b26"),
	}

static func destination(id: String) -> Dictionary:
	var quarters := RUI_QUARTERS if id == "rui" else OTAVIO_QUARTERS
	return {"area": AREA, "key": "quarters", "target": quarters, "label": "Recolhendo-se na pensão"}

static func draw_cards(owner: CanvasItem, resident: String, phase: float) -> void:
	var hand := TABLE_FOOT + Vector2(-53 if resident == "otavio" else 60, -42)
	for index: int in range(2):
		var at := hand + Vector2(6 * index, 2 * index)
		if index == 1 and phase > 0.90 and phase < 1.25:
			at += Vector2(2 if resident == "otavio" else -2, -3)
		owner.draw_rect(Rect2(at + Vector2(1, 1), Vector2(5, 7)), Color("635048"))
		owner.draw_rect(Rect2(at, Vector2(5, 7)), Color("e7d7ac"))
		owner.draw_rect(Rect2(at + Vector2(2, 2), Vector2(2, 3)),
			Color("80504b") if resident == "otavio" else Color("536660"))

static func draw_details(owner: CanvasItem) -> void:
	var rug := Rect2(432, 299, 166, 113)
	owner.draw_rect(rug, Color("68695c"))
	owner.draw_rect(rug.grow(-3), Color("718076"))
	for y: int in range(306, 405, 16):
		owner.draw_line(Vector2(439, y), Vector2(591, y), Color("859081"))
	for x: int in range(437, 596, 8):
		owner.draw_line(Vector2(x, 408), Vector2(x, 414), Color("999885"))
	for at: Vector2 in [Vector2(365, 177), Vector2(661, 177)]:
		var plaque := Rect2(at - Vector2(15, 0), Vector2(31, 16))
		owner.draw_rect(plaque, Color("735943"))
		owner.draw_rect(plaque.grow(-2), Color("ab9270"))
		owner.draw_line(at + Vector2(-8, 7), at + Vector2(8, 7), Color("785b41"))
	var mat := Rect2(473, 510, 78, 16)
	owner.draw_rect(mat, Color("74674e"))
	for x: int in range(480, 549, 5):
		owner.draw_line(Vector2(x, 513), Vector2(x - 3, 523), Color("90846a"))
