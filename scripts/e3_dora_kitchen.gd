extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const AREA := "dora_kitchen"
const OWNER := "dora"
const EXTERIOR := "town"
const FACADE_ID := "dora_kitchen_front"
const FACADE_SOURCE := "res://assets/art/e3_lunavale/dora_kitchen_front.geometry.json"
const SILL := Vector2(1160, 806)
const ENTRY := Vector2(512, 500)
const COUNTER_ID := "dora_prep_island"
const HEARTH_ID := "dora_stone_hearth"
const MEAL_TABLE_ID := "dora_meal_table"
const RECIPE_BUREAU := "dora_recipe_bureau"
const TOY_CUPBOARD := "teo_toy_cupboard"
const ROOM_ART := {
	COUNTER_ID: "res://assets/art/e3_lunavale/dora_prep_island.png",
	HEARTH_ID: "res://assets/art/e3_lunavale/dora_stone_hearth.png",
	MEAL_TABLE_ID: "res://assets/art/e3_lunavale/dora_meal_table.png",
	RECIPE_BUREAU: "res://assets/art/e3_lunavale/dora_recipe_bureau.png",
	TOY_CUPBOARD: "res://assets/art/e3_lunavale/teo_toy_cupboard.png",
}
const ROOM := Rect2(272, 224, 480, 328)
const HALL := Rect2(752, 412, 160, 66)
const DORA_DOOR := Rect2(816, 376, 56, 36)
const DORA_ROOM := Rect2(808, 232, 184, 144)
const TEO_DOOR := Rect2(816, 478, 56, 36)
const TEO_ROOM := Rect2(808, 514, 184, 144)
const DORA_BED_FOOT := Vector2(947, 346)
const TEO_BED_FOOT := Vector2(848, 638)
const BUREAU_FOOT := Vector2(856, 304)
const TOY_FOOT := Vector2(946, 586)
const DORA_REST := Vector2(898, 340)
const TEO_REST := Vector2(902, 609)
const DORA_BEDTIME := 1180.0
const COUNTER_FOOT := Vector2(526, 401)
const HEARTH_FOOT := Vector2(382, 301)
const MEAL_TABLE_FOOT := Vector2(367, 491)
const COOK_STATION := HEARTH_FOOT + Vector2(0, 40)
const COUNTER_STATION := COUNTER_FOOT + Vector2(0, 24)
const HEARTH_SHIFT := "hearth"
const PREP_SHIFT := "prep"
const GREETING := "O ensopado do vale leva nabo e erva. Posso mostrar a receita, ou servir uma porção da panela."
const WORK_SURFACES := {COUNTER_STATION: COUNTER_FOOT + Vector2(21, -45)}
const COMMUNITY_SEAT := Vector2(971, 584)
const FRONT_STEP := SILL + Vector2(-43, 42)
const SIGN_ID := "dora_kitchen_sign"
const SIGN_FOOT := Vector2(1018, 827)
const APPROACH := [
	Vector2(924, 674), Vector2(944, 728), Vector2(978, 781), Vector2(1021, 835),
	Vector2(1160, 848), SILL,
]

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(HEARTH_ID, HEARTH_ID, HEARTH_FOOT, Vector2(125, 89), Rect2(-55, -28, 110, 28)),
		Catalog._prop(COUNTER_ID, COUNTER_ID, COUNTER_FOOT, Vector2(156, 71), Rect2(-68, -30, 136, 30)),
		Catalog._prop("dry_stores", "bookshelf", Vector2(674, 291), Vector2(58, 74), Rect2(-24, -16, 48, 16)),
		Catalog._prop("dora_window", "window", Vector2(550, 216), Vector2(67, 53), Rect2(), true),
		Catalog._prop(MEAL_TABLE_ID, MEAL_TABLE_ID, MEAL_TABLE_FOOT, Vector2(113, 55), Rect2(-49, -26, 98, 26)),
		Catalog._prop("dora_bed", "bed", DORA_BED_FOOT, Vector2(64, 92), Rect2(-28, -65, 56, 63)),
		Catalog._prop(RECIPE_BUREAU, RECIPE_BUREAU, BUREAU_FOOT, Vector2(92, 55), Rect2(-40, -18, 80, 15)),
		Catalog._prop("dora_bedroom_window", "window", Vector2(932, 224), Vector2(58, 50), Rect2(), true),
		Catalog._prop("teo_bed", "bed", TEO_BED_FOOT, Vector2(59, 84), Rect2(-26, -59, 52, 57)),
		Catalog._prop(TOY_CUPBOARD, TOY_CUPBOARD, TOY_FOOT, Vector2(83, 50), Rect2(-36, -17, 72, 14)),
		Catalog._prop("teo_bedroom_window", "window", Vector2(951, 506), Vector2(58, 50), Rect2(), true),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM, HALL, DORA_DOOR, DORA_ROOM, TEO_DOOR, TEO_ROOM], "props": props, "obstacles": obstacles,
		"markers": [{"id": "kitchen", "label": "Fogão de Dora • preparar refeições",
			"pos": HEARTH_FOOT + Vector2(0, 22), "kind": "interact"}],
		"outline": _outline(),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar à praça", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("ac8869"), Color("a48367"), Color("a8896f"), Color("9d7d61")],
		"wall_color": Color("ccb79a"), "wall_shade": Color("a7826f"),
		"wood_color": Color("745048"), "void_color": Color("242824"),
	}

