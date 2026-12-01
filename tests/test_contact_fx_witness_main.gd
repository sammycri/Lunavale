extends "res://tests/test_s03_contact_still_main.gd"
## Four real arrivals, one HP2->1 gesture each; exactly three observations/case.
const FX_MAIN="res://tests/review_main_contact_fx_witness.gd"
const FX_CASES=[
	["S_border",1,"sampled_border","vertex",Vector2(976,362)],
	["S_near",1,"first_collision","overlap",Vector2(977.5,366.5)],
	["E_center",5,"center","overlap",Vector2(938.5,389.5)],
	["E_near",5,"first_collision","overlap",Vector2(942.5,389.5)]]
var fx_rows: Array[Dictionary]=[]
var fx_images: Array[Dictionary]=[]
var fx_spec: Array=[]

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture" and not allow_capture:allow_capture=true
		elif argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root");quit(2);return
	capture=allow_capture
	if capture and DisplayServer.get_name()=="headless":push_error("GPU required for images");quit(2);return
	var token: String="%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if output_root.is_empty():output_root="res://test-results/contact_fx_Main_"+token
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("NEW bounded evidence required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	game=root.get_node("Game");old_override=str(game.save_override)
	if not _check(old_override.is_empty(),"No competing progress owner"):await _finish_fx();return
	owned_root="user://contact_fx_closed_pixels_"+token
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root)==OK,"Exclusive temporary review progress"):await _finish_fx();return
	owns_override=true;source_before=_hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if capture:root.focus_exited.connect(_on_focus_exited)
	for specification: Array in FX_CASES:
		fx_spec=specification;current_case=fx_rows.size();material_index=0
		current_pair=PAIRS[int(fx_spec[1])].duplicate(true);current_pair[0]=fx_spec[0]
		probe_pair_id="south_right" if int(fx_spec[1])==1 else "east_bottom"
		probe_condition=str(fx_spec[2])
		var directory: String=owned_root+"/case_"+str(current_case)
		DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
		print("CONTACT FX | "+str(current_case+1)+"/4 | "+str(fx_spec[0])+" | mechanics=starter0 | expected="+str(fx_spec[3]))
		if not await _fx_case():break
		await _destroy_main()
	await _finish_fx()

func _create_main() -> bool:
	main=load("res://scenes/main.tscn").instantiate();main.set_script(load(FX_MAIN));main.review_display_material=0
	root.add_child(main);main.set_process(false);driver=Driver.new(main,1.0/60.0)
	if main.music!=null:main.music.set_volume(0)
	await driver.settle()
	var publication: Dictionary=main.mining_family_production_snapshot()
	if not _check(publication.get("enabled",false) and publication.get("valid",false) and publication.get("profile_sha256","")==PUBLISHED_SHA and main.mining_family_review_snapshot().is_empty() and not main.mineral_profile_fixture,"Actual official family/clock; opt-in point-only subclass"):return false
	var definitions: Array=[]
	for path: String in [SMALL_VARIANT,LARGE_VARIANT]:definitions.append(JSON.parse_string(FileAccess.get_file_as_string(path)))
	if not _check(main.configure_tile_resource_review(definitions).get("valid",false),"Exact small+large copper variant coverage"):return false
	var layer:=CanvasLayer.new();main.add_child(layer);still_caption=Label.new();still_caption.position=Vector2(14,88);still_caption.add_theme_color_override("font_color",Color("f3d1a0"));layer.add_child(still_caption)
	return true

