extends RefCounted
## Shared textures, labels and hit targets of the field instruments.
const Atelier := preload("res://scripts/interface/atelier.gd")
const ATLAS := preload("res://assets/art/interface/hud/instrumentos.res")
const INK := Atelier.INK
const BRASS := Atelier.BRASS
const FOREST := Color("0f303a")
const SKY := Color("c1e0d6")
const PAPER := Atelier.PAPER
const CHARCOAL := Atelier.CHARCOAL
const CLAY := Color("783f2c")
const MUTED := Color("c6cdbe")
const TEAL := Color("246060")
static var _regions: Dictionary
static var _pieces: Dictionary
static var _invisible: StyleBoxEmpty


static func region(id: String) -> Rect2:
	if _regions.is_empty():
		_regions = ATLAS.get_meta("parts")
	return _regions[id]


static func tile(id: String) -> AtlasTexture:
	if not _pieces.has(id):
		var texture := AtlasTexture.new()
		texture.atlas = ATLAS
		texture.region = region(id)
		texture.filter_clip = true
		_pieces[id] = texture
	return _pieces[id]


static func clear() -> StyleBox:
	if _invisible == null:
		_invisible = StyleBoxEmpty.new()
	return _invisible


static func paint(owner: CanvasItem, id: String, r: Rect2, light: Color = Color.WHITE) -> void:
	owner.draw_texture_rect_region(ATLAS, r, region(id), light)


static func at(owner: CanvasItem, id: String, point: Vector2, light: Color = Color.WHITE) -> void:
	paint(owner, id, Rect2(point, region(id).size), light)


static func center(owner: CanvasItem, id: String, point: Vector2, color: Color = Color.WHITE) -> void:
	at(owner, id, (point - region(id).size * .5).round(), color)


static func skin(
	kind: String, edge: int, content := Vector4.ZERO, glint := Color.WHITE
) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = ATLAS
	box.region_rect = region(kind)
	box.modulate_color = glint
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		box.set_texture_margin(side, float(edge))
		box.set_content_margin(side, content[side])
	return box


static func typeface(label: Label, font: Font, pt: int, color: Color) -> void:
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", pt)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	label.add_theme_constant_override("line_spacing", 0)
	label.add_theme_constant_override("outline_size", 0)
	label.add_theme_stylebox_override("normal", clear())
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	label.clip_text = true
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


static func size_type(label: Label, pt: int) -> void:
	if label.get_theme_font_size("font_size") != pt:
		label.add_theme_font_size_override("font_size", pt)


static func text_width(font: Font, pt: int, copy: String) -> float:
	return ceilf(font.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x)


static func measure(font: Font, pt: int, copy: String, width: float) -> Vector2:
	return (
		font
		. get_multiline_string_size(
			copy,
			HORIZONTAL_ALIGNMENT_LEFT,
			maxf(width, 1),
			pt,
			-1,
			TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		)
		. ceil()
	)


static func mount(parent: Control, c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(c)


static func silent(button: Button) -> void:
	for state: String in ["normal", "hover", "hover_pressed", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, clear())
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.mouse_filter = Control.MOUSE_FILTER_STOP


static func tab(parent: Control, id: String, action: Callable, caption: String) -> Button:
	var button := Button.new()
	silent(button)
	button.name = id
	button.tooltip_text = caption
	button.accessibility_name = caption
	button.pressed.connect(action)
	parent.add_child(button)
	return button


static func stamp(parent: Control, id: String) -> TextureRect:
	var image := TextureRect.new()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture = tile(id)
	mount(parent, image)
	return image


static func pane(panel: PanelContainer) -> Control:
	var inner := panel.get_child(0) as Control
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.custom_minimum_size = Vector2.ZERO
	panel.add_theme_stylebox_override("panel", clear())
	return inner


static func place(c: Control, x: float, y: float, w: float, h: float) -> void:
	c.position = Vector2(x, y).floor()
	c.size = Vector2(w, h).ceil()


static func tone_button(btn: Button, target: CanvasItem) -> void:
	btn.mouse_entered.connect(func(): target.modulate = Color(1.15, 1.10, 1.03))
	btn.mouse_exited.connect(func(): target.modulate = Color.WHITE)
	btn.button_down.connect(func(): target.modulate = Color(.86, .83, .8))
	btn.button_up.connect(func(): target.modulate = Color.WHITE)
	btn.visibility_changed.connect(func(): target.modulate = Color.WHITE)
