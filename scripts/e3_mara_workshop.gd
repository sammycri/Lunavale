extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "mara_workshop"
const OWNER := "mara"
const EXTERIOR := "stone"
const FACADE_ID := "mara_workshop_front"
const FACADE_SOURCE := "res://assets/art/e3_pedra_clara/mara_workshop_front.geometry.json"
const SILL := Vector2(1050, 388)
const ENTRY := Vector2(512, 478)
const BENCH_ID := "mara_lapidary_bench"
const CASE_ID := "mara_crystal_case"
const HOME_CABINET := "mara_fault_study_chest"
const ROOM_ART := {
	BENCH_ID: "res://assets/art/e3_pedra_clara/mara_lapidary_bench.png",
	CASE_ID: "res://assets/art/e3_pedra_clara/mara_crystal_case.png",
	HOME_CABINET: "res://assets/art/e3_pedra_clara/mara_fault_study_chest.png",
}
const ROOM := Rect2(304, 224, 416, 320)
const HOME := Rect2(514, 80, 213, 122)
const HOME_DOOR := Rect2(548, 202, 66, 22)
const HOME_BED_FOOT := Vector2(559, 169)
const HOME_CABINET_FOOT := Vector2(673, 151)
const HOME_STATION := Vector2(618, 170)
const BEDTIME := 1220.0
const BENCH_FOOT := Vector2(437, 333)
const CASE_FOOT := Vector2(616, 403)
const WORK_STATION := BENCH_FOOT + Vector2(0, 25)
const POLISH_SHIFT := "polish"
const WORK_SURFACES := {WORK_STATION: BENCH_FOOT + Vector2(-25, -44)}
const CASE_APPROACH := CASE_FOOT + Vector2(0, 23)
const BACK_STORES := Vector2(638, 322)
const YARD_BREAK := Vector2(929, 514)
const MINE_LOOKOUT := Vector2(1111, 318)
const CASE_MARKER := "mara_specimens"
const REQUEST_ID := "s05"
const REQUEST_LINES := {
	"offered": "Passe o olho por esta fissura. Eu queria ouvir o que muda de uma pedra para outra. Você traria quatro cristais azul-claros da Aurora?",
	"accepted": "Escolha quatro cristais azul-claros. Se algum vier rachado, melhor. Preciso da fissura do jeito que ela saiu da mina.",
	"ready": "Dá para comparar as quatro peças que você trouxe. Quer me entregar os cristais agora?",
	"completed": "A peça com a fissura mais comprida segurou a nota por mais tempo. Deixei a comparação no mostruário.",
}
const SIGN_ID := "mara_workshop_sign"
const SIGN_FOOT := Vector2(1049, 473)
const APPROACH := [Vector2(1059, 449), Vector2(1050, 429), SILL]

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(BENCH_ID, BENCH_ID, BENCH_FOOT, Vector2(132, 76), Rect2(-59, -25, 118, 25)),
		Catalog._prop(CASE_ID, CASE_ID, CASE_FOOT, Vector2(116, 70), Rect2(-52, -25, 104, 25)),
		Catalog._prop("mara_stock", "bookshelf", Vector2(640, 287), Vector2(60, 73), Rect2(-25, -17, 50, 17)),
		Catalog._prop("mara_window", "window", Vector2(466, 215), Vector2(66, 53), Rect2(), true),
		Catalog._prop("mara_bed", "bed", HOME_BED_FOOT, Vector2(64, 90), Rect2(-28, -66, 56, 64)),
		Catalog._prop(HOME_CABINET, HOME_CABINET, HOME_CABINET_FOOT, Vector2(92, 74), Rect2(-39, -19, 78, 16)),
		Catalog._prop("mara_home_window", "window", Vector2(614, 73), Vector2(61, 51), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM, HOME_DOOR, HOME], "props": props, "obstacles": obstacles,
		"markers": [{"id": CASE_MARKER, "pos": CASE_APPROACH, "label": "Mostruário de Mara", "kind": "interact"}],
		"outline": PackedVector2Array([
			ROOM.position, Vector2(HOME_DOOR.position.x, ROOM.position.y), HOME_DOOR.position,
			Vector2(HOME.position.x, HOME.end.y), HOME.position, Vector2(HOME.end.x, HOME.position.y),
			HOME.end, Vector2(HOME_DOOR.end.x, HOME.end.y), HOME_DOOR.end,
			Vector2(ROOM.end.x, ROOM.position.y), ROOM.end, Vector2(ROOM.position.x, ROOM.end.y),
		]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar a Pedra Clara", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("a49a84"), Color("a49682"), Color("afa18f"), Color("9e9181")],
		"wall_color": Color("b5aeac"), "wall_shade": Color("777785"),
		"wood_color": Color("696276"), "void_color": Color("25262f"),
	}

static func destination(minutes: float, raining: bool) -> Dictionary:
	if minutes < 410.0 or minutes >= BEDTIME:
		return _task(AREA, "rest", HOME_STATION, "Recolhendo-se no quarto")
	if minutes < 420.0 or minutes >= 1150.0:
		return _task(AREA, "sorting", BACK_STORES, "Separando amostras para o próximo turno")
	if raining or minutes < 690.0 or (minutes >= 800.0 and minutes < 1030.0):
		return _task(AREA, POLISH_SHIFT, WORK_STATION, "Preparando o disco de lapidação")
	if minutes < 800.0:
		return _task(EXTERIOR, "break", YARD_BREAK, "Fazendo uma pausa no pátio")
	return _task(EXTERIOR, "lookout", MINE_LOOKOUT, "Conferindo as pedras perto dos trilhos")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem) -> void:
	owner.draw_rect(ROOM, Color("75717c"))
	var stones := [Color("9b94a0"), Color("a8a0a7"), Color("a7a0aa"), Color("9d9aa6")]
	for row: int in range(16):
		for column: int in range(-1, 14):
			var corner := ROOM.position + Vector2(column * 32 + 16 * (row % 2), row * 20)
			var slab := Rect2(corner, Vector2(31, 19)).intersection(ROOM)
			if not slab.has_area():
				continue
			var color: Color = stones[posmod(row * column + row * 3 + column, stones.size())]
			owner.draw_rect(slab, color)
			owner.draw_line(slab.position, Vector2(slab.end.x - 1, slab.position.y), color.lightened(0.12))
	var runner := Rect2(461, 457, 102, 37)
	owner.draw_rect(runner, Color("62546d"))
	owner.draw_rect(runner.grow(-3), Color("88738c"))
	for x: int in range(474, 551, 15):
		var center := Vector2(x, 475)
		owner.draw_polyline(PackedVector2Array([center + Vector2(-4, 0), center + Vector2(0, -7),
			center + Vector2(4, 0), center + Vector2(0, 7), center + Vector2(-4, 0)]), Color("d2b6ad"))
	var home_rug := Rect2(591, 156, 103, 36)
	owner.draw_rect(home_rug, Color("685f78"))
	owner.draw_rect(home_rug.grow(-2), Color("8c7d94"))
	for x: int in range(600, 689, 10):
		owner.draw_line(Vector2(x, 160), Vector2(x, 187), Color("a691a4"))
	owner.draw_line(Vector2(599, 181), Vector2(633, 165), Color("bfb1b9"), 2.0)
	owner.draw_line(Vector2(633, 165), Vector2(675, 183), Color("bfb1b9"), 2.0)
