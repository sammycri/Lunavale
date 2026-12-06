extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "lunavale_post"
const OWNER := "baltazar"
const EXTERIOR := "town"
const FACADE_ID := "lunavale_post_front"
const FACADE_SOURCE := "res://assets/art/e3_lunavale/lunavale_post_front.geometry.json"
const SILL := Vector2(1368, 670)
const SIGN_ID := "lunavale_post_sign"
const SIGN_FOOT := Vector2(1290, 697)
const APPROACH := [Vector2(1240, 540), Vector2(1248, 627), Vector2(1284, 724), Vector2(1358, 721), SILL]
const DROP_ID := "baltazar_lake_postbox"
const DROP_SOURCE := "res://assets/art/e3_lago_sereno/baltazar_lake_postbox.geometry.json"
const DROP_FOOT := Vector2(640, 533)
const DROP_APPROACH := DROP_FOOT + Vector2(0, 23)
const DROP_TRAIL := [Vector2(550, 493), Vector2(582, 527), DROP_APPROACH]
const DROP_MARKER := "lake_letterbox"
const ENTRY := Vector2(512, 481)
const ROOM := Rect2(294, 224, 436, 320)
const NIGHT_ROOM := Rect2(758, 273, 177, 219)
const NIGHT_DOOR := Rect2(730, 417, 28, 60)
const TRUNK_ID := "baltazar_road_satchel_chest"
const TRUNK_FOOT := Vector2(818, 348)
const BED_FOOT := Vector2(884, 420)
const NIGHT_REST := Vector2(832, 431)
const BEDTIME := 1230.0
const COUNTER_ID := "baltazar_post_counter"
const RACK_ID := "baltazar_mail_cubbies"
const ROOM_ART := {
	COUNTER_ID: "res://assets/art/e3_lunavale/baltazar_post_counter.png",
	RACK_ID: "res://assets/art/e3_lunavale/baltazar_mail_cubbies.png",
	TRUNK_ID: "res://assets/art/e3_lunavale/baltazar_road_satchel_chest.png",
}
const COUNTER_FOOT := Vector2(424, 363)
const RACK_FOOT := Vector2(643, 320)
const POST_STATION := COUNTER_FOOT + Vector2(0, 23)
const DISPATCH_SHIFT := "dispatch"
const SORT_STATION := RACK_FOOT + Vector2(0, 24)
const LEDGER_APPROACH := COUNTER_FOOT + Vector2(52, 28)
const WORK_SURFACES := {POST_STATION: COUNTER_FOOT + Vector2(0, -35)}
const LEDGER_MARKER := "baltazar_post_ledger"
const ACCEPTED := "e3_baltazar_carrying_gaspar_letter"
const POSTED := "e3_baltazar_gaspar_letter_posted"
const ACKNOWLEDGED := "e3_baltazar_gaspar_letter_closed"
const PLAZA_POST := Vector2(1060, 638)
const DELIVERY_DAY := 6
const DELIVERY_START := 570.0
const DELIVERY_END := 840.0
const LAKE_STOP := DROP_APPROACH + Vector2(-46, 0)

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(COUNTER_ID, COUNTER_ID, COUNTER_FOOT, Vector2(154, 70), Rect2(-63, -24, 126, 24)),
		Catalog._prop(RACK_ID, RACK_ID, RACK_FOOT, Vector2(96, 160), Rect2(-39, -21, 78, 21)),
		Catalog._prop("post_window", "window", Vector2(489, 217), Vector2(73, 54), Rect2(), true),
		Catalog._prop(TRUNK_ID, TRUNK_ID, TRUNK_FOOT, Vector2(95, 47), Rect2(-42, -17, 84, 15)),
		Catalog._prop("baltazar_bed", "bed", BED_FOOT, Vector2(64, 96), Rect2(-28, -68, 56, 66)),
		Catalog._prop("post_night_window", "window", Vector2(836, 265), Vector2(58, 51), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM, NIGHT_DOOR, NIGHT_ROOM], "props": props, "obstacles": obstacles,
		"markers": [{"id": LEDGER_MARKER, "pos": LEDGER_APPROACH, "label": "Livro do correio", "kind": "interact"}],
		"outline": PackedVector2Array([
			ROOM.position, Vector2(ROOM.end.x, ROOM.position.y),
			NIGHT_DOOR.position, Vector2(NIGHT_ROOM.position.x, NIGHT_DOOR.position.y),
			NIGHT_ROOM.position, Vector2(NIGHT_ROOM.end.x, NIGHT_ROOM.position.y), NIGHT_ROOM.end,
			Vector2(NIGHT_ROOM.position.x, NIGHT_ROOM.end.y), Vector2(NIGHT_ROOM.position.x, NIGHT_DOOR.end.y),
			Vector2(ROOM.end.x, NIGHT_DOOR.end.y), ROOM.end, Vector2(ROOM.position.x, ROOM.end.y),
		]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar à praça", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("a6937b"), Color("9c8b73"), Color("ac9c82"), Color("9a866e")],
		"wall_color": Color("b0aa90"), "wall_shade": Color("798a89"),
		"wood_color": Color("6a5544"), "void_color": Color("2a3132"),
	}

static func on_delivery(day: int, minutes: float, raining: bool) -> bool:
	return not raining and day % 7 == DELIVERY_DAY and minutes >= DELIVERY_START and minutes < DELIVERY_END

static func destination(minutes: float, raining: bool, day: int = 1) -> Dictionary:
	if on_delivery(day, minutes, raining):
		return {"area": "lake", "key": "lake_delivery", "target": LAKE_STOP, "label": "Conferindo a caixa postal do lago"}
	if minutes < 410.0 or minutes >= BEDTIME:
		return {"area": AREA, "key": "rest", "target": NIGHT_REST, "label": "Recolhendo-se no correio"}
	if raining or minutes < 680.0 or (minutes >= 809.0 and minutes < 1020.0):
		return {"area": AREA, "key": DISPATCH_SHIFT, "target": POST_STATION, "label": "Conferindo endereços no balcão"}
	if minutes < 809.0:
		return {"area": EXTERIOR, "key": "square", "target": PLAZA_POST, "label": "Levando a correspondência da praça"}
	return {"area": AREA, "key": "sort", "target": SORT_STATION, "label": "Separando os envelopes da próxima rota"}

static func draw_details(owner: CanvasItem) -> void:
	var night_mat := Rect2(791, 418, 83, 48)
	owner.draw_rect(night_mat, Color("4f5d55"))
	owner.draw_rect(night_mat.grow(-2), Color("70857b"))
	for y: int in [424, 429, 455, 460]:
		owner.draw_line(Vector2(798, y), Vector2(868, y), Color("b2aa8d"))
	var wall := Rect2(553, 168, 103, 37)
	owner.draw_rect(wall, Color("6f6051"))
	owner.draw_rect(wall.grow(-3), Color("c7bca0"))
	owner.draw_polyline(PackedVector2Array([Vector2(563, 196), Vector2(594, 189),
		Vector2(612, 177), Vector2(643, 182)]), Color("5f857f"), 2.0)
	for at: Vector2 in [Vector2(563, 196), Vector2(612, 177), Vector2(643, 182)]:
		owner.draw_rect(Rect2(at - Vector2(2, 2), Vector2(5, 4)), Color("9f6c57"))
	var runner := Rect2(473, 484, 78, 27)
	owner.draw_rect(runner, Color("5e6156"))
	owner.draw_rect(runner.grow(-2), Color("718684"))
	for y: int in [489, 505]:
		owner.draw_line(Vector2(480, y), Vector2(545, y), Color("c0b397"))
