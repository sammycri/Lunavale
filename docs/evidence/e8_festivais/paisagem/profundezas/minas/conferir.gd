extends SceneTree
const Gear:=preload("res://scripts/landscape/depths/mines/fixtures.gd")
const Palette:=preload("res://scripts/landscape/depths/mines/materials.gd")
func _initialize()->void:
	var src:=OS.get_cmdline_user_args()
	if src.size()!=1:
		printerr("Expected the directory with newly packed resources")
		quit(2)
		return
	var bytes:=0
	for key:String in Gear.LAYERS+["machines"]:
		var before:=load(Gear.field(key))
		var after:=load(src[0].path_join(key+".res"))
		if before is Gear and after is Gear:
			if before.frames!=after.frames or not equal(before.texture,after.texture):
				printerr("Mismatched fittings")
				quit(1)
				return
			bytes+=before.texture.get_image().get_data_size()
		elif before is Palette and after is Palette:
			if not equal(before.inks,after.inks) or not equal(before.index,after.index):
				printerr("Mismatched material: ",key)
				quit(1)
				return
			bytes+=before.inks.get_image().get_data_size()+before.index.get_image().get_data_size()
		else:
			printerr("Invalid material: ",key)
			quit(1)
			return
	print("Seven equal resources, ",bytes," decoded bytes")
	quit(0)

func equal(left:Texture2D,right:Texture2D)->bool:
	return left.get_size()==right.get_size() and left.get_image().get_data()==right.get_image().get_data()

