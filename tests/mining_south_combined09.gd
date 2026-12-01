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


## Selected upper-left 2x2 copper cell. Retain the authored high preparation.
const LARGE_REACH := Vector2(6,6)
const COPPER_2X2_SHA := "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"

static func choose_large(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
		observer: RefCounted, resolver: Callable) -> bool:
	if (not geometry.get("valid",false) or geometry.get("tile_size")!=Vector2i(2,2)
		or geometry.get("variant_id")!=South.VARIANT or geometry.get("source")!=South.SURFACE
		or geometry.get("source_sha256")!=COPPER_2X2_SHA):
		return false
	var footprint: Rect2i = geometry.footprint
	if footprint.position!=cell or pose.get("start_ms")!=190 or not pose.commands.any(South.body_matches):
		return false
	var trial := pose.duplicate(true)
	var bounds := Grid.rect(cell)
	trial["contact_bounds"] = bounds
	var before: Dictionary = observer.evaluate(trial,head,geometry,Vector2(pose.feet).y,resolver)
	if before.get("reason_code")!="PresentationRefused:no_closed_pixel_contact":
		return false
	South.apply(trial,LARGE_REACH,LARGE_REACH)
	var hit: Dictionary = observer.evaluate(trial,head,geometry,Vector2(pose.feet).y,resolver)
	return hit.get("kind") in ["edge","overlap"] and Grid.cell_at(hit.point)==cell

static func apply_large(pose: Dictionary, age: float, bounds: Rect2) -> void:
	if pose.start_ms<190:
		return
	pose["contact_bounds"] = bounds
	var shift := South.shift_at(age,pose.start_ms,LARGE_REACH)
	if shift!=Vector2.ZERO:
		South.apply(pose,shift,LARGE_REACH)
