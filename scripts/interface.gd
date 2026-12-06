class_name ValeInterface
extends CanvasLayer
signal modal_changed(active: bool)
const PauseLeaf := preload("res://scripts/interface/pause.gd")
const Binding := preload("res://scripts/interface/binding.gd")
const Widgets := preload("res://scripts/ui_components.gd")
const FieldInstruments := preload("res://scripts/interface/hud/board.gd")
var field_instruments: FieldInstruments
const InventoryView := preload("res://scripts/inventory_view.gd")
const CraftedInventory := preload("res://scripts/interface/mochila/inventario.gd")
const ValeMap := preload("res://scripts/vertical_slice_map.gd")
const DungeonChart := preload("res://scripts/dungeon_chart.gd")
const ControlGuide := preload("res://scripts/vertical_slice_controls.gd")
const VillageConversation := preload("res://scripts/village_conversation.gd")
const ValeWeather := preload("res://scripts/vale_weather.gd")
const INK := Color("eae2c8")
const GOLD := Color("dfba74")
const MUTED := Color("a4bab0")
var root: Control
var hud: Control
var _instruments: Control
var shade: ColorRect
var panel: PanelContainer
var conversation_speaker := ""
var body: VBoxContainer
var toast_label: Label
var _journal_notice: Label
var location_label: Label
var time_label: Label
var quest_label: Label
var status_label: Label
var hint_label: Label
var bars: Array[ProgressBar] = []
var tools_row: HBoxContainer
var on_tool: Callable
var on_pause: Callable
var pause_button: Button
var modal: bool = false
var toast_timer: float = 0.0
var theme_data: Theme
var focus_queued: bool = false
var screen_id: String = ""
var screen_back: Callable
var header_actions: HBoxContainer
var header_emblem: TextureRect
var screen_content: VBoxContainer
var screen_footer: Label
var controls_view: VBoxContainer
var inventory_view: ValeInventoryView
var inventory_state: Dictionary = {}
var item_catalog: Variant
var tool_icons: Array[TextureRect] = []
var tool_key_labels: Array[Label] = []
var tool_caption: Label
var _hud_icon_tier: int = -1
var _hud_pickaxe_tier: int = -1
var _hud_sword_tier: int = -1
var _hud_shortcuts: Array = []
var _hud_tool_access: int = -1
const ALL_TOOL_SLOTS := 0b1111111
var _hud_seed: String = ""
var _hud_selected_tool: int = -1
var _panel_preferred := Vector2(608,464)
var _village_conversation: VillageConversation
var _safe_insets := Vector4.ZERO
var _location_panel: PanelContainer
var _stats_panel: PanelContainer
var _touch_rects: Dictionary = {}
var _compact_hud := false
var _notice_bottom := 0.0
var _pickup_notice_active := false
var _pickup_on_right := false
var _actor_on_screen := Rect2()
var touch_hints := false
var fishing_focus := false
var fishing_bite := false
var fishing_cue_style: StyleBoxFlat
var large_story_text := false
var quiet_portraits := false
var _combat_notice_focus := false
var _last_pointer_panel: Dictionary = {}
var _discard_pointer_release: Dictionary = {}
var slice_theme := false
var crafted_ui := false

func _input(event: InputEvent) -> void:
	var source := Vector2i(event.device, -1)
	var repeated: bool
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		repeated = event.double_click
	elif event is InputEventScreenTouch:
		source.y = event.index
		repeated = event.double_tap
	else:
		return
	if event.pressed:
		var page := panel.get_instance_id() if modal and is_instance_valid(panel) else 0
		# The first click can replace a dialogue with a choice at the same
		# coordinates. A native double-click still belongs to the previous page.
		var previous: int = _last_pointer_panel.get(source, page)
		_discard_pointer_release.erase(source)
		_last_pointer_panel[source] = page
		if repeated and page != 0 and page != previous:
			_discard_pointer_release[source] = true
	if _discard_pointer_release.has(source):
		get_viewport().set_input_as_handled()
		if not event.pressed:
			_discard_pointer_release.erase(source)

func _ready() -> void:
	layer = 5
	theme_data = Theme.new()
	theme_data.default_font_size = 16
	theme_data.set_color("font_color","Label",INK)
	theme_data.set_color("font_color","Button",INK)
	theme_data.set_color("font_hover_color","Button",Color.WHITE)
	theme_data.set_color("font_disabled_color","Button",Color("657a73"))
	for state in ["normal","hover","pressed","focus","disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("294a3b") if state in ["hover","pressed"] else Color("1b332f")
		if state == "focus": style.bg_color = Color(0,0,0,0)
		if state == "disabled": style.bg_color = Color("1a2b29")
		style.border_color = GOLD if state == "focus" else Color("496257")
		style.set_border_width_all(2 if state=="focus" else 1)
		style.set_corner_radius_all(3)
		style.content_margin_left = 12
		style.content_margin_right = 12
		style.content_margin_top = 5
		style.content_margin_bottom = 5
		theme_data.set_stylebox(state,"Button",style)
		theme_data.set_stylebox(state,"OptionButton",style)
	theme_data.set_stylebox("normal","LineEdit",Widgets.box(Color("102723"),Color("516b57"),6))
	theme_data.set_color("font_color","LineEdit",INK)
	theme_data.set_color("caret_color","LineEdit",GOLD)
	theme_data.set_color("font_color","OptionButton",INK)
	theme_data.set_stylebox("background","ProgressBar",Widgets.box(Color("11231f"),Color("11231f"),0))
	theme_data.set_stylebox("fill","ProgressBar",Widgets.box(Color("84b796"),Color("84b796"),0))
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = theme_data
	add_child(root)
	root.resized.connect(_layout_panel)
	root.resized.connect(_layout_hud)
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if crafted_ui:
		_instruments=Control.new()
		_instruments.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_instruments.mouse_filter=Control.MOUSE_FILTER_IGNORE
		root.add_child(_instruments)
		_instruments.add_child(hud)
	else:
		root.add_child(hud)
	var loc := make_panel(Rect2(18,16,280,70))
	_location_panel=loc
	hud.add_child(loc)
	pause_button=Button.new()
	pause_button.name="HudPause"
	pause_button.text="Pausa"
	pause_button.size=Vector2(74,46)
	pause_button.focus_mode=Control.FOCUS_NONE
	pause_button.pressed.connect(func():
		if on_pause.is_valid(): on_pause.call())
	hud.add_child(pause_button)
	var loc_content := Control.new()
	loc_content.custom_minimum_size = Vector2(280,70)
	loc.add_child(loc_content)
	location_label = text_label("LUNAVALE",20,GOLD)
	location_label.position = Vector2(14,9)
	loc_content.add_child(location_label)
	time_label = text_label("Primavera • Dia 1 • 07:00",13,MUTED)
	time_label.position = Vector2(14,41)
	loc_content.add_child(time_label)
	var stats := make_panel(Rect2(720,16,222,104))
	_stats_panel=stats
	hud.add_child(stats)
	var stats_content := Control.new()
	stats_content.custom_minimum_size = Vector2(222,104)
	stats.add_child(stats_content)
	status_label = text_label("",13,INK)
	status_label.position = Vector2(12,8)
	stats_content.add_child(status_label)
	for i in range(3):
		var b := ProgressBar.new()
		b.position = Vector2(12,32+i*20)
		b.size = Vector2(194,11)
		b.show_percentage = false
		b.add_theme_font_size_override("font_size",1)
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("101f22")
		bg.set_corner_radius_all(3)
		b.add_theme_stylebox_override("background",bg)
		var fill := bg.duplicate()
		fill.bg_color = [Color("d27a79"),Color("80c6b1"),GOLD][i]
		b.add_theme_stylebox_override("fill",fill)
		stats_content.add_child(b)
		b.set_deferred("size",Vector2(194,10))
		bars.append(b)
	quest_label = text_label("",14,INK)
	quest_label.position = Vector2(24,100)
	quest_label.size = Vector2(335,88)
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest_label.add_theme_color_override("font_shadow_color",Color("142722"))
	quest_label.add_theme_constant_override("shadow_offset_x",1)
	quest_label.add_theme_constant_override("shadow_offset_y",2)
	hud.add_child(quest_label)
	tools_row = HBoxContainer.new()
	tools_row.position = Vector2(255,468)
	tools_row.add_theme_constant_override("separation",5)
	hud.add_child(tools_row)
	for i in range(7):
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = "%d · %s"%[i+1,["Enxada","Sementes","Regador","Picareta","Espada","Vara","Rede"][i]]
		b.custom_minimum_size = Vector2(60,52)
		b.add_theme_font_size_override("font_size",12)
		b.pressed.connect(func(): if on_tool.is_valid(): on_tool.call(i))
		tools_row.add_child(b)
		var icon := Widgets.icon(null,34)
		icon.position=Vector2(14,7)
		icon.size=Vector2(34,34)
		b.add_child(icon)
		tool_icons.append(icon)
		var key := text_label(str(i+1),10,MUTED)
		key.position=Vector2(5,3)
		key.mouse_filter=Control.MOUSE_FILTER_IGNORE
		b.add_child(key)
		tool_key_labels.append(key)
	tool_caption=text_label("Enxada",11,GOLD)
	tool_caption.position=Vector2(255,521)
	tool_caption.size=Vector2(450,17)
	tool_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(tool_caption)
	hint_label = text_label("",13,INK)
	hint_label.position = Vector2(140,433)
	hint_label.size = Vector2(680,24)
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.add_theme_font_size_override("font_size",12)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_color_override("font_shadow_color",Color("142722"))
	hint_label.add_theme_constant_override("shadow_offset_y",2)
	fishing_cue_style = Widgets.box(Color("152828"), Color("e1c383"), 4)
	hud.add_child(hint_label)
	toast_label = text_label("",15,GOLD)
	toast_label.position = Vector2(210,388)
	toast_label.size = Vector2(540,44)
	toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_color_override("font_shadow_color",Color("142722"))
	toast_label.add_theme_constant_override("shadow_offset_y",2)
	toast_label.add_theme_stylebox_override("normal",Widgets.box(Color("18332e"),Color("8c9566"),8))
	toast_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	toast_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	toast_label.hide()
	hud.add_child(toast_label)
	shade = ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02,0.06,0.07,0.76)
	root.add_child(shade)
	shade.hide()
	if ResourceLoader.exists("res://scripts/item_catalog.gd"): set_item_catalog(load("res://scripts/item_catalog.gd"))
	if crafted_ui:
		field_instruments = FieldInstruments.new()
		field_instruments.mount(self)
	_layout_hud.call_deferred()

