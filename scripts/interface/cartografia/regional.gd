extends "res://scripts/vertical_slice_map.gd"
## The old atlas remains the owner of place names, stories, festival
## records, legal travel and the keyboard focus graph.
const K = preload("kit.gd")
const Roads = preload("roads.gd")
const Terrain = preload("res://assets/art/interface/cartografia/territorio.res")
var _large := false
var _done := false
var _stacked := false
var _labels: Dictionary
var _faces: Dictionary
var _quads: Dictionary
var _widths: Dictionary
var _empties: Dictionary
var _active_path := PackedStringArray()
var _walk: VBoxContainer
var _walk_body: Label
var _anchor: HBoxContainer
var _badge: TextureRect
var _home: Label
var _front: CanvasLayer
var _location_bar: Button
var _local_mode := false
var _page: HBoxContainer
var _return_route: Callable
var _old_back: Dictionary
var _last_destination := ""
var _region_seen := ""


func open(host: CanvasLayer, snapshot: Dictionary, travel: Callable, back: Button, large: bool) -> void:
	_front = host
	configure(snapshot, travel, null, large)
	host.screen_content.add_child(self)
	_atlas_scroll.focus_mode = FOCUS_NONE
	link_header(back)
	for id: String in _markers:
		var button: Button = _markers[id]
		_widths[id] = maxf(67, button.get_combined_minimum_size().x + 16)
	_arrange()
	if not snapshot.get("local", {}).is_empty():
		_mounted()


func _mounted() -> void:
	_location_bar = Button.new()
	_location_bar.name = "TurnAtlas"
	_location_bar.custom_minimum_size = Vector2(105, 38)
	_location_bar.text = "Arredores"
	_location_bar.accessibility_description = "Ver caminhos e entradas em " + ValeWorld.NAMES[_current]
	_location_bar.tooltip_text = "Abrir a planta de " + ValeWorld.NAMES[_current]
	K.bookmark(_location_bar, "chart20", _large, true)
	_location_bar.pressed.connect(_turn)
	_front.header_actions.add_child(_location_bar)
	_return_route = _front.screen_back
	for id: String in FOCUS_ROWS[0]:
		var marker: Button = _markers[id]
		marker.focus_neighbor_top = marker.get_path_to(_location_bar)
	_location_bar.focus_neighbor_right = _location_bar.get_path_to(_close_button)
	_location_bar.focus_neighbor_bottom = _location_bar.get_path_to(_markers["mine"])
	_close_button.focus_neighbor_left = _close_button.get_path_to(_location_bar)
	for p: String in [
		"focus_previous",
		"focus_next",
		"focus_neighbor_left",
		"focus_neighbor_right",
		"focus_neighbor_top",
		"focus_neighbor_bottom"
	]:
		_old_back[p] = [_location_bar.get(p), _close_button.get(p)]


func _turn() -> void:
	if _local_mode:
		_return_to_vale()
		return
	_local_mode = true
	_atlas_scroll.hide()
	_location_bar.text = "Ver o vale"
	_location_bar.tooltip_text = "Voltar à carta regional"
	_location_bar.accessibility_description = _location_bar.tooltip_text
	_front.screen_back = _return_to_vale
	var next := ""
	if _last_destination != "" and _region_seen == _shown:
		next = _last_destination
	elif _active_path.size() > 1:
		next = _active_path[1]
	elif _snapshot.local.points.has("festival_game"):
		next = "festival_game"
	elif _current == "stone":
		next = "mine"
	_region_seen = _shown
	if not _page:
		_page = preload("folio.gd").new()
		var sheet := preload("local.gd").new()
		sheet.configure(_snapshot.local)
		_page.mount(
			sheet,
			ValeWorld.NAMES[_current],
			"Trilhas registradas",
			_large,
			_close_button,
			_location_bar,
			next
		)
		add_child(_page)
		_page._link()
	else:
		_page.show()
		_page._link()
		_page._select(next)
	_page.focus_marker.call_deferred()


func _return_to_vale() -> void:
	if not _local_mode:
		return
	_local_mode = false
	_last_destination = _page._selected
	_page.hide()
	for p: String in _old_back:
		_location_bar.set(p, _old_back[p][0])
		_close_button.set(p, _old_back[p][1])
	_atlas_scroll.show()
	_front.screen_back = _return_route
	_location_bar.text = "Arredores"
	_location_bar.accessibility_description = "Ver caminhos e entradas em " + ValeWorld.NAMES[_current]
	_location_bar.tooltip_text = "Abrir a planta de " + ValeWorld.NAMES[_current]
	_markers[_shown].call_deferred("grab_focus")


