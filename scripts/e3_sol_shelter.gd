extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "sol_shelter"
const OWNER := "sol"
const EXTERIOR := "forest"
const FACADE_ID := "sol_cartography_front"
const FACADE_SOURCE := "res://assets/art/e3_bosque/sol_cartography_front.geometry.json"
const SILL := Vector2(771, 714)
const SIGN_ID := "sol_shelter_post"
const SIGN_FOOT := Vector2(829, 766)
const APPROACH := [Vector2(608, 574), Vector2(604, 638), Vector2(640, 740), Vector2(760, 751), SILL]
const ENTRY := Vector2(512, 480)
const ROOM := Rect2(294, 224, 436, 320)
const GUEST_ROOM := Rect2(101, 275, 165, 210)
const GUEST_DOOR := Rect2(266, 411, 28, 62)
const TRUNK_ID := "sol_travel_chest"
const TRUNK_FOOT := Vector2(215, 345)
const BED_FOOT := Vector2(145, 416)
const GUEST_REST := Vector2(204, 426)
const BEDTIME := 1220.0
const DESK_ID := "sol_cartography_desk"
const RACK_ID := "sol_drying_rack"
const ROOM_ART := {
	DESK_ID: "res://assets/art/e3_bosque/sol_cartography_desk.png",
	RACK_ID: "res://assets/art/e3_bosque/sol_drying_rack.png",
	TRUNK_ID: "res://assets/art/e3_bosque/sol_travel_chest.png",
}
const DESK_FOOT := Vector2(418, 359)
const RACK_FOOT := Vector2(638, 310)
const DESK_STATION := DESK_FOOT + Vector2(0, 22)
const CARTOGRAPHY_SHIFT := "cartography"
const RACK_STATION := RACK_FOOT + Vector2(-4, 22)
const MAP_APPROACH := DESK_FOOT + Vector2(48, 26)
const WORK_SURFACES := {DESK_STATION: DESK_FOOT + Vector2(-4, -36)}
const MAP_MARKER := "sol_survey_desk"
const SURVEY_STARTED := "e3_sol_survey_started"
const CHART_READY := "e3_sol_chart_revised"
const FIELD_STATION := Vector2(791, 573)
const FIELD_VISIT_DAY := 5
const FIELD_VISIT_START := 540.0
const FIELD_VISIT_END := 855.0
const LAKE_SURVEY := Vector2(890, 670)
const SURVEY_MARKS := {
	"sol_fork_survey": {"pos": Vector2(733, 525), "label": "Marco da Figueira",
		"line": "Da figueira, o caminho ao norte passa por um arco antes de chegar a Lunavale."},
	"sol_west_survey": {"pos": Vector2(586, 623), "label": "Marco da trilha oeste",
		"line": "A trilha principal segue a oeste para Verdelume. O ramal ao sul chega ao abrigo de Sol."},
}

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(DESK_ID, DESK_ID, DESK_FOOT, Vector2(144, 97), Rect2(-60, -24, 120, 24)),
		Catalog._prop(RACK_ID, RACK_ID, RACK_FOOT, Vector2(87, 106), Rect2(-35, -19, 70, 19)),
		Catalog._prop("sol_forest_window", "window", Vector2(555, 218), Vector2(72, 54), Rect2(), true),
		Catalog._prop(TRUNK_ID, TRUNK_ID, TRUNK_FOOT, Vector2(91, 54), Rect2(-40, -18, 80, 16)),
		Catalog._prop("sol_guest_bed", "bed", BED_FOOT, Vector2(64, 94), Rect2(-28, -67, 56, 65)),
		Catalog._prop("sol_guest_window", "window", Vector2(181, 267), Vector2(58, 52), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM, GUEST_DOOR, GUEST_ROOM], "props": props, "obstacles": obstacles,
		"markers": [{"id": MAP_MARKER, "pos": MAP_APPROACH, "label": "Carta de Sol", "kind": "interact"}],
		"outline": PackedVector2Array([
			ROOM.position, Vector2(ROOM.end.x, ROOM.position.y), ROOM.end, Vector2(ROOM.position.x, ROOM.end.y),
			GUEST_DOOR.end, Vector2(GUEST_ROOM.end.x, GUEST_DOOR.end.y), GUEST_ROOM.end,
			Vector2(GUEST_ROOM.position.x, GUEST_ROOM.end.y), GUEST_ROOM.position,
			Vector2(GUEST_ROOM.end.x, GUEST_ROOM.position.y), GUEST_DOOR.position,
			Vector2(ROOM.position.x, GUEST_DOOR.position.y),
		]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar ao Bosque", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("a08d70"), Color("96866b"), Color("a18f77"), Color("8f8065")],
		"wall_color": Color("aaa88b"), "wall_shade": Color("748a80"),
		"wood_color": Color("625140"), "void_color": Color("25342d"),
	}

