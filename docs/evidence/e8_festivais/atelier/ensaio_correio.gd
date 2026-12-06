extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## BL-106 visual blocking. The proposed exterior sprites are added only to
## this disposable campaign instance. No interactions or NPCs are simulated
## for the proposed event. The rain, frame and protagonist are from release.
const CELL:=Vector2(160,144)
const FEET:=Vector2(80,138)
const MAIN:=Vector2(128,496)
const MARKET:=Vector2(272,512)

func run() -> void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		push_error("Forneça um perfil isolado e saída gráfica.")
		quit(2)
		return
	var image:=Image.load_from_file(output.path_join("post_world.png"))
	if image==null:
		quit(3)
		return
	var sheet:=ImageTexture.create_from_image(image)
	scene=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://e8_avaliacao"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hud.show()
	game.day=4
	game.minutes=610
	scene.set_region("town",Vector2(96,544),false)
	resize_to(Vector2i(960,540))
	for idx in range(2):
		var sprite:=AtlasTexture.new()
		sprite.atlas=sheet
		sprite.region=Rect2(idx*CELL.x,0,CELL.x,CELL.y)
		var key:="e8_layout_"+str(idx)
		var foot:=MAIN if idx==0 else MARKET
		scene.art.frames[key]=sprite
		scene.world.props.append({"asset":key,"pos":foot+Vector2(0,CELL.y-FEET.y),"size":CELL,"sort_y":foot.y,"footprints":[],"tint":Color.WHITE})
	for f: Dictionary in [{"id":"chegada","at":Vector2(96,544)},{"id":"carta","at":MAIN+Vector2(0,21)},
			{"id":"corredor","at":Vector2(242,493)},{"id":"banca","at":MARKET+Vector2(0,26)}]:
		scene.hero=f.at
		scene.update_camera(0.0,true)
		for _i in 12:
			scene._process(1.0/60)
			await process_frame
			await RenderingServer.frame_post_draw
		print(scene.world.region, " ",game.day," ",game.weather_kind()," ",scene.started," ",scene.ui.modal)
		save_picture(f.id)
	var teardown:=await Shutdown.shutdown(self,scene)
	quit(0 if teardown.released and errors.is_empty() else 1)
