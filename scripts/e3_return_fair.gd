extends RefCounted

const ID := "return_fair"
const GOODS_ART := preload("res://assets/art/e3_lunavale/return_fair_goods.png")
const BOARD := Vector2(722, 604)
const GOODS := [
	{"name": "Nabos", "at": Vector2(742, 678)},
	{"name": "Cenouras", "at": Vector2(815, 717)},
	{"name": "Morangos", "at": Vector2(903, 685)},
]
const DAY_FLAG := "e3_return_fair_day"
const BASKETS_FLAG := "e3_return_fair_baskets"
const HELD_FLAG := "e3_return_fair_held"
const ALL_BASKETS := 7

static func receipt(day: int) -> String:
	return "story:e3:return_fair:%d" % day

static func completed(game: Node) -> bool:
	return game.reward_receipts.has(receipt(game.day))

static func carried(game: Node) -> int:
	if game.flags.get(DAY_FLAG) != game.day or completed(game):
		return -1
	return clampi(int(game.flags.get(HELD_FLAG, 0)) - 1, -1, GOODS.size() - 1)

static func displayed(game: Node) -> int:
	return int(game.flags.get(BASKETS_FLAG, 0)) if game.flags.get(DAY_FLAG) == game.day else 0

static func pick_up(game: Node, basket: int) -> bool:
	if completed(game) or carried(game) >= 0 or basket < 0 or basket >= GOODS.size():
		return false
	var placed := displayed(game)
	if placed & (1 << basket):
		return false
	game.set_flag(BASKETS_FLAG, placed)
	game.set_flag(HELD_FLAG, basket + 1)
	game.set_flag(DAY_FLAG, game.day)
	return true

static func place(game: Node, basket: int) -> Dictionary:
	if carried(game) != basket or basket < 0:
		return {"success": false, "message": "A cesta fica com você. Confira o nome no tecido da bancada."}
	var placed := displayed(game) | (1 << basket)
	if placed == ALL_BASKETS:
		var prize := {
			"source": "story", "items": {"seed": 4}, "money": 0,
			"flags": {BASKETS_FLAG: ALL_BASKETS, HELD_FLAG: 0},
		}
		var result: Dictionary = game.grant_reward(receipt(game.day), prize)
		if result.success:
			result.message = "A banca está pronta. Quatro sementes %s." % (
				"guardadas no Diário" if result.pending else "na mochila")
		return result
	game.set_flag(BASKETS_FLAG, placed)
	game.set_flag(HELD_FLAG, 0)
	return {"success": true, "message": "%s na banca. Busque a próxima cesta na mesa de distribuição." % GOODS[basket].name}

static func target(game: Node, world: Node, hero: Vector2) -> Dictionary:
	var distance := 29.0
	var closest := {}
	var placed := displayed(game)
	var holding := carried(game) >= 0
	var marks: Array[Dictionary] = [{"pos": BOARD, "index": -1, "label": "Mesa de distribuição · Feira do Retorno"}]
	for index in GOODS.size():
		var item: Dictionary = GOODS[index]
		var label: String = item.name
		if placed & (1 << index):
			label = "Cesta exposta · " + label
		elif holding:
			label = "Pousar a cesta · " + label
		else:
			label = "Ler a bancada · " + label
		marks.append({"pos": item.at, "index": index, "label": label})
	for mark: Dictionary in marks:
		var near := hero.distance_to(mark.pos)
		if near < distance and world.has_line_of_sight(hero, mark.pos):
			distance = near
			closest = mark
	return closest

static func draw_site(canvas: CanvasItem, font: Font, game: Node, hero: Vector2) -> void:
	var hem := Color("b5a583")
	var placed := displayed(game)
	var held := carried(game)
	_draw_cloth(canvas, BOARD, Color("496960"), hem, 58)
	for slot in GOODS.size():
		var item: Dictionary = GOODS[slot]
		var at: Vector2 = item.at
		var cloth := Rect2(at.round()-Vector2(32,24),Vector2(64,32))
		canvas.draw_texture_rect_region(GOODS_ART,cloth,Rect2(slot*64,0,64,32))
		if placed & (1 << slot):
			draw_basket(canvas,at-Vector2(0,4),slot)
		elif held != slot:
			draw_basket(canvas,BOARD+Vector2((slot-1)*20,-9),slot,0.75)
		if hero.distance_squared_to(at) <= 52.0 * 52.0:
			_label(canvas,font,at-Vector2(38,31),item.name,76,12,hero)
	if hero.distance_squared_to(BOARD) <= 62.0 * 62.0:
		_label(canvas,font,BOARD-Vector2(73,33),"Feira do Retorno",146,13,hero)

static func _label(canvas: CanvasItem, font: Font, at: Vector2, label: String, width: int, size: int, hero: Vector2) -> void:
	var bounds := Rect2(at - Vector2(2, size + 2), Vector2(width + 4, size + 6))
	var silhouette := Rect2(hero - Vector2(14, 46), Vector2(28, 45))
	if bounds.intersects(silhouette) or not canvas.world_label_visible(bounds):
		return
	canvas.draw_string_outline(font,at,label,HORIZONTAL_ALIGNMENT_CENTER,width,size,3,Color("413a2e"))
	canvas.draw_string(font,at,label,HORIZONTAL_ALIGNMENT_CENTER,width,size,Color("fff3cb"))

static func _draw_cloth(canvas: CanvasItem, at: Vector2, cloth: Color, hem: Color, width: int) -> void:
	var corner := at - Vector2(width * 0.5, 10)
	canvas.draw_rect(Rect2(corner + Vector2(1, 3), Vector2(width, 20)), Color(0.15, 0.18, 0.14, 0.30))
	for x in [3,width-8]:
		canvas.draw_rect(Rect2(corner+Vector2(x,10),Vector2(5,15)),Color("51392e"))
		canvas.draw_rect(Rect2(corner+Vector2(x+1,18),Vector2(2,6)),Color("95774c"))
	canvas.draw_rect(Rect2(corner, Vector2(width, 18)), cloth.darkened(0.32))
	canvas.draw_rect(Rect2(corner + Vector2(2, 1), Vector2(width - 4, 15)), cloth)
	for y in [3, 12]:
		canvas.draw_rect(Rect2(corner + Vector2(2, y), Vector2(width - 4, 2)), hem)
	for x in range(3, width - 2, 5):
		canvas.draw_rect(Rect2(corner + Vector2(x, 17), Vector2(2, 3)), hem)

static func draw_basket(canvas: CanvasItem, feet: Vector2, slot: int, scale: float = 1.0) -> void:
	var size := (Vector2(32,32)*scale).round()
	var rect := Rect2((feet-Vector2(size.x*0.5,size.y)).round(),size)
	canvas.draw_texture_rect_region(GOODS_ART,rect,Rect2(slot*64+16,32,32,32))
