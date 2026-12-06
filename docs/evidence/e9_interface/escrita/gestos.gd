extends "res://docs/evidence/e9_interface/escrita/abrir.gd"
const Session=preload("res://docs/evidence/e9_interface/escrita/sessao.gd")
const Animated=preload("res://scripts/dialogue_portrait.gd")
var register:=PackedStringArray()
var clips:=0
var generated:=0
var themes:Dictionary
var faces:Dictionary
var actors_seen:=0
var still:Array[Dictionary]=[]

func check_all()->void:
	app=Session.attach(self)
	if not app:return
	game=root.get_node("Game")
	ui=app.ui
	for preset:Array in PRESETS:
		tag=preset[0]
		screenshot=DisplayServer.get_name()!="headless"
		await setup(preset)
		await gestures()
		await framing()
		print(tag," · ",checks)
	confirm(generated==PRESETS.size()*Content.NPCS.size() and clips>0 and actors_seen==PRESETS.size()*2,"Cobertura prevista")
	var end:=await Shutdown.shutdown(self,app)
	confirm(end.released,"Liberação")
	var f:=FileAccess.open(output.path_join("gestos.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"issues":issues,"counts":defects,"checks":checks,"pages":snapshots,"gestures":clips,"generated_busts":generated,"sum_frames":frames,
		"sequences":register,"per_actor":themes,"distinct_busts":faces.size(),"anchor_changes":actors_seen}))
	f.close()
	for issue:String in issues:printerr(issue)
	print("PASS gestos" if issues.is_empty() else "FAIL gestos")
	quit(0 if issues.is_empty() else 1)

func choices(count_:int)->Array[Dictionary]:
	var result:Array[Dictionary]=[{"label":"Continuar","callback":ui.close}]
	for text:String in ["Ver mercadorias e serviços","Perguntar por pedidos","Oferecer presente","Gostos e lembranças"].slice(0,maxi(0,count_-2)):
		result.append({"label":text,"callback":ui.close})
	result.append({"label":"Até logo","callback":ui.close})
	return result

func gestures()->void:
	var i:=0
	for npc:Dictionary in Content.NPCS:
		var actor:String=npc.id
		var gestures_:Dictionary=app._portrait_clips.get(actor,{})
		if actor=="celia":gestures_={"berry":true,"seedling":true}
		themes[actor]=gestures_.size()
		var text:=str(npc.lines[0])
		var count_:=2 if i%3==0 else 4 if i%3==1 else 6
		i+=1
		ui.quiet_portraits=false
		start("still")
		ui.show_village_line(npc.name,null,text,choices(count_),still,actor)
		await inspect("rosto-"+actor,tag=="normal")
		generated+=1
		var portrait:=ui.panel.find_child("VillagePortrait",true,false) as TextureRect
		confirm(is_instance_valid(portrait) and portrait.texture==Photo.bust(actor),"Retrato estático correto")
		var face:=portrait.texture as AtlasTexture
		confirm(face and face.region.has_area() and face.atlas==Photo.FACES,"Recorte da folha de moradores")
		if face:
			confirm(faces.get(face.region,actor)==actor,"Rosto separado dos demais")
			faces[face.region]=actor
		if tag not in ["normal","segura"]:continue
		for pose:String in gestures_:
			var key:=actor+"-"+pose
			if key not in register:register.append(key)
			var seq:Array[Dictionary]=app.village_portrait_frames(actor,pose)
			confirm(not seq.is_empty(),"Gesto catalogado")
			if seq.is_empty():continue
			var end:Texture2D=seq.back().texture
			for reduce:bool in [false,true]:
				app.change_preference("reduced_effects",reduce)
				start("pose")
				ui.show_village_line(npc.name,null,text,choices(count_),seq,actor)
				var shown:=ui.panel.find_child("VillagePortrait",true,false) as Animated
				confirm(shown!=null,"Gesto do interlocutor")
				if not shown:continue
				if reduce:
					confirm(shown.texture==end and not shown.is_processing(),"Movimento reduzido fica na pose final")
				else:
					var buffer:=0.0
					confirm(shown.texture==seq[0].texture,"Quadro inicial")
					for n:int in seq.size():
						confirm(shown.texture==seq[n].texture and shown.frame_index==n,"Ordem e textura dos quadros")
						shown._process(seq[n].seconds)
					confirm(shown.texture==end and not shown.is_processing(),"Gesto se estabiliza após a fala")
				clips+=1
				await inspect("gesto-"+key+("-quieto" if reduce else ""))

func framing()->void:
	var bounds:=ui.safe_ui_rect() as Rect2
	var pivot:=bounds.position+Vector2(bounds.size.x*0.5,8)
	var a:=Rect2(pivot-Vector2(8,0),Vector2(16,15))
	for lower:bool in [true,false]:
		var body_:Rect2=a
		if lower:body_.position.y=bounds.end.y-37
		ui._actor_on_screen=body_
		start("position")
		ui.show_village_line("Célia",null,"Já abriu a janela?",choices(2),still,"celia")
		await inspect("acima" if lower else "abaixo",tag=="normal")
		confirm(not ui.panel.get_global_rect().intersects(body_),"A moldura se afasta do corpo quando há espaço")
		actors_seen+=1
