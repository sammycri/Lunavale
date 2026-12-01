extends SceneTree
const FIXTURE := "res://assets/art/action_v5/hoe_east/skeleton_02/contact07/fixture.json"
const SOURCE := "res://assets/art/action_v5/hoe_east/skeleton_02/contact07/"
const OUT := SOURCE+"attempt02_split_handle/"

func _initialize() -> void: _run.call_deferred()

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [FIXTURE,"res://project.godot","res://scripts/main.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://tests/hoe_contact_candidate_gallery.gd","res://tests/render_hoe_contact_candidate.gd",SOURCE+"candidate_body.png",SOURCE+"candidate_hands.png","res://assets/art/action_v5/equipment/hoe_starter_east.png"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("Graphical backend required"); quit(1); return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	DirAccess.make_dir_recursive_absolute(OUT)
	var before:=_hashes()
	var gallery: Node=load("res://tests/hoe_contact_candidate_gallery.gd").new()
	root.add_child(gallery)
	await process_frame
	await RenderingServer.frame_post_draw
	var image: Image=root.get_texture().get_image()
	gallery.zoom_texture=ImageTexture.create_from_image(image.get_region(Rect2i(177,230,96,100)))
	gallery.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+"composed_review_1x.png")
	var after:=_hashes()
	var okay: bool=gallery.drawn and gallery.pose.get("valid",false) and before==after
	var report: Dictionary={"scope":"Single stationary contact07 via production Main.draw_semantic_action and SemanticRenderer. In-memory authoring manifest only, no gameplay/input or artwork approval.","logical_resolution":[960,540],"zoom":"4x nearest of actual logical1x crop177,230,96,100","body_edit":"27 guarded pixels plus2px chin separation in Workbench; sources intact; same64canvas/pivot32,60","overlay":"Exact extraction of two palms/cuffs, separate layer; no reposition or scale","sources_before":before,"sources_after":after,"sources_stable":before==after,"drawn":gallery.drawn,"pose":gallery.pose,"personal_save_accessed":false,"gpu":RenderingServer.get_video_adapter_name()}
	var file:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	file.close()
	gallery.queue_free()
	await process_frame
	print(("PASS" if okay else "FAIL")+": contact07 candidate capture; independent anatomy review still required")
	quit(0 if okay else 1)
