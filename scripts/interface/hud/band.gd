extends Control
## The pale edge holds for a fraction of a second after using stamina or
## taking a hit. The numeric display always reflects the actual stat.
const COLORS = [
	[Color("a94d52"), Color("e27060"), Color("ffb28b")],
	[Color("35767c"), Color("4ab9aa"), Color("b1f4d7")],
	[Color("b57448"), Color("f0b45d"), Color("fff1a0")],
]
var kind := 0
var _value := 0.0
var _lag := 0.0
var _width := -1
var _rest := 0.0
var _speed := 0.0
var _initialized := false


func _ready() -> void:
	set_process(false)
	mouse_filter = MOUSE_FILTER_IGNORE


func change(value: float, exact: bool) -> void:
	value = clampf(value, 0, 1)
	if exact or not _initialized:
		_lag = value
		_rest = 0
		_initialized = true
		set_process(false)
	elif _value - value >= .018:
		_rest = .12
		_speed = maxf(.16, (_lag - value) / .28)
		set_process(true)
	elif not is_processing() or value > _lag:
		_lag = value
	_value = value
	var w := roundi(value * size.x)
	if _width != w or exact and is_processing():
		_width = w
		queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if _rest > 0:
		_rest -= delta
		return
	_lag = move_toward(_lag, _value, delta * _speed)
	if is_equal_approx(_lag, _value):
		set_process(false)
	queue_redraw()


## The placement algorithm in the scene owns this entire rectangle.
## Keep the tiny damage indicator and both end caps inside it.
static func draw_subject(stage: CanvasItem, rect: Rect2, fraction: float) -> void:
	var at := rect.position
	var width := rect.size.x
	var fill := roundf(maxf(0, width - 4) * clampf(fraction, 0, 1))
	stage.draw_rect(rect, Color("312c37"))
	stage.draw_rect(Rect2(at + Vector2(2, 1), Vector2(width - 4, 2)), Color("674a48"))
	if fill > 0:
		stage.draw_rect(Rect2(at + Vector2(2, 1), Vector2(fill, 1)), Color("ffbf92"))
		stage.draw_rect(Rect2(at + Vector2(2, 2), Vector2(fill, 1)), Color("dd7068"))
	stage.draw_rect(Rect2(at + Vector2(0, 1), Vector2(1, 2)), Color("e5be7a"))
	stage.draw_rect(Rect2(at + Vector2(width - 1, 1), Vector2(1, 2)), Color("e5be7a"))


func _draw() -> void:
	var stack: Array = COLORS[kind]
	var w := roundf(clampf(_value, 0, 1) * size.x)
	var rest := roundf(clampf(_lag, 0, 1) * size.x)
	if rest > w:
		draw_rect(Rect2(w, 0, rest - w, size.y), Color("ddbf96"))
	if w > 0:
		draw_rect(Rect2(0, 0, w, size.y), stack[0])
		draw_rect(Rect2(0, 0, w, size.y - 2), stack[1])
		draw_rect(Rect2(1, 0, maxf(w - 2, 0), 1), stack[2])
		if w < size.x:
			draw_rect(Rect2(w - 1, 0, 1, size.y), stack[2])
	for frac: float in [.25, .5, .75]:
		var x := roundf(size.x * frac)
		draw_rect(
			Rect2(x, size.y - 2, 1, 2), Color(.0, .14, .16, .52) if x < w else Color(.81, .86, .8, .3)
		)
