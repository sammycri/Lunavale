extends RefCounted
## Fixed, signed-off projections from the eight-view pickaxe candidate.
## The world owns occupancy and line of sight after a cell is selected.
const Work = preload("res://scripts/work_intent.gd")
const Grid = preload("res://scripts/world_grid.gd")
const AuthoredCell = preload("res://scripts/review/mining_authored_cell01.gd")
const SCHEMA := "mining_cell_selector_v1"

# WorkIntent.DIRECTIONS order, clockwise from east. East uses the bands below.
# Keep the coordinates as scalar floats until AuthoredCell floors the result.
const OFFSETS := [
	[],
	[30.099667043624795, 9.685351083654238],
	[6.887180307156217, 11.57143379117046],
	[-30.134995016819193, 11.218636101661456],
	[-19.995594379699078, 2.8142546419473855],
	[-12.460391873462571, -27.53781826184013],
	[2.9375, -33.151785714285715],
	[22.408928571428568, -12.673214285714288],
]
const EAST_OFFSETS := {
	"high": [17.55821562308148, -6.0630630610054315],
	"center": [20.09927301022865, -12.79804673714008],
	"low": [20.512111876323594, -18.166819818164818],
}

static func select_cell(intent: Dictionary, pointer: Vector2 = Vector2.INF) -> Dictionary:
	var view: int = Work.DIRECTIONS.find(intent.get("heading"))
	var origin: Variant = intent.get("origin")
	var tier: Variant = intent.get("tier")
	if view < 0 or tier not in [0, 1, 2, 3] or not origin is Vector2 or not origin.is_finite():
		return {}
	if pointer != Vector2.INF and Grid.cell_at(pointer) == Grid.INVALID_CELL:
		return {}
	var band := east_band(origin) if view == 0 else ""
	var offset: Array = EAST_OFFSETS[band] if view == 0 else OFFSETS[view]
	var result := AuthoredCell.select_cell(intent, pointer, Work.DIRECTIONS[view], offset[0], offset[1])
	if not result.is_empty():
		result.schema = SCHEMA
		if view == 0:
			result.east_band = band
	return result

static func east_band(origin: Vector2) -> String:
	var phase := fposmod(origin.y, float(Grid.SIZE)) - 16.0
	if phase < -3.0:
		return "high"
	if phase > 3.0:
		return "low"
	return "center"
