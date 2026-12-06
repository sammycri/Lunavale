extends SceneTree

const Chamber := preload("res://scripts/landscape/depths/chamber.gd")

func _initialize() -> void:
	var dest:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if not dest.is_absolute_path():
		quit(2)
		return
	for place:String in Chamber.PLACES:
		var key:=dest.path_join(place)
		var plate:=Image.load_from_file(key+".png")
		var paints:=Image.load_from_file(key+"_paints.png")
		plate.convert(Image.FORMAT_RG8)
		var sprites:=Image.load_from_file(key+"_sheet.png")
		var map:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(key+".json"))
		var data:=Chamber.new()
		data.place=place
		data.mural=ImageTexture.create_from_image(plate)
		data.paints=ImageTexture.create_from_image(paints)
		data.sprites=ImageTexture.create_from_image(sprites)
		for id:String in map:
			var cell:Array=map[id]
			data.cuts[id]=Rect2(cell[0],cell[1],cell[2],cell[3])
		var path:=key+".res"
		if ResourceSaver.save(data,path,ResourceSaver.FLAG_COMPRESS)!=OK:
			quit(1)
			return
		var back:=load(path) as Chamber
		if back==null or not back.fits(place,Vector2(1024,704)) or back.cuts!=data.cuts:
			quit(1)
			return
		if paints.get_data()!=back.paints.get_image().get_data() or plate.get_data()!=back.mural.get_image().get_data() or sprites.get_data()!=back.sprites.get_image().get_data():
			quit(1)
			return
		print(place," ",FileAccess.get_size(path))
	quit(0)