func set_safe_insets(insets: Vector4, touch_rects: Dictionary = {}) -> void:
	# Insets are already converted from display pixels to viewport coordinates.
	# Keep UI in one safe rectangle; scene/camera coordinates remain unchanged.
	_safe_insets=Vector4(maxf(0,insets.x),maxf(0,insets.y),maxf(0,insets.z),maxf(0,insets.w))
	_touch_rects = touch_rects
	if not is_instance_valid(root): return
	root.offset_left=_safe_insets.x
	root.offset_top=_safe_insets.y
	root.offset_right=-_safe_insets.z
	root.offset_bottom=-_safe_insets.w
	if is_instance_valid(shade):
		shade.offset_left=-_safe_insets.x
		shade.offset_top=-_safe_insets.y
		shade.offset_right=_safe_insets.z
		shade.offset_bottom=_safe_insets.w
	_layout_hud()
	_layout_panel()

func safe_ui_rect() -> Rect2:
	return Rect2(root.position,root.size) if is_instance_valid(root) else Rect2()

func keep_actor_visible(body: Rect2, delta: float, reset: bool = false) -> void:
	_actor_on_screen = body
	if (_pickup_notice_active or field_instruments != null) and toast_label.visible and not modal:
		_position_pickup_notice()
	# Preserve each widget's layout and hit targets. Only the one crossing the
	# character's silhouette becomes translucent at the edge of the map.
	for widget: Control in [_location_panel, _stats_panel, pause_button, quest_label,
			tools_row, tool_caption, hint_label]:
		if not is_instance_valid(widget):
			continue
		if widget.is_visible_in_tree() and widget.get_global_rect().intersects(body.grow(2.0)):
			widget.modulate.a = 1.0 if widget == hint_label and fishing_focus else 0.22
		else:
			widget.modulate.a = 1.0 if reset else move_toward(widget.modulate.a, 1.0, maxf(0.0, delta) * 8.0)

func _layout_hud() -> void:
	if field_instruments != null:
		field_instruments.layout()
		return
	if not is_instance_valid(tools_row) or not is_instance_valid(toast_label): return
	var area: Vector2=root.size
	var touch_layout := touch_hints and _touch_rects.has("inventory") and _touch_rects.has("dash")
	var compact := area.x < (860.0 if touch_layout else 640.0)
	_compact_hud = compact
	var inset := Vector2(_safe_insets.x,_safe_insets.y)
	var side_width := floorf((area.x - 88.0) / 2.0) - 10.0
	if touch_layout:
		side_width = (_touch_rects.inventory as Rect2).position.x - inset.x - 12.0
	var panel_margin := 6.0 if compact else 18.0
	var loc_width := clampf(side_width,90,280) if compact else 280.0
	var stats_width := clampf(side_width,90,222) if compact else 222.0
	_layout_status_panels(loc_width, stats_width, compact)
	_location_panel.position=Vector2(panel_margin,6 if compact else 16)
	_stats_panel.position=Vector2(area.x-stats_width-panel_margin-2,6 if compact else 16)
	if is_instance_valid(pause_button): pause_button.position=Vector2(area.x/2-37,18)
	quest_label.position=Vector2(panel_margin+3, _location_panel.position.y + (62 if compact else 84))
	quest_label.size=Vector2(minf(335,area.x-2*panel_margin),72)
	var left := 4.0
	var right := area.x-4.0
	if touch_layout:
		left = (_touch_rects.joystick as Rect2).end.x-inset.x+5.0
		right = (_touch_rects.dash as Rect2).position.x-inset.x-5.0
	var gap := 2 if compact else 5
	var slot := minf(60,floorf((right-left-6*gap)/7.0))
	var bar_width := slot*7+gap*6
	var bar_x := floorf((left+right-bar_width)/2)
	tools_row.add_theme_constant_override("separation",gap)
	for i in range(tool_icons.size()):
		var b := tools_row.get_child(i) as Button
		b.custom_minimum_size = Vector2(slot,42 if compact else 52)
		var side := minf(34,slot-7)
		tool_icons[i].custom_minimum_size = Vector2.ONE*side
		tool_icons[i].size = Vector2.ONE*side
		tool_icons[i].position = ((b.custom_minimum_size-tool_icons[i].size)/2).floor()
	tools_row.size=Vector2(bar_width,42 if compact else 52)
	tools_row.position=Vector2(bar_x,area.y-tools_row.size.y-19)
	tool_caption.size=Vector2(bar_width,17)
	tool_caption.position=Vector2(bar_x,area.y-19)
	var fishing_width := minf(460.0, area.x - 24.0)
	var fishing_left := (area.x - fishing_width) / 2.0
	var fishing_top := 92.0
	if fishing_left < _location_panel.position.x + _location_panel.size.x:
		fishing_top = maxf(fishing_top, _location_panel.position.y + _location_panel.size.y + 4.0)
	if fishing_left + fishing_width > _stats_panel.position.x:
		fishing_top = maxf(fishing_top, _stats_panel.position.y + _stats_panel.size.y + 8.0)
	var text_width := minf(right-left,680) if touch_layout else minf(area.x-16,680)
	var text_x := floorf((left+right-text_width)/2)
	hint_label.size=Vector2(fishing_width,70) if fishing_focus else Vector2(text_width,44 if compact else 24)
	hint_label.position=Vector2(fishing_left,fishing_top) if fishing_focus else Vector2(text_x,tools_row.position.y-hint_label.size.y-3)
	var notice_width := minf(text_width,540)
	toast_label.size=Vector2(notice_width,44)
	_notice_bottom = tools_row.position.y-5 if touch_layout else area.y-108
	toast_label.position=Vector2(floorf((left+right-notice_width)/2),_notice_bottom-toast_label.size.y)
	if _pickup_notice_active and not modal:
		_layout_pickup_notice()

