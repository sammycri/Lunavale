extends "res://docs/evidence/e8_festivais/paisagem/casario/ver.gd"
## Real directional inputs at 60 updates/second. Same camera framing as a
## regular walk. Freeze the clock at a different hour for each pass.
var ticks := 0
var view := ""
var shot := 0
var minute := 405
var focus := Vector2(384,451)
var movie:FileAccess
var forge:Dictionary
var steps:=0
var trace:=[]

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile + "/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	scene = load(STUDY).new() if not "--release" in OS.get_cmdline_user_args() else load("res://scenes/release.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	game = root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	resize_to(PLAYER_VIEW)
	for pair:Array in [["amanhecer",405],["tarde",1044],["noite",1260]]:
		view=pair[0]
		current=view
		minute=int(pair[1])
		game.minutes=minute
		scene.set_region("town",focus,false)
		scene.hero=focus
		for prop:Dictionary in scene.world.props:
			if str(prop.get("visual_id",""))=="bento_workshop":
				forge=prop
		scene.update_camera(0.0,true)
		if "--movie" in OS.get_cmdline_user_args():
			movie=FileAccess.open(output.path_join(view+".rgb"),FileAccess.WRITE)
		await frames(18)
		save_picture(view+"-rua")
		await walk("move_right",67)
		await walk("move_up",50)
		await walk("move_left",66)
		await frames(12)
		check(float(forge.occlusion_alpha)<.4,"transparência traseira")
		save_picture(view+"-fundo")
		await walk("move_right",66)
		await walk("move_down",50)
		await walk("move_left",67)
		await frames(30)
		check(is_equal_approx(float(forge.occlusion_alpha),1.0),"fachada opaca no retorno")
		check(scene.hero.distance_to(focus)<5,"retorno fora da rota")
		save_picture(view+"-retorno")
		if movie:
			movie.close()
			movie=null
	var finish:=await Shutdown.shutdown(self,scene)
	check(finish.released,"falha no encerramento")
	var json:=FileAccess.open(output.path_join("percurso.json"),FileAccess.WRITE)
	json.store_string(JSON.stringify({"checks":checks,"steps":steps,"trace":trace,"errors":errors},"  ")+"\n")
	print("Rua da forja · ",steps," passos · ",checks," verificações")
	for failure in errors: push_error(failure)
	quit(0 if errors.is_empty() else 1)

func walk(action:String,count:int)->void:
	var start:Vector2=scene.hero
	Input.action_press(action)
	await frames(count)
	Input.action_release(action)
	steps+=count
	trace.append([view,action,roundi(scene.hero.x),roundi(scene.hero.y)])
	check(scene.hero.distance_to(start)>count*1.65,action+" interrompido em "+str(scene.hero))

func frames(count:int)->void:
	for k in count:
		ticks+=1
		game.minutes=minute
		scene._process(1.0/60)
		scene.ui.hud.hide()
		await process_frame
		await RenderingServer.frame_post_draw
		if movie and ticks%3==0:
			var im:=root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			movie.store_buffer(im.get_data())
