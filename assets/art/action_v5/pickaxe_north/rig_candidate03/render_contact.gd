extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_north/rig_candidate03/"
const OUT="res://assets/art/action_v5/pickaxe_north/evidence/rig_candidate03/"
const Profile=preload("res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")

func _initialize() -> void:_run.call_deferred()

func hashes() -> Dictionary:
	var result: Dictionary={}
	for file: String in ["source_idle.png","source_core.png","source_body_previous.png","contact_body.png","contact_base.png","contact_rear_arms.png","primary_arm.png","secondary_arm.png","fixture.json","pose_recipe.json","pose_contract.json","body_audit.json","gallery.gd","render_contact.gd","pose_sample.json","candidate_profile.gd","trajectory.json"]:
		result[HERE+file]=FileAccess.get_sha256(HERE+file)
	for path: String in ["res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/mining_stroke.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v5/catalog.json","res://project.godot","res://assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png","res://assets/art/action_v5/pickaxe_north/rig_guide02/candidate_profile.gd","res://assets/art/action_v5/pickaxe_north/rig_guide02/trajectory.json","res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	var before:=hashes()
	DirAccess.make_dir_recursive_absolute(OUT)
	if DisplayServer.get_name()!="headless":
		for path: String in before:
			var snapshot:=OUT+"source_snapshot/"+path.trim_prefix("res://")
			DirAccess.make_dir_recursive_absolute(snapshot.get_base_dir())
			DirAccess.copy_absolute(path,snapshot)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"))
	var gallery: Node=load(HERE+"gallery.gd").new();root.add_child(gallery);gallery.install(fixture)
	var at:=Vector2(345.25,320.25)
	var prepared:=SemanticRenderer.prepare(gallery.pose,gallery.equipment_view,at,47)
	var stroke:=Stroke.capture(Profile.profile(),Work.capture(at,Vector2.UP,"N03_static_body_bench","pickaxe",0))
	var expected: Dictionary=Stroke.sample(stroke,.45*.42)
	var okay: bool=prepared.valid and float(prepared.working_edge.distance_to(expected.tip))<.708
	var metrics: Dictionary={}
	for key: String in ["valid","reason_code","primary_error","secondary_error","working_edge","contact_expected","contact_error"]:metrics[key]=prepared.get(key)
	metrics["profile_phase"]=.45;metrics["dynamic_tip_expected"]=str(expected.tip)
	metrics["dynamic_tip_rounding_error"]=prepared.working_edge.distance_to(expected.tip)
	metrics["authored_pivot"]=str(gallery.pose.pivot);metrics["registration_offset"]=str(gallery.pose.registration_offset)
	metrics["canonical_M25_error_intentional"]=true
	okay=okay and gallery.pose.pivot==Vector2(32,60) and gallery.pose.registration_offset==Vector2(0,2)
	if DisplayServer.get_name()!="headless":
		DisplayServer.window_move_to_foreground()
		for guides: bool in [false,true]:
			gallery.guides=guides;gallery.zoom_texture=null;gallery.queue_redraw()
			await process_frame;await RenderingServer.frame_post_draw
			var image:=root.get_texture().get_image()
			gallery.zoom_texture=ImageTexture.create_from_image(image.get_region(Rect2i(305,252,80,80)))
			gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUT+("contact_guided_1x.png" if guides else "contact_clean_1x.png"))
			okay=okay and DisplayServer.window_is_focused()
	var after:=hashes();okay=okay and before==after and gallery.errors.is_empty()
	var file:=FileAccess.open(OUT+("headless_result.json" if DisplayServer.get_name()=="headless" else "result.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"scope":"ONE N03 revised reararm phase.45, Main/SemanticRenderer memory fixture; literal registration0,2. No cycle/contact/input/World/LOS or normal publication. N02 gameplay matrix does not approve altered rigid angle law.","metrics":metrics,"sources_before":before,"sources_after":after,"sources_stable":before==after,"errors":gallery.errors,"okay":okay,"personal_save_accessed":false,"included_generations":0,"usd":0},"\t")+"\n")
	file.close();gallery.queue_free();await process_frame
	print(("PASS" if okay else "FAIL")+": one N03 phase.45 static pose; visual judgment still required")
	quit(0 if okay else 1)
