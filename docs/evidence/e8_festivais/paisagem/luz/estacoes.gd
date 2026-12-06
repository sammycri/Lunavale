extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
const Days:={"clear":1,"rain":4,"wind":9,"snow":43}
const Periods:={"amanhecer":380,"manha":486,"meiodia":731,"entardecer":1091,"crepusculo":1150,"noite":1238}
const POINTS := {
	"town":Vector2(774,552), "farm":Vector2(784,482), "forest":Vector2(741,539),
	"grove":Vector2(743,478),"lake":Vector2(1114,670),"marsh":Vector2(1067,699),"stone":Vector2(967,447),
}
var shots:Dictionary
var last:=0

func start() -> bool:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):return false
	var args:=OS.get_cmdline_user_args()
	if "--public" in args:
		scene=load("res://scenes/release.tscn").instantiate()
	else:
		var cls:=load("res://docs/evidence/e8_festivais/paisagem/luz/campanha.gd") as Script
		if not cls or not cls.can_instantiate():return false
		scene=cls.new()
	scene.save_directory="user://lighting"
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hud.visible="--hud" in args
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	return true

func set_scene(region:String,at:Vector2,day:int,minute:int)->void:
	game.day=day
	game.minutes=minute
	scene.set_region(region,at,false)
	scene.hero=scene.world.nearest_walkable(at)
	scene.sync_lighting()
	if not scene.world.walkable(scene.hero):errors.append("Bad foot "+region)
	if not scene.lightkit.present:errors.append("Missing light "+region)
	await resize_to(PLAYER_VIEW)

func run()->void:
	if not start():quit(2);return
	var args:=OS.get_cmdline_user_args()
	var fast:="--day" in args
	var regions:PackedStringArray
	for arg in args:
		if arg in POINTS:regions.append(arg)
	if regions.is_empty():regions=PackedStringArray(POINTS.keys())
	for region:String in regions:
		var portals:Dictionary
		for cond:String in Days:
			if fast and cond!="clear":continue
			await set_scene(region,POINTS[region],Days[cond],478)
			var assets:Array=[]
			for raw:Dictionary in scene.world.props:
				if raw.has("settlement"):
					assets.append(raw.settlement.art)
					if raw.settlement.art in ["forge","abyss","aurora","house"]:
						portals[raw.settlement.art]=raw.pos
			if game.weather_kind()!=cond:errors.append("Bad weather "+region)
			for moment:String in Periods:
				if fast and not moment in ["manha","noite"]:continue
				if moment=="amanhecer" and cond!="clear":continue
				await shot("%s_%s_%s"%[region,cond,moment],Periods[moment],assets)
		if "--detail" in args:
			for site:String in portals:
				for moment:String in ["manha","noite"]:
					await set_scene(region,portals[site]+Vector2(28,46),1,Periods[moment])
					await shot("%s_clear_%s"%[site,moment],Periods[moment],[site])
	await result()

func shot(name:String,minute:int,assets:Array)->void:
	for i in 7:
		game.minutes=minute
		scene._process(1./60.)
		await process_frame
		await RenderingServer.frame_post_draw
	var sky:Node=scene.lightkit
	var source:=root.get_texture().get_image()
	if source.get_size()!=PLAYER_VIEW:errors.append("Resolution mismatch")
	if source.save_webp(output.path_join(name+".webp"),true,.93)!=OK:errors.append("Missing "+name)
	var at:Vector2=scene.hero
	var follow:Vector2=scene.camera.get_screen_center_position()
	shots[name]={"minute":minute,"day":game.day,"weather":game.weather_kind(),"foot":[at.x,at.y],"camera":[follow.x,follow.y],"sun":sky.sun,"night":sky.night,
		"cast":[sky.field.direction.x,sky.field.direction.y],"revision":sky.field.revision,"art":assets}

func result()->void:
	var file:=FileAccess.open(output.path_join("registro.json"),FileAccess.WRITE)
	if not file:quit(1);return
	file.store_string(JSON.stringify({"engine":Engine.get_version_info().string,"views":shots,"errors":errors})+"\n")
	file.close()
	var clean:=await Shutdown.shutdown(self,scene)
	for error in errors:push_error(error)
	print("Registradas %d vistas · %d erros"%[shots.size(),errors.size()])
	quit(0 if clean.released and errors.is_empty() else 1)