func _layout_pickup_notice() -> void:
	if field_instruments != null:
		field_instruments.layout()
		return
	var font := toast_label.get_theme_font("font")
	var font_size := toast_label.get_theme_font_size("font_size")
	var text_width := 0.0
	for line in toast_label.text.split("\n"):
		text_width = maxf(text_width, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	var padding := toast_label.get_theme_stylebox("normal").get_minimum_size().x
	toast_label.size = Vector2(minf(ceilf(text_width + padding + 2), floorf(root.size.x * 0.46)), 1)
	_position_pickup_notice()

func _position_pickup_notice() -> void:
	if field_instruments != null:
		field_instruments.avoid(_actor_on_screen)
		return
	var margin := 8.0
	var bottom := _notice_bottom
	if touch_hints and _touch_rects.has("joystick") and _touch_rects.has("dash"):
		bottom = minf(bottom, minf(_touch_rects.joystick.position.y, _touch_rects.dash.position.y) - root.position.y - margin)
	var left := Vector2(margin, floorf(bottom - toast_label.size.y))
	var right := Vector2(root.size.x - margin - toast_label.size.x, left.y)
	var corner := right if _pickup_on_right else left
	if Rect2(root.global_position + corner, toast_label.size).intersects(_actor_on_screen.grow(4.0)):
		_pickup_on_right = not _pickup_on_right
		corner = right if _pickup_on_right else left
		if Rect2(root.global_position + corner, toast_label.size).intersects(_actor_on_screen.grow(4.0)):
			corner.y = maxf(margin, _actor_on_screen.position.y - root.global_position.y - toast_label.size.y - margin)
	toast_label.position = corner

func _layout_status_panels(loc_width: float, stats_width: float, compact: bool) -> void:
	var loc_size := Vector2(loc_width,54 if compact else 70)
	var stats_size := Vector2(stats_width,52 if compact else 104)
	_location_panel.get_child(0).custom_minimum_size = loc_size
	_stats_panel.get_child(0).custom_minimum_size = stats_size
	_location_panel.size = loc_size + Vector2(2,2)
	_stats_panel.size = stats_size + Vector2(2,2)
	location_label.position = Vector2(6,1) if compact else Vector2(14,9)
	time_label.position = Vector2(6,20) if compact else Vector2(14,41)
	time_label.add_theme_font_size_override("font_size",11 if compact else 13)
	time_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if compact else TextServer.AUTOWRAP_OFF
	time_label.size = Vector2(loc_width-time_label.position.x-4,32 if compact else 24)
	status_label.position = Vector2(6,1) if compact else Vector2(12,8)
	for i in range(bars.size()):
		bars[i].position = Vector2(6,20+10*i) if compact else Vector2(12,32+20*i)
		bars[i].size = Vector2(stats_width-(12 if compact else 28),6 if compact else 10)

func set_fishing_focus(active: bool, bite: bool = false) -> void:
	if fishing_focus == active and fishing_bite == bite: return
	fishing_focus=active
	fishing_bite=bite
	quest_label.visible=not active
	if field_instruments != null:
		_refresh_toast_visibility()
		field_instruments.layout()
		return
	hint_label.add_theme_font_size_override("font_size", 18 if bite else 14 if active else 12)
	hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if active else VERTICAL_ALIGNMENT_TOP
	if active:
		hint_label.add_theme_stylebox_override("normal", fishing_cue_style)
	else:
		hint_label.remove_theme_stylebox_override("normal")
	_refresh_toast_visibility()
	_layout_hud()

func set_combat_notice_focus(active: bool) -> void:
	if _combat_notice_focus == active:
		return
	_combat_notice_focus = active
	_refresh_toast_visibility()

func _refresh_toast_visibility() -> void:
	var show_toast := toast_timer > 0.0 and not fishing_focus and (not _combat_notice_focus or modal)
	if is_instance_valid(inventory_view):
		inventory_view.show_notice(toast_label.text if show_toast else "")
		toast_label.hide()
	elif screen_id == "story_journal" and is_instance_valid(_journal_notice):
		_journal_notice.text = toast_label.text if show_toast else ""
		_journal_notice.visible = show_toast
		toast_label.hide()
	elif screen_id == "dungeon_chart" and is_instance_valid(screen_footer):
		screen_footer.text = toast_label.text if show_toast else _footer_text()
		toast_label.hide()
	elif crafted_ui and modal and is_instance_valid(screen_footer) and screen_footer.has_meta("page_hint"):
		var message:String=toast_label.text if show_toast else str(screen_footer.get_meta("page_hint"))
		if screen_footer.text!=message:screen_footer.text=message
		toast_label.hide()
	elif screen_id in ["vale_map","field_notes","social_calendar"] or screen_id.begins_with("festival_"):
		toast_label.hide()
	else:
		toast_label.visible = show_toast
	if field_instruments != null:
		field_instruments.refresh()
	else:
		hint_label.visible = fishing_focus or not (touch_hints and toast_label.visible)

func set_touch_hints(active: bool) -> void:
	if touch_hints==active: return
	touch_hints=active
	_layout_hud()
	if is_instance_valid(pause_button): pause_button.visible=not active
	if is_instance_valid(screen_footer):
		screen_footer.text=_footer_text()+("    ·    Versão %s"%str(ProjectSettings.get_setting("application/config/version")) if screen_id=="title" else "")
	if screen_id=="settings" and is_instance_valid(panel):
		var movement_help: Label=panel.find_child("MovementHelp",true,false)
		var movement_note: Label=panel.find_child("MovementNote",true,false)
		if movement_help: movement_help.text=_movement_help()
		if movement_note: movement_note.text=_movement_note()

func _footer_text() -> String:
	if screen_id == "village_conversation":
		return "Deslize para ler   ·   Toque para responder" if touch_hints else "↑ ↓ Ler   ·   Tab Próxima ação   ·   Enter / A Escolher   ·   Esc / B Voltar"
	if screen_id == "dungeon_chart":
		if crafted_ui:
			return "Toque para traçar uma rota   ·   ×  Voltar" if touch_hints else "↑ ↓  Escolher passagem   ·   Esc / B  Voltar"
		return "×  Voltar" if touch_hints else "Esc / B  Voltar"
	if screen_id == "vale_map":
		return "Toque para escolher   ·   Deslize na ficha   ·   × Voltar" if touch_hints else "Setas  Navegar   ·   Tab  Ficha e ações   ·   Enter / A  Selecionar   ·   Esc / B  Voltar"
	return "Toque para escolher    ·    × para voltar" if touch_hints else "↑ ↓ ← →  Navegar    Enter / A  Confirmar    Esc / B  Voltar"

func _movement_help() -> String:
	return "Analógico na tela\nMover em oito direções\n\nSegure Correr\nAumentar o passo\n\nToque em Esquiva\nDesviar" if touch_hints else "WASD / setas\nMover em oito direções\n\nShift\nCorrer\n\nCtrl\nEsquivar"

func _movement_note() -> String:
	return "Use os botões no alto para abrir Mochila, Diário e Pausa." if touch_hints else "No controle: analógico para mover. Consulte Como jogar para todas as ações."

func make_panel(rect: Rect2) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = rect.position
	p.size = rect.size
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045,0.12,0.12,0.94)
	style.border_color = Color("7f997a")
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.shadow_color = Color(0,0,0,0.22)
	style.shadow_size = 6
	p.add_theme_stylebox_override("panel",style)
	return p

func text_label(value: String, font_size: int = 16, color: Color = INK) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",color)
	return l

