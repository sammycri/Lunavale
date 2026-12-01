extends SceneTree
const HERE:="res://assets/art/action_v5/pickaxe_east/probe_01/"
const OUT:="res://assets/art/action_v5/pickaxe_east/evidence/probe_01_rejected/"
func _initialize() -> void:_run.call_deferred()

func hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [HERE+"request.json",HERE+"guide.json",HERE+"diagnostic_fixture.json",HERE+"anatomy_observations.json",HERE+"diagnostic_gallery.gd",HERE+"render_diagnostic.gd",HERE+"source_frames/00.png",HERE+"source_frames/01.png",HERE+"source_frames/02.png","res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png","res://assets/art/action_v5/pickaxe_east/static_01/fixture.json","res://scripts/main.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://assets/art/motion_v5/catalog.json","res://assets/art/action_v5/manifest.json","res://project.godot"]:result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	if DisplayServer.get_name()=="headless":quit(1);return
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"diagnostic_fixture.json"))
	var guide: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"guide.json"))
	var observations: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"anatomy_observations.json"))
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var before:=hashes()
	var gallery: Node=load(HERE+"diagnostic_gallery.gd").new();root.add_child(gallery);gallery.install(fixture,guide,observations)
	gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	gallery.zoom_texture=ImageTexture.create_from_image(image.get_region(Rect2i(315,359,80,96)))
	gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(OUT)
	root.get_texture().get_image().save_png(OUT+"diagnostic_1x.png")
	var after:=hashes()
	var file:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"verdict":"REJECTED: opaque primary/secondary fists absent at impact sockets","scope":"Static diagnostic via Main/Renderer. Geometry may validate mathematically; source anatomy does not. No gesture cycle/input/gameplay/publication approval.","viewport":[960,540],"native_height":47,"source_pixels_changed":0,"tool_Q_pivot_adjusted":false,"sources_before":before,"sources_after":after,"sources_stable":before==after},"\t")+"\n")
	file.close();gallery.queue_free();await process_frame
	print(("PASS" if before==after else "FAIL")+": diagnostic captured; artwork remains REJECTED")
	quit(0 if before==after else 1)
