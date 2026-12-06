extends SceneTree
## Print four panels from each original landscape sheet at native display size.
const SRC:="res://docs/evidence/e9_interface/atelier/originais/"
const DEST:="res://assets/art/interface/atelier/vistas/"
const W=410
const H=80
const PLACES=["farm","town","lake","forest","grove","marsh","stone","aurora","abyss","sanctuaries","dials","hearth","workshop","valley","shelter","finds","notes"]
func _initialize()->void:
	DirAccess.make_dir_recursive_absolute(DEST)
	var count:=0
	for place:String in PLACES:
		var src:=Image.new()
		var f:=SRC+"vista_"+place+".png"
		if not FileAccess.file_exists(f):continue
		if src.load(f)!=OK:quit(1);return
		src.convert(Image.FORMAT_RGB8)
		var dst:=Image.create_empty(W,4*H,false,Image.FORMAT_RGB8)
		var original:=src.get_size()
		if not original==Vector2i(1536,1024):printerr(original);quit(1);return
		var crop:=Vector2i(W,H)*3
		for row:int in 4:
			var region:=Rect2i((original.x-crop.x)/2,original.y*row/4+8,crop.x,crop.y)
			var leaf:=src.get_region(region)
			leaf.resize(W,H,Image.INTERPOLATE_LANCZOS)
			dst.blit_rect(leaf,Rect2i(0,0,W,H),Vector2i(0,row*H))
		if dst.save_png(DEST+place+".png")!=OK:quit(1);return
		count+=1
	print(count," cadernos.")
	quit()
