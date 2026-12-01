extends SceneTree
## True catalog frames at one fixed source scale. All 24 poses are shown so an
## idle can be chosen visually, not inferred from a narrow alpha bounding box.
const Catalog = preload("res://scripts/npc_visual_catalog.gd")
const Content = preload("res://scripts/content.gd")

class Sheet extends Node2D:
	var id: String
	var texture: Texture2D
	func _draw() -> void:
		var data: Dictionary=Catalog.visual(id)
		var font:=ThemeDB.fallback_font
		draw_rect(Rect2(0,0,1440,1024),Color("1b302c"))
		draw_string(font,Vector2(24,37),id+" | six existing poses per direction | fixed source scale",HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color("efdbb5"))
		for row in range(4):
			var direction: String=["down","up","left","right"][row]
			draw_string(font,Vector2(18,100+row*228),direction,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("b9c7a5"))
			for column in range(6):
				var frame:=row*6+column
				var at:=Vector2(142+column*232,245+row*228)
				var scale:=178.0/float(data.source_height)
				var rect:=Catalog.frame_rect(id,frame)
				var pivot: Array=data.pivots[frame]
				var origin:=at-Vector2(pivot[0],pivot[1])*scale
				draw_line(at-Vector2(85,0),at+Vector2(85,0),Color("51615a"),1)
				draw_line(at-Vector2(0,180),at+Vector2(0,5),Color("314e45"),1)
				draw_texture_rect_region(texture,Rect2(origin.round(),(Vector2(rect.size)*scale).round()),Rect2(rect))
				draw_string(font,at+Vector2(-34,23),"%d (col %d)"%[frame,column],HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("e6d1aa"))

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless": quit(1); return
	root.size=Vector2i(1440,1024)
	root.content_scale_size=Vector2i(1440,1024)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://test-results/npc-idle-audit"))
	var sheet:=Sheet.new()
	sheet.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(sheet)
	for npc: Dictionary in Content.NPCS:
		if npc.id=="rony": continue
		sheet.id=npc.id
		sheet.texture=load(Catalog.visual(npc.id).path)
		sheet.queue_redraw()
		for frame in range(2):
			await process_frame
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://test-results/npc-idle-audit/%s.png"%npc.id)
		print("Captured "+str(npc.id))
	sheet.free()
	quit(0)
