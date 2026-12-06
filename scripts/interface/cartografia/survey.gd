extends RefCounted
## Live marks in world units. Passage names, gates and positions come
## from the same objects checked by the game on arrival. The static
## lithograph under them is a survey of the original spring terrain.
const LOCAL = ["farm", "town", "lake", "stone", "grove", "marsh", "forest"]
const SITES = {
	"farm_well_workbench": ["Bancada do poço", "door"],
	"shipping": ["Caixa de vendas", "door"],
	"board": ["Mural da praça", "chart"],
	"town_community_garden": ["Horta comunitária", "festival"],
	"fishing": ["Ponto de pesca", "pool"]
}
const DIR = {"north": "Norte", "south": "Sul", "east": "Leste", "west": "Oeste"}
const LOCKABLE = ["enter_water_shrine", "enter_leaves_shrine", "enter_echo_shrine", "enter_clovis_workshop"]
const Festival = preload("res://scripts/festivals/catalog.gd")
const Names = preload("res://scripts/vertical_slice_map.gd")


static func gather(app: Node, opened: bool, met: bool) -> Dictionary:
	var region: String = app.world.region
	if not app.expanded_exteriors or not region in LOCAL:
		return {}
	var ground: Dictionary = {}
	var pin: Dictionary = app.map_festival()
	if not pin.is_empty() and pin.region == region:
		var active := Festival.get_event(pin.id)
		if active.has("game_pos"):
			var hint := "%s · %s" % [pin.state, pin.hours]
			ground["festival_game"] = entry(active.game_pos, pin.name, "festival", "Hoje", hint)
			ground["festival_stall"] = entry(active.stall_pos, "Banca da festa", "festival", "Hoje", hint)
	for exit1: Dictionary in app.world.exits:
		var place: String = exit1.target
		var label1: String = Names.LABELS.get(place, exit1.label)
		ground[place] = entry(exit1.contact, "%s · %s" % [DIR[exit1.edge], label1], "gate", "Estradas")
	for passage: Dictionary in app.world.portals:
		var id: String = passage.id
		if id == "enter_endless" and not opened:
			continue
		if id in LOCKABLE and not met:
			continue
		var label1 := str(passage.get("label", "")).trim_prefix("Entrar em ")
		var key := id
		if id == "enter_mine":
			key = "mine"
			label1 = "Mina da Aurora"
		if id == "enter_endless":
			label1 = "Abismo das Memórias"
		if label1.is_empty():
			continue
		var reason: String = app.dungeon_gate_reason(passage)
		var area: Rect2 = passage.trigger
		var ink := "door" if reason.is_empty() else "locked"
		if id in ["enter_mine", "enter_endless"] and reason.is_empty():
			ink = "down"
		ground[key] = entry(area.get_center(), label1, ink, "Entradas", reason)
	for spot: Dictionary in app.world.interactions:
		var id: String = spot.get("id", "")
		if id in SITES:
			var site: Array = SITES[id]
			ground[id] = entry(spot.pos, site[0], site[1], "Paradas")
	return {
		"region": region, "actor": app.hero, "points": ground, "obstacles": app.world.navigation_bases.bind(8)
	}


static func entry(
	at: Vector2, title: String, symbol: String, group: String, reason: String = ""
) -> Dictionary:
	return {"point": at, "title": title, "symbol": symbol, "reason": reason, "group": group}
