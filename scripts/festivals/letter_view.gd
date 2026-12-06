extends Control
## A page of the private letter, hosted by the campaign modal. All actions are
## supplied by the controller. Artwork never receives a save or a player identity.
const CatalogDates := preload("res://scripts/festivals/catalog.gd")
const Film := preload("res://scripts/festivals/letter_picture.gd")
const PAPER := Color("f5e4c5")
const INK := Color("412b30")
const RUBRIC := Color("88423c")
const WINE := Color("5b353b")
const RIBBON := Color("532e35")
const GOLD := Color("f0c88a")
const FOCUS := Color("315f75")
var _used := false
var _title:Label
var _date:Label
var _top:HBoxContainer
var _frame:VBoxContainer
var _buttons:HBoxContainer
var _text:Label
var _by:Label
var _art:Control
var _body:VBoxContainer
var _viewport_scroll:ScrollContainer
var _actions:Array[Button]=[]
var _large:=false
var _content:MarginContainer
var _tray_pad:MarginContainer
var _heading:String
var _speaker:String
var _edition:String
var _date_long:String

func present(host:Node,spec:Dictionary,actions:Array[Dictionary],back:Callable,reduced:bool=false)->void:
	_large=bool(host.large_story_text)
	_heading=str(spec.title)
	_speaker=str(spec.speaker)
	host._begin_panel(Vector2(680,412 if not _large else 448))
	host.screen_id=str(spec.get("screen","festival_letter"))
	host.screen_back=back
	host.shade.modulate.a=.70
	host.panel.add_theme_stylebox_override("panel",box(PAPER,INK,2,0))
	host.panel.add_child(self)
	name="FestivalLetterPage"
	clip_contents=true
	mouse_filter=Control.MOUSE_FILTER_PASS
	_frame=VBoxContainer.new()
	_frame.add_theme_constant_override("separation",0)
	add_child(_frame)
	_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var header:=PanelContainer.new()
	header.add_theme_stylebox_override("panel",box(RIBBON,RIBBON,0,0))
	_frame.add_child(header)
	var inset:=margin(header,14,1)
	_top=HBoxContainer.new()
	inset.add_child(_top)
	_title=make_label(str(spec.title),20,PAPER)
	_title.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_top.add_child(_title)
	var year:=CatalogDates.year(int(spec.day))
	var period:="CARTA DE PRIMAVERA 4" if str(spec.screen)=="festival_letter_echo" else "PRIMAVERA 4"
	_date=make_label("%s   ·   ANO %d"%[period,year],11,GOLD)
	_date_long=_date.text
	_edition="ANO %d"%year
	_top.add_child(_date)
	var cancel:=Button.new()
	cancel.name="CloseScreen"
	cancel.custom_minimum_size=Vector2(40,37)
	cancel.flat=true
	cancel.text="×"
	cancel.tooltip_text="Voltar"
	cancel.add_theme_color_override("font_color",PAPER)
	cancel.add_theme_font_size_override("font_size",20)
	cancel.pressed.connect(_take.bind(back))
	_top.add_child(cancel)
	_viewport_scroll=ScrollContainer.new()
	_viewport_scroll.name="LetterPageScroll"
	_viewport_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_viewport_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	_viewport_scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
	_frame.add_child(_viewport_scroll)
	var middle:=VBoxContainer.new()
	middle.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	middle.size_flags_vertical=Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation",0)
	_viewport_scroll.add_child(middle)
	var frame:=Film.new()
	_art=frame
	frame.configure(str(spec.art),str(spec.get("inscription","")),reduced,_large)
	frame.name="LetterPicture"
	frame.size_flags_vertical=Control.SIZE_EXPAND_FILL
	frame.custom_minimum_size=Vector2(0,82)
	middle.add_child(frame)
	_content=margin(middle,22,10)
	_body=VBoxContainer.new()
	_content.add_child(_body)
	_body.add_theme_constant_override("separation",2)
	_by=make_label(str(spec.speaker).to_upper(),12,RUBRIC)
	_by.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_body.add_child(_by)
	_text=make_label(str(spec.line),19,INK)
	_text.name="LetterText"
	_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_constant_override("line_spacing",0)
	_body.add_child(_text)
	if not str(spec.get("error","")).is_empty():
		var warning:=make_label(str(spec.error),15,Color("78232a"))
		warning.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		warning.name="LetterSaveError"
		_body.add_child(warning)
	var tray:=PanelContainer.new()
	tray.add_theme_stylebox_override("panel",box(Color("e8cfad"),Color("d0ab83"),1,0))
	_frame.add_child(tray)
	var pad:=margin(tray,14,8)
	_tray_pad=pad
	_buttons=HBoxContainer.new()
	_buttons.add_theme_constant_override("separation",8)
	pad.add_child(_buttons)
	for a in actions:
		var b:=choice(str(a.label),bool(a.get("primary",actions.size()==1)))
		b.pressed.connect(_take.bind(a.action))
		_buttons.add_child(b)
		_actions.append(b)
	for i in _actions.size():
		var b:=_actions[i]
		if i>0: b.focus_neighbor_left=b.get_path_to(_actions[i-1])
		if i+1<_actions.size(): b.focus_neighbor_right=b.get_path_to(_actions[i+1])
		b.focus_neighbor_top=b.get_path_to(cancel)
	if not _actions.is_empty():
		cancel.focus_neighbor_bottom=cancel.get_path_to(_actions[0])
		_first_focus.call_deferred()
	host.screen_content=middle
	host.body=middle
	host._layout_panel()
	resized.connect(_adapt)
	_adapt()

