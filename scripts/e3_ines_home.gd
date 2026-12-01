extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "ines_home"
const EXTERIOR := "grove"
const FACADE_ID := "ines_cottage_front"
const FACADE_SOURCE := "res://assets/art/e3_verdelume/ines_cottage_front.geometry.json"
const SILL := Vector2(1350, 468)
const SIGN_ID := "ines_home_sign"
const SIGN_FOOT := Vector2(1408, 523)
const APPROACH := [Vector2(1384, 544), Vector2(1350, 515), SILL]
const PORCH := Vector2(1402, 482)
const ENTRY := Vector2(512, 479)
const ROOM := Rect2(294, 224, 436, 320)
const CHEST_ID := "ines_collecting_chest"
const ROOM_ART := {CHEST_ID: "res://assets/art/e3_verdelume/ines_collecting_chest.png"}
const CHEST_FOOT := Vector2(605, 339)
const BED_FOOT := Vector2(379, 399)
const REST := Vector2(429, 414)
const PORCH_TIME := 1160.0
const BEDTIME := 1210.0

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop("ines_specimen_rack", "ines_specimen_rack", Vector2(383, 258), Vector2(96, 68), Rect2(-39, -21, 78, 20)),
		Catalog._prop(CHEST_ID, CHEST_ID, CHEST_FOOT, Vector2(96, 72), Rect2(-41, -18, 82, 15)),
		Catalog._prop("ines_bed", "bed", BED_FOOT, Vector2(67, 101), Rect2(-30, -72, 60, 70)),
		Catalog._prop("ines_window", "window", Vector2(518, 216), Vector2(72, 54), Rect2(), true),
		Catalog._prop("ines_stool", "ines_field_stool", Vector2(659, 364), Vector2(37, 36), Rect2(-15, -13, 30, 12)),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM], "props": props, "obstacles": obstacles, "markers": [],
		"outline": PackedVector2Array([ROOM.position, Vector2(ROOM.end.x, ROOM.position.y), ROOM.end,
			Vector2(ROOM.position.x, ROOM.end.y)]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar a Verdelume", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("a68b65"), Color("aa916f"), Color("9f8561"), Color("a98d67")],
		"wall_color": Color("c8bd9d"), "wall_shade": Color("919272"),
		"wood_color": Color("645b45"), "void_color": Color("263027"),
	}

static func draw_details(owner: CanvasItem) -> void:
	var mat := Rect2(466, 421, 99, 59)
	owner.draw_rect(mat, Color("594d45"))
	owner.draw_rect(mat.grow(-2), Color("706276"))
	for y: int in [427, 433, 467, 473]:
		owner.draw_line(Vector2(472, y), Vector2(559, y), Color("be9e83"))
	for x: int in range(476, 560, 10):
		owner.draw_line(Vector2(x, 442), Vector2(x + 5, 450), Color("9b6855"))
		owner.draw_line(Vector2(x + 5, 450), Vector2(x, 458), Color("9b6855"))

