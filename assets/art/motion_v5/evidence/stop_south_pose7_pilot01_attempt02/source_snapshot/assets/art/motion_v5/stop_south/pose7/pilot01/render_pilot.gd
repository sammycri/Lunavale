extends SceneTree
const HERE:="res://assets/art/motion_v5/stop_south/pose7/pilot01/"
const OUT:="res://assets/art/motion_v5/evidence/stop_south_pose7_pilot01_attempt02/"

func _initialize() -> void: _run.call_deferred()

func _hashes(candidate: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in [HERE+"candidate.json",HERE+"gallery.gd",HERE+"render_pilot.gd","res://project.godot","res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/actor_motion_catalog.gd","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json"]:
		result[path]=FileAccess.get_sha256(path)
	for frame: Dictionary in candidate.clip.frames:result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	return result

func _run() -> void:
	if DisplayServer.get_name()=="headless":push_error("GPU required");quit(1);return
	var candidate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"candidate.json"))
	for frame: Dictionary in candidate.clip.frames:
		var png:=Image.new()
		if png.load_png_from_buffer(FileAccess.get_file_as_bytes(str(frame.path)))!=OK or png.get_size()!=Vector2i(64,64):
			push_error("Invalid native authoring PNG");quit(1);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var before:=_hashes(candidate)
	var gallery: Node=load(HERE+"gallery.gd").new()
	root.add_child(gallery);gallery.install(candidate)
	DirAccess.make_dir_recursive_absolute(OUT+"frames")
	gallery.strip=true;gallery.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+"strip_1x.png")
	gallery.strip=false
	var timeline: Array[Dictionary]=[]
	for frame: int in range(180):
		gallery.review_frame=frame;gallery.review_seconds=float(frame)/30.0;gallery.queue_redraw()
		await process_frame;await RenderingServer.frame_post_draw
		var logical:=root.get_texture().get_image()
		gallery.zoom_texture=ImageTexture.create_from_image(logical.get_region(Rect2i(202,270,96,100)))
		gallery.queue_redraw()
		await process_frame;await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT+"frames/%05d.png"%frame)
		timeline.append({"frame":frame,"seconds":gallery.review_seconds,"state":gallery.rendered_state,"phase":gallery.rendered_phase,"source_frame":gallery.rendered_source})
	var seams: Array[Dictionary]=[]
	var timeline_valid:=true
	for cut: int in [27,81,135]:
		var outgoing: Dictionary=timeline[cut-1]
		var entry: Dictionary=timeline[cut]
		var valid: bool=outgoing.state=="run" and outgoing.source_frame==7 and entry.state=="settle_pose7" and entry.source_frame==0 and entry.phase==0
		timeline_valid=timeline_valid and valid
		seams.append({"outgoing":outgoing,"entry":entry,"valid":valid})
	var after:=_hashes(candidate)
	var file:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"scope":"Stationary S/run7 art bench through Main.draw_character47 and production motion sampler, real run/idle plus in-memory settle_pose7. New PNGs decoded directly into the ArtLibrary cache for this authoring-only bench; imported delivery is not tested. Fixed fractional feet250.25,350.25; no controller, movement, release selection or artwork acceptance claim.","frames":180,"fps":30,"cut_checks":seams,"cuts_valid":timeline_valid,"candidate":candidate,"timeline":timeline,"sources_before":before,"sources_after":after,"sources_stable":before==after,"production_dash_overlay_preserved":before["res://assets/art/motion_v5/catalog.json"]==after["res://assets/art/motion_v5/catalog.json"],"personal_save_gameplay_path_executed":false},"\t")+"\n")
	file.close();gallery.queue_free();await process_frame
	print(("PASS" if before==after and timeline_valid else "FAIL")+": S/pose7 native art bench,180frames; independent review still required")
	quit(0 if before==after and timeline_valid else 1)
