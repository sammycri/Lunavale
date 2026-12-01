extends SceneTree
var direction := "south"
var source := ""
var output := ""

func _initialize() -> void: _run.call_deferred()

func _hashes() -> Dictionary:
	var result: Dictionary={}
	var paths: Array[String]=[source+"fixture.json",source+"source_frames/01.png",source+"guide.json","res://assets/art/action_v5/hoe_south_north/tools/%s_starter.png"%direction,"res://project.godot","res://scripts/main.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://tests/hoe_sn_contact_gallery.gd","res://tests/render_hoe_sn_contact.gd"]
	if FileAccess.file_exists(source+"contact_hands.png"): paths.append(source+"contact_hands.png")
	for path: String in paths: result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("Graphical backend required"); quit(1); return
	direction="north" if OS.get_cmdline_user_args().has("--north") else "south"
	source="res://assets/art/action_v5/hoe_south_north/%s/contact_probe_01/"%direction
	output=source+"evidence_initial/"
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	DirAccess.make_dir_recursive_absolute(output)
	var before:=_hashes()
	var gallery: Node=load("res://tests/hoe_sn_contact_gallery.gd").new()
	root.add_child(gallery)
	await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	gallery.zoom_texture=ImageTexture.create_from_image(image.get_region(Rect2i(177,230,96,100)))
	gallery.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output+"composed_review_1x.png")
	var after:=_hashes()
	var okay: bool=gallery.drawn and gallery.pose.get("valid",false) and before==after
	var report: Dictionary={"scope":"One contact probe through production Main.draw_semantic_action and Renderer, in-memory manifest. No cycle, input, terrain or artwork acceptance.","direction":direction,"logical_resolution":[960,540],"zoom":"4x nearest of actual logical1x crop177,230,96,100","sources_before":before,"sources_after":after,"sources_stable":before==after,"drawn":gallery.drawn,"pose":gallery.pose,"personal_save_accessed":false,"gpu":RenderingServer.get_video_adapter_name()}
	var file:=FileAccess.open(output+"result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	file.close()
	gallery.queue_free()
	await process_frame
	print(("PASS" if okay else "FAIL")+": "+direction+" contact probe capture; independent anatomy review still required")
	quit(0 if okay else 1)
