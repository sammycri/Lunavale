extends RefCounted
## Placement of the joined command plate and rendering of touch gestures.
## Touch ownership and movement stay in touch_controls.gd.
const Parts := preload("parts.gd")
const ICONS = ["inventory", "journal", "pause", "run", "interact", "dash", "use_tool"]
const MENU := [&"inventory", &"journal", &"pause"]
var _disabled: Dictionary
var _plate: StyleBoxTexture = Parts.skin("enamel", 9)
var _tool: Texture2D
var _rod := false
var _large := false
var _actor := Rect2()


# Keep the upper centre of the landscape clear on wide devices.
static func menu_rect(i: int, safe: Rect2) -> Rect2:
	var compact := safe.size.x < 770 or safe.size.y < 375
	var small := safe.size.x < 550
	var gauge_w := 120 if compact else 144
	var width := 45 if small else 51 if compact else 56
	var height := 42 if compact else 48
	var pad := 6 if compact else 10
	var side := safe.end.x - pad - gauge_w - 7
	var top := safe.position.y + pad + (roundf(gauge_w * .505) - height) * .5
	return Rect2(floorf(side - (3 - i) * width), floorf(top), width, height)


func update(rects: Dictionary, icon: Texture2D, body: Rect2, rod: bool, large: bool) -> bool:
	var dirty := icon != _tool or rod != _rod or large != _large
	_tool = icon
	_rod = rod
	_large = large
	if body != _actor:
		_actor = body
		for key: String in rects:
			var r: Rect2 = rects[key]
			var fade := r.intersects(body.grow(4))
			if fade != _disabled.get(key, false):
				_disabled[key] = fade
				dirty = true
	return dirty


func available(key: String) -> bool:
	return not _rod or key in ["pause", "use_tool"]


func paint(
	canvas: Control,
	rects: Dictionary,
	labels: Dictionary,
	press: Dictionary,
	stick: Vector2,
	held: bool,
	s: float
) -> void:
	var font := Parts.Atelier.button_font()
	var back: Rect2 = rects.inventory
	back = rects.pause if _rod else back.merge(rects.pause)
	var tray_alpha := .3 if back.intersects(_actor.grow(4)) else 1.0
	_plate.modulate_color = Color(1, 1, 1, tray_alpha)
	canvas.draw_style_box(_plate, back)
	for k: String in ["journal", "pause"]:
		if _rod:
			break
		var place: Vector2 = rects[k].position
		canvas.draw_rect(
			Rect2(place.x, place.y + 8, 1, back.size.y - 16), Color(Parts.BRASS, .44 * tray_alpha)
		)
	for key: String in rects:
		if not available(key):
			continue
		var box: Rect2 = rects[key]
		var on := float(press.get(key, 0)) > 0
		var mid := box.get_center().round()
		var alpha := .30 if _disabled.get(key, false) else 1.0
		if key == "joystick":
			_analog(canvas, mid, box.size.x * .5, stick, held, alpha)
			continue
		var tray := key in MENU
		var sentence: String = labels[key]
		if _rod:
			if key == "use_tool":
				sentence = "Recolher"
			if key == "pause":
				sentence = "Cancelar"
		var pt := maxi(11, roundi(14 * s)) + (1 if _large else 0)
		var avail := box.size.x - 9 if tray else box.size.x - 7
		while pt > 11 and Parts.text_width(font, pt, sentence) > avail:
			pt -= 1
		var bump := 1.0 if on else 0.0
		if tray:
			alpha = tray_alpha
			if key == "inventory":
				mid.x += 3
			if key == "pause" and not _rod:
				mid.x -= 3
			if on:
				canvas.draw_rect(box.grow(-6), Color(Parts.BRASS, .23 * alpha))
		else:
			var width := minf(roundf(box.size.x), 62)
			var r := Rect2(mid - Vector2.ONE * width * .5, Vector2(width, width))
			Parts.paint(
				canvas, "round", r, Color(1.12, 1.08, .99, alpha) if on else Color(1, 1, 1, .83 * alpha)
			)
		var stack_height := box.size.y - 10 if tray else minf(box.size.x * .70, 44)
		var label_h := font.get_height(pt)
		var side := clampi(int(stack_height - label_h), 12, 24)
		var center := Vector2(mid.x, floorf(mid.y - label_h * .46 + bump))
		var hold: Color = Color(1, 1, 1, alpha)
		if _rod and key == "pause":
			var ink := Color(Parts.INK, alpha)
			canvas.draw_line(center + Vector2(-4, -4), center + Vector2(4, 4), ink, 2)
			canvas.draw_line(center + Vector2(4, -4), center + Vector2(-4, 4), ink, 2)
		elif key == "use_tool" and _tool and not _rod:
			var ratio := _tool.get_size()
			var draw_wh := (ratio * side / maxf(ratio.x, ratio.y)).round()
			canvas.draw_texture_rect(_tool, Rect2((center - draw_wh * .5).round(), draw_wh), false, hold)
		else:
			var symbol := "float" if _rod and key == "use_tool" else key
			var num := 22 if side >= 21 else (16 if side >= 15 else 12)
			Parts.center(canvas, symbol + str(num), center, hold)
		var width := Parts.text_width(font, pt, sentence)
		var anchor := Vector2(
			roundf(mid.x - width * .5), floorf(center.y + side * .5 + font.get_ascent(pt) - 2)
		)
		canvas.draw_string_outline(
			font,
			anchor,
			sentence,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			pt,
			3,
			Color(Parts.FOREST, .82 * alpha)
		)
		canvas.draw_string(
			font, anchor, sentence, HORIZONTAL_ALIGNMENT_LEFT, -1, pt, Color(Parts.INK, alpha)
		)


func _analog(
	canvas: Control, middle: Vector2, radius: float, stick: Vector2, held: bool, alpha: float
) -> void:
	var rim := radius * .91
	canvas.draw_circle(middle, rim, Color(Parts.FOREST, (.35 if held else .22) * alpha))
	var brass := Color(Parts.BRASS, .71 * alpha)
	canvas.draw_arc(middle, rim, 0, TAU, 48, Color(Parts.FOREST, .57 * alpha), 3)
	canvas.draw_arc(middle, rim, 0, TAU, 48, brass, 1)
	for i: int in 8:
		var d := Vector2.RIGHT.rotated(i * TAU * .125)
		var at := (middle + d * (rim - 2)).round()
		var to := (middle + d * (rim - (7 if i % 2 == 0 else 4))).round()
		canvas.draw_line(at, to, brass, 2.0)
	var diam := mini(38, int(radius * .73))
	var knob := (middle + stick * radius * .62).round()
	var r := Rect2((knob - Vector2.ONE * diam * .5).round(), Vector2(diam, diam))
	Parts.paint(canvas, "round", r, Color(1, 1, 1, (1.0 if held else .83) * alpha))
	Parts.center(canvas, "leaf16" if diam > 32 else "leaf12", knob, Color(1, 1, 1, alpha))