static func _outline() -> PackedVector2Array:
	return PackedVector2Array([
		ROOM.position, Vector2(ROOM.end.x, ROOM.position.y), HALL.position,
		Vector2(DORA_DOOR.position.x, HALL.position.y), DORA_DOOR.position,
		Vector2(DORA_ROOM.position.x, DORA_ROOM.end.y), DORA_ROOM.position,
		Vector2(DORA_ROOM.end.x, DORA_ROOM.position.y), DORA_ROOM.end,
		Vector2(DORA_DOOR.end.x, DORA_DOOR.position.y), Vector2(DORA_DOOR.end.x, HALL.position.y),
		Vector2(HALL.end.x, HALL.position.y), HALL.end, Vector2(TEO_DOOR.end.x, HALL.end.y),
		TEO_DOOR.end, Vector2(TEO_ROOM.end.x, TEO_ROOM.position.y), TEO_ROOM.end,
		Vector2(TEO_ROOM.position.x, TEO_ROOM.end.y), TEO_ROOM.position,
		Vector2(TEO_DOOR.position.x, TEO_DOOR.end.y), TEO_DOOR.position,
		Vector2(ROOM.end.x, HALL.end.y), ROOM.end, Vector2(ROOM.position.x, ROOM.end.y),
	])

static func destination(minutes: float, raining: bool) -> Dictionary:
	if minutes < 415.0 or minutes >= DORA_BEDTIME:
		return _task(AREA, "rest", DORA_REST, "Recolhendo-se no quarto")
	if minutes < 492.0 or minutes >= 1140.0:
		return _task(AREA, HEARTH_SHIFT, COOK_STATION, "Cuidando do fogo e das panelas")
	if raining or minutes < 700.0 or (minutes >= 800.0 and minutes < 1060.0):
		return _task(AREA, PREP_SHIFT, COUNTER_STATION, "Preparando as refeições da praça")
	if minutes < 800.0:
		return _task(EXTERIOR, "meal", COMMUNITY_SEAT, "Fazendo uma pausa junto à mesa comunitária")
	return _task(EXTERIOR, "front", FRONT_STEP, "Tomando ar na frente da cozinha")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem) -> void:
	var tile_area := Rect2(281, 232, 462, 128)
	owner.draw_rect(tile_area.grow(3), Color("9a7767"))
	for row: int in range(8):
		for column: int in range(22):
			var tile := tile_area.position + Vector2(21 * column, 16 * row)
			var shade := Color("c6aa87") if (row + column) % 2 == 0 else Color("b79276")
			owner.draw_rect(Rect2(tile, Vector2(20, 15)), shade)
			if row % 3 == 0 and column % 3 == 0:
				owner.draw_rect(Rect2(tile + Vector2(9, 6), Vector2(3, 3)), Color("84665b"))
	var hearth_border := Rect2(303, 181, 166, 29)
	owner.draw_rect(hearth_border, Color("9f7961"))
	for x: int in range(305, 469, 12):
		owner.draw_rect(Rect2(x, 183, 10, 25), Color("bd997e"))
	owner.draw_rect(Rect2(303, 181, 166, 2), Color("d1ad8d"))
	var linen_rug := Rect2(865, 320, 64, 38)
	owner.draw_rect(linen_rug, Color("725c5c"))
	owner.draw_rect(linen_rug.grow(-2), Color("9e7978"))
	for y: int in [325, 330, 349, 354]:
		owner.draw_line(Vector2(870, y), Vector2(923, y), Color("ba9990"))
	var play_mat := Rect2(881, 590, 89, 53)
	owner.draw_rect(play_mat, Color("546c61"))
	owner.draw_rect(play_mat.grow(-2), Color("829280"))
	owner.draw_rect(play_mat.grow(-5), Color("9ca38a"), false)
	owner.draw_rect(play_mat.grow(-8), Color("647f76"), false)
