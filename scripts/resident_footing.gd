extends RefCounted
## Retains the last planted foot on a turn and composes the shifted leg in a local texture.

const MARGIN := Vector2i(8, 8)
const SIZE := Vector2i(80, 80)
const MAX_SHIFT := 8.0

var _plan: Dictionary = {}
var _atlas: Image
var _canvas: Image
var _texture: ImageTexture
var _outline: Color
var _heading := ""
var _stance := -1
var _anchor := Vector2.ZERO
var _held := false
var _last_visual: Dictionary = {}

func configure(plan: Dictionary, atlas: Image) -> bool:
	if atlas == null or atlas.get_size() != _vector(plan.get("atlas_size", [0, 0])):
		return false
	_plan = plan
	_atlas = atlas
	_outline = _color(plan.outline)
	_canvas = Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	return true

func reset() -> void:
	_heading = ""
	_stance = -1
	_held = false

func solve(heading: String, index: int, phase: float, natural: Vector2, start_index: int = -1) -> Dictionary:
	var stance := floori(phase) * 2 + int(index >= int(_plan.get("half_stride", 15)))
	return solve_contact(heading, stance, natural, _layer(heading, index, start_index, -1))

func solve_contact(heading: String, stance: int, natural: Vector2, layer: Dictionary,
		scale: float = 1.0, previous_contact: Vector2 = Vector2.INF) -> Dictionary:
	var protect_contact: bool = _plan.get("protect_ground_contact", false)
	if stance != _stance:
		_held = protect_contact
		_anchor = natural
	elif heading != _heading:
		if previous_contact.is_finite():
			_anchor = previous_contact
		_held = true
	var shift := Vector2i(((_anchor - natural) / scale).round()) if _held else Vector2i.ZERO
	var leg := _vector(layer.ankle) - _vector(layer.hip)
	var released := shift.length() > MAX_SHIFT or (leg + shift).length() > maxf(16.0, leg.length() + 4.0)
	if released:
		_held = false
		shift = Vector2i.ZERO
	if not _held:
		_anchor = natural
		_held = protect_contact and not released
	_heading = heading
	_stance = stance
	return {"contact": natural + (Vector2(shift) * scale).round(), "shift": shift, "held": _held, "released": released}

func _layer(heading: String, index: int, start_index: int, stop_stage: int) -> Dictionary:
	if start_index >= 0:
		return _plan.start[heading][start_index] if stop_stage < 0 else _plan.start_stop[heading][start_index][stop_stage]
	return _plan.views[heading][index] if stop_stage < 0 else _plan.stop[heading][index][stop_stage]

func compose(heading: String, index: int, shift: Vector2i, stop_stage: int = -1, start_index: int = -1) -> Dictionary:
	if _last_visual.get("heading", "") == heading and _last_visual.get("index", -1) == index \
			and _last_visual.get("shift") == shift and _last_visual.get("stop_stage") == stop_stage \
			and _last_visual.get("start_index") == start_index:
		return _last_visual
	var layer := _layer(heading, index, start_index, stop_stage)
	var visual := compose_layer(heading, layer, shift)
	visual.merge({"heading": heading, "index": index, "shift": shift, "stop_stage": stop_stage, "start_index": start_index})
	_last_visual = visual
	return visual

func compose_layer(heading: String, layer: Dictionary, shift: Vector2i) -> Dictionary:
	_canvas.fill(Color.TRANSPARENT)
	var foreground: bool = layer.foreground
	if heading not in ["left", "right"]:
		var authored_heel := int(layer.get("heel_y", _vector(layer.ankle).y + int(_plan.get("ankle_height", 4))))
		var shifted_heel := authored_heel + shift.y
		var swing_bottom: int = int(layer.swing.offset[1]) + int(layer.swing.rect[3]) - 1
		foreground = shifted_heel > swing_bottom or (shifted_heel == swing_bottom and foreground)
	if foreground:
		_paint(_canvas, layer.swing)
	if layer.has("shaft"):
		_paint_source_shaft(layer, shift)
	else:
		_paint_leg(_canvas, _vector(layer.hip), _vector(layer.ankle), shift, _color(layer.leather))
	_paint(_canvas, layer.boot, shift)
	if not foreground:
		_paint(_canvas, layer.swing)
	_paint(_canvas, layer.torso)
	if _texture == null:
		_texture = ImageTexture.create_from_image(_canvas)
	else:
		_texture.update(_canvas)
	return {"texture": _texture, "visible_pixels": _visible_sole(_canvas, layer.boot, shift)}

