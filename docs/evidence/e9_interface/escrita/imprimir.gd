extends SceneTree
## Repack the original journal illustrations at the largest size we will draw.
## Do not put the high-resolution studies in the distribution.
const PATH:= "res://docs/evidence/e9_interface/escrita/originais/caderno%d.png"
const DEST:= "res://assets/art/interface/escrita"
const CELL:=100
func _initialize()->void:
	var atlas:=Image.create_empty(CELL*6,CELL*3,false,Image.FORMAT_RGBA8)
	for index:int in 3:
		var image:=Image.new()
		if image.load(PATH%(index+1))!=OK or image.get_size()!=Vector2i(1536,1024):
			printerr("Original inesperado ",index+1)
			quit(1);return
		image.convert(Image.FORMAT_RGBA8)
		for i:int in 6:
			var original:=image.get_region(Rect2i(512*(i%3),512*(i/3),512,512))
			original.resize(96,96,Image.INTERPOLATE_LANCZOS)
			original.fix_alpha_edges()
			atlas.blit_rect(original,Rect2i(Vector2i.ZERO,original.get_size()),Vector2i(i*CELL+2,index*CELL+2))
	DirAccess.make_dir_recursive_absolute(DEST)
	if atlas.save_png(DEST+"/capitulos.png")!=OK:quit(1);return
	var backgrounds:=Image.new()
	if backgrounds.load(PATH.get_base_dir()+"/lugares.png")!=OK or backgrounds.get_height()!=backgrounds.get_width():
		printerr("Falta a folha de retratos")
		quit(1);return
	backgrounds.convert(Image.FORMAT_RGB8)
	var end:=Image.create_empty(384,384,false,Image.FORMAT_RGB8)
	var edge:=backgrounds.get_width()/3
	for y:int in 3:
		for x:int in 3:
			var thumb:=backgrounds.get_region(Rect2i(x*edge+12,y*edge+12,edge-24,edge-24))
			thumb.resize(128,128,Image.INTERPOLATE_LANCZOS)
			end.blit_rect(thumb,Rect2i(0,0,128,128),Vector2i(x*128,y*128))
	if end.save_png(DEST+"/lugares.png")!=OK:quit(1);return
	var stamps:=Image.new()
	if stamps.load(PATH.get_base_dir()+"/carimbos.png")!=OK or stamps.get_height()!=stamps.get_width():
		printerr("Falta a folha de selos")
		quit(1);return
	stamps.convert(Image.FORMAT_RGBA8)
	end=Image.create_empty(138,138,false,Image.FORMAT_RGBA8)
	edge=stamps.get_width()/3
	for y:int in 3:
		for x:int in 3:
			var art:=stamps.get_region(Rect2i(x*edge,y*edge,edge,edge))
			art.resize(42,42,Image.INTERPOLATE_LANCZOS)
			art.fix_alpha_edges()
			end.blit_rect(art,Rect2i(0,0,42,42),Vector2i(x*46+2,y*46+2))
	if end.save_png(DEST+"/selos.png")!=OK:quit(1);return
	print("Dezoito ilustrações para o diário.")
	quit()
