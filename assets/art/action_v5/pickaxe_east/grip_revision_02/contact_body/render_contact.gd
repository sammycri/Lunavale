extends SceneTree
const HERE:="res://assets/art/action_v5/pickaxe_east/grip_revision_02/contact_body/"
const OUT:="res://assets/art/action_v5/pickaxe_east/evidence/grip_revision_02_contact/"
func _initialize() -> void:_run.call_deferred()
func hashes() -> Dictionary:
	var paths: Array[String]=["source_body11.png","source_hands11.png","contact_body.png","contact_foreground.png","fixture.json","body_changes.json","recipe.json","body_audit.json","foreground_audit.json","gallery.gd","render_contact.gd"]
	var result: Dictionary={}
	for path: String in paths:result[HERE+path]=FileAccess.get_sha256(HERE+path)
	for path: String in ["res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v5/catalog.json","res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png","res://assets/art/action_v5/pickaxe_east/static_01/gallery.gd","res://assets/art/kit_v1/manifest.json","res://assets/art/kit_v1/geometry/stone_01.json","res://assets/art/kit_v1/sources/stone_authored_03.png","res://project.godot"]:result[path]=FileAccess.get_sha256(path)
	return result
func _run() -> void:
	if DisplayServer.get_name()=="headless":quit(1);return
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"))
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var before:=hashes();var gallery: Node=load(HERE+"gallery.gd").new()
	root.add_child(gallery);gallery.install(fixture)
	gallery.art.motion_texture(HERE+"source_body11.png")
	DirAccess.make_dir_recursive_absolute(OUT)
	for guided: bool in [false,true]:
		gallery.guides=guided;gallery.zoom_texture=null;gallery.queue_redraw()
		await process_frame;await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		gallery.zoom_texture=ImageTexture.create_from_image(image.get_region(Rect2i(361,278,80,78)))
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT+("contact_guided_1x.png" if guided else "contact_clean_1x.png"))
	var prepared:=SemanticRenderer.prepare(gallery.pose,gallery.equipment_view,Vector2(400.25,350.25),47)
	var metrics: Dictionary={}
	for key: String in ["valid","reason_code","primary_error","secondary_error","working_edge","contact_expected","contact_error"]:metrics[key]=prepared.get(key)
	var after:=hashes();var file:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	var okay: bool=before==after and bool(prepared.valid) and gallery.errors.is_empty()
	file.store_string(JSON.stringify({"scope":"One free contact body composed by actual Main/Renderer, in-memory fixture only. New fixed grips32/24; no body cycle, skeleton generation, input or production acceptance.","metrics":metrics,"sources_before":before,"sources_after":after,"sources_stable":before==after,"errors":gallery.errors,"viewport":[960,540],"native_height":47,"generation_cost":0,"usd":0},"\t")+"\n")
	file.close();gallery.queue_free();await process_frame
	print(("PASS" if okay else "FAIL")+": one free pickaxe contact captured; visual review pending")
	quit(0 if okay else 1)
