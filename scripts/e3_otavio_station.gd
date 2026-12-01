extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "otavio_station"
const OWNER := "otavio"
const EXTERIOR := "stone"
const FACADE_ID := "quarry_station"
const FACADE_SOURCE := "res://assets/art/e2_route/quarry_station.geometry.json"
const SILL := Vector2(501, 384)
const ENTRY := Vector2(512, 477)
const ROOM := Rect2(304, 224, 416, 320)
const DESK_ID := "otavio_survey_desk"
const RACK_ID := "otavio_gear_rack"
const ROOM_ART := {
	DESK_ID: "res://assets/art/e3_pedra_clara/otavio_survey_desk.png",
	RACK_ID: "res://assets/art/e3_pedra_clara/otavio_gear_rack.png",
}
const LEDGER_ID := "quarry_shift_ledger"
const DESK_FOOT := Vector2(452, 383)
const LEDGER_APPROACH := DESK_FOOT + Vector2(-16, 24)
const WORK_STATION := Vector2(544, 384)
const SURVEY_SHIFT := "survey"
const WORK_SURFACES := {WORK_STATION: DESK_FOOT + Vector2(52, -36)}
const RAIL_ID := "otavio_worker_handrail"
const RAIL_FOOT := Vector2(600, 433)
const REQUEST_ID := "s04"
const REQUEST_LINES := {
	"offered": "Marquei aqui a curva onde a pedra cede. Com doze madeiras, consigo pôr um corrimão antes da próxima ronda.",
	"accepted": "O chão da curva escorrega quando chove. Traga as doze madeiras e eu fecho a passagem só pelo tempo do reparo.",
	"ready": "Isso dá para os dois montantes e o corrimão. Quer me entregar as doze madeiras?",
	"completed": "Passei pela curva esta manhã. O corrimão ficou firme e sobrou espaço para os mineiros carregarem os caixotes.",
}
const STONE: Array[Color] = [Color("727771"), Color("787b73"), Color("7c8075"), Color("6e756f")]

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(DESK_ID, DESK_ID, DESK_FOOT, Vector2(153, 57), Rect2(-69, -22, 138, 22)),
		Catalog._prop(RACK_ID, RACK_ID, Vector2(646, 324), Vector2(109, 83), Rect2(-48, -22, 96, 22)),
		Catalog._prop("shift_cot", "bed", Vector2(352, 308), Vector2(54, 74), Rect2(-23, -36, 46, 36)),
		Catalog._prop("station_window", "window", Vector2(525, 215), Vector2(63, 52), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM], "props": props, "obstacles": obstacles,
		"markers": [{"id": LEDGER_ID, "pos": LEDGER_APPROACH, "label": "Livro da Aurora", "kind": "interact"}],
		"outline": PackedVector2Array([ROOM.position, Vector2(ROOM.end.x, ROOM.position.y),
			ROOM.end, Vector2(ROOM.position.x, ROOM.end.y)]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar a Pedra Clara", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0, "floor_palette": STONE,
		"wall_color": Color("a4a895"), "wall_shade": Color("798579"),
		"wood_color": Color("586154"), "void_color": Color("1b2728"),
	}

static func destination(minutes: float, raining: bool) -> Dictionary:
	if minutes < 415.0 or minutes >= 1190.0:
		return _task(AREA, "rest", Vector2(353, 330), "Descansando entre os turnos")
	if raining or (minutes >= 540.0 and minutes < 684.0) or minutes >= 1020.0:
		return _task(AREA, SURVEY_SHIFT, WORK_STATION, "Conferindo o livro da Aurora")
	if minutes < 540.0:
		return _task(EXTERIOR, "yard", Vector2(548, 468), "Inspecionando o caminho dos mineiros")
	if minutes < 775.0:
		return _task(EXTERIOR, "break", Vector2(748, 548), "Fazendo uma pausa no pátio")
	return _task(EXTERIOR, "rail", Vector2(1101, 454), "Inspecionando os trilhos da Aurora")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem) -> void:
	owner.draw_rect(ROOM, Color("575e58"))
	for row: int in range(int(ROOM.size.y) / 24 + 1):
		for column: int in range(-1, int(ROOM.size.x) / 44 + 1):
			var origin := ROOM.position + Vector2(column * 44 + (row % 2) * 22, row * 24)
			var slab := Rect2(origin, Vector2(43, 23)).intersection(ROOM)
			if not slab.has_area():
				continue
			var face := STONE[posmod(row * 5 + column * 7 + row * column, STONE.size())]
			owner.draw_rect(slab, face)
			owner.draw_line(slab.position, Vector2(slab.end.x - 1, slab.position.y), face.lightened(0.09))
	var chart := Rect2(607, 178, 85, 36)
	owner.draw_rect(chart, Color("535344"))
	owner.draw_rect(chart.grow(-3), Color("bfad84"))
	var route := PackedVector2Array([Vector2(620, 205), Vector2(638, 197), Vector2(650, 199),
		Vector2(663, 189), Vector2(677, 187)])
	owner.draw_polyline(route, Color("746342"), 2.0)
	for endpoint: Vector2 in [route[0], route[-1]]:
		owner.draw_rect(Rect2(endpoint - Vector2(2, 2), Vector2(4, 4)), Color("804e3e"))
	var mat := Rect2(475, 495, 74, 17)
	owner.draw_rect(mat, Color("5c5141"))
	owner.draw_rect(mat.grow(-2), Color("79684e"))
	for x: int in range(480, 545, 7):
		owner.draw_line(Vector2(x, 498), Vector2(x + 3, 508), Color("695b45"))

static func draw_yard(owner: CanvasItem) -> void:
	# A shallow drainage strip separates the paved approach from the yard.
	var drain := Rect2(RAIL_FOOT + Vector2(-49, -18), Vector2(98, 18))
	owner.draw_rect(drain, Color("6f7260"))
	owner.draw_rect(drain.grow_individual(-2, -2, -2, -5), Color("858875"))
	for x: int in range(3, 93, 8):
		var slat := drain.position + Vector2(x, 5)
		owner.draw_rect(Rect2(slat, Vector2(5, 8)), Color("565d53"))
		owner.draw_rect(Rect2(slat + Vector2(1, 0), Vector2(1, 6)), Color("777a69"))

static func draw_handrail(owner: CanvasItem, at: Vector2) -> void:
	for x: int in [-42, 0, 42]:
		var base := at + Vector2(x, 0)
		owner.draw_rect(Rect2(base - Vector2(5, 4), Vector2(10, 5)), Color("6c7166"))
		owner.draw_rect(Rect2(base - Vector2(3, 25), Vector2(6, 23)), Color("66503a"))
		owner.draw_rect(Rect2(base - Vector2(3, 24), Vector2(2, 20)), Color("ad8955"))
	owner.draw_rect(Rect2(at - Vector2(45, 24), Vector2(90, 6)), Color("916b41"))
	owner.draw_rect(Rect2(at - Vector2(44, 24), Vector2(88, 2)), Color("c2a071"))
	owner.draw_rect(Rect2(at - Vector2(42, 13), Vector2(84, 4)), Color("7e603e"))
	for x: int in [-42, -20, 5, 23, 38]:
		owner.draw_line(at + Vector2(x, -21), at + Vector2(x + 4, -21), Color("aa8555"))
