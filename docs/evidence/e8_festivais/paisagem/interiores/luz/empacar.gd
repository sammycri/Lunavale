extends SceneTree
const SHEET:="res://docs/evidence/e8_festivais/paisagem/interiores/luz/suportes.png"
const PICKS:=[Rect2i(92,55,370,639),Rect2i(655,43,317,648),Rect2i(1214,41,294,666),Rect2i(1757,35,286,679)]
const DIMENSIONS:=[Vector2i(21,36),Vector2i(17,35),Vector2i(17,37),Vector2i(16,38)]
func _initialize()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or not args[0].ends_with(".res"):quit(2);return
	var master:=Image.load_from_file(SHEET)
	if not master:quit(1);return
	var board:=Image.create_empty(96,80,false,Image.FORMAT_RGBA8)
	for i in PICKS.size():
		var sprite:=master.get_region(PICKS[i])
		var size:Vector2i=DIMENSIONS[i]
		sprite.resize(size.x,size.y,Image.INTERPOLATE_LANCZOS)
		var offset:=Vector2i(i*24+(24-size.x)/2,0)
		var count:=0
		for y in size.y:
			for x in size.x:
				var color:=sprite.get_pixel(x,y)
				var pane:=color.g-color.r>.017 and color.b>color.r and color.g>.43 and y>size.y*.49
				if color.a<.16:continue
				if pane:
					count+=1
					var lum:=color.g
					# Unlit glass picks up the timber and the sky. Its separate
					# lit projection retains the glass shapes and iron dividers.
					color=Color(.32+.16*lum,.37+.23*lum,.40+.23*lum,color.a)
					board.set_pixelv(offset+Vector2i(x,y+40),Color(1.,.69+.24*lum,.25+.46*lum,color.a))
				board.set_pixelv(offset+Vector2i(x,y),color)
		print(i," · ",count," panes")
	var tex:=ImageTexture.create_from_image(board)
	tex.resource_scene_unique_id="InteriorLanterns"
	quit(0 if ResourceSaver.save(tex,args[0],ResourceSaver.FLAG_COMPRESS)==OK else 1)

