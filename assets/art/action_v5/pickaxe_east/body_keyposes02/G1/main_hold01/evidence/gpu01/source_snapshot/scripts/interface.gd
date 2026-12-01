class_name ValeInterface
extends CanvasLayer
signal modal_changed(active: bool)
const Widgets := preload("res://scripts/ui_components.gd")
const InventoryView := preload("res://scripts/inventory_view.gd")
const INK := Color("eae2c8")
const GOLD := Color("dfba74")
const MUTED := Color("a4bab0")
var root: Control
var hud: Control
var shade: ColorRect
var panel: PanelContainer
var body: VBoxContainer
var toast_label: Label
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
var screen_content: VBoxContainer
var screen_footer: Label
var inventory_view: ValeInventoryView
var inventory_state: Dictionary = {}
var item_catalog: Variant
var tool_icons: Array[TextureRect] = []
var tool_caption: Label
var _hud_icon_tier: int = -1
var _hud_seed: String = ""
var _hud_selected_tool: int = -1
var _panel_preferred := Vector2(608,464)
var _safe_insets := Vector4.ZERO
var _location_panel: PanelContainer
var _stats_panel: PanelContainer
var touch_hints := false
var fishing_focus := false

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
	_layout_hud.call_deferred()

func set_safe_insets(insets: Vector4) -> void:
	# Insets are already converted from display pixels to viewport coordinates.
	# Keep UI in one safe rectangle; scene/camera coordinates remain unchanged.
	_safe_insets=Vector4(maxf(0,insets.x),maxf(0,insets.y),maxf(0,insets.z),maxf(0,insets.w))
	if not is_instance_valid(root): return
	root.offset_left=_safe_insets.x
	root.offset_top=_safe_insets.y
	root.offset_right=-_safe_insets.z
	root.offset_bottom=-_safe_insets.w
	_layout_hud()
	_layout_panel()

func safe_ui_rect() -> Rect2:
	return Rect2(root.position,root.size) if is_instance_valid(root) else Rect2()

func _layout_hud() -> void:
	if not is_instance_valid(tools_row) or not is_instance_valid(toast_label): return
	var area: Vector2=root.size
	_location_panel.position=Vector2(18,16)
	_stats_panel.position=Vector2(area.x-240,16)
	if is_instance_valid(pause_button): pause_button.position=Vector2(area.x/2-37,18)
	tools_row.position=Vector2((area.x-450)/2,area.y-72)
	tool_caption.position=Vector2((area.x-450)/2,area.y-19)
	hint_label.size=Vector2(410,48) if fishing_focus else Vector2(680,24)
	hint_label.position=Vector2((area.x-410)/2,92) if fishing_focus else Vector2((area.x-680)/2,area.y-107)
	toast_label.position=Vector2((area.x-540)/2,area.y-152)

func set_fishing_focus(active: bool) -> void:
	if fishing_focus==active: return
	fishing_focus=active
	quest_label.visible=not active
	toast_label.visible=not active and toast_timer>0
	_layout_hud()

func set_touch_hints(active: bool) -> void:
	if touch_hints==active: return
	touch_hints=active
	if is_instance_valid(pause_button): pause_button.visible=not active
	if is_instance_valid(screen_footer):
		screen_footer.text=_footer_text()+("    ·    Versão %s"%str(ProjectSettings.get_setting("application/config/version")) if screen_id=="title" else "")
	if screen_id=="settings" and is_instance_valid(panel):
		var movement_help: Label=panel.find_child("MovementHelp",true,false)
		var movement_note: Label=panel.find_child("MovementNote",true,false)
		if movement_help: movement_help.text=_movement_help()
		if movement_note: movement_note.text=_movement_note()

func _footer_text() -> String:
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

func open(title: String, subtitle: String = "", on_cancel: Callable = Callable()) -> void:
	_open_shell(title,subtitle,Vector2(640,480))
	screen_id="generic"
	screen_back=on_cancel
	var scroll := Widgets.scroll(screen_content)
	body=Widgets.vertical(scroll,10)
	screen_footer.text="↑ ↓  Navegar    Enter / A  Confirmar    Esc / B  Voltar"

