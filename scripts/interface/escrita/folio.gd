extends RefCounted
## The pressed illustration identifies the *current* chapter. The controller
## passes the index it has actually revealed, never the next chapter.
const I=preload("res://scripts/interface/escrita/ink.gd")
const A=I.A
const W=I.W
const INDEX=[
	["Meus pedidos","requests",&"note"],["Missões concluídas","history",&"logbook"],
	["Moradores e aniversários","people",&"people"],["Mapa e caminhos","map",&"map"],
	["Meu correio","mail",&"mail"],
]

static func present(ui:CanvasLayer,data:Dictionary,callbacks:Dictionary,back:Callable)->void:
	ui._open_shell("Diário de um recomeço","",Vector2(780,416),true,"journal")
	ui.screen_id="story_journal"
	ui.screen_back=back
	var large:bool=ui.large_story_text
	var columns:=W.horizontal(ui.screen_content,10)
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var leaf:=I.surface(columns)
	leaf.size_flags_stretch_ratio=2.12
	var reader:=W.scroll(leaf)
	reader.name="CurrentPage"
	reader.accessibility_name="Capítulo atual"
	var page:=W.vertical(reader,8)
	page.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var heading:=W.horizontal(page,7)
	var words:=W.vertical(heading,4)
	words.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var index:=int(data.get("chapter_index",0))
	I.code(words,str(data.chapter).to_upper() if index<I.PRINT_COUNT else "DEPOIS DA HISTÓRIA",14 if large else 12)
	var title:=I.title(words,data.title,25)
	title.name="ChapterTitle"
	var drawing:=I.icon(heading,I.chapter(index),96)
	drawing.name="ChapterPrint"
	var description:=I.body(page,data.description,19 if large else 16,I.FADED)
	description.name="ChapterSummary"
	I.rule(page)
	var next:=W.vertical(page,3)
	next.name="NextAction"
	I.code(next,"PRÓXIMO PASSO" if index<I.PRINT_COUNT else "VIDA NO VALE",14 if large else 12)
	var destination:=I.body(next,data.objective,20 if large else 17)
	destination.name="ChapterObjective"
	A.emphasis(destination)
	if not str(data.hint).is_empty() and data.hint!=data.objective:
		I.body(next,data.hint,18 if large else 15,I.FADED)
	if ui._callback_valid(callbacks,"complete"):
		var accept:Button=ui._menu_action(page,"Concluir missão e ler a próxima página",callbacks,"complete")
		accept.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		A.action_key(accept,&"keyAmber")
	if not str(data.birthdays).is_empty():
		var space:=Control.new()
		space.mouse_filter=Control.MOUSE_FILTER_IGNORE
		space.size_flags_vertical=Control.SIZE_EXPAND_FILL
		page.add_child(space)
		var agenda:=W.horizontal(page,7)
		I.icon(agenda,A.emblem(&"calendar",true),22)
		I.body(agenda,data.birthdays,18 if large else 14,I.MOSS).vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var navigation:=W.vertical(columns,6)
	var code:=I.code(navigation,"MARCA-PÁGINAS",12,A.BRASS)
	var tabs:=W.scroll(navigation)
	tabs.accessibility_name="Seções do diário"
	var buttons:=W.vertical(tabs,6)
	for row:Array in INDEX:
		if not ui._callback_valid(callbacks,row[1]):continue
		var b:Button=ui._menu_action(buttons,row[0],callbacks,row[1])
		I.stamp(b,row[2])
		b.set_meta("full",row[0])
		b.set_meta("short",{"requests":"Pedidos","history":"Arquivo","people":"Pessoas","map":"Mapa","mail":"Correio"}[row[1]])
		b.accessibility_name=row[0]
		b.tooltip_text=row[0]
		W.keep_focus_visible(tabs,b)
	var close:Button=ui._menu_action(navigation,"Voltar" if back.is_valid() else "Voltar ao mundo",{"back":ui.cancel_modal},"back")
	A.action_key(close,&"keyWood")
	ui._journal_notice=W.label("",ui._story_font(14),A.INK,true)
	ui._journal_notice.name="JournalNotice"
	ui.screen_content.add_child(ui._journal_notice)
	ui._refresh_toast_visibility()
	var fit:=_fit.bind(ui.panel,leaf,title,drawing,code,buttons,page,close,large)
	ui.panel.resized.connect(fit)
	fit.call()

static func _fit(panel:Control,leaf:PanelContainer,title:Label,drawing:TextureRect,code:Label,buttons:Container,page:Container,close:Button,large:bool)->void:
	var compact:=panel.size.y<376
	var narrow:=panel.size.x<542
	leaf.add_theme_stylebox_override("panel",A.frame(&"paper",10 if compact else 16))
	leaf.size_flags_stretch_ratio=2.55 if narrow else 2.12
	var tiny:=panel.size.y<292
	var logo:=panel.find_child("Emblem",true,false) as TextureRect
	if logo:logo.texture=drawing.texture if narrow else A.emblem(&"journal")
	drawing.visible=not narrow
	panel.find_child("PageFooter",true,false).visible=not tiny
	close.visible=not tiny
	var body:=page.get_node("ChapterSummary")
	page.move_child(body,3 if compact else 1)
	drawing.custom_minimum_size=Vector2.ONE*(34 if narrow else 48 if compact else 96)
	title.add_theme_font_size_override("font_size",(19 if narrow else 20 if compact else 25)+(2 if large else 0))
	code.visible=not compact
	page.add_theme_constant_override("separation",5 if compact else 7)
	buttons.add_theme_constant_override("separation",3 if compact else 6)
	for b:Button in buttons.get_children():
		b.text=b.get_meta("short") if narrow else b.get_meta("full")
		b.custom_minimum_size.y=33 if tiny else 36 if compact else 43
		b.add_theme_font_size_override("font_size",14 if compact else 15)
		b.add_theme_constant_override("icon_max_width",20 if compact else 26)
	close.custom_minimum_size.y=33 if compact else 40