func add_portrait(texture: Texture2D) -> void:
	var portrait := TextureRect.new()
	portrait.texture = texture
	portrait.custom_minimum_size = Vector2(78,92)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(portrait)

func open_page(edition:String, title:String, subtitle:String="", on_cancel:Callable=Callable(), preferred_size:=Vector2(640,480))->void:
	if crafted_ui:
		if preferred_size==Vector2(640,480):preferred_size.x=518
		open(title,subtitle,on_cancel,preferred_size,"folio."+edition)
		preload("res://scripts/interface/folio.gd").trim(self,body.get_parent(),body,preferred_size)
	else:open(title,subtitle,on_cancel,preferred_size)

func open(title: String, subtitle: String = "", on_cancel: Callable = Callable(), preferred_size := Vector2(640,480), surface: String = "") -> void:
	_open_shell(title,subtitle,preferred_size,true,surface if crafted_ui else "")
	screen_id="generic"
	screen_back=on_cancel
	var scroll := Widgets.scroll(screen_content)
	body=Widgets.vertical(scroll,5 if crafted_ui else 10)
	screen_footer.text=_footer_text()

func add_text(value: String, font_size: int = 16, color: Color = INK) -> Label:
	var l := text_label(value,font_size,color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(l)
	return l

func open_field_notes(on_back: Callable) -> void:
	open("Pequenas descobertas","Cada encontro deixa uma lembrança. Coleções registram tudo que você já encontrou.",on_back)
	screen_id = "field_notes"
	_refresh_toast_visibility()

func button(value: String, callback: Callable, disabled: bool = false) -> Button:
	var b := Button.new()
	b.text = value
	b.disabled = disabled
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.expand_icon = true
	b.custom_minimum_size.y = 40
	b.add_theme_constant_override("icon_max_width",32)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(callback)
	body.add_child(b)
	if not disabled and not focus_queued:
		focus_queued = true
		_focus_dialog_start.call_deferred(b.get_instance_id())
	return b

func _focus_dialog_start(choice_id: int) -> void:
	# A long conversation/help page opens at its first line, even when the first
	# response sits below the fold. Focusing that response would skip the text.
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(panel) or screen_id not in ["generic","field_notes","social_scene","social_scene_response","social_reaction"]: return
	if not is_instance_id_valid(choice_id):return
	var first_button:=instance_from_id(choice_id) as Button
	if not first_button or not panel.is_ancestor_of(first_button) or not first_button.is_visible_in_tree() or first_button.disabled:return
	# A page can have several columns or supply its own scroll surface.
	# Follow the actual control that this request belongs to.
	var owner_node:=first_button.get_parent()
	while owner_node and owner_node!=panel and not (owner_node is ScrollContainer):
		owner_node=owner_node.get_parent()
	var scroll:=owner_node as ScrollContainer
	if not scroll:
		if not get_viewport().gui_get_focus_owner():first_button.grab_focus()
		return
	if scroll.get_global_rect().encloses(first_button.get_global_rect()): first_button.grab_focus()
	else:
		scroll.focus_neighbor_bottom=scroll.get_path_to(first_button)
		var close_button: Control=panel.find_child("CloseScreen",true,false)
		if close_button!=null: scroll.focus_neighbor_top=scroll.get_path_to(close_button)
		scroll.grab_focus()
		scroll.scroll_vertical=0
		screen_footer.text="Deslize para rolar    ·    Toque para escolher    ·    × para voltar" if touch_hints else "↑ ↓  Rolar    Tab  Próxima ação    Enter / A  Confirmar    Esc / B  Voltar"

func show_village_line(speaker: String, portrait: Texture2D, line: String, options: Array[Dictionary],
		portrait_frames: Array[Dictionary] = [], speaker_id: String = "", on_back: Callable = Callable()) -> void:
	var height := 228.0 if options.size() <= 2 else 278.0
	if large_story_text:
		height += 40.0 if options.size() <= 2 else 20.0
	_begin_panel(Vector2(780, height))
	screen_id = "village_conversation"
	conversation_speaker = speaker_id
	screen_back = on_back if on_back.is_valid() else close
	shade.modulate.a = 0.14
	toast_timer = 0.0
	toast_label.hide()
	if crafted_ui:
		Binding.attach(self,"people")
		shade.modulate.a=0.15
	else:
		panel.add_theme_stylebox_override("panel", VillageConversation.frame_style())
	var frame := Control.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(frame)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, VillageConversation.FRAME_MARGIN)
	frame.add_child(margin)
	var conversation:VillageConversation = preload("res://scripts/interface/escrita/encounter.gd").new() if crafted_ui else VillageConversation.new()
	margin.add_child(conversation)
	var gesture:Array[Dictionary]=portrait_frames
	if crafted_ui and quiet_portraits and not gesture.is_empty():gesture=portrait_frames.slice(-1)
	conversation.configure(speaker, speaker_id, portrait, gesture, line, options,
		_story_font(19), _story_font(14), cancel_modal)
	_village_conversation = conversation
	screen_content = conversation.content
	body = screen_content
	screen_footer = conversation.footer
	screen_footer.text = _footer_text()
	_layout_panel()

func close() -> void:
	header_emblem=null
	header_actions=null
	if is_instance_valid(inventory_view): inventory_state=inventory_view.saved_state()
	inventory_view=null
	_journal_notice = null
	# Detach state before visibility/focus callbacks can re-enter close().
	var closing_panel: PanelContainer=panel
	var was_modal: bool=modal
	# A pressed GUI button can emit again when hidden during the same native /
	# emulated touch sequence. Retire every control before hide/focus callbacks;
	# otherwise its old callback can open a second shell and orphan the first.
	if is_instance_valid(closing_panel):
		closing_panel.set_block_signals(true)
		for child: Node in closing_panel.find_children("*","",true,false): child.set_block_signals(true)
	panel=null
	_village_conversation = null
	conversation_speaker=""
	modal = false
	screen_id=""
	screen_back=Callable()
	if shade:
		shade.modulate.a=1.0
		shade.hide()
	if _instruments:_instruments.show()
	if was_modal: modal_changed.emit(false)
	if is_instance_valid(closing_panel):
		closing_panel.hide()
		if is_instance_valid(closing_panel): closing_panel.queue_free()

## Controller calls this for Esc or the controller's cancel button. In particular,
## settings returns to its origin and inventory can return to the paused screen.
func cancel_modal() -> bool:
	if not modal: return false
	if screen_id=="inventory" and inventory_view is CraftedInventory and inventory_view.cancel_pending():
		return true
	if screen_id == "control_guide" and is_instance_valid(controls_view) and controls_view.cancel_change():
		return true
	if screen_back.is_valid(): screen_back.call()
	elif screen_id!="title": close()
	return true

func _begin_panel(preferred: Vector2) -> void:
	close()
	focus_queued=false
	modal=true
	modal_changed.emit(true)
	if _instruments:_instruments.hide()
	shade.show()
	_panel_preferred=preferred
	panel=make_panel(Rect2(Vector2.ZERO,preferred))
	root.add_child(panel)

func set_header_emblem(texture:Texture2D)->void:
	if not is_instance_valid(header_emblem):return
	header_emblem.texture=texture
	header_emblem.visible=texture!=null

