extends "res://scripts/festivals/game_panel.gd"
## Illustrated editions of the four original meeting points. The campaign
## still authorizes the start action and saves exactly as before.
const Picture=preload("res://scripts/festivals/tradition_picture.gd")
const Street=preload("res://scripts/festivals/tradition_street.gd")
const Goods=Street.Fair
const Seasons=Street.Seasons
const PREFERRED:=Vector2(704,448)
const BANNERS:=["MESA DE DISTRIBUIÇÃO","PÍER DO LAGO","CADERNO DE CAMPO","VIVEIRO DA PRAÇA"]
const QUARTERS:=["Primavera","Verão","Outono","Inverno"]
const COLORS:=["855126","32486a","356059","864933"]
var event:Dictionary
var kind: int
var mask:=0
var held: int=-1
var enrolled:=false
var done:=false
var rod:=false
var picture: Picture
var date:=0

func read(scene:Node,info:Dictionary)->void:
	event=info
	date=Game.day
	kind=Street.IDS.find(event.id)
	if kind==Street.FAIR:
		mask=Goods.displayed(Game)
		held=Goods.carried(Game)
		done=Goods.completed(Game)
	else:
		mask=Seasons.progress(Game,event.id)
		enrolled=Seasons.enrolled(Game,event.id)
		done=Seasons.complete(Game,event.id)
		if kind==Street.LIGHTS:rod=scene.has_tool_slot(5)
	var prefs:Dictionary=scene.preferences.values
	setup(date,{},{"reduced_effects":prefs.reduced_effects,"large_story_text":prefs.large_story_text,
		"bindings":scene.preferences.controls,"device":scene.controls_device})
	var ui:Node=scene.ui
	ui._begin_panel(PREFERRED)
	ui.screen_id="tradition_board"
	ui._refresh_toast_visibility()
	ui.screen_back=request_back
	ui.panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	ui.panel.add_child(self)
	ui._layout_panel()
	size=ui.panel.size
	cancelled.connect(ui.close)
	finished.connect(_choose.bind(scene))

func _choose(answer:Dictionary,scene:Node)->void:
	if not is_instance_valid(scene) or not is_instance_valid(scene.ui.panel) or scene.ui.panel!=get_parent():return
	if date==int(Game.day) and scene._local_festival().get("id")==event.id:
		if kind==Street.FAIR:
			scene._take_fair_basket(int(answer.slot))
		else:
			scene._join_seasonal_activity(event.id)
	if is_instance_valid(scene.ui.panel) and scene.ui.panel==get_parent():scene.ui.close()

func _setup_game()->void:
	accent=Color(COLORS[kind])
	picture=Picture.new()
	stage=picture
	picture.slot=kind
	picture.mask=7 if done else mask
	picture.held=held
	picture.enrolled=enrolled
	picture.motion=not options.get("reduced_effects",false)

func _words()->Dictionary:
	var voice: String
	var tip:String
	var count:=int(bool(mask&1))+int(bool(mask&2))+int(bool(mask&4))
	var label:=str(count)+" de 3"
	match kind:
		Street.FAIR:
			voice="Escolha uma cesta para levar pela praça."
			tip="Pouse a cesta na banca com o mesmo nome."
			if held>=0:
				voice="Você está com a cesta de %s."%str(Goods.GOODS[held].name).to_lower()
				tip="O bordado da banca mostra onde deixá-la."
			if done:
				voice="As três colheitas estão expostas na praça."
				tip="A feira separou quatro sementes de nabo para você."
		Street.LIGHTS:
			label="Luzes acesas" if enrolled else "Ao entardecer"
			voice="Lance a linha no reflexo no fim do píer."
			tip="Espere a boia mergulhar para recolher."
			if not rod:tip="Iara empresta a vara para a pescaria."
			if done:
				label="Fisgada"
				voice="O peixe saltou no reflexo das lanternas."
				tip="A vila agradece a pescaria com 45 ouros."
		Street.VIGIL:
			voice="Observe cada marca da passarela."
			tip="Fique quieto até o inseto sair dos juncos."
			if done:
				voice="Luz, casco e asas já estão no caderno."
				tip="A vila separou duas ervas e 20 ouros."
		Street.ROOTS:
			voice="Leve as três mudas aos viveiros do poço."
			tip="Plante uma em cada caixote de terra."
			if done:
				voice="As três mudas vão para os jardins do vale."
				tip="A praça separou seis sementes de nabo para você."
	return {"kicker":BANNERS[kind],"title":event.name,"season":"%s %d · Ano %d"%[QUARTERS[kind],event.day,year],
		"ticket":label,"voice":voice,"tip":tip}

