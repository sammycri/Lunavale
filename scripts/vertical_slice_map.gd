extends VBoxContainer
## The drawing and native focus targets share the same cartographic coordinates.
const UI := preload("res://scripts/ui_components.gd")
const SPOTS := {
	"stone":Vector2(0.43,0.22),"mine":Vector2(0.75,0.13),
	"farm":Vector2(0.17,0.49),"town":Vector2(0.49,0.49),"lake":Vector2(0.83,0.47),
	"grove":Vector2(0.16,0.81),"forest":Vector2(0.49,0.80),"marsh":Vector2(0.83,0.81),
}
const ROUTES := [
	["farm","town","leste","oeste"],["town","stone","norte","sul"],["town","lake","leste","oeste"],
	["town","forest","sul","norte"],["forest","grove","oeste","leste"],["forest","marsh","leste","oeste"],
	["stone","mine","nordeste","saída para Pedra Clara"],
]
const LABELS := {"farm":"Fazenda","town":"Lunavale","stone":"Pedra Clara","lake":"Lago Sereno",
	"forest":"Bosque","grove":"Verdelume","marsh":"Brejo Manso","mine":"Aurora"}
const TERRITORIES := {
	"farm":"A estrada leste leva à praça. A Casa do Recomeço fica entre o pomar e os canteiros.",
	"town":"Da praça, siga ao norte para Pedra Clara, ao leste para o lago ou ao sul para o bosque.",
	"stone":"Siga a via de pedra e os trilhos para nordeste. A entrada da Aurora fica junto às lanternas.",
	"lake":"O píer e a banca de Iara ficam à beira do lago. Siga para oeste para voltar à praça.",
	"forest":"No bosque, o caminho leste leva ao brejo. Ao norte, a estrada volta à praça.",
	"grove":"A clareira fica a oeste do bosque. A trilha leste é o caminho de volta.",
	"marsh":"A trilha cruza a passarela e volta ao bosque pelo oeste. Rony costuma caminhar perto dos rastros.",
	"mine":"A escadaria marcada com uma seta para cima retorna a Pedra Clara.",
}
const EXPANSION_TERRITORIES := {
	"farm":"O pomar fica a oeste da casa. Os canteiros e a caixa de vendas ficam ao sul da estrada que leva à praça, a leste. A bancada do poço fica a leste da caixa de vendas.",
	"town":"A mesa comunitária fica junto ao poço, a horta fica a leste dele e a ferraria de Bento fica a oeste. A escola fica entre a casa de Célia e a loja de Nilo. A alameda ao sul do poço leva à cozinha de Dora. O arquivo fica a sudoeste e o correio a sudeste.",
	"forest":"Na figueira, siga a trilha sob o arco até Lunavale. A sala de Lia fica junto à trilha leste. O abrigo de Sol fica ao sul.",
	"marsh":"O abrigo de Rony fica perto da entrada oeste. A oficina de Davi fica na clareira junto à passarela. O posto de Joana fica entre a oficina e a Casa das Marés. A trilha sul leva ao Remanso. Volte ao bosque pelo oeste.",
	"stone":"O posto fica a oeste do guincho e o ateliê de Mara a leste. Os trilhos saem do guincho e chegam à Aurora, no nordeste. O painel do elevador fica junto ao guincho. Santuário dos Ecos a sudoeste. O depósito fica na estrada sul para Lunavale. A pensão fica a oeste dessa estrada.",
	"grove":"Siga a trilha do viveiro até o Santuário das Folhas. O apiário fica ao norte da trilha central. A saída leste volta ao bosque.",
	"lake":"Siga pela margem entre a Banca de Iara e o píer. Em dias de chuva ela atende dentro da banca. O Santuário das Águas fica ao norte do píer. A oficina fica no lado de Lunavale e o observatório a leste do santuário. Volte à praça pelo oeste.",
}
const PARENTS := {"farm_house":"farm","bento_workshop":"town","celia_house":"town","marsh_house":"marsh","ema_home":"marsh","iara_shop":"lake","lake_sisters_home":"lake","nilo_shop":"town","flora_conservatory":"grove","otavio_station":"stone","rony_shelter":"marsh","dora_kitchen":"town","mara_workshop":"stone","amelia_archive":"town","amelia_home":"town","lia_field_room":"forest","lake_boat_workshop":"lake","lake_tavern":"lake","sora_observatory":"lake","davi_workshop":"marsh","joana_post":"marsh","rui_depot":"stone","quarry_boarding_house":"stone","verdelume_apiary":"grove","ines_home":"grove","community_school":"town","sol_shelter":"forest","lunavale_post":"town","clovis_workshop":"stone","leaves_shrine":"grove","water_shrine":"lake","echo_shrine":"stone"}
const FOCUS_ROWS := [["stone","mine"],["farm","town","lake"],["grove","forest","marsh"]]
const FOCUS_COLUMNS := [["farm","grove"],["stone","town","forest"],["mine","lake","marsh"]]
const PANE_GAP := 12
const MARKER_GAP := 6
const CHART_PADDING := 4
const GOLD := Color("e8c58b")
const INK := Color("f6e2b6")
const MUTED := Color("c3bda0")
var _chart: Control
var _layout: BoxContainer
var _atlas_scroll: ScrollContainer
var _sidebar: PanelContainer
var _details_scroll: ScrollContainer
var _close_button: Button
var _markers: Dictionary = {}
var _points: Dictionary = {}
var _marker_height := 0.0
var _shown := ""
var _current := ""
var _snapshot: Dictionary
var _travel: Callable
var _details_title: Label
var _details_state: Label
var _description: Label
var _connections: Label
var _travel_button: Button
var _festival: Dictionary
var _festival_note: PanelContainer

