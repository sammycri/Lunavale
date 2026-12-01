extends "res://scripts/vertical_slice_main.gd"
## Plays Célia's registered greetings and work poses in the village campaign.

const GREETING_RANGE := 72.0
const GREETING_RESET := 96.0

var gestures: Dictionary = {}
var resting: Dictionary = {}
var gesture_texture: Texture2D
var rest_texture: Texture2D
var gesture_mode := ""
var gesture_elapsed := 0.0
var gesture_entries := {"tea": 0, "greet": 0}
var _greet_armed := true

func _ready() -> void:
	super._ready()
	_load_activity_art()

func _load_activity_art() -> void:
	pass

func _process(delta: float) -> void:
	super._process(delta)
	if gestures.is_empty():
		return
	var celia: Dictionary = npc_states.get("celia", {})
	var same_area: bool = started and celia.get("area", "") == world.region
	if not same_area or hero.distance_to(celia.pos) > GREETING_RESET:
		_greet_armed = true
	if not same_area or ui.modal or celia.moving:
		_set_gesture("")
		return
	var tea_station: Vector2 = Routines.HOME_POINTS.celia[1]
	if world.region == "celia_house" and celia.routine_key == "shelter:0" and celia.pos.distance_to(tea_station) < 0.1:
		_set_gesture("tea")
		gesture_elapsed = fposmod(gesture_elapsed + delta, float(gestures.tea.duration))
		return
	if gesture_mode == "tea":
		_set_gesture("")
	var close_enough := hero.distance_to(celia.pos) < GREETING_RANGE
	var facing_player := actor_direction(celia.facing) == str(gestures.greet.heading) and world.has_line_of_sight(hero, celia.pos)
	if not close_enough or not facing_player:
		_set_gesture("")
		return
	if _greet_armed:
		_greet_armed = false
		_set_gesture("greet")
	if gesture_mode == "greet":
		gesture_elapsed += delta
		if gesture_elapsed >= float(gestures.greet.duration):
			_set_gesture("")

func _set_gesture(mode: String) -> void:
	if mode == gesture_mode:
		return
	gesture_mode = mode
	gesture_elapsed = 0.0
	if not mode.is_empty():
		gesture_entries[mode] += 1
	queue_redraw()

func gesture_frame() -> int:
	if gesture_mode.is_empty():
		return -1
	var frames: Array = gestures[gesture_mode].frames
	var time := gesture_elapsed
	for index: int in frames.size():
		time -= float(frames[index].seconds)
		if time < 0.0:
			return index
	return frames.size() - 1

func draw_character(id: String, at: Vector2, direction: Vector2, state: String, phase: float, height: float = 47.0, tint: Color = Color.WHITE, equipment_kind: String = "", tier: int = 0, action_target: Vector2 = Vector2.INF) -> void:
	if id != "celia" or state != "idle" or resting.is_empty():
		super.draw_character(id, at, direction, state, phase, height, tint, equipment_kind, tier, action_target)
		return
	var texture := rest_texture
	var cell: Dictionary = resting[actor_direction(direction)]
	var index := gesture_frame()
	if index >= 0:
		texture = gesture_texture
		cell = gestures[gesture_mode].frames[index]
	_draw_registered(texture, cell, at, height, tint)

func _draw_registered(texture: Texture2D, cell: Dictionary, at: Vector2, height: float, tint: Color) -> void:
	var bounds: Array = cell.rect
	var offset: Array = cell.get("offset", [0, 0])
	var scale := height / 48.0
	var anchor := Vector2(32, 60) - Vector2(offset[0], offset[1])
	var size := Vector2(bounds[2], bounds[3])
	var destination := Rect2((at - anchor * scale).round(), (size * scale).round())
	draw_texture_rect_region(texture, destination, Rect2(bounds[0], bounds[1], bounds[2], bounds[3]), tint)

func draw_npc_work(npc: Dictionary, state: Dictionary) -> void:
	if npc.id == "celia" and not gesture_mode.is_empty():
		return
	super.draw_npc_work(npc, state)

