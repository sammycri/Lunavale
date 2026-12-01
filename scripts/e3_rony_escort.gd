extends RefCounted

const DAY_FLAG := "e3_rony_escort_day"
const SHOWN_ENTRANCE := "e3_rony_showed_entrance"
const ROUTE := ["rony_shelter", "marsh", "forest", "town", "stone"]
const LOOKOUT := Vector2(1218, 341)
const LEAD_DISTANCE := 132.0
const WALK_PACE := 84.0

static func active(game: Node) -> bool:
	return int(game.flags.get(DAY_FLAG, 0)) == game.day and not game.flag("boss4")

static func is_at_lookout(state: Dictionary) -> bool:
	return state.get("area") == "stone" and Vector2(state.pos).distance_to(LOOKOUT) <= 1.0

static func destination(state: Dictionary, player_world: Node, player: Vector2) -> Dictionary:
	var area: String = state.area
	var lead := ROUTE.find(area)
	var follow := ROUTE.find(player_world.region)
	var waiting := follow < lead
	if area == player_world.region:
		var next := _next_crossing(player_world, follow)
		var guide: Vector2 = state.pos
		var behind := player.distance_to(next) > guide.distance_to(next)
		waiting = behind and guide.distance_squared_to(player) > LEAD_DISTANCE * LEAD_DISTANCE
	if waiting:
		return {"area": area, "key": "escort_wait", "target": state.pos, "label": "Esperando por você"}
	var activity := "Mostrando a estrada da Aurora"
	if is_at_lookout(state):
		activity = "Junto aos trilhos da Aurora"
	return {"area": "stone", "key": "escort_aurora", "target": LOOKOUT, "label": activity, "pace": WALK_PACE}


static func _next_crossing(world: Node, leg: int) -> Vector2:
	if leg == ROUTE.size() - 1:
		return LOOKOUT
	var destination: String = ROUTE[leg + 1]
	for link: Dictionary in world.exits:
		if link.target == destination:
			return link.pos
	for link: Dictionary in world.portals:
		if link.target == destination:
			return link.trigger.get_center()
	return LOOKOUT
