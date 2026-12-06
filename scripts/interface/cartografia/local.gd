extends Control
## Maps the whole surveyed scene without stretching it: identical
## scale applies to every ground contact and to the lithograph.
const K = preload("kit.gd")
const Board = preload("res://assets/art/interface/cartografia/geologia.res")
static var _last_plate: Texture2D
var plate: Texture2D
var bounds := Vector2.ZERO
var marks := preload("annotations.gd").new()
var trails := preload("trail.gd").new()
var _step := 16.0
signal oriented(id: String)


func configure(local: Dictionary) -> void:
	var id: String = local.region
	_last_plate = load("res://assets/art/interface/cartografia/arredores_%s.res" % id)
	plate = _last_plate
	bounds = Vector2(plate.get_meta("bounds"))
	_step = float(plate.get_meta("step"))
	var cells: PackedByteArray = plate.get_meta("terrain")
	var dim: Vector2i = plate.get_meta("grid_size")
	marks.actor = local.actor
	marks.targets = local.points
	var live: Callable = local.get("obstacles", Callable())
	if live.is_valid():
		cells = trails.clip(cells, dim.x, live.call())
	trails.curved = true
	trails.open(cells, dim.x, marks.actor / _step)
	name = "SurveyPrint"
	mouse_filter = MOUSE_FILTER_STOP
	texture_filter = TEXTURE_FILTER_NEAREST
	size_flags_horizontal = SIZE_EXPAND_FILL
	size_flags_vertical = SIZE_EXPAND_FILL
	custom_minimum_size.y = 52
	resized.connect(queue_redraw)
	accessibility_name = "Desenho das trilhas"
	clip_contents = true


func select(which: String) -> void:
	marks.chosen = which
	var route := PackedVector2Array()
	if marks.targets.has(which):
		var end: Vector2 = marks.targets[which].point
		var foot := trails.route(end / _step)
		if not foot.is_empty():
			route.append(marks.actor)
			for dot: Vector2 in foot:
				route.append(dot * _step)
			route.append(end)
	marks.ground = route
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var id := marks.click(event)
	if not id.is_empty():
		oriented.emit(id)
		accept_event()


func area() -> Rect2:
	var space := size - Vector2(8, 8)
	var scale1 := minf(space.x / bounds.x, space.y / bounds.y)
	var dim := (bounds * scale1).round()
	return Rect2(((size - dim) * .5).floor(), dim)


func _draw() -> void:
	if not plate:
		return
	var page := area()
	var board := Rect2(Vector2.ZERO, size)
	draw_texture_rect(Board, board, false)
	draw_rect(page.grow(2.0), K.INK)
	draw_texture_rect(plate, page, false)
	K.pins(self, page.grow(1))
	if size.x > 310 and size.y > 136:
		K.rose(self, Vector2(21, 27), 24)
	marks.compose(page, page.position, page.size / bounds)
	marks.draw(self)
