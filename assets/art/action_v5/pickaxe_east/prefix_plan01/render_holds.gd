extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_east/prefix_plan01/"
const OUT="res://assets/art/action_v5/pickaxe_east/evidence/prefix_plan01/"
const Stroke=preload("res://scripts/mining_stroke.gd")
const PHASES=[0.0,.08,.16,.18,.20,.35]
const HOLD_ORDER=[0.0,.08,.16,.18,.20,.35,.20,.18,.16,.08,0.0]
var sources_missing: Array[String]=[]

func _initialize() -> void:_run.call_deferred()

func hashes() -> Dictionary:
	var paths: Array[String]=[]
	for file: String in ["fixture.json","gallery.gd","render_holds.gd","PLAN.md","authorization.json","author_three.py","recover_three.py"]:paths.append(HERE+file)
	for folder: String in ["phase008","phase016","phase018"]:
		for file: String in ["rear_arms.png","rear_grips.png","rear_arms_changes.json","rear_grips_changes.json","rear_arms_receipt.json","rear_grips_receipt.json","recipe.json","request.json","source_audit.json"]:paths.append(HERE+folder+"/"+file)
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"))
	for frame: Dictionary in fixture.actors.hero.families.pickaxe.directions.right.frames:
		for layer: Dictionary in frame.layers:
			if str(layer.path) not in paths:paths.append(str(layer.path))
	for path: String in ["res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/mining_pose.gd","res://scripts/mining_stroke.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd","res://project.godot","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v5/catalog.json","res://assets/art/action_v5/pickaxe_east/static_01/gallery.gd","res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png","res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd","res://assets/art/action_v5/pickaxe_east/preparation_phase020/source_body11.png","res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"]:
		if path not in paths:paths.append(path)
	var result: Dictionary={}
	for path: String in paths:
		var digest:=FileAccess.get_sha256(path)
		if digest.length()!=64:sources_missing.append(path)
		result[path]=digest
	return result

func _run() -> void:
	var before:=hashes();var okay:=sources_missing.is_empty()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"))
	var gallery: Node=load(HERE+"gallery.gd").new();root.add_child(gallery);gallery.install(fixture)
	var records: Array=[];var zooms: Dictionary={};var at:=Vector2(365.25,350.25)
	var graphical:=DisplayServer.get_name()!="headless"
	if graphical:
		DisplayServer.window_move_to_foreground()
		DirAccess.make_dir_recursive_absolute(OUT+"frames")
	for phase: float in PHASES:
		gallery.exact_phase=phase
		var bound: Dictionary=gallery.main_pose(at)
		var row: Dictionary={"phase":phase,"h3_elapsed":phase*.42,"bound":not bound.is_empty(),"not_continuous":true}
		okay=okay and not bound.is_empty()
		if not bound.is_empty():
			var prepared:=SemanticRenderer.prepare(bound.sample,bound.equipment,at,47)
			var actual:=Stroke.sample(gallery.active_mining_stroke,phase*.42)
			row["valid"]=prepared.valid;row["reason_code"]=prepared.reason_code
			row["primary_error"]=prepared.get("primary_error",-1)
			row["secondary_error"]=prepared.get("secondary_error",-1)
			row["secondary_active"]=bound.sample.sockets.secondary_active
			row["canonical_M25_error_intentional"]=phase<.5
			row["canonical_M25_error"]=prepared.get("contact_error",-1)
			row["dynamic_tip_error"]=prepared.working_edge.distance_to(actual.tip)if prepared.valid else -1
			row["body_frame"]=bound.sample.frame;row["body_sockets"]=str(bound.sample.sockets)
			row["rigid_trajectory"]=bound.sample.rigid_trajectory
			okay=okay and prepared.valid and float(row.dynamic_tip_error)<.708 and (bool(row.secondary_active)==(phase>=.2))
		if graphical:
			gallery.zoom_texture=null;gallery.queue_redraw()
			await process_frame;await RenderingServer.frame_post_draw
			gallery.zoom_texture=ImageTexture.create_from_image(root.get_texture().get_image().get_region(Rect2i(325,282,80,80)))
			zooms[phase]=gallery.zoom_texture;gallery.queue_redraw()
			await process_frame;await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUT+("phase_%03d_1x4x.png"%roundi(phase*100)))
			okay=okay and DisplayServer.window_is_focused()
		records.append(row)
	var focus_lost:=0;var frame_count:=0
	if graphical:
		Engine.max_fps=30
		for phase: float in HOLD_ORDER:
			gallery.exact_phase=phase;gallery.zoom_texture=zooms[phase]
			for local: int in range(15):
				gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(OUT+("frames/%04d.png"%frame_count));frame_count+=1
				if not DisplayServer.window_is_focused():focus_lost+=1
	var after:=hashes();okay=okay and before==after and sources_missing.is_empty() and gallery.errors.is_empty() and focus_lost==0
	DirAccess.make_dir_recursive_absolute(OUT)
	var result:=FileAccess.open(OUT+("result.json"if graphical else"headless_result.json"),FileAccess.WRITE)
	result.store_string(JSON.stringify({"scope":"Real Main.semantic_action_pose/MiningPose.bind exact authored-phase partial holds only,0/.08/.16/.18/.20/.35. Three new poses; no continuous coverage, input, impact or cycle proof.","sources_before":before,"sources_after":after,"sources_stable":before==after,"missing_sources":sources_missing,"observations":records,"errors":gallery.errors,"okay":okay,"graphical":graphical,"frames":frame_count,"hold_frames_each":15,"declared_video_fps":30,"hold_order":HOLD_ORDER,"focus_lost":focus_lost,"open_coverage_intervals":[[.027,.0535],[.1055,.1365],[.2255,.3375]],"sockets_interpolated":false,"normal_publication":false,"personal_save_accessed":false,"included_cost":0,"usd":0},"\t")+"\n");result.close()
	gallery.queue_free();await process_frame
	print(("PASS"if okay else"FAIL")+": exact-phase Main/binder partial holds only; visual review required")
	quit(0 if okay else 1)
