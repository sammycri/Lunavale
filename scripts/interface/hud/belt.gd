extends RefCounted
## One continuous seven-pocket tool case. Button rectangles cover exactly
## the pocket interiors. Selection and quantity are independent of semantics.
const Parts := preload("parts.gd")
const SLOTS := [30, 36, 42, 46, 52]
var panel: HBoxContainer
var label: Label
var _case := 42
var _unit := 42
var _height := 45
var _cap := 15
var _buttons: Array[Button]
var _icons: Array[TextureRect]
var _keys: Array[Label]
var _counts: Array[Label]
var _index := -1
var _pockets: Array
var _available := -1
var _shown := false
var _focus := -1
var _active := -1
var _bounds := Vector3(-1, 0, 0)
var _version := -1
var _font_size := 12
var _source := "case42"


func mount(ui: CanvasLayer) -> void:
	panel = ui.tools_row
	panel.name = "FieldCase"
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_constant_override("separation", 0)
	panel.draw.connect(_draw)
	label = ui.tool_caption
	label.name = "ActiveItem"
	Parts.typeface(label, Parts.Atelier.button_font(), 12, Parts.INK)
	label.add_theme_stylebox_override("normal", Parts.skin("enamel", 9, Vector4(10, 3, 10, 4)))
	# Elide exceptionally long stack captions without losing the named
	# item on the slot's own hint.
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_WORD_ELLIPSIS
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i: int in 7:
		var button: Button = panel.get_child(i)
		Parts.silent(button)
		_buttons.append(button)
		_icons.append(ui.tool_icons[i])
		_icons[i].custom_minimum_size = Vector2.ZERO
		_keys.append(ui.tool_key_labels[i])
		Parts.typeface(_keys[i], Parts.Atelier.button_font(), 10, Parts.INK)
		_keys[i].text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_keys[i].add_theme_constant_override("outline_size", 2)
		_keys[i].add_theme_color_override("font_outline_color", Parts.FOREST)
		button.mouse_entered.connect(
			func():
				_focus = i
				panel.queue_redraw()
		)
		button.mouse_exited.connect(
			func():
				if _focus == i:
					_focus = -1
				panel.queue_redraw()
		)
		button.button_down.connect(
			func():
				_active = i
				panel.queue_redraw()
		)
		button.button_up.connect(
			func():
				if _active == i:
					_active = -1
				panel.queue_redraw()
		)
		var qty := Label.new()
		Parts.mount(button, qty)
		Parts.typeface(qty, Parts.Atelier.button_font(), 11, Color.WHITE)
		qty.add_theme_constant_override("outline_size", 3)
		qty.add_theme_color_override("font_outline_color", Parts.FOREST)
		qty.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_counts.append(qty)


func change(
	items: Array, access: int, selected: int, caption: String, shown: bool, stowed: bool
) -> bool:
	var changed := false
	if _pockets != items or _available != access:
		_pockets = items
		_available = access
		_shown = false
		for i: int in _buttons.size():
			var valid := _icons[i].texture != null
			_shown = _shown or valid
			var qty := int(items[i].get("quantity", 0)) if items.size() > i else 0
			var text := str(qty) if qty < 1000 else "999+"
			_counts[i].text = text if qty else ""
			var talk := _buttons[i].tooltip_text
			_buttons[i].accessibility_name = "Espaço %d, %s" % [i + 1, talk if valid else "vazio"]
			_buttons[i].accessibility_description = "%d na mochila" % qty if qty else ""
		changed = true
	var open := (_shown or selected >= 0) and not stowed
	if panel.visible != open:
		panel.visible = open
		changed = true
	if _index != selected:
		_index = selected
		panel.queue_redraw()
		changed = true
	if label.text != caption:
		label.text = caption
		changed = true
	var display := panel.visible and shown and not caption.is_empty()
	if label.visible != display:
		label.visible = display
		changed = true
	return changed


