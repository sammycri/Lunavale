extends RefCounted

const InesHome := preload("res://scripts/e3_ines_home.gd")
const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "verdelume_apiary"
const EXTERIOR := "grove"
const CAIO := "caio"
const INES := "ines"
const FACADE_ID := "verdelume_apiary_front"
const FACADE_SOURCE := "res://assets/art/e3_verdelume/verdelume_apiary_front.geometry.json"
const HIVE_ID := "verdelume_beehives"
const HIVE_SOURCE := "res://assets/art/e3_verdelume/verdelume_beehives.geometry.json"
const SILL := Vector2(906, 504)
const HIVE_FOOT := Vector2(1208, 556)
const SIGN_ID := "apiary_trailpost"
const SIGN_FOOT := Vector2(846, 543)
const APPROACH := [Vector2(854, 570), Vector2(906, 552), SILL]
const HIVE_TRAIL := [Vector2(906, 552), Vector2(1003, 574), Vector2(1168, 597), Vector2(1208, 580)]
const ENTRY := Vector2(512, 480)
const ROOM := Rect2(284, 224, 456, 320)
const CAIO_HOME := Rect2(768, 275, 182, 224)
const HOME_DOOR := Rect2(740, 418, 28, 60)
const HOME_BED := Vector2(904, 424)
const HOME_CHEST := Vector2(823, 348)
const HOME_STATION := Vector2(850, 435)
const BEDTIME := 1195.0
const HOME_CHEST_ID := "caio_hive_models_chest"
const BENCH_ID := "caio_honeycomb_bench"
const SORT_ID := "ines_seed_sorter"
const ROOM_ART := {
	BENCH_ID: "res://assets/art/e3_verdelume/caio_honeycomb_bench.png",
	SORT_ID: "res://assets/art/e3_verdelume/ines_seed_sorter.png",
	HOME_CHEST_ID: "res://assets/art/e3_verdelume/caio_hive_models_chest.png",
}
const BENCH_FOOT := Vector2(403, 348)
const SORT_FOOT := Vector2(629, 355)
const LESSON_APPROACH := BENCH_FOOT + Vector2(47, 26)
const SORT_APPROACH := SORT_FOOT + Vector2(-47, 30)
const CAIO_STATION := BENCH_FOOT + Vector2(0, 22)
const INES_STATION := SORT_FOOT + Vector2(0, 23)
const COMB_SHIFT := "honeycomb"
const SEED_SHIFT := "seeds"
const CAIO_OUTSIDE := HIVE_FOOT + Vector2(2, 27)
const INES_OUTSIDE := Vector2(1093, 731)
const WORK_SURFACES := {CAIO_STATION: BENCH_FOOT + Vector2(0, -32), INES_STATION: SORT_FOOT + Vector2(0, -34)}
const LESSON_MARKER := "caio_field_lesson"
const SORT_MARKER := "ines_seed_sorting"
const SEED_FLAG := "e3_ines_dry_seeds_sorted"
const REQUEST_ID := "s12"
const CAIO_REQUEST_LINES := {
	"offered": "Veja o formato dos favos. Na próxima aula quero mostrar outra coisa dos insetos. Você topa trazer três vaga-lumes?",
	"accepted": "Procure vaga-lumes depois das 18h, entre os juncos do Brejo Manso ou na margem do Lago Sereno.",
	"ready": "Encontrou os três! Quando quiser, entregue os vaga-lumes pelo pedido e eu anoto o brilho de cada um.",
	"completed": "Anotei o ritmo dos três no caderno. Já tenho o que mostrar na próxima aula.",
}
const INES_SORTING_LINES := {
	false: "Ouça o que faz barulho quando sacode a vagem. Posso mostrar como separo as sementes para a próxima semeadura.",
	true: "Guardei as sementes que você separou. As vagens que ainda estão verdes ficam na planta até secar.",
}

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(BENCH_ID, BENCH_ID, BENCH_FOOT, Vector2(132, 57), Rect2(-55, -24, 110, 24)),
		Catalog._prop(SORT_ID, SORT_ID, SORT_FOOT, Vector2(138, 52), Rect2(-57, -22, 114, 22)),
		Catalog._prop("apiary_window", "window", Vector2(505, 218), Vector2(69, 53), Rect2(), true),
		Catalog._prop(HOME_CHEST_ID, HOME_CHEST_ID, HOME_CHEST, Vector2(90, 71), Rect2(-40, -18, 80, 16)),
		Catalog._prop("caio_bed", "bed", HOME_BED, Vector2(64, 94), Rect2(-28, -66, 56, 64)),
		Catalog._prop("caio_home_window", "window", Vector2(855, 267), Vector2(58, 52), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM, HOME_DOOR, CAIO_HOME], "props": props, "obstacles": obstacles,
		"markers": [
			{"id": LESSON_MARKER, "pos": LESSON_APPROACH, "label": "Caderno de Caio", "kind": "interact"},
			{"id": SORT_MARKER, "pos": SORT_APPROACH, "label": "Triagem de Inês", "kind": "interact"},
		],
		"outline": PackedVector2Array([
			ROOM.position, Vector2(ROOM.end.x, ROOM.position.y),
			HOME_DOOR.position, Vector2(CAIO_HOME.position.x, HOME_DOOR.position.y),
			CAIO_HOME.position, Vector2(CAIO_HOME.end.x, CAIO_HOME.position.y), CAIO_HOME.end,
			Vector2(CAIO_HOME.position.x, CAIO_HOME.end.y), Vector2(CAIO_HOME.position.x, HOME_DOOR.end.y),
			Vector2(ROOM.end.x, HOME_DOOR.end.y), ROOM.end, Vector2(ROOM.position.x, ROOM.end.y),
		]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar a Verdelume", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("a79973"), Color("a0916f"), Color("ad9c7b"), Color("a19172")],
		"wall_color": Color("b2a781"), "wall_shade": Color("7c8870"),
		"wood_color": Color("655438"), "void_color": Color("263426"),
	}

