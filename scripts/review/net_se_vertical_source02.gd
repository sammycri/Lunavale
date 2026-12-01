extends "res://scripts/review/net_se_vertical_source01.gd"
## Same signed art and key indices. Two earlier visual transitions only.
const RETIMED_STARTS = [0, 16, 40, 65, 99, 132, 160, 190, 224, 268, 310]

static func retimed_index(seconds: float) -> int:
	if not is_finite(seconds): return -1
	var result := 0
	for index: int in range(RETIMED_STARTS.size()):
		if seconds >= float(RETIMED_STARTS[index]) / 1000.0: result = index
	return result

func prepare(direction: String, elapsed: float, feet: Vector2, height: float = HEIGHT) -> Dictionary:
	return prepare_key(direction, retimed_index(elapsed), feet, height)