func configure(
	snapshot: Dictionary, travel: Callable, close_button: Button, large_text: bool = false
) -> void:
	name = "RegionalSurvey"
	_large = large_text
	super.configure(snapshot, travel, close_button, large_text)
	_chart.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_layout.add_theme_constant_override("separation", 8)
	for key: String in _markers:
		var button: Button = _markers[key]
		button.custom_minimum_size = Vector2.ZERO
		var empty := StyleBoxEmpty.new()
		_empties[key] = empty
		for state: StringName in [&"normal", &"pressed", &"hover", &"hover_pressed", &"focus"]:
			button.add_theme_stylebox_override(state, empty)
		K.strong(button, 16 if _large else 14)
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.mouse_entered.connect(_chart.queue_redraw)
		button.mouse_exited.connect(_chart.queue_redraw)
		button.focus_entered.connect(_chart.queue_redraw)
		button.focus_exited.connect(_chart.queue_redraw)
		var named := button.get_combined_minimum_size()
		_widths[key] = maxf(67, named.x + 16)
	_style_card()
	_done = true
	_select(_shown)
	_arrange()


func _style_card() -> void:
	K.paper(_sidebar, 10)
	K.bookmark(_travel_button, "walk20", _large, true)
	_travel_button.custom_minimum_size.y = 35
	K.heading(_details_title, 22 if _large else 19)
	K.strong(_details_state, 16 if _large else 14, K.SEA)
	K.body(_description, 17 if _large else 14)
	K.body(_connections, 15 if _large else 13)
	_details_title.name = "PlaceTitle"
	var details: VBoxContainer = _details_title.get_parent()
	details.add_theme_constant_override("separation", 6)
	_home = details.get_child(-1)
	_home.text = _home.text.trim_prefix("◉  ")
	K.strong(_home, 15 if _large else 12, K.SEA)
	_anchor = K.strip(details, 4)
	K.insert("you16", _anchor, Vector2(14, 17))
	_home.reparent(_anchor)
	_home.size_flags_horizontal = SIZE_EXPAND_FILL
	_home.accessibility_description = "Lugar onde você está"
	var spot := K.strip(details, 5)
	details.move_child(spot, 1)
	_badge = K.insert("you16", spot, Vector2(15, 18))
	_details_state.reparent(spot)
	_details_state.size_flags_horizontal = SIZE_EXPAND_FILL
	if is_instance_valid(_festival_note):
		_festival_note.add_theme_stylebox_override("panel", K.A.frame(&"enamel", 7))
		var card: Node = _festival_note.get_child(0)
		K.strong(card.get_child(0), 15 if _large else 12, K.STITCH)
		K.heading(card.get_child(1), 17 if _large else 15, K.A.INK)
		K.body(card.get_child(2), 16 if _large else 13, K.A.INK)
	_walk = K.vbox(details, "TravelDirections", 2)
	details.move_child(_walk, spot.get_index() + 1)
	var row := K.strip(_walk, 4)
	K.insert("walk16", row, Vector2(17, 17))
	var method := K.caption("Caminho a pé", 16 if _large else 13)
	K.strong(method, 16 if _large else 13, K.WARM)
	row.add_child(method)
	_walk_body = K.caption("", 15 if _large else 13)
	_walk_body.name = "Wayfinding"
	_walk.add_child(_walk_body)
	K.rule(_walk)
	var h2 := K.caption("Saídas", 13)
	K.strong(h2, 15 if _large else 13, K.WARM)
	details.add_child(h2)
	details.move_child(h2, _connections.get_index())
	var keyline := K.rule(details)
	details.move_child(keyline, h2.get_index())


func _select(id: String) -> void:
	super._select(id)
	if not _done:
		return
	if id == _current and _snapshot.region != _current:
		_details_state.text = "Você está em " + ValeWorld.NAMES[_snapshot.region]
	_active_path = Roads.route(_current, id)
	_walk_body.text = Roads.instructions(_active_path)
	_walk.visible = _active_path.size() > 1
	_badge.texture = K.crop("you16" if _current == id else "flag16")
	_anchor.visible = id != _current
	for key: String in _markers:
		var marker: Button = _markers[key]
		K.pigment(marker, K.A.INK if key == id else K.LABEL)
		var text := PackedStringArray()
		if key == _current:
			text.append("Você está aqui")
		elif _snapshot.visited.get(key, false):
			text.append("Visitado")
		else:
			text.append("A descobrir")
		if key == _shown:
			text.append("Lugar selecionado")
		if key == _festival.get("region"):
			text.append("%s · %s. %s." % [_festival.state, _festival.hours, _festival.location])
		marker.accessibility_description = ". ".join(text)
	_layout_markers()


