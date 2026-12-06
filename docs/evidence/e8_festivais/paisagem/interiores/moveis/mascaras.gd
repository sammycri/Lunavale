extends SceneTree
const Asset:=preload("res://scripts/landscape/rooms/furniture/mattes.gd")
const Files:=preload("res://scripts/landscape/rooms/furniture/atlas.gd")
const Output:="res://assets/art/landscape/rooms/furniture/mattes.res"

func _initialize()->void:
	var masks:=Asset.new()
	for set_name:String in Files.SHEETS:
		var path:String=Files.SHEETS[set_name].path
		var image:=Image.load_from_file(ProjectSettings.globalize_path(path))
		var stride:=image.get_width()
		var bits:=PackedByteArray()
		bits.resize((stride*image.get_height()+7)>>3)
		for y in image.get_height():
			for x in image.get_width():
				if not image.get_pixel(x,y).a:continue
				var i:=y*stride+x
				bits[i>>3]|=1<<(i&7)
		masks.sets[path]={"width":stride,"bits":bits}
	var status:=ResourceSaver.save(masks,Output,ResourceSaver.FLAG_COMPRESS)
	print(masks.sets.size()," máscaras de móveis gravadas, código ",status)
	quit(0 if status==OK else 1)