func configure(snapshot: Dictionary, travel: Callable, close_button: Button, large_text: bool = false) -> void:
	_snapshot = snapshot
	_festival = snapshot.get("festival",{})
	_travel = travel
	_close_button = close_button
	_current = str(PARENTS.get(snapshot.region,snapshot.region))
	_shown = _current if SPOTS.has(_current) else "town"
	size_flags_vertical = SIZE_EXPAND_FILL
	_atlas_scroll = UI.scroll(self)
	_atlas_scroll.name = "ValeAtlasScroll"
	_atlas_scroll.focus_mode = FOCUS_NONE
	# Keep the chart's minimum from dictating the modal size before a resize.
	_atlas_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_atlas_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_layout = BoxContainer.new()
	_layout.size_flags_horizontal = SIZE_EXPAND_FILL
	_layout.size_flags_vertical = SIZE_EXPAND_FILL
	_layout.add_theme_constant_override("separation",PANE_GAP)
	_atlas_scroll.add_child(_layout)
	_chart = Control.new()
	_chart.name = "ValeChart"
	_chart.clip_contents = true
	_chart.size_flags_horizontal = SIZE_EXPAND_FILL
	_chart.size_flags_vertical = SIZE_EXPAND_FILL
	_chart.resized.connect(_layout_markers)
	_chart.draw.connect(_draw_chart)
	_layout.add_child(_chart)
	var marker_font := 17 if large_text else 14
	for id: String in SPOTS:
		var marker := UI.action(LABELS[id],_select.bind(id),Vector2(92,34))
		marker.name = "Place_" + id
		marker.toggle_mode = true
		marker.tooltip_text = ValeWorld.NAMES[id]
		if id==_festival.get("region"):
			_stamp(marker)
		_chart.add_child(marker)
		marker.add_theme_font_size_override("font_size",marker_font)
		for state: String in ["normal", "hover", "pressed", "focus"]:
			var style: StyleBox = marker.get_theme_stylebox(state).duplicate()
			style.content_margin_left = 5
			style.content_margin_right = 5
			style.content_margin_top = 4
			style.content_margin_bottom = 4
			if id==_festival.get("region") and state=="normal" and style is StyleBoxFlat:
				style.bg_color=Color("#57402c")
				style.border_color=Color("#f6c47b")
			marker.add_theme_stylebox_override(state,style)
		_markers[id] = marker
	_link_focus(FOCUS_ROWS,"focus_neighbor_left","focus_neighbor_right")
	_link_focus(FOCUS_COLUMNS,"focus_neighbor_top","focus_neighbor_bottom")
	var farm: Button = _markers.farm
	farm.focus_neighbor_top = farm.get_path_to(_markers.stone)
	_sidebar = PanelContainer.new()
	_sidebar.name = "ValeDetails"
	_sidebar.add_theme_stylebox_override("panel",UI.box(Color("2e3025"),Color("756544"),10))
	_layout.add_child(_sidebar)
	var sidebar_content := UI.vertical(_sidebar,8)
	_details_scroll = UI.scroll(sidebar_content)
	_details_scroll.name = "ValeDetailsScroll"
	var details := UI.vertical(_details_scroll,8)
	_details_title = UI.label("",24 if large_text else 20,INK,true)
	_details_state = UI.label("",16 if large_text else 13,GOLD,true)
	_details_state.name = "MapPlaceStatus"
	_description = UI.label("",17 if large_text else 14,INK,true)
	_description.name = "MapPlaceDescription"
	_connections = UI.label("",16 if large_text else 13,MUTED,true)
	_connections.name = "MapConnections"
	for label in [_details_title,_details_state]:
		details.add_child(label)
	if not _festival.is_empty():_attach_note(details,large_text)
	for label in [_description,_connections]:
		details.add_child(label)
	var current_name: String = "Abismo das Memórias" if _snapshot.get("endless", false) else ValeWorld.NAMES[_current]
	details.add_child(UI.label("◉  " + current_name,14 if large_text else 12,GOLD,true))
	_travel_button = UI.action("Viajar para cá",func(): _travel.call(_shown),Vector2(0,40))
	_travel_button.add_theme_font_size_override("font_size",marker_font)
	_travel_button.name = "TravelToPlace"
	sidebar_content.add_child(_travel_button)
	for row: Array in FOCUS_ROWS:
		var end: Button = _markers[row.back()]
		end.focus_neighbor_right = end.get_path_to(_details_scroll)
	link_header(close_button)
	_travel_button.focus_neighbor_top = _travel_button.get_path_to(_details_scroll)
	_select(_shown)
	resized.connect(_arrange)
	_arrange.call_deferred()
	_markers[_shown].call_deferred("grab_focus")

