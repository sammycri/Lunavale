extends "res://tests/test_cell_reach_r8_main.gd"
## Diagnostic native Main K1/K2/K3 triplets, not an accepted authored cycle.
const SE_MAIN="res://tests/review_main_se02_contact_still01.gd"
const SECache=preload("res://scripts/review/mining_se02_still_source.gd")
const NormalRender=preload("res://scripts/semantic_renderer.gd")
var rate:=60
var only60:=false
var case_capture:=false
var contexts: Array[Dictionary]=[]
var observations: Array[Dictionary]=[]
var stance_reference: Dictionary={}
var caption: Label
var hits:=0
var denials:=0

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg=="--only-60" and not only60:only60=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only --capture, --only-60 and one --evidence-root");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("GPU required for originals");quit(2);return
	var token: String="%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if output_root.is_empty():output_root="res://test-results/SE02_Main_contact_still_"+token
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Fresh bounded output required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	game=root.get_node("Game");old_override=str(game.save_override)
	if not _check(old_override.is_empty(),"No competing progress owner"):await _finish_se();return
	owned_root="user://SE02_Main_contact_still_"+token
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root)==OK,"Exclusive diagnostic progress root"):await _finish_se();return
	owns_override=true;source_before=_hashes()
	_check(FileAccess.get_sha256("res://tests/probe_copper_large_approach_distance.gd")==ORIGINAL_PROBE_SHA and FileAccess.get_sha256("res://tests/test_copper_large_visual_matrix.gd")==MATRIX_SHA and FileAccess.get_sha256("res://tests/test_copper_large_main_flow.gd")==BASE_SHA,"Exact inherited native navigation/geometry/input helpers")
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if capture:root.focus_exited.connect(_on_focus_exited)
	var rates: Array[int]=[]
	if only60:rates.append(60)
	else:rates.append(30);rates.append(60);rates.append(144)
	var stop:=false
	for next_rate: int in rates:
		rate=next_rate;case_capture=capture and rate==60
		for condition: String in ["center","first_eligible","first_collision"]:
			current_case=contexts.size();probe_condition=condition;probe_pair_id="southeast_corner"
			current_pair=PAIRS[8].duplicate(true);current_pair[0]="SE02_%d_%s"%[rate,condition]
			var directory: String=owned_root+"/case_"+str(current_case)
			if not _check(DirAccess.make_dir_recursive_absolute(directory)==OK,"Fresh case slot"):stop=true;break
			game.save_override=directory+"/state.json"
			print("SE02 MAIN STILL | "+str(current_pair[0])+" | starter0 | navigation60Hz")
			if not await _case():stop=true;break
			await _destroy_main()
		if stop:break
	await _finish_se()

func _create_main() -> bool:
	main=load("res://scenes/main.tscn").instantiate();main.set_script(load(SE_MAIN))
	root.add_child(main);main.set_process(false);driver=Driver.new(main,1.0/60.0)
	if main.music!=null:main.music.set_volume(0)
	await driver.settle()
	var publication: Dictionary=main.mining_family_production_snapshot()
	if not _check(publication.get("enabled",false) and publication.get("valid",false) and publication.get("profile_sha256","")==PUBLISHED_SHA and main.mining_family_review_snapshot().is_empty() and not main.mineral_profile_fixture,"Official mining family remains native, no cycle review installed"):return false
	var source: Dictionary=main.se_source.snapshot()
	if not _check(source.valid and source.error.is_empty() and source.loads==1 and source.cached_textures==3 and source.verified_images==3,"Accepted SE02 source verified and cached once per Main"):return false
	var normal: Dictionary=NormalRender.prepare(main.se_source.sample,main.se_source.equipment,Vector2(120.25,180.375),47)
	_check(not normal.get("valid",false) and normal.get("reason_code")=="noncanonical_contact","Normal pickaxe renderer still rejects authored ground source honestly")
	var definitions: Array=[]
	for path: String in [SMALL_VARIANT,LARGE_VARIANT]:definitions.append(JSON.parse_string(FileAccess.get_file_as_string(path)))
	if not _check(main.configure_tile_resource_review(definitions).get("valid",false),"Original copper take02 geometry installed without fitting"):return false
	var layer:=CanvasLayer.new();main.add_child(layer);caption=Label.new();caption.position=Vector2(14,88);caption.add_theme_color_override("font_color",Color("f3d1a0"));layer.add_child(caption)
	return true

