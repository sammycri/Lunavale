extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "lia_field_room"
const OWNER := "lia"
const EXTERIOR := "forest"
const FACADE_ID := "lia_field_room_front"
const FACADE_SOURCE := "res://assets/art/e3_bosque/lia_field_room_front.geometry.json"
const SILL := Vector2(1062, 471)
const SIGN_ID := "lia_field_room_sign"
const SIGN_FOOT := Vector2(1120, 549)
const APPROACH := [Vector2(1068, 548), Vector2(1062, 507), SILL]
const ENTRY := Vector2(512, 481)
const ROOM := Rect2(304, 224, 416, 320)
const HOME := Rect2(116, 272, 160, 211)
const HOME_DOOR := Rect2(276, 381, 28, 70)
const HOME_BED_FOOT := Vector2(155, 400)
const HOME_CHEST_FOOT := Vector2(221, 345)
const HOME_STATION := Vector2(219, 411)
const BEDTIME := 1220.0
const DESK_ID := "lia_observation_desk"
const PLANTS_ID := "lia_host_plant_stand"
const HOME_CHEST := "lia_herbarium_chest"
const ROOM_ART := {
	DESK_ID: "res://assets/art/e3_bosque/lia_observation_desk.png",
	PLANTS_ID: "res://assets/art/e3_bosque/lia_host_plant_stand.png",
	HOME_CHEST: "res://assets/art/e3_bosque/lia_herbarium_chest.png",
}
const DESK_FOOT := Vector2(438, 366)
const PLANTS_FOOT := Vector2(631, 303)
const NOTES_MARKER := "lia_field_notes"
const NOTES_APPROACH := DESK_FOOT + Vector2(-19, 25)
const DESK_STATION := DESK_FOOT + Vector2(82, 2)
const NOTES_SHIFT := "notes"
const WORK_SURFACES := {DESK_STATION: DESK_FOOT + Vector2(40, -45)}
const PLANTS_STATION := PLANTS_FOOT + Vector2(0, 28)
const CLEARING := Vector2(576, 477)
const FLOWER_PATH := Vector2(964, 571)
const PORCH := SILL + Vector2(-31, 34)
const REQUEST_ID := "s03"
const REQUEST_LINES := {
	"offered": "Estou comparando os desenhos das asas. Se trouxer três borboletas do Bosque, posso completar esta página.",
	"accepted": "Procure junto às flores da trilha. Com três borboletas, posso comparar os desenhos das asas.",
	"ready": "Você trouxe as três. Pode me entregar as borboletas pelo pedido quando quiser.",
	"completed": "As três borboletas estão desenhadas no caderno da mesa. Anotei onde procurar outras da mesma espécie.",
}

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(DESK_ID, DESK_ID, DESK_FOOT, Vector2(132, 80), Rect2(-56, -28, 112, 28)),
		Catalog._prop(PLANTS_ID, PLANTS_ID, PLANTS_FOOT, Vector2(98, 110), Rect2(-41, -19, 82, 19)),
		Catalog._prop("lia_greenhouse_window", "window", Vector2(623, 217), Vector2(76, 58), Rect2(), true),
		Catalog._prop("lia_bed", "bed", HOME_BED_FOOT, Vector2(61, 91), Rect2(-27, -65, 54, 63)),
		Catalog._prop(HOME_CHEST, HOME_CHEST, HOME_CHEST_FOOT, Vector2(88, 55), Rect2(-38, -20, 76, 17)),
		Catalog._prop("lia_home_window", "window", Vector2(171, 264), Vector2(59, 52), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM, HOME_DOOR, HOME], "props": props, "obstacles": obstacles,
		"markers": [{"id": NOTES_MARKER, "pos": NOTES_APPROACH, "label": "Caderno de campo", "kind": "interact"}],
		"outline": PackedVector2Array([
			ROOM.position, Vector2(ROOM.end.x, ROOM.position.y), ROOM.end, Vector2(ROOM.position.x, ROOM.end.y),
			HOME_DOOR.end, Vector2(HOME.end.x, HOME_DOOR.end.y), HOME.end, Vector2(HOME.position.x, HOME.end.y),
			HOME.position, Vector2(HOME.end.x, HOME.position.y), HOME_DOOR.position,
			Vector2(ROOM.position.x, HOME_DOOR.position.y),
		]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar ao Bosque", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("a48963"), Color("98815f"), Color("aa8d65"), Color("917b57")],
		"wall_color": Color("b6b78f"), "wall_shade": Color("7e9273"),
		"wood_color": Color("635642"), "void_color": Color("233128"),
	}

static func destination(minutes: float, raining: bool, has_net: bool) -> Dictionary:
	if minutes < 410.0 or minutes >= BEDTIME:
		return _task(AREA, "rest", HOME_STATION, "Recolhendo-se no quarto")
	if not has_net and minutes >= 420.0 and minutes < 570.0:
		var site := PORCH if raining else CLEARING
		return _task(EXTERIOR, "loan", site, "Ensinando visitantes a usar a rede")
	if minutes < 460.0 or minutes >= 1155.0:
		return _task(AREA, "plants", PLANTS_STATION, "Cuidando das plantas que atraem borboletas")
	if raining or (minutes >= 510.0 and minutes < 700.0) or (minutes >= 828.0 and minutes < 1050.0):
		return _task(AREA, NOTES_SHIFT, DESK_STATION, "Passando as observações para o caderno")
	if minutes < 510.0:
		return _task(EXTERIOR, "survey", CLEARING, "Observando as asas perto da figueira")
	return _task(EXTERIOR, "trail", FLOWER_PATH, "Observando os insetos da trilha")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem) -> void:
	var ledge := Rect2(581, 228, 121, 95)
	owner.draw_rect(ledge.grow(2), Color("746b53"))
	for row: int in range(5):
		for column: int in range(6):
			var origin := ledge.position + Vector2(column * 20, row * 19)
			var tint := Color("ac935f") if (row + column) % 2 == 0 else Color("978e64")
			owner.draw_rect(Rect2(origin, Vector2(19, 18)), tint)
	var runner := Rect2(463, 460, 98, 46)
	owner.draw_rect(runner, Color("4e604e"))
	owner.draw_rect(runner.grow(-3), Color("74805d"))
	for x: int in range(472, 553, 8):
		owner.draw_line(Vector2(x, 466), Vector2(x, 500), Color("84916a"))
	for y: int in [469, 497]:
		owner.draw_line(Vector2(469, y), Vector2(554, y), Color("b6a574"))
	var bedside := Rect2(145, 407, 103, 45)
	owner.draw_rect(bedside, Color("4e5e46"))
	owner.draw_rect(bedside.grow(-2), Color("7b815e"))
	owner.draw_rect(bedside.grow(-7), Color("a09e74"), false)
	for x: int in range(153, 241, 16):
		var at := Vector2(x, 431)
		owner.draw_line(at + Vector2(-3, 5), at + Vector2(4, -5), Color("c1b88b"))
		owner.draw_line(at + Vector2(-2, 1), at - Vector2(4, 3), Color("a7ac7d"))
