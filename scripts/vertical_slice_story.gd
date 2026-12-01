extends RefCounted
## The first five chapters are acknowledged by the actions that complete them.

const CHAPTERS := 5
const HARVEST_ACCEPTED := "e2_harvest_accepted"
const HARVEST_REPORTED := "e2_harvest_reported"
const AURORA_ENTERED := "e2_aurora_entered"
const TOOL_PROGRESSION := "e2_tool_progression"
const TOOL_MASK := "e2_tool_mask"
const FIELD_KIT := (1 << 1) | (1 << 2)
const MINE_KIT := (1 << 3) | (1 << 4)
const FIRST_SEEDS := 8
const TRACK_STATIONS := [Vector2(714,536),Vector2(748,545)]
const FarmSupplies := preload("res://scripts/farm_supplies.gd")

static func opening_hint(game: Node, region: String) -> String:
	if game.flag("e2_computer_memory"):
		return "Saia da fazenda pelo leste para encontrar Célia em Lunavale."
	if region == "farm_house":
		return "Aproxime-se da mesa junto à parede esquerda e ligue o computador antigo."
	return "Entre pela porta da Casa do Recomeço."

static func objective(game: Node, region: String, celia: String, bento: String) -> String:
	match int(game.quest_index):
		0:
			if not game.flag("e2_computer_memory"):
				return "Ligue o computador antigo." if region == "farm_house" else "Examine o computador na Casa do Recomeço."
			return "Converse com Célia em %s." % celia
		1:
			if not game.flag(HARVEST_ACCEPTED):
				return "Célia tem um pedido sobre a horta. Converse com ela em %s." % celia
			if game.quest_ready():
				return "Conte a Célia em %s que você colheu os três nabos." % celia
			return "Plante, regue e colha 3 nabos na fazenda (%d/3)." % mini(3,int(game.flags.get("harvests",0)))
		2:
			if not game.flag("talk_bento") or needs_mine_gear(game):
				return "Pergunte a Bento sobre o cristal em %s." % bento
			return "Converse com Iara no Lago Sereno, a leste de Lunavale."
		3:
			return "Procure Rony na trilha do Brejo Manso."
		4:
			if region == "mine":
				return "Explore a mina e volte pela escada marcada para a superfície."
			return "Siga os trilhos da Mina da Aurora em Pedra Clara."
	return ""

static func advance(game: Node) -> Array[String]:
	var completed: Array[String] = []
	while game.quest_index < CHAPTERS and game.quest_ready():
		if game.quest_index == 0 and not game.flag("e2_computer_memory"):
			break
		if game.quest_index == 1 and (not game.flag(HARVEST_ACCEPTED) or not game.flag(HARVEST_REPORTED)):
			break
		if game.quest_index == 2 and needs_mine_gear(game):
			break
		if game.quest_index == 4 and not game.flag("e2_aurora_returned"):
			break
		var chapter: int = game.quest_index
		var title: String = game.current_quest().title
		var before: int = game.money
		if not game.complete_quest(false):
			break
		completed.append("Concluída · %s · %s" % [title,payment(game,"quest:%d" % chapter,game.money-before)])
	return completed

static func payment(game: Node, receipt: String, paid: int) -> String:
	var reserved: int = game.pending_rewards.get(receipt,{}).get("money",0)
	if reserved > 0:
		return "%d ouros guardados para resgate" % reserved
	return "+%d ouros" % paid

static func request_flag(id: String) -> String:
	return "e2_request_accepted:" + id

static func request_status(game: Node, request: Dictionary) -> String:
	if game.completed_sides.get(request.id,false):
		return "completed"
	if not game.flag(request_flag(request.id)):
		return "offered"
	return "ready" if game.count(request.item) >= int(request.amount) else "accepted"

static func needs_mine_gear(game: Node) -> bool:
	return game.flag(TOOL_PROGRESSION) and (int(game.flags.get(TOOL_MASK,0)) & MINE_KIT) != MINE_KIT

static func missing_turnip_seeds(game: Node) -> int:
	var remaining := 3 - int(game.flags.get("harvests",0)) - int(game.count("seed"))
	for stock: Dictionary in game.storage.values():
		remaining -= int(stock.get("seed",0))
	for plot: Dictionary in game.plots.values():
		if plot.get("planted",false) and plot.get("crop_id","turnip") == "turnip":
			remaining -= 1
	for reward: Dictionary in game.pending_rewards.values():
		remaining -= int(reward.items.get("seed",0))
	return maxi(0,remaining)

static func harvest_hint(game: Node) -> String:
	var planted := 0
	var dry := false
	for key: String in game.plots:
		var plot: Dictionary = game.plot_status(FarmSupplies.cell_from_key(key))
		if not plot.planted or plot.crop_id != "turnip":
			continue
		if plot.ready:
			return "Já há nabo pronto. Interaja com a planta para colher."
		planted += 1
		dry = dry or not plot.effective_watered
	if dry:
		return "Regue os nabos em terra seca. A chuva também rega os canteiros."
	var remaining := 3 - int(game.flags.get("harvests", 0))
	if planted >= remaining:
		return "Os nabos já foram regados hoje. Durma em casa e confira os canteiros de manhã."
	if game.count("seed") > 0:
		return "Prepare terra livre com a enxada. Plante sementes de nabo e regue o solo."
	if missing_turnip_seeds(game) > 0:
		return "Faltam sementes de nabo. Converse com Célia sobre a reposição."
	return "Confira as sementes guardadas no baú ou nas recompensas reservadas da Mochila."

static func rony_destination(minutes: float) -> Dictionary:
	var station := posmod(floori(minutes / 14.0),TRACK_STATIONS.size())
	return {"key":"track_patrol:%d" % station,"target":TRACK_STATIONS[station],"label":"Investigando os rastros"}

static func draw_tracks(owner: CanvasItem) -> void:
	# The prints cross the puddled trail. Their silhouette also reads at 1×.
	for at: Vector2 in [Vector2(731,575),Vector2(722,566),Vector2(734,555),Vector2(730,545)]:
		owner.draw_rect(Rect2(at + Vector2(-2,-1),Vector2(4,3)),Color("384e41"))
		owner.draw_rect(Rect2(at + Vector2(-3,-2),Vector2(2,1)),Color("526650"))
		owner.draw_rect(Rect2(at + Vector2(2,-2),Vector2(2,1)),Color("526650"))
