extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const Tavern := preload("res://scripts/e3_lake_tavern.gd")
const SistersHome := preload("res://scripts/e3_lake_sisters_home.gd")
const AREA := "lake_boat_workshop"
const NARA := "nara"
const GASPAR := "gaspar"
const EXTERIOR := "lake"
const FACADE_ID := "lake_boat_workshop_front"
const FACADE_SOURCE := "res://assets/art/e3_lago_sereno/lake_boat_workshop_front.geometry.json"
const SILL := Vector2(551, 384)
const SIGN_ID := "lake_boat_workshop_sign"
const SIGN_FOOT := Vector2(596, 466)
const APPROACH := [Vector2(502, 549), Vector2(550, 496), Vector2(551, 445), SILL]
const ENTRY := Vector2(512, 477)
const ROOM := Rect2(278, 224, 468, 320)
const CRADLE_ID := "nara_boat_cradle"
const FRAME_ID := "gaspar_net_frame"
const ROOM_ART := {
	CRADLE_ID: "res://assets/art/e3_lago_sereno/nara_boat_cradle.png",
	FRAME_ID: "res://assets/art/e3_lago_sereno/gaspar_net_frame.png",
}
const BOAT_FOOT := Vector2(415, 344)
const NET_FOOT := Vector2(637, 384)
const BOAT_STATION := BOAT_FOOT + Vector2(55, 26)
const NET_STATION := NET_FOOT + Vector2(0, 23)
const NET_SHIFT := "knots"
const NET_GREETING := "Olhe este nó. Cada remendo da rede segura um pedaço que alguém já consertou antes de mim."
const WORK_SURFACES := {BOAT_STATION: BOAT_FOOT + Vector2(34, -44), NET_STATION: NET_FOOT + Vector2(22, -40)}
const ROSTER := Rect2(509, 170, 103, 44)
const ROSTER_MARKER := "lake_crossing_board"
const ROSTER_APPROACH := Vector2(560, 267)
const NET_YARD := Vector2(490, 453)
const WEST_LANDING := Vector2(619, 476)
const PIER_EDGE := Vector2(1082, 655)
const BELAY := Vector2(1252, 685)
const REQUEST_ID := "s07"
const REQUEST_LINES := {
	"offered": "A corda está abrindo bem onde passa pelo poste. Com oito fibras consigo reforçar a amarra. Quer anotar o pedido?",
	"accepted": "A ponta está separando em fiapos. Traga oito fibras e eu refaço essa volta.",
	"ready": "Essas fibras servem. Entregue aqui e eu refaço o nó antes da próxima travessia.",
	"completed": "Viu como as voltas ficam juntas? A corda nova está enrolada no lado leste do píer.",
}

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(CRADLE_ID, CRADLE_ID, BOAT_FOOT, Vector2(166, 89), Rect2(-69, -37, 138, 37)),
		Catalog._prop(FRAME_ID, FRAME_ID, NET_FOOT, Vector2(111, 100), Rect2(-45, -19, 90, 19)),
		Catalog._prop("workshop_window", "window", Vector2(399, 216), Vector2(70, 52), Rect2(), true),
		Catalog._prop("lake_pitch_chest", "chest", Vector2(335, 460), Vector2(57, 43), Rect2(-24, -15, 48, 15)),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM], "props": props, "obstacles": obstacles,
		"markers": [{"id": ROSTER_MARKER, "pos": ROSTER_APPROACH, "label": "Quadro de travessias", "kind": "interact"}],
		"outline": PackedVector2Array([ROOM.position, Vector2(ROOM.end.x, ROOM.position.y), ROOM.end,
			Vector2(ROOM.position.x, ROOM.end.y)]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar à margem", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("937f66"), Color("987e63"), Color("a08466"), Color("8d7a63")],
		"wall_color": Color("b0afa0"), "wall_shade": Color("758a80"),
		"wood_color": Color("674f4b"), "void_color": Color("1f2a2e"),
	}

static func destination(id: String, minutes: float, raining: bool) -> Dictionary:
	if id == NARA:
		if minutes < 410.0 or minutes >= SistersHome.NARA_BEDTIME:
			return _task(SistersHome.AREA, "rest", SistersHome.NARA_REST, "Recolhendo-se no quarto")
		if raining or (minutes >= 560.0 and minutes < 698.0) or minutes >= 1030.0:
			return _task(AREA, "hull", BOAT_STATION, "Conferindo o casco e as amarras")
		if minutes < 560.0:
			return _task(EXTERIOR, "landing", WEST_LANDING, "Conferindo o acesso à margem")
		return _task(EXTERIOR, "pier", PIER_EDGE, "Observando o nível da água no píer")
	if minutes < 400.0 or minutes >= Tavern.GASPAR_BEDTIME:
		return _task(Tavern.AREA, "rest", Tavern.GASPAR_REST, "Recolhendo-se no quarto")
	if minutes >= Tavern.GASPAR_SALON_TIME:
		return _task(Tavern.AREA, "tea", Tavern.GASPAR_EVENING, "Tomando chá no salão")
	if raining or (minutes >= 515.0 and minutes < 732.0) or minutes >= 1060.0:
		return _task(AREA, NET_SHIFT, NET_STATION, "Refazendo os nós da rede")
	return _task(EXTERIOR, "drying", NET_YARD, "Conferindo as redes no pátio")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem) -> void:
	var tarp := Rect2(335, 267, 159, 88)
	owner.draw_rect(tarp, Color("536863"))
	owner.draw_rect(tarp.grow(-3), Color("687c71"))
	for x: int in range(342, 493, 9):
		owner.draw_line(Vector2(x, 272), Vector2(x, 349), Color("718579"))
	owner.draw_rect(ROSTER, Color("66533e"))
	owner.draw_rect(ROSTER.grow(-4), Color("bea981"))
	owner.draw_line(Vector2(517, 194), Vector2(602, 194), Color("96805b"))
	for x: int in [527, 557, 587]:
		owner.draw_rect(Rect2(x, 180, 12, 8), Color("e4cda5"))
		owner.draw_rect(Rect2(x + 2, 199, 15, 6), Color("d9c7a1"))

static func draw_mooring(owner: CanvasItem) -> void:
	var rope: Array[Vector2] = [Vector2(-15, 2), Vector2(-10, -2), Vector2(2, -4), Vector2(13, -1),
		Vector2(15, 2), Vector2(10, 5), Vector2(-1, 6), Vector2(-9, 4), Vector2(-6, 1), Vector2(6, 0), Vector2(8, 2)]
	var points := PackedVector2Array()
	for point: Vector2 in rope:
		points.append(BELAY + point)
	owner.draw_polyline(points, Color("654736"), 3.0)
	owner.draw_polyline(points, Color("d0ac78"), 1.4)
	owner.draw_line(BELAY + Vector2(14, 2), BELAY + Vector2(29, -3), Color("ae8b61"), 2.0)
