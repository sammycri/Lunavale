extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "davi_workshop"
const OWNER := "davi"
const EXTERIOR := "marsh"
const FACADE_ID := "davi_marsh_workshop"
const FACADE_SOURCE := "res://assets/art/e3_brejo_manso/davi_marsh_workshop.geometry.json"
const SILL := Vector2(736, 429)
const SIGN_ID := "davi_workshop_sign"
const SIGN_FOOT := Vector2(676, 483)
const APPROACH := [Vector2(736, 500), SILL]
const ENTRY := Vector2(512, 480)
const ROOM := Rect2(300, 224, 424, 320)
const HOME := Rect2(96, 254, 172, 214)
const HOME_DOOR := Rect2(268, 366, 32, 74)
const HOME_BED_FOOT := Vector2(145, 389)
const HOME_CHEST_FOOT := Vector2(212, 324)
const HOME_STATION := Vector2(211, 397)
const BEDTIME := 1170.0
const CHEST_ID := "davi_blanket_chest"
const BENCH_ID := "davi_joinery_bench"
const MODEL_ID := "davi_footbridge_model"
const ROOM_ART := {
	BENCH_ID: "res://assets/art/e3_brejo_manso/davi_joinery_bench.png",
	MODEL_ID: "res://assets/art/e3_brejo_manso/davi_footbridge_model.png",
	CHEST_ID: "res://assets/art/e3_brejo_manso/davi_blanket_chest.png",
}
const BENCH_FOOT := Vector2(405, 343)
const MODEL_FOOT := Vector2(629, 352)
const BENCH_STATION := BENCH_FOOT + Vector2(0, 22)
const BENCH_SHIFT := "joinery"
const BENCH_GREETING := "O encaixe fica firme quando as duas tábuas se apoiam. Na maquete, deixei dois apoios que você pode testar."
const SKETCH_GREETING := "Prendi seu esboço acima da maquete. Com aquele vão, dá para firmar as tábuas e deixar a corrente passar."
const MODEL_STATION := MODEL_FOOT + Vector2(0, 23)
const MODEL_APPROACH := MODEL_FOOT + Vector2(-38, 28)
const WORK_SURFACES := {BENCH_STATION: BENCH_FOOT + Vector2(-3, -38), MODEL_STATION: MODEL_FOOT + Vector2(0, -32)}
const MODEL_MARKER := "davi_test_channel"
const CRAFT_MARKER := "davi_carpentry"
const CRAFT_APPROACH := Vector2(363, 390)
const DRAWING_FLAG := "davi_passage_sketch"
const INSPECTION := Vector2(1008, 696)
const SURVEY_ACCEPTED := "e3_davi_survey_accepted"
const SURVEY_RECEIPT := "side:e3:davi_remanso"
const SURVEY_TITLE := "Vistoria do Remanso"
const SURVEY_FARE := 120
const SURVEY_XP := 24
const SURVEY_STAKE := "davi_survey_stake"
const SURVEY_POINTS := {
	"davi_patrol_joint": {
		"foot": Vector2(824, 553), "pos": Vector2(824, 524),
		"label": "Encaixe da passarela",
		"hint": "Na passarela a leste da oficina de Davi, antes da curva para o Remanso.",
		"line": "Uma das tábuas toca o apoio em só uma ponta. A outra bate quando você pisa no meio.",
	},
	"davi_remanso_post": {
		"foot": Vector2(1200, 728), "pos": Vector2(1200, 700),
		"label": "Estaca do píer",
		"hint": "Na borda sul do píer do Remanso, perto da água.",
		"line": "A mancha da última cheia ficou abaixo das tábuas. A água ainda tem espaço para correr sob o píer.",
	},
}

static func survey_mark(id: String) -> String:
	return "e3_davi_survey:" + id

static func surveyed_count(game: Node) -> int:
	var count := 0
	for id: String in SURVEY_POINTS:
		if game.flag(survey_mark(id)):
			count += 1
	return count

static func survey_status(game: Node) -> String:
	if game.reward_receipts.has(SURVEY_RECEIPT):
		return "completed"
	if not game.flag(SURVEY_ACCEPTED):
		return "offered"
	return "ready" if surveyed_count(game) == SURVEY_POINTS.size() else "accepted"

