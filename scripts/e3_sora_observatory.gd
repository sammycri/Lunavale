extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "sora_observatory"
const OWNER := "sora"
const EXTERIOR := "lake"
const FACADE_ID := "sora_observatory_front"
const FACADE_SOURCE := "res://assets/art/e3_lago_sereno/sora_observatory_front.geometry.json"
const SILL := Vector2(1427, 441)
const SIGN_ID := "sora_observatory_sign"
const SIGN_FOOT := Vector2(1377, 520)
const APPROACH := [Vector2(1316, 508), Vector2(1396, 503), Vector2(1427, 477), SILL]
const ENTRY := Vector2(512, 480)
const ROOM := Rect2(304, 224, 416, 320)
const HOME := Rect2(762, 280, 186, 186)
const HOME_DOOR := Rect2(720, 365, 42, 68)
const HOME_BED_FOOT := Vector2(893, 439)
const HOME_CABINET_FOOT := Vector2(814, 345)
const HOME_STATION := Vector2(825, 413)
const BEDTIME := 1285.0
const HOME_CABINET := "sora_planisphere_cabinet"
const SCOPE_ID := "sora_lake_telescope"
const DESK_ID := "sora_shore_desk"
const ROOM_ART := {
	SCOPE_ID: "res://assets/art/e3_lago_sereno/sora_lake_telescope.png",
	DESK_ID: "res://assets/art/e3_lago_sereno/sora_shore_desk.png",
	HOME_CABINET: "res://assets/art/e3_lago_sereno/sora_planisphere_cabinet.png",
}
const DESK_FOOT := Vector2(430, 366)
const SCOPE_FOOT := Vector2(631, 324)
const DESK_STATION := DESK_FOOT + Vector2(76, 4)
const SCOPE_STATION := SCOPE_FOOT + Vector2(-39, 24)
const DESK_SHIFT := "compare"
const SCOPE_SHIFT := "scope"
const GREETINGS := {
	"day": "De dia, sigo a corrente para ter com que comparar as luzes. Anote o sentido dela no caderno, se quiser.",
	"rain": "Hoje a chuva parte o reflexo. Vou guardar esse desenho ao lado do que vi no céu limpo.",
	"night": "Algumas luzes sobem contra a corrente. Separei essa página da anotação que fiz de dia.",
}
const WORK_SURFACES := {DESK_STATION: DESK_FOOT + Vector2(38, -43)}
const NOTES_MARKER := "sora_observation_log"
const NOTES_APPROACH := DESK_FOOT + Vector2(-10, 24)
const LOOKOUT_MARKER := "sora_lake_watch"
const LOOKOUT := Vector2(1095, 746)
const EVENING_POST := Vector2(1100, 787)
const BREAK_POST := Vector2(1356, 472)
const LIGHTS := [Vector2(1193, 736), Vector2(1238, 758), Vector2(1292, 785), Vector2(1256, 815)]
const NOTES := {
	"day": {"title": "Corrente diurna", "line": "A água segue para o sul junto à margem. De dia, o brilho acompanha o vento e as ondulações."},
	"rain": {"title": "Chuva no lago", "line": "A chuva corta o reflexo em manchas curtas. Hoje faltam intervalos claros para comparar as luzes."},
	"night": {"title": "Luzes ao anoitecer", "line": "As luzes baixas surgem em pulsos. Algumas sobem contra a corrente. Anotei onde apareceram."},
}

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(DESK_ID, DESK_ID, DESK_FOOT, Vector2(147, 82), Rect2(-64, -26, 128, 26)),
		Catalog._prop(SCOPE_ID, SCOPE_ID, SCOPE_FOOT, Vector2(88, 111), Rect2(-30, -20, 59, 20)),
		Catalog._prop("sora_window", "window", Vector2(615, 216), Vector2(73, 56), Rect2(), true),
		Catalog._prop("sora_charts", "bookshelf", Vector2(353, 288), Vector2(56, 69), Rect2(-23, -14, 46, 14)),
		Catalog._prop("sora_bed", "bed", HOME_BED_FOOT, Vector2(65, 91), Rect2(-28, -68, 56, 65)),
		Catalog._prop(HOME_CABINET, HOME_CABINET, HOME_CABINET_FOOT, Vector2(87, 61), Rect2(-35, -20, 70, 17)),
		Catalog._prop("sora_home_window", "window", Vector2(891, 274), Vector2(62, 53), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM, HOME_DOOR, HOME], "props": props, "obstacles": obstacles,
		"markers": [{"id": NOTES_MARKER, "pos": NOTES_APPROACH, "label": "Caderno de Sora", "kind": "interact"}],
		"outline": PackedVector2Array([
			ROOM.position, Vector2(ROOM.end.x, ROOM.position.y), HOME_DOOR.position,
			Vector2(HOME.position.x, HOME_DOOR.position.y), HOME.position,
			Vector2(HOME.end.x, HOME.position.y), HOME.end, Vector2(HOME.position.x, HOME.end.y),
			HOME_DOOR.end, Vector2(ROOM.end.x, HOME_DOOR.end.y), ROOM.end,
			Vector2(ROOM.position.x, ROOM.end.y),
		]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar ao Lago Sereno", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("9a897a"), Color("8e8276"), Color("a08c78"), Color("938274")],
		"wall_color": Color("afaea6"), "wall_shade": Color("767b89"),
		"wood_color": Color("544f62"), "void_color": Color("242a36"),
	}

