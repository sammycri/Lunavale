extends "res://docs/evidence/e8_festivais/base/paisagem.gd"

const Memories:=preload("res://scripts/landscape/rooms/memories.gd")
const School:=preload("res://scripts/e3_community_school.gd")
const Sketch:=preload("res://scripts/e3_davi_workshop.gd")
const STUDY := "res://docs/evidence/e8_festivais/paisagem/interiores/estudo.gd"
const SAMPLES:={
	School.AREA:["notes_recorded",School.FINISHED,Memories.SCHOOL,340],
	Sketch.AREA:["sketch_recorded",Sketch.DRAWING_FLAG,Memories.SKETCH,430],
	"clovis_workshop":["awakened","",Memories.GAUGE,30]
}

func run()->void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile + "/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	scene = load(STUDY).new() if "--pilot" in OS.get_cmdline_user_args() else load("res://scenes/release.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.save_directory="user://marcas_interiores"
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	var stats:Dictionary={}
	for place:String in SAMPLES:
		var fixture:Array=SAMPLES[place]
		var captures:Array[Image]
		var crop:=Rect2i(fixture[2])
		for state in [false,true]:
			if state:
				if fixture[1]=="":game.clovis=true
				else:game.set_flag(fixture[1])
			scene.set_region(place,Vector2(501,501),false)
			if not scene.world.interior_data.has("room_shell") or scene.world.interior_data.get(fixture[0])!=state:
				errors.append("Estado de casa "+place)
				continue
			resize_to(Vector2i(scene.world.interior_data.bounds))
			game.minutes=600
			scene.elapsed=0.0
			scene.sync_lighting()
			scene.update_camera(0.0,true)
			scene.ui.hud.hide()
			scene.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var image:=root.get_texture().get_image()
			var name:=place+("-depois" if state else "-antes")
			if not image or image.is_empty() or image.get_region(crop.grow(12)).save_png(output.path_join(name+".png"))!=OK:
				errors.append("Captura de "+place)
				continue
			captures.append(image.get_region(crop))
		if captures.size()!=2:continue
		var changes:=0
		for x in crop.size.x:
			for y in crop.size.y:
				var a:=captures[0].get_pixel(x,y)
				var b:=captures[1].get_pixel(x,y)
				if Vector3(a.r-b.r,a.g-b.g,a.b-b.b).length()>.16:changes+=1
		stats[place]=changes
		if changes<int(fixture[3]):errors.append("Marca pouco visível em "+place)
	for failure in errors:push_error(failure)
	print("Diferenças nas paredes: ",stats)
	var freed:=await Shutdown.shutdown(self,scene)
	quit(0 if freed.released and errors.is_empty() and stats.size()==3 else 1)
