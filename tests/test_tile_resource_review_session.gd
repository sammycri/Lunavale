extends "res://tests/playtest_mining_family.gd"
## GPU smoke of the actual optional review session. The inherited title,
## prologue, stone arena and collision-stopped input approach are shared with
## the interactive launcher; after that only InputEvents/ticks own the hero.
var smoke_frames: Array[Dictionary]=[]
var smoke_cycles: Array[Dictionary]=[]
var smoke_setup: Dictionary={}
var smoke_start:=0.0
var smoke_feet:=Vector2.ZERO
var smoke_facing:=Vector2.ZERO

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("Tile-resource session smoke requires actual GPU readback");quit(1);return
	var has_tile_profile:=false
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--tile-resource-profile=") and not argument.trim_prefix("--tile-resource-profile=").is_empty(): has_tile_profile=true
		# This smoke is deliberately one authored S/starter/60/ore context.
		# Broader matrices belong to the existing --capture family consumer.
		if argument.begins_with("--directions=") and argument!="--directions=down": push_error("Session smoke uses literal --directions=down");quit(1);return
		if argument.begins_with("--tiers=") and argument!="--tiers=starter": push_error("Session smoke uses literal --tiers=starter");quit(1);return
		if argument.begins_with("--rates=") and argument!="--rates=60": push_error("Session smoke uses literal --rates=60");quit(1);return
		if argument.begins_with("--conditions=") and argument!="--conditions=ore": push_error("Session smoke uses literal --conditions=ore");quit(1);return
	if not has_tile_profile: push_error("Session smoke requires explicit real --tile-resource-profile");quit(1);return
	automated_review_session=true
	directions=["down"];tiers=["starter"];rates=[60];conditions=["ore"]
	await super._run()
	if not session_ready or closing or not is_instance_valid(main): return
	_check(not main.is_processing(),"Smoke advances the same Main session only through normal fixed driver ticks")
	_check(game.save_override==directory+"/state.json" and not directory.is_empty(),"The interactive session owns an isolated progress slot")
	_check(status_label.text.contains("piloto 1×1 em revisão") and status_label.text.contains("progresso separado"),"The player can identify the partial stone pilot and separate progress")
	_check(main.world.region=="forest" and main.world.resources.size()==1,"The inherited session has one declared neutral-region stone")
	if main.world.resources.size()!=1: await _finish();return
	var resource: Dictionary=main.world.resources[0]
	smoke_feet=main.hero;smoke_facing=main.facing;smoke_start=driver.simulated_seconds
	var expected_center:=Vector2(25.0*32.0+16.0,21.0*32.0+16.0)
	var expected_reservation:=Rect2(Vector2(25,21)*32.0,Vector2(32,32))
	var review: Dictionary=main.tile_resource_review_snapshot()
	_check(review.size()==1 and review.has("stone/1x1"),"The explicit profile registers only stone1x1, without publishing other kinds or sizes")
	var pose: Dictionary=main.tile_resource_pose(resource)
	_check(pose.get("enabled",false) and pose.get("valid",false),"Main resolves the actual isolated resource through the candidate variant")
	if not pose.get("valid",false): await _finish();return
	_check(pose.variant_id==str(tile_resource_definition.variant_id) and pose.fixture==false and pose.source_sha256==FileAccess.get_sha256(str(tile_resource_definition.path)),"Main uses the real explicitly selected variant and its frozen original PNG")
	_check(resource.pos==expected_center and pose.logical_ground_center==expected_center and pose.reservation_world==expected_reservation and pose.tile_size==Vector2i.ONE,"The actual resource occupies exactly its declared centered32px cell")
	_check(expected_reservation.encloses(pose.alpha_bounds_world),"All source alpha stays inside the same one-cell reservation")
	_check(Vector2(pose.support_centroid).distance_to(Vector2(pose.ground_anchor_world))<=0.0002 and Vector2(pose.anchor_rounding_offset).abs().x<=0.5001 and Vector2(pose.anchor_rounding_offset).abs().y<=0.5001,"Support and declared ground anchor share the fixed raster transform with bounded pixel rounding")
	_check(Work.heading(smoke_facing)==Vector2.DOWN and Vector2(main.hero)!=Vector2(review_events[0].spawn[0],review_events[0].spawn[1]),"Existing real S movement approaches from the declared spawn without relocating to a fitted origin")
	smoke_setup={"initial_event":review_events[0].duplicate(true),"actual_feet":_xy(smoke_feet),"actual_facing":_xy(smoke_facing),"logical_center":_xy(expected_center),"reservation":[expected_reservation.position.x,expected_reservation.position.y,32,32],"ground_anchor":_xy(pose.ground_anchor_world),"support_centroid":_xy(pose.support_centroid),"variant_id":pose.variant_id,"source":pose.source,"source_sha256":pose.source_sha256,"source_pixel_sha256":pose.source_pixel_sha256}
	DirAccess.make_dir_recursive_absolute(output_root)
	_check_selection("idle_before")
	await _capture_session_frame("idle_before",-1,-1,resource)
	for cycle: int in range(2):
		var hp_before: int=resource.hp
		var energy_before: float=game.energy
		await driver.tap_key(KEY_SPACE)
		_check(main.active_mining_family!=null and main.tool_action_timer==0.475 and main.tool_timeline_contact()==0.190,"S input captures literal475ms duration and190ms contact")
		_check(main.active_work_intent.get("origin")==smoke_feet and main.active_work_intent.get("cell")==ORE_CELL and main.active_work_intent.get("tier")==0,"The actual feet, neighboring whole cell and starter tier are captured before either effect")
		if main.active_mining_family==null: break
		var events:=0
		await _capture_session_frame("action",cycle,0,resource)
		for tick: int in range(1,30):
			var pending: bool=not main.pending_tool_action.is_empty()
			driver.step()
			var contacted: bool=tick>=12 #190ms is first crossed by the200ms tick.
			if pending and main.pending_tool_action.is_empty(): events+=1
			_check(int(resource.hp)==hp_before-(1 if contacted else 0) and float(game.energy)==energy_before-(4.0 if contacted else 0.0),"Independent S tick/HP/cost ledger rejects early or duplicate contact")
			_check(main.pending_tool_action.is_empty()==contacted,"One S pending token is consumed at the independent190ms boundary quantum")
			_check(main.hero==smoke_feet and main.facing==smoke_facing,"Both gestures preserve the actual approach feet and heading")
			_check_selection("cycle%d_tick%d"%[cycle,tick])
			await _capture_session_frame("action" if tick<29 else "idle_endpoint",cycle,tick,resource)
		_check(events==1 and main.active_mining_family==null and main.tool_action_timer==0 and main.attack_timer==0,"Each gesture finishes once and releases its475ms action lock")
		_check(main.motion_snapshot().state=="idle" and int(resource.hp)==hp_before-1 and float(game.energy)==energy_before-4.0,"Each completed S gesture returns to actual idle with one starter hit and cost4")
		smoke_cycles.append({"cycle":cycle,"direction":"down","tier":"starter","rate":60,"duration_seconds":0.475,"contact_seconds":0.190,"token_events":events,"hp_before":hp_before,"hp_after":resource.hp,"energy_before":energy_before,"energy_after":game.energy,"actual_feet":_xy(main.hero)})
		await driver.advance(0.1)
	_check(smoke_cycles.size()==2 and int(resource.hp)==18 and float(game.energy)==92.0,"Two input-driven S gestures complete against the same unbroken centered stone")
	_check(main.hero==smoke_feet and main.facing==smoke_facing and main.tile_resource_last_error.is_empty() and main.semantic_render_errors.is_empty(),"The GPU session used no relocation, unresolved resource pose or semantic fallback")
	for message: String in driver.failures: _check(false,"Real session input:"+message)
	await _capture_session_frame("idle_after",-1,-1,resource)
	await _finish()

