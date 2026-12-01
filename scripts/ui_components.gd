class_name ValeUIComponents
extends RefCounted

const INK := Color("f1ead5")
const GOLD := Color("e0bf7d")
const MUTED := Color("a8beb2")
const GREEN := Color("83b99b")
const FocusScroll := preload("res://scripts/ui_scroll.gd")

static func box(color: Color = Color("1b332f"), border: Color = Color("526c59"), padding: int = 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = padding
	style.content_margin_bottom = padding
	return style

static func label(value: String, font_size: int = 16, color: Color = INK, wrap: bool = false) -> Label:
	var node := Label.new()
	node.text = value
	node.add_theme_font_size_override("font_size",font_size)
	node.add_theme_color_override("font_color",color)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node

static func icon(texture: Texture2D, side: int = 40) -> TextureRect:
	var node := TextureRect.new()
	node.texture = texture
	node.custom_minimum_size = Vector2(side,side)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

static func action(value: String, callback: Callable, minimum: Vector2 = Vector2(0,36)) -> Button:
	var node := Button.new()
	node.text = value
	node.custom_minimum_size = minimum
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.add_theme_font_size_override("font_size",14)
	if callback.is_valid(): node.pressed.connect(callback)
	return node

static func vertical(parent: Node, separation: int = 8) -> VBoxContainer:
	var node := VBoxContainer.new()
	node.add_theme_constant_override("separation",separation)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(node)
	return node

static func horizontal(parent: Node, separation: int = 10) -> HBoxContainer:
	var node := HBoxContainer.new()
	node.add_theme_constant_override("separation",separation)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(node)
	return node

static func card(parent: Node, color: Color = Color("192e2b"), padding: int = 12) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel",box(color,Color("405d4e"),padding))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)
	return vertical(panel)

static func scroll(parent: Node) -> ScrollContainer:
	var node := FocusScroll.new()
	node.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	node.follow_focus = true
	parent.add_child(node)
	return node

static func keep_focus_visible(scroll_area: ScrollContainer, control: Control) -> void:
	control.focus_entered.connect(reveal_focus.bind(scroll_area, control), CONNECT_DEFERRED)

static func reveal_focus(scroll_area: ScrollContainer, control: Control) -> void:
	if not is_instance_valid(scroll_area) or not is_instance_valid(control) or not control.has_focus():
		return
	var view := scroll_area.get_global_rect()
	var focus := control.get_global_rect()
	if focus.position.y < view.position.y:
		scroll_area.scroll_vertical += floori(focus.position.y - view.position.y)
	elif focus.end.y > view.end.y:
		scroll_area.scroll_vertical += ceili(focus.end.y - view.end.y)

static func clear(parent: Node) -> void:
	for child: Node in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

static func focus_button(node: Control) -> void:
	if is_instance_valid(node) and node.is_inside_tree(): node.grab_focus()