func link_header(close_button: Button) -> void:
	# A sheet can build its styled controls before entering the tree.
	# Connect external focus targets once both belong to the same shell.
	if close_button == null: return
	_close_button = close_button
	for id: String in FOCUS_ROWS[0]:
		var marker: Button = _markers[id]
		marker.focus_neighbor_top = marker.get_path_to(_close_button)
	_details_scroll.focus_neighbor_top = _details_scroll.get_path_to(_close_button)
	_travel_button.focus_neighbor_bottom = _travel_button.get_path_to(_close_button)
	_link_next_action()

func _link_next_action() -> void:
	if _close_button == null: return
	_details_scroll.focus_neighbor_bottom = _details_scroll.get_path_to(_travel_button if _travel_button.visible else _close_button)

func _stamp(marker: Button) -> void:
	var icon: Texture2D = _festival.get("icon")
	if icon:
		marker.icon = icon
		var width:=maxi(1,roundi(minf(22.0,22.0*icon.get_width()/float(icon.get_height()))))
		marker.add_theme_constant_override("icon_max_width",width)
		marker.add_theme_constant_override("h_separation",5)
		marker.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	marker.accessibility_name=marker.tooltip_text+" · "+str(_festival.name)
	marker.accessibility_description="%s · %s. %s."%[_festival.state,_festival.hours,_festival.location]
	marker.tooltip_text=marker.accessibility_name+"\n"+marker.accessibility_description


