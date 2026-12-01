extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "flora_conservatory"
const LEAVES_RESTORED_LINE := "As duas margens receberam água de novo. Separei as primeiras mudas para dividir com quem cuida dos canteiros."
const OWNER := "flora"
const EXTERIOR := "grove"
const FACADE_ID := "verdelume_conservatory"
const FACADE_SOURCE := "res://assets/art/e3_verdelume/conservatory.geometry.json"
const SILL := Vector2(480, 553)
const ENTRY := Vector2(512, 481)
const ROOM := Rect2(288, 224, 448, 320)
const HOME := Rect2(85, 269, 175, 224)
const HOME_DOOR := Rect2(260, 408, 28, 64)
const HOME_BED := Vector2(131, 408)
const HOME_CHEST := Vector2(210, 339)
const HOME_STATION := Vector2(200, 424)
const BEDTIME := 1210.0
const HOME_CHEST_ID := "flora_bedside_press"
const BENCH_ID := "flora_potting_bench"
const RACK_ID := "flora_propagation_rack"
const BARREL_ID := "flora_water_barrel"
const ROOM_ART := {
	BENCH_ID: "res://assets/art/e3_verdelume/flora_potting_bench.png",
	RACK_ID: "res://assets/art/e3_verdelume/flora_propagation_rack.png",
	BARREL_ID: "res://assets/art/e3_verdelume/flora_water_barrel.png",
	HOME_CHEST_ID: "res://assets/art/e3_verdelume/flora_bedside_press.png",
}
const BENCH_FOOT := Vector2(428, 365)
const RACK_FOOT := Vector2(625, 369)
const POTTING_STATION := BENCH_FOOT + Vector2(0, 21)
const POTTING_SHIFT := "potting"
const REQUEST_ID := "s11"
const REQUEST_LINES := {
	"offered": "Quero devolver um pouco de cor aos jardins das vilas. Se trouxer cinco flores, posso cultivar novas mudas.",
	"accepted": "Separei os vasos. Procure cinco flores nos canteiros e nas trilhas de Verdelume e do Bosque.",
	"ready": "Essas cinco servem. Pode me entregar as flores pelo pedido quando estiver pronto.",
	"completed": "As flores que você trouxe já estão aqui na estufa. Vou criar mudas delas para os jardins das vilas.",
}
const RACK_STATION := RACK_FOOT + Vector2(0, 22)
const WORK_SURFACES := {POTTING_STATION: BENCH_FOOT + Vector2(-2, -36)}
const GARDEN_APPROACH := Vector2(648, 505)
const LUNCH_SPOT := Vector2(722, 572)
const FLAGSTONE: Array[Color] = [Color("a2a08a"), Color("adab91"), Color("9c9b84"), Color("a7aa92")]
const PANE: Array[Color] = [Color("95a999"), Color("a6b4a0"), Color("9fb099"), Color("8ca494")]

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(BENCH_ID, BENCH_ID, BENCH_FOOT, Vector2(153, 56), Rect2(-69, -23, 138, 23)),
		Catalog._prop(RACK_ID, RACK_ID, RACK_FOOT, Vector2(133, 77), Rect2(-59, -20, 118, 20)),
		Catalog._prop(BARREL_ID, BARREL_ID, Vector2(670, 469), Vector2(62, 77), Rect2(-26, -25, 52, 25)),
		Catalog._prop(HOME_CHEST_ID, HOME_CHEST_ID, HOME_CHEST, Vector2(94, 50), Rect2(-42, -17, 84, 15)),
		Catalog._prop("flora_bed", "bed", HOME_BED, Vector2(63, 92), Rect2(-28, -65, 56, 63)),
		Catalog._prop("flora_home_window", "window", Vector2(173, 261), Vector2(57, 51), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM, HOME_DOOR, HOME], "props": props, "obstacles": obstacles, "markers": [],
		"outline": PackedVector2Array([
			ROOM.position, Vector2(ROOM.end.x, ROOM.position.y), ROOM.end, Vector2(ROOM.position.x, ROOM.end.y),
			HOME_DOOR.end, Vector2(HOME.end.x, HOME_DOOR.end.y), HOME.end, Vector2(HOME.position.x, HOME.end.y),
			HOME.position, Vector2(HOME.end.x, HOME.position.y), HOME_DOOR.position,
			Vector2(ROOM.position.x, HOME_DOOR.position.y),
		]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar aos canteiros", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0, "floor_palette": FLAGSTONE,
		"wall_color": Color("8f9d87"), "wall_shade": Color("7f896f"),
		"wood_color": Color("6a6044"), "void_color": Color("1c2b23"),
	}