static func destination(id: String, minutes: float, raining: bool) -> Dictionary:
	if id == CAIO:
		if minutes < 410.0 or minutes >= BEDTIME:
			return _task(AREA, "home", HOME_STATION, "Recolhendo-se no quarto")
		if not raining and minutes >= 650.0 and minutes < 788.0:
			return _task(EXTERIOR, "hives", CAIO_OUTSIDE, "Conferindo a entrada das colmeias")
		return _task(AREA, COMB_SHIFT, CAIO_STATION, "Preparando os quadros do apiário")
	if minutes < 410.0 or minutes >= InesHome.BEDTIME or (raining and minutes >= InesHome.PORCH_TIME):
		return _task(InesHome.AREA, "home", InesHome.REST, "Recolhendo-se em casa")
	if minutes >= InesHome.PORCH_TIME:
		return _task(EXTERIOR, "porch", InesHome.PORCH, "Descansando na varanda")
	if not raining and minutes >= 665.0 and minutes < 815.0:
		return _task(EXTERIOR, "collect", INES_OUTSIDE, "Procurando vagens maduras na clareira")
	return _task(AREA, SEED_SHIFT, INES_STATION, "Separando sementes na triagem")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem) -> void:
	var mat := Rect2(795, 422, 96, 46)
	owner.draw_rect(mat, Color("695f47"))
	owner.draw_rect(mat.grow(-2), Color("76827b"))
	for y: int in [428, 434, 456, 462]:
		owner.draw_line(Vector2(801, y), Vector2(885, y), Color("b9b49b"))
	var front_row := Rect2(322, 353, 155, 81)
	owner.draw_rect(front_row, Color("6f7055"))
	owner.draw_rect(front_row.grow(-3), Color("828968"))
	for y: int in [405, 411, 417]:
		owner.draw_line(Vector2(329, y), Vector2(471, y), Color("aca776"))
	var display := Rect2(588, 173, 88, 32)
	owner.draw_rect(display, Color("726453"))
	owner.draw_rect(display.grow(-2), Color("d4c09a"))
	for x: int in [605, 629, 654]:
		owner.draw_line(Vector2(x, 197), Vector2(x, 182), Color("627657"), 2)
		owner.draw_rect(Rect2(x - 4, 185, 8, 5), Color("a58951"))
	var beam := Rect2(299, 207, 419, 7)
	owner.draw_rect(beam, Color("867552"))
	owner.draw_rect(Rect2(beam.position, Vector2(beam.size.x, 2)), Color("ae9465"))