static func draw_survey_stake(owner: CanvasItem, at: Vector2, installed: bool) -> void:
	owner.draw_rect(Rect2(at - Vector2(4, 23), Vector2(8, 23)), Color("3e3729"))
	owner.draw_rect(Rect2(at - Vector2(2, 21), Vector2(4, 19)), Color("896649"))
	owner.draw_rect(Rect2(at - Vector2(2, 22), Vector2(4, 2)), Color("b49a65"))
	if installed:
		owner.draw_rect(Rect2(at - Vector2(6, 23), Vector2(12, 20)), Color("3b5048"))
		owner.draw_rect(Rect2(at - Vector2(4, 21), Vector2(8, 16)), Color("c1cbb0"))
		for offset: int in [8, 12, 16, 20]:
			owner.draw_rect(Rect2(at - Vector2(3, offset), Vector2(5 if offset == 16 else 3, 1)), Color("4d6e68"))
	else:
		owner.draw_rect(Rect2(at - Vector2(4, 12), Vector2(8, 3)), Color("7b9a91"))

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(BENCH_ID, BENCH_ID, BENCH_FOOT, Vector2(132, 82), Rect2(-57, -24, 114, 24)),
		Catalog._prop(MODEL_ID, MODEL_ID, MODEL_FOOT, Vector2(112, 84), Rect2(-46, -22, 92, 22)),
		Catalog._prop("davi_window", "window", Vector2(523, 216), Vector2(70, 55), Rect2(), true),
		Catalog._prop("davi_bed", "bed", HOME_BED_FOOT, Vector2(64, 93), Rect2(-28, -66, 56, 64)),
		Catalog._prop(CHEST_ID, CHEST_ID, HOME_CHEST_FOOT, Vector2(91, 54), Rect2(-38, -20, 76, 17)),
		Catalog._prop("davi_bedroom_window", "window", Vector2(149, 246), Vector2(59, 52), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM, HOME_DOOR, HOME], "props": props, "obstacles": obstacles,
		"markers": [{"id": MODEL_MARKER, "pos": MODEL_APPROACH, "label": "Maquete da passarela", "kind": "interact"},
			{"id":CRAFT_MARKER, "pos":CRAFT_APPROACH, "label":"Bancada de marcenaria", "kind":"interact"}],
		"outline": PackedVector2Array([
			ROOM.position, Vector2(ROOM.end.x, ROOM.position.y), ROOM.end,
			Vector2(ROOM.position.x, ROOM.end.y), HOME_DOOR.end,
			Vector2(HOME.end.x, HOME_DOOR.end.y), HOME.end,
			Vector2(HOME.position.x, HOME.end.y), HOME.position,
			Vector2(HOME.end.x, HOME.position.y), HOME_DOOR.position,
			Vector2(ROOM.position.x, HOME_DOOR.position.y),
		]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar ao Brejo Manso", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("977d5f"), Color("9c8364"), Color("92795a"), Color("a28867")],
		"wall_color": Color("aaa07e"), "wall_shade": Color("718269"),
		"wood_color": Color("634f39"), "void_color": Color("242a22"),
	}

static func destination(minutes: float, raining: bool) -> Dictionary:
	if minutes < 415.0 or minutes >= BEDTIME:
		return _task(AREA, "rest", HOME_STATION, "Recolhendo-se no quarto")
	if raining or minutes < 552.0 or (minutes >= 815.0 and minutes < 1040.0):
		return _task(AREA, BENCH_SHIFT, BENCH_STATION, "Ajustando os encaixes na bancada")
	if minutes < 815.0:
		return _task(EXTERIOR, "inspect", INSPECTION, "Conferindo a passagem da água no Remanso")
	return _task(AREA, "model", MODEL_STATION, "Revisando o vão da passarela na maquete")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem, sketch_recorded: bool) -> void:
	# Cypress braces and an elevation drawing pinned above the model.
	var rail := Rect2(ROOM.position + Vector2(4, -21), Vector2(ROOM.size.x - 8, 8))
	owner.draw_rect(rail, Color("6f6751"))
	for x: int in [322, 466, 558, 702]:
		owner.draw_rect(Rect2(x, 175, 7, 45), Color("74684e"))
		owner.draw_rect(Rect2(x + 1, 175, 2, 43), Color("b0a181"))
	var plan := Rect2(590, 166, 87, 37)
	owner.draw_rect(plan, Color("6a674d"))
	owner.draw_rect(plan.grow(-3), Color("c3b68f"))
	owner.draw_polyline(PackedVector2Array([Vector2(598, 188), Vector2(616, 178), Vector2(650, 178),
		Vector2(668, 188)]), Color("725b43"), 2.0)
	for x: int in [616, 650]:
		owner.draw_line(Vector2(x, 181), Vector2(x, 191), Color("725b43"), 2.0)
	owner.draw_line(Vector2(598, 195), Vector2(669, 195), Color("688780"), 2.0)
	if sketch_recorded:
		var sketch := Rect2(674, 187, 23, 27)
		owner.draw_rect(sketch.grow(1), Color("6a674d"))
		owner.draw_rect(sketch, Color("d7c9a3"))
		owner.draw_rect(Rect2(683, 186, 4, 3), Color("bb8256"))
		owner.draw_polyline(PackedVector2Array([Vector2(678, 202), Vector2(683, 197),
			Vector2(691, 197), Vector2(694, 202)]), Color("725b43"))
		owner.draw_line(Vector2(679, 206), Vector2(693, 206), Color("688780"), 2.0)
	for offset: Vector2 in [Vector2(0, 0), Vector2(4, 9), Vector2(16, 5), Vector2(40, -1), Vector2(-13, 4)]:
		var at := BENCH_FOOT + Vector2(-18, 11) + offset
		owner.draw_line(at, at + Vector2(4, 1), Color("cbb087"), 1.0)
	var reed_mat := Rect2(125, 395, 116, 51)
	owner.draw_rect(reed_mat, Color("50635a"))
	owner.draw_rect(reed_mat.grow(-2), Color("788273"))
	for y: int in range(399, 444, 4):
		owner.draw_line(Vector2(129, y), Vector2(236, y), Color("959878"))
	for x: int in range(131, 239, 8):
		owner.draw_line(Vector2(x, 443), Vector2(x, 449), Color("c1ad83"))
