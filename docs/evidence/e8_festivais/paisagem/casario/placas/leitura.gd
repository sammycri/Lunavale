extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Temporary exposure. By printing two different inks onto the face of
## every post, we see exactly which pixels the scenery hides in front.
var hidden:=0
var signs:Dictionary
func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2);return
	scene=load("res://docs/evidence/e8_festivais/paisagem/casario/placas/cena.gd").new()
	scene.save_directory="user://cobertura"
	root.add_child(scene)
	scene.set_process(false)
	scene.ui.close()
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.hide()
	scene.world.new_art=true
	for site:String in SITES:
		for s:int in 4:
			scene.world.labels.clear()
			game.day=54 if s==3 else 1+s*14
			game.minutes=720
			scene.set_region(site,SITES[site],false)
			scene.hero=Vector2(234,980)
			resize_to(Vector2i(scene.world.bounds))
			for tick in 3:
				scene._process(1./60.)
				await process_frame
				await RenderingServer.frame_post_draw
			var a:=await ink(Color("fa00d9"))
			var b:=await ink(Color("00f63e"))
			for key:String in scene.world.labels:
				signs[key]=true
				var row:Dictionary=scene.world.labels[key]
				var c:=Vector2i(row.center[0],row.center[1])
				var unpainted:=0
				for xx in range(-12,12):
					for yy in range(-5,6):
						var p:=c+Vector2i(xx,yy)
						var color_a:=a.get_pixelv(p)
						var color_b:=b.get_pixelv(p)
						if color_a.g+.21>color_b.g:unpainted+=1
				hidden+=unpainted
				if unpainted>0:errors.append("%s · %d · %d"%[key,s,unpainted])
				measurements.append({"key":key,"season":s,"covered":unpainted})
	var report:= {"checks":measurements.size(),"hidden_px":hidden,"samples":measurements,"signs":signs.size(),"errors":errors}
	var file:=FileAccess.open(output.path_join("visibilidade.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  "))
	print(measurements.size()," faces, ",hidden," pixels ocultos.")
	for err in errors:print(err)
	var end:=await Shutdown.shutdown(self,scene)
	quit(0 if end.released and errors.is_empty() and measurements.size()==204 else 1)

func ink(tint:Color)->Image:
	scene.world.plate_tint=tint
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()
