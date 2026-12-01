extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const SistersHome := preload("res://scripts/e3_lake_sisters_home.gd")
const Lakeshore := preload("res://scripts/e3_lake_sereno.gd")

const AREA := "iara_shop"
const NAME := "Banca de Iara"
const OWNER := "iara"
const EXTERIOR := "lake"
const FACADE_ID := Lakeshore.FISHING_SHOP
const FACADE_SOURCE := Lakeshore.SHOP_SOURCE
const SILL := Lakeshore.SHOP_FOOT
const WORKBENCH_ID := "iara_workbench"
const TACKLE_RACK_ID := "iara_tackle_rack"
const ROOM_ART := {
	WORKBENCH_ID: "res://assets/art/e3_lago_sereno/iara_workbench.png",
	TACKLE_RACK_ID: "res://assets/art/e3_lago_sereno/iara_tackle_rack.png",
}
const WORKBENCH_FOOT := Vector2(552, 353)
const WORK_STATION := WORKBENCH_FOOT + Vector2(0, 20)
const WORK_SURFACES := {WORK_STATION: WORKBENCH_FOOT + Vector2(-4, -38)}
const WINDOW_STATION := Vector2(419, 266)
const CORRIDOR := Rect2(316, 224, 392, 286)
const ENTRY := Vector2(512, 453)
const SHORE := Vector2(802, 624)
const PIER_STATION := Lakeshore.DECK.position + Vector2(150, 9)
const PIER_FLOAT := Vector2(Lakeshore.DECK.end.x + 42, Lakeshore.DECK.position.y + Lakeshore.DECK.size.y / 2.0 - 3)
const STORE_DOCK := Vector2(999, 458)
const WALL_CHART := Rect2(532, 172, 112, 45)
const DOORMAT := Rect2(470, 464, 84, 18)

static func build_room(outside: Vector2) -> Dictionary:
	var room := CORRIDOR
	var props: Array[Dictionary] = [
		Catalog._prop("net_drawer", "chest", Vector2(671, 292), Vector2(60, 45), Rect2(-26, -17, 52, 17)),
		Catalog._prop("watch_seat", "chair", Vector2(371, 359), Vector2(44, 52), Rect2(-15, -17, 30, 17)),
		Catalog._prop("lake_window", "window", Vector2(419, 217), Vector2(72, 53), Rect2(), true),
		Catalog._prop(WORKBENCH_ID, WORKBENCH_ID, WORKBENCH_FOOT, Vector2(146, 49), Rect2(-66, -20, 132, 20)),
		Catalog._prop(TACKLE_RACK_ID, TACKLE_RACK_ID, Vector2(663, 427), Vector2(61, 103), Rect2(-25, -18, 50, 18)),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [room], "props": props, "obstacles": obstacles, "markers": [],
		"outline": PackedVector2Array([room.position, Vector2(room.end.x, room.position.y),
			room.end, Vector2(room.position.x, room.end.y)]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar à margem", "target": "lake",
			"trigger": Rect2(480, room.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0, "floor_palette": [Color("a28b67"), Color("968261"), Color("a78f6a"), Color("9d8562")],
		"wall_color": Color("aab8a6"), "wall_shade": Color("658d83"),
		"wood_color": Color("615443"), "void_color": Color("152725"),
	}

static func destination(minutes: float, raining: bool) -> Dictionary:
	if minutes < 410.0 or minutes >= SistersHome.IARA_BEDTIME:
		return _task(SistersHome.AREA, "rest", SistersHome.IARA_REST, "Recolhendo-se no quarto")
	if minutes < 420.0 or minutes >= 1170.0:
		return _task(AREA, "watch", WINDOW_STATION, "Observando o lago pela janela")
	if raining or (minutes >= 550.0 and minutes < 690.0) or (minutes >= 840.0 and minutes < 990.0):
		return _task(AREA, "notes", WORK_STATION, "Anotando as mudanças do lago")
	if minutes < 550.0:
		return _task("lake", "shore", SHORE, "Observando a margem")
	if minutes < 840.0:
		return _task("lake", "pier", PIER_STATION, "Pescando junto ao píer")
	return _task("lake", "landing", STORE_DOCK, "Recolhendo as linhas")

static func daily_talk(area: String, shift: String, raining: bool) -> Dictionary:
	if area == AREA and raining and shift == "notes":
		return {"line":"A chuva apaga as marcas da margem. Daqui da janela eu anoto onde a espuma para junto às estacas.",
			"topic":["Perguntar pela água na chuva", "Perto do píer, a faixa escura fica mais estreita. É onde eu largaria a linha hoje."]}
	if area == "lake" and shift == "break":
		return {"line":"A vara pode esperar. Sente aqui um pouco. Dá para ouvir a água batendo por baixo das tábuas.",
			"topic":["Sentar junto ao píer", "Escuta aquele intervalo? Às vezes é só uma folha batendo. Eu espero até ouvir de novo."]}
	if area == "lake" and shift == "leisure":
		return {"line":"Já recolhi as linhas. Quando a lanterna acende, gosto de ver o céu escurecer na água.",
			"topic":["Olhar o reflexo", "No começo da noite, o reflexo da lanterna chega mais longe do que parece."]}
	if area == SistersHome.AREA and shift == "rest":
		return {"line":"Deixei a vara secando na banca. Aqui em casa só quero ouvir o lago, sem contar as ondas.",
			"topic":["Despedir-se em voz baixa", "Boa noite. Se voltar cedo, a luz entra primeiro pela janela do fundo."]}
	return {}

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem) -> void:
	owner.draw_rect(WALL_CHART, Color("605744"))
	owner.draw_rect(WALL_CHART.grow(-3), Color("beae89"))
	# Iara marks changes along the western shore, rather than drawing a floor plan.
	var shore := PackedVector2Array([Vector2(548, 203), Vector2(564, 190), Vector2(592, 191),
		Vector2(610, 181), Vector2(631, 189), Vector2(626, 207), Vector2(577, 209)])
	owner.draw_colored_polygon(shore, Color("6c8b89"))
	for buoy: Vector2 in [Vector2(571, 203), Vector2(596, 197), Vector2(614, 191)]:
		owner.draw_rect(Rect2(buoy, Vector2(3, 3)), Color("e3ac66"))
	owner.draw_rect(DOORMAT, Color("4f6258"))
	owner.draw_rect(DOORMAT.grow(-2), Color("71877a"))
	for x: int in range(476, 552, 4):
		owner.draw_line(Vector2(x, 467), Vector2(x, 479), Color("5e7466"))
