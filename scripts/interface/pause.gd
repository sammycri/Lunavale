extends Control
## A postcard of the current place, one note from the diary, and the
## instruments a traveller might reach for. Buttons retain their old names.
const A:=preload("res://scripts/interface/atelier.gd")
const W:=preload("res://scripts/ui_components.gd")
const Binding:=preload("res://scripts/interface/binding.gd")
const Postcard:=preload("res://scripts/interface/postcard.gd")
const PREFERRED:=Vector2(438,452)
const GUIDES:={
	"resume":"Retomar a partida neste lugar.",
	"inventory":"Organizar a mochila e os atalhos.",
	"journal":"Rever objetivos, pedidos e lembranças.",
	"map":"Consultar o lugar atual e os caminhos.",
	"save":"Guardar o progresso.",
	"settings":"Ajustar som, tela, controles e acessibilidade.",
	"title":"Salvar e voltar à tela de título.",
}
var mat:MarginContainer
var stack:VBoxContainer
var header:Control
var place:Label
var date:Label
var print_name:Label
var paper:PanelContainer
var caption:Label
var quest:Label
var objective:Label
var projects:VBoxContainer
var reader:ScrollContainer
var actions:Dictionary
var footer:Label
var large:=false
var touch:=false
var previous:=Vector2i(-1,-1)

func present(ui:CanvasLayer,data:Dictionary,callbacks:Dictionary)->void:
	var origin:String=str(ui.get_meta("pause_action","resume")) if ui.modal else "resume"
	ui.set_meta("pause_action","resume")
	ui._begin_panel(PREFERRED)
	ui.screen_id="pause"
	ui.screen_back=callbacks.get("resume",ui.close)
	Binding.attach(ui,"pause")
	ui.shade.modulate.a=0.27
	# The script is attached to the root Control inside the fixed-size panel.
	name="Postcard"
	ui.panel.add_child(self)
	var tracked:=callbacks.duplicate()
	for entry:String in ["inventory","journal","map","settings"]:
		var callback:Callable=tracked.get(entry,Callable())
		if callback.is_valid():tracked[entry]=_visit.bind(ui,entry,callback)
	build(ui,data,tracked)
	ui._layout_panel()
	if actions.has(origin) and not actions[origin].disabled:actions[origin].call_deferred("grab_focus")

static func _visit(ui:CanvasLayer,entry:String,cb:Callable)->void:
	ui.set_meta("pause_action",entry)
	cb.call()

func build(ui:CanvasLayer,data:Dictionary,callbacks:Dictionary)->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	large=ui.large_story_text
	touch=ui.touch_hints
	mat=MarginContainer.new()
	add_child(mat)
	mat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack=W.vertical(mat)
	stack.size_flags_vertical=Control.SIZE_EXPAND_FILL
	ui.screen_content=stack
	ui.body=stack
	header=Control.new()
	header.name="Place"
	header.mouse_filter=Control.MOUSE_FILTER_IGNORE
	header.clip_contents=true
	stack.add_child(header)
	Postcard.mount(header,Postcard.choose(data))
	var names:=W.vertical(header,0)
	names.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	names.offset_left=12
	names.alignment=BoxContainer.ALIGNMENT_CENTER
	print_name=A.emphasis(W.label("P A U S A",12,A.BRASS))
	print_name.accessibility_name="Pausa"
	names.add_child(print_name)
	place=A.title(W.label(str(data.get("location","Lunavale")),24,A.INK))
	place.name="PlaceName"
	names.add_child(place)
	date=W.label(str(data.get("day_label","")),14,A.INK)
	names.add_child(date)
	for line:Label in [place,date]:
		line.add_theme_color_override("font_outline_color",Color("202225c9"))
		line.add_theme_constant_override("outline_size",3)
	var exit:=Binding.closer(ui)
	header.add_child(exit)
	exit.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	exit.offset_left=-44
	exit.offset_right=-4
	exit.offset_top=3
	exit.offset_bottom=43
	A.action_key(exit,&"keyTeal")
	paper=PanelContainer.new()
	paper.name="Reminder"
	paper.size_flags_vertical=Control.SIZE_EXPAND_FILL
	stack.add_child(paper)
	reader=W.scroll(paper)
	projects=W.vertical(reader,2)
	projects.size_flags_vertical=Control.SIZE_EXPAND_FILL
	projects.alignment=BoxContainer.ALIGNMENT_CENTER
	caption=A.emphasis(W.label("NO DIÁRIO",12,A.OXIDE))
	projects.add_child(caption)
	quest=A.title(W.label(str(data.get("quest_title","Sua jornada continua")),19,A.CHARCOAL,true))
	projects.add_child(quest)
	objective=W.label(str(data.get("quest_objective","Explore a vila e converse com seus moradores.")),15,A.CHARCOAL,true)
	projects.add_child(objective)
	var primary:=W.horizontal(stack,6)
	var resume:Button=ui._menu_action(primary,"Continuar",callbacks,"resume",false,Vector2.ZERO)
	resume.icon=A.emblem(&"key",true)
	A.action_key(resume,&"keyAmber")
	actions.resume=resume
	var choices:=W.horizontal(stack,6)
	for row:Array in [["Mochila","inventory"],["Diário","journal"],["Mapa","map"]]:
		var btn:Button=ui._menu_action(primary if row[1]=="inventory" else choices,row[0],callbacks,row[1],false,Vector2.ZERO)
		btn.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		btn.add_theme_constant_override("h_separation",0)
		actions[row[1]]=btn
	var utilities:=W.horizontal(stack,6)
	for row:Array in [["Salvar","save"],["Opções","settings"],["Menu principal","title"]]:
		var btn:Button=ui._menu_action(utilities,row[0],callbacks,row[1],false,Vector2.ZERO)
		actions[row[1]]=btn
	for id:String in actions:
		var b:Button=actions[id]
		b.accessibility_description=GUIDES[id]
		b.tooltip_text=GUIDES[id]
		b.focus_entered.connect(_describe.bind(id))
		b.mouse_entered.connect(_describe.bind(id))
	footer=W.label("O relógio do vale está parado.",13,A.MUTED)
	footer.name="PageFooter"
	footer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	footer.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	footer.set_meta("page_hint",footer.text)
	stack.add_child(footer)
	ui.screen_footer=footer
	resized.connect(_layout)
	_layout()

