extends RefCounted

const LIGHTS := "light_night"
const VIGIL := "marsh_vigil"
const ROOTS := "root_celebration"
const LIGHTS_SHORE := Rect2(1288, 626, 128, 84)
const OBSERVE_SECONDS := 1.6
const OBSERVE_RADIUS := 8.0
const ALL_STATIONS := 7

const SITES := {
	LIGHTS: {
		"board": Vector2(1090, 668), "prop": "Acender a primeira lanterna", "start": "Acender a primeira lanterna",
		"intro": "Iara deixou um lugar no fim do píer. Acenda a primeira luz, lance a linha no reflexo depois da última lanterna e espere a boia mergulhar.",
		"stations": [Vector2(1126, 651), Vector2(1187, 651), Vector2(1251, 651)],
		"names": ["Luz da margem", "Luz da corrente", "Luz do fundo"],
		"hosts": {"iara": Vector2(1234, 660), "nara": Vector2(1143, 679)},
		"role": "Cuidando das lanternas do píer", "award": {"items": {}, "money": 45},
		"done": "A pescaria iluminou a noite. A vila agradece com 45 ouros.",
	},
	VIGIL: {
		"board": Vector2(1026, 669), "prop": "Abrir o caderno da vigília", "start": "Começar as observações",
		"intro": "Rony marcou três lugares na passarela. Faça uma observação em cada marca e fique quieto até o inseto aparecer. Registre a luz, o casco e as asas.",
		"stations": [Vector2(1110, 696), Vector2(1182, 710), Vector2(1249, 693)],
		"names": ["Luz do vaga-lume", "Casco do besouro", "Asas da libélula"],
		"hosts": {"rony": Vector2(1097, 710), "ema": Vector2(1168, 687)},
		"role": "Observando a vida na passarela", "award": {"items": {"herb": 2}, "money": 20},
		"done": "As três observações ficaram no caderno. A vila separou duas ervas e 20 ouros.",
	},
	ROOTS: {
		"board": Vector2(838, 570), "prop": "Buscar as mudas da praça", "start": "Receber as três mudas",
		"intro": "A vila separou três mudas. Plante uma em cada viveiro ao redor do poço. Depois da celebração, estes caixotes seguem para os jardins do vale.",
		"stations": [Vector2(746, 609), Vector2(941, 649), Vector2(838, 700)],
		"names": ["Viveiro da entrada", "Viveiro do caminho", "Viveiro do poço"],
		"hosts": {"celia": Vector2(788, 586), "dora": Vector2(930, 626)},
		"role": "Distribuindo mudas na praça", "award": {"items": {"seed": 6}, "money": 0},
		"done": "As três mudas seguirão para os jardins do vale. A vila separou seis sementes para sua fazenda.",
	},
}

static func receipt(id: String, day: int) -> String:
	return "story:e3:festival:%s:%d" % [id, day]

static func complete(game: Node, id: String) -> bool:
	return game.reward_receipts.has(receipt(id, game.day))

static func enrolled(game: Node, id: String) -> bool:
	return game.flags.get("e3_festival_day_" + id, 0) == game.day

static func progress(game: Node, id: String) -> int:
	return int(game.flags.get("e3_festival_stations_" + id, 0)) if enrolled(game, id) else 0

static func join(game: Node, id: String) -> void:
	game.set_flag("e3_festival_stations_" + id, 0)
	game.set_flag("e3_festival_day_" + id, game.day)

static func record(game: Node, id: String, station: int) -> Dictionary:
	if not enrolled(game, id) or complete(game, id):
		return {"success": false, "message": "A atividade já foi registrada ou ainda aguarda sua chegada."}
	var before := progress(game, id)
	var after := ALL_STATIONS if id == LIGHTS else before | (1 << station)
	if after == before:
		return {"success": false, "message": "Esta marca já foi registrada."}
	if after == ALL_STATIONS:
		var site: Dictionary = SITES[id]
		var award := {"source": "story", "items": site.award.items, "money": site.award.money,
			"flags": {"e3_festival_stations_" + id: after}}
		var result: Dictionary = game.grant_reward(receipt(id, game.day), award)
		if result.success:
			result.message = str(site.done) + (" Recompensa guardada no Diário." if result.pending else "")
		return result
	game.set_flag("e3_festival_stations_" + id, after)
	var verb := "Observação anotada" if id == VIGIL else "Muda plantada"
	var done := int(bool(after & 1)) + int(bool(after & 2)) + int(bool(after & 4))
	return {"success": true, "message": "%s · %d de 3" % [verb, done]}

static func target(game: Node, world: Node, hero: Vector2, id: String) -> Dictionary:
	var site: Dictionary = SITES[id]
	if hero.distance_to(site.board) < 28.0 and world.has_line_of_sight(hero, site.board):
		return {"index": -1, "pos": site.board, "label": site.prop}
	if id == LIGHTS:
		return {}
	for index in site.stations.size():
		var at: Vector2 = site.stations[index]
		if hero.distance_to(at) >= 25.0 or not world.has_line_of_sight(hero, at):
			continue
		var label: String = site.names[index]
		if not progress(game, id) & (1 << index):
			label = ("Observar · " if id == VIGIL else "Plantar · ") + label
		return {"index": index, "pos": at, "label": label}
	return {}