func _case() -> bool:
	var before: int=failures.size()
	if not await _create_main():return false
	if case_capture and not await _acquire_focus():return false
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):return false
	_check(game.equipment==0 and game.world_seed==81427 and game.day==1,"Fresh real starter0 save")
	if not _check(game.select_dungeon_generation(2,CAPABILITIES,SIZES,false).get("valid",false),"Explicit V2 before floor"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	main.set_region("mine",Vector2.ZERO,false,1,false)
	_check(main.world.data==canonical.data and main.enemies.size()==canonical.data.enemies.size() and main.world.resources.size()==canonical.data.ores.size()+canonical.data.chests.size(),"Canonical floor, every actor and resource retained")
	var chosen: Dictionary=_matrix_anchor()
	if not _check(not chosen.is_empty(),"Original generated copper selected"):return false
	ore_id=str(chosen.id);ore_origin=chosen.tile_origin;target_template=chosen.duplicate(true);neighbors_before=_neighbors()
	_check(ore_id=="ore:1:1:false:1" and int(chosen.hp)==2 and game.get_resource_hp(ore_id,2)==2 and _footprint_count(ore_id)==4,"Original HP2 target and four-cell reservation")
	var approach: Dictionary=_pair_approach(chosen,current_pair)
	if not _check(approach.valid,"Original SE approach reachable") or not await _walk_pair(approach):return false
	_check(main.hero.distance_to(EXPECTED_FEET[2])<.0001,"Original SE center endpoint reached through input")
	await driver.tap_key(KEY_4)
	_check(main.tool==3 and game.equipment==0,"Real key4 before Space")
	var trace: Array[Dictionary]=[]
	if probe_condition=="first_eligible":
		driver.steer(Vector2.ONE)
		for tick: int in range(12):
			var previous: Vector2=main.hero;driver.step();var status: Dictionary=main.r8_snapshot()
			trace.append({"tick":tick,"before":previous,"after":main.hero,"R8":status})
			if status.eligible:break
			if main.hero==previous:break
		driver.release_all();driver.step()
		if not _check(not trace.is_empty() and bool(trace.back().R8.eligible),"First sampled R8 eligible stance reached by SE walking"):return false
		_check(trace.size()==1 or not trace[trace.size()-2].R8.eligible,"Previous sampled SE step still denied")
	elif probe_condition=="first_collision":
		var collision: Dictionary=await _walk_until_first_collision(approach)
		if not collision.completed:return false
		_check(main.hero.distance_to(EXPECTED_FEET[3])<.0001,"Original first natural SE collision feet, no repositioning")
	var eligible: bool=probe_condition!="center"
	_check(main.r8_snapshot().eligible==eligible and main.work_intent("pickaxe").cell==approach.cell,"Unchanged R8 and same selected cell")
	if stance_reference.has(probe_condition):_check(main.hero==stance_reference[probe_condition],"Same naturally reached stance across action deltas")
	else:stance_reference[probe_condition]=main.hero
	driver.dt=1.0/rate
	var row: Dictionary={"case":current_pair[0],"rate":rate,"navigation_rate":60,"condition":probe_condition,"feet":main.hero,"walk_trace":trace,"R8":main.r8_snapshot(),"approach":approach,"completed":false}
	contexts.append(row)
	if not await _gesture(eligible):return false
	if eligible:hits+=1
	else:denials+=1
	_check(_neighbors()==neighbors_before and main.world.data==canonical.data and _footprint_count(ore_id)==4,"Partial/denied event keeps all geometry/actors/neighbours intact")
	row["strike"]=strike_rows.back();row["completed"]=failures.size()==before
	return failures.size()==before

func _gesture(eligible: bool) -> bool:
	var before: int=failures.size();var feet: Vector2=main.hero;var direction: Vector2=main.facing
	var hp: int=game.get_resource_hp(ore_id,2);var copper: int=game.count("copper");var xp: int=int(game.skills.mining)
	await driver.tap_key(KEY_SPACE)
	var native: Dictionary=main.active_work_intent.duplicate(true);var pending: Dictionary=main.pending_tool_action.duplicate(true)
	if not _check(main.active_mining_family!=null and Intent.validate(native) and native.tier==0 and int(pending.get("strength",-1))==1,"Actual starter family/intent/strength captured independent of R8 eligibility"):return false
	_check(native.cell==ore_origin+Vector2i(current_pair[2]) and ReachR8.matches(main.r8_binding_snapshot(),native,feet,main.world.region),"Actual captured intent retains declared cell and native R8 binding")
	var family: Dictionary=main.active_mining_family.snapshot()
	_check(family.family_id==PUBLISHED_FAMILY and family.intent==native and absf(main.tool_timeline_duration()-.475)<.000000001 and absf(main.tool_timeline_contact()-.190)<.000000001,"Native SE475/190ms clock remains official")
	var contact_tick: int=ceili(.190*rate-.0000001);var before_tick: int=contact_tick-1;var after_tick: int=ceili(.230*rate-.0000001)
	var debit_count:=0;var spent:=0.0;var hp_changes:=0;var previous_hp:=hp;var tokens:=0;var samples: Array[Dictionary]=[]
	for tick: int in range(1,ceili(.475*rate)+2):
		var expected_energy: float=_expected_energy_after_tick(driver.dt);var was_pending: bool=not main.pending_tool_action.is_empty()
		driver.step()
		if was_pending and main.pending_tool_action.is_empty():tokens+=1
		var debit: float=expected_energy-float(game.energy)
		if absf(debit)>.0001:debit_count+=1;spent+=debit
		var next_hp: int=game.get_resource_hp(ore_id,2)
		if next_hp!=previous_hp:hp_changes+=1
		previous_hp=next_hp
		_check(main.hero==feet and main.facing==direction and game.equipment==0,"Hero feet/direction/tier never fitted to source or mineral")
		if main.tool_action_timer>0:
			_check(main.active_work_intent==native and main.action_equipment_tier==0,"Frozen native intent and captured tier unchanged")
			if main.tool_timeline_elapsed()<.190:_check(main.pending_tool_action==pending,"Pending data unchanged before contact")
			else:_check(main.pending_tool_action.is_empty(),"Pending consumed once at native event")
		if tick in [before_tick,contact_tick,after_tick]:
			var stage: String="before_normal_K1" if tick==before_tick else "at_authored_SE02_K2" if tick==contact_tick else "after_normal_K3"
			if not await _frame(stage,tick):return false
			var picture: Dictionary=observations.back()
			samples.append(picture)
			_check(picture.display.actual_key==(2 if tick==contact_tick else 1 if tick==before_tick else 3),"Triplet samples actual native K1/K2/K3")
			_check(picture.display.enabled==(tick==contact_tick),"Authored SE02 source only replaces K2; neighbours use normal")
			if tick==contact_tick:_check(picture.display.pose.get("valid",false) and picture.pixel_diagnostic.get("observer_context_valid",false),"Fresh K2 source/observer context valid; gap or missing witness does not fail this diagnostic")
		if main.tool_action_timer<=0:break
	_check(samples.size()==3,"Every position retains before/at/after including bad visual results")
	_check(main.pending_tool_action.is_empty() and main.active_work_intent.is_empty() and main.active_mining_family==null and main.tool_action_timer==0 and tokens==1,"Native gesture completes with one consumed token")
	_check(game.get_resource_hp(ore_id,2)==hp-(1 if eligible else 0) and hp_changes==(1 if eligible else 0) and debit_count==(1 if eligible else 0) and absf(spent-(4.0 if eligible else 0))<.0001,"Same one allowed HP2→1/cost4; denied0/0 regardless of optical gap")
	_check(game.count("copper")==copper and int(game.skills.mining)==xp,"No partial-hit/denied rewards")
	_check(main.se_last_error.is_empty() and main.se_source.snapshot().loads==1,"No authored source fallback or repeated parse")
	for tick: int in range(3):driver.step()
	_check(not main.se02_still_snapshot().enabled and main.pending_tool_action.is_empty() and main.motion_snapshot().equipment_kind.is_empty(),"Return to normal idle without authored source residue")
	strike_rows.append({"case":current_pair[0],"rate":rate,"eligible":eligible,"feet":feet,"intent":native,"family":family,"hp_before":hp,"hp_after":game.get_resource_hp(ore_id,2),"charged":spent,"debits":debit_count,"hp_changes":hp_changes,"token_count":tokens,"triplet":samples,"timing_scope":"Fixed driver delta; not measured presentation FPS","optical_result_is_not_required_to_pass":true})
	return failures.size()==before

func _frame(stage: String,tick: int) -> bool:
	if case_capture and (sticky_focus_lost or not DisplayServer.window_is_focused()):sticky_focus_lost=true;_check(false,"Focus lost before SE02 diagnostic frame");return false
	caption.text="SE02 CONTATO ESTÁTICO EM REVISÃO · starter0 · "+probe_condition+"\n"+stage+" · K1/K3 normais · alcance/contato/FX sob diagnóstico"
	main._process(0);main.queue_redraw()
	if case_capture:await process_frame;await RenderingServer.frame_post_draw
	var display: Dictionary=main.se02_still_snapshot()
	var pixel: Dictionary=main.se02_pixel_observation(_resource(ore_id))
	var motion: Dictionary=main.motion_snapshot()
	var normal: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2(motion.vector),"pickaxe",float(motion.phase),47,0,false)
	_check(normal.get("valid",false),"Native family reference remains valid at K1/K2/K3")
	var reference: Dictionary={"valid":normal.get("valid",false),"actually_displayed":not display.enabled,"scope":"Normal family is actually displayed at K1/K3. At K2 this is an explicit reference only, not the displayed authored SE02 pose."}
	if normal.get("valid",false):reference.merge({"frame":normal.sample.frame,"equipment_path":normal.equipment.path,"working_edge":normal.prepared.working_edge,"contact_expected":normal.prepared.contact_expected},true)
	var row: Dictionary={"case":current_pair[0],"stage":stage,"rate":rate,"navigation_rate":60,"action_tick":tick,"feet":main.hero,"camera":main.camera.position,"canvas_transform":main.get_global_transform_with_canvas(),"display":display,"motion":motion,"normal_family_reference":reference,"pixel_diagnostic":pixel,"R8":main.r8_snapshot(),"indicator":main.mining_target_cell_snapshot(),"native_intent":main.active_work_intent.duplicate(true),"pending":main.pending_tool_action.duplicate(true),"native_contact":main.active_mining_contact.duplicate(true),"normal_FX_unmodified":main.contact_marks.duplicate(true),"resource":_resource(ore_id).duplicate(true),"mineral_pose":main.tile_resource_pose(_resource(ore_id)),"hp":game.get_resource_hp(ore_id,2),"energy":game.energy,"capture":case_capture,"wall_tick_usec":Time.get_ticks_usec(),"scope":"K2 graft diagnostic only; every visual gap retained, no FX replacement or cycle acceptance."}
	_check(display.last_error.is_empty(),"No authored draw/partition source error")
	if case_capture:
		_check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Focused full original readback")
		var image: Image=root.get_texture().get_image();var path: String=output_root+"/still_%02d.png"%observations.size()
		_check(image.get_size()==Vector2i(960,540) and image.save_png(path)==OK,"Save whole unmodified960x540 triplet frame")
		var reopened:=Image.new();var okay: bool=reopened.load(path)==OK
		if okay:reopened.convert(image.get_format())
		_check(okay and reopened.get_data()==image.get_data(),"Original PNG exact pixel roundtrip")
		_check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Focus remains clean after readback")
		row.merge({"path":path,"file_sha256":FileAccess.get_sha256(path),"pixel_sha256":_bytes_sha(image.get_data()),"dimensions":image.get_size(),"format":image.get_format()},true)
	observations.append(row)
	return failures.is_empty()

