extends RefCounted
## Small common vocabulary for pages that open from a bag or the house.
const M:=preload("res://scripts/interface/mochila/materiais.gd")
const W:=preload("res://scripts/ui_components.gd")

static func open(ui:CanvasLayer,role:String,page:String,title:String,sub:String,emblem:String,back:Callable,hint:String,preferred:=Vector2(878,484))->HBoxContainer:
	ui._open_shell(title,sub,preferred,true,role)
	ui.screen_id=page
	ui.screen_back=back
	M.head(ui,emblem)
	ui.screen_footer.set_meta("page_hint",hint)
	ui.screen_footer.text=hint
	ui.screen_footer.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	ui.screen_footer.add_theme_font_override("font",M.Style.body_font())
	ui.screen_footer.add_theme_font_size_override("font_size",M.adjust_size(13,M.use_large(ui)))
	# Construct the page as one subtree before entering the live scene.
	var strip:=HBoxContainer.new()
	strip.add_theme_constant_override("separation",8)
	strip.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	strip.name="Spread"
	strip.size_flags_vertical=Control.SIZE_EXPAND_FILL
	ui._refresh_toast_visibility()
	return strip


static func attach(ui:CanvasLayer,page:HBoxContainer)->void:
	ui.screen_content.add_child(page)

static func button(parent:Control,label:String,method:Callable,large:bool=false,chest:Texture2D=null)->Button:
	var b:=M.action(label,method,40,chest)
	b.add_theme_font_size_override("font_size",M.adjust_size(15,large))
	parent.add_child(b)
	return b

static func closer(ui:CanvasLayer)->Button:
	return ui.panel.find_child("CloseScreen",true,false) as Button

static func neighbors(node:Control,neighbors_:Dictionary)->void:
	for side:Side in neighbors_:
		if neighbors_[side] and is_instance_valid(neighbors_[side]):
			node.set_focus_neighbor(side,node.get_path_to(neighbors_[side]))

static func focus(ctrl:Control)->void:
	if not is_instance_valid(ctrl) or not ctrl.is_inside_tree() or not ctrl.is_visible_in_tree():return
	if ctrl is BaseButton and ctrl.disabled:return
	ctrl.grab_focus()

static func list_button(parent:VBoxContainer,label:String,art:Texture2D,large:bool,token:String)->Button:
	var b:=M.action("",Callable(),44)
	b.name=token
	b.toggle_mode=true
	b.mouse_filter=Control.MOUSE_FILTER_PASS
	b.accessibility_name=label
	for key:String in ["normal","hover","pressed","hover_pressed"]:
		b.add_theme_stylebox_override(key,M.lining("bolso",4) if key=="normal" else M.lining("esmalte",4))
	parent.add_child(b)
	if art:
		b.icon=art
		b.expand_icon=true
		b.add_theme_constant_override("icon_max_width",34)
	b.add_theme_font_size_override("font_size",M.adjust_size(15,large))
	b.add_theme_constant_override("h_separation",6)
	b.add_theme_constant_override("line_spacing",0)
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.text=label
	return b

static func tag(parent:Node,label:String,large:bool,light:=false)->Label:
	return M.rendered_label(parent,label,M.adjust_size(16,large),M.CREAM if light else M.RUBRIC,true)

static func frame(ui:CanvasLayer,label:String)->void:
	var hint:Label=ui.screen_footer
	hint.set_meta("page_hint",label)
	if ui.toast_timer<=0:hint.text=label

static func back_button(ui:CanvasLayer)->Button:
	var b:=button(ui.header_actions,"Voltar à mochila",ui.screen_back,M.use_large(ui),M.insignia("mochila",24))
	b.name="ReturnToBag"
	b.accessibility_name="Voltar à mochila"
	b.tooltip_text="Voltar à mochila"
	if M.width(ui)<520:b.text=""
	return b

static func inspect_press(event:InputEvent)->bool:
	if not event.is_pressed() or event.is_echo():return false
	if event.is_action(&"ui_accept") or event.is_action(&"ui_focus_next") or event.is_action(&"ui_focus_prev"):return false
	return event.is_action(&"ui_page_down") or event.is_action(&"next_tool") or (event is InputEventKey and event.is_action(&"interact"))