func _open_shell(title: String, subtitle: String, preferred: Vector2, can_close: bool = true, surface: String = "", compact: bool = false) -> void:
	_begin_panel(preferred)
	if crafted_ui:
		Binding.mount(self,title,subtitle,can_close,surface,compact)
		return
	var accent := GOLD
	if slice_theme and surface in ["title","pause","journal","inventory","atlas","controls"]:
		accent = _style_surface(surface)
	# A fixed modal frame prevents an initially narrow wrapped label from feeding
	# its transient minimum height back into the outer PanelContainer.
	var frame := Control.new()
	frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.add_child(frame)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var inset := (10 if compact or root.size.y < 420 else 16) if crafted_ui else (14 if compact else 18)
	for side: String in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,inset)
	frame.add_child(margin)
	var stack := Widgets.vertical(margin,7 if compact else 10)
	stack.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var heading_row := Widgets.horizontal(stack)
	if crafted_ui:
		header_emblem=Widgets.icon(null,40)
		header_emblem.hide()
		heading_row.add_child(header_emblem)
	var titles := Widgets.vertical(heading_row,0)
	titles.add_child(Widgets.label(title,26,accent,true))
	if not subtitle.is_empty(): titles.add_child(Widgets.label(subtitle,12,MUTED,true))
	if crafted_ui:
		header_actions=Widgets.horizontal(heading_row,6)
		header_actions.size_flags_horizontal=Control.SIZE_SHRINK_END
	if can_close:
		var back_size := 40 if slice_theme else 32
		var back := Widgets.action("×",cancel_modal,Vector2(back_size,back_size))
		back.name="CloseScreen"
		back.tooltip_text="Voltar · Esc / B"
		back.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
		heading_row.add_child(back)
	if slice_theme and not surface.is_empty():
		var divider := ColorRect.new()
		divider.color = accent
		divider.modulate.a = 0.42
		divider.custom_minimum_size.y = 1
		divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stack.add_child(divider)
	else:
		stack.add_child(HSeparator.new())
	screen_content=Widgets.vertical(stack,10)
	screen_content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body=screen_content
	screen_footer=Widgets.label(_footer_text(),11,MUTED)
	screen_footer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(screen_footer)
	_layout_panel()

func _style_surface(surface: String) -> Color:
	var colors: Array = {
		"title":["172821","36937a","f3ce85","254739"],
		"pause":["233128","789172","dbcf9f","33483b"],
		"journal":["2c2634","9d85a7","ecc9ef","42354e"],
		"inventory":["30251e","a37b57","efd095","4f382c"],
		"atlas":["292a21","938255","f1d292","403a2b"],
		"controls":["202b30","719491","cae5d5","2c4046"],
	}[surface]
	var accent := Color(colors[2])
	var frame := Widgets.box(Color(colors[0]),Color(colors[1]),1)
	frame.border_width_top = 3
	frame.shadow_color = Color(0.03,0.04,0.03,0.5)
	frame.shadow_size = 9
	frame.shadow_offset = Vector2(0,5)
	panel.add_theme_stylebox_override("panel",frame)
	var surface_theme: Theme = theme_data.duplicate()
	var action := Widgets.box(Color(colors[3]),Color(colors[1]).darkened(0.38),9)
	var hover: StyleBoxFlat = action.duplicate()
	hover.bg_color = action.bg_color.lightened(0.15)
	hover.border_color = Color(colors[1])
	var pressed: StyleBoxFlat = action.duplicate()
	pressed.bg_color = action.bg_color.lightened(0.19)
	pressed.border_color = accent
	surface_theme.set_stylebox("normal","Button",action)
	surface_theme.set_stylebox("hover","Button",hover)
	surface_theme.set_stylebox("pressed","Button",pressed)
	panel.theme = surface_theme
	return accent

func _layout_panel() -> void:
	if not is_instance_valid(panel): return
	if screen_id in ["title", "intro_film"]:
		panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		panel.offset_left = -_safe_insets.x
		panel.offset_top = -_safe_insets.y
		panel.offset_right = _safe_insets.z
		panel.offset_bottom = _safe_insets.w
		if panel.get_child_count():
			panel.get_child(0).call("set_safe_insets", _safe_insets)
		return
	var viewport: Vector2=root.size
	var width := minf(_panel_preferred.x, viewport.x - 24)
	if crafted_ui and screen_id=="pause":
		width=minf(width,maxf(305.0,floorf(viewport.x*0.46)))
	var height := _panel_preferred.y
	if is_instance_valid(_village_conversation):
		height += _village_conversation.extra_height(width, height)
	panel.size=Vector2(width,minf(height,viewport.y-24))
	panel.position=((viewport-panel.size)*0.5).floor()
	if screen_id=="village_conversation":
		panel.position.y=maxf(12.0,viewport.y-panel.size.y-16.0)
		if crafted_ui and _actor_on_screen.has_area():
			var below:=panel.get_global_rect()
			var above:=below
			above.position.y=root.global_position.y+12.0
			if above.intersection(_actor_on_screen).get_area()<below.intersection(_actor_on_screen).get_area():
				panel.position.y=12.0
	elif screen_id=="pause" and slice_theme:
		panel.position.x=maxf(12.0,viewport.x-panel.size.x-16.0)
		if crafted_ui and _actor_on_screen.has_area() and _actor_on_screen.get_center().x > viewport.x*0.51:
			panel.position.x=16

func set_item_catalog(catalog: Variant) -> void:
	item_catalog=catalog
	_hud_icon_tier=-1
	_refresh_tool_icons(0)

func open_trade(title: String, subtitle: String, on_cancel: Callable) -> void:
	open(title, subtitle, on_cancel)
	_clear_trade_toast()

func _clear_trade_toast() -> void:
	toast_timer = 0.0
	toast_label.text = ""
	_refresh_toast_visibility()

func focus_shop_action(action: Button) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(action) or not is_instance_valid(panel) or not panel.is_ancestor_of(action):
		return
	action.grab_focus()
	Widgets.reveal_focus(body.get_parent(), action)

func item_metadata(id: String, tier: int = 0) -> Dictionary:
	if item_catalog!=null:
		if crafted_ui:
			var entry:Dictionary=item_catalog.metadata(id,tier,true)
			if Game.CLOVIS_REPAIR_COST.has(id) and not Game.clovis and Game.clovis_workshop_ready():
				entry.context+=" Separe %d para o conserto de Clóvis."%Game.CLOVIS_REPAIR_COST[id]
			return entry
		return item_catalog.metadata(id,tier).duplicate()
	return {"id":id,"name":id.capitalize(),"description":"","category":"material","category_name":"Materiais","price":0,"sellable":false,"consumable":false,"tool_slot":-1,"icon":null}

func _refresh_tool_icons(tier: int, access: int = ALL_TOOL_SLOTS, shortcuts: Array = []) -> void:
	var pickaxe_tier: int = Game.gear_tier("pickaxe")
	var sword_tier: int = Game.gear_tier("sword")
	if item_catalog == null:
		return
	if _hud_icon_tier == tier and _hud_pickaxe_tier == pickaxe_tier and _hud_sword_tier == sword_tier \
			and _hud_seed == Game.selected_seed and _hud_tool_access == access and _hud_shortcuts == shortcuts:
		return
	_hud_icon_tier=tier
	_hud_pickaxe_tier=pickaxe_tier
	_hud_sword_tier=sword_tier
	_hud_shortcuts=shortcuts
	_hud_seed=Game.selected_seed
	_hud_tool_access=access
	for i: int in range(tool_icons.size()):
		var available := bool(access & (1 << i))
		var button: Button = tools_row.get_child(i)
		if not shortcuts.is_empty():
			var stack: Dictionary = shortcuts[i]
			button.disabled = false
			button.tooltip_text = "" if stack.is_empty() else str(item_catalog.metadata(stack.id, stack.tier).name)
			tool_icons[i].texture = null if stack.is_empty() else item_catalog.texture(stack.id, stack.tier, crafted_ui)
			continue
		button.disabled = not available
		var item: String = Game.selected_seed if i == 1 else InventoryView.TOOL_IDS[i]
		tool_icons[i].texture = item_catalog.texture(item, Game.gear_tier(item), crafted_ui) if available else null

