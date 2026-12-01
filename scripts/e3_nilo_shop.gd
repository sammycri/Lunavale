extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "nilo_shop"
const OWNER := "nilo"
const EXTERIOR := "town"
const FACADE_ID := "town_east_shop"
const FACADE_SOURCE := "res://assets/art/e2_route/town_east_shop.geometry.json"
const SILL := Vector2(1216, 416)
const ENTRY := Vector2(512, 467)
const SHOP := Rect2(304, 224, 416, 304)
const HOME := Rect2(504, 80, 216, 122)
const HOME_DOOR := Rect2(621, 202, 62, 22)
const BED_FOOT := Vector2(551, 177)
const LEDGER_FOOT := Vector2(663, 142)
const HOME_STATION := Vector2(610, 164)
const BEDTIME := 1200.0
const OPENS := 420.0
const LUNCH_START := 685.0
const LUNCH_END := 770.0
const CLOSE_CLEAR := 1010.0
const CLOSE_RAIN := 1145.0
const COUNTER_ID := "nilo_counter"
const CABINET_ID := "nilo_seed_cabinet"
const TRAY_ID := "nilo_seed_tray"
const LEDGER_ID := "nilo_home_ledger"
const ROOM_ART := {
	COUNTER_ID: "res://assets/art/e3_lunavale/nilo_counter.png",
	CABINET_ID: "res://assets/art/e3_lunavale/nilo_seed_cabinet.png",
	TRAY_ID: "res://assets/art/e3_lunavale/nilo_seed_tray.png",
	LEDGER_ID: "res://assets/art/e3_lunavale/nilo_home_ledger.png",
}
const COUNTER_FOOT := Vector2(520, 362)
const COUNTER_STATION := Vector2(610, 354)
const COUNTER_SHIFT := "shop"
const COUNTER_GREETING := "Separei os envelopes desta estação. Se for plantar hoje, veja o prazo da colheita antes de escolher."
const FREIGHT_MARKER := "nilo_receber_frete"
const FREIGHT_APPROACH := Vector2(577, 396)
const WORK_SURFACES := {COUNTER_STATION: COUNTER_FOOT + Vector2(66, -32)}
const CABINET_STATION := Vector2(350, 306)
const OUTSIDE_TRAYS := Vector2(1302, 478)
const MARKET_BREAK := Vector2(1056, 608)
const STRAW_RUNNER := Rect2(470, 473, 84, 22)

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(CABINET_ID, CABINET_ID, Vector2(350, 279), Vector2(60, 101), Rect2(-25, -19, 50, 19)),
		Catalog._prop(COUNTER_ID, COUNTER_ID, COUNTER_FOOT, Vector2(153, 55), Rect2(-70, -24, 140, 24)),
		Catalog._prop(TRAY_ID, TRAY_ID, Vector2(370, 406), Vector2(86, 56), Rect2(-36, -21, 72, 21)),
		Catalog._prop("south_stock", "chest", Vector2(668, 448), Vector2(58, 43), Rect2(-25, -17, 50, 17)),
		Catalog._prop("seed_window", "window", Vector2(424, 217), Vector2(69, 51), Rect2(), true),
		Catalog._prop("nilo_bed", "bed", BED_FOOT, Vector2(63, 92), Rect2(-27, -66, 54, 64)),
		Catalog._prop(LEDGER_ID, LEDGER_ID, LEDGER_FOOT, Vector2(90, 75), Rect2(-39, -19, 78, 16)),
		Catalog._prop("nilo_room_window", "window", Vector2(604, 72), Vector2(62, 53), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [SHOP, HOME_DOOR, HOME], "props": props, "obstacles": obstacles,
		"markers": [{"id": FREIGHT_MARKER, "pos": FREIGHT_APPROACH, "label": "Recebimento da loja", "kind": "interact"}],
		"outline": PackedVector2Array([
			SHOP.position, Vector2(HOME_DOOR.position.x, SHOP.position.y), HOME_DOOR.position,
			Vector2(HOME.position.x, HOME.end.y), HOME.position,
			Vector2(HOME.end.x, HOME.position.y), HOME.end, Vector2(HOME_DOOR.end.x, HOME.end.y),
			HOME_DOOR.end, Vector2(SHOP.end.x, SHOP.position.y), SHOP.end,
			Vector2(SHOP.position.x, SHOP.end.y),
		]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar à praça", "target": EXTERIOR,
			"trigger": Rect2(480, SHOP.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0, "floor_palette": [Color("ac895d"), Color("aa8659"), Color("b28f60"), Color("a58258")],
		"wall_color": Color("c2c4a0"), "wall_shade": Color("899377"),
		"wood_color": Color("70553d"), "void_color": Color("202a21"),
	}

static func destination(minutes: float, raining: bool) -> Dictionary:
	if minutes < 405.0 or minutes >= BEDTIME:
		return _task(AREA, "rest", HOME_STATION, "Recolhendo-se no quarto")
	if minutes < OPENS or minutes >= CLOSE_RAIN:
		return _task(AREA, "inventory", CABINET_STATION, "Conferindo o estoque de sementes")
	if raining or minutes < LUNCH_START or (minutes >= LUNCH_END and minutes < CLOSE_CLEAR):
		return _task(AREA, COUNTER_SHIFT, COUNTER_STATION, "Separando sementes e atendendo no balcão")
	if minutes < LUNCH_END:
		return _task(EXTERIOR, "lunch", MARKET_BREAK, "Fazendo uma pausa na praça")
	return _task(EXTERIOR, "trays", OUTSIDE_TRAYS, "Conferindo os canteiros da loja")

static func catalog_note(minutes: float, raining: bool) -> String:
	var next_visit := "Compras e vendas no balcão da loja de sementes."
	if minutes < OPENS:
		return "%s Abro às %s." % [next_visit, _time_label(OPENS)]
	if not raining and minutes >= LUNCH_START and minutes < LUNCH_END:
		return "%s Volto da pausa às %s." % [next_visit, _time_label(LUNCH_END)]
	if minutes >= (CLOSE_RAIN if raining else CLOSE_CLEAR):
		return "%s Abro amanhã às %s." % [next_visit, _time_label(OPENS)]
	return next_visit

static func _time_label(minutes: float) -> String:
	var total := int(minutes)
	return "%dh" % (total / 60) if total % 60 == 0 else "%dh%02d" % [total / 60, total % 60]

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem) -> void:
	owner.draw_rect(STRAW_RUNNER, Color("887043"))
	owner.draw_rect(STRAW_RUNNER.grow(-2), Color("b3975c"))
	for x: int in range(475, 552, 5):
		owner.draw_line(Vector2(x, 477), Vector2(x, 490), Color("8d7549"))
	owner.draw_rect(Rect2(461, 174, 40, 37), Color("6c573f"))
	owner.draw_rect(Rect2(464, 177, 34, 31), Color("ccb88e"))
	# Three seed samples on Nilo's seasonal chart.
	for x: int in [470, 481, 491]:
		owner.draw_rect(Rect2(x - 4, 182, 9, 16), Color("a88e66"))
		owner.draw_line(Vector2(x, 195), Vector2(x, 186), Color("556c46"), 2.0)
		owner.draw_line(Vector2(x, 191), Vector2(x - 3, 187), Color("627c4e"), 2.0)
		owner.draw_line(Vector2(x, 191), Vector2(x + 3, 187), Color("627c4e"), 2.0)
	var home_rug := Rect2(589, 153, 104, 39)
	owner.draw_rect(home_rug, Color("69714d"))
	owner.draw_rect(home_rug.grow(-2), Color("849363"))
	for y: int in [159, 185]:
		owner.draw_line(Vector2(594, y), Vector2(687, y), Color("c4b48b"))
	for x: int in range(603, 684, 12):
		owner.draw_rect(Rect2(x, 170, 3, 5), Color("b1a37b"))
