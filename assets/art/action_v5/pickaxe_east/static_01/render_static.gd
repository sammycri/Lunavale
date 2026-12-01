extends SceneTree
const HERE:="res://assets/art/action_v5/pickaxe_east/static_01/"
const OUT:="res://assets/art/action_v5/pickaxe_east/evidence/static_01/"

func _initialize() -> void:_run.call_deferred()

func _hashes(fixture: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in [HERE+"fixture.json",HERE+"gallery.gd",HERE+"render_static.gd",HERE+"geometry_audit.json",HERE+"pickaxe_starter_east.png",HERE+"tool_recipe.json",HERE+"tool_receipt.json","res://project.godot","res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/work_intent.gd","res://scripts/action_definitions.gd","res://scripts/resource_geometry.gd","res://scripts/visual_space.gd","res://scripts/production_kit_catalog.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v5/catalog.json","res://assets/art/kit_v1/manifest.json","res://assets/art/kit_v1/geometry/stone_01.json","res://assets/art/kit_v1/sources/stone_authored_03.png"]:
		if FileAccess.file_exists(path):result[path]=FileAccess.get_sha256(path)
	SemanticMotion._manifest=fixture.duplicate(true);SemanticMotion._loaded=true
	for path: String in SemanticMotion.paths("hero"):result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	if DisplayServer.get_name()=="headless":push_error("GPU required");quit(1);return
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"))
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var before:=_hashes(fixture)
	var gallery: Node=load(HERE+"gallery.gd").new()
	root.add_child(gallery);gallery.install(fixture)
	DirAccess.make_dir_recursive_absolute(OUT)
	for guided: bool in [false,true]:
		gallery.guides=guided;gallery.zoom_texture=null;gallery.queue_redraw()
		await process_frame;await RenderingServer.frame_post_draw
		var screen:=root.get_texture().get_image()
		gallery.zoom_texture=ImageTexture.create_from_image(screen.get_region(Rect2i(236,278,80,78)))
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT+("contact_guided_1x.png" if guided else "contact_clean_1x.png"))
	var prepared:=SemanticRenderer.prepare(gallery.pose,gallery.equipment_view,Vector2(275.25,350.25),47)
	var after:=_hashes(fixture)
	var metrics: Dictionary={}
	for key: String in ["valid","reason_code","scale","primary_error","secondary_error","working_edge","contact_expected","contact_error"]:metrics[key]=prepared.get(key)
	var file:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"scope":"Static art reference composition via actual Main.draw_semantic_action and SemanticRenderer; in-memory fixture only. No gameplay,input,cadence,cycle or production acceptance.","viewport":[960,540],"native_height":47,"metrics":metrics,"errors":gallery.errors,"sources_before":before,"sources_after":after,"sources_stable":before==after,"gpu":"OpenGL compatibility"},"\t")+"\n")
	var okay: bool=before==after and bool(prepared.valid) and gallery.errors.is_empty()
	file.close();gallery.queue_free();await process_frame
	print(("PASS" if okay else "FAIL")+": pickaxe E static view; no generation or publication")
	quit(0 if okay else 1)
