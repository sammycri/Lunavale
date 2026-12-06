extends SceneTree
## Compose a native-resolution pair for each room from two in-engine galleries.
func _initialize()->void:
	var before:=OS.get_environment("LUNAVALE_E8_BEFORE")
	var after:=OS.get_environment("LUNAVALE_E8_AFTER")
	var dest:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if not before or not after or not dest:
		push_error("Indique os dois álbuns e o destino.")
		quit(2)
		return
	var report:Dictionary
	var raw:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(after.path_join("plantas.json")))
	var failed:=false
	for id:String in raw:
		if "shrine" in id:continue
		for time in ["dia","noite"]:
			var name:String=id+"-"+time+".png"
			var old:=Image.load_from_file(before.path_join(name))
			var new:=Image.load_from_file(after.path_join(name))
			if not old or not new or old.get_size()!=new.get_size():
				push_error("Captura incompatível de "+name)
				failed=true
				continue
			var border:=Rect2i()
			for line:Array in raw[id].floor.rooms:
				var room:=Rect2i(line[0],line[1],line[2],line[3])
				border=room if not border.has_area() else border.merge(room)
			border=border.grow_individual(14,113,14,19).intersection(Rect2i(Vector2i.ZERO,new.get_size()))
			var outname:String=id+"-"+time+".webp"
			var both:=Image.create_empty(border.size.x*2+12,border.size.y,false,Image.FORMAT_RGB8)
			both.fill(Color("152823"))
			old.convert(Image.FORMAT_RGB8)
			new.convert(Image.FORMAT_RGB8)
			both.blit_rect(old,border,Vector2i.ZERO)
			both.blit_rect(new,border,Vector2i(border.size.x+12,0))
			var file:=dest.path_join(outname)
			if both.save_webp(file,false)!=OK:
				push_error("Falha ao gravar "+file)
				failed=true
			report[outname]={"old":FileAccess.get_sha256(before.path_join(name)),"current":FileAccess.get_sha256(after.path_join(name)),"pair":FileAccess.get_sha256(file),"crop":[border.position.x,border.position.y,border.size.x,border.size.y]}
	var file:=FileAccess.open(dest.path_join("pares.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  "))
	file.close()
	print(report.size()," pares · antes à esquerda, depois à direita.")
	quit(1 if failed else 0)
