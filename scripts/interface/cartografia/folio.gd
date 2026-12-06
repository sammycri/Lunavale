extends HBoxContainer
## Shared index of named, selectable destinations. Each shape in the
## print has a corresponding text button with a large, stable hit area.
const K = preload("kit.gd")
var print_area: Control
var page: PanelContainer
var index: VBoxContainer
var buttons: Dictionary
var note: Label
var title: Label
var current: HBoxContainer
var scroll: ScrollContainer
var attached: Button
var header: Button
var _base: VBoxContainer
var _task := 0
var _large: bool
var _selected := ""


func underground(snapshot: Dictionary, large: bool, close_btn: Button) -> void:
	var floor_map := preload("floor.gd").new()
	floor_map.name = "DungeonChart"
	floor_map.configure(snapshot)
	var use_id := "mine_descend" if floor_map.marks.targets.has("mine_descend") else "mine_ascend"
	mount(floor_map, "Piso %d" % snapshot.level, str(snapshot.biome), large, close_btn, close_btn, use_id)
	title.name = "MapPlaceStatus"


func mount(
	chart: Control,
	place: String,
	subtitle: String,
	large: bool,
	close_btn: Button,
	flip: Button,
	point: String
) -> void:
	name = "SurveyFolio"
	_large = large
	attached = close_btn
	header = flip
	add_theme_constant_override("separation", 8)
	size_flags_vertical = SIZE_EXPAND_FILL
	print_area = chart
	add_child(chart)
	chart.oriented.connect(_choose_from_chart)
	page = PanelContainer.new()
	page.name = "Waypoints"
	K.paper(page)
	add_child(page)
	_base = K.vbox(page, "Leaf", 5)
	scroll = ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	title = K.caption(place, 20)
	K.heading(title, 21 if large else 18)
	_base.add_child(title)
	if print_area.name == "DungeonChart" and not subtitle.is_empty():
		_base.add_child(K.caption(subtitle, 16 if large else 13))
	current = K.strip(_base, 4)
	K.insert("you16", current, Vector2(15, 19))
	var at := K.caption("Você está aqui", 14)
	K.strong(at, 16 if large else 14, K.SEA)
	current.add_child(at)
	K.rule(_base)
	_base.add_child(scroll)
	index = K.vbox(scroll, "Index", 4)
	var kind := ""
	for id: String in chart.marks.targets:
		var data: Dictionary = chart.marks.targets[id]
		var title3: String = data.get("group", "Passagens")
		if title3 != kind:
			kind = title3
			var lead := K.caption(title3, 13)
			K.strong(lead, 16 if large else 13, K.WARM)
			index.add_child(lead)
		var button := Button.new()
		button.name = "Destination_" + id
		button.toggle_mode = true
		button.text = data.title
		button.accessibility_description = data.get("reason", "")
		button.custom_minimum_size = Vector2(0, 38)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.mouse_filter = Control.MOUSE_FILTER_PASS
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		K.bookmark(button, data.symbol + "16", large)
		button.add_theme_color_override("font_focus_color", K.A.INK)
		button.add_theme_stylebox_override("hover_pressed", K.A.frame(&"keyTeal", 5))
		button.add_theme_color_override("font_hover_pressed_color", K.A.INK)
		button.pressed.connect(_select.bind(id))
		button.focus_entered.connect(_select.bind(id))
		index.add_child(button)
		buttons[id] = button
	note = K.caption("", 16 if large else 13)
	note.name = "SurveyCondition"
	index.add_child(note)
	if not buttons.has(point) and not buttons.is_empty():
		point = buttons.keys()[0]
	resized.connect(_layout)
	scroll.resized.connect(_defer_align)
	_layout()
	_select(point)
	_link()


func _layout() -> void:
	var edge := clampf(roundf(size.x * .29), minf(161, size.x * .45), 214)
	page.custom_minimum_size.x = edge
	current.visible = size.y >= 160


func _link() -> void:
	if not is_inside_tree() or buttons.is_empty():
		return
	var chain := buttons.values()
	if attached != header:
		chain.append(attached)
	chain.append(header)
	for i in chain.size():
		var here: Button = chain[i]
		var back: Button = chain[(i - 1 + chain.size()) % chain.size()]
		var forth: Button = chain[(i + 1) % chain.size()]
		here.focus_previous = here.get_path_to(back)
		here.focus_next = here.get_path_to(forth)
		here.focus_neighbor_top = here.focus_previous
		here.focus_neighbor_bottom = here.focus_next
		here.focus_neighbor_left = here.focus_previous
		here.focus_neighbor_right = here.focus_next


func _select(point: String) -> void:
	if not buttons.has(point) or not note:
		return
	if buttons.has(_selected) and _selected != point:
		buttons[_selected].set_pressed_no_signal(false)
	if _selected != point:
		print_area.select(point)
	_selected = point
	buttons[point].set_pressed_no_signal(true)
	var info: Dictionary = print_area.marks.targets[point]
	note.text = (
		"Rony, no Brejo Manso, sabe abrir a mina."
		if point == "mine" and "Rony" in info.reason
		else info.reason
	)
	note.visible = not note.text.is_empty()
	# Reason already appears in the deep sheet header. Avoid repetition.
	if print_area.name == "DungeonChart":
		var readable := _directions(point)
		note.text = readable
		note.visible = not readable.is_empty() and size.y >= 260
	if print_area.marks.ground.is_empty() and note.text.is_empty():
		note.text = "Sem caminho traçado até este marco."
		note.show()
	if note.visible:
		index.move_child(
			note, buttons[point].get_index() + (1 if buttons[point].get_index() < note.get_index() else 0)
		)


func focus_marker() -> void:
	if not is_visible_in_tree() or not buttons.has(_selected):
		return
	buttons[_selected].grab_focus()
	_defer_align()


func _directions(point: String) -> String:
	if point == "pool":
		return "A linha termina na margem, onde a vara alcança a água."
	if point == "mine_ascend":
		return "A escada da parede norte leva de volta à superfície."
	if point == "mine_descend":
		var label1: Dictionary = print_area.marks.targets[point]
		return "No fim da linha fica a passagem para o andar de baixo." if label1.reason.is_empty() else ""
	return ""


func _defer_align() -> void:
	_task += 1
	var id := _task
	for i: int in 2:
		if not is_inside_tree():
			return
		await get_tree().process_frame
	if id != _task or not is_visible_in_tree() or not buttons.has(_selected):
		return
	var chosen: Button = buttons[_selected]
	if not chosen.has_focus():
		return
	var total := chosen.size.y
	if note.visible:
		total += note.size.y
	if chosen.position.y + total <= scroll.size.y:
		scroll.scroll_vertical = 0
	else:
		scroll.scroll_vertical = maxi(
			0, roundi(chosen.position.y - minf(15, maxf(0, scroll.size.y - total - 5)))
		)


func _choose_from_chart(id: String) -> void:
	_select(id)
	focus_marker()
