extends RefCounted
## The instruments share the same settings callbacks from pause and title.
const Art=preload("res://scripts/interface/atelier.gd")
const Print=preload("res://scripts/interface/postcard.gd")
const W=preload("res://scripts/ui_components.gd")

static func present(ui:CanvasLayer,data:Dictionary,callbacks:Dictionary)->void:
	var previous:String=ui.screen_id
	ui._open_shell("Opções","",Vector2(650,368),true,"settings")
	ui.set_header_emblem(Art.emblem(&"options"))
	ui.screen_id="settings"
	ui.screen_back=callbacks.get("back",Callable(ui,"close"))
	var scroll:=W.scroll(ui.screen_content)
	var columns:=W.horizontal(scroll,12)
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var sound:=_instrument(columns)
	var a:=Print.banner(sound,&"sound","Som",60)
	ui._setting_slider(sound,"Música","music",float(data.get("music",0.7)),callbacks)
	ui._setting_slider(sound,"Efeitos","sfx",float(data.get("sfx",0.8)),callbacks)
	var screen:=_instrument(columns)
	var b:=Print.banner(screen,&"display","Exibição",60)
	ui._display_rows(screen,data,callbacks)
	if screen.get_child_count()==1:
		screen.add_child(W.label("A imagem acompanha o tamanho da tela.",15,Art.INK,true))
	var buttons:=W.horizontal(ui.screen_content,6)
	for row:Array in [["Controles","controls"],["Acessibilidade","accessibility"],["Voltar","back"]]:
		if not ui._callback_valid(callbacks,row[1]):continue
		var action:Button=ui._menu_action(buttons,row[0],callbacks,row[1])
		if row[1]=="back":action.size_flags_stretch_ratio=0.65
		elif row[1]=="controls":action.icon=Art.emblem(&"gamepad",true)
		else:action.icon=Art.emblem(&"loupe",true)
	var fit:=_fit.bind(ui.panel,a,b)
	ui.panel.resized.connect(fit)
	fit.call()
	if ui.touch_hints:
		for control:Control in columns.find_children("*","BaseButton",true,false):
			control.custom_minimum_size.y=40
		for control:Control in columns.find_children("*","HSlider",true,false):
			control.custom_minimum_size.y=40
	var target:String={"accessibility":"Action_accessibility","control_guide":"Action_controls"}.get(previous,"Volume_music")
	var focus:=ui.panel.find_child(target,true,false) as Control
	if focus and (not focus is HSlider or (focus as HSlider).editable):focus.call_deferred("grab_focus")

static func _instrument(columns:Control)->VBoxContainer:
	var case_:=PanelContainer.new()
	case_.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	case_.add_theme_stylebox_override("panel",Art.frame(&"walnut",8))
	columns.add_child(case_)
	return W.vertical(case_,4)

static func _fit(panel:Control,left:Control,right:Control)->void:
	for banner:Control in [left,right]:
		banner.custom_minimum_size.y=60 if panel.size.y>358 else 36
