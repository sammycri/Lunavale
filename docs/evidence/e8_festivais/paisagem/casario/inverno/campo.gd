extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
const SeasonWeather=preload("res://scripts/vale_weather.gd")
const Coat=preload("res://scripts/landscape/settlement/winter/season.gd")
const Before="res://docs/evidence/e8_festivais/paisagem/casario/inverno/anterior.gd"
var old:=false
var checks:=0
var observed:Dictionary
var layers:PackedStringArray

func check(ok:bool,why:String)->void:
	checks+=1
	if not ok:errors.append(why)

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	old="--antes" in OS.get_cmdline_user_args()
	checks=0
	var atlas:=0
	for path:String in Coat.Cover.SHEETS:
		var sheet:=load(path) as Texture2D
		check(sheet!=null,"Arquivo ausente")
		atlas+=sheet.get_width()*sheet.get_height()*4
	check(Coat.Cover.COATS.size()==40,"Ausência de cobertura")
	check(atlas<=4*1024*1024,"Mais de 4 MiB de textura")
	for day:int in range(1,1121):
		var onset:=Coat.amount(day,0.)
		var sunset:=Coat.amount(day,1000.)
		check(onset>=0 and onset<=1 and sunset>=0 and sunset<=1,"Faixa inválida")
		if posmod(day-1,56)<42:
			check(onset==0 and sunset==0,"Neve fora do inverno")
			continue
		var snowing:=SeasonWeather.kind_for_day(day)=="snow"
		if posmod(day-1,56)>42:
			check(onset==Coat.amount(day-1,1440.),"Descontinuidade na virada do dia")
		check(sunset>=onset if snowing else sunset<=maxf(onset,.06),"Não condiz com o tempo")
		var value:=Coat.amount(day,680.)
		Coat.amount(day+56,640.)
		check(value==Coat.amount(day,680.),"Acumulação depende da ordem das visitas")
	scene=load(Before).new() if old else load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://gelo"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	game.world_seed=18377
	game.pet=true
	scene.started=true
	scene.ui.close()
	if scene.get("approach"):scene.approach.enabled=false
	for region:String in SITES:
		await view(region,region)
	for level in [1,2]:
		game.house_level=level
		await view("farm","farm"+str(level))
	for source:String in Coat.Cover.COATS:
		check(observed.has(source),"Ausente "+source)
	var size:=0
	for path:String in SeasonWeather._frosted:
		var tex:=SeasonWeather._frosted[path] as Texture2D
		if tex and path.begins_with("res://assets/art/landscape/settlement/"):
			size+=tex.get_width()*tex.get_height()*4
			layers.append(path)
	if not old:check(size==0,"Material antigo mantido na memória")
	var info:={"checks":checks,"errors":errors,"old":old,"retained":size,"atlas":atlas,
		"coverage":observed.keys(),"first":measurements,"gpu":RenderingServer.get_video_adapter_name(),"layers":layers}
	var file:=FileAccess.open(output.path_join("neve.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(info,"  "))
	file.close()
	var r:=await Shutdown.shutdown(self,scene)
	print(checks," verificações, ",errors.size()," falhas, ",size," bytes em telhados processados no jogo")
	for failure in errors:push_error(failure)
	quit(0 if errors.is_empty() and r.released else 1)

func view(region:String,name_:String)->void:
	game.day=47
	game.minutes=701
	scene.set_region(region,SITES[region],false)
	scene.ui.hud.hide()
	scene.elapsed=6.
	scene.sync_lighting()
	resize_to(Vector2i(scene.world.bounds))
	for obj:Dictionary in scene.world.props:
		if obj.has("settlement"):observed[obj.settlement.art]=true
	for pair:Array in [["dia",701],["noite",1260]]:
		game.minutes=pair[1]
		scene.sync_lighting()
		var t:=Time.get_ticks_usec()
		scene.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		if pair[0]=="dia": measurements.append({"name":name_,"first":Time.get_ticks_usec()-t})
		scene.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		save_picture(name_+"-"+pair[0])
	if name_!="farm":return
	resize_to(PLAYER_VIEW)
	for pt in [Vector2(814,490),Vector2(823,355)]:
		scene.hero=pt
		scene.update_occlusion(1.)
		scene.update_camera(0.,true)
		for day:int in [3,43,44,47,48,49]:
			game.day=day
			game.minutes=750.
			scene.sync_lighting()
			scene.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			save_picture(("frente" if pt.y>410 else "fundo")+str(day))
