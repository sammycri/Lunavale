extends RefCounted

const ATLAS := "res://assets/art/e4_farm/hen_walk_peck.png"
const PEN_LEFT := Vector2(1080, 458)
const PEN_RIGHT := Vector2(1142, 458)
const NEST := Vector2(1179, 443)
const NEST_MODE := "hen_produces_in_nest"
const NEST_EGGS := "hen_eggs_in_nest"
const LAST_CARE := "hen_last_care"
const CARE_LEVEL := "hen_care_level"
const WALK_FRAMES := [1, 2, 3, 4]
const PECK_FRAMES := [6, 7, 7, 8, 0]

var _clock := 0.0
var _response := ""
var _response_time := 0.0
var _texture: Texture2D

func advance(delta: float) -> void:
	if _response.is_empty():
		_clock = fposmod(_clock + delta, 12.0)
	else:
		_response_time += delta
		if _response_time >= (2.0 if _response == "feed" else 1.1):
			_response = ""

func respond(action: String) -> void:
	_response = action
	_response_time = 0.0

func sample() -> Dictionary:
	var feet := PEN_LEFT
	var frame := 5
	var heading := 1
	var phase := "rest"
	if _clock >= 2.0 and _clock < 5.5:
		feet = PEN_LEFT.lerp(PEN_RIGHT, (_clock - 2.0) / 3.5)
		frame = WALK_FRAMES[int((_clock - 2.0) * 8.0) % WALK_FRAMES.size()]
		phase = "walk"
	elif _clock >= 5.5 and _clock < 8.5:
		feet = PEN_RIGHT
		frame = PECK_FRAMES[int((_clock - 5.5) * 5.0) % PECK_FRAMES.size()]
		phase = "forage"
	elif _clock >= 8.5:
		feet = PEN_RIGHT.lerp(PEN_LEFT, (_clock - 8.5) / 3.5)
		frame = WALK_FRAMES[int((_clock - 8.5) * 8.0) % WALK_FRAMES.size()]
		heading = -1
		phase = "walk"
	if _response == "feed":
		frame = PECK_FRAMES[int(_response_time * 8.0) % PECK_FRAMES.size()]
		phase = "feed"
	elif _response == "care":
		frame = 0 if _response_time < 0.28 else 5
		phase = "care"
	return {"feet":feet, "heading":heading, "frame":frame, "phase":phase}

func draw(owner: CanvasItem, pose: Dictionary) -> void:
	if _texture == null:
		_texture = load(ATLAS) as Texture2D
	var frame: int = pose.frame
	var region := Rect2(frame % 3 * 40, floori(frame / 3.0) * 40, 40, 40)
	owner.draw_set_transform(pose.feet.round(), 0.0, Vector2(pose.heading, 1))
	owner.draw_texture_rect_region(_texture, Rect2(-20, -36, 40, 40), region)
	owner.draw_set_transform(Vector2.ZERO)