func add_text(value: String, font_size: int = 16, color: Color = INK) -> Label:
	var l := text_label(value,font_size,color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(l)
	return l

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
		_focus_dialog_start.call_deferred(b)
	return b

func _focus_dialog_start(first_button: Button) -> void:
	# A long conversation/help page opens at its first line, even when the first
	# response sits below the fold. Focusing that response would skip the text.
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(first_button) or screen_id not in ["generic","social_scene","social_scene_response","social_reaction"]: return
	var scroll: ScrollContainer=body.get_parent()
	if scroll.get_global_rect().encloses(first_button.get_global_rect()): first_button.grab_focus()
	else:
		scroll.focus_neighbor_bottom=scroll.get_path_to(first_button)
		var close_button: Control=panel.find_child("CloseScreen",true,false)
		if close_button!=null: scroll.focus_neighbor_top=scroll.get_path_to(close_button)
		scroll.grab_focus()
		scroll.scroll_vertical=0
		screen_footer.text="Deslize para rolar    ·    Toque para escolher    ·    × para voltar" if touch_hints else "↑ ↓  Rolar    Tab  Próxima ação    Enter / A  Confirmar    Esc / B  Voltar"

func close() -> void:
	if is_instance_valid(inventory_view): inventory_state=inventory_view.saved_state()
	inventory_view=null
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
	modal = false
	screen_id=""
	screen_back=Callable()
	if shade: shade.hide()
	if was_modal: modal_changed.emit(false)
	if is_instance_valid(closing_panel):
		closing_panel.hide()
		if is_instance_valid(closing_panel): closing_panel.queue_free()

## Controller calls this for Esc or the controller's cancel button. In particular,
## settings returns to its origin and inventory can return to the paused screen.
func cancel_modal() -> bool:
	if not modal: return false
	if screen_back.is_valid(): screen_back.call()
	elif screen_id!="title": close()
	return true

func _open_shell(title: String, subtitle: String, preferred: Vector2, can_close: bool = true) -> void:
	close()
	focus_queued=false
	modal=true
	modal_changed.emit(true)
	shade.show()
	_panel_preferred=preferred
	panel=make_panel(Rect2(Vector2.ZERO,preferred))
	root.add_child(panel)
	# A fixed modal frame prevents an initially narrow wrapped label from feeding
	# its transient minimum height back into the outer PanelContainer.
	var frame := Control.new()
	frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.add_child(frame)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,18)
	frame.add_child(margin)
	var stack := Widgets.vertical(margin,10)
	stack.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var heading_row := Widgets.horizontal(stack)
	var titles := Widgets.vertical(heading_row,0)
	titles.add_child(Widgets.label(title,26,GOLD,true))
	if not subtitle.is_empty(): titles.add_child(Widgets.label(subtitle,12,MUTED,true))
	if can_close:
		var back := Widgets.action("×",cancel_modal,Vector2(32,32))
		back.name="CloseScreen"
		back.tooltip_text="Voltar · Esc / B"
		back.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
		heading_row.add_child(back)
	stack.add_child(HSeparator.new())
	screen_content=Widgets.vertical(stack,10)
	screen_content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body=screen_content
	screen_footer=Widgets.label(_footer_text(),11,MUTED)
	screen_footer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(screen_footer)
	_layout_panel()

func _layout_panel() -> void:
	if not is_instance_valid(panel): return
	var viewport: Vector2=root.size
	panel.size=Vector2(minf(_panel_preferred.x,viewport.x-24),minf(_panel_preferred.y,viewport.y-24))
	panel.position=((viewport-panel.size)*0.5).floor()

func set_item_catalog(catalog: Variant) -> void:
	item_catalog=catalog
	_hud_icon_tier=-1
	_refresh_tool_icons(0)

func item_metadata(id: String, tier: int = 0) -> Dictionary:
	if item_catalog!=null: return item_catalog.metadata(id,tier).duplicate()
	return {"id":id,"name":id.capitalize(),"description":"","category":"material","category_name":"Materiais","price":0,"sellable":false,"consumable":false,"tool_slot":-1,"icon":null}

