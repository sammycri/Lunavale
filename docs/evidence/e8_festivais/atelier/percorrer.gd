extends "res://docs/evidence/e8_festivais/atelier/caminhada.gd"

## Real movement, drawing and collisions of the release scene. Fixed visitor
## positions, a prepared previous gift and the clock at 1 minute to opening
## provide the same weather and view for before/after art comparisons.
const Calendar=preload("res://scripts/festivals/catalog.gd")
const Trial=preload("res://tests/fixtures/festival_trial.gd")
const Rewards:={
	"post":{"score":100,"distinction":true,"work":{"stamp":"boat","clean":6,"returned":false}},
	"linen":{"score":100,"distinction":true,"work":{"motifs":[0,1],"cells":[2,4]}},
	"boats":{"score":75,"distinction":false,"work":{"gates":13,"wake":[-42,-9,-18,50],"grounded":2,"course":0}},
	"stones":{"score":75,"distinction":false,"work":{"echo":3,"notes":[1,3,0,2]}},
	"broth":{"score":100,"distinction":true,"work":{"exact":3,"vessel":1,"level":3,"topping":2}},
}
const Routes:={
	"post":[Vector2(65,554),Vector2(120,516),55,Vector2(211,524),Vector2(211,452),
		Vector2(135,465),"costas",22,Vector2(188,405),Vector2(197,315),"obra",33,
		Vector2(212,394),Vector2(209,533),Vector2(270,532),"banca",35],
	"linen":[Vector2(525,748),Vector2(622,728),62,Vector2(534,722),Vector2(542,667),Vector2(593,672),
		"costas",22,Vector2(717,665),Vector2(736,642),Vector2(748,705),"obra",83,
		Vector2(779,732),Vector2(835,721),Vector2(878,645),"banca",33],
	"boats":[Vector2(1063,583),Vector2(1154,554),55,Vector2(1096,552),
		Vector2(1093,495),Vector2(1176,502),"costas",30,Vector2(1235,517),
		Vector2(1205,554),"obra",235,Vector2(1124,566),Vector2(1080,609),Vector2(1001,632),"banca",32],
	"stones":[Vector2(785,894),Vector2(869,865),58,Vector2(790,871),Vector2(787,823),
		Vector2(856,819),"costas",20,Vector2(934,802),Vector2(936,872),
		Vector2(993,852),"banca",76,Vector2(972,895),Vector2(960,950),
		Vector2(935,956),"obra",50],
	"broth":[Vector2(875,642),Vector2(784,629),90,Vector2(713,633),Vector2(713,578),
		Vector2(780,579),"costas",20,Vector2(854,576),Vector2(848,683),
		Vector2(815,694),"obra",68,Vector2(728,709),Vector2(654,685),
		Vector2(650,675),"banca",44],
}
var selected:String
var section:=0
var opening:=0.0
var targets:=[]


func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	var args:=OS.get_cmdline_user_args()
	if args.is_empty() or args[0] not in Routes or not Trial.from_args() or args[0] not in Calendar.ids():
		printerr("Selecione uma festa disponível no calendário desta versão.")
		quit(2)
		return
	selected=args[0]
	var event:=Calendar.get_event(selected)
	var parts:Array=Routes[selected]
	out=FileAccess.open(output.path_join("rgb.bin"),FileAccess.WRITE)
	if not out:quit(2);return
	scene=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://e8_film"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	scene.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	for n in range(1,Calendar.date_in_year(event)):game.sleep_day()
	game.minutes=event.opens
	scene.set_region(event.region,event.game_pos+Vector2(0,22),false)
	var receipt:Dictionary=game.festival_record(selected,game.day,Rewards[selected],true)
	if not game.festival_display(selected).get("has_keepsake",false):
		why.append("Falha ao preparar a obra "+str(receipt))
	for n in Calendar.YEAR_DAYS:game.sleep_day()
	opening=event.opens
	game.minutes=opening-1
	scene.set_region(event.region,parts[0],false)
	# A day change queues the morning notice. This particular film
	# starts in the afternoon of a prepared date, well after the toast.
	scene.ui.toast_timer=0.0
	scene.ui.toast_label.hide()
	resize_to(Vector2i(640,360))
	for _i in 10:
		game.minutes=opening-1
		scene._process(DT)
		await process_frame
		await RenderingServer.frame_post_draw
	for seq:Variant in parts.slice(1):
		if not why.is_empty():break
		section+=1
		if seq is Vector2:
			await walk("passagem "+str(section),seq)
		elif seq is int:
			await hold(segment,seq)
		elif seq is String:
			segment=seq
			var target:Dictionary=scene.nearest
			targets.append({"moment":seq,"frame":frames,"role":target.get("role",""),"action":target.get("label","")})
			if seq=="obra" and target.get("role")!="shelf":why.append("Fora de alcance da obra · "+str(target))
			if seq=="banca" and target.get("role")!="stall":why.append("Fora de alcance da banca · "+str(target))
	set_motion([])
	out.close()
	if min_alpha>.45:why.append("Visita não passou atrás da arte")
	if roof_samples.size()<12:why.append("Abertura instantânea")
	var report:={"width":width,"height":height,"fps":30,"frames":frames,"trace":trace,"failures":why,
		"occasion":selected,"routing":"steered inputs after placing a previous gift and initial position",
		"targets":targets,"roof_steps":roof_samples.size(),"min_alpha":min_alpha,"source":"release.tscn",
		"calendar":"preview" if not Calendar._trial.is_empty() else "normal",
		"day":game.day,"seed":game.world_seed,"weather":game.weather_kind()}
	var f:=FileAccess.open(output.path_join("caminhada.json"),FileAccess.WRITE)
	if f:f.store_string(JSON.stringify(report," ")+"\n")
	print(selected," · ",frames," quadros · ",why)
	var shut:=await Shutdown.shutdown(self,scene)
	quit(0 if why.is_empty() and shut.released else 1)


func step()->void:
	tick+=1
	if tick<=36:game.minutes=opening-1
	if tick==57:game.minutes=opening
	scene._process(DT)
	await process_frame
	await RenderingServer.frame_post_draw
	if tick%2:return
	var feet:Vector2=scene.get_global_transform_with_canvas()*scene.hero
	var box:=Rect2(feet-Vector2(12,46),Vector2(24,47))
	if not root.get_visible_rect().encloses(box):
		why.append("Câmera perdeu o protagonista · "+str(box))
	var stage=scene.world.festival_stage
	var alpha:Dictionary=stage._opacity
	min_alpha=minf(min_alpha,float(alpha.get("game",1.0)))
	roof_samples[roundi(stage._roof*60)]=true
	var image:=root.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	if frames==0:
		width=image.get_width()
		height=image.get_height()
	out.store_buffer(image.get_data())
	if frames%10==0:
		var hero:Vector2=scene.hero
		trace.append({"at":[hero.x,hero.y],"minute":game.minutes,"frame":frames,"step":segment,
			"raised":stage._roof,"visible":alpha.get("game",1.0),"target":scene.nearest.get("role",scene.nearest.get("kind",""))})
	frames+=1