func _arrange() -> void:
	if not _done or not is_inside_tree():
		return
	var needed := 264.0 if not _large else 288.0
	for row: Array in FOCUS_ROWS:
		var width := float((row.size() - 1) * 4 + 12)
		for id: String in row:
			width += _widths[id]
		needed = maxf(width, needed)
	var sidebar := clampf(size.x * .29, 135 if not _large else 151, 238)
	_stacked = size.x < needed + 8 + sidebar
	_layout.vertical = _stacked
	var height := 155 if _large else 144
	if _stacked:
		height = maxi(height, mini(int((size.x - 14) * .53), int(size.y)))
	_atlas_scroll.vertical_scroll_mode = (
		ScrollContainer.SCROLL_MODE_AUTO
		if _stacked or size.y < height
		else ScrollContainer.SCROLL_MODE_SHOW_NEVER
	)
	_atlas_scroll.horizontal_scroll_mode = (
		ScrollContainer.SCROLL_MODE_AUTO if size.x < needed + 14 else ScrollContainer.SCROLL_MODE_SHOW_NEVER
	)
	_chart.custom_minimum_size = Vector2(needed, height)
	_sidebar.custom_minimum_size = Vector2(0, 166) if _stacked else Vector2(sidebar, 0)
	_layout_markers()


func _layout_markers() -> void:
	if not _done or not is_inside_tree():
		return
	var area := _chart.size
	var step := floorf((area.y - 8) / 3.0)
	var label_h := 28 if _large else 24
	var h := minf(label_h + 61, step - 1)
	var tier := 0
	for row: Array in FOCUS_ROWS:
		var bar := 4 + step * tier
		var edge := 6.0
		var positions: Dictionary
		for id: String in row:
			var anchor := Vector2(SPOTS[id]) * area
			var width: float = _widths[id]
			positions[id] = roundf(maxf(edge, anchor.x - width * .5))
			edge = positions[id] + width + 5
		edge = area.x - 6
		for i in range(row.size() - 1, -1, -1):
			var id: String = row[i]
			var width: float = _widths[id]
			var x := floorf(minf(positions[id], edge - width))
			var top := bar + roundf((step - h) * .5)
			if id == "mine":
				top = bar
			elif id == "stone":
				top = bar + step - h
			var name_tag := Rect2(x, top + h - label_h, width, label_h)
			var budget := h - label_h
			if id != _current and id != _shown:
				var cap := 39 if id in ["lake", "forest", "grove", "mine"] else 49
				budget = minf(cap, budget)
			var mark := K.scale_for(id, budget)
			var pic := K.locate(mark).size
			var center := Vector2(roundf(x + width * .5), roundf(name_tag.position.y - pic.y * .5))
			_labels[id] = name_tag
			_faces[id] = mark
			_points[id] = center + Vector2(0, pic.y * .30)
			_quads[id] = Rect2((center - .5 * pic).round(), pic)
			var marker: Button = _markers[id]
			var box: StyleBoxEmpty = _empties[id]
			var inset := ceilf(h - label_h)
			if box.get_content_margin(SIDE_TOP) != inset:
				box.set_content_margin(SIDE_TOP, inset)
			marker.position = Vector2(x, top)
			marker.size = Vector2(width, h)
			edge = x - 5
		tier += 1
	_chart.queue_redraw()


func _draw_chart() -> void:
	if not _done or _labels.is_empty():
		return
	var size2 := _chart.size
	var area := Rect2(Vector2.ZERO, size2)
	_chart.draw_texture_rect(Terrain, area, false)
	K.pins(_chart, area.grow(-1))
	var narrow := size2.x < 400
	K.rose(_chart, Vector2(24, 32) if narrow else Vector2(28, 39), 24 if narrow else 36)
	Roads.paint(_chart, _points, _active_path)
	for id: String in _labels:
		var pic: Rect2 = _quads[id]
		var tint := Color.WHITE
		if not _snapshot.visited.get(id, false) and id != _shown and id != _current:
			tint = Color("efe0c7")
		K.symbol(_chart, _faces[id], pic.get_center() + Vector2(2, 2), Color(.15, .14, .11, .48))
		K.symbol(_chart, _faces[id], pic.get_center(), tint)
		var held := id == _shown
		var label: Rect2 = _labels[id]
		var button: Button = _markers[id]
		var focus := button.has_focus()
		var nameplate := &"keyTeal" if held else &"keyAmber" if button.is_hovered() else &"keyPaper"
		_chart.draw_style_box(K.A.frame(nameplate), label)
		if focus:
			_chart.draw_rect(label.grow(1), K.INK, false, 2)
			_chart.draw_rect(label.grow(1), K.BRASS, false, 1)
		if id == _current or held:
			var size3 := 16 if pic.size.y < 31 else 24
			var at := Vector2(pic.position.x + 1, pic.end.y - size3 * .58)
			at.x = maxf(at.x, size3 * .6)
			K.symbol(_chart, ("you" if id == _current else "flag") + str(size3), at)
