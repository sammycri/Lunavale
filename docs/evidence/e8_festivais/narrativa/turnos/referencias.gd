extends "res://docs/evidence/e8_festivais/narrativa/turnos/ensaio.gd"
func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or out.is_empty() or not photos:
		quit(2)
		return
	game=root.get_node("Game")
	var local:Node2D=load("res://scenes/release.tscn").instantiate()
	local.set_script(load(Candidate))
	root.add_child(local)
	scene=local
	scene.set_process(false)
	scene.ui.close()
	scene.started=true
	game.new_game()
	scene.set_up_new_progress()
	game.clovis=true
	scene.set_region("town",Vector2(128,556),false)
	scene.update_npcs(.01)
	for child:Node in scene.get_children():
		if child is CanvasItem or child is CanvasLayer:
			child.hide()
	scene.resident_stride.active.clear()
	var voices:Dictionary={}
	var residents:=Schedule.ACTORS.duplicate()
	residents["traditions"]={"celia":{}}
	for def:String in residents:
		for id:String in residents[def]:
			scene.model_id=id
			scene.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var image:=root.get_texture().get_image()
			image.save_png(out.path_join("ref_"+id+".png"))
			voices[id]=scene._portrait_clips.get(id,{}).keys()
	var f:=FileAccess.open(out.path_join("expressoes.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(voices," "))
	f.close()
	quit()
