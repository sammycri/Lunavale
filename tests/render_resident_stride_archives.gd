extends SceneTree
## Compare original and packed images as presented by the renderer.
const HEADINGS := ["down", "down_right", "right", "up_right", "up", "up_left", "left", "down_left"]
const WIDTH := 80 * 8
const ROWS := 12
const HEIGHT := 80 * ROWS

class TestCanvas extends Node2D:
	var calls: Array[Dictionary] = []
	func _draw() -> void:
		for c: Dictionary in calls:
			draw_texture_rect_region(c.tex, c.dest, c.source)

func queue(canvas: TestCanvas, gaits: RefCounted, id: String, start: int) -> int:
	canvas.calls.clear()
	for i in HEADINGS.size():
		var idle: Dictionary=gaits.idle_pose(id, HEADINGS[i])
		var tex: Texture2D=gaits.texture_for(id)
		var clip: Dictionary=gaits._clip(id,HEADINGS[i])
		var poses: Array = [idle]
		poses.append_array(clip.walk)
		poses.append_array(clip.start)
		for group: Array in clip.stop: poses.append_array(group)
		for group: Array in clip.start_stop: poses.append_array(group)
		for j in range(start,mini(start+ROWS,poses.size())):
			var pose: Dictionary=bytes_to_var(poses[j]) if poses[j] is PackedByteArray else poses[j]
			var bounds: Array=pose.rect
			var source:=Rect2(bounds[0],bounds[1],bounds[2],bounds[3])
			var scale: float=gaits._display_scale(id)
			var offset:Vector2=Vector2(pose.offset[0],pose.offset[1])+Vector2(8,8)
			var dest:=Rect2(Vector2(i,j-start)*80+(offset*scale).round(),(source.size*scale).round())
			canvas.calls.append({"tex":tex,"source":source,"dest":dest})
	canvas.queue_redraw()
	return canvas.calls.size()

func viewport() -> Dictionary:
	var v:=SubViewport.new()
	v.size=Vector2i(WIDTH,HEIGHT)
	v.transparent_bg=true
	v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var canvas:=TestCanvas.new()
	canvas.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	v.add_child(canvas)
	return {"canvas":canvas,"view":v}

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var out:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if out.is_empty() or DisplayServer.get_name()=="headless":quit(2);return
	var original:RefCounted=load("res://tests/fixtures/stride_source.gd").new()
	var updated:RefCounted=load("res://scripts/e3_resident_stride.gd").new()
	var dirs:Dictionary=load("res://scripts/e3_resident_stride.gd").OPTIONAL_ART
	var left:=viewport()
	var right:=viewport()
	var report := {}
	for id: String in dirs:
		if not original._load_pack(dirs[id]) or not updated._load_pack(dirs[id]):
			quit(1);return
		var different:=0
		var poses:=0
		var batches:=0
		var digest := HashingContext.new()
		digest.start(HashingContext.HASH_SHA256)
		for start in range(0, 1024, ROWS):
			var n:=queue(left.canvas,original,id,start)
			var m:=queue(right.canvas,updated,id,start)
			if n!=m:quit(1);return
			if not n:break
			await process_frame
			await RenderingServer.frame_post_draw
			var a:Image=left.view.get_texture().get_image()
			var b:Image=right.view.get_texture().get_image()
			if a.get_used_rect().size.x<400:quit(1);return
			var pa:=a.get_data()
			var pb:=b.get_data()
			if pa!=pb:
				different+=1
				if different==1:
					a.save_png(out.path_join("old-"+id+".png"))
					b.save_png(out.path_join("new-"+id+".png"))
			digest.update(pa)
			batches+=1
			poses+=n
		if different:push_error("Rendered gaits differ for "+id)
		report[id]={"batches":batches,"poses":poses,"different_batches":different,"digest":digest.finish().hex_encode()}
		original.clear()
		updated.clear()
	var file:=FileAccess.open(out.path_join("render.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report," "))
	file.close()
	for item: Dictionary in report.values():
		if item.different_batches:quit(1);return
	quit()