func show_inventory(data: Dictionary, callbacks: Dictionary) -> void:
	var subtitle := "%d ouros" % int(data.get("money", 0))
	if data.get("selling", false):
		var vendor: String = data.get("sale_vendor", "")
		subtitle = "Caixa de venda  ·  " + subtitle if vendor.is_empty() else "Venda para %s  ·  %s" % [vendor, subtitle]
	if not slice_theme: subtitle += "  ·  Itens e ferramentas para a jornada"
	var sale:bool=crafted_ui and bool(data.get("selling",false))
	var title:="Mochila"
	if sale:
		title="Venda para "+str(data.sale_vendor) if data.has("sale_vendor") else "Caixa de venda"
	if crafted_ui:subtitle=CraftedInventory.M.coins(int(data.get("money",0)))
	_open_shell(title,subtitle,Vector2(920,500),true,"sale" if sale else "inventory")
	screen_id="inventory"
	screen_back=callbacks.get("close",Callable(self,"close"))
	inventory_view=CraftedInventory.new() if crafted_ui else InventoryView.new()
	if not crafted_ui:screen_content.add_child(inventory_view)
	inventory_view.configure(self,data,callbacks,inventory_state)
	if crafted_ui:screen_content.add_child(inventory_view)
	if data.has("sale_vendor"):
		_clear_trade_toast()
	else:
		_refresh_toast_visibility()
	if not crafted_ui:
		screen_footer.text="Toque para selecionar   ·   Deslize para rolar   ·   × para voltar" if touch_hints else "Setas  Navegar   ·   Enter / A  Selecionar   ·   Esc / B  Voltar"

func _open_fullscreen(id: String, screen: Control) -> void:
	_begin_panel(root.size)
	screen_id = id
	panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	panel.add_child(screen)
	_layout_panel()

func show_title_screen(data: Dictionary, callbacks: Dictionary) -> void:
	if crafted_ui:preload("res://scripts/interface/postcard.gd").clear_prints()
	var title := preload("res://scripts/valley_title_screen.gd").new()
	_open_fullscreen("title", title)
	var presentation := data.duplicate()
	presentation["safe_insets"] = _safe_insets
	presentation["large_text"] = large_story_text
	presentation["touch"] = touch_hints
	title.configure(presentation, callbacks)

func show_intro_film(after: Callable, reduced_motion: bool, music_level: float, effects_level: float) -> void:
	var film := preload("res://scripts/intro_film.gd").new()
	_open_fullscreen("intro_film", film)
	screen_back = film.request_skip
	film.finished.connect(func(_skipped: bool): after.call(), CONNECT_ONE_SHOT)
	film.set_audio_levels(music_level, effects_level)
	film.configure(reduced_motion, 1.2 if large_story_text else 1.0)

func show_pause_screen(data: Dictionary, callbacks: Dictionary) -> void:
	if crafted_ui:
		PauseLeaf.new().present(self,data,callbacks)
		return
	var preferred := Vector2(438,460) if slice_theme else Vector2(810,472)
	_open_shell("Pausa" if slice_theme else "Uma pausa",str(data.get("location","Lunavale"))+"  ·  "+str(data.get("day_label","")),preferred,true,"pause")
	screen_id="pause"
	screen_back=callbacks.get("resume",Callable(self,"close"))
	var columns: Container
	if slice_theme:
		shade.modulate.a = 0.28
		columns = Widgets.vertical(screen_content,14)
	else:
		columns = Widgets.horizontal(screen_content,20)
	var context := Widgets.vertical(columns,12)
	context.custom_minimum_size.x=330
	var quest := Widgets.card(context,Color("1c352e"),14)
	if not slice_theme: quest.add_child(Widgets.label("NO SEU DIÁRIO",11,GOLD))
	quest.add_child(Widgets.label(str(data.get("quest_title","Sua jornada continua")),21,INK,true))
	quest.add_child(Widgets.label(str(data.get("quest_objective","Explore a vila e converse com seus moradores.")),14,MUTED,true))
	if not slice_theme:
		context.add_child(Widgets.label("%d ouros"%int(data.get("money",0)),17,GOLD))
		context.add_child(Widgets.label("O tempo descansa enquanto este menu está aberto.",13,MUTED,true))
	var actions := GridContainer.new()
	actions.columns=2
	actions.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	actions.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	actions.add_theme_constant_override("h_separation",8)
	actions.add_theme_constant_override("v_separation",9)
	columns.add_child(actions)
	for entry: Array in [["Continuar","resume"],["Mochila","inventory"],["Diário","journal"],["Mapa","map"],["Salvar","save"],["Opções","settings"],["Menu principal","title"]]:
		var button := _menu_action(actions,entry[0],callbacks,entry[1],false,Vector2(165,41) if slice_theme else Vector2(194,48))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_layout_panel()

func show_surface_confirmation(confirm: Callable) -> void:
	_open_shell("Voltar à superfície?","A escadaria leva de volta a Pedra Clara.",Vector2(440,242 if crafted_ui else 212),true,"folio.stairs" if crafted_ui else "")
	screen_id = "aurora_exit"
	screen_back = close
	var callbacks := {"stay":close,"ascend":confirm}
	_menu_action(screen_content,"Continuar na mina",callbacks,"stay")
	_menu_action(screen_content,"Subir para Pedra Clara",callbacks,"ascend")

func show_vale_map(snapshot: Dictionary, back: Callable, travel: Callable) -> void:
	var origin := screen_id
	var caption:="Estradas e arredores" if crafted_ui else "Caminhos de Lunavale"
	var occasion:Dictionary=snapshot.get("festival",{})
	if ValeMap.LABELS.has(occasion.get("region","")):
		caption="Hoje · %s em %s"%[occasion.name,ValeMap.LABELS[occasion.region]]
	_open_shell("Carta de Lunavale" if crafted_ui else "Mapa",caption,Vector2(900,486) if crafted_ui else Vector2(862,470),true,"atlas",true)
	screen_id = "vale_map"
	if back.is_valid():
		screen_back = func():
			back.call()
			if screen_id == origin and is_instance_valid(panel):
				var map_action: Button = panel.find_child("Action_map",true,false)
				if map_action != null:
					map_action.call_deferred("grab_focus")
	screen_footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	screen_footer.add_theme_font_size_override("font_size",_story_font(11))
	screen_footer.text = _footer_text()
	shade.modulate.a = 0.65
	if crafted_ui:
		var atlas:=preload("res://scripts/interface/cartografia/regional.gd").new()
		atlas.open(self,snapshot,travel,panel.find_child("CloseScreen",true,false),large_story_text)
	else:
		var atlas:=ValeMap.new()
		screen_content.add_child(atlas)
		atlas.configure(snapshot,travel,panel.find_child("CloseScreen",true,false),large_story_text)
	_refresh_toast_visibility()

func show_dungeon_chart(snapshot: Dictionary, back: Callable) -> void:
	var reason: String = snapshot.stairs.get("mine_descend", {}).get("reason", "")
	_open_shell(str(snapshot.title), "Planta do piso" if reason.is_empty() else ("Descida fechada · " + reason if crafted_ui else reason), Vector2(866, 454), true, "atlas")
	screen_id = "dungeon_chart"
	screen_back = back
	screen_footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	screen_footer.text = _footer_text()
	shade.modulate.a = 0.65
	if crafted_ui:
		var folio:=preload("res://scripts/interface/cartografia/folio.gd").new()
		screen_content.add_child(folio)
		folio.underground(snapshot,large_story_text,panel.find_child("CloseScreen",true,false))
		folio.focus_marker.call_deferred()
		_refresh_toast_visibility()
		return
	var row := Widgets.horizontal(screen_content, 12)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var chart := DungeonChart.new()
	chart.name = "DungeonChart"
	row.add_child(chart)
	chart.configure(snapshot)
	var legend := Widgets.card(row, Color("202c29"), 9)
	legend.get_parent().custom_minimum_size.x = 183
	legend.get_parent().size_flags_horizontal = Control.SIZE_FILL
	var scroll := Widgets.scroll(legend)
	scroll.focus_mode = Control.FOCUS_ALL
	var details := Widgets.vertical(scroll, 9)
	var status := Widgets.label("Piso %d" % snapshot.level, _story_font(23), GOLD, true)
	status.name = "MapPlaceStatus"
	details.add_child(status)
	if not str(snapshot.biome).is_empty():
		details.add_child(Widgets.label(str(snapshot.biome), _story_font(14), MUTED, true))
	details.add_child(Widgets.label("●  Você está aqui", _story_font(14), DungeonChart.PLAYER, true))
	if snapshot.get("pool_bank", Vector2i(-1,-1)).x >= 0:
		details.add_child(Widgets.label("≈  Margem do poço", _story_font(14), DungeonChart.POOL, true))
	if snapshot.stairs.has("mine_ascend"):
		details.add_child(Widgets.label("↑  Para Pedra Clara", _story_font(14), DungeonChart.UP, true))
	if snapshot.stairs.has("mine_descend"):
		var can_descend := reason.is_empty()
		var title := "↓  Próximo piso" if can_descend else "↓  Descida fechada"
		details.add_child(Widgets.label(title, _story_font(14), DungeonChart.DOWN if can_descend else DungeonChart.LOCKED, true))
	_refresh_toast_visibility()