func _refresh_tool_icons(tier: int) -> void:
	if item_catalog==null or (_hud_icon_tier==tier and _hud_seed==Game.selected_seed): return
	_hud_icon_tier=tier
	_hud_seed=Game.selected_seed
	for i: int in range(tool_icons.size()): tool_icons[i].texture=item_catalog.texture(Game.selected_seed if i==1 else InventoryView.TOOL_IDS[i],tier)

func show_inventory(data: Dictionary, callbacks: Dictionary) -> void:
	_open_shell("Mochila",("CAIXA DE VENDA  ·  " if bool(data.get("selling",false)) else "")+"%d ouros  ·  Itens e ferramentas para a jornada"%int(data.get("money",0)),Vector2(920,500))
	screen_id="inventory"
	screen_back=callbacks.get("close",Callable(self,"close"))
	inventory_view=InventoryView.new()
	screen_content.add_child(inventory_view)
	inventory_view.configure(self,data,callbacks,inventory_state)
	inventory_view.tabs.get_child(0).call_deferred("grab_focus")
	screen_footer.text="Toque para selecionar    ·    Deslize para rolar    ·    × para voltar" if touch_hints else "Setas  Navegar    Enter / A  Selecionar    Tab  Alternar foco    Esc / B  Voltar"

func show_title_screen(data: Dictionary, callbacks: Dictionary) -> void:
	_open_shell("LUNAVALE","RAÍZES DO AMANHÃ",Vector2(780,456),false)
	screen_id="title"
	var columns := Widgets.horizontal(screen_content,30)
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var story := Widgets.vertical(columns,16)
	story.custom_minimum_size.x=365
	story.add_child(Widgets.label("Toda volta é\num começo.",30,GOLD,true))
	story.add_child(Widgets.label("Cultive a terra, reencontre os caminhos e descubra as memórias que a vila guardou.",17,INK,true))
	var save_card := Widgets.card(story,Color("1d342d"),12)
	save_card.add_child(Widgets.label("SUA HISTÓRIA",11,GOLD))
	save_card.add_child(Widgets.label(str(data.get("save_summary","Nenhuma história salva.")),13,MUTED,true))
	var actions := Widgets.vertical(columns,8)
	actions.custom_minimum_size.x=265
	_menu_action(actions,"Continuar",callbacks,"continue",not bool(data.get("has_save",false)))
	_menu_action(actions,"Nova história",callbacks,"new_game")
	_menu_action(actions,"Opções",callbacks,"settings")
	_menu_action(actions,"Como jogar",callbacks,"help")
	_menu_action(actions,"Sair",callbacks,"quit")
	screen_footer.text=("Toque para escolher" if touch_hints else "↑ ↓  Navegar    Enter / A  Escolher")+"    ·    Versão %s"%str(ProjectSettings.get_setting("application/config/version","0.6"))

func show_pause_screen(data: Dictionary, callbacks: Dictionary) -> void:
	_open_shell("Uma pausa",str(data.get("location","Lunavale"))+"  ·  "+str(data.get("day_label","")),Vector2(810,472))
	screen_id="pause"
	screen_back=callbacks.get("resume",Callable(self,"close"))
	var columns := Widgets.horizontal(screen_content,20)
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var context := Widgets.vertical(columns,12)
	context.custom_minimum_size.x=330
	var quest := Widgets.card(context,Color("1c352e"),14)
	quest.add_child(Widgets.label("NO SEU DIÁRIO",11,GOLD))
	quest.add_child(Widgets.label(str(data.get("quest_title","Sua jornada continua")),21,INK,true))
	quest.add_child(Widgets.label(str(data.get("quest_objective","Explore a vila e converse com seus moradores.")),14,MUTED,true))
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
		_menu_action(actions,entry[0],callbacks,entry[1],false,Vector2(194,48))

