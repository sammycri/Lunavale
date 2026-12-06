extends RefCounted
## The same slips are pinned in the plaza and collected in the journal.
## After a change put that slip first. Otherwise orders ready to return
## come before those still in progress and the completed receipts.
const Archive=preload("res://scripts/interface/escrita/archive.gd")
const Photo=preload("res://scripts/interface/escrita/photograph.gd")
const I=Archive.I
const A=I.A
const W=I.W

static func present(ui:CanvasLayer,title:String,records:Array[Dictionary],offers:bool,focus:String,back:Callable)->void:
	var return_label:="Voltar" if back.is_valid() else "Voltar ao mundo"
	if records.is_empty():
		var explanation:="Os bilhetes que você aceitar no mural da praça ou em conversa com um morador ficam guardados aqui."
		if offers:explanation="Os moradores ainda não deixaram um bilhete aqui."
		Archive.empty(ui,title,"BILHETES DO VALE","Nenhum pedido anotado aqui.",explanation,A.emblem(&"note"),return_label,back)
		return
	var size_:=Vector2(650,450)
	if records.size()==1:size_=Vector2(586,(232 if records[0].caption.is_empty() and records[0].details.size()<2 else 300)+(34 if ui.large_story_text else 0))
	ui._open_shell(title,"",size_,true,"market" if offers else "journal")
	ui.set_header_emblem(A.emblem(&"note"))
	ui.screen_id="generic"
	ui.screen_back=back
	var reader:=W.scroll(ui.screen_content)
	reader.name="Slips"
	reader.accessibility_name="Pedidos"
	var list:=I.stack()
	ui.body=list
	var ordered:Array[Dictionary]
	var first_button:Button
	for s:Dictionary in records:
		if s.id==focus:ordered.append(s)
	for stage:String in ["ready","accepted","offered","completed"]:
		for s:Dictionary in records:
			if s.state==stage and s.id!=focus:ordered.append(s)
	for slip:Dictionary in ordered:
		var card:=I.surface(list)
		card.name="Slip_"+str(slip.id)
		card.set_meta("status",slip.state)
		var row:=W.horizontal(card,10)
		Photo.frame(row,slip.owner,slip.portrait,[],"Resident",48).size_flags_vertical=Control.SIZE_SHRINK_BEGIN
		var words:=W.vertical(row,3)
		I.title(words,"%s · %s"%[slip.mark,slip.title],ui._story_font(18))
		for line:Array in slip.details:
			var tint:Color=I.MOSS if line[1]=="paid" else I.FADED if line[1]=="faded" else I.INK
			var text:=I.body(words,line[0],ui._story_font(15),tint)
			if line[1]=="paid":A.emphasis(text)
		if not slip.caption.is_empty():
			var button:=W.action(slip.caption,slip.action)
			button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			if slip.verb=="deliver":A.action_key(button,&"keyAmber")
			words.add_child(button)
			W.keep_focus_visible(reader,button)
			if first_button==null:first_button=button
	reader.add_child(list)
	var close:Button=ui._menu_action(ui.screen_content,return_label,{"back":ui.cancel_modal},"back")
	A.action_key(close,&"keyWood")
	ui.screen_footer.set_meta("page_hint",ui._footer_text())
	ui.screen_footer.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if focus!="":reader.call_deferred("grab_focus")
	elif first_button!=null:ui._focus_dialog_start.call_deferred(first_button.get_instance_id())
	ui._refresh_toast_visibility()
