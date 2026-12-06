extends SceneTree

const REGIONS:=["farm","town","forest","grove","lake","marsh","stone"]


func _initialize()->void:
	var folder:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	var sheet:=Image.create_empty(1000,1360,false,Image.FORMAT_RGB8)
	for i:int in range(REGIONS.size()):
		var id:=str(REGIONS[i])
		var path:=folder.path_join(id+"-600-mapa.png")
		if not FileAccess.file_exists(path):continue
		var img:=Image.load_from_file(path)
		img.convert(Image.FORMAT_RGB8)
		img.resize(500,340,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),Vector2i(500*(i%2),340*floori(i/2.)))
	sheet.save_png(folder.path_join("folha.png"))
	quit()
