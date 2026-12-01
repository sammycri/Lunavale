extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const Archive := preload("res://scripts/e3_amelia_archive.gd")
const Kitchen := preload("res://scripts/e3_dora_kitchen.gd")
const AREA := "community_school"
const OWNER := "teo"
const EXTERIOR := "town"
const FACADE_ID := "lunavale_community_school"
const FACADE_SOURCE := "res://assets/art/e3_lunavale/lunavale_community_school.geometry.json"
const SILL := Vector2(1024, 320)
const SIGN_ID := "school_trailpost"
const SIGN_FOOT := Vector2(1063, 384)
const APPROACH := [Vector2(1024, 530), Vector2(1024, 403), SILL]
const ENTRY := Vector2(512, 480)
const ROOM := Rect2(290, 224, 444, 320)
const TABLE_ID := "teo_drawing_table"
const BOARD_ID := "teo_field_board"
const ROOM_ART := {
	TABLE_ID: "res://assets/art/e3_lunavale/teo_drawing_table.png",
	BOARD_ID: "res://assets/art/e3_lunavale/teo_field_board.png",
}
const TABLE_FOOT := Vector2(427, 360)
const DRAWING_STATION := TABLE_FOOT + Vector2(0, 22)
const DRAW_SHIFT := "draw"
const WORK_SURFACES := {DRAWING_STATION: TABLE_FOOT + Vector2(0, -32)}
const JOURNAL_POS := TABLE_FOOT + Vector2(49, 23)
const JOURNAL_MARKER := "teo_plaza_journal"
const STARTED := "e3_teo_plaza_started"
const FINISHED := "e3_teo_plaza_finished"
const SQUARE_STATION := Vector2(887, 636)
const ARCHIVE_STATION := Vector2(381, 422)
const MARKS := {
	"teo_well_mark": {
		"pos": Vector2(787, 634), "label": "Marca de balde",
		"line": "O aro do balde deixou um círculo úmido no chão. Téo desenhou o círculo, mas esqueceu a alça.",
	},
	"teo_chalk_mark": {
		"pos": Vector2(984, 608), "label": "Setas de giz",
		"line": "As setas de giz contornam o canto da mesa. Téo desenhou uma reta, mas deixou um espaço para corrigir.",
	},
}

static func build_room(outside: Vector2) -> Dictionary:
	var props: Array[Dictionary] = [
		Catalog._prop(TABLE_ID, TABLE_ID, TABLE_FOOT, Vector2(154, 67), Rect2(-64, -22, 128, 22)),
		Catalog._prop(BOARD_ID, BOARD_ID, Vector2(628, 225), Vector2(123, 65), Rect2(), true),
		Catalog._prop("school_window", "window", Vector2(420, 216), Vector2(72, 52), Rect2(), true),
		Catalog._prop("school_stool", "chair", Vector2(633, 375), Vector2(42, 43), Rect2(-15, -16, 30, 16)),
	]
	var obstacles: Array[Rect2] = []
	for prop: Dictionary in props:
		obstacles.append_array(prop.footprints)
	return {
		"region": AREA, "bounds": Catalog.BOUNDS, "rooms": [ROOM], "props": props, "obstacles": obstacles,
		"markers": [{"id": JOURNAL_MARKER, "pos": JOURNAL_POS, "label": "Caderno da praça", "kind": "interact"}],
		"outline": PackedVector2Array([ROOM.position, Vector2(ROOM.end.x, ROOM.position.y),
			ROOM.end, Vector2(ROOM.position.x, ROOM.end.y)]),
		"spawn": ENTRY,
		"portals": [{"id": "exit_" + AREA, "label": "Voltar à praça", "target": EXTERIOR,
			"trigger": Rect2(480, ROOM.end.y - 24, 64, 24), "arrival": outside}],
		"wall_height": 64.0,
		"floor_palette": [Color("aa9975"), Color("a29272"), Color("a99070"), Color("9b8c6f")],
		"wall_color": Color("b6b18f"), "wall_shade": Color("778c86"),
		"wood_color": Color("6c5b43"), "void_color": Color("2a3129"),
	}

