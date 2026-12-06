extends RefCounted
## Private correspondence. Page transitions are drafts until the visitor confirms.
## The campaign supplies access checks and an ordinary way back to the world.
const Texts = preload("res://scripts/festivals/letter_story.gd")
const Page = preload("res://scripts/festivals/letter_view.gd")
var _host: Node

func _init(host:Node) -> void:
	_host=host

func _past(day:int)->Dictionary:
	return Texts.history(Game.festival_letters(),day)

func _page(day:int, spec:Dictionary, options:Array[Dictionary], back:Callable,
		screen:String="festival_letter", error:String="")->void:
	spec["day"]=day
	spec["screen"]=screen
	spec["title"]={"festival_mail_diary":"Meu correio","festival_letter_echo":"Com dona Célia"}.get(screen,"Na mesa de escrever")
	if not error.is_empty():
		spec["error"]=error
	var view:=Page.new()
	view.present(_host.ui,spec,options,back,_host.preferences.values.reduced_effects)

func write(day:int,back:Callable)->void:
	if not _host._festival_at_desk(day):
		back.call()
		return
	var entry:=Game.festival_letter(day)
	if not entry.is_empty():
		report(day,entry.intent,back)
		return
	reason(day,back,0)

func reason(day:int,back:Callable,beat:int)->void:
	var opening:=Texts.reason(_past(day))
	if beat>=opening.size():
		choose(day,back)
		return
	_page(day,opening[beat],[
		{"label":"Pegar papel" if beat+1==opening.size() else "Lembrar da viagem", "action":reason.bind(day,back,beat+1),"primary":true},
		{"label":"Deixar para depois","action":back}],back)

func choose(day:int,back:Callable)->void:
	var past:=_past(day)
	_page(day,Texts.decision(),[
		{"label":Texts.words("arrived",past),"action":preview.bind(day,"arrived",back)},
		{"label":"Convidar para um café","action":preview.bind(day,"coffee",back)},
		{"label":"Guardar a folha","action":preview.bind(day,"kept",back)}],back)

func preview(day:int,intent:String,back:Callable,error:String="")->void:
	var edit:=choose.bind(day,back)
	if error.is_empty():
		_host.sfx("post_write")
	_page(day,Texts.preview(intent,_past(day)),[
		{"label":"Guardar no diário" if intent=="kept" else "Enviar para Célia","action":confirm.bind(day,intent,back),"primary":true},
		{"label":"Mudar o texto","action":edit}],edit,"festival_letter",error)

func confirm(day:int,intent:String,back:Callable)->void:
	if not _host._festival_at_desk(day):
		back.call()
		return
	var result:=Game.festival_write_letter(day,intent)
	if not result.success:
		preview(day,intent,back,result.message)
		return
	_host.sfx("post_drawer" if intent=="kept" else "post_letter")
	report(day,intent,back)

func report(day:int,intent:String,back:Callable)->void:
	var spec:=Texts.summary(intent,false,day,Game.day,_past(day))
	spec.line+=" Guardei a página em Meu correio, no diário." if intent!="kept" else " Posso reler em Meu correio."
	_page(day,spec,[{"label":"Voltar à praça","action":back}],back)

func diary(back:Callable,index:int=0)->void:
	var entries:=Game.festival_letters()
	if index<0 or index>=entries.size():
		back.call()
		return
	var entry:Dictionary=entries[index]
	var spec:=Texts.summary(entry.intent,entry.echo_seen,entry.day,Game.day,_past(entry.day))
	var actions:Array[Dictionary]=[]
	if index>0:
		actions.append({"label":"Mais recente","action":diary.bind(back,index-1)})
	if index<entries.size()-1:
		actions.append({"label":"Mais antiga","action":diary.bind(back,index+1)})
	actions.append({"label":"Voltar ao diário","action":back})
	_page(entry.day,spec,actions,back,"festival_mail_diary")

func greet(day:int)->String:
	var entry:=Game.festival_letter(day,"celia")
	return Texts.greeting(entry.get("intent",""),_past(day))

func hear(npc:Dictionary,day:int,back:Callable,beat:int=0,sugar:String="",error:String="")->void:
	var entry:=Game.festival_letter(day,"celia")
	if npc.get("id")!="celia" or day>=Game.day or entry.is_empty() or not _host._can_hand_in_to(npc):
		_host.ui.close()
		return
	var story:=Texts.echo(entry.intent,_past(day),sugar)
	if beat<0 or beat>=story.size():
		_host.ui.close()
		return
	if beat==1:
		_host.sfx("post_cups")
	if beat==2 and sugar in ["one","two"]:
		_host.sfx("post_two_spoons" if sugar=="two" else "post_spoon")
	var actions:Array[Dictionary]=[]
	if story[beat].get("choose",false):
		for answer:Dictionary in Texts.SUGAR:
			actions.append({"label":answer.answer,"action":hear.bind(npc,day,back,beat+1,answer.id)})
	elif beat+1==story.size():
		actions.append({"label":"Guardar lembrança","action":finish.bind(npc,day,back,beat,sugar)})
	else:
		actions.append({"label":"Continuar","action":hear.bind(npc,day,back,beat+1,sugar)})
	_page(day,story[beat],actions,back,"festival_letter_echo",error)

func finish(npc:Dictionary,day:int,back:Callable,beat:int,sugar:String)->void:
	if npc.get("id")!="celia" or not _host._can_hand_in_to(npc):
		_host.ui.close()
		return
	var result:=Game.festival_read_echo("post",day,"celia_letter")
	if not result.success:
		hear(npc,day,back,beat,sugar,result.message)
		return
	_host.ui.close()