func _attach_note(parent: Control,large: bool) -> void:
	_festival_note=PanelContainer.new()
	_festival_note.name="MapFestival"
	_festival_note.add_theme_stylebox_override("panel",UI.box(Color("433724"),Color("a58857"),7))
	parent.add_child(_festival_note)
	var lines:=UI.vertical(_festival_note,2)
	lines.add_child(UI.label(str(_festival.state)+" · "+str(_festival.hours),16 if large else 13,GOLD,true))
	lines.add_child(UI.label(_festival.name,19 if large else 16,INK,true))
	lines.add_child(UI.label(_festival.location,16 if large else 13,INK,true))


func _arrange() -> void:
	var chart_width := 0.0
	_marker_height = 0.0
	for row: Array in FOCUS_ROWS:
		var row_width := float(CHART_PADDING * 2 + MARKER_GAP * (row.size() - 1))
		for id: String in row:
			var dimensions: Vector2 = _markers[id].get_combined_minimum_size()
			row_width += dimensions.x
			_marker_height = maxf(_marker_height,dimensions.y)
		chart_width = maxf(chart_width,row_width)
	var sidebar_width := clampf(size.x * 0.30,146,230)
	var stacked := size.x < chart_width + PANE_GAP + sidebar_width
	var chart_height := _marker_height * 3 + 44
	_layout.vertical = stacked
	_atlas_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if stacked or size.y < chart_height else ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var scrollbar_width := _atlas_scroll.get_v_scroll_bar().get_combined_minimum_size().x
	_atlas_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if size.x < chart_width + scrollbar_width else ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_chart.custom_minimum_size = Vector2(chart_width,chart_height)
	_sidebar.custom_minimum_size = Vector2(0,160) if stacked else Vector2(sidebar_width,0)
	_layout_markers()

func _link_focus(lines: Array, previous: String, next: String) -> void:
	for line: Array in lines:
		for index in range(1,line.size()):
			var start: Button = _markers[line[index - 1]]
			var finish: Button = _markers[line[index]]
			start.set(next,start.get_path_to(finish))
			finish.set(previous,finish.get_path_to(start))

func _select(id: String) -> void:
	_shown = id
	if _festival_note:
		_festival_note.visible = id==_festival.region
	for key: String in _markers:
		_markers[key].set_pressed_no_signal(key == id)
	_details_title.text = ValeWorld.NAMES[id]
	var seen: bool = bool(_snapshot.visited.get(id,false))
	_details_state.text = "Você está aqui" if id == _current else ("Visitado" if seen else "A descobrir")
	if id == _current and _snapshot.region != _current:
		_details_state.text += " · " + ValeWorld.NAMES[_snapshot.region]
	elif id == _current and id == "mine":
		_details_state.text += " · Piso %d" % _snapshot.floor
	_description.text = TERRITORIES[id]
	if _snapshot.get("expanded_exteriors", false) and EXPANSION_TERRITORIES.has(id):
		_description.text = EXPANSION_TERRITORIES[id]
		if id == "grove" and _snapshot.region == "ines_home":
			_description.text = "A casa de Inês fica a leste do apiário. Pela trilha central, volte ao viveiro ou ao bosque."
		if id == "marsh" and _snapshot.region == "ema_home":
			_description.text = "A casa de Ema fica a leste da Casa das Marés. A passarela para oeste leva ao bosque."
		if id == "lake" and _snapshot.region == "lake_tavern":
			_description.text = "A taverna fica a oeste da oficina de barcos. A estrada que passa em frente leva a Lunavale."
		if id == "lake" and _snapshot.region == "lake_sisters_home":
			_description.text = "A casa fica entre a oficina de barcos e a banca de pesca. A trilha da margem leva ao píer."
		if id == "town" and _snapshot.region == "amelia_home":
			_description.text = "A casa fica a sudoeste do arquivo. Siga a alameda de pedra para voltar à praça."
		if id == "stone" and _snapshot.region == "clovis_workshop":
			_description.text = "A oficina fica entre o Posto dos Mineiros e o guincho. Os trilhos do guincho seguem para a Mina da Aurora."
		if id == "forest" and _snapshot.get("forest_survey", false):
			_description.text = "Carta revisada · Arco ao norte da figueira. Ramal sul da trilha oeste até Sol. Sala de Lia na trilha leste."
	if id == "mine" and not _snapshot.mine_open and id != _current:
		_description.text = "A entrada fica no nordeste de Pedra Clara. Rony, no Brejo Manso, conhece a abertura."
	if id == _current and id == "mine" and _snapshot.get("endless", false):
		_details_title.text = "Abismo das Memórias"
		_description.text = "A escadaria norte volta à entrada em Pedra Clara. O caderno da superfície registra a descida."
	var paths := PackedStringArray()
	for route: Array in ROUTES:
		if id == route[0]:
			paths.append("%s · %s" % [str(route[2]).capitalize(),LABELS[route[1]]])
		elif id == route[1]:
			paths.append("%s · %s" % [str(route[3]).capitalize(),LABELS[route[0]]])
	_connections.text = "\n".join(paths)
	_details_scroll.scroll_vertical = 0
	_travel_button.visible = seen and id != _current and id != "mine" and _travel.is_valid()
	var marker: Button = _markers[id]
	_details_scroll.focus_neighbor_left = _details_scroll.get_path_to(marker)
	_link_next_action()
	_travel_button.focus_neighbor_left = _travel_button.get_path_to(marker)
	_chart.queue_redraw()