func _interactive_hashes() -> Dictionary:
	var result: Dictionary=super._interactive_hashes()
	result["res://tests/test_tile_resource_review_session.gd"]=FileAccess.get_sha256("res://tests/test_tile_resource_review_session.gd")
	return result

func _check_selection(label: String) -> void:
	var selected: Dictionary=main.mining_target_cell_snapshot()
	var actual_cell:=Vector2i(floori(float(main.hero.x)/32.0),floori(float(main.hero.y)/32.0))
	var expected: Vector2i=actual_cell+Vector2i(0,1)
	_check(expected==ORE_CELL and selected.get("cell")==expected and selected.get("rect")==Rect2(Vector2(expected)*32.0+Vector2.ONE,Vector2(30,30)),"Ground selection follows the actual foot cell and S neighbor:"+label)

func _capture_session_frame(stage: String,cycle: int,tick: int,resource: Dictionary) -> void:
	main._process(0.0);main.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	var image: Image=root.get_texture().get_image()
	_check(not image.is_empty() and image.get_size()==Vector2i(960,540),"Actual GPU session readback is an original960x540viewport")
	if image.is_empty(): return
	var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(image.get_data())
	var path: String=output_root+"/session_%03d.png"%smoke_frames.size()
	_check(image.save_png(path)==OK,"Save original GPU session PNG")
	var snapshot: Dictionary=main.motion_snapshot()
	var transform: Transform2D=main.get_global_transform_with_canvas()
	var selected: Dictionary=main.mining_target_cell_snapshot()
	var row: Dictionary={"stage":stage,"cycle":cycle,"action_tick":tick,"nominal_action_seconds":float(tick)/60.0 if tick>=0 else null,"simulation_seconds":driver.simulated_seconds-smoke_start,"path":path,"png_sha256":FileAccess.get_sha256(path),"readback_pixel_sha256":hash.finish().hex_encode(),"readback_format":int(image.get_format()),"actual_feet":_xy(main.hero),"actual_facing":_xy(main.facing),"screen_feet":_xy(transform*Vector2(main.hero)),"canvas_transform":[transform.x.x,transform.x.y,transform.y.x,transform.y.y,transform.origin.x,transform.origin.y],"selection_cell":[selected.cell.x,selected.cell.y] if not selected.is_empty() else [],"hp":resource.hp,"energy":game.energy,"pending":not main.pending_tool_action.is_empty(),"state":snapshot.state,"phase":snapshot.phase,"variant_id":tile_resource_definition.variant_id}
	if main.active_mining_family!=null:
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2.DOWN,"pickaxe",float(snapshot.phase),47,0,true)
		_check(pose.get("valid",false),"GPU session has a complete actual Main body/tool pose")
		row.pose_valid=pose.get("valid",false)
		if pose.get("valid",false):
			row.key=int(pose.sample.frame);row.tool_visible=pose.sample.tool.visible;row.secondary_hand_active=pose.sample.sockets.secondary_active
			row.primary_error=pose.prepared.primary_error;row.secondary_error=pose.prepared.secondary_error
			var seconds: float=float(tick)/60.0
			var expected_key: int=0 if seconds<0.150 else 1 if seconds<0.190 else 2 if seconds<0.230 else 3 if seconds<0.400 else 4
			_check(row.key==expected_key,"GPU smoke key matches independent literal S cadence")
	smoke_frames.append(row)

func _session_report_details() -> Dictionary:
	return {"gpu_session_smoke":{"scope":"Actual optional real-stone1x1 review session, inherited title/prologue and collision-stopped S approach, starter60Hz, two gestures. Subsequent movement is only normal input/ticks; no fitted target, transform edits, art mutation, export, normal publication or personal progress. Every sampled viewport is saved in full. This integration smoke is not artistic or whole-family acceptance.","renderer":DisplayServer.get_name(),"setup":smoke_setup,"cycles":smoke_cycles,"frames":smoke_frames}}