func _pin_graph(path: String,pins: Dictionary,seen: Dictionary) -> void:
	if seen.has(path):return
	seen[path]=true
	_check(FileAccess.file_exists(path),"Transitive source exists:"+path)
	if not FileAccess.file_exists(path):return
	pins[path]=FileAccess.get_sha256(path)
	var regex:=RegEx.new();regex.compile('res://[^"\r\n]+\\.(gd|tscn|tres)')
	for matched: RegExMatch in regex.search_all(FileAccess.get_file_as_string(path)):_pin_graph(matched.get_string(),pins,seen)

func _hashes() -> Dictionary:
	var pins: Dictionary=super._hashes();var seen: Dictionary={}
	for path: String in [SE_MAIN,"res://tests/test_se02_contact_main_still01.gd","res://scenes/main.tscn","res://tests/review_main_s03_contact_still.gd"]:_pin_graph(path,pins,seen)
	for path: String in [SECache.FIXTURE,SECache.ACCEPTANCE]:pins[path]=FileAccess.get_sha256(path)
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(SECache.FIXTURE))
	for group: String in ["source_authority","source_pins"]:
		for path: String in raw[group]:pins[path]=FileAccess.get_sha256(path)
	var profile: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PUBLISHED_PROFILE))
	for path: String in profile.source_hashes:pins[path]=FileAccess.get_sha256(path)
	return pins

