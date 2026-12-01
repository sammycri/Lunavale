extends "res://tests/test_cell_reach_r8_main.gd"
## PROPOSED FILE during80 freeze. Eight stationary K2 inspections, not a film.
const S03_MAIN="res://tests/review_main_s03_contact_still.gd"
const STILL_NAMES=["starter","copper","iron","lunar"]
var material_index:=0
var context_rows: Array[Dictionary]=[]
var still_images: Array[Dictionary]=[]
var border_row: Dictionary={}
var still_caption: Label
var allow_capture:=false
var still_hits:=0
var still_denials:=0

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture" and not allow_capture:allow_capture=true
		elif argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root");quit(2);return
	if allow_capture and DisplayServer.get_name()=="headless":push_error("GPU required for still images");quit(2);return
	capture=allow_capture
	var token: String="%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if output_root.is_empty():output_root="res://test-results/S03_Main_contact_stills_"+token
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("NEW bounded evidence directory required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	game=root.get_node("Game");old_override=str(game.save_override)
	if not _check(old_override.is_empty(),"No competing progress session"):await _finish_stills();return
	owned_root="user://S03_Main_contact_stills_"+token
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root)==OK,"Exclusive still-review progress"):await _finish_stills();return
	owns_override=true;source_before=_hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if capture:root.focus_exited.connect(_on_focus_exited)
	var stop:=false
	for display_material: int in range(4):
		material_index=display_material
		for condition: String in ["center","first_collision"]:
			current_case=context_rows.size();probe_condition=condition;probe_pair_id="south_right"
			current_pair=PAIRS[1].duplicate(true);current_pair[0]="S03_"+STILL_NAMES[material_index]+"_"+condition
			var directory: String=owned_root+"/case_"+str(current_case)
			DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
			print("S03 STILL | "+str(current_case+1)+"/8 | display="+STILL_NAMES[material_index]+" | mechanics=starter0 | "+condition)
			if not await _context_case():stop=true;break
			await _destroy_main()
		if stop:break
	await _finish_stills()

func _create_main() -> bool:
	main=load("res://scenes/main.tscn").instantiate();main.set_script(load(S03_MAIN))
	main.review_display_material=material_index
	root.add_child(main);main.set_process(false);driver=Driver.new(main,1.0/60.0)
	if main.music!=null:main.music.set_volume(0)
	await driver.settle()
	var publication: Dictionary=main.mining_family_production_snapshot()
	if not _check(publication.get("enabled",false) and publication.get("valid",false) and publication.get("profile_sha256","")==PUBLISHED_SHA and main.mining_family_review_snapshot().is_empty() and not main.mineral_profile_fixture,"Real official family, explicit still-only renderer subclass"):return false
	var definitions: Array=[]
	for path: String in [SMALL_VARIANT,LARGE_VARIANT]:definitions.append(JSON.parse_string(FileAccess.get_file_as_string(path)))
	var installed: Dictionary=main.configure_tile_resource_review(definitions)
	if not _check(installed.get("valid",false),"Exact existing small/large copper geometry"):return false
	var layer:=CanvasLayer.new();main.add_child(layer)
	still_caption=Label.new();still_caption.position=Vector2(14,88);still_caption.add_theme_color_override("font_color",Color("f3d1a0"));layer.add_child(still_caption)
	return true

