extends RefCounted
## Read, choose, then see the consequence. A replay only receives the choice
## previously stored by the game and has no path back to the commit callback.
const I=preload("res://scripts/interface/escrita/ink.gd")
const Photo=preload("res://scripts/interface/escrita/photograph.gd")
const A=I.A
const W=I.W

static func present(ui:CanvasLayer,data:Dictionary,options:Array[Dictionary],back:Callable)->void:
	var gift:bool=data.id=="social_reaction"
	ui._open_shell(data.title,"",Vector2(590,290 if not ui.large_story_text else 312),true,"keepsake")
	ui.screen_id=data.id
	I.notices(ui)
	ui.screen_back=back
	ui.set_header_emblem(I.token(&"gift" if gift else &"heart"))
	var leaf:=I.surface(ui.screen_content)
	leaf.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var reader:=W.scroll(leaf)
	reader.accessibility_name="Ler a lembrança"
	var scene:=W.horizontal(reader,10)
	scene.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var photo:=Photo.frame(scene,data.owner,data.portrait,[],"ResidentPortrait",76)
	var ink:=W.vertical(scene,3)
	ink.alignment=BoxContainer.ALIGNMENT_CENTER
	ui.body=ink
	I.code(ink,data.subtitle,ui._story_font(13))
	for line:String in data.lines:I.body(ink,line,ui._story_font(17))
	var row:=W.horizontal(ui.screen_content,6)
	for id:int in options.size():
		var task:Dictionary=options[id]
		var action:Button=ui._menu_action(row,task.label,{"choose":task.callback},"choose")
		action.name="Choice_%d"%id
		action.add_theme_font_size_override("font_size",ui._story_font(14))
		action.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if options.size()==1:A.action_key(action,&"keyAmber")
	var fit:=_fit.bind(ui.panel,photo)
	ui.panel.resized.connect(fit)
	fit.call()

static func _fit(panel:Control,photo:PanelContainer)->void:
	var small:=panel.size.y<280 or panel.size.x<504
	photo.get_node("Background").custom_minimum_size=Vector2.ONE*(48 if small else 76)
	photo.size_flags_vertical=Control.SIZE_SHRINK_BEGIN if small else Control.SIZE_SHRINK_CENTER