static func destination(minutes: float, raining: bool) -> Dictionary:
	if minutes < 380.0 or minutes >= BEDTIME:
		return _task(AREA, "rest", HOME_STATION, "Recolhendo-se no quarto")
	if raining or (minutes >= 400.0 and minutes < 675.0) or (minutes >= 770.0 and minutes < 1020.0):
		return _task(AREA, DESK_SHIFT, DESK_STATION, "Comparando as anotações da margem")
	if minutes >= 675.0 and minutes < 770.0:
		return _task(EXTERIOR, "break", BREAK_POST, "Tomando ar antes da próxima anotação")
	if minutes >= 1020.0 and minutes < 1190.0:
		return _task(EXTERIOR, "shore", EVENING_POST, "Observando as luzes junto à água")
	return _task(AREA, SCOPE_SHIFT, SCOPE_STATION, "Ajustando a luneta")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func condition(minutes: float, raining: bool) -> String:
	if raining:
		return "rain"
	return "night" if minutes >= 1080.0 or minutes < 360.0 else "day"

static func note_flag(key: String) -> String:
	return "observed_lake_" + key

static func draw_details(owner: CanvasItem) -> void:
	var rug := Rect2(557, 260, 128, 92)
	owner.draw_rect(rug, Color("53546c"))
	owner.draw_rect(rug.grow(-3), Color("676d86"))
	for point: Vector2 in [Vector2(577, 278), Vector2(661, 278), Vector2(577, 334), Vector2(661, 334)]:
		owner.draw_colored_polygon(PackedVector2Array([point + Vector2(-4, 0), point + Vector2(0, -5),
			point + Vector2(4, 0), point + Vector2(0, 5)]), Color("c0b5ae"))
	var pinned_map := Rect2(495, 176, 66, 34)
	owner.draw_rect(pinned_map, Color("6c5d5a"))
	owner.draw_rect(pinned_map.grow(-3), Color("c4b497"))
	owner.draw_polyline(PackedVector2Array([Vector2(503, 203), Vector2(519, 197), Vector2(528, 187),
		Vector2(542, 190), Vector2(552, 183)]), Color("628992"), 2.0)
	var home_rug := Rect2(786, 387, 72, 61)
	owner.draw_rect(home_rug, Color("4c5466"))
	owner.draw_rect(home_rug.grow(-2), Color("616982"))
	for spot: Vector2 in [Vector2(804, 400), Vector2(832, 410), Vector2(816, 433), Vector2(843, 428)]:
		owner.draw_line(spot - Vector2(3, 0), spot + Vector2(3, 0), Color("b3aba5"))
		owner.draw_line(spot - Vector2(0, 3), spot + Vector2(0, 3), Color("b3aba5"))

static func draw_lights(owner: CanvasItem, elapsed: float) -> void:
	for index: int in range(LIGHTS.size()):
		var t := elapsed * 1.4 - float(index) * 0.9
		var at: Vector2 = LIGHTS[index] + Vector2(sin(t * 0.42) * 9.0, sin(t * 0.55) * 4.0).round()
		var brightness := 0.45 + 0.42 * (0.5 + 0.5 * sin(t))
		owner.draw_rect(Rect2(at - Vector2(5, 1), Vector2(11, 3)), Color(0.38, 0.76, 0.86, brightness * 0.4))
		owner.draw_rect(Rect2(at - Vector2(1, 2), Vector2(3, 4)), Color(0.65, 0.91, 0.92, brightness))
		owner.draw_line(at + Vector2(-3, 5), at + Vector2(3, 5), Color(0.53, 0.78, 0.88, brightness * 0.45))
