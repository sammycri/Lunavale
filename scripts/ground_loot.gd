extends RefCounted
## Presentation and spatial checks for the durable reward model in Game.
const Items := preload("res://scripts/item_catalog.gd")
const LAND_SECONDS := 0.38
const REST_SECONDS := 0.16
const PICKUP_GROUP_SECONDS := 0.45
var visible: Array[Dictionary] = []
var ages: Dictionary = {}
var warned: Dictionary = {}
var _pickup_groups: Dictionary = {}
var _pickup_remainders: Dictionary = {}
var _pickup_until := 0.0
var _pickup_notice := ""

static func placement(world: Node2D, origin: Vector2, player: Vector2) -> Vector2:
	var away := player.direction_to(origin)
	if away == Vector2.ZERO:
		away = Vector2.DOWN
	for distance: float in [30.0, 43.0, 54.0]:
		for offset: float in [0.0, PI/4, -PI/4, PI/2, -PI/2, PI]:
			var spot := (origin + away.rotated(offset) * distance).round()
			if world.walkable(spot) and not world.touches_water(spot):
				return spot
	var fallback: Vector2 = world.nearest_walkable(player)
	return fallback if fallback.is_finite() and not world.touches_water(fallback) else Vector2.INF

func reset() -> void:
	visible.clear()
	ages.clear()
	warned.clear()
	_pickup_groups.clear()
	_pickup_remainders.clear()
	_pickup_until = 0.0
	_pickup_notice = ""

func update(world: Node2D, hero: Vector2, delta: float, delayed: Dictionary = {}) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	visible = _released_piles(delayed)
	var active := {}
	for pile: Dictionary in visible:
		var receipt: String = pile.id
		var age := float(ages.get(receipt,0.0)) + delta
		active[receipt] = age
		pile.age = age
		if hero.distance_to(pile.position) > Game.GROUND_PICKUP_RADIUS:
			warned.erase(receipt)
			continue
		if age < LAND_SECONDS + REST_SECONDS or not world.has_line_of_sight(hero,pile.position):
			continue
		var result: Dictionary = Game.collect_ground_reward(receipt)
		result["receipt"] = receipt
		if result.success:
			events.append(result)
			if result.depleted:
				active.erase(receipt)
				warned.erase(receipt)
			else:
				warned[receipt] = true
		elif result.reason_code=="inventory_full" and not warned.has(receipt):
			warned[receipt] = true
			events.append(result)
	ages = active
	if not events.is_empty():
		visible = _released_piles(delayed)
		for pile: Dictionary in visible:
			pile.age = ages.get(pile.id,0.0)
	return events

func pickup_notice(events: Array[Dictionary], now: float, current_notice: String) -> String:
	if events.is_empty():
		return ""
	if now > _pickup_until or current_notice != _pickup_notice:
		_pickup_groups.clear()
		_pickup_remainders.clear()
	var warning := ""
	for event: Dictionary in events:
		if not event.success:
			warning = str(event.message)
			if event.reason_code == "inventory_full":
				_pickup_remainders[event.receipt] = true
			continue
		var origin := _pickup_origin(event.receipt)
		var group: Dictionary = _pickup_groups.get(origin, {"items": {}, "money": 0})
		for item: String in event.items:
			group.items[item] = int(group.items.get(item, 0)) + int(event.items[item])
		group.money += int(event.money)
		_pickup_groups[origin] = group
		if event.depleted:
			_pickup_remainders.erase(event.receipt)
		else:
			_pickup_remainders[event.receipt] = true
	if _pickup_groups.is_empty():
		_pickup_notice = warning
		return _pickup_notice
	var lines: Array[String] = []
	for origin: String in _pickup_groups:
		var group: Dictionary = _pickup_groups[origin]
		var items: Array[String] = []
		for item: String in group.items:
			items.append("%d × %s" % [group.items[item], Game.item_name(item)])
		if group.money > 0:
			items.append("%d ouros" % group.money)
		lines.append("%s · %s" % [origin, ", ".join(items)])
	if not _pickup_remainders.is_empty():
		lines[lines.size() - 1] += " · Restante no chão."
	_pickup_notice = "\n".join(lines)
	_pickup_until = now + PICKUP_GROUP_SECONDS
	return _pickup_notice

static func _pickup_origin(receipt: String) -> String:
	if receipt.begins_with("combat:"):
		return "Combate"
	if receipt.contains(":woodland:"):
		return "Árvore"
	if receipt.contains(":chest:"):
		return "Baú"
	return "Mineração"

func _released_piles(delayed: Dictionary) -> Array[Dictionary]:
	var piles := Game.visible_ground_rewards()
	if delayed.is_empty():
		return piles
	return piles.filter(func(pile: Dictionary) -> bool: return not delayed.has(pile.id))

func draw(owner: CanvasItem, pile: Dictionary) -> void:
	var point: Vector2 = pile.position.round()
	var phase := clampf(float(pile.age) / LAND_SECONDS, 0.0, 1.0)
	var hop := roundf(sin(phase * PI) * 16.0)
	owner.draw_rect(Rect2(point + Vector2(-8, -1),Vector2(16,3)),Color(0.03,0.07,0.06,0.48))
	var keys: Array = pile["items"].keys()
	var icon: Texture2D = Items.texture(str(keys[0])) if not keys.is_empty() else null
	if icon != null:
		if str(pile.id).contains(":woodland:") and pile["items"].has("wood"):
			var log_icon := Items.texture("wood")
			for offset: Vector2 in [Vector2(-13, -11), Vector2(0, -9), Vector2(-7, -17)]:
				owner.draw_texture_rect(log_icon, Rect2(point + offset - Vector2(0, hop), Vector2(15, 15)), false)
		else:
			owner.draw_texture_rect(icon,Rect2(point+Vector2(-9,-18-hop),Vector2(18,18)),false)
	if int(pile.money)>0:
		var gold_at := point + Vector2(5,-5-hop)
		owner.draw_rect(Rect2(gold_at-Vector2(4,3),Vector2(8,6)),Color("7e502f"))
		owner.draw_rect(Rect2(gold_at-Vector2(3,3),Vector2(6,5)),Color("dfac51"))
		owner.draw_rect(Rect2(gold_at-Vector2(2,3),Vector2(3,1)),Color("ffe29b"))
