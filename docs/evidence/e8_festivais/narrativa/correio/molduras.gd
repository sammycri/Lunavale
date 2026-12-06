extends "res://docs/evidence/e8_festivais/narrativa/correio/percurso.gd"

const Sizes = [Vector2i(480,270),Vector2i(568,304),Vector2i(820,320),Vector2i(960,540)]
var rows:Array[Dictionary]=[]
var pages:Array[Dictionary]=[]

func exercise()->void:
	setup()
	var years: Array[Dictionary]=[{},{"sent":true,"kept":false,"coffee_seen":true},{"kept":true}]
	for past:Dictionary in years:
		for start:Dictionary in ScriptText.reason(past):
			collect(start,["Lembrar da viagem","Deixar para depois"])
		collect(ScriptText.decision(),[ScriptText.words("arrived",past),"Convidar para um café","Guardar a folha"])
		for intent:String in ScriptText.INTENTS:
			collect(ScriptText.preview(intent,past),["Guardar no diário" if intent=="kept" else "Enviar para Célia","Mudar o texto"])
			for data:Array in [[false,4],[false,5],[true,5]]:
				var spec:=ScriptText.summary(intent,data[0],4,data[1],past)
				collect(spec,["Mais recente","Mais antiga","Voltar ao diário"])
				if data[1]==4:
					var report:=spec.duplicate()
					report.line+=" Guardei a página em Meu correio, no diário." if intent!="kept" else " Posso reler em Meu correio."
					collect(report,["Voltar à praça"])
			for sugar:Dictionary in ScriptText.SUGAR:
				for beat:Dictionary in ScriptText.echo(intent,past,sugar.id):
					collect(beat,ScriptText.SUGAR.map(func(s):return s.answer) if beat.get("choose",false) else ["Guardar lembrança"])
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	for dims:Vector2i in Sizes:
		root.size=dims
		await keys.settle()
		for large:bool in [false,true]:
			scene.ui.large_story_text=large
			var min_height:=999.0
			var bad:=0
			for i in range(pages.size()):
				var p:Dictionary=pages[i]
				var actions:Array[Dictionary]=[]
				for text:String in p.labels:
					actions.append({"label":text,"action":scene.ui.close})
				scene._private_letters._page(4,p.spec.duplicate(),actions,scene.ui.close)
				await keys.settle(2)
				var panel:Control=scene.ui.panel
				var scroll:ScrollContainer=panel.find_child("LetterPageScroll",true,false)
				var body:Label=panel.find_child("LetterText",true,false)
				var notes:Label=panel.find_child("Inscription",true,false)
				var art:Control=panel.find_child("LetterPicture",true,false)
				min_height=minf(min_height,art.size.y)
				var reason:=""
				if not scroll.get_global_rect().grow(.1).encloses(body.get_global_rect()):
					reason="Fala excede a moldura"
				if notes:
					var page:Rect2=art.paper_rect()
					if not page.grow(.1).encloses(notes.get_rect()):
						reason="Texto fora da folha"
					if not large and not art.get("_scripted"):
						reason="Falta caligrafia"
				for button:Button in panel.find_children("*","Button",true,false):
					if not panel.get_global_rect().grow(.1).encloses(button.get_global_rect()) or button.size.y<36:
						reason="Botão fora do quadro"
				if not reason.is_empty():
					bad+=1
					errors.append("%dx%d • %s • %s • %s"%[dims.x,dims.y,str(large),p.spec.line,reason])
			check(bad==0,"%s • %d páginas em fonte %s"%[str(dims),pages.size(),"ampliada" if large else "usual"])
			records.append({"size":[dims.x,dims.y],"large":large,"cases":pages.size(),"bad":bad,"image_height":min_height})
			scene.ui.close()
	print("Molduras • %d combinações"%[Sizes.size()*2*pages.size()])

func collect(spec:Dictionary,labels:Array)->void:
	var p:={"spec":spec,"labels":labels}
	if p not in pages:
		pages.append(p)