func show_story_intro(proceed: Callable, device: int = -1, bindings: Dictionary = {}) -> void:
	_open_shell("Antes de abrir a porta", "Controles", Vector2(600, 508 if crafted_ui else 462), false, "folio.arrival" if crafted_ui else "controls",crafted_ui)
	screen_id = "opening_prologue"
	screen_back = proceed
	var controls := ControlGuide.new()
	controls.crafted_ui=crafted_ui
	screen_content.add_child(controls)
	controls.configure(_help_device() if device < 0 else device, bindings)
	_menu_action(screen_content, "Abrir a porta para o amanhã", {"start": proceed}, "start")

func show_controls_guide(back: Callable, device: int = -1, bindings: Dictionary = {}, commit: Callable = Callable()) -> void:
	_open_shell("Controles","",Vector2(556,476 if crafted_ui else 436),true,"controls")
	screen_id = "control_guide"
	screen_back = back
	controls_view = ControlGuide.new()
	controls_view.crafted_ui=crafted_ui
	screen_content.add_child(controls_view)
	controls_view.configure(_help_device() if device < 0 else device, bindings, commit, back)
	if not commit.is_valid():
		_menu_action(screen_content,"Voltar",{"back":back},"back")

func set_tool_key_labels(labels: Array[String]) -> void:
	for index in tool_key_labels.size():
		tool_key_labels[index].text = labels[index]

func _story_font(base_size: int) -> int:
	return roundi(base_size * 1.2) if large_story_text else base_size

func _help_device() -> int:
	if touch_hints: return 2
	return 1 if not Input.get_connected_joypads().is_empty() else 0

func show_story_journal(data: Dictionary, callbacks: Dictionary, back: Callable) -> void:
	if crafted_ui:
		preload("res://scripts/interface/escrita/folio.gd").present(self,data,callbacks,back)
		return
	_open_shell("Diário de um recomeço",str(data.chapter),Vector2(804,452),true,"journal")
	screen_id = "story_journal"
	screen_back = back
	shade.modulate.a = 0.56
	var columns := Widgets.horizontal(screen_content,16)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var paper := Widgets.card(columns,Color("3c303b"),15)
	paper.custom_minimum_size.x = 418
	var page := Widgets.vertical(Widgets.scroll(paper),12)
	page.add_child(Widgets.label(data.title,_story_font(25),Color("f5d9bc"),true))
	page.add_child(Widgets.label(data.description,_story_font(16),INK,true))
	var objective := Widgets.card(page,Color("52404b"),10)
	objective.add_child(Widgets.label(data.objective,_story_font(15),Color("f5d9bc"),true))
	if not str(data.hint).is_empty():
		page.add_child(Widgets.label(data.hint,_story_font(14),Color("dacece"),true))
	if not str(data.birthdays).is_empty():
		page.add_child(Widgets.label(data.birthdays,_story_font(14),GOLD,true))
	_journal_notice = Widgets.label("", _story_font(13), GOLD, true)
	_journal_notice.name = "JournalNotice"
	page.add_child(_journal_notice)
	_refresh_toast_visibility()
	if _callback_valid(callbacks,"complete"):
		_menu_action(page,"Concluir missão e ler a próxima página",callbacks,"complete")
	var index := Widgets.vertical(columns,8)
	for entry: Array in [["Meus pedidos","requests"],["Missões concluídas","history"],["Moradores e aniversários","people"],["Mapa e caminhos","map"]]:
		_menu_action(index,entry[0],callbacks,entry[1])
	if _callback_valid(callbacks,"mail"):
		_menu_action(index,"Meu correio",callbacks,"mail")
	_menu_action(index,"Voltar" if back.is_valid() else "Voltar ao mundo",{"back":cancel_modal},"back")

func show_settings_screen(data: Dictionary, callbacks: Dictionary) -> void:
	if crafted_ui:
		preload("res://scripts/interface/settings.gd").present(self,data,callbacks)
		return
	_open_shell("Opções","Som, exibição e entrada" if slice_theme else "Ajuste o som e a exibição da sua jornada.",Vector2(740,482),true,"controls")
	screen_id="settings"
	screen_back=callbacks.get("back",Callable(self,"close"))
	var columns := Widgets.horizontal(screen_content,24)
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var controls := Widgets.vertical(columns,8)
	controls.custom_minimum_size.x=330
	_setting_slider(controls,"Música","music",float(data.get("music",0.7)),callbacks)
	_setting_slider(controls,"Efeitos","sfx",float(data.get("sfx",0.8)),callbacks)
	_display_rows(controls,data,callbacks)
	_menu_action(controls,"Voltar",callbacks,"back")
	var help := Widgets.card(columns,Color("192e2b"),14)
	if _callback_valid(callbacks,"controls"):
		help.add_child(Widgets.label("Como jogar",20,INK))
		help.add_child(Widgets.label("Consulte os comandos de teclado, controle ou toque a qualquer momento.",14,MUTED,true))
		_menu_action(help,"Controles",callbacks,"controls")
		if _callback_valid(callbacks,"accessibility"):
			_menu_action(help,"Acessibilidade",callbacks,"accessibility")
		return
	help.add_child(Widgets.label("MOVIMENTO",11,GOLD))
	var movement_help := Widgets.label(_movement_help(),14,INK,true)
	movement_help.name="MovementHelp"
	help.add_child(movement_help)
	var movement_note := Widgets.label(_movement_note(),12,MUTED,true)
	movement_note.name="MovementNote"
	help.add_child(movement_note)

func _display_rows(controls:VBoxContainer,data:Dictionary,callbacks:Dictionary)->void:
	if _callback_valid(callbacks,"fullscreen"):
		var display_row := Widgets.vertical(controls,2 if crafted_ui else 4)
		var fullscreen := CheckButton.new()
		fullscreen.name = "Fullscreen"
		if OS.has_feature("web"):
			# Request fullscreen while the browser input gesture is still active.
			fullscreen.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		fullscreen.text = "Tela cheia"
		fullscreen.tooltip_text = "Usa a resolução do monitor"
		fullscreen.button_pressed = bool(data.get("fullscreen",false))
		display_row.add_child(fullscreen)
		if _callback_valid(callbacks,"window_size"):
			display_row.add_child(Widgets.label("Tamanho da janela",13,INK))
			var resolution := OptionButton.new()
			resolution.accessibility_name="Tamanho da janela"
			resolution.name = "WindowResolution"
			var sizes: Array[Vector2i] = data.window_sizes
			for size in sizes:
				resolution.add_item("Automático" if size == Vector2i.ZERO else "%d × %d" % [size.x,size.y])
			resolution.select(maxi(0,sizes.find(data.window_size)))
			resolution.disabled = fullscreen.button_pressed or sizes.size() < 2
			resolution.item_selected.connect(func(index: int): callbacks.window_size.call(sizes[index]))
			display_row.add_child(resolution)
			fullscreen.toggled.connect(func(enabled: bool): resolution.disabled = enabled or sizes.size() < 2)
		fullscreen.toggled.connect(callbacks.fullscreen)
	if _callback_valid(callbacks,"touch_controls"):
		var touch_row := Widgets.vertical(controls,2 if crafted_ui else 4)
		touch_row.add_child(Widgets.label("Controles de toque",13,INK))
		var touch := OptionButton.new()
		touch.accessibility_name="Controles de toque"
		touch.name="TouchControlsMode"
		for caption: String in ["Automático","Sempre visíveis","Ocultos"]: touch.add_item(caption)
		touch.select(maxi(0,["auto","on","off"].find(str(data.get("touch_controls","auto")))))
		touch.item_selected.connect(func(index: int): callbacks.touch_controls.call(["auto","on","off"][index]))
		touch_row.add_child(touch)

