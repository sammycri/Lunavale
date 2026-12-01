class_name EnemyVisualCatalog
extends RefCounted

## Original generated poses. Shared per-row baselines preserve natural squash,
## raised wings and foot lifts; source_height prevents frame-dependent resizing.
## Creatures use omnidirectional front/three-quarter cycles, not four-way art.
const ENEMY_VISUALS: Dictionary = {
	"slime": {"path":"res://assets/art/enemies/enemies_animated_v2.png", "frames":[[62,41,151,216],[300,41,178,216],[572,41,133,216],[813,41,160,216],[1048,41,213,216],[1331,41,151,216]], "direction_frames":{"down":[0,1,2,3,4,5]}, "fps":8.0, "source_height":216, "idle_frame":0, "directions_complete":false},
	"bat": {"path":"res://assets/art/enemies/enemies_animated_v2.png", "frames":[[26,286,226,207],[267,286,247,207],[524,286,263,207],[804,286,216,207],[1091,286,141,207],[1274,286,259,207]], "direction_frames":{"down":[0,1,2,3,4,5]}, "fps":10.0, "source_height":207, "idle_frame":2, "directions_complete":false},
	"crystal_crab": {"path":"res://assets/art/enemies/enemies_animated_v2.png", "frames":[[22,517,222,203],[265,517,252,203],[540,517,224,203],[790,517,228,203],[1040,517,229,203],[1294,517,227,203]], "direction_frames":{"down":[0,1,2,3,4,5]}, "fps":8.0, "source_height":203, "idle_frame":0, "directions_complete":false},
	"guardian": {"path":"res://assets/art/enemies/enemies_animated_v2.png", "frames":[[25,727,228,248],[281,727,210,248],[533,727,223,248],[797,727,211,248],[1040,727,236,248],[1292,727,221,248]], "direction_frames":{"down":[0,1,2,3,4,5]}, "fps":7.0, "source_height":248, "idle_frame":0, "directions_complete":false}
}

static func visual(id: String) -> Dictionary:
	return ENEMY_VISUALS.get(id, {})

static func frame_rect(id: String, index: int = 0) -> Rect2i:
	var data := visual(id)
	if data.is_empty(): return Rect2i()
	var rect: Array = data.frames[posmod(index, data.frames.size())]
	return Rect2i(rect[0], rect[1], rect[2], rect[3])

static func frame_indices(id: String, direction: String = "down") -> Array:
	var data := visual(id)
	if data.is_empty(): return []
	return data.direction_frames.get(direction, data.direction_frames.down)

static func draw_size(id: String, index: int = 0, height: float = 36.0) -> Vector2:
	var data := visual(id)
	if data.is_empty(): return Vector2.ZERO
	return Vector2(frame_rect(id, index).size) * height / float(data.source_height)

static func animation_frame(id: String, direction: String, elapsed: float, moving: bool) -> int:
	var indices := frame_indices(id, direction)
	if indices.is_empty(): return 0
	# Wings beat even while the creature hovers instead of sliding a static image.
	if not moving and id != "bat": return int(visual(id).idle_frame)
	return indices[posmod(int(elapsed * float(visual(id).fps)), indices.size())]
