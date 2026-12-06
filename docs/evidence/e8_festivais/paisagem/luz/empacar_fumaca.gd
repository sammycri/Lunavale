extends SceneTree
func _initialize()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=2:
		quit(2)
		return
	for key in ["billow","embers"]:
		var image:=Image.load_from_file(args[0].path_join(key+".png"))
		if not image:quit(1);return
		var layer:=ImageTexture.create_from_image(image)
		image.resource_scene_unique_id="Warmth_"+key
		layer.resource_scene_unique_id="Air_"+key
		if ResourceSaver.save(layer,args[1].path_join(key+".res"),ResourceSaver.FLAG_COMPRESS)!=OK:
			quit(1);return
	quit()