func _paint_source_shaft(layer: Dictionary, shift: Vector2i) -> void:
	var shaft: Dictionary = layer.shaft
	var bounds: Array = shaft.rect
	var offset := _vector(shaft.offset)
	var top := _vector(layer.hip).y
	var bottom := maxi(top + 3, int(layer.heel_y) + shift.y - int(layer.boot_height) + 2)
	var height := bottom - top + 1
	var source_height: int = layer.shaft_height
	for row: int in height:
		var sampled := floori((row + 0.5) * source_height / height) - offset.y
		if sampled >= 0 and sampled < int(bounds[3]):
			var x := roundi(lerpf(layer.hip_left, int(layer.heel_left) + shift.x, float(row) / (height - 1)))
			var source := Rect2i(bounds[0], int(bounds[1]) + sampled, bounds[2], 1)
			_canvas.blit_rect_mask(_atlas, _atlas, source, MARGIN + Vector2i(x + offset.x, top + row))

func _visible_sole(canvas: Image, boot: Dictionary, shift: Vector2i) -> int:
	var rect: Array = boot.rect
	var bottom := int(rect[3]) - 1
	var source := Vector2i(rect[0], int(rect[1]) + bottom)
	var destination := MARGIN + _vector(boot.offset) + shift + Vector2i(0, bottom)
	var count := 0
	for column: int in int(rect[2]):
		var pixel := _atlas.get_pixel(source.x + column, source.y)
		var counts := pixel.a > 0.0 if _plan.get("use_source_sole_palette", false) else pixel == _outline
		if counts and canvas.get_pixel(destination.x + column, destination.y) == pixel:
			count += 1
	return count

func _paint(canvas: Image, layer: Dictionary, shift: Vector2i = Vector2i.ZERO) -> void:
	var bounds: Array = layer.rect
	var rectangle := Rect2i(bounds[0], bounds[1], bounds[2], bounds[3])
	canvas.blit_rect_mask(_atlas, _atlas, rectangle, MARGIN + _vector(layer.offset) + shift)

func _paint_leg(canvas: Image, hip: Vector2i, ankle: Vector2i, shift: Vector2i, leather: Color) -> void:
	var from := Vector2(hip + MARGIN)
	var neutral := Vector2(ankle + MARGIN)
	var to := neutral + Vector2(shift)
	var knee := (from.lerp(neutral, 0.52) + Vector2(shift) * 0.28).round()
	var shin_width: int = _plan.get("shin_width", 4)
	var broad := shin_width > 4
	var margin := 5 if broad else 2
	var lower := from.min(to).min(knee).floor() - Vector2(margin, margin)
	var upper := from.max(to).max(knee).ceil() + Vector2(margin + 1, margin + 1)
	for y: int in range(int(lower.y), int(upper.y)):
		for x: int in range(int(lower.x), int(upper.x)):
			var point := Vector2(x, y)
			var thigh := Geometry2D.get_closest_point_to_segment(point, from, knee)
			var calf := Geometry2D.get_closest_point_to_segment(point, knee, to)
			var thigh_distance := thigh.distance_squared_to(point)
			var shin_distance := calf.distance_squared_to(point)
			if broad:
				if thigh_distance <= 16.0 or shin_distance <= 9.0:
					canvas.set_pixel(x, y, leather if thigh_distance <= 9.0 or shin_distance <= 4.0 else _outline)
			else:
				var distance := minf(thigh_distance, shin_distance)
				if distance <= 4.5:
					canvas.set_pixel(x, y, leather if distance <= 1.5 else _outline)

func _color(values: Array) -> Color:
	return Color8(values[0], values[1], values[2], values[3])

func _vector(values: Array) -> Vector2i:
	return Vector2i(int(values[0]), int(values[1]))