static func draw_site(canvas: CanvasItem, font: Font, game: Node, festival: Dictionary, observation: Dictionary, time: float) -> void:
	var id: String = festival.id
	var site: Dictionary = SITES[id]
	var board: Vector2 = site.board
	var ink := Color("f9e9b8")
	canvas.draw_rect(Rect2(board - Vector2(31, 7), Vector2(62, 14)), Color("49685b"))
	canvas.draw_line(board - Vector2(29, 6), board + Vector2(29, -6), Color("a4a568"), 2)
	canvas.draw_string(font, board - Vector2(97, 16), festival.name, HORIZONTAL_ALIGNMENT_CENTER, 194, 13, ink)
	var observed := progress(game, id)
	for index in site.stations.size():
		var at: Vector2 = site.stations[index]
		var done := bool(observed & (1 << index))
		match id:
			LIGHTS:
				_draw_light(canvas, at, enrolled(game, id), index)
			VIGIL:
				_draw_observation(canvas, at, done, index, time)
			ROOTS:
				_draw_bed(canvas, at, done)
	if id == VIGIL and not observation.is_empty():
		var at: Vector2 = observation.origin
		var filled := clampf(float(observation.elapsed) / OBSERVE_SECONDS, 0.0, 1.0)
		canvas.draw_rect(Rect2(at - Vector2(13, 16), Vector2(26, 4)), Color("273d38"))
		canvas.draw_rect(Rect2(at - Vector2(12, 15), Vector2(24 * filled, 2)), ink)

static func _draw_light(canvas: CanvasItem, at: Vector2, lit: bool, index: int) -> void:
	var glow := Color("f1c478") if lit else Color("8d9a83")
	canvas.draw_rect(Rect2(at - Vector2(8, 4), Vector2(16, 8)), Color("4c695f"))
	canvas.draw_rect(Rect2(at - Vector2(5, 7), Vector2(10, 10)), Color("574833"))
	canvas.draw_rect(Rect2(at - Vector2(3, 5), Vector2(6, 6)), glow)
	if lit:
		canvas.draw_circle(at - Vector2(0, 4), 13, Color(1.0, 0.8, 0.46, 0.15))
		var echo := Vector2(1306 + 13 * index, 664 + 8 * index)
		canvas.draw_line(echo - Vector2(10, 0), echo + Vector2(10, 0), Color(1.0, 0.77, 0.49, 0.44), 2.0)
		canvas.draw_line(echo + Vector2(-6, 5), echo + Vector2(6, 5), Color(0.87, 0.70, 0.43, 0.30), 1.0)

static func _draw_observation(canvas: CanvasItem, at: Vector2, done: bool, index: int, time: float) -> void:
	canvas.draw_rect(Rect2(at - Vector2(9, 6), Vector2(18, 12)), Color("3a6359"))
	canvas.draw_line(at + Vector2(-8, 3), at + Vector2(7, 3), Color("87a48b"), 2.0)
	if not done:
		canvas.draw_rect(Rect2(at - Vector2(1, 3), Vector2(3, 3)), Color("c1cb8d"))
		return
	var step := floorf(time * 8.0) / 8.0
	var insect := at + Vector2(roundf(sin(step * 2.0) * 12.0), -10 - roundf(sin(step * 3.0) * 3.0))
	match index:
		0:
			var pulse := 0.55 + 0.4 * sin(step * 5.0)
			canvas.draw_circle(insect, 8.0, Color(0.95, 0.83, 0.39, pulse * 0.26))
			canvas.draw_rect(Rect2(insect - Vector2.ONE, Vector2(3, 3)), Color("efd17e"))
		1:
			insect.y = at.y - 2
			canvas.draw_rect(Rect2(insect - Vector2(4, 2), Vector2(8, 4)), Color("987454"))
			canvas.draw_rect(Rect2(insect - Vector2(3, 1), Vector2(2, 2)), Color("c5a678"))
			for foot in [-2, 1, 3]:
				canvas.draw_rect(Rect2(insect + Vector2(foot, 2 + (int(time * 8.0) + foot) % 2), Vector2(1, 2)), Color("402e25"))
		2:
			var span := 7 if int(time * 10.0) % 2 == 0 else 4
			canvas.draw_line(insect - Vector2(span, 1), insect + Vector2(span, 1), Color("bcdbce"), 2)
			canvas.draw_rect(Rect2(insect - Vector2(1, 4), Vector2(3, 9)), Color("77b6af"))

static func _draw_bed(canvas: CanvasItem, at: Vector2, planted: bool) -> void:
	canvas.draw_rect(Rect2(at - Vector2(16, 8), Vector2(32, 16)), Color("a6926e"))
	canvas.draw_rect(Rect2(at - Vector2(14, 6), Vector2(28, 11)), Color("715545"))
	for x in [-8, 0, 8]:
		var stem := at + Vector2(x, 1)
		canvas.draw_rect(Rect2(stem - Vector2(1, 0), Vector2(3, 3)), Color("ceac7d"))
		if planted:
			canvas.draw_rect(Rect2(stem - Vector2(1, 7), Vector2(2, 8)), Color("7faa61"))
			canvas.draw_rect(Rect2(stem - Vector2(4, 7), Vector2(3, 3)), Color("9ec774"))
			canvas.draw_rect(Rect2(stem + Vector2(1, -5), Vector2(3, 2)), Color("7db070"))
