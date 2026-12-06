extends "res://scripts/festivals/game_panel.gd"
## A letter on a doorstep, the stall and a choice of two finished works.
## Knows nothing about Game or writes. Every transaction needs explicit input.
const Catalog := preload("res://scripts/festivals/catalog.gd")
const Picture := preload("res://scripts/festivals/counter_picture.gd")
const Tags := preload("res://scripts/festivals/tags.gd")
const PREFERRED := Vector2(704,448)
const SEASONS := ["Primavera","Verão","Outono","Inverno"]
const Wares := preload("res://scripts/festivals/wares.gd")
const Frame := preload("res://scripts/festivals/frame.gd")

var page := ""
var kind := "piece"
var event: Dictionary
var data: Dictionary
var print_view: Picture


func begin(id: String, day: int, section: String, context: Dictionary, settings: Dictionary) -> bool:
	if _assembled or id not in Catalog.ids():
		return false
	page=section
	data=context.duplicate(true)
	kind=str(data.get("kind","piece"))
	event=Catalog.get_event(id)
	setup(day,{},settings)
	return true


func _setup_game() -> void:
	accent=Frame.tone(event.id)
	print_view=Picture.new()
	stage=print_view
	print_view.event=event
	print_view.mounted=bool(data.get("state",{}).get("piece",false))
	print_view.large=_large
	print_view.motion=not options.get("reduced_effects",false)
	print_view.closed=page=="schedule"
	_paint(false)


func _paint(entering: bool) -> void:
	var cards: Array[Dictionary]=[]
	match page:
		"market":
			cards=[_stock("piece"),_stock("food")]
		"details","bought","refused":
			cards=[{"kind":kind,"caption":_name_of(kind),"scale":0.8 if kind=="piece" else 0.56}]
		"compare":
			cards=[_work_print(data.state.current_work,"Estante"), _work_print(data.result.work,"Novo")]
		"receipt":
			cards=[_work_print(data.state.current_work,"")]
		"retry":
			cards=[_work_print(data.result.work,"")]
		"schedule":
			cards=[{"kind":"market_sleep" if data.session.role=="stall" else "sleep","caption":str(event.location),"scale":0.56}]
		"invite":
			cards=[{"kind":"invitation","caption":str(event.location)}]
	print_view.show_cards(cards,entering)


func _work_print(work: Dictionary, title: String) -> Dictionary:
	var caption := Wares.caption(event.id,work,title)
	return {"kind":"keepsake","work":work,"caption":caption}


func _draw() -> void:
	if event.get("id","post")=="post":
		super._draw()
	else:
		Frame.paint(self,event.id,accent,_paper)


func _stock(which: String) -> Dictionary:
	var spent: bool = data.state.piece if which=="piece" else data.state.food_left<=0
	var label:= "%d ouros" % _price(which)
	if which=="food": label+=" · %d na banca" % data.state.food_left
	if spent:
		label="Na sua estante" if which=="piece" else "Esgotado"
	return {"kind":which,"caption":label,"owned":spent,"scale":0.8 if which=="piece" else 0.56}


func _name_of(which: String) -> String:
	return event.market.piece if which=="piece" else data.food_name


func _price(which: String) -> int:
	return Catalog.PIECE_PRICE if which=="piece" else Catalog.FOOD_PRICE


func _date() -> String:
	return "%d %s %s" % [int(event.day),"da" if event.season==0 else "do",SEASONS[int(event.season)].to_lower()]


func _split_line(body: String) -> PackedStringArray:
	var words:=body.split(" ",false)
	var target:=body.length()/2
	var left:=""
	var right:=""
	# Prefer a sentence break near the centre of the two lines.
	var dot:=body.find(". ")
	if dot>=target-15 and dot<=target+15 and dot>=0:
		return [body.left(dot+1),body.substr(dot+2)]
	for word in words:
		if left.length()<target:
			left+=" "+word
		else:
			right+=" "+word
	return [left.strip_edges(),right.strip_edges()]


func _words() -> Dictionary:
	var clock:=Catalog.hours(event)
	var w:={"title":str(event.name),"kicker":"","voice":"","tip":"","season":_date(),"ticket":clock}
	var compact:=size.x<500 or size.y<320
	match page:
		"invite":
			w.kicker="CONVITE DE "+str(data.sender).to_upper()
			w.season=("Amanhã" if data.tomorrow else "Hoje")+" · "+_date()
			var line:=_split_line(data.words)
			w.voice=line[0]
			w.tip=line[1]
		"schedule":
			match str(data.session.phase):
				Catalog.SETUP:
					w.kicker="EM PREPARAÇÃO"
					w.voice="Abre hoje às "+clock.get_slice("–",0)+"."
				Catalog.CLOSED:
					w.kicker="POR HOJE, ENCERRADO"
					w.voice="A próxima festa será no dia "+_date()+"."
				_:
					w.kicker="NO CALENDÁRIO"
					w.voice="A festa acontece no dia "+_date()+"."
			w.tip=str(event.activity)
		"market":
			w.kicker="BANCA DE "+str(data.seller).to_upper()
			w.ticket="%d ouros" % data.purse
			var line:=_split_line(data.words)
			w.voice=line[0]
			w.tip=line[1]
		"details":
			w.kicker="BANCA DE "+str(data.seller).to_upper()
			w.ticket="%d ouros" % data.purse
			w.voice=str(Wares.WARES[event.id][kind])
			w.tip="Vai para a estante da Casa do Recomeço." if kind=="piece" else str(data.effect)
			if not str(data.reason[kind]).is_empty(): w.tip=data.reason[kind]
		"bought":
			w.kicker="COMPRA GUARDADA"
			w.ticket="%d ouros" % data.purse
			w.voice="Na estante da Casa do Recomeço." if kind=="piece" else "O lanche está na sua mochila."
			w.tip="Uma lembrança da banca de "+str(data.seller)+"." if kind=="piece" else str(data.effect)
		"refused":
			w.kicker="COMPRA PENDENTE"
			w.ticket="%d ouros" % data.purse
			w.voice="A compra não foi feita."
			w.tip=str(data.message)
		"compare":
			w.kicker="DUAS PEÇAS DA MESMA FESTA"
			w.ticket=Wares.best(event.id,data.state)
			w.voice="Qual fica na sua estante?"
			if event.id=="broth":
				w.voice="Qual receita vai na caneca de Joana?"
			w.tip=Wares.compare(event.id,data.result.work if navigation==ACTION+1 else data.state.current_work)
		"receipt":
			w.kicker="NA ESTANTE DA CASA DO RECOMEÇO"
			w.ticket=Wares.metric(event.id,data.state.current_work)
			var line:=_split_line(data.words)
			if event.id=="post" and " A mesa" in data.words:
				line=PackedStringArray([str(data.words).get_slice(" A mesa",0),"A mesa de escrever fica do outro lado da rua."])
				if compact:
					line[0]=str(data.words).get_slice(".",0)+"."
			w.voice=line[0]
			w.tip=line[1]
		"retry":
			w.kicker="AINDA SEM GRAVAR"
			w.ticket="Ano %d" % year
			w.voice="Esta peça ainda não foi salva."
			w.tip=str(data.message)
	if compact and page=="details" and kind=="food" and w.voice.length()>45:
		w.voice=w.voice.get_slice(".",0)+"."
	return w


