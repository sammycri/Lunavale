extends SceneTree
## Side-by-side sheets using direct crops of captured in-game frames.
var output:String
var time:="dia"
var gallery:Array[Image]=[]
var keys:Array[String]=[]
var archives:Dictionary
var page:=1

func _initialize()->void:
	output=OS.get_environment("LUNAVALE_E8_OUTPUT")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--time="):time=arg.trim_prefix("--time=")
	var raw:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(output.path_join("plantas.json")))
	for id:String in raw:
		if "shrine" in id:continue
		var img:=Image.load_from_file(output.path_join(id+"-"+time+".png"))
		var border:=Rect2i()
		for line:Array in raw[id].floor.rooms:
			var room:=Rect2i(line[0],line[1],line[2],line[3])
			border=room if not border.has_area() else border.merge(room)
		border=border.grow_individual(14,113,14,19).intersection(Rect2i(Vector2i.ZERO,img.get_size()))
		var crop:=img.get_region(border)
		crop.save_png(output.path_join(id+"-"+time+"-recorte.png"))
		crop.convert(Image.FORMAT_RGBA8)
		gallery.append(crop)
		keys.append(id)
		if gallery.size()==4:flush()
	if not gallery.is_empty():flush()
	var index:=FileAccess.open(output.path_join("folhas.json"),FileAccess.WRITE)
	index.store_string(JSON.stringify(archives))
	index.close()
	quit()

func flush()->void:
	var cell:=Vector2i.ZERO
	for img in gallery:cell=cell.max(img.get_size())
	var sheet:=Image.create_empty(cell.x*2,cell.y*2,false,Image.FORMAT_RGBA8)
	sheet.fill(Color("152823"))
	var i:=0
	for img in gallery:
		var box:=Rect2i(Vector2i.ZERO,img.get_size())
		var origin:=Vector2i(i%2,floori(i/2.))*cell+(cell-img.get_size())/2
		sheet.blit_rect(img,box,origin)
		i+=1
	var path:=time+"-"+str(page)+".png"
	sheet.save_png(output.path_join(path))
	archives[path]=keys.duplicate()
	keys.clear()
	gallery.clear()
	page+=1
