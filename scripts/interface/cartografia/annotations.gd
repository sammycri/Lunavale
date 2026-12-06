extends RefCounted
## Positions are ground contacts. Offset symbols, not contacts, when
## space is tight. A short leader keeps displaced marks unambiguous.
const K = preload("kit.gd")
var targets: Dictionary
var spots: Dictionary
var centres: Dictionary
var chosen := ""
var actor: Vector2
var ground: PackedVector2Array
var offset := Vector2.ZERO
var factor := Vector2.ONE
var sheet: Rect2


func compose(base: Rect2, translate: Vector2, scale2: Vector2) -> void:
	sheet = base
	offset = translate
	factor = scale2
	spots.clear()
	centres.clear()
	place("actor", actor)
	if targets.has(chosen):
		place(chosen, targets[chosen].point)
	for id: String in targets:
		if id != chosen:
			place(id, targets[id].point)


func place(id: String, world_at: Vector2) -> void:
	var at := (world_at * factor + offset).round()
	spots[id] = at
	var home := at + Vector2(0, -10) if id == "actor" else at
	var m := 12
	var top := sheet.position + Vector2(m, m)
	var bottom := (sheet.end - Vector2(m, m)).max(top)
	var best := home.clamp(top, bottom)
	for step: int in [0, 24, 36, 48, 60]:
		for move: Vector2 in [
			Vector2.RIGHT,
			Vector2.LEFT,
			Vector2.DOWN,
			Vector2.UP,
			Vector2(1, 1),
			Vector2(-1, 1),
			Vector2(1, -1),
			Vector2(-1, -1)
		]:
			var target: Vector2 = (home + move * step).round().clamp(top, bottom)
			var fits := true
			for old: Vector2 in centres.values():
				if old.distance_squared_to(target) < 480:
					fits = false
					break
			if fits:
				centres[id] = target
				return
	centres[id] = best


func draw(c: CanvasItem) -> void:
	if ground.size() > 1:
		var route := PackedVector2Array()
		for v: Vector2 in ground:
			var pos := (v * factor + offset).round()
			if route.is_empty() or pos != route[-1]:
				route.append(pos)
		K.stroke(c, route, true, true)
	for id: String in centres:
		var where: Vector2 = spots[id]
		var here: Vector2 = centres[id]
		if where.distance_to(here) > 11:
			c.draw_line(here, where, K.INK, 3)
			c.draw_line(here, where, K.STITCH, 1)
			c.draw_circle(where, 3, K.INK)
			c.draw_circle(where, 2, K.STITCH)
	for id: String in centres:
		var spot: Vector2 = centres[id]
		if id == "actor":
			K.symbol(c, "you24", spot)
			continue
		var image: String = targets[id].symbol
		var held := id == chosen
		c.draw_circle(spot + Vector2(1, 1), 11 if held else 9, K.INK)
		c.draw_circle(spot, 11 if held else 9, K.STITCH if held else K.BRASS)
		c.draw_circle(spot, 9 if held else 8, K.SEA if held else K.INK)
		K.symbol(c, image + ("20" if held else "16"), spot)


func find(v: Vector2) -> String:
	var closest := ""
	var threshold := 18. * 18.
	for id: String in targets:
		if not centres.has(id):
			continue
		var dist := v.distance_squared_to(centres[id])
		if dist < threshold:
			closest = id
			threshold = dist
	return closest


func click(event: InputEvent) -> String:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		return find(event.position)
	if event is InputEventScreenTouch and event.pressed:
		return find(event.position)
	return ""