func _choices() -> Array:
	match page:
		"market":
			return [["piece","Ver "+str(event.market.piece).get_slice(" ",0).to_lower()],["food","Ver "+str(data.food_name).get_slice(" ",0).to_lower()],["back","Sair da banca"]]
		"details":
			if str(data.reason[kind]).is_empty():
				return [["purchase", "Pagar %d ouros" % _price(kind)], ["back","Voltar à banca"]]
			return [["back","Voltar à banca"]]
		"bought","refused":
			return [["market","Voltar à banca"],["back","Seguir passeio"]]
		"compare":
			return [["keep","Manter"],["exhibit","Expor a nova" if event.id in ["linen","stones","broth"] else "Expor o novo"]]
		"retry":
			return [["retry","Tentar salvar"],["back","Descartar peça"]]
		"receipt":
			return [["back","Seguir passeio"],["replay","Jogar de novo"]]
		"invite":
			return [["back","Dobrar convite"]]
	return [["back","Seguir passeio"]]


func _input(input_event: InputEvent) -> void:
	var viewport:=get_viewport()
	if consume(input_event) and is_instance_valid(viewport):
		viewport.set_input_as_handled()


func _layout() -> void:
	super._layout()
	if not _assembled or _buttons.is_empty():
		return
	# Keep the two lines centred in the available space even when the
	# requested typeface has a greater ascent than the nominal row.
	var first: Label=_labels.voice
	var second: Label=_labels.tip
	var start_y:=stage.get_rect().end.y+4
	var end_y:=_buttons[0].position.y
	for row: Label in [first,second]:
		row.update_minimum_size()
		row.size.y=row.get_combined_minimum_size().y
	first.position.y=floorf((start_y+end_y-first.size.y-second.size.y)*.5)
	second.position.y=first.position.y+first.size.y


func _style_button(button: Button, chosen: bool) -> void:
	Tags.apply(button,chosen)
	var index:=_buttons.find(button)
	var text: String=button.text
	if index>=0 and not confirming_leave:
		match page:
			"market":
				if index<2:
					var which: String="piece" if index==0 else "food"
					text="Examinar %s. %s." % [_name_of(which),str(_stock(which).caption).replace(" · ",", ")]
			"details","bought","refused":
				if index==0:
					text+=". "+_name_of(kind)+"."
			"compare":
				text+=". "+Wares.accessible(event.id,print_view.prints[index].work)+"."
			"receipt":
				if index==0:
					text+=". "+Wares.accessible(event.id,print_view.prints[0].work)+"."
			"invite","schedule":
				text+=". "+str(event.location)+"."
	button.accessibility_name=text


func _object_at(point: Vector2) -> int:
	if page!="market":
		return -1
	var index:=print_view.pick(point)
	return ACTION+index if index>=0 else -1


func _show_selection(_ix: int) -> void:
	if page=="compare" and _assembled:
		_update_labels()
		_layout()
	if page in ["market","compare"]:
		print_view.focus_index=navigation-ACTION
	else:
		print_view.focus_index=-1
	print_view.queue_redraw()


func _suggestion() -> int:
	# A visitor returning to the booth usually looks for the remaining
	# goods. The previous purchase is still available to inspect.
	if page=="market" and data.state.piece:
		return ACTION+1 if data.state.food_left>0 else ACTION+2
	return ACTION


func _command(cmd: String) -> void:
	if cmd in ["food","piece"]:
		kind=cmd
		page="details"
		_paint(true)
		_refresh(ACTION)
		cue_requested.emit(str(Wares.WARES[event.id].handle))
	else:
		_finish({"action":cmd,"kind":kind})


func request_back() -> void:
	if ended: return
	if page=="details":
		_clear_pointer()
		page="market"
		_paint(true)
		_refresh(ACTION+int(kind=="food"))
		return
	if page=="compare":
		_command("keep")
		return
	super.request_back()


func _at_start() -> bool:
	return page!="retry"


func _advance(dt: float) -> void:
	print_view.advance(dt)


func snapshot() -> Dictionary:
	return {"phase":page,"kind":kind,"navigation":navigation,"ended":ended,"words":_words()}
