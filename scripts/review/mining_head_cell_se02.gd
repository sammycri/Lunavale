extends RefCounted
## Private SE pilot. Gameplay chooses a whole cell from authored geometry.
## The contact sprite and visibility can supply feedback after this selection.
const Grid = preload("res://scripts/world_grid.gd")
const Work = preload("res://scripts/work_intent.gd")
const SCHEMA := "review_only_mining_head_cell_se02"
# Project the SE inner bevel pixel centre (12.5, 14.5) from the rigid tool rig.
# Keep scalar precision when adding the offsets, then floor before display.
const HEAD_X := 30.099667043624795
const HEAD_Y := 9.685351083654238

static func select_cell(intent: Dictionary, pointer: Vector2) -> Dictionary:
	if not Work.validate(intent) or intent.family != "pickaxe" or intent.heading != Work.DIRECTIONS[1]:
		return {}
	if pointer != Vector2.INF and not pointer.is_finite():
		return {}
	var origin: Vector2 = intent.origin
	var world_x: float = float(origin.x) + HEAD_X
	var world_y: float = float(origin.y) + HEAD_Y
	var cell_x: float = floorf(world_x / Grid.SIZE)
	var cell_y: float = floorf(world_y / Grid.SIZE)
	if cell_x < Grid.MIN_CELL or cell_x > Grid.MAX_CELL or cell_y < Grid.MIN_CELL or cell_y > Grid.MAX_CELL:
		return {}
	var reached := Vector2i(int(cell_x), int(cell_y))
	var requested := Grid.cell_at(pointer) if pointer.is_finite() else reached
	return {
		"schema": SCHEMA,
		"origin": origin,
		"head": Vector2(world_x, world_y),
		"reached": reached,
		"requested": requested,
		"accepted": requested == reached,
	}
