extends SceneTree
const CANDIDATE="res://assets/art/motion_v5/stop_east/candidate.json"
const OUT="res://assets/art/motion_v5/evidence/stop_east/"
var candidate_source: String=CANDIDATE
var output_directory: String=OUT

func _initialize() -> void: _run.call_deferred()

func _hashes(candidate: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in [candidate_source,"res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/actor_motion_catalog.gd","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v4/catalog.json","res://tests/stop_pilot_gallery.gd","res://tests/render_stop_pilot.gd"]:
		result[path]=FileAccess.get_sha256(path)
	for frame: Dictionary in candidate.clip.frames: result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	return result

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("GPU required"); quit(1); return
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--candidate="): candidate_source=argument.trim_prefix("--candidate=")
		if argument.begins_with("--output="): output_directory=argument.trim_prefix("--output=")
	var candidate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(candidate_source))
	for frame: Dictionary in candidate.clip.frames:
		if not ResourceLoader.exists(str(frame.path),"Texture2D") or not load(str(frame.path)) is Texture2D:
			push_error("Candidate texture must be imported before capture: "+str(frame.path))
			quit(1); return
	root.size=Vector2i(960,540); root.content_scale_size=Vector2i(960,540)
	var gallery: Node=load("res://tests/stop_pilot_gallery.gd").new()
	root.add_child(gallery); gallery.install(candidate)
	var before:=_hashes(candidate)
	DirAccess.make_dir_recursive_absolute(output_directory+"frames")
	gallery.strip=true; gallery.queue_redraw()
	await process_frame; await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output_directory+"strip_1x.png")
	gallery.strip=false
	for frame: int in range(180):
		gallery.review_seconds=float(frame)/30.0
		gallery.queue_redraw()
		await process_frame; await RenderingServer.frame_post_draw
		var logical: Image=root.get_texture().get_image()
		gallery.zoom_texture=ImageTexture.create_from_image(logical.get_region(Rect2i(202,270,96,100)))
		gallery.queue_redraw()
		await process_frame; await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(output_directory+"frames/%05d.png"%frame)
	var after:=_hashes(candidate)
	var output:=FileAccess.open(output_directory+"result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify({"scope":"Stationary art bench for one release pose6/right, Main.draw_character47, real run/idle catalog and test-memory settle candidate. No controller/art acceptance/direction expansion/publication claim.","frames":180,"fps":30,"candidate":candidate,"sources_before":before,"sources_after":after,"sources_stable":before==after,"personal_save_accessed":false},"\t")+"\n")
	output.close(); gallery.queue_free(); await process_frame
	print(("PASS" if before==after else "FAIL")+": stop E art capture; visual review required")
	quit(0 if before==after else 1)
