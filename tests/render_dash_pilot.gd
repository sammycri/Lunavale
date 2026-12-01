extends SceneTree
const CANDIDATE := "res://assets/art/motion_v5/dash_east/candidate.json"
const OUT := "res://assets/art/motion_v5/evidence/dash_east/"
var sources: Dictionary = {}

func _initialize() -> void: _run.call_deferred()

func _hashes(candidate: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in [CANDIDATE,"res://scripts/main.gd","res://scripts/actor_motion_catalog.gd","res://scripts/art_library.gd","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v4/catalog.json","res://tests/dash_pilot_gallery.gd","res://tests/render_dash_pilot.gd"]:
		result[path]=FileAccess.get_sha256(path)
	for frame: Dictionary in candidate.clip.frames: result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	return result

func _run() -> void:
	if DisplayServer.get_name()=="headless" or not FileAccess.file_exists(CANDIDATE):
		push_error("A GPU and an explicit authored candidate are required")
		quit(1)
		return
	var candidate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(CANDIDATE))
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	var gallery: Node=load("res://tests/dash_pilot_gallery.gd").new()
	root.add_child(gallery)
	gallery.install(candidate)
	sources=_hashes(candidate)
	DirAccess.make_dir_recursive_absolute(OUT+"frames")
	gallery.strip=true
	gallery.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+"strip_1x.png")
	gallery.strip=false
	for frame: int in range(180):
		gallery.review_seconds=float(frame)/30.0
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var logical: Image=root.get_texture().get_image()
		gallery.zoom_texture=ImageTexture.create_from_image(logical.get_region(Rect2i(202,270,96,100)))
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT+"frames/%05d.png"%frame)
	var after:=_hashes(candidate)
	var report: Dictionary={"scope":"Production draw_character with explicit in-memory candidate clip, phases controlled by authoring harness; no normal input, camera, campaign, performance or artistic approval claim","logical_resolution":[960,540],"frames":180,"fps":30,"zoom":"3x nearest of actual logical1x crop202,270,96,100; no independent larger body draw","candidate":candidate,"sources_before":sources,"sources_after":after,"sources_stable":sources==after,"personal_save_accessed":false,"renderer":RenderingServer.get_current_rendering_method(),"gpu":RenderingServer.get_video_adapter_name()}
	var output:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")+"\n")
	output.close()
	gallery.queue_free()
	await process_frame
	print(("PASS" if sources==after else "FAIL")+": dash pilot capture, independent visual review required")
	quit(0 if sources==after else 1)
