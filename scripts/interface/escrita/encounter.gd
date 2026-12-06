extends "res://scripts/village_conversation.gd"
## Each speech is on its own leaf; responses stay reachable while very long
## passages scroll. Preserve the initial reading focus and traversal order.
const I=preload("res://scripts/interface/escrita/ink.gd")
const A=I.A
const Photo=preload("res://scripts/interface/escrita/photograph.gd")
var _photo:PanelContainer
var _paragraph:PanelContainer
var _main:Button
var _exit:Button
var _header:Label
var _view:ScrollContainer
var _line_size:int
var _action_size:int

func configure(speaker:String,speaker_id:String,source:Texture2D,frames:Array[Dictionary],line:String,choices:Array[Dictionary],line_size:int,action_size:int,on_close:Callable)->void:
	add_theme_constant_override("separation",11)
	_line_size=line_size
	_action_size=action_size
	_photo=Photo.frame(self,speaker_id,source,frames,"VillagePortrait",112)
	content=Widgets.vertical(self,5)
	content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var header:=Widgets.horizontal(content,6)
	_header=A.title(Widgets.label(speaker,23,A.INK,true))
	_header.name="Speaker"
	_header.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	header.add_child(_header)
	var close:=Widgets.action("×",on_close,Vector2(35,33))
	close.name="CloseScreen"
	close.tooltip_text="Voltar"
	close.accessibility_name="Voltar"
	close.add_theme_font_size_override("font_size",19)
	header.add_child(close)
	_view=Widgets.scroll(content)
	_view.name="ConversationReading"
	_view.accessibility_name="Ler a fala de "+speaker
	var blocks:=Widgets.vertical(_view,6)
	_paragraph=I.surface(blocks,&"paper",9)
	var letter:=Widgets.vertical(_paragraph,2)
	_reading=I.body(letter,line,line_size)
	_reading.name="NarrativeText"
	_reading.add_theme_constant_override("line_spacing",1)
	var path:Array[Control]=[close,_view]
	if choices.size()>2:
		var flow:=HFlowContainer.new()
		flow.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		flow.add_theme_constant_override("h_separation",SUBJECT_GAP)
		flow.add_theme_constant_override("v_separation",5)
		blocks.add_child(flow)
		for i:int in range(1,choices.size()-1):
			var topic:=_response(choices[i],action_size,34)
			var width:=A.button_font().get_string_size(topic.text,HORIZONTAL_ALIGNMENT_LEFT,-1,action_size).x
			topic.custom_minimum_size.x=clampf(ceilf(width)+18,74,238)
			_subject_widths.append(topic.custom_minimum_size.x)
			flow.add_child(topic)
			Widgets.keep_focus_visible(_view,topic)
			path.append(topic)
	if not choices.is_empty():
		var actions:=Widgets.horizontal(content,6)
		actions.name="ConversationActions"
		_main=_response(choices[0],action_size+1,40)
		_main.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		A.action_key(_main,&"keyAmber")
		actions.add_child(_main)
		path.append(_main)
		if choices.size()>1:
			_exit=_response(choices.back(),action_size,40)
			_exit.custom_minimum_size.x=104
			actions.add_child(_exit)
			path.append(_exit)
			_main.focus_neighbor_right=_main.get_path_to(_exit)
			_exit.focus_neighbor_left=_exit.get_path_to(_main)
	footer=Widgets.label("",11,A.MUTED,true)
	content.add_child(footer)
	_link_focus(path)
	_initial_focus(_view,_reading,_main if _main else close)

static func _response(choice:Dictionary,size_:int,height:int)->Button:
	var b:=Widgets.action(str(choice.label),choice.callback,Vector2(0,height))
	b.add_theme_font_size_override("font_size",size_)
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	return b

func extra_height(panel_width:float,preferred_height:float)->float:
	var side:=112 if panel_width>=694 else 92 if panel_width>=528 else 60
	var background:TextureRect=_photo.get_node("Background")
	if background.custom_minimum_size.x!=side:
		background.custom_minimum_size=Vector2.ONE*side
	footer.visible=panel_width>=618
	# Budget for frame, photograph, heading, paper, footer and mandatory
	# actions first. Extra subjects then ask for up to two lines of chips.
	var span:=panel_width-2*FRAME_MARGIN-side-16-11
	var wanted:=2*FRAME_MARGIN+33+5*2+18
	if _main:
		var exit_width:=0
		if _exit:
			var label_width:=A.button_font().get_string_size(_exit.text,HORIZONTAL_ALIGNMENT_LEFT,-1,_action_size).x
			exit_width=roundi(clampf(label_width+20,76,span*0.4))
			_exit.custom_minimum_size.x=exit_width
		var height:=maxi(40,_height(A.button_font(),_main.text,_action_size+1,span-exit_width-14,3)+8)
		if _exit:height=maxi(height,_height(A.button_font(),_exit.text,_action_size,exit_width-8,3)+8)
		wanted+=height
	if footer.visible:wanted+=22
	wanted+=_height(A.body_font(),_reading.text,_line_size,span-27,4)+4
	var lines:=0
	var used:=0.0
	for width:float in _subject_widths:
		if lines==0 or used+SUBJECT_GAP+width>span:
			lines+=1
			used=0
		used+=width+SUBJECT_GAP
	wanted+=mini(lines,2)*40
	return clampf(float(wanted),side+2*FRAME_MARGIN+18,348)-preferred_height

static func _height(font:Font,text:String,sz:int,width_:float,lines:int)->int:
	var flags:=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE
	return ceili(font.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,maxf(width_,1),sz,lines,flags).y)
