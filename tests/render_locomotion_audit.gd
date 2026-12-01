extends SceneTree
const Motion:=preload("res://scripts/actor_motion_catalog.gd")
const OUT:="res://assets/art/motion_v5/evidence/locomotion_before/"

func _initialize() -> void: _run.call_deferred()

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/actor_motion_catalog.gd","res://scripts/art_library.gd","res://tests/locomotion_audit_gallery.gd","res://tests/render_locomotion_audit.gd","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v4/catalog.json"]:
		result[path]=FileAccess.get_sha256(path)
	for state: String in ["idle","walk","run","dash"]:
		for direction: String in Motion.DIRECTIONS:
			for frame: Dictionary in Motion.visual("hero").states[state][direction].frames:
				result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	return result

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("GPU required"); quit(1); return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	var gallery: Node=load("res://tests/locomotion_audit_gallery.gd").new()
	root.add_child(gallery)
	var before:=_hashes()
	DirAccess.make_dir_recursive_absolute(OUT+"frames")
	for frame: int in range(180):
		gallery.review_time=float(frame)/30.0
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT+"frames/%05d.png"%frame)
	var after:=_hashes()
	var aliases: Dictionary={}
	for direction: String in Motion.DIRECTIONS:
		var run: Array=Motion.visual("hero").states.run[direction].frames
		var dash: Array=Motion.visual("hero").states.dash[direction].frames
		aliases[direction]=run.map(func(f: Dictionary): return str(f.path))==dash.map(func(f: Dictionary): return str(f.path))
	var report: Dictionary={"scope":"Current hero artwork audit at actual47logical height via Main.draw_character; stationary fixed-phase bench, no controller or performance claim","logical_resolution":[960,540],"frames":180,"fps":30,"sources_before":before,"sources_after":after,"sources_stable":before==after,"run_dash_same_source_paths":aliases,"personal_save_accessed":false,"gpu":RenderingServer.get_video_adapter_name()}
	var output:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")+"\n")
	output.close()
	gallery.queue_free()
	await process_frame
	print(("PASS" if before==after else "FAIL")+": locomotion audit captured; visual verdict required")
	quit(0 if before==after else 1)
