extends "res://docs/evidence/e8_festivais/narrativa/correio/percurso.gd"

const cast:=["baltazar","amelia","teo","celia"]
var names:PackedStringArray
var strip:Image
var heights:Array[int]

func exercise()->void:
	setup()
	advance(601)
	scene.hero=Vector2(146,566)
	check(labels().is_empty(),"Sem nomes flutuantes ao chegar")
	await record("pessoas")
	check("primeiro coreto" in talk("amelia").line,"Amélia conhece a peça de Téo quando ele chega")
	var real:Vector2=scene.npc_states.teo.pos
	scene.npc_states.teo.pos+=Vector2(80,80)
	check("biscoito" in talk("amelia").line,"Amélia fala dos biscoitos enquanto Téo está a caminho")
	scene.npc_states.teo.pos=real
	check("Baltazar" in talk("teo").line,"Téo reconhece o carteiro presente")
	game.flags[scene.PostOffice.ACKNOWLEDGED]=true
	check("caixa do lago" in talk("baltazar").aside,"Carta de Gaspar contextualizada após a entrega")
	game.flags.erase(scene.PostOffice.ACKNOWLEDGED)
	game.flags[scene.School.FINISHED]=true
	check("nosso desenho" in talk("teo").aside,"Téo lembra a aula de desenho")
	game.flags.erase(scene.School.FINISHED)
	scene.hero=Vector2(130,504)
	check(labels().is_empty(),"Mesa tem sua própria seleção")
	check(scene.nearest.get("role")=="game","Mesa é o alvo ao centro")
	if screen:
		strip=Image.create_empty(64*6,72*4,false,Image.FORMAT_RGBA8)
	for id:String in cast:
		if id=="celia":
			advance(780)
			check("pano seco" in talk("amelia").line,"Amélia conhece a ajuda de Célia no turno da tarde")
			game.flags[scene.Story.HARVEST_REPORTED]=true
			check("nabos" in talk("celia").aside,"Célia lembra a primeira colheita")
			game.flags.erase(scene.Story.HARVEST_REPORTED)
		var foot:Vector2=scene.npc_states[id].pos
		scene.hero=foot+Vector2(0,41)
		check(id not in labels(),"Nome de "+id+" oculto a 41")
		scene.hero=foot+Vector2(0,15)
		check(labels()==PackedStringArray([id]),"Só "+id+" tem nome quando selecionado")
		check(scene.npc_name_outline(),"Nome com contorno na festa")
		await record("alvo_"+id)
		await keys.tap_key(KEY_E)
		check(labels().is_empty(),"Ocultar nome durante conversa com "+id)
		await button("Até mais")
		scene.hero=Vector2(146,566)
		labels()
		await strip_row(id)
	if screen:
		strip.resize(768,576,Image.INTERPOLATE_NEAREST)
		strip.save_png(output.path_join("gestos.png"))
	game.minutes=960
	scene.hero=scene.npc_states.celia.pos+Vector2(0,95)
	check("celia" in labels(),"Após encerramento vale proximidade usual")
	check(not scene.npc_name_outline(),"Traço usual após encerramento")
	game.minutes=710
	scene.set_region("farm",Vector2(178,555),false)
	check(scene.npc_name_visible("teo",scene.hero+Vector2(0,149)) and not scene.npc_name_outline(),"Outra região usa regra usual")
	set_regions_normal()
	check(scene.npc_name_visible("teo",scene.hero+Vector2(0,149)),"Outro dia usa regra usual")

func set_regions_normal()->void:
	game.day=5
	scene.set_region("town",Vector2(178,555),false)

func talk(id:String)->Dictionary:
	return scene.Residents.dialogue("post",id,scene._roster_context("post"))

func labels()->PackedStringArray:
	scene.find_nearest()
	names.clear()
	for npc:Dictionary in scene.available_npcs():
		if scene.npc_name_visible(npc.id,scene.npc_position(npc)):
			names.append(npc.id)
	return names

func record(name:String)->void:
	records.append({"name":name,"names":Array(names),"pos":[scene.hero.x,scene.hero.y],"target":str(scene.nearest.get("id",""))})
	if not screen:return
	await draw()
	root.get_texture().get_image().save_png(output.path_join(name+".png"))

func draw()->void:
	scene.update_camera(.016,true)
	scene.world.queue_redraw()
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw

func strip_row(id:String)->void:
	if not screen:return
	var rest:=3.3+float(id.hash()%30)*0.075
	var clip:Dictionary=scene.gestures.tea if id=="celia" else scene.resident_work.clips[id]
	var times:Array[float]=[.2]
	var cursor:=rest
	for f:Dictionary in clip.frames:
		if times.size()==5:break
		times.append(cursor+.025)
		cursor+=float(f.seconds)
	times.append(rest+float(clip.duration)+.15)
	var unique:Dictionary={}
	for i in times.size():
		scene.npc_states[id].idle_time=times[i]
		await draw()
		var foot:Vector2i=(scene.get_global_transform_with_canvas()*scene.npc_states[id].pos).round()
		var crop:=Rect2i(foot+Vector2i(-32,-61),Vector2i(64,72))
		var image:=root.get_texture().get_image().get_region(crop)
		image.convert(Image.FORMAT_RGBA8)
		unique[hash(image.get_data())]=true
		strip.blit_rect(image,Rect2i(Vector2i.ZERO,crop.size),Vector2i(64*i,72*cast.find(id)))
	check(unique.size()>=3,"Gesto com ao menos três quadros de "+id)