func _choices()->Array:
	var a: Array=[]
	if kind==Street.FAIR:
		if not done and held<0:
			for i in range(3):
				if not(mask&(1<<i)):
					a.append([str(i),"Levar cesta de "+str(Goods.GOODS[i].name).to_lower()])
		a.append(["back","Voltar à praça"])
	else:
		if not done and not enrolled:a.append(["join",Seasons.SITES[event.id].start])
		a.append(["back","Voltar ao festival"])
	return a

func _command(cmd:String)->void:
	_finish({"slot":int(cmd) if kind==Street.FAIR else -1})

func _focus(id:int,grab:=true)->void:
	super._focus(id,grab)
	if kind==Street.FAIR and id>=ACTION and id-ACTION<_actions.size():
		var cmd:=str(_actions[id-ACTION][0])
		picture.choose(-1 if cmd=="back" else int(cmd))

func _advance(dt:float)->void:
	picture.tick(dt)

func _input(input_event:InputEvent)->void:
	var viewport:=get_viewport()
	if consume(input_event) and is_instance_valid(viewport):
		viewport.set_input_as_handled()

func _layout()->void:
	if _assembled:
		for row:Label in _labels.values(): row.show()
		_update_labels()
	super._layout()
	if not _assembled or size.x<=0 or _buttons.is_empty():return
	# Align the miniature to its own aspect ratio while keeping the public
	# campaign actions accessible outside the painted area.
	var scale_to:=minf(stage.size.x/384.0, stage.size.y/144.0)
	_paper=Rect2(stage.position+(stage.size-Picture.PAPER*scale_to)*.5,Picture.PAPER*scale_to)
	stage.position=_paper.position
	stage.size=_paper.size
	var total:=_actions.size()
	var room:=minf(656.0,size.x-24.0)
	var pad:=6
	var width:=minf(room,250.0)
	var other:=width
	if total>1:
		other=minf(161.0,room*.39) if total<3 else clampf(room*.15,67,96)
		width=minf(246,(room-other-pad*(total-1))/float(total-1))
	var x:=floorf((size.x-width*(total-1)-other-pad*(total-1))*.5)
	for i in total:
		var btn:=_buttons[i]
		btn.position.x=x
		btn.size.x=width if i<total-1 else other
		x+=btn.size.x+pad
		var full:=String(_actions[i][1])
		btn.accessibility_name=full
		var label:=full
		var fs:=18 if _large else 15
		var font:=btn.get_theme_font("font")
		if not _large:
			while fs>13 and font.get_string_size(full,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x+8>btn.size.x:
				fs-=1
		if font.get_string_size(full,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x+8>btn.size.x:
			if _actions[i][0]=="back": label="Voltar"
			elif kind==Street.FAIR: label=Goods.GOODS[int(_actions[i][0])].name
			else: label=["Levar cesta","Acender a luz","Observar","Receber mudas"][kind]
		btn.text=label
		btn.add_theme_font_size_override("font_size",fs)
	var s:float=_paper.end.y+4
	var e:float=_buttons[0].position.y
	var title:Label=_labels.voice
	var help:Label=_labels.tip
	for row:Label in [title,help]:
		row.update_minimum_size()
		row.size.y=row.get_combined_minimum_size().y
	title.position.y=floorf((s+e-title.size.y-help.size.y)*.5)
	help.position.y=title.position.y+title.size.y
	if size.y<246:
		_compact(e)

func _compact(footer:float)->void:
	for id:String in ["kicker","season","tip"]:
		_labels[id].hide()
	var tw:=size.x-125
	var fs:=18 if _large else 16
	_label_rect("title",Rect2(12,6,tw,24),fs)
	_label_rect("ticket",Rect2(size.x-111,7,100,22),14)
	var ph:=clampf(footer-69,28,(size.x-24)*.375)
	stage.size=Vector2(ph*8.0/3.0,ph).round()
	stage.position=Vector2(roundf((size.x-stage.size.x)*.5),35)
	_paper=stage.get_rect()
	var words:=_words()
	var text:=str(words.tip) if done else str([
		"Leve a cesta à banca com o mesmo nome.",
		"No reflexo, espere a boia mergulhar.",
		"Fique quieto em cada marca da passarela.",
		"Plante uma muda em cada viveiro do poço.",
	][kind])
	if kind==Street.LIGHTS and not rod and not done:text="Iara empresta a vara. Pesque no reflexo."
	if kind==Street.FAIR and held>=0:text=str(words.voice)
	_labels.voice.text=text
	_label_rect("voice",Rect2(12,footer-29,size.x-24,26),fs)
	queue_redraw()
