extends RefCounted
## Presentation-independent whole-cell selection for a committed authored view.
const Grid = preload("res://scripts/world_grid.gd")
const Work = preload("res://scripts/work_intent.gd")
const SCHEMA := "review_only_mining_authored_cell01"

static func select_cell(intent: Dictionary, pointer: Vector2, heading: Vector2, offset_x: float, offset_y: float) -> Dictionary:
	if not Work.validate(intent) or intent.family!="pickaxe" or intent.heading!=heading:
		return {}
	if (pointer!=Vector2.INF and not pointer.is_finite()) or not is_finite(offset_x) or not is_finite(offset_y):
		return {}
	var origin: Vector2=intent.origin
	# Project in scalar precision before raster snapping or conversion to Vector2.
	var x: float=float(origin.x)+offset_x
	var y: float=float(origin.y)+offset_y
	var cell_x: float=floorf(x/Grid.SIZE)
	var cell_y: float=floorf(y/Grid.SIZE)
	if cell_x<Grid.MIN_CELL or cell_x>Grid.MAX_CELL or cell_y<Grid.MIN_CELL or cell_y>Grid.MAX_CELL:
		return {}
	var reached:=Vector2i(int(cell_x),int(cell_y))
	var requested:=Grid.cell_at(pointer) if pointer.is_finite() else reached
	return {"schema":SCHEMA,"origin":origin,"head":Vector2(x,y),"reached":reached,
		"requested":requested,"accepted":requested==reached}
