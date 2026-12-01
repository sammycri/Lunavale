extends SceneTree
var gallery: Node
var view:="south"

func _initialize() -> void:_run.call_deferred()
func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [gallery.fixture_path,"res://scripts/main.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/art_library.gd","res://tests/semantic_sequence_gallery.gd","res://tests/render_semantic_sequence.gd"]:
		result[path]=FileAccess.get_sha256(path)
	for path: String in gallery.SemanticMotionScript.paths("hero"):result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	if DisplayServer.get_name()=="headless":push_error("GPU required");quit(1);return
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--view="):view=argument.trim_prefix("--view=")
	if view not in ["south","north"]:push_error("Known view required");quit(1);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	gallery=load("res://tests/semantic_sequence_gallery.gd").new();root.add_child(gallery)
	var out:="res://assets/art/action_v5/hoe_south_north/"+view+"/cycle_01/sequence_review/"
	DirAccess.make_dir_recursive_absolute(out+"frames")
	var before:=_hashes()
	gallery.strip=true;gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"strip_1x.png")
	gallery.strip=false
	for frame: int in 180:
		gallery.review_seconds=float(frame)/30.0;gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		var logical: Image=root.get_texture().get_image()
		gallery.zoom_texture=ImageTexture.create_from_image(logical.get_region(Rect2i(202,270,96,100)))
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+"frames/%05d.png"%frame)
	var after:=_hashes()
	var result: Dictionary={"frames":180,"fps":30,"view":view,"observations":gallery.observations,"invalid_draws":gallery.invalid_draws,"sources_before":before,"sources_after":after,"sources_stable":before==after,"scope":"Main draw_semantic_action47, original body and exact Workbench foreground extraction, rigid separate view. Stationary authoring fixture, no input/gameplay/art/independent review or publication approval."}
	var file:=FileAccess.open(out+"result.json",FileAccess.WRITE);file.store_string(JSON.stringify(result,"\t"));file.close()
	var success: bool=before==after and gallery.invalid_draws==0
	gallery.queue_free();await process_frame
	print(("PASS" if success else "FAIL")+": "+view+" semantic cycle captured; temporal/anatomical review required")
	quit(0 if success else 1)
