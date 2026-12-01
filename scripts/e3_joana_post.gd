extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "joana_post"
const OWNER := "joana"
const EXTERIOR := "marsh"
const FACADE_ID := "joana_wayside_post"
const FACADE_SOURCE := "res://assets/art/e3_brejo_manso/joana_wayside_post.geometry.json"
const SILL := Vector2(1024, 419)
const SIGN_ID := "joana_post_sign"
const SIGN_FOOT := Vector2(949, 465)
const APPROACH := [Vector2(1024, 490), SILL]
const ENTRY := Vector2(512, 480)
const ROOM := Rect2(296, 224, 432, 320)
const HOME := Rect2(104, 280, 164, 190)
const HOME_DOOR := Rect2(268, 381, 28, 67)
const BED_FOOT := Vector2(150, 406)
const TEA_FOOT := Vector2(219, 352)
const HOME_STATION := Vector2(218, 420)
const BEDTIME := 1205.0
const TEA_ID := "joana_tea_sideboard"
const RACK_ID := "joana_herb_station"
const SEAT_ID := "joana_rest_settle"
const ROOM_ART := {
	RACK_ID: "res://assets/art/e3_brejo_manso/joana_herb_station.png",
	SEAT_ID: "res://assets/art/e3_brejo_manso/joana_rest_settle.png",
	TEA_ID: "res://assets/art/e3_brejo_manso/joana_tea_sideboard.png",
}
const RACK_FOOT := Vector2(417, 352)
const SEAT_FOOT := Vector2(635, 326)
const SORTING := RACK_FOOT + Vector2(0, 23)
const REST := SEAT_FOOT + Vector2(0, 16)
const STOCK_APPROACH := RACK_FOOT + Vector2(-42, 30)
const STOCK_MARKER := "joana_herb_inventory"
const REQUEST_ID := "s10"
const SORT_SHIFT := "sort"
const REQUEST_LINES := {
	"offered": "O varal está quase vazio. Quer separar cinco ervas da terra firme ao sul da passarela para o posto?",
	"accepted": "Quando trouxer as cinco ervas, deixe-as comigo. Aqui na bancada tenho onde estender as folhas.",
	"ready": "Já dá para sentir o cheiro das suas ervas. Quer me entregar os cinco ramos agora?",
	"completed": "As folhas secaram no varal. Separei as mais cheirosas para o caldo de Dora.",
}
const VISIT := Vector2(1142, 506)
const WORK_SURFACES := {SORTING: RACK_FOOT + Vector2(0, -38)}

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(RACK_ID, RACK_ID, RACK_FOOT, Vector2(124, 102), Rect2(-51, -27, 102, 27)),
		Catalog._prop(SEAT_ID, SEAT_ID, SEAT_FOOT, Vector2(127, 74), Rect2(-54, -27, 108, 27)),
		Catalog._prop("joana_window", "window", Vector2(632, 216), Vector2(80, 55), Rect2(), true),
		Catalog._prop("joana_bed", "bed", BED_FOOT, Vector2(63, 92), Rect2(-28, -65, 56, 63)),
		Catalog._prop(TEA_ID, TEA_ID, TEA_FOOT, Vector2(91, 70), Rect2(-39, -18, 78, 15)),
		Catalog._prop("joana_home_window", "window", Vector2(175, 272), Vector2(57, 51), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM, HOME_DOOR, HOME], "props": props, "obstacles": obstacles,
		"markers": [{"id": STOCK_MARKER, "pos": STOCK_APPROACH, "label": "Caderno do posto", "kind": "interact"}],
		"outline": PackedVector2Array([
			ROOM.position, Vector2(ROOM.end.x, ROOM.position.y), ROOM.end, Vector2(ROOM.position.x, ROOM.end.y),
			HOME_DOOR.end, Vector2(HOME.end.x, HOME_DOOR.end.y), HOME.end, Vector2(HOME.position.x, HOME.end.y),
			HOME.position, Vector2(HOME.end.x, HOME.position.y), HOME_DOOR.position,
			Vector2(ROOM.position.x, HOME_DOOR.position.y),
		]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar ao Brejo Manso", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("ae9a7b"), Color("a79476"), Color("a18e71"), Color("b09b7c")],
		"wall_color": Color("c4bf9d"), "wall_shade": Color("7e9885"),
		"wood_color": Color("625841"), "void_color": Color("27322a"),
	}

static func destination(minutes: float, raining: bool) -> Dictionary:
	if minutes < 410.0 or minutes >= BEDTIME:
		return {"area": AREA, "key": "home", "target": HOME_STATION, "label": "Recolhendo-se no quarto"}
	if raining or minutes < 674.0 or (minutes >= 815.0 and minutes < 1060.0):
		return {"area": AREA, "key": SORT_SHIFT, "target": SORTING, "label": "Separando ervas no posto"}
	if minutes < 815.0:
		return {"area": EXTERIOR, "key": "visit", "target": VISIT, "label": "Passando pela Casa das Marés"}
	return {"area": AREA, "key": "rest", "target": REST, "label": "Fazendo uma pausa junto à janela"}

static func draw_details(owner: CanvasItem) -> void:
	var trim := Rect2(ROOM.position + Vector2(5, -20), Vector2(ROOM.size.x - 10, 13))
	owner.draw_rect(trim, Color("748b7b"))
	owner.draw_rect(Rect2(trim.position, Vector2(trim.size.x, 3)), Color("8fa38f"))
	var mat := Rect2(565, 291, 136, 94)
	owner.draw_rect(mat, Color("645a4d"))
	owner.draw_rect(mat.grow(-3), Color("8d7158"))
	for y: int in [298, 302, 374, 378]:
		owner.draw_line(Vector2(570, y), Vector2(696, y), Color("c9ac81"), 2)
	for x: int in range(577, 695, 14):
		var center := Vector2(x, 363)
		owner.draw_line(center - Vector2(3, 0), center + Vector2(3, 0), Color("bb916d"))
		owner.draw_line(center - Vector2(0, 3), center + Vector2(0, 3), Color("bb916d"))
	var notice := Rect2(460, 170, 66, 36)
	owner.draw_rect(notice, Color("786b4e"))
	owner.draw_rect(notice.grow(-2), Color("c5b98b"))
	for page: Rect2 in [Rect2(468, 175, 15, 23), Rect2(489, 181, 13, 20), Rect2(506, 174, 12, 20)]:
		owner.draw_rect(page, Color("dbd2ad"))
		owner.draw_rect(Rect2(page.get_center().x - 1, page.position.y + 1, 2, 2), Color("866f4a"))
	var bedside := Rect2(134, 412, 110, 42)
	owner.draw_rect(bedside, Color("6e5d4f"))
	owner.draw_rect(bedside.grow(-2), Color("a18a68"))
	for x: int in range(140, 239, 7):
		owner.draw_line(Vector2(x, 418), Vector2(x, 447), Color("b3a17b"))
	owner.draw_rect(bedside.grow(-7), Color("655f4c"), false)
