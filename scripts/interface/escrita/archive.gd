extends RefCounted
const I=preload("res://scripts/interface/escrita/ink.gd")
const Notes=preload("res://scripts/story_margins.gd")
const A=I.A
const W=I.W
const RECORDS_PER_LEAF:=3

## Receipts are passed in from persisted progress. An old save may contain
## a finished chapter with no receipt. Never invent a balance for that case.
static func history(ui:CanvasLayer,records:Array[Dictionary],letter:Callable,back:Callable,leaf:=0,direction:=0)->void:
	if records.is_empty():
		empty(ui,"Missões concluídas","A primeira página","Ainda não há capítulos concluídos.","Quando você terminar um capítulo, a história e o recibo ficam guardados aqui.",I.chapter(0),"Voltar ao diário",back)
		return
	ui._open_shell("Missões concluídas","",Vector2(640,376 if records.size()<=2 else 436),true,"journal")
	ui.set_header_emblem(A.emblem(&"logbook"))
	ui.screen_id="generic"
	I.notices(ui)
	ui.screen_back=back
	var reader:=W.scroll(ui.screen_content)
	reader.accessibility_name="Histórico da jornada"
	reader.name="History"
	var entries:=I.stack()
	ui.body=entries
	var first:Button
	if leaf==0 and letter.is_valid():
		var sheet:=I.surface(entries)
		var note:=W.vertical(sheet,5)
		I.title(note,"Carta de Célia")
		I.body(note,"Não há urgência. Ainda há caminhos.",ui._story_font(16))
		first=ui._menu_action(note,"Rever o epílogo",{"letter":letter},"letter")
	var from:=records.size()-1-leaf*RECORDS_PER_LEAF
	for idx:int in range(from,maxi(-1,from-RECORDS_PER_LEAF),-1):
		var record:=records[idx]
		var card:=I.surface(entries)
		card.name="Chapter_%02d"%record.index
		var row:=W.horizontal(card,9)
		I.icon(row,I.chapter(record.index),62)
		var words:=W.vertical(row,3)
		var mark:=W.horizontal(words,7)
		I.code(mark,"CAPÍTULO %d"%(record.index+1),ui._story_font(12))
		if record.paid!="":
			var paid:=I.code(mark,record.paid,ui._story_font(14),I.MOSS)
			paid.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		I.title(words,record.title,ui._story_font(19))
		I.body(words,Notes.note(record.index),ui._story_font(15),I.FADED)
	reader.add_child(entries)
	var steps:=W.horizontal(ui.screen_content,5)
	var leaf_count:=ceili(float(records.size())/RECORDS_PER_LEAF)
	if leaf_count>1:
		var prev:=W.action("‹ Recentes",history.bind(ui,records,letter,back,leaf-1,-1))
		prev.name="HistoryNewer"
		prev.accessibility_name="Capítulos mais recentes"
		prev.disabled=leaf==0
		steps.add_child(prev)
		var count_:=I.code(steps,"%d / %d"%[leaf+1,leaf_count],14,A.INK)
		count_.autowrap_mode=TextServer.AUTOWRAP_OFF
		count_.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		count_.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		count_.accessibility_name="Folha %d de %d"%[leaf+1,leaf_count]
		var next:=W.action("Anteriores ›",history.bind(ui,records,letter,back,leaf+1,1))
		next.name="HistoryOlder"
		next.accessibility_name="Capítulos anteriores"
		next.disabled=leaf==leaf_count-1
		steps.add_child(next)
		if direction:
			first=next if not next.disabled and (prev.disabled or direction==1) else prev
	var close:Button=ui._menu_action(steps,"Voltar ao diário",{"back":back},"back")
	_at_top(reader,first)
	A.action_key(close,&"keyWood")

static func _at_top(reader:ScrollContainer,first:Button)->void:
	var tree:=reader.get_tree()
	await tree.process_frame
	await tree.process_frame
	if not is_instance_valid(reader) or not reader.is_visible_in_tree():return
	reader.scroll_vertical=0
	if first:first.grab_focus()
	else:reader.grab_focus()

static func empty(ui:CanvasLayer,headline:String,title:String,status:String,description:String,print_:Texture2D,answer:String,back:Callable)->void:
	ui._open_shell(headline,"",Vector2(490,268 if not ui.large_story_text else 308),true,"journal")
	ui.screen_id="generic"
	I.notices(ui)
	ui.screen_back=back
	var paper:=I.surface(ui.screen_content)
	paper.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var reader:=W.scroll(paper)
	var row:=W.horizontal(reader,10)
	row.size_flags_vertical=Control.SIZE_EXPAND_FILL
	I.icon(row,print_,54)
	var words:=W.vertical(row,4)
	words.alignment=BoxContainer.ALIGNMENT_CENTER
	ui.body=words
	I.code(words,title.to_upper(),12)
	I.title(words,status,ui._story_font(18))
	I.body(words,description,ui._story_font(15),I.FADED)
	ui._menu_action(ui.screen_content,answer,{"back":ui.cancel_modal},"back")

static func finished(ui:CanvasLayer,title:String,index:int,paid:String,lines:Array)->void:
	ui._open_shell("Uma nova página","",Vector2(584,358),true,"journal")
	ui.screen_id="generic"
	I.notices(ui)
	ui.screen_back=ui.close
	var paper:=I.surface(ui.screen_content)
	paper.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var reader:=W.scroll(paper)
	var words:=W.vertical(reader,7)
	ui.body=words
	var header:=W.horizontal(words,12)
	I.icon(header,I.chapter(index),60)
	var names:=W.vertical(header,3)
	names.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	I.code(names,"MISSÃO CONCLUÍDA",ui._story_font(12))
	I.title(names,title,ui._story_font(21))
	I.rule(words)
	if lines.is_empty():I.body(words,Notes.note(index),ui._story_font(17))
	for line:Variant in lines:I.body(words,str(line),ui._story_font(15))
	var ledger:=W.horizontal(ui.screen_content,8)
	I.icon(ledger,A.emblem(&"logbook",true),22)
	I.body(ledger,"No diário em Missões concluídas",14,A.INK).vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	I.code(ledger,paid,16,A.BRASS).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var next:Button=ui._menu_action(ui.screen_content,"Continuar a jornada",{"continue":ui.close},"continue")
	A.action_key(next,&"keyAmber")