static func destination(minutes: float, raining: bool, day: int = 1) -> Dictionary:
	if not raining and day % 7 == FIELD_VISIT_DAY and minutes >= FIELD_VISIT_START and minutes < FIELD_VISIT_END:
		return {"area": "lake", "key": "lake_survey", "target": LAKE_SURVEY, "label": "Conferindo no mapa o caminho do píer"}
	if minutes < 410.0 or minutes >= BEDTIME:
		return {"area": AREA, "key": "guest", "target": GUEST_REST, "label": "Recolhendo-se no quarto de hóspedes"}
	if raining or minutes < 667.0 or (minutes >= 806.0 and minutes < 1060.0):
		return {"area": AREA, "key": CARTOGRAPHY_SHIFT, "target": DESK_STATION, "label": "Revendo a carta do Bosque"}
	if minutes < 806.0:
		return {"area": EXTERIOR, "key": "survey", "target": FIELD_STATION, "label": "Conferindo a encruzilhada"}
	return {"area": AREA, "key": "dry", "target": RACK_STATION, "label": "Guardando os papéis no secador"}

static func observed_flag(id: String) -> String:
	return "e3_survey_" + id

static func recorded_count(game: Node) -> int:
	var count := 0
	for id: String in SURVEY_MARKS:
		if game.flag(observed_flag(id)):
			count += 1
	return count

static func draw_details(owner: CanvasItem) -> void:
	var guest_mat := Rect2(152, 418, 94, 46)
	owner.draw_rect(guest_mat, Color("686653"))
	owner.draw_rect(guest_mat.grow(-2), Color("8b8a73"))
	for x: int in range(161, 244, 8):
		owner.draw_line(Vector2(x, 424), Vector2(x, 457), Color("aca280"))
	var wall_map := Rect2(363, 168, 132, 40)
	owner.draw_rect(wall_map, Color("76634e"))
	owner.draw_rect(wall_map.grow(-3), Color("c9bd94"))
	owner.draw_polyline(PackedVector2Array([Vector2(372, 198), Vector2(400, 189), Vector2(421, 192),
		Vector2(449, 177), Vector2(483, 182)]), Color("7b967a"), 2.0)
	for at: Vector2 in [Vector2(373, 176), Vector2(482, 176)]:
		owner.draw_rect(Rect2(at, Vector2(3, 2)), Color("9a845e"))
	var rug := Rect2(345, 363, 146, 63)
	owner.draw_rect(rug, Color("656f62"))
	owner.draw_rect(rug.grow(-3), Color("758e82"))
	for y: int in [369, 374, 416, 421]:
		owner.draw_line(Vector2(351, y), Vector2(486, y), Color("a7ad8c"))

static func draw_stakes(owner: CanvasItem) -> void:
	for mark: Dictionary in SURVEY_MARKS.values():
		var at: Vector2 = mark.pos
		owner.draw_rect(Rect2(at + Vector2(-10, -3), Vector2(15, 5)), Color("58684e"))
		owner.draw_rect(Rect2(at + Vector2(-6, -5), Vector2(12, 5)), Color("807a66"))
		owner.draw_rect(Rect2(at + Vector2(-4, -5), Vector2(7, 2)), Color("aba285"))
		owner.draw_line(at + Vector2(-2, -3), at + Vector2(2, -3), Color("b4d0aa"))
