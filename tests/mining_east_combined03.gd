extends RefCounted
## Alternate high impact angle when a frozen one-cell target is across the row seam.
const Grid = preload("res://scripts/world_grid.gd")
const Selector = preload("res://scripts/mining_cell_selector.gd")
const CONTACT_MS := 140
const ANGLE := -22.0 * PI / 180.0

static func bounds_for(feet: Vector2, geometry: Dictionary, cell: Vector2i) -> Rect2:
	if not geometry.get("valid",false) or geometry.get("tile_size") != Vector2i.ONE \
		or geometry.get("footprint") != Rect2i(cell,Vector2i.ONE) \
		or Selector.east_band(feet) != "high":
		return Rect2()
	var bounds := Grid.rect(cell)
	if Grid.cell_at(feet).y != cell.y + 1 or feet.y < bounds.end.y:
		return Rect2()
	return bounds

static func apply(pose: Dictionary, head: Dictionary, bounds: Rect2) -> void:
	var pivot: Vector2 = Vector2.INF
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.rotation += ANGLE
			pivot = command.origin
	pose.working_edge = pivot + (Vector2(pose.working_edge) - pivot).rotated(ANGLE)
	var contact_head := head.duplicate(true)
	contact_head.definition.rotation += ANGLE
	pose["contact_head"] = contact_head
	pose["contact_bounds"] = bounds

