extends SceneTree
const OUT="res://assets/art/action_v5/hoe_south_north/source_review/"

func _initialize() -> void:_run.call_deferred()

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/actor_motion_catalog.gd","res://scripts/art_library.gd","res://tests/action_source_gallery.gd","res://tests/render_action_sources.gd"]:
		result[path]=FileAccess.get_sha256(path)
	for view: String in ["south","north"]:
		for index: int in 15:
			var path: String="res://assets/art/action_v5/hoe_south_north/"+view+"/cycle_01/source_frames/%02d.png"%index
			result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	if DisplayServer.get_name()=="headless":push_error("GPU required");quit(1);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var gallery: Node=load("res://tests/action_source_gallery.gd").new();root.add_child(gallery)
	var before:=_hashes()
	DirAccess.make_dir_recursive_absolute(OUT+"frames")
	gallery.strip=true;gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+"strip_1x.png")
	gallery.strip=false
	for index: int in 108:
		gallery.review_seconds=float(index)/30.0;gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT+"frames/%05d.png"%index)
	var after:=_hashes();var output:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify({"frames":108,"fps":30,"sources_before":before,"sources_after":after,"sources_stable":before==after,"scope":"Original unretouched body source audit only. Production draw_character47 on one common verified64px transparent crop per view. No tool composition/input/pose/art approval or publication."},"\t"));output.close()
	gallery.queue_free();await process_frame
	print(("PASS" if before==after else "FAIL")+": S/N original body audit captured; review required")
	quit(0 if before==after else 1)
