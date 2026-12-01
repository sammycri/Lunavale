class_name ValeMinigame
extends Control
## Optional fishing preview. Main draws the same session in the world.
## Insects have no minigame.
signal finished(success: bool)
const FishingScript = preload("res://scripts/fishing_session.gd")
var session := FishingScript.new()
var skill: int = 0
var difficulty: int = 1
var done: bool = false
var touch_held: bool = false

func _ready() -> void:
	custom_minimum_size = Vector2(530, 185)
	mouse_filter = Control.MOUSE_FILTER_STOP
	session.finished.connect(_on_finished)
	session.start(Time.get_ticks_usec(), skill, difficulty)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		touch_held = event.pressed
		session.set_reel_pressed(touch_held)
		accept_event()

func _process(delta: float) -> void:
	if done: return
	session.tick(delta)
	session.set_reel_pressed(Input.is_action_pressed("use_tool") or touch_held)
	queue_redraw()

func _on_finished(success: bool, _reason: String) -> void:
	done = true
	finished.emit(success)
	queue_redraw()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(6, 22), session.snapshot().hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("e8d9b9"))
	draw_rect(Rect2(4, 40, 510, 98), Color("164754"))
	var p := Vector2(259, 85)
	for index: int in range(3):
		var radius: float = 8.0 + fmod(session.elapsed * 18.0 + index * 12.0, 36.0)
		draw_arc(p, radius, 0.0, TAU, 32, Color(0.55, 0.81, 0.80, session.ripple_strength * (1.0 - radius / 48.0)), 1.0)
	if session.bobber_depth < 0.95:
		p.y += session.bobber_depth * 7.0
		draw_line(Vector2(32, 51), p, Color("e4dfb0"), 1.0)
		draw_rect(Rect2(p - Vector2(3, 7), Vector2(6, 7)), Color("e87665"))
		draw_rect(Rect2(p - Vector2(3, 0), Vector2(6, 4)), Color("eee7cc"))
	draw_string(font, Vector2(6, 166), "Quando a boia afundar, pressione ESPAÇO / X / toque.", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("d2e2cd"))