func _describe(id:String)->void:
	if not is_instance_valid(footer):return
	var hint:="O relógio do vale está parado." if id=="resume" else str(GUIDES[id])
	footer.text=hint
	footer.set_meta("page_hint",hint)

func _layout()->void:
	if size.x<=0 or size.y<=0:return
	if previous==Vector2i(size):return
	previous=Vector2i(size)
	var brief:=size.y<378
	var narrow:=size.x<368
	var margin:=11 if narrow or brief else 16
	for edge:String in ["left","right","bottom","top"]:
		mat.add_theme_constant_override("margin_"+edge,margin)
	stack.add_theme_constant_override("separation",5 if brief else 8)
	paper.visible=size.y>=290
	header.custom_minimum_size.y=(52 if touch else 62) if brief else 80
	header.size_flags_vertical=Control.SIZE_FILL if paper.visible else Control.SIZE_EXPAND_FILL
	var target:=size.x-2*margin-70
	var sz:=23 if brief else 27
	while sz>16 and A.heading_font().get_string_size(place.text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>target:
		sz-=1
	place.add_theme_font_size_override("font_size",sz)
	print_name.visible=not brief
	date.add_theme_font_size_override("font_size",14)
	caption.visible=not brief
	# Prioritize the next action when the short note fits only two lines.
	quest.visible=size.y>318 and (not touch or size.y>=340)
	paper.add_theme_stylebox_override("panel",A.frame(&"paper",7 if brief else 10))
	quest.add_theme_font_size_override("font_size",(16 if brief else 19)+(2 if large else 0))
	objective.add_theme_font_size_override("font_size",18 if large else 15)
	actions.resume.custom_minimum_size.y=42 if touch else (36 if brief else 41)
	actions.resume.add_theme_font_size_override("font_size",17)
	for row:Array in [["inventory",&"bag"],["journal",&"journal"],["map",&"map"]]:
		var btn:Button=actions[row[0]]
		btn.icon=A.emblem(row[1],brief)
		btn.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT
		btn.vertical_icon_alignment=VERTICAL_ALIGNMENT_CENTER
		btn.add_theme_constant_override("icon_max_width",22 if brief else 32)
		btn.custom_minimum_size.y=(42 if touch else 35) if brief else 48
		btn.add_theme_font_size_override("font_size",15 if brief else 16)
	for row:Array in [["save",&"save"],["settings",&"options"],["title",&"door"]]:
		var btn:Button=actions[row[0]]
		btn.icon=A.emblem(row[1],true) if not narrow else null
		btn.add_theme_font_size_override("font_size",14 if brief else 15)
		btn.custom_minimum_size.y=42 if touch else (33 if brief else 38)
		if row[0]=="title":btn.size_flags_stretch_ratio=1.3
	footer.add_theme_font_size_override("font_size",12 if brief else 13)
