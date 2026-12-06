extends RefCounted
## Shared material and map symbols. Native sizes in the sheet keep outlines
## intact when a compact layout selects a smaller stamp.
const A := preload("res://scripts/interface/atelier.gd")
const PRINT := preload("res://assets/art/interface/cartografia/marcos.res")
const BRASS := Color("eabc64")
const LABEL := Color("473021")
const WARM := Color("793d28")
const SEA := Color("17636a")
const STITCH := Color("fce9b6")
const INK := Color("493831")
const STAMP_H := [59, 49, 39, 29, 22]
static var _index: Dictionary
static var _crops: Dictionary


static func locate(key: String) -> Rect2:
	if _index.is_empty():
		_index = PRINT.get_meta("parts")
	return _index[key]


static func crop(key: String) -> AtlasTexture:
	if not _crops.has(key):
		var atlas := AtlasTexture.new()
		atlas.atlas = PRINT
		atlas.region = locate(key)
		atlas.filter_clip = true
		_crops[key] = atlas
	return _crops[key]


static func scale_for(village: String, maximum: float) -> String:
	for height in STAMP_H:
		if height <= maximum or height == 22:
			return village + str(height)
	return village + "22"


static func symbol(target: CanvasItem, key: String, center: Vector2, light: Color = Color.WHITE) -> Rect2:
	var at := locate(key)
	var bounds := Rect2((center - .5 * at.size).round(), at.size)
	target.draw_texture_rect_region(PRINT, bounds, at, light)
	return bounds


static func insert(key: String, parent: Container, pocket: Vector2 = Vector2(24, 24)) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = crop(key)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.custom_minimum_size = pocket
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(icon)
	return icon


static func type(target: Control, which: Font, pt: int, color: Color) -> void:
	target.begin_bulk_theme_override()
	target.add_theme_font_override("font", which)
	target.add_theme_font_size_override("font_size", pt)
	target.add_theme_color_override("font_color", color)
	target.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	target.add_theme_constant_override("outline_size", 0)
	target.add_theme_constant_override("line_spacing", 0)
	target.end_bulk_theme_override()


static func body(target: Control, pt: int, color := LABEL) -> void:
	type(target, A.body_font(), pt, color)


static func strong(target: Control, pt: int, color := LABEL) -> void:
	type(target, A.button_font(), pt, color)


static func heading(target: Control, pt: int, color := WARM) -> void:
	type(target, A.heading_font(), pt, color)


static func caption(copy: String, pt: int, light := LABEL) -> Label:
	var line := Label.new()
	line.text = copy
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body(line, pt, light)
	return line


static func paper(page: PanelContainer, indent := 10) -> void:
	page.add_theme_stylebox_override("panel", A.frame(&"paper", indent))


static func vbox(at: Node, id: String, space: int) -> VBoxContainer:
	var node := VBoxContainer.new()
	node.name = id
	node.add_theme_constant_override("separation", space)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	at.add_child(node)
	return node


static func strip(at: Node, space: int) -> HBoxContainer:
	var node := HBoxContainer.new()
	node.add_theme_constant_override("separation", space)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	at.add_child(node)
	return node


static func rose(target: CanvasItem, at: Vector2, height: int) -> void:
	symbol(target, "compass" + str(height), at)
	var pt := 10 if height < 30 else 12
	var font := A.button_font()
	var inscribe := at - Vector2(7, height / 2 + 1)
	target.draw_string_outline(font, inscribe, "N", HORIZONTAL_ALIGNMENT_CENTER, 14, pt, 3, A.CHARCOAL)
	target.draw_string(font, inscribe, "N", HORIZONTAL_ALIGNMENT_CENTER, 14, pt, A.INK)


static func rule(at: Node) -> ColorRect:
	var line := ColorRect.new()
	line.color = Color(WARM, .30)
	line.custom_minimum_size.y = 1
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at.add_child(line)
	return line


static func pigment(btn: Button, color: Color) -> void:
	for field in [
		"font_color", "font_pressed_color", "font_hover_color", "font_focus_color", "font_hover_pressed_color"
	]:
		btn.add_theme_color_override(field, color)


static func bookmark(btn: Button, glyph: String, large: bool, primary: bool = false) -> void:
	var normal := &"keyTeal" if primary else &"keyPaper"
	var hover := &"keyAmber"
	btn.icon = crop(glyph)
	btn.add_theme_stylebox_override("normal", A.frame(normal, 5))
	btn.add_theme_stylebox_override("hover", A.frame(hover, 5))
	btn.add_theme_stylebox_override("pressed", A.frame(&"keyTeal", 5))
	strong(btn, 16 if large else 14, A.INK if primary else LABEL)
	btn.add_theme_color_override("font_hover_color", LABEL)
	btn.add_theme_color_override("font_pressed_color", A.INK)


static func pins(target: CanvasItem, corners: Rect2) -> void:
	target.draw_rect(corners, Color("49362c"), false, 1.0, false)
	target.draw_rect(corners.grow(-2), Color(STITCH, .7), false, 1.0, false)
	for x in [corners.position.x + 5, corners.end.x - 7]:
		for y in [corners.position.y + 5, corners.end.y - 7]:
			target.draw_rect(Rect2(x - 1, y, 3, 3), INK)
			target.draw_rect(Rect2(x - 1, y, 2, 2), BRASS)
			target.draw_rect(Rect2(x - 1, y, 1, 1), STITCH)


static func stroke(
	target: CanvasItem, points: PackedVector2Array, bold: bool = false, thin: bool = false
) -> void:
	if points.size() < 2:
		return
	var width := 2.0 if thin else 3.0
	target.draw_polyline(points, Color(INK, .84), width + 2)
	target.draw_polyline(points, STITCH, width)
	if bold:
		target.draw_polyline(points, Color("9b401b"), width - 1)
	for i: int in range(1, points.size()):
		var interval := 5 if thin else 6
		if bold:
			target.draw_dashed_line(points[i - 1], points[i], Color("eeb64d"), 1.0, interval, false)
		else:
			target.draw_dashed_line(points[i - 1], points[i], Color("947450"), 1.0, interval, false)


static func arrow(target: CanvasItem, start: Vector2, end: Vector2) -> void:
	var along := start.direction_to(end)
	var off := Vector2(-along.y, along.x)
	var tip := end + along * 3
	var shape := PackedVector2Array(
		[
			tip,
			(tip - along * 9 + off * 4).round(),
			(tip - along * 8).round(),
			(tip - along * 9 - off * 4).round()
		]
	)
	target.draw_colored_polygon(shape, INK)
	shape = PackedVector2Array(
		[
			tip - along,
			(tip - along * 7 + off * 2).round(),
			(tip - along * 6).round(),
			(tip - along * 7 - off * 2).round()
		]
	)
	target.draw_colored_polygon(shape, BRASS)
