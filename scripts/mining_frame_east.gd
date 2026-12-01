extends RefCounted
## East presentation adjustments in the actor's already captured stance.
const Selector = preload("res://scripts/mining_cell_selector.gd")
const Grid = preload("res://scripts/world_grid.gd")
const BANDS := ["high", "center", "low"]
const BRIDGE := "res://assets/art/action_v6/private_east_grip_ramp01/K0_palmas_descida.png"

static func valid_recipe(raw: Variant) -> bool:
	return raw is Dictionary and raw.get("tile_size") == Grid.SIZE \
		and raw.get("band_high_before") == 13 and raw.get("band_low_after") == 19 \
		and raw.get("column_before") == 3 and raw.get("row_window") == 2 and raw.get("shift_pixels") == 2 \
		and raw.get("palm_depth") == 20 and raw.get("ramp_seconds") == [0.04, 0.14, 0.18, 0.28] \
		and raw.get("negative_key_zero_bridge") == BRIDGE

static func capture_offset(intent: Dictionary) -> Vector2:
	var band := Selector.east_band(intent.origin)
	var offset: Array = Selector.EAST_OFFSETS[band]
	var head := Vector2(float(intent.origin.x) + offset[0], float(intent.origin.y) + offset[1])
	var tile := float(Grid.SIZE)
	var row := fposmod(head.y + tile * .5, tile) - tile * .5
	var x := 2.0 if fposmod(head.x, tile) < 3.0 else 0.0
	var y := 0.0
	if -2.0 <= row and row < 0.0:
		y = -2.0
	elif 0.0 <= row and row < 2.0:
		y = 2.0
	return Vector2(x, y)

static func shift_at(offset: Vector2, age: float, start_ms: int) -> Vector2:
	if start_ms == 140:
		return offset
	if age < .14:
		return (offset * smoothstep(.04, .14, age)).round()
	return (offset * (1.0 - smoothstep(.18, .28, age))).round()