func lay(left: float, right: float, bottom: float, small: bool, large: bool, touch: bool) -> void:
	var place := Vector3(left, right, bottom)
	var signature := int(large) + 2 * int(small) + 4 * int(touch)
	if _bounds == place and signature == _version:
		_place_label(left, right)
		return
	_bounds = place
	_version = signature
	var room := right - left
	var fit := int((room - 4) / 7.74)
	var default := 52 if large else (42 if small else 46)
	_unit = mini(fit, default)
	for k: int in range(SLOTS.size() - 1, -1, -1):
		_case = SLOTS[k]
		if _case <= _unit:
			break
	_source = "case" + str(_case)
	# At the smallest inset widths the grab handles shorten to
	# preserve thumb space. Input stays on the seven slots.
	_unit = mini(default, int((room - 10) / 7))
	if _unit >= _case + 4 and _unit < default:
		_unit = maxi(_case, _unit - 1)
	_cap = mini(roundi(_unit * .37), maxi(0, floori((room - _unit * 7) / 2)))
	_height = maxi(39 if touch else 36, _unit + 3)
	var x := floorf((left + right - _unit * 7) / 2)
	var y := bottom - _height
	for i: int in _buttons.size():
		var b := _buttons[i]
		b.custom_minimum_size = Vector2(_unit, _height)
		var side := clampi(_unit - 8, 18, 36)
		Parts.place(_icons[i], ceilf((_unit - side) * .5), floorf((_height - side) * .5), side, side)
		Parts.place(_keys[i], 3, 1, _unit - 6, 13)
		_keys[i].visible = not touch
		var count_h := Parts.Atelier.button_font().get_height(11)
		_parts_count(i, count_h)
	Parts.place(panel, x, y, _unit * 7, _height)
	_font_size = 14 if large else 12
	Parts.size_type(label, _font_size)
	_place_label(left, right)
	panel.queue_redraw()


func _place_label(left: float, right: float) -> void:
	var title_w := minf(
		right - left,
		maxf(56, Parts.text_width(Parts.Atelier.button_font(), _font_size, label.text) + 24)
	)
	var title_h := roundf(Parts.Atelier.button_font().get_height(_font_size)) + 8
	var title_x := clampf(panel.position.x + (_index + .5) * _unit - title_w * .5, left, right - title_w)
	Parts.place(label, title_x, panel.position.y - title_h, title_w, title_h)


func open_at(slot: int) -> void:
	_index = slot
	panel.show()
	panel.queue_redraw()


func bounds() -> Rect2:
	var r := panel.get_rect()
	return Rect2(r.position - Vector2(_cap, 0), r.size + Vector2(2 * _cap, 0))


func _parts_count(i: int, height: float) -> void:
	Parts.place(_counts[i], 1, _height - height - 3, _unit - 5, height)


func _draw() -> void:
	var at := Parts.region(_source)
	var sz := at.size
	var cap := roundf(_case * .37)
	var draw_width := _unit * 7
	panel.draw_texture_rect_region(
		Parts.ATLAS, Rect2(-_cap, 0, _cap, _height), Rect2(at.position, Vector2(cap, sz.y))
	)
	panel.draw_texture_rect_region(
		Parts.ATLAS,
		Rect2(0, 0, draw_width, _height),
		Rect2(at.position + Vector2(cap, 0), Vector2(sz.x - 2 * cap, sz.y))
	)
	panel.draw_texture_rect_region(
		Parts.ATLAS,
		Rect2(draw_width, 0, _cap, _height),
		Rect2(at.position + Vector2(sz.x - cap, 0), Vector2(cap, sz.y))
	)
	if _focus >= 0 or _active >= 0:
		var target := _active if _active >= 0 else _focus
		panel.draw_rect(
			Rect2(target * _unit + 1, 3, _unit - 2, _height - 8),
			Color(.94, .80, .55, .08 if _active < 0 else .17)
		)
	if _index < 0:
		return
	var x := float(_index * _unit + 1)
	var width := float(_unit - 2)
	var upper := 4.0
	var lower := float(_height - 7)
	panel.draw_rect(Rect2(x, upper, width, lower - upper), Color(.30, .67, .55, .29))
	for coord: Vector2 in [
		Vector2(x, upper), Vector2(x + width, upper), Vector2(x, lower), Vector2(x + width, lower)
	]:
		var dx := 1 if coord.x == x else -1
		var dy := 1 if coord.y == upper else -1
		var start := coord + Vector2(-1 if dx < 0 else 0, -1 if dy < 0 else 0)
		panel.draw_rect(Rect2(start.x if dx > 0 else start.x - 6, start.y, 7, 2), Parts.BRASS)
		panel.draw_rect(Rect2(start.x, start.y if dy > 0 else start.y - 5, 2, 6), Parts.BRASS)
		panel.draw_rect(Rect2(start.x, start.y, 1, 1), Parts.INK)
	# A fixed light notch on the selected pocket remains distinct
	# if the palette is viewed in grayscale.
	var cx := roundf(x + width * .5)
	panel.draw_rect(Rect2(cx - 4, 0, 9, 2), Parts.INK)
	panel.draw_rect(Rect2(cx - 2, 2, 5, 2), Parts.BRASS)
	panel.draw_rect(Rect2(cx, 4, 1, 1), Parts.BRASS)