func _fx_case() -> bool:
	var before: int=failures.size()
	if not await _create_main():return false
	if capture and not await _acquire_focus():return false
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):return false
	if not _check(game.equipment==0 and game.select_dungeon_generation(2,CAPABILITIES,SIZES,false).get("valid",false),"Fresh actual starter and explicit V2 selection"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	main.set_region("mine",Vector2.ZERO,false,1,false)
	_check(main.world.data==canonical.data and main.enemies.size()==canonical.data.enemies.size() and main.world.resources.size()==canonical.data.ores.size()+canonical.data.chests.size(),"Canonical floor and every actor/resource retained")
	var chosen: Dictionary=_matrix_anchor()
	if not _check(not chosen.is_empty(),"Real generated copper found"):return false
	ore_id=str(chosen.id);ore_origin=chosen.tile_origin;target_template=chosen.duplicate(true)
	_check(chosen.hp==2 and game.get_resource_hp(ore_id,2)==2,"Fresh natural HP2, no hit injection or inflation")
	var approach: Dictionary=_pair_approach(chosen,current_pair)
	if not _check(approach.valid,"Original perimeter approach") or not await _walk_pair(approach):return false
	if probe_condition=="first_collision":
		if not (await _walk_until_first_collision(approach)).completed:return false
	elif probe_condition=="sampled_border":
		var trace: Array[Dictionary]=[]
		driver.steer(Vector2.DOWN)
		for tick: int in range(12):
			var previous: Vector2=main.hero;driver.step()
			trace.append({"before":previous,"after":main.hero,"range":main.r8_snapshot()})
			if main.r8_snapshot().eligible or main.hero==previous:break
		driver.release_all();driver.step()
		_check(main.r8_snapshot().eligible,"First sampled R8 eligible stance reached by actual movement")
		border_row={"trace":trace,"scope":"One sampled stance, not continuous boundary coverage"}
	var expected: Vector2={"S_border":Vector2(976.642578125,340.0042419433594),"S_near":Vector2(976.642578125,345.604248046875),"E_center":Vector2(913.8318481445312,401.0029296875),"E_near":Vector2(917.5651245117188,401.0029296875)}[str(fx_spec[0])]
	_check(main.hero.distance_to(expected)<.0001,"Input arrival matches recorded source stance; assertion never sets hero")
	_check(main.r8_snapshot().eligible and main.work_intent("pickaxe").cell==approach.cell,"R8 selects whole requested cell independently of the pixel witness")
	var row: Dictionary={"case":fx_spec[0],"condition":probe_condition,"feet":main.hero,"expected_kind":fx_spec[3],"expected_CPU_point":fx_spec[4],"range":main.r8_snapshot(),"completed":false}
	fx_rows.append(row)
	var feet: Vector2=main.hero
	var hp_before: int=game.get_resource_hp(ore_id,2)
	var copper: int=game.count("copper");var xp: int=int(game.skills.mining)
	var spent:=0.0;var debits:=0
	await driver.tap_key(KEY_4)
	if not _check(main.tool==3 and main.hero==feet,"Actual KEY4 selects pickaxe without moving the recorded stance"):return false
	await driver.tap_key(KEY_SPACE)
	if not _check(main.active_mining_family!=null and main.active_work_intent.tier==0,"Native official starter capture remains active"):
		row["failed_begin_diagnostic"]={"tool":main.tool,"motion":main.motion_snapshot(),"native_intent":main.active_work_intent.duplicate(true)}
		return false
	var event_tick: int=int(ceil(main.tool_timeline_contact()/driver.dt-0.000001))
	for tick: int in range(1,61):
		var expected_energy: float=_expected_energy_after_tick(driver.dt);driver.step()
		var debit: float=expected_energy-float(game.energy)
		if absf(debit)>.0001:debits+=1;spent+=debit
		_check(main.hero==feet and game.equipment==0,"Presentation never moves actor or changes actual tier")
		if tick in [event_tick-1,event_tick,event_tick+1]:
			if not await _fx_frame("before" if tick==event_tick-1 else "at" if tick==event_tick else "after",tick):return false
		if main.tool_action_timer<=0:break
	var snapshot: Dictionary=main.contact_fx_snapshot()
	_check(snapshot.events.size()==1,"One native contact event invokes one presentation witness")
	if snapshot.events.size()==1:
		var event: Dictionary=snapshot.events[0]
		_check(event.success and event.witness.witness and event.witness.kind==str(fx_spec[3]),"Actual closed contact type matches the independently measured pose")
		_check(Vector2(event.witness.point).distance_to(Vector2(fx_spec[4]))<.0001,"Native point agrees with the frozen CPU intersection, not target fitting")
		_check(event.witness.pose_freshly_prepared_at_hit and event.marks_after==event.marks_before+1,"Freshly prepared hit pose supplies exactly one contact mark")
		row["event"]=event
	_check(game.get_resource_hp(ore_id,2)==hp_before-1 and debits==1 and absf(spent-4)<.0001,"Point-only override preserves actual HP2->1 and one energy4 debit")
	_check(game.count("copper")==copper and int(game.skills.mining)==xp and not game.removed.has(ore_id),"Partial hit has no reward/depletion side effects")
	_check(main.pending_tool_action.is_empty() and main.tool_action_timer==0,"Native clock/return completes normally")
	row["completed"]=failures.size()==before;row["cache"]=snapshot.cache
	return failures.size()==before

func _fx_frame(stage: String,tick: int) -> bool:
	if capture and (sticky_focus_lost or not DisplayServer.window_is_focused()):sticky_focus_lost=true;_check(false,"Focus lost before FX image");return false
	still_caption.text="FX CONTATO FECHADO EM REVISÃO · "+str(fx_spec[0])+" · "+stage+"\nS03 apenas K2 estático · E família oficial · mecânica starter0 · sem aceite de ciclo/faixa"
	main._process(0);main.queue_redraw()
	if capture:await process_frame;await RenderingServer.frame_post_draw
	var row: Dictionary={"case":fx_spec[0],"stage":stage,"driver_tick":tick,"actual_elapsed":main.tool_timeline_elapsed(),"motion":main.motion_snapshot(),"feet":main.hero,"camera":main.camera.position,"canvas_transform":main.get_global_transform_with_canvas(),"mineral_pose":main.tile_resource_pose(target_template),"display":main.s03_still_snapshot(),"fx":main.contact_fx_snapshot(),"R8":main.r8_snapshot(),"intent":main.active_work_intent.duplicate(true),"hp":game.get_resource_hp(ore_id,2),"energy":game.energy,"contact_marks":main.contact_marks.duplicate(true),"capture":capture,"is_gate":false}
	if capture:
		_check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Sticky focus immediately before readback")
		var image: Image=root.get_texture().get_image()
		_check(image.get_size()==Vector2i(960,540),"Original full960x540 readback")
		var path: String=output_root+"/fx_%02d.png"%fx_images.size()
		_check(image.save_png(path)==OK,"Save unmodified original FX image")
		var reopened:=Image.new();var okay: bool=reopened.load(path)==OK
		if okay:reopened.convert(image.get_format())
		_check(okay and reopened.get_size()==image.get_size() and reopened.get_data()==image.get_data(),"Lossless original PNG roundtrip")
		_check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Sticky focus immediately after readback")
		row.merge({"path":path,"pixel_sha256":_bytes_sha(image.get_data()),"file_sha256":FileAccess.get_sha256(path),"format":image.get_format(),"dimensions":image.get_size(),"sticky_focus_lost":sticky_focus_lost},true)
	fx_images.append(row)
	return failures.is_empty()

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	for path: String in [FX_MAIN,"res://scripts/review/contact_fx_witness.gd","res://tests/test_contact_fx_witness.gd","res://tests/test_contact_fx_witness_main.gd"]:result[path]=FileAccess.get_sha256(path)
	return result

func _finish_fx() -> void:
	await _destroy_main()
	if owns_override:game.save_override=old_override
	var after: Dictionary=_hashes()
	if not source_before.is_empty():_check(after==source_before,"All original/new source bytes remain stable")
	_check(fx_rows.size()==4 and fx_images.size()==12,"Exactly four contexts/12 observations, not a full cycle film")
	_check(not capture or not sticky_focus_lost,"Focused GPU observations only")
	var report: Dictionary={"schema":"contact_fx_closed_pixels_Main_review01","is_gate":false,"art_accepted":false,"publication":false,"capture":capture,"checks":checks,"failures":failures,"completed":failures.is_empty(),"contexts":fx_rows,"frames":fx_images,"sampled_border":border_row,"sources_before":source_before,"sources_after":after,"save_override_restored":not owns_override or str(game.save_override)==old_override,"owned_progress_root":owned_root,"driver_sessions":driver_sessions,"teardowns":teardown_rows,"scope":"Point-only presentation subclass: four input-reached source stances, actual starterHP2->1/energy4 each, same canonical floor/resources/enemies and official clock. S03K2 is a still fixture only; transitions/cycle/universal visibility/reach/normal publication not accepted. No pixel mask affects logical hit or eligibility."}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write FX report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("CONTACT FX MAIN | contexts="+str(fx_rows.size())+" | observations="+str(fx_images.size())+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
