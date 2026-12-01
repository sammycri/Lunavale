extends SceneTree
const HERE:="res://assets/art/motion_v5/stop_east/pose0/revision02/"
const OUT:="res://assets/art/motion_v5/evidence/stop_east_pose0_single/revision02/"
func _initialize() -> void:_run.call_deferred()
func hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [HERE+"intermediate_0070.png",HERE+"changes.json",HERE+"recipe.json",HERE+"audit.json",HERE+"gallery.gd",HERE+"render_single.gd","res://scripts/main.gd","res://scripts/actor_motion_catalog.gd","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json","res://assets/art/motion_v3/hero/dash/right/00.png","res://assets/art/motion_v3/hero/idle/right/00.png","res://project.godot"]:result[path]=FileAccess.get_sha256(path)
	return result
func _run() -> void:
	if DisplayServer.get_name()=="headless":quit(1);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var before:=hashes()
	var gallery: Node=load(HERE+"gallery.gd").new();root.add_child(gallery)
	gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	gallery.zoom_texture=ImageTexture.create_from_image(image.get_region(Rect2i(331,213,80,80)))
	gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(OUT)
	root.get_texture().get_image().save_png(OUT+"single_1x.png")
	var after:=hashes();var file:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"scope":"One static authored0.070s intermediate via Main at47px, not a sequence/controller approval. No production catalog modified.","sources_before":before,"sources_after":after,"sources_stable":before==after,"viewport":[960,540],"candidate_registration":[0,1],"feet":[370.25,280.25]},"\t")+"\n")
	file.close();gallery.queue_free();await process_frame
	print(("PASS" if before==after else "FAIL")+": E/0 single intermediate captured; review pending")
	quit(0 if before==after else 1)
