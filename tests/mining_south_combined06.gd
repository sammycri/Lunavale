extends RefCounted
## Additional presentation follow-through after the original small-surface recipe.
const Grid = preload("res://scripts/world_grid.gd")
const South = preload("res://scripts/mining_frame_south.gd")
const REACHES := [
	Vector2.DOWN, Vector2.RIGHT, Vector2(1,1), Vector2(0,2),
	Vector2(1,2), Vector2(2,1), Vector2(2,2), Vector2(3,2), Vector2(3,3), Vector2(4,3), Vector2(4,4),
]

static func choose(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
	observer: RefCounted, resolver: Callable) -> Vector2:
	var bounds := Grid.rect(cell)
	if not geometry.get("valid",false) or geometry.get("footprint") != Rect2i(cell,Vector2i.ONE) \
		or geometry.get("tile_size") != Vector2i.ONE or not bounds.has_area():
		return Vector2.ZERO
	var actor_y: float = pose.feet.y
	var before: Dictionary = observer.evaluate(pose,head,geometry,actor_y,resolver)
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return Vector2.ZERO
	for reach: Vector2 in REACHES:
		if Grid.cell_at(Vector2(pose.working_edge)+reach) != cell:
			continue
		var trial := pose.duplicate(true)
		trial["contact_bounds"] = bounds
		South.apply_small(trial,reach)
		var witness: Dictionary = observer.evaluate(trial,head,geometry,actor_y,resolver)
		if witness.get("kind","") in ["edge","overlap"]:
			return reach
	return Vector2.ZERO

