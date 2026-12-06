extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
func run()->void:
	var private_dir:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not private_dir or not OS.get_user_data_dir().replace("\\","/").begins_with(private_dir+"/") or not output:
		quit(2);return
	var cls:=load("res://docs/evidence/e8_festivais/paisagem/luz/campanha.gd") as Script
	if not cls or not cls.can_instantiate():quit(1);return
	scene=cls.new()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	var spots:={"posta":Vector2(588,511),"margem":Vector2(627,493),"largo":Vector2(761,548),"passo":Vector2(565,554),"casa":Vector2(376,399)}
	var meta:Dictionary
	for mark in spots:
		for minute in [487,1130,1240]:
			game.minutes=minute
			scene.set_region("town",spots[mark],false)
			await resize_to(PLAYER_VIEW)
			for i in 6:
				scene._process(1./60.)
				await process_frame
			var kit:Node=scene.lightkit
			var hero:Vector2=scene.hero
			var name:="%s-%d"%[mark,minute]
			for mode in ["old","new","floor"]:
				kit.residents.enabled=mode=="new"
				scene.hero=hero if mode!="floor" else Vector2(-500,-500)
				scene.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				await process_frame
				await RenderingServer.frame_post_draw
				var p:Vector2=scene.get_global_transform_with_canvas()*hero
				var region:=Rect2i((p-Vector2(84,103)).round(),Vector2i(168,156))
				var pic:=root.get_texture().get_image().get_region(region)
				pic.save_png(output.path_join(name+"-"+mode+".png"))
				if mode=="new":
					var f:Image=kit.view.get_texture().get_image()
					var wh:=Vector2(f.get_size())/Vector2(scene.world.bounds)
					var above:=Vector2(0,34)
					var face:float=f.get_pixelv(Vector2i((hero-above)*wh)).b
					var foot:float=f.get_pixelv(Vector2i(hero*wh)).b
					var bear:Vector3=kit.field.resident_bearing(hero,kit.night,kit.sun)
					meta[name]={"foot":[hero.x,hero.y],"mask":[84,103],"valid":scene.world.walkable(hero),
						"gain":kit.night,"body":str(kit.residents.last_port),"foot_light":foot,"face_light":face,"bearing":[bear.x,bear.y,bear.z]}
			scene.hero=hero
	var file:=FileAccess.open(output.path_join("meta.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(meta))
	file.close()
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)
