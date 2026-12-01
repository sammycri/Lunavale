extends RefCounted

const Catalog := preload("res://scripts/interior_catalog.gd")
const EmaHome := preload("res://scripts/e3_ema_home.gd")
const AREA := "marsh_house"
const OWNER := "ema"
const EXTERIOR := "marsh"
const CABINET_ID := "ema_linen_cabinet"
const BASKET_ID := "lume_reed_bed"
const ROOM_ART := {
	CABINET_ID: "res://assets/art/e3_brejo_manso/ema_linen_cabinet.png",
	BASKET_ID: "res://assets/art/e3_brejo_manso/lume_reed_bed.png",
}
const CABINET_FOOT := Vector2(602, 396)
const BASKET_FOOT := Vector2(670, 494)
const FOLDING := CABINET_FOOT + Vector2(0, 21)
const LINEN_SHIFT := "linen"
const REQUEST_ID := "s08"
const REQUEST_LINES := {
	"offered": "Separei uma manta seca para Lume. Quero erguer o abrigo acima do piso úmido. Você toparia trazer dez madeiras?",
	"accepted": "A manta está seca. Quando tiver as dez madeiras, traga aqui para eu levantar o abrigo.",
	"ready": "A madeira na sua mochila dá para o estrado inteiro. Quer me entregar as dez peças?",
	"completed": "A manta passou a noite seca no estrado. Pela manhã, Lume ainda não queria sair de lá.",
}
const BED_CHECK := BASKET_FOOT + Vector2(-43, 3)
const PORCH := Vector2(1139, 453)
const BOARDWALK := Vector2(1047, 490)
const STROLL := Vector2(1230, 544)
const WORK_SURFACES := {FOLDING: CABINET_FOOT + Vector2(0, -44)}

static func furnish(plan: Dictionary) -> Dictionary:
	plan.props = plan.props.filter(func(prop: Dictionary) -> bool:
		return prop.id not in ["tea_table", "pet_bed", "living_rug"])
	plan.props.append(Catalog._prop(CABINET_ID, CABINET_ID, CABINET_FOOT, Vector2(110, 68),
		Rect2(-48, -25, 96, 25)))
	plan.props.append(Catalog._prop("pet_bed", BASKET_ID, BASKET_FOOT, Vector2(73, 39),
		Rect2(-27, -17, 54, 17)))
	plan.props.append(Catalog._prop("tidal_boot_bench", "tidal_boot_bench", Vector2(611, 528), Vector2(75, 41),
		Rect2(-31, -17, 62, 15)))
	plan.obstacles.clear()
	for prop: Dictionary in plan.props:
		plan.obstacles.append_array(prop.footprints)
	plan.wall_color = Color("a5b3a0")
	plan.wall_shade = Color("65877e")
	plan.wood_color = Color("584f40")
	plan.void_color = Color("182c2b")
	return plan

static func destination(minutes: float, raining: bool, adopted: bool) -> Dictionary:
	if minutes < 410.0 or minutes >= EmaHome.BEDTIME:
		return _task(EmaHome.AREA, "rest", EmaHome.REST, "Recolhendo-se em casa")
	if not adopted:
		if raining or minutes < 495.0 or minutes >= 1020.0:
			return _task(EXTERIOR, "porch", PORCH, "Conferindo o batente da casa")
		if minutes < 730.0:
			return _task(EXTERIOR, "boardwalk", BOARDWALK, "Conferindo as tábuas da passarela")
		if minutes < 800.0:
			return _task(EXTERIOR, "break", Vector2(1186, 503), "Fazendo uma pausa ao fim da passarela")
		return _task(EXTERIOR, "walk", STROLL, "Caminhando entre os juncos")
	if minutes < 480.0 or minutes >= 1080.0:
		return _task(AREA, "basket", BED_CHECK, "Conferindo a cesta de Lume")
	if raining or minutes < 660.0 or (minutes >= 795.0 and minutes < 945.0):
		return _task(AREA, LINEN_SHIFT, FOLDING, "Separando panos secos")
	if minutes < 795.0:
		return _task(EXTERIOR, "break", BOARDWALK, "Fazendo uma pausa na passarela")
	return _task(EXTERIOR, "walk", STROLL, "Caminhando entre os juncos")

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area": area, "key": key, "target": target, "label": label}

static func draw_details(owner: CanvasItem) -> void:
	var wainscot := Rect2(272, 191, 480, 24)
	owner.draw_rect(wainscot, Color("6e8c80"))
	for x: int in range(274, 752, 16):
		owner.draw_line(Vector2(x, 194), Vector2(x, 212), Color("607d73"))
	owner.draw_rect(Rect2(272, 191, 480, 3), Color("8da193"))
	var rug := Rect2(473, 435, 110, 50)
	owner.draw_rect(rug, Color("435e57"))
	owner.draw_rect(rug.grow(-3), Color("6b8174"))
	for y: int in [443, 474]:
		owner.draw_line(Vector2(479, y), Vector2(576, y), Color("ba9c71"))
	for x: int in range(484, 576, 13):
		owner.draw_line(Vector2(x, 465), Vector2(x, 452), Color("c9ab7a"))
		owner.draw_line(Vector2(x, 459), Vector2(x + 3, 455), Color("c9ab7a"))
		owner.draw_line(Vector2(x, 462), Vector2(x - 3, 458), Color("c9ab7a"))