func _pos(id: String) -> Vector2:
	return _points.get(id,(Vector2(SPOTS[id]) * _chart.size).round())

func _layout_markers() -> void:
	var previous_bottom := float(CHART_PADDING)
	for row_index in FOCUS_ROWS.size():
		var row: Array = FOCUS_ROWS[row_index]
		var rows_remaining := FOCUS_ROWS.size() - row_index - 1
		# Keep the southern markers inside the atlas when the chart gets shorter.
		var bottom_space := CHART_PADDING + _marker_height + rows_remaining * (_marker_height + MARKER_GAP)
		var max_y := _chart.size.y - bottom_space
		var y := previous_bottom
		var edge := float(CHART_PADDING)
		for id: String in row:
			var marker: Button = _markers[id]
			marker.size = marker.get_combined_minimum_size()
			var point: Vector2 = Vector2(SPOTS[id]) * _chart.size
			var target_y := minf(point.y + 8,max_y)
			marker.position = Vector2(maxf(edge,point.x - marker.size.x / 2),maxf(previous_bottom,target_y)).round()
			edge = marker.position.x + marker.size.x + MARKER_GAP
			y = maxf(y,marker.position.y + marker.size.y)
		edge = _chart.size.x - CHART_PADDING
		for index: int in range(row.size() - 1,-1,-1):
			var marker: Button = _markers[row[index]]
			marker.position.x = minf(marker.position.x,edge - marker.size.x)
			edge = marker.position.x - MARKER_GAP
			_points[row[index]] = marker.position + Vector2(marker.size.x / 2,-8)
		previous_bottom = y + MARKER_GAP
	_chart.queue_redraw()

