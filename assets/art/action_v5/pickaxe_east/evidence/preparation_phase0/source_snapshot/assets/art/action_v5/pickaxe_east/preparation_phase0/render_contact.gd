extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_east/preparation_phase0/"
const OUT="res://assets/art/action_v5/pickaxe_east/evidence/preparation_phase0/"
const Profile=preload("res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")

func _initialize() -> void:_run.call_deferred()

func hashes() -> Dictionary:
	var result: Dictionary={}
	for file: String in ["source_body11.png","source_hands11.png","contact_body.png","contact_foreground.png","fixture.json","body_changes.json","recipe.json","body_audit.json","foreground_audit.json","gallery.gd","render_contact.gd"]:
		result[HERE+file]=FileAccess.get_sha256(HERE+file)
	for path: String in ["res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/mining_stroke.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v5/catalog.json","res://project.godot","res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png","res://assets/art/action_v5/pickaxe_east/static_01/gallery.gd","res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd","res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	var before:=hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"))
	var gallery: Node=load(HERE+"gallery.gd").new();root.add_child(gallery);gallery.install(fixture)
	var at:=Vector2(365.25,350.25)
	var prepared:=SemanticRenderer.prepare(gallery.pose,gallery.equipment_view,at,47)
	var stroke:=Stroke.capture(Profile.profile(),Work.capture(at,Vector2.RIGHT,"bench","pickaxe",0))
	var expected: Dictionary=Stroke.sample(stroke,0)
	var okay: bool=prepared.valid and float(prepared.working_edge.distance_to(expected.tip))<.708
	var metrics: Dictionary={}
	for key: String in ["valid","reason_code","primary_error","secondary_error","working_edge","contact_expected","contact_error"]:metrics[key]=prepared.get(key)
	metrics["profile_phase"]=0;metrics["dynamic_tip_expected"]=str(expected.tip)
	metrics["dynamic_tip_rounding_error"]=prepared.working_edge.distance_to(expected.tip)
	metrics["canonical_M25_error_intentional"]=true
	metrics["secondary_active"]=false
	metrics["secondary_error_not_grip_validation"]=true
	if DisplayServer.get_name()!="headless":
		DisplayServer.window_move_to_foreground()
		DirAccess.make_dir_recursive_absolute(OUT)
		for guides: bool in [false,true]:
			gallery.guides=guides;gallery.zoom_texture=null;gallery.queue_redraw()
			await process_frame;await RenderingServer.frame_post_draw
			var image:=root.get_texture().get_image()
			gallery.zoom_texture=ImageTexture.create_from_image(image.get_region(Rect2i(325,282,80,80)))
			gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUT+("contact_guided_1x.png" if guides else "contact_clean_1x.png"))
			okay=okay and DisplayServer.window_is_focused()
	var after:=hashes();okay=okay and before==after and gallery.errors.is_empty()
	DirAccess.make_dir_recursive_absolute(OUT)
	var report:=FileAccess.open(OUT+("headless_result.json" if DisplayServer.get_name()=="headless" else "result.json"),FileAccess.WRITE)
	report.store_string(JSON.stringify({"scope":"One free preparation0 body, Main/SemanticRenderer in-memory fixture. Dynamic working edge checked against hypothesis03phase0. One primary grip, secondary hand visibly free and secondary_active=false. No second-grip, preparation sequence, cycle or gameplay/publication proof.","metrics":metrics,"sources_before":before,"sources_after":after,"sources_stable":before==after,"errors":gallery.errors,"okay":okay,"personal_save_accessed":false,"generation_cost":0,"usd":0},"\t")+"\n")
	report.close();gallery.queue_free();await process_frame
	print(("PASS" if okay else "FAIL")+": one preparation0 contact, static review required")
	quit(0 if okay else 1)
