extends "res://scripts/festivals/game_panel.gd"

const Guide = preload("guide.gd")
const Frame = preload("res://scripts/festivals/frame.gd")
const Tags = preload("res://scripts/festivals/tags.gd")
const PREFERRED := Vector2(704,448)
var cards := Guide.cards()
var page := "route"
var index := 0
var visits: Array[Dictionary] = []
var file := 0
var note := ""


func begin(id: String, settings: Dictionary, message: String="") -> void:
	note=message
	for ix in range(cards.size()):
		if cards[ix].id==id:
			index=ix
			_select()
			break
	setup(1,{},settings)


func _select() -> void:
	visits=preload("archive.gd").slots(cards[index].id)
	file=0
	page="choose"


func _setup_game() -> void:
	var photo:=TextureRect.new()
	photo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	photo.mouse_filter=Control.MOUSE_FILTER_IGNORE
	stage=photo
	_photo()


func _photo() -> void:
	var id: String=cards[index].id
	accent=Frame.tone(id)
	for key in ["kicker","season"]:
		if _labels.has(key): _labels[key].add_theme_color_override("font_color",accent)
	var path:="res://tools/festival_tour/postcards/%s.png"%id
	if ResourceLoader.exists(path): stage.texture=load(path)
	queue_redraw()


func _style_button(btn: Button,chosen: bool) -> void:
	super(btn,chosen)
	Tags.apply(btn,chosen)


func _words() -> Dictionary:
	var e:Dictionary=cards[index]
	var short:=size.x>0 and size.x<500
	var voice:=str(e.location)
	var tip:="Passeio separado da sua campanha."
	var ticket:=Guide.hours(e)
	if page=="route":
		tip="Escolha onde descer · %d de %d"%[index+1,cards.size()]
	elif page=="choose":
		tip="Chegada na abertura. Progresso separado."
		if e.id=="light_night": tip="Iara deixa uma vara para o passeio."
	elif page=="files" or page=="visit":
		var v:Dictionary=visits[file]
		voice="Visita %d · chegada no ano %d"%[v.number,Guide.Calendar.year(v.day)]
		tip="A próxima edição abre em uma cópia."
	elif page=="leave":
		voice="Encerrar o passeio?"
		tip="As visitas ficam guardadas."
	if note: tip=note
	var title: String=e.name
	if short and title=="Celebração das Raízes": title="Festa das Raízes"
	return {"kicker":"PASSEIO PELO VALE","title":title,
			"season":"%s · dia %d"%[Guide.SEASONS[e.season],e.day],"ticket":ticket,"voice":voice,"tip":tip}


func _choices() -> Array:
	match page:
		"route": return [["prev","Anterior"],["choose","Escolher"],["next","Próxima"]]
		"choose":
			if visits.is_empty(): return [["start","Visitar"],["route","Outras festas"],["leave","Encerrar"]]
			return [["files","Visitas"],["start","Novo passeio"],["route","Outras festas"]]
		"files": return [["older","Outra visita"],["visit","Escolher"],["choose","Voltar"]]
		"visit": return [["resume","Retomar"],["advance","Próxima edição"],["back","Voltar"]]
		"leave": return [["route","Voltar"],["close","Encerrar"]]
	return []


func _suggestion() -> int:
	return ACTION+1 if page in ["route","files"] else ACTION


func request_back() -> void:
	if not ended: _command("back")


func _command(cmd: String) -> void:
	note=""
	var action:=-1
	match cmd:
		"prev","next":
			action=ACTION if cmd=="prev" else ACTION+2
			index=posmod(index+(-1 if cmd=="prev" else 1),cards.size())
			_photo()
		"choose": _select()
		"route","visit","leave": page=cmd
		"files": page="visit" if visits.size()==1 else "files"
		"older":
			file=(file+1)%visits.size()
			action=ACTION
		"back":
			match page:
				"visit": page="choose" if visits.size()==1 else "files"
				"files": page="choose"
				"route": page="leave"
				_: page="route"
		"close": _leave(); return
		"start","advance","resume":
			_finish({"id":cards[index].id,"mode":cmd,"prior":0 if cmd=="start" else visits[file].number})
			return
	cue_requested.emit("post_paper")
	_refresh(action if action>=0 else _suggestion())


func _input(event: InputEvent) -> void:
	var viewport:=get_viewport()
	if consume(event) and is_instance_valid(viewport):
		viewport.set_input_as_handled()
