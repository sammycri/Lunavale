extends "res://docs/evidence/e8_festivais/base/paisagem.gd"

func run()->void:
	var private_dir:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not private_dir or not OS.get_user_data_dir().replace("\\","/").begins_with(private_dir+"/") or not output:
		quit(2)
		return
	var args:=OS.get_cmdline_user_args()
	var script:Script=load("res://docs/evidence/e8_festivais/paisagem/vegetacao/ensaio/percurso.gd")
	for arg in args:
		if arg.begins_with("--candidate="):script=preload("candidata.gd").source(arg.trim_prefix("--candidate="))
	if not script or not script.can_instantiate():
		quit(1)
		return
	scene=script.new()
	scene.save_directory="user://e8_foliage_view"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	var regions:=PackedStringArray(["town"])
	var minutes:Array=[600,1080,1260]
	var prefix:=""
	for arg in args:
		if arg.begins_with("--day="):
			game.day=clampi(int(arg.trim_prefix("--day=")),1,112)
			prefix="d"+str(game.day)+"-"
		if arg.begins_with("--minute="):minutes=[int(arg.trim_prefix("--minute="))]
		if arg.begins_with("--level="):game.house_level=clampi(int(arg.trim_prefix("--level=")),0,2)
		if arg.begins_with("--sites="):regions=arg.trim_prefix("--sites=").split(",")
	var layouts:Dictionary
	for region in regions:
		game.minutes=600
		scene.set_region(region,SITES[region],false)
		var plants: Array
		var all_plants:Array=scene.world.props.duplicate()
		if "garden" in scene.world:all_plants.append_array(scene.world.garden.skirts)
		for obj:Dictionary in all_plants:
			if obj.has("plant_kind"):
				plants.append({"name":str(obj.plant_kind),"group":str(obj.get("flora_group","kept")),
					"pos":[obj.pos.x,obj.pos.y],"solid":not obj.get("footprints",[]).is_empty()})
		layouts[region]=plants
		if DisplayServer.get_name()=="headless":continue
		for minute in minutes:
			for full in [true,false]:
				var dims:=Vector2i(scene.world.bounds) if full else Vector2i(960,540)
				await resize_to(dims)
				for tick in 30:
					game.minutes=minute
					scene._process(1.0/60.0)
					await process_frame
				await RenderingServer.frame_post_draw
				var img:=root.get_texture().get_image()
				var suffix:="-mapa" if full else ""
				img.save_png(output.path_join(prefix+"%s-%d%s.png"%[region,minute,suffix]))
		print(region," · ",plants.size()," plantas")
	var f:=FileAccess.open(output.path_join("arranjos.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(layouts))
	f.close()
	scene.queue_free()
	await process_frame
	quit()


