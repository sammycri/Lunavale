extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AmeliaHome := preload("res://scripts/e3_amelia_home.gd")
const FieldExhibits := preload("res://scripts/e4_field_exhibits.gd")
const AREA := "amelia_archive"
const OWNER := "amelia"
const EXTERIOR := "town"
const FACADE_ID := "amelia_archive_front"
const FACADE_SOURCE := "res://assets/art/e3_lunavale/amelia_archive_front.geometry.json"
const SILL := Vector2(499, 767)
const SIGN_ID := "amelia_archive_sign"
const SIGN_FOOT := Vector2(577, 812)
const APPROACH := [Vector2(555, 658), Vector2(557, 740), Vector2(542, 798), Vector2(499, 810), SILL]
const ENTRY := Vector2(512, 475)
const ROOM := Rect2(304, 224, 416, 320)
const DESK_ID := "amelia_reading_desk"
const SHELF_ID := "amelia_record_shelf"
const ROOM_ART := {
	DESK_ID: "res://assets/art/e3_lunavale/amelia_reading_desk.png",
	SHELF_ID: "res://assets/art/e3_lunavale/amelia_record_shelf.png",
}
const DESK_FOOT := Vector2(440, 367)
const SHELF_FOOT := Vector2(641, 300)
const RECORDS_MARKER := "amelia_records"
const RECORDS_APPROACH := DESK_FOOT + Vector2(-19, 24)
const READING_STATION := DESK_FOOT + Vector2(85, 4)
const READING_SHIFT := "reading"
const READING_GREETING := "Estou conferindo os nomes da ata antiga. Quer ler o que encontramos sobre o poço da praça?"
const WORK_SURFACES := {READING_STATION: DESK_FOOT + Vector2(36, -45)}
const SHELF_STATION := SHELF_FOOT + Vector2(0, 27)
const SQUARE_BENCH := Vector2(645, 633)
const PORCH := SILL + Vector2(53, 35)
const BEDTIME := 1200.0

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(DESK_ID, DESK_ID, DESK_FOOT, Vector2(148, 65), Rect2(-65, -26, 130, 26)),
		Catalog._prop(SHELF_ID, SHELF_ID, SHELF_FOOT, Vector2(92, 119), Rect2(-39, -19, 78, 19)),
		Catalog._prop("archive_window", "window", Vector2(457, 216), Vector2(75, 56), Rect2(), true),
		Catalog._prop("archive_reading_chair", "chair", Vector2(352, 477), Vector2(49, 54), Rect2(-19, -14, 38, 14)),
		Catalog._prop(FieldExhibits.MARKER, FieldExhibits.MARKER, FieldExhibits.APPROACH - Vector2(0, 9),
			Vector2(92, 41), Rect2(-46, -11, 92, 11)),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM], "props": props, "obstacles": obstacles,
		"markers": [{"id": RECORDS_MARKER, "pos": RECORDS_APPROACH, "label": "Livro de registros", "kind": "interact"},
			{"id":FieldExhibits.MARKER, "pos":FieldExhibits.APPROACH, "label":"Vitrine do vale", "kind":"interact", "scene_landmark":true}],
		"outline": PackedVector2Array([ROOM.position, Vector2(ROOM.end.x, ROOM.position.y), ROOM.end,
			Vector2(ROOM.position.x, ROOM.end.y)]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar à praça", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("927e62"), Color("9e8769"), Color("a88d6f"), Color("987d60")],
		"wall_color": Color("bdb494"), "wall_shade": Color("827766"),
		"wood_color": Color("5c544d"), "void_color": Color("252923"),
	}

static func destination(minutes: float, raining: bool) -> Dictionary:
	if minutes < 420.0 or minutes >= BEDTIME:
		return _task(AmeliaHome.AREA, "rest", AmeliaHome.REST, "Recolhendo-se em casa")
	if minutes < 460.0 or minutes >= 1155.0:
		return _task(AREA, "sorting", SHELF_STATION, "Guardando os livros antigos")
	if raining or minutes < 715.0 or (minutes >= 810.0 and minutes < 1040.0):
		return _task(AREA, READING_SHIFT, READING_STATION, "Conferindo os registros de Lunavale")
	if minutes < 810.0:
		return _task(EXTERIOR, "break", SQUARE_BENCH, "Lendo na praça")
	return _task(EXTERIOR, "porch", PORCH, "Tomando ar na frente do arquivo")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem) -> void:
	# The slate below the desk protects the old wooden floor from ink.
	var tiles := Rect2(353, 227, 178, 149)
	owner.draw_rect(tiles, Color("675d55"))
	for row: int in range(7):
		for column: int in range(9):
			var at := tiles.position + Vector2(column * 20, row * 22)
			var tile := Rect2(at, Vector2(19, 21)).intersection(tiles)
			owner.draw_rect(tile, Color("888276") if (row + column) % 2 == 0 else Color("958879"))
	var runner := Rect2(468, 462, 88, 44)
	owner.draw_rect(runner, Color("63534c"))
	owner.draw_rect(runner.grow(-3), Color("827565"))
	for y: int in [467, 498]:
		owner.draw_line(Vector2(474, y), Vector2(549, y), Color("be9e76"))
	for x: int in range(478, 547, 11):
		var middle := Vector2(x, 482)
		owner.draw_line(middle + Vector2(-3, 3), middle + Vector2(0, -4), Color("c3a887"))
		owner.draw_line(middle + Vector2(0, -4), middle + Vector2(3, 3), Color("c3a887"))