static func destination(minutes: float, raining: bool) -> Dictionary:
	if minutes < 415.0 or minutes >= 1030.0:
		return _task(Kitchen.AREA, "home", Kitchen.TEO_REST, "Guardando os desenhos no quarto")
	if raining:
		return _task(Archive.AREA, "read", ARCHIVE_STATION, "Lendo no arquivo durante a chuva")
	if minutes >= 659.0 and minutes < 845.0:
		return _task(EXTERIOR, "yard", SQUARE_STATION, "Observando a praça")
	return _task(AREA, DRAW_SHIFT, DRAWING_STATION, "Desenhando o mapa da praça")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func mark_flag(id: String) -> String:
	return "e3_recorded_" + id

static func recorded_count(game: Node) -> int:
	var count := 0
	for id: String in MARKS:
		if game.flag(mark_flag(id)):
			count += 1
	return count

static func journal_line(game: Node) -> String:
	if game.flag(FINISHED):
		return "Agora dá para ver a alça do balde e a curva do caminho. Já pus a folha corrigida na parede."
	if not game.flag(STARTED):
		return "Desenhei o círculo do poço e as marcas de giz perto da mesa. Pode conferir comigo?"
	for id: String in MARKS:
		if not game.flag(mark_flag(id)):
			return "Olhe perto do poço e siga as setas junto à mesa. A gente guarda cada descoberta no caderno."
	return "Temos as duas observações. Pode deixar as anotações no caderno quando quiser."

static func draw_details(owner: CanvasItem, notes_recorded: bool) -> void:
	var rug := Rect2(339, 366, 162, 63)
	owner.draw_rect(rug, Color("6e7562"))
	owner.draw_rect(rug.grow(-3), Color("899284"))
	for y: int in [375, 381, 414, 420]:
		owner.draw_line(Vector2(345, y), Vector2(494, y), Color("abae91"), 2)
	for x: int in range(346, 496, 9):
		owner.draw_line(Vector2(x, 423), Vector2(x, 431), Color("928c78"))
	var paper := Rect2(496, 181, 28, 28)
	owner.draw_rect(paper.grow(1), Color("887356"))
	owner.draw_rect(paper, Color("dad0a9"))
	owner.draw_polyline(PackedVector2Array([Vector2(499, 204), Vector2(505, 193),
		Vector2(514, 198), Vector2(520, 190)]), Color("817358"))
	owner.draw_rect(Rect2(509, 179, 3, 3), Color("b19663"))
	if notes_recorded:
		var note := Rect2(531, 188, 22, 24)
		owner.draw_rect(note.grow(1), Color("947455"))
		owner.draw_rect(note, Color("e6d8b3"))
		owner.draw_arc(Vector2(541, 199), 5, -PI, 0.0, 6, Color("827052"), 1.0)
		owner.draw_line(Vector2(536, 199), Vector2(546, 199), Color("987c5c"))
		owner.draw_polyline(PackedVector2Array([Vector2(535, 207), Vector2(540, 205),
			Vector2(544, 208), Vector2(549, 205)]), Color("668875"))

static func draw_marks(owner: CanvasItem) -> void:
	var ring: Vector2 = MARKS.teo_well_mark.pos
	owner.draw_polyline(PackedVector2Array([ring + Vector2(-7, -1), ring + Vector2(-2, -4),
		ring + Vector2(5, -3), ring + Vector2(7, 1), ring + Vector2(2, 4),
		ring + Vector2(-5, 3), ring + Vector2(-7, -1)]), Color("607b71"), 2.0)
	var chalk: Vector2 = MARKS.teo_chalk_mark.pos
	for shift: Vector2 in [Vector2.ZERO, Vector2(14, 3)]:
		var at := chalk + shift
		owner.draw_polyline(PackedVector2Array([at + Vector2(-5, 2), at,
			at + Vector2(-4, -3)]), Color("d8c099"), 2.0)
