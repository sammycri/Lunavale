extends "res://scripts/world.gd"

func has_mining_line_of_sight(from: Vector2, to: Vector2, target_id: String) -> bool:
	if not from.is_finite() or not to.is_finite() or target_id.is_empty():
		return false
	# Keep the terrain samples identical to the shared sight query.
	var steps := maxi(1, ceili(from.distance_to(to) / 8.0))
	for index in range(steps + 1):
		if not _ground_walkable(from.lerp(to, float(index) / float(steps))):
			return false
	for resource: Dictionary in resources:
		if str(resource.id) == target_id or Game.removed.has(resource.id):
			continue
		if not ResourceGeometry.supports(str(resource.kind)):
			continue
		var occupied := Grid.footprint(resource)
		if occupied.size == Vector2i.ZERO:
			continue
		var obstacle := Rect2(Vector2(occupied.position) * TILE, Vector2(occupied.size) * TILE)
		obstacle = obstacle.grow_individual(BODY_HALF.x, BODY_HALF.y, BODY_HALF.x, BODY_HALF.y)
		if _mining_sight_intersects(from, to, obstacle):
			return false
	return true


func _mining_sight_intersects(from: Vector2, to: Vector2, obstacle: Rect2) -> bool:
	# Inclusive edges match the body rectangle used by walkable.
	var movement := to - from
	var enter := 0.0
	var leave := 1.0
	for axis in range(2):
		if movement[axis] == 0.0:
			if from[axis] < obstacle.position[axis] or from[axis] > obstacle.end[axis]:
				return false
			continue
		var near_plane := (obstacle.position[axis] - from[axis]) / movement[axis]
		var far_plane := (obstacle.end[axis] - from[axis]) / movement[axis]
		enter = maxf(enter, minf(near_plane, far_plane))
		leave = minf(leave, maxf(near_plane, far_plane))
		if enter > leave:
			return false
	return true