static func destination(minutes: float, raining: bool) -> Dictionary:
	if minutes < 410.0 or minutes >= BEDTIME:
		return _task(AREA, "home", HOME_STATION, "Recolhendo-se no quarto")
	if minutes < 420.0 or minutes >= 1150.0:
		return _task(AREA, "shelter", RACK_STATION, "Protegendo as mudas")
	if raining or (minutes >= 543.0 and minutes < 688.0):
		return _task(AREA, POTTING_SHIFT, POTTING_STATION, "Preparando as mudas")
	if minutes >= 798.0 and minutes < 987.0:
		return _task(AREA, "check", RACK_STATION, "Conferindo as mudas da estufa")
	if minutes < 543.0 or minutes >= 987.0:
		return _task(EXTERIOR, "beds", GARDEN_APPROACH, "Cuidando dos canteiros de Verdelume")
	return _task(EXTERIOR, "break", LUNCH_SPOT, "Descansando junto à trilha")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem) -> void:
	_draw_flagstones(owner)
	_draw_glazing(owner)
	var mat := Rect2(151, 412, 87, 43)
	owner.draw_rect(mat, Color("546a57"))
	owner.draw_rect(mat.grow(-2), Color("809583"))
	for x: int in range(158, 233, 8):
		owner.draw_line(Vector2(x, 418), Vector2(x, 447), Color("b2ad89"))
	for x: int in range(310, 680, 52):
		owner.draw_rect(Rect2(x, 226, 46, 46), Color(0.86, 0.92, 0.68, 0.10))
		owner.draw_rect(Rect2(x + 5, 272, 39, 17), Color(0.86, 0.92, 0.68, 0.06))
	var trough := Rect2(699, 240, 12, 214)
	owner.draw_rect(trough, Color("666b57"))
	owner.draw_rect(trough.grow(-3), Color("7d9482"))
	for y: int in range(244, 453, 5):
		owner.draw_line(Vector2(701, y), Vector2(709, y), Color("9da08b"), 2.0)

static func _draw_flagstones(owner: CanvasItem) -> void:
	owner.draw_rect(ROOM, Color("797a68"))
	for row: int in range(int(ROOM.size.y) / 32):
		for column: int in range(-1, int(ROOM.size.x) / 32):
			var shifted := ROOM.position + Vector2(column * 32 + (row % 2) * 16, row * 32)
			var slab := Rect2(shifted, Vector2(31, 31)).intersection(ROOM)
			if not slab.has_area():
				continue
			var color := FLAGSTONE[posmod(column * 3 + row * 5 + column * row, FLAGSTONE.size())]
			owner.draw_rect(slab, color)
			owner.draw_line(slab.position, Vector2(slab.end.x - 1, slab.position.y), color.lightened(0.14))
			if (row + column) % 5 == 0 and slab.size.x > 21:
				var mark := slab.position + Vector2(9, 19)
				owner.draw_line(mark, mark + Vector2(7, 2), color.darkened(0.11))

static func _draw_glazing(owner: CanvasItem) -> void:
	var window := Rect2(ROOM.position + Vector2(12, -56), Vector2(ROOM.size.x - 24, 51))
	owner.draw_rect(window, Color("565b47"))
	for column: int in 8:
		var pane := Rect2(window.position + Vector2(4 + column * 52, 3), Vector2(48, 44))
		owner.draw_rect(pane, PANE[column % PANE.size()])
		owner.draw_rect(Rect2(pane.position, Vector2(48, 2)), Color("c2c9ad"))
		owner.draw_line(pane.position + Vector2(3, 21), pane.position + Vector2(26, 2), Color("bcc9b2"), 2.0)
		owner.draw_line(pane.position + Vector2(0, 23), pane.position + Vector2(48, 23), Color("677660"), 2.0)