func _adapt()->void:
	var compact:=size.y<320.0
	if _title:
		_title.text=_speaker if compact else _heading
	if _date:
		_date.visible=size.x>420.0
		_date.text=_edition if compact else _date_long
	if _by:
		_by.visible=not compact
	if _tray_pad:
		_tray_pad.add_theme_constant_override("margin_left",5 if compact else 14)
		_tray_pad.add_theme_constant_override("margin_right",5 if compact else 14)
		_tray_pad.add_theme_constant_override("margin_top",3 if compact else 8)
		_tray_pad.add_theme_constant_override("margin_bottom",3 if compact else 8)
	if _content:
		var pad:=12 if size.x<550.0 else 22
		_content.add_theme_constant_override("margin_left",pad)
		_content.add_theme_constant_override("margin_right",pad)
		_content.add_theme_constant_override("margin_top",3 if compact else 10)
		_content.add_theme_constant_override("margin_bottom",3 if compact else 10)
	if _art:
		_art.custom_minimum_size.y=48.0 if compact else 82.0

func _first_focus()->void:
	if is_inside_tree() and not _actions.is_empty() and _actions[0].is_visible_in_tree():
		_actions[0].grab_focus()

func _take(action:Callable)->void:
	if _used or not is_inside_tree() or not is_visible_in_tree() or not action.is_valid():
		return
	_used=true
	action.call()

func choice(label:String,primary:bool)->Button:
	var b:=Button.new()
	var normal:=WINE if primary else Color("fbf0d9")
	var text:=PAPER if primary else INK
	b.text=label
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size=Vector2(0,42)
	b.add_theme_font_size_override("font_size",19 if _large else 16)
	b.add_theme_stylebox_override("normal",box(normal,Color("855455") if primary else Color("a5826a"),1,5))
	b.add_theme_stylebox_override("hover",box(Color("70414a") if primary else Color("ffffef"),RUBRIC,2,5))
	b.add_theme_stylebox_override("pressed",box(Color("482d3a") if primary else Color("e6be99"),WINE,2,5))
	for key in ["font_color","font_focus_color","font_hover_color","font_pressed_color","font_hover_pressed_color"]:
		b.add_theme_color_override(key,text)
	var outline:=box(FOCUS,Color("8fd2e3") if primary else FOCUS,3,0)
	outline.draw_center=false
	b.add_theme_stylebox_override("focus",outline)
	return b

func make_label(value:String,px:int,color:Color)->Label:
	var label:=Label.new()
	label.text=value
	label.add_theme_color_override("font_color",color)
	label.add_theme_font_size_override("font_size",roundi(px*1.20) if _large else px)
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return label

static func box(color:Color,edge:Color,width:int,padding:int)->StyleBoxFlat:
	var b:=StyleBoxFlat.new()
	b.bg_color=color
	b.border_color=edge
	b.set_border_width_all(width)
	b.set_corner_radius_all(2)
	for side in [SIDE_TOP,SIDE_BOTTOM,SIDE_LEFT,SIDE_RIGHT]:
		b.set_content_margin(side,maxi(padding,width))
	return b

static func margin(parent:Control,h:int,v:int)->MarginContainer:
	var pad:=MarginContainer.new()
	pad.add_theme_constant_override("margin_left",h)
	pad.add_theme_constant_override("margin_right",h)
	pad.add_theme_constant_override("margin_top",v)
	pad.add_theme_constant_override("margin_bottom",v)
	parent.add_child(pad)
	return pad