func _context_case() -> bool:
	var before: int=failures.size()
	if not await _create_main():return false
	if capture and not await _acquire_focus():return false
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):return false
	_check(game.equipment==0,"All four MATERIAL fixtures retain actual mechanical starter tier0")
	if not _check(game.select_dungeon_generation(2,CAPABILITIES,SIZES,false).get("valid",false),"V2 selected explicitly before floor"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	main.set_region("mine",Vector2.ZERO,false,1,false)
	_check(main.world.data==canonical.data and main.enemies.size()==canonical.data.enemies.size() and main.world.resources.size()==canonical.data.ores.size()+canonical.data.chests.size(),"Real canonical scene retains every actor/resource")
	var chosen: Dictionary=_matrix_anchor()
	if not _check(not chosen.is_empty(),"Original generated copper found"):return false
	ore_id=str(chosen.id);ore_origin=chosen.tile_origin;target_template=chosen.duplicate(true)
	_check(ore_id=="ore:1:1:false:1" and chosen.hp==2,"Original target/HP, never enlarged to preserve high-tier contact")
	var approach: Dictionary=_pair_approach(chosen,current_pair)
	if not _check(approach.valid,"Original south path reachable") or not await _walk_pair(approach):return false
	if probe_condition=="first_collision":
		var collision: Dictionary=await _walk_until_first_collision(approach)
		if not collision.completed:return false
	var reference_index: int=0 if probe_condition=="center" else 1
	_check(main.hero.distance_to(EXPECTED_FEET[reference_index])<0.0001,"Exact recorded feet from input; no pose/ore placement")
	await driver.tap_key(KEY_4)
	var eligible: bool=bool(main.r8_snapshot().eligible)
	_check(eligible==(probe_condition=="first_collision"),"R8 denied far/allowed near stays unchanged")
	var row: Dictionary={"case":current_pair[0],"display_material":STILL_NAMES[material_index],"mechanical_tier":game.equipment,"condition":probe_condition,"feet":main.hero,"range":main.r8_snapshot(),"mineral_pose":main.tile_resource_pose(chosen),"source_static_only":true,"cycle_accepted":false,"completed":false}
	context_rows.append(row)
	if not await _still_strike(eligible,material_index==0,false):return false
	if eligible:still_hits+=1
	else:still_denials+=1
	row["strike"]=strike_rows.back();row["completed"]=failures.size()==before
	if material_index==0 and probe_condition=="center" and failures.size()==before:await _sample_first_R8_boundary(approach)
	return failures.size()==before

func _still_strike(eligible: bool,neighbors: bool,border: bool) -> bool:
	var before: int=failures.size();var feet: Vector2=main.hero;var energy_debits:=0;var spent:=0.0
	var hp_before: int=game.get_resource_hp(ore_id,2);var xp: int=int(game.skills.mining);var copper: int=game.count("copper")
	await driver.tap_key(KEY_SPACE)
	var native: Dictionary=main.active_work_intent.duplicate(true)
	if not _check(main.active_mining_family!=null and Intent.validate(native) and native.tier==0 and game.equipment==0,"Actual official starter capture/intent, no material-tier gameplay swap"):return false
	var family: Dictionary=main.active_mining_family.snapshot()
	_check(family.family_id==PUBLISHED_FAMILY and family.intent==native and absf(main.tool_timeline_contact()-0.190)<0.000000001 and absf(main.tool_timeline_duration()-0.475)<0.000000001,"Official family type, native tier and190/475ms clock unchanged")
	var states: Array[Dictionary]=[];var saw_contact:=false
	for tick: int in range(1,61):
		var expected_energy: float=_expected_energy_after_tick(driver.dt)
		driver.step()
		var debit: float=expected_energy-float(game.energy)
		if absf(debit)>0.0001:energy_debits+=1;spent+=debit
		_check(main.hero==feet and game.equipment==0,"Still renderer never moves actor or alters mechanical tier")
		var key: int=main.active_mining_family.key_for_elapsed(main.tool_timeline_elapsed()) if main.active_mining_family!=null else -1
		if (neighbors and tick in [11,14]) or tick==12:
			var stage: String="sampled_border_contact" if border else "before_K2_official_K1" if tick==11 else "after_K2_official_K3" if tick==14 else "S03_K2_CONTACT_STILL"
			if not await _still_frame(stage):return false
			var picture: Dictionary=still_images.back()
			states.append(picture)
			if tick==12:
				saw_contact=true
				_check(key==2 and picture.display.enabled and picture.display.pose.valid,"Displayed K2 is AuthoredContactPose sample, not canonical fallback")
				_check(picture.display.pose.mechanical_tier==0 and picture.display.material_display_only==STILL_NAMES[material_index],"Displayed material is separate from unchanged mechanical tier")
			else:_check(not picture.display.enabled,"K1/K3 return to official rendering without claiming transition approval")
		if main.tool_action_timer<=0:break
	_check(saw_contact and main.pending_tool_action.is_empty() and main.tool_action_timer==0,"Native single gesture/contact/return completes")
	_check(game.get_resource_hp(ore_id,2)==hp_before-(1 if eligible else 0) and energy_debits==(1 if eligible else 0) and absf(spent-(4.0 if eligible else 0))<0.0001,"Same R8 HP/cost: near partial hit4, far free0, no forced HP")
	_check(game.count("copper")==copper and int(game.skills.mining)==xp,"No rewards on partial/refused still experiment")
	strike_rows.append({"case":current_pair[0],"sampled_border":border,"material_display_only":STILL_NAMES[material_index],"mechanical_tier":0,"feet":feet,"eligible":eligible,"intent":native,"family_capture":family,"hp_before":hp_before,"hp_after":game.get_resource_hp(ore_id,2),"charged":spent,"debit_count":energy_debits,"observations":states})
	return failures.size()==before

func _sample_first_R8_boundary(approach: Dictionary) -> void:
	var start: Vector2=main.hero
	var trace: Array[Dictionary]=[]
	driver.steer(Vector2.DOWN)
	var reached:=false
	for tick: int in range(12):
		var previous: Vector2=main.hero;driver.step()
		var status: Dictionary=main.r8_snapshot()
		trace.append({"tick":tick,"before":previous,"after":main.hero,"range":status})
		if status.eligible:reached=true;break
		if main.hero==previous:break
	driver.release_all();driver.step()
	border_row={"attempted":true,"start":start,"trace":trace,"reached_by_input":reached,"scope":"First sampled eligible stance from farcenter at60Hz. Not exactR8 boundary or universal comfort coverage."}
	if not reached:return
	_check(main.r8_snapshot().eligible and main.work_intent("pickaxe").cell==approach.cell,"First sampled eligible stance stays same selected cell")
	current_pair[0]="S03_starter_first_sampled_R8_eligible"
	border_row["feet"]=main.hero
	border_row["completed"]=await _still_strike(true,false,true)

func _still_frame(stage: String) -> bool:
	if capture and (sticky_focus_lost or not DisplayServer.window_is_focused()):sticky_focus_lost=true;_check(false,"Focus lost before still");return false
	var status: Dictionary=main.r8_snapshot()
	still_caption.text="S03 CONTATO ESTÁTICO EM REVISÃO · material visual "+STILL_NAMES[material_index]+" · mecânica starter0\n"+("R8 permite célula inteira" if status.eligible else "R8 nega alcance · gesto vazio")+" · "+stage+" · K1/K3/transições não aprovados"
	main._process(0);main.queue_redraw()
	if capture:await process_frame;await RenderingServer.frame_post_draw
	var motion: Dictionary=main.motion_snapshot()
	var display: Dictionary=main.s03_still_snapshot()
	var row: Dictionary={"stage":stage,"case":current_pair[0],"display_material":STILL_NAMES[material_index],"mechanical_tier":game.equipment,"motion":motion,"native_intent":main.active_work_intent.duplicate(true),"display":display,"R8":status,"indicator":main.mining_target_cell_snapshot(),"feet":main.hero,"camera":main.camera.position,"canvas_transform":main.get_global_transform_with_canvas(),"mineral_pose":main.tile_resource_pose(target_template),"hp":game.get_resource_hp(ore_id,2),"energy":game.energy,"contact_marks":main.contact_marks.duplicate(true),"pending":not main.pending_tool_action.is_empty(),"actual_elapsed":main.tool_timeline_elapsed(),"actual_key":display.actual_key,"capture":capture,"tick_usec":Time.get_ticks_usec(),"no_added_guides_or_shadow":true}
	_check(main.still_last_error.is_empty(),"No authored-contact source/composition fallback error")
	if capture:
		_check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Sticky focus before original readback")
		var image: Image=root.get_texture().get_image()
		_check(image.get_size()==Vector2i(960,540),"Full unmodified960x540 still")
		var path: String=output_root+"/still_%02d.png"%still_images.size()
		_check(image.save_png(path)==OK,"Save full original still")
		var reopened:=Image.new();var okay: bool=reopened.load(path)==OK
		if okay:reopened.convert(image.get_format())
		_check(okay and reopened.get_size()==image.get_size() and reopened.get_data()==image.get_data(),"Original PNG exact pixel roundtrip")
		_check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Sticky focus after readback")
		row.merge({"path":path,"pixel_sha256":_bytes_sha(image.get_data()),"file_sha256":FileAccess.get_sha256(path),"format":image.get_format(),"dimensions":image.get_size(),"sticky_focus_lost":sticky_focus_lost},true)
	still_images.append(row)
	return failures.is_empty()

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	for path: String in [S03_MAIN,"res://tests/test_s03_contact_still_main.gd","res://assets/art/action_v6/mining_reach_pilot01/body/down/manual03/rig_still_pending01.json","res://assets/art/action_v6/mining_reach_pilot01/body/down/manual03/render02/body_base.png","res://assets/art/action_v6/mining_reach_pilot01/body/down/manual03/render02/hands_front.png","res://scripts/review/authored_contact_pose.gd"]:result[path]=FileAccess.get_sha256(path)
	return result

func _finish_stills() -> void:
	await _destroy_main()
	if owns_override:game.save_override=old_override
	var after: Dictionary=_hashes()
	if not source_before.is_empty():_check(after==source_before,"All registered source/runtime/art bytes stable")
	_check(context_rows.size()==8 and still_hits==4 and still_denials==4,"Eight material-context stills preserve4nearhits/4farrefusals with mechanical tier0")
	_check(still_images.size()==12+(1 if border_row.get("reached_by_input",false) else 0),"Only12declared still observations plus optional firsteligible sample")
	_check(not capture or not sticky_focus_lost,"Focused still session")
	var report: Dictionary={"schema":"lv_S03_Main_contact_still_review01","is_gate":false,"art_accepted":false,"cycle_accepted":false,"publication":false,"checks":checks,"failures":failures,"completed":failures.is_empty(),"capture":capture,"contexts":context_rows,"sampled_border":border_row,"stills":still_images,"strikes":strike_rows,"sources_before":source_before,"sources_after":after,"save_override_restored":not owns_override or str(game.save_override)==old_override,"owned_progress_root":owned_root,"driver_sessions":driver_sessions,"teardowns":teardown_rows,"scope":"Main S03K2 contactSTILL only, AuthoredContactPose prepare+normal resolve/draw/partition. Official family/clock/intent/mechanical tierstarter0 remain native; four materials are visual fixture sources only. Original far/firstcollision stances reached through input, canonical floor/all actors retained, no HP/pose/target fitting or artificial effect freeze. K1/K3 remain literal official and transitions are expressly unapproved. No overlaid18x10guides or newshadow. Optional firsteligibleR8sample is from walking, not universal boundary comfort proof. No gameplaytier4/continuouscycle/art/publication acceptance."}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write still report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("S03 MAIN CONTACT STILL | contexts="+str(context_rows.size())+" | stills="+str(still_images.size())+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