func _finish_se() -> void:
	await _destroy_main()
	if owns_override:game.save_override=old_override
	var after: Dictionary=_hashes()
	if not source_before.is_empty():_check(after==source_before,"All normal/source/accepted S4/code/image bytes stable through diagnostic")
	var expected: int=3 if only60 else 9
	_check(contexts.size()==expected and hits==expected*2/3 and denials==expected/3,"All declared natural stance/rate cases complete with two allowed and one denied each")
	_check(observations.size()==expected*3,"All before/at/after diagnostics retained")
	var png_count:=0
	for row: Dictionary in observations:
		if row.has("path"):png_count+=1
	_check(png_count==(9 if capture else 0),"Exactly nine original60Hz PNGs, no simulated-FPS movie claim")
	_check(not capture or not sticky_focus_lost,"Focused diagnostic captures")
	var report: Dictionary={"schema":"lv_SE02_Main_contact_still_diagnostic01","publication":false,"art_accepted":false,"cycle_accepted":false,"range_accepted":false,"FX_accepted":false,"completed":failures.is_empty(),"checks":checks,"failures":failures,"only60":only60,"capture":capture,"contexts":contexts,"observations":observations,"strikes":strike_rows,"sources_before":source_before,"sources_after":after,"owned_progress_root":owned_root,"save_override_restored":not owns_override or str(game.save_override)==old_override,"driver_sessions":driver_sessions,"teardowns":teardown_rows,"scope":"Native R8 Main, starter0, original canonical copperHP2 take02/all actors. AuthoredSE02 helper only K2; other keys/views normal. Three natural stances, navigation60Hz and fixed gesture delta30/60/144. Exactly nine60Hz triplet PNGs when capture. Read-only source-metal/rock/own-actor visibility/gap and actual target partition diagnostics, even when no contact exists. Normal FX is recorded and never corrected. No target/hero/resource movement, HP inflation, tool stretching, family disguise, normal publication or authored-cycle acceptance. Fixed steps are not measured real-time FPS."}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write diagnostic report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("SE02 MAIN STILL DIAGNOSTIC | cases="+str(contexts.size())+" | PNGs="+str(png_count)+" | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