func _draw_chart() -> void:
	var area := Rect2(Vector2.ZERO,_chart.size)
	_chart.draw_rect(area,Color("646a43"))
	_chart.draw_rect(area.grow(-3),Color("7a7650"),false,2)
	_land([Vector2(0.05,0.07),Vector2(0.39,0.02),Vector2(0.79,0.03),Vector2(0.95,0.17),Vector2(0.78,0.23),
		Vector2(0.47,0.34),Vector2(0.20,0.29),Vector2(0.04,0.22)],Color("777766"))
	_land([Vector2(0.04,0.25),Vector2(0.34,0.31),Vector2(0.36,0.63),Vector2(0.18,0.72),Vector2(0.02,0.63)],Color("8a7c4e"))
	_land([Vector2(0.84,0.27),Vector2(0.96,0.29),Vector2(0.97,0.63),Vector2(0.76,0.69),Vector2(0.69,0.57),Vector2(0.70,0.38)],Color("526e70"))
	_land([Vector2(0.04,0.69),Vector2(0.32,0.59),Vector2(0.48,0.66),Vector2(0.72,0.62),Vector2(0.96,0.68),
		Vector2(0.98,0.96),Vector2(0.04,0.97)],Color("526246"))
	_land([Vector2(0.71,0.69),Vector2(0.95,0.67),Vector2(0.98,0.92),Vector2(0.83,0.96),Vector2(0.68,0.87)],Color("587065"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 721
	for _index in 106:
		var uv := Vector2(rng.randf_range(0.05,0.95),rng.randf_range(0.08,0.94))
		var pixel := (uv*_chart.size).round()
		if uv.y > 0.66 and uv.x < 0.70:
			_tree(pixel,3,Color("394b38"))
		elif uv.y < 0.31:
			_mountain(pixel,6)
		elif uv.x > 0.74 and uv.y < 0.68:
			_chart.draw_line(pixel,pixel+Vector2(10,0),Color("88a19a"),1)
		else:
			_chart.draw_rect(Rect2(pixel,Vector2(4,1)),Color(0.83,0.79,0.57,0.30))
	for route: Array in ROUTES:
		var from := _pos(route[0])
		var to := _pos(route[1])
		var line := PackedVector2Array([from,from.lerp(Vector2(to.x,from.y),0.36),to])
		_chart.draw_polyline(line,Color("514534"),5)
		_chart.draw_polyline(line,GOLD if _shown in [route[0],route[1]] else Color("bea574"),2)
	for id: String in SPOTS:
		_landmark(id,_pos(id)-Vector2(0,4))
	var current := _pos(_current) if SPOTS.has(_current) else _pos("town")
	_chart.draw_circle(current-Vector2(24,6),9,Color("352c22"))
	_chart.draw_circle(current-Vector2(24,6),6,Color("ffe4a1"))
	_chart.draw_circle(current-Vector2(24,6),3,Color("8a4a32"))
	var north := Vector2(_chart.size.x-22,26)
	_chart.draw_colored_polygon(PackedVector2Array([north-Vector2(0,9),north+Vector2(5,6),north,north+Vector2(-5,6)]),INK)
	_chart.draw_string(ThemeDB.fallback_font,north+Vector2(-4,-12),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,11,INK)

func _land(uv: Array, shade: Color) -> void:
	var points := PackedVector2Array()
	for point: Vector2 in uv:
		points.append((point*_chart.size).round())
	_chart.draw_colored_polygon(points,shade)

func _mountain(at: Vector2, height: int) -> void:
	_chart.draw_colored_polygon(PackedVector2Array([at+Vector2(-height,0),at-Vector2(0,height),at+Vector2(height,0)]),Color("575c51"))
	_chart.draw_line(at-Vector2(0,height),at+Vector2(height,0),Color("a19c7d"),1)

func _tree(at: Vector2, height: int, shade: Color) -> void:
	_chart.draw_rect(Rect2(at-Vector2(1,0),Vector2(2,4)),Color("534331"))
	_chart.draw_colored_polygon(PackedVector2Array([at+Vector2(-height,1),at-Vector2(0,height+4),at+Vector2(height,1)]),shade)

func _landmark(id: String, at: Vector2) -> void:
	if _snapshot.get("expanded_exteriors", false):
		match id:
			"farm":
				for row: int in range(3):
					var patch := Rect2(at + Vector2(9, -14 + row * 5), Vector2(19, 4))
					_chart.draw_rect(patch, Color("72533b"))
					for column: int in range(4):
						_chart.draw_rect(Rect2(patch.position + Vector2(2 + 4 * column, 1), Vector2(2, 2)), Color("9ca56b"))
			"town":
				var well := at + Vector2(23, -2)
				_chart.draw_circle(well, 6.0, Color("b7a88a"))
				_chart.draw_circle(well, 3.0, Color("577477"))
			"grove":
				_conservatory(at)
				return
			"forest":
				_tree(at - Vector2(10, 1), 10, Color("2e4c36"))
				_chart.draw_polyline(PackedVector2Array([
					at + Vector2(1, 2), at + Vector2(1, -9), at + Vector2(5, -14),
					at + Vector2(13, -14), at + Vector2(17, -9), at + Vector2(17, 2),
				]), Color("bdab83"), 4)
				return
			"marsh":
				_chart.draw_rect(Rect2(at + Vector2(-20, -8), Vector2(38, 12)), Color("64847b"))
				_chart.draw_rect(Rect2(at + Vector2(-14, -8), Vector2(32, 7)), Color("b09264"))
				for x: int in [-9, -3, 3, 9, 15]:
					_chart.draw_line(at + Vector2(x, -8), at + Vector2(x, -2), Color("6d583e"), 1)
				_chart.draw_line(at + Vector2(-18, 0), at + Vector2(-21, -13), Color("89945e"), 2)
				_chart.draw_line(at + Vector2(-16, 0), at + Vector2(-12, -13), Color("a6a976"), 2)
				return
			"stone":
				_mountain(at - Vector2(9, 1), 13)
				_chart.draw_polyline(PackedVector2Array([
					at + Vector2(0, 3), at + Vector2(3, -13), at + Vector2(14, -13), at + Vector2(18, 3),
				]), Color("ae9270"), 3)
				_chart.draw_line(at + Vector2(9, -13), at + Vector2(9, -2), Color("d9c49c"), 1)
				return
	match id:
		"mine", "stone":
			_mountain(at-Vector2(8,1),15)
			_mountain(at+Vector2(6,2),21)
			if id == "mine":
				_chart.draw_rect(Rect2(at + Vector2(2,-8),Vector2(12,11)),Color("302d29"))
				_chart.draw_line(at+Vector2(7,-4),at+Vector2(18,7),Color("e1b16d"),2)
		"forest", "grove", "marsh":
			_tree(at-Vector2(11,0),8,Color("253f32"))
			_tree(at+Vector2(10,2),10,Color("2f4b36"))
			_tree(at-Vector2(1,5),11,Color("355843"))
		"lake":
			_chart.draw_rect(Rect2(at+Vector2(-18,-7),Vector2(35,4)),Color("aac2b3"))
			_chart.draw_rect(Rect2(at+Vector2(-10,3),Vector2(26,2)),Color("c0d0bc"))
		_:
			_chart.draw_rect(Rect2(at-Vector2(14,14),Vector2(28,18)),Color("d4b178"))
			_chart.draw_colored_polygon(PackedVector2Array([at+Vector2(-17,-12),at-Vector2(0,26),at+Vector2(17,-12)]),Color("634e3c"))
			_chart.draw_rect(Rect2(at-Vector2(4,5),Vector2(8,9)),Color("72553b"))

func _conservatory(at: Vector2) -> void:
	_chart.draw_rect(Rect2(at + Vector2(-19, -11), Vector2(38, 15)), Color("635c41"))
	_chart.draw_colored_polygon(PackedVector2Array([
		at + Vector2(-21, -10), at + Vector2(-12, -22),
		at + Vector2(12, -22), at + Vector2(21, -10),
	]), Color("9ba76c"))
	for x: int in [-13, -5, 3, 11]:
		_chart.draw_rect(Rect2(at + Vector2(x, -8), Vector2(5, 8)), Color("91a58a"))
	_chart.draw_rect(Rect2(at + Vector2(-6, -9), Vector2(7, 13)), Color("435839"))
