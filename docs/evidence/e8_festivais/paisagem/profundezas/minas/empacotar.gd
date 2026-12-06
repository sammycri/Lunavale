extends SceneTree
const Palette:=preload("res://scripts/landscape/depths/mines/materials.gd")
const F:=preload("res://scripts/landscape/depths/mines/fixtures.gd")

func _initialize()->void:
	var dest:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if not dest.is_absolute_path():
		quit(2)
		return
	for layer:String in F.LAYERS:
		var src:=Image.load_from_file(dest.path_join(layer+"_codes.png"))
		var paints:=Image.load_from_file(dest.path_join(layer+"_inks.png"))
		src.convert(Image.FORMAT_R8)
		var pattern:=Palette.new()
		pattern.index=ImageTexture.create_from_image(src)
		pattern.inks=ImageTexture.create_from_image(paints)
		var file:=dest.path_join(layer+".res")
		if not src or ResourceSaver.save(pattern,file,ResourceSaver.FLAG_COMPRESS)!=OK:
			quit(1)
			return
		var result:=load(file) as Palette
		if not result or not result.valid() or result.index.get_image().get_data()!=src.get_data() or result.inks.get_image().get_data()!=paints.get_data():
			quit(1)
			return
		print(layer," ",FileAccess.get_size(file))
	var src:=Image.load_from_file(dest.path_join("machines.png"))
	var cut:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(dest.path_join("cuts.json")))
	var table:=F.new()
	table.texture=ImageTexture.create_from_image(src)
	for name:String in cut:
		var a:Array=cut[name]
		table.frames[name]=Rect2(a[0],a[1],a[2],a[3])
	var path:=dest.path_join("machines.res")
	if ResourceSaver.save(table,path,ResourceSaver.FLAG_COMPRESS)!=OK:
		quit(1)
		return
	var copy:=load(path) as F
	if not copy or copy.frames!=table.frames or copy.texture.get_image().get_data()!=src.get_data():
		quit(1)
		return
	print("machines ",FileAccess.get_size(path))
	quit(0)
