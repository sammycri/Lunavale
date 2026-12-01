extends SceneTree
class Sheet extends Node2D:
	var direction: String
	var images: Array[Texture2D]=[]
	var detail := -1
	var tracks: Dictionary={}
	func draw_socket(frame: int, origin: Vector2, scale_factor: float) -> void:
		if not tracks.has(direction) or frame>=tracks[direction].size(): return
		var socket: Dictionary=tracks[direction][frame]
		var at:=origin+Vector2(socket.hand[0],socket.hand[1])*scale_factor
		var tip:=Vector2(sin(float(socket.hand_angle)),-cos(float(socket.hand_angle)))
		var color:=Color("ffa952") if socket.equipment_behind else Color("c382fa")
		draw_line(at,at+tip*18*scale_factor,color,2)
		draw_circle(at,3.5,Color("efffff"),false,1)
	func _draw() -> void:
		draw_rect(Rect2(0,0,1200,1240),Color("152821"))
		var font:=ThemeDB.fallback_font
		if detail>=0:
			draw_string(font,Vector2(40,28),direction+" / frame "+str(detail),HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("efdba6"))
			var native_size:=images[detail].get_size()
			draw_texture_rect(images[detail],Rect2(Vector2(40,60),native_size*10),false)
			for coordinate in range(0,86,5):
				draw_line(Vector2(40+coordinate*10,60),Vector2(40+coordinate*10,60+native_size.y*10),Color(0.8,0.9,0.8,0.11),1)
				draw_line(Vector2(40,60+coordinate*10),Vector2(40+native_size.x*10,60+coordinate*10),Color(0.8,0.9,0.8,0.11),1)
				draw_string(font,Vector2(32+coordinate*10,52),str(coordinate),HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("9bae98"))
				draw_string(font,Vector2(8,65+coordinate*10),str(coordinate),HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("9bae98"))
			draw_socket(detail,Vector2(40,60),10)
			return
		draw_string(font,Vector2(12,30),direction+" / native "+str(images[0].get_size())+" / scale 4x nearest",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("efdba6"))
		for i in range(9):
			var origin:=Vector2(40+(i%3)*400,72+(i/3)*390)
			var native_size:=images[i].get_size()
			draw_texture_rect(images[i],Rect2(origin,native_size*4),false)
			for coordinate in range(0,86,10):
				draw_line(origin+Vector2(coordinate*4,0),origin+Vector2(coordinate*4,native_size.y*4),Color(0.7,0.9,0.8,0.13),1)
				draw_line(origin+Vector2(0,coordinate*4),origin+Vector2(native_size.x*4,coordinate*4),Color(0.7,0.9,0.8,0.13),1)
				draw_string(font,origin+Vector2(coordinate*4-8,-7),str(coordinate),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("9bae98"))
				draw_string(font,origin+Vector2(-26,coordinate*4+5),str(coordinate),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("9bae98"))
			draw_string(font,origin+Vector2(130,346),"FRAME "+str(i),HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("efdba6"))
			draw_socket(i,origin,4)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless": quit(1);return
	root.size=Vector2i(1200,1240)
	root.content_scale_size=Vector2i(1200,1240)
	var sheet:=Sheet.new()
	sheet.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(sheet)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://test-results/sockets"))
	var requested:=OS.get_cmdline_user_args()
	if "--sockets" in requested:
		var reviewed=JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/motion_v3/sockets_reviewed.json"))
		if reviewed is Dictionary: sheet.tracks=reviewed.get("tracks",{})
	var directions: Array[String]=[]
	var requested_details: Array[int]=[]
	for argument: String in requested:
		if argument.begins_with("--details="):
			for part: String in argument.trim_prefix("--details=").split(","):
				if part.is_valid_int() and int(part)>=0 and int(part)<9: requested_details.append(int(part))
	if requested.is_empty(): directions=["down","down_right","up_left"]
	else:
		for argument: String in requested:
			if argument in ["down","down_right","right","up_right","up","up_left","left","down_left"]: directions.append(argument)
	for direction: String in directions:
		var complete:=true
		for i in range(9):
			if not FileAccess.file_exists("res://assets/art/motion_v3/hero/swing_v3/%s/%02d.png"%[direction,i]): complete=false
		if not complete:
			print("Skipped incomplete nine-frame clip: "+direction)
			continue
		sheet.direction=direction
		sheet.images.clear()
		for i in range(9):
			var img:=Image.load_from_file(ProjectSettings.globalize_path("res://assets/art/motion_v3/hero/swing_v3/%s/%02d.png"%[direction,i]))
			sheet.images.append(ImageTexture.create_from_image(img))
		sheet.queue_redraw()
		for frame in range(3):
			await process_frame
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://test-results/sockets/%s.png"%direction)
		print("Captured "+direction)
		var details: Array[int]=requested_details.duplicate()
		if details.is_empty() and direction=="down": details=[3,4,5]
		if not details.is_empty():
			for detail in details:
				sheet.detail=detail
				sheet.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://test-results/sockets/%s_detail_%d.png"%[direction,detail])
				sheet.detail=-1
	sheet.free()
	quit(0)