func show_accessibility_options(data: Dictionary, changed: Callable, back: Callable) -> void:
	_open_shell("Acessibilidade", "", Vector2(580,431 if crafted_ui else 482), true, "controls")
	screen_id = "accessibility"
	if crafted_ui:set_header_emblem(preload("res://scripts/interface/atelier.gd").emblem(&"loupe"))
	screen_back = back
	var settings_scroll := Widgets.scroll(screen_content)
	var settings := Widgets.vertical(settings_scroll, 12)
	for entry: Array in [
		["large_story_text", "Ampliar texto da história", "Aumenta o texto no prólogo, nos diálogos, no diário e no mapa do vale."],
		["reduced_effects", "Reduzir efeitos decorativos", "Remove rastros, chuva animada e partículas da mina. O aviso de dano fica estável."],
		["fishing_assistance", "Ampliar janela da pesca", "Dá mais tempo para recolher depois que a boia afunda."],
	]:
		var key: String = entry[0]
		var card := Widgets.card(settings, Color("203b35"), 8)
		if crafted_ui:
			card.get_parent().add_theme_stylebox_override("panel",preload("res://scripts/interface/atelier.gd").frame(&"paper",9))
		var toggle := CheckButton.new()
		toggle.name = "Accessibility_" + key
		toggle.text = entry[1]
		toggle.accessibility_description=entry[2]
		toggle.button_pressed = bool(data[key])
		toggle.custom_minimum_size.y = 38
		card.add_child(toggle)
		toggle.toggled.connect(func(enabled: bool): changed.call(key, enabled))
		Widgets.keep_focus_visible(settings_scroll, toggle)
		card.add_child(Widgets.label(entry[2], _story_font(14), Color("3c2f25") if crafted_ui else MUTED, true))
	_menu_action(screen_content, "Voltar", {"back":back}, "back")

func _setting_slider(parent: VBoxContainer, title: String, key: String, value: float, callbacks: Dictionary) -> void:
	var stack := Widgets.vertical(parent,6)
	var row := Widgets.horizontal(stack)
	var label := Widgets.label(title,17,INK)
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var amount_label := Widgets.label("%d%%"%roundi(value*100),14,GOLD)
	row.add_child(amount_label)
	var slider := HSlider.new()
	slider.name="Volume_"+key
	slider.custom_minimum_size=Vector2(80,30) if crafted_ui else Vector2(280,24)
	slider.accessibility_name=title
	slider.min_value=0
	slider.max_value=1
	slider.step=0.05
	slider.value=clampf(value,0,1)
	slider.editable=_callback_valid(callbacks,key)
	stack.add_child(slider)
	if slider.editable:
		slider.value_changed.connect(func(number: float):
			amount_label.text="%d%%"%roundi(number*100)
			callbacks[key].call(number))
	if not focus_queued:
		focus_queued=true
		slider.call_deferred("grab_focus")

func _callback_valid(callbacks: Dictionary, key: String) -> bool:
	return callbacks.has(key) and callbacks[key] is Callable and callbacks[key].is_valid()

func _menu_action(parent: Node, title: String, callbacks: Dictionary, key: String, disabled: bool = false, minimum: Vector2 = Vector2(0,40)) -> Button:
	var action: Callable=callbacks.get(key,Callable())
	var node := Widgets.action(title,action,minimum)
	node.name="Action_"+key
	node.disabled=disabled or not action.is_valid()
	node.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(node)
	if not node.disabled and not focus_queued:
		focus_queued=true
		node.call_deferred("grab_focus")
	return node

func toast(message: String, ground_pickup: bool = false) -> void:
	if toast_label.get_parent()!=root: toast_label.reparent(root)
	root.move_child(toast_label,-1)
	toast_label.text = message
	var previous_pickup := _pickup_notice_active
	_pickup_notice_active = ground_pickup
	if ground_pickup:
		_layout_pickup_notice()
	elif previous_pickup:
		_layout_hud()
	toast_timer = 4.5
	_refresh_toast_visibility()

func update_hud(world: ValeWorld, tool: int, hint: String, quest_override: String = "", tools_access: int = ALL_TOOL_SLOTS, shortcuts: Array = [], hotbar_position: int = -1) -> void:
	if field_instruments != null:
		_refresh_tool_icons(Game.equipment,tools_access,shortcuts)
		field_instruments.report(world,tool,hint,quest_override,tools_access,shortcuts,hotbar_position)
		return
	location_label.text = (world.abyss_caption() if world.endless else "Mina da Aurora • %d" % world.floor_index) if world.region=="mine" else ValeWorld.NAMES.get(world.region,"Lunavale")
	var location_size := 18 if world.is_abyss_expedition() else 20
	if _compact_hud:
		location_size = 15
	if location_label.get_theme_font_size("font_size") != location_size:
		location_label.add_theme_font_size_override("font_size", location_size)
	var weather_label := str(ValeWeather.LABELS.get(Game.weather_kind(), ""))
	if not weather_label.is_empty() and not world.interior_data.is_empty():
		weather_label += " lá fora"
	time_label.text = "%s • Dia %d • %s%s" % [Game.season_name(), Game.day, Game.time_text(),
		"" if weather_label.is_empty() else " • " + weather_label]
	status_label.text = ("%d ouros · Vida/Energia/Fome" if _compact_hud else "%d ouros   ·   Vida / Energia / Fome") % Game.money
	status_label.add_theme_font_size_override("font_size",11)
	bars[0].value = 100*Game.hp/Game.max_hp()
	bars[1].value = 100*Game.energy/Game.max_energy()
	bars[2].value = Game.hunger
	var q: Dictionary = Game.current_quest()
	var objective := quest_override
	if objective.is_empty():
		objective = "Concluída • abra o Diário para continuar" if Game.quest_ready() else str(q.get("objective",""))
	quest_label.text = "• "+str(q.title)+"\n"+objective
	hint_label.text = hint
	_refresh_tool_icons(Game.equipment,tools_access,shortcuts)
	tool_caption.text=["Enxada","Sementes","Regador","Picareta","Espada","Vara","Rede"][tool] if tool >= 0 and tool < 7 else ""
	if tool==1:
		tool_caption.text = Game.item_name(Game.selected_seed)+" ×%d"%Game.count(Game.selected_seed)
		if shortcuts.is_empty():
			tool_caption.text += " · "+("toque novamente para escolher" if touch_hints else "C escolher")
	var highlighted := tool if shortcuts.is_empty() else hotbar_position
	if tool < 0 and highlighted >= 0 and not shortcuts.is_empty() and not shortcuts[highlighted].is_empty():
		var stack: Dictionary = shortcuts[highlighted]
		tool_caption.text = "%s ×%d" % [Game.item_name(stack.id), stack.quantity]
	if _hud_selected_tool!=highlighted:
		_hud_selected_tool=highlighted
		for i in range(7):
			var button: Button=tools_row.get_child(i)
			button.add_theme_stylebox_override("normal",Widgets.box(Color("36543b") if i==highlighted else Color("142c28"),GOLD if i==highlighted else Color("526c59"),0))

func _process(delta: float) -> void:
	if not _combat_notice_focus or modal:
		toast_timer = maxf(0, toast_timer - delta)
	if _pickup_notice_active and not modal:
		_position_pickup_notice()
	elif field_instruments == null:
		toast_label.position.y = (root.size.y-10 if modal else _notice_bottom)-toast_label.size.y
	if toast_timer > 0.0:
		root.move_child(toast_label, -1)
	else:
		toast_label.text = ""
		if _pickup_notice_active:
			_pickup_notice_active = false
			_layout_hud()
	_refresh_toast_visibility()
