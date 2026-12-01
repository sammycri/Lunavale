extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_east/preparation_phase020/revision03/"
const BASE="res://assets/art/action_v5/pickaxe_east/preparation_phase020/"
const OUT="res://assets/art/action_v5/pickaxe_east/evidence/preparation_phase020/revision03/"
const Profile=preload("res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")

func _initialize() -> void:_run.call_deferred()

func hashes() -> Dictionary:
	var result: Dictionary={}
	for file: String in ["rear_arms.png","rear_grips.png","rear_arms_changes.json","rear_grips_changes.json","rear_arms_receipt.json","rear_grips_receipt.json","recipe.json","request.json","layers_audit.json","rear_grips_audit.json","fixture.json","gallery.gd","render_contact.gd"]:
		result[HERE+file]=FileAccess.get_sha256(HERE+file)
	for file: String in ["head.png","torso_legs.png","extraction_audit.json"]:
		var path:=BASE+"revision02/"+file
		result[path]=FileAccess.get_sha256(path)
	for file: String in ["source_body11.png","source_hands11.png","body_base.png","rear_arms.png","rear_grips.png","fixture.json","base_changes.json","rear_arms_changes.json","recipe.json","layers_audit.json","rear_grips_audit.json"]:
		result[BASE+file]=FileAccess.get_sha256(BASE+file)
	for path: String in ["res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/mining_stroke.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v5/catalog.json","res://project.godot","res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png","res://assets/art/action_v5/pickaxe_east/static_01/gallery.gd","res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd","res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func capture(gallery: Node,name: String) -> void:
	gallery.zoom_texture=null;gallery.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	gallery.zoom_texture=ImageTexture.create_from_image(image.get_region(Rect2i(325,282,80,80)))
	gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+name)

func _run() -> void:
	var before:=hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"))
	var gallery: Node=load(HERE+"gallery.gd").new();root.add_child(gallery);gallery.install(fixture)
	var at:=Vector2(365.25,350.25)
	var prepared:=SemanticRenderer.prepare(gallery.pose,gallery.equipment_view,at,47)
	var stroke:=Stroke.capture(Profile.profile(),Work.capture(at,Vector2.RIGHT,"bench","pickaxe",0))
	var expected: Dictionary=Stroke.sample(stroke,.2*.42)
	var okay: bool=prepared.valid and float(prepared.working_edge.distance_to(expected.tip))<.708
	var metrics: Dictionary={}
	for key: String in ["valid","reason_code","primary_error","secondary_error","working_edge","contact_expected","contact_error"]:metrics[key]=prepared.get(key)
	metrics["profile_phase"]=.2;metrics["dynamic_tip_expected"]=str(expected.tip)
	metrics["dynamic_tip_rounding_error"]=prepared.working_edge.distance_to(expected.tip)
	metrics["canonical_M25_error_intentional"]=true;metrics["secondary_active"]=true
	if DisplayServer.get_name()!="headless":
		DisplayServer.window_move_to_foreground()
		DirAccess.make_dir_recursive_absolute(OUT)
		for guides: bool in [false,true]:
			gallery.guides=guides
			await capture(gallery,"contact_guided_1x.png" if guides else "contact_clean_1x.png")
			okay=okay and DisplayServer.window_is_focused()
		gallery.guides=false;gallery.set_grips_visible(false)
		await capture(gallery,"head_occlusion_control_1x.png")
		gallery.set_grips_visible(true)
	var after:=hashes();okay=okay and before==after and gallery.errors.is_empty()
	for digest: String in before.values():okay=okay and digest.length()==64
	DirAccess.make_dir_recursive_absolute(OUT)
	var report:=FileAccess.open(OUT+("headless_result.json" if DisplayServer.get_name()=="headless" else "result.json"),FileAccess.WRITE)
	report.store_string(JSON.stringify({"scope":"Revision03 of one free Ephase.20 static pose, Main/SemanticRenderer in-memory fixture. Authored retracted near shoulder32,30/opposite elbow25.961,26.426; literal head/torso02, same rigid tool/hand/pivot/scale. Dynamic h3 edge checked; temporal branch continuity, cycle/input/normal publication unproved.","metrics":metrics,"sources_before":before,"sources_after":after,"sources_stable":before==after,"errors":gallery.errors,"okay":okay,"personal_save_accessed":false,"generation_cost":0,"usd":0,"head_control":"Rear grip/forearm subset disabled only for control PNG. This does not imply all grips must be visible; actual palms remain in rear layer and literal head may occlude them."},"\t")+"\n")
	report.close();gallery.queue_free();await process_frame
	print(("PASS" if okay else "FAIL")+": Ephase.20 revision03 one layered static pose; visual review required")
	quit(0 if okay else 1)