func show_settings_screen(data: Dictionary, callbacks: Dictionary) -> void:
	_open_shell("Opções","Ajuste o som e a exibição da sua jornada.",Vector2(740,462))
	screen_id="settings"
	screen_back=callbacks.get("back",Callable(self,"close"))
	var columns := Widgets.horizontal(screen_content,24)
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var controls := Widgets.vertical(columns,16)
	controls.custom_minimum_size.x=330
	_setting_slider(controls,"Música","music",float(data.get("music",0.7)),callbacks)
	_setting_slider(controls,"Efeitos","sfx",float(data.get("sfx",0.8)),callbacks)
	var fullscreen := CheckButton.new()
	fullscreen.name="Fullscreen"
	fullscreen.text="Tela cheia"
	fullscreen.button_pressed=bool(data.get("fullscreen",false))
	fullscreen.disabled=not _callback_valid(callbacks,"fullscreen")
	if not fullscreen.disabled: fullscreen.toggled.connect(callbacks.fullscreen)
	controls.add_child(fullscreen)
	if _callback_valid(callbacks,"touch_controls"):
		var touch_row := Widgets.vertical(controls,4)
		touch_row.add_child(Widgets.label("Controles de toque",13,INK))
		var touch := OptionButton.new()
		touch.name="TouchControlsMode"
		for caption: String in ["Automático","Sempre visíveis","Ocultos"]: touch.add_item(caption)
		touch.select(maxi(0,["auto","on","off"].find(str(data.get("touch_controls","auto")))))
		touch.item_selected.connect(func(index: int): callbacks.touch_controls.call(["auto","on","off"][index]))
		touch_row.add_child(touch)
	_menu_action(controls,"Voltar",callbacks,"back")
	var help := Widgets.card(columns,Color("192e2b"),14)
	help.add_child(Widgets.label("MOVIMENTO",11,GOLD))
	var movement_help := Widgets.label(_movement_help(),14,INK,true)
	movement_help.name="MovementHelp"
	help.add_child(movement_help)
	var movement_note := Widgets.label(_movement_note(),12,MUTED,true)
	movement_note.name="MovementNote"
	help.add_child(movement_note)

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
	slider.custom_minimum_size=Vector2(280,24)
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

func toast(message: String) -> void:
	if toast_label.get_parent()!=root: toast_label.reparent(root)
	root.move_child(toast_label,-1)
	toast_label.text = message
	toast_timer = 4.5
	toast_label.visible=not fishing_focus

func update_hud(world: ValeWorld, tool: int, hint: String) -> void:
	location_label.text = ("Abismo • %d" % world.floor_index if world.endless else "Mina da Aurora • %d" % world.floor_index) if world.region=="mine" else ValeWorld.NAMES.get(world.region,"Lunavale")
	time_label.text = "%s • Dia %d • %s%s" % [Game.season_name(),Game.day,Game.time_text(),(" • chuva lá fora" if not world.interior_data.is_empty() else " • chuva") if Game.is_raining() else ""]
	status_label.text = "%d ouros   ·   Vida / Energia / Fome" % Game.money
	status_label.add_theme_font_size_override("font_size",11)
	bars[0].value = 100*Game.hp/Game.max_hp()
	bars[1].value = 100*Game.energy/Game.max_energy()
	bars[2].value = Game.hunger
	var q: Dictionary = Game.current_quest()
	quest_label.text = "• "+str(q.title)+"\n"+(("Concluída • abra o Diário para continuar" if touch_hints else "Concluída • abra J para continuar") if Game.quest_ready() else str(q.get("objective","")))
	hint_label.text = hint
	_refresh_tool_icons(Game.equipment)
	tool_caption.text=["Enxada","Sementes","Regador","Picareta","Espada","Vara","Rede"][clampi(tool,0,6)]
	if tool==1: tool_caption.text=Game.item_name(Game.selected_seed)+" ×%d · %s"%[Game.count(Game.selected_seed),"toque novamente para escolher" if touch_hints else "C escolher"]
	if _hud_selected_tool!=tool:
		_hud_selected_tool=tool
		for i in range(7):
			var button: Button=tools_row.get_child(i)
			button.add_theme_stylebox_override("normal",Widgets.box(Color("36543b") if i==tool else Color("142c28"),GOLD if i==tool else Color("526c59"),0))

func _process(delta: float) -> void:
	toast_timer = maxf(0,toast_timer-delta)
	toast_label.position.y = root.size.y-toast_label.size.y-10 if modal else root.size.y-152
	if toast_timer>0: root.move_child(toast_label,-1)
	if toast_timer <= 0:
		toast_label.text = ""
		toast_label.hide()
