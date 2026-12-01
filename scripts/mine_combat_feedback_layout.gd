extends "res://scripts/combat_feedback_layout.gd"
## Add mine-wall registration and received-damage placement to the combat layout.

func place_actor_bar(identity: String, preferred: Rect2, enemy: Rect2, feet_world: Vector2,
		connected: Callable = Callable()) -> Rect2:
	var choice := place_bar(identity,preferred,enemy,feet_world)
	if not connected.is_valid():
		return choice
	if choice.has_area() and connected.call(choice,enemy,feet_world):
		return choice
	var entry: Dictionary = bars[identity]
	var target: Rect2 = entry.enemy
	if target.has_area() and not target.intersects(safe):
		return Rect2()
	if choice.has_area():
		blockers.pop_back()
	var avoid: Array[Rect2] = blockers.duplicate()
	if target.has_area():
		avoid.append(target.grow(MARGIN))
	var replacement := _place_connected_bar(entry.anchor,target,avoid,connected,enemy,feet_world)
	entry.placed = replacement
	if not replacement.has_area():
		return Rect2()
	block(replacement)
	return local(replacement)

func _place_connected_bar(anchor: Rect2, target: Rect2, avoid: Array[Rect2], connected: Callable,
		enemy: Rect2, feet_world: Vector2) -> Rect2:
	if not target.has_area():
		target = Rect2(transform*feet_world,Vector2.ZERO)
	var nearest := Rect2()
	var distance := INF
	var centered_x := target.get_center().x-anchor.size.x*.5
	var centered_y := target.get_center().y-anchor.size.y*.5
	var candidates := [
		Vector2(centered_x,target.position.y-anchor.size.y-GAP),
		Vector2(centered_x,target.end.y+GAP),
		Vector2(target.position.x-anchor.size.x-GAP,centered_y),
		Vector2(target.end.x+GAP,centered_y),
	]
	for position: Vector2 in candidates:
		var candidate := Rect2(position,anchor.size)
		if not fits(candidate,safe,avoid) or not connected.call(local(candidate),enemy,feet_world):
			continue
		var shift := candidate.position.distance_squared_to(anchor.position)
		if shift<distance:
			nearest = candidate
			distance = shift
	return nearest

func place_hero_number(preferred: Rect2) -> Rect2:
	var choice := _place_near_anchor(screen(preferred),blockers)
	if choice.has_area():
		block(choice)
	return local(choice) if choice.has_area() else Rect2()

