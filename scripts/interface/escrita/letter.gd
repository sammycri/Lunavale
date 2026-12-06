extends RefCounted
## The physical letter goes through three hands. The mailbox itself only
## reveals its destination until the envelope has actually been collected.
const I=preload("res://scripts/interface/escrita/ink.gd")
const A=I.A
const W=I.W
const STAGES=["Em mãos","Depositada","Registrada"]
const TITLES=["No escaninho","A caminho do lago","Chegou ao lago","Rota concluída"]
const TOKENS=[&"letter",&"letter",&"receipt",&"receipt"]

static func present(ui:CanvasLayer,title:String,at_lake:bool,stage:int,line:String,verb:String,task:Callable)->void:
	ui._open_shell(title,"",Vector2(552,292 if not ui.large_story_text else 318),true,"letters")
	ui.screen_id="generic"
	ui.screen_back=ui.close
	ui.set_header_emblem(I.token(&"letter"))
	var known:=not at_lake or stage>0
	var card:=I.surface(ui.screen_content)
	card.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var reader:=W.scroll(card)
	reader.name="PostReading"
	reader.accessibility_name="Livro de entregas"
	var ink:=W.vertical(reader,5)
	ui.body=ink
	var top:=W.horizontal(ink,8)
	I.icon(top,I.token(TOKENS[stage]),38)
	var words:=W.vertical(top,2)
	I.code(words,"PARA GASPAR · LAGO SERENO" if known else "LAGO SERENO",ui._story_font(12))
	I.title(words,TITLES[stage] if known else "Caixa vazia",ui._story_font(21))
	I.body(ink,line,ui._story_font(16))
	if known:
		I.rule(ink)
		var summary:=W.horizontal(ink,4)
		for idx:int in 3:
			var status:=W.horizontal(summary,5)
			var done:=stage>idx
			var emblem:=I.icon(status,I.token(&"receipt"),19)
			if not done:emblem.modulate=Color(1,1,1,0.35)
			var caption:=I.code(status,STAGES[idx],ui._story_font(13),I.MOSS if done else I.FADED)
			caption.text=("✓ " if done else "")+str(caption.text)
			caption.accessibility_name=STAGES[idx]+(" · feito" if done else " · por fazer")
			caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var row:=W.horizontal(ui.screen_content,7)
	if task.is_valid():
		var action:Button=ui._menu_action(row,verb,{"execute":task},"execute")
		A.action_key(action,&"keyAmber")
		action.size_flags_stretch_ratio=1.65
	ui._menu_action(row,"Fechar a caixa" if at_lake else "Fechar o livro",{"end":ui.close},"end")
	ui.screen_footer.set_meta("page_hint",ui._footer_text())
	ui.screen_footer.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	ui._refresh_toast_visibility()
