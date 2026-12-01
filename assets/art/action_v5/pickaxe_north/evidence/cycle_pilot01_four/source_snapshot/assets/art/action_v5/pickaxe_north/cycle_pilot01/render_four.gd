extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_north/cycle_pilot01/"
const OUT="res://assets/art/action_v5/pickaxe_north/evidence/cycle_pilot01_four/"
const IDS=["phase000","phase008","phase020","phase028945"]
const PHASES=[0.0,0.08,0.20,0.28945]

func _initialize() -> void:_run.call_deferred()

func hashes() -> Dictionary:
	var result: Dictionary={}
	for id: String in IDS:
		for name: String in ["source_idle.png","contract.json","recipe.json","exports_manifest.json","source_audit.json","fixture.json","contact_body.png","contact_base.png","contact_rear_arms.png","primary_arm.png","secondary_arm.png"]:
			var path:=HERE+"poses/"+id+"/"+name
			result[path]=FileAccess.get_sha256(path)
	for path: String in [HERE+"four_art_anchors.json",HERE+"gallery_four.gd",HERE+"render_four.gd","res://scripts/main.gd","res://scripts/art_library.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/mining_pose.gd","res://scripts/mining_stroke.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v5/catalog.json","res://project.godot","res://assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png","res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd","res://assets/art/action_v5/pickaxe_north/rig_candidate03/trajectory.json","res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	var before:=hashes();var checks:=0;var failures: Array=[]
	var presentation: Array=[]
	DirAccess.make_dir_recursive_absolute(OUT)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	var gallery: Node=load(HERE+"gallery_four.gd").new();root.add_child(gallery)
	var rows: Array=[]
	for i: int in range(4):
		var maximum_primary:=0.0;var maximum_secondary:=0.0;var maximum_tip:=0.0
		for fx: int in range(8):
			for fy: int in range(8):
				var at:=Vector2(110+220*i+fx/8.0,205+fy/8.0)
				var value: Dictionary=gallery.inspected(i,at)
				checks+=1
				if not value.valid:failures.append({"phase":PHASES[i],"at":str(at),"reason":value.reason_code});continue
				var expected: Dictionary=gallery.Stroke.sample(gallery.active_mining_stroke,PHASES[i]*.42)
				var tip_error: float=value.working_edge.distance_to(expected.tip)
				checks+=1
				if tip_error>.708:failures.append({"phase":PHASES[i],"reason":"dynamic tip raster mismatch","error":tip_error})
				maximum_primary=maxf(maximum_primary,value.primary_error);maximum_secondary=maxf(maximum_secondary,value.secondary_error);maximum_tip=maxf(maximum_tip,tip_error)
		var field: Dictionary=gallery.inspected(i,Vector2(110.25+220*i,205.25))
		rows.append({"phase":PHASES[i],"valid":field.valid,"maximum_primary_error":maximum_primary,"maximum_secondary_error_including_intentionally_free":maximum_secondary,"maximum_dynamic_tip_error":maximum_tip,"secondary_required":PHASES[i]>=.20,"static_main_field":field})
	if DisplayServer.get_name()!="headless":
		for path: String in before:
			var snapshot:=OUT+"source_snapshot/"+path.trim_prefix("res://")
			DirAccess.make_dir_recursive_absolute(snapshot.get_base_dir());DirAccess.copy_absolute(path,snapshot)
		DisplayServer.window_move_to_foreground()
		for guides: bool in [false,true]:
			gallery.guides=guides;gallery.queue_redraw()
			await process_frame;await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUT+("four_guided_1x.png" if guides else "four_clean_1x.png"))
			checks+=1
			if not DisplayServer.window_is_focused():failures.append({"reason":"window not focused"})
		# A sparse hold presentation exposes source differences. It is explicitly
		# NOT the 0.42s action clock or a claim of intermediate body coverage.
		DirAccess.make_dir_recursive_absolute(OUT+"hold_frames")
		var order: Array[int]=[0,1,2,3,2,1,0]
		for hold: int in range(order.size()):
			gallery.presentation_index=order[hold];gallery.presentation_zoom=null;gallery.guides=false
			gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
			var source:=root.get_texture().get_image()
			gallery.presentation_zoom=ImageTexture.create_from_image(source.get_region(Rect2i(315,277,80,80)))
			gallery.queue_redraw()
			for step: int in range(8):
				await process_frame;await RenderingServer.frame_post_draw
				var frame:=hold*8+step
				root.get_texture().get_image().save_png(OUT+"hold_frames/%04d.png"%frame)
				presentation.append({"frame":frame,"source_index":order[hold],"phase":PHASES[order[hold]],"foot_position":"(355.25,345.25)","presentation_only_not_actual_action_time":true})
				checks+=1
				if not DisplayServer.window_is_focused():failures.append({"frame":frame,"reason":"hold window not focused"})
	var after:=hashes();checks+=2
	if before!=after:failures.append({"reason":"source changed"})
	if not gallery.errors.is_empty():failures.append_array(gallery.errors)
	var file:=FileAccess.open(OUT+("headless_result.json" if DisplayServer.get_name()=="headless" else "result.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"scope":"Four isolated static body milestones only. Main.semantic_action_pose/draw_semantic_action use actual MiningPose binding to captured N03stroke. No bodyintervals/fullcycle, temporal-readability, World/input/contact or normalpublication certification.","checks":checks,"failures":failures,"poses":rows,"sources_before":before,"sources_after":after,"sources_stable":before==after,"fractional_origins_per_pose":64,"hold_presentation":presentation,"hold_presentation_scope":"56frames/30fps diagnostic holds of four exact phases and reverso, not actual0.42s action or intermediate body coverage.","secondary_free_semantics":"Before.20 actual freepalm socket deliberately differs from shaft; not silently forced onto grip. Renderer requires primary only. Both required from.20.","personal_save_accessed":false,"included":0,"usd":0},"\t")+"\n")
	file.close();gallery.queue_free();await process_frame
	print(("PASS" if failures.is_empty() else "FAIL")+": four N03 source milestones, "+str(checks)+"checks; not a temporal cycle")
	quit(0 if failures.is_empty() else 1)
