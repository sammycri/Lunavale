extends "res://tests/test_cell_reach_r8_main.gd"
## Combined S5 body and closed-raster FX witness review. Fixed steps, not movie
## FPS. Natural navigation always60Hz; gesture delta30/60/144 after stance freeze.
const S5_MAIN="res://tests/review_main_s5_materials01.gd"
const SourceShelf=preload("res://scripts/review/mining_s_cycle_source01.gd")
const MaterialShelf=preload("res://scripts/review/mining_s_materials_source01.gd")
const AuthoredCycle=preload("res://scripts/review/authored_cycle_pose.gd")
const FROZEN_ANCESTORS={
	"res://tests/review_main_s5_authored_cycle01.gd":"00cc6e992e0d51d5980cae80986dce9a2659ad00790e927c932961d6fec1343d",
	"res://tests/review_main_s5_fx_combined01.gd":"132cfbb22c1f690b4dfd084e3e57e7bf690c6ba12e0e36f38eda5e00a2dc0043",
	"res://scripts/review/mining_s_cycle_source01.gd":"e41c7a4b131ff354beb861800ec217b0e50697d87ac721780250d399e4cf592d",
	"res://scripts/review/authored_cycle_pose.gd":"7bb3c480f2ac818bc2f48d04852a7149404bbc1ebb677c01875dc9b43f54ea0c",
	"res://tests/test_s5_fx_combined_main01.gd":"af436ec6f64831c1fbba0a456f29a863ae238de0eb874728955816b85b4b7694"}
var material_tier:=0
var selected_tier_expected:=0
var progression: Array[Dictionary]=[]
var gesture_rate:=60
var case_capture:=false
var only60:=false
var contexts: Array[Dictionary]=[]
var frames: Array[Dictionary]=[]
var lifecycle: Array[Dictionary]=[]
var stance_reference: Dictionary={}
var cycle_caption: Label
var hits:=0
var denials:=0

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture" and not capture:capture=true
		elif argument=="--only-60" and not only60:only60=true
		elif argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --capture, --only-60 and one --evidence-root");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("GPU required for original images");quit(2);return
	var token: String="%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if output_root.is_empty():output_root="res://test-results/S5_materials_Main_cycle_"+token
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Fresh bounded output required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	game=root.get_node("Game");old_override=str(game.save_override)
	if not _check(old_override.is_empty(),"No competing progress owner"):await _finish_cycle();return
	owned_root="user://S5_materials_Main_cycle_"+token
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root)==OK,"Exclusive progress root"):await _finish_cycle();return
	owns_override=true;source_before=_hashes()
	for path: String in FROZEN_ANCESTORS:
		if not _check(FileAccess.get_sha256(path)==FROZEN_ANCESTORS[path],"Exact accepted ancestor:"+path):await _finish_cycle();return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if capture:root.focus_exited.connect(_on_focus_exited)
	var stop:=false
	var rates: Array[int]=[]
	if only60:rates.append(60)
	else:rates.append(30);rates.append(60);rates.append(144)
	for tier: int in range(4):
		material_tier=tier
		for rate: int in rates:
			gesture_rate=rate;case_capture=capture and rate==60
			for condition: String in ["center","first_eligible","first_collision"]:
				current_case=contexts.size();probe_condition=condition;probe_pair_id="south_right"
				current_pair=PAIRS[1].duplicate(true);current_pair[0]="S5_%s_%d_%s"%[MaterialShelf.MATERIALS[tier],rate,condition]
				var directory: String=owned_root+"/case_"+str(current_case)
				if not _check(DirAccess.make_dir_recursive_absolute(directory)==OK,"Fresh case slot"):stop=true;break
				game.save_override=directory+"/state.json"
				print("S5 MATERIALS | "+str(current_pair[0])+" | native tier="+str(tier)+" | gesture="+str(rate))
				if not await _cycle_case():stop=true;break
				if rate==rates.back() and condition=="first_collision":
					if not await _cancel_lifecycle():stop=true;break
				await _destroy_main()
			if stop:break
		if stop:break
	await _finish_cycle()

func _create_main() -> bool:
	main=load("res://scenes/main.tscn").instantiate();main.set_script(load(S5_MAIN))
	root.add_child(main);main.set_process(false);driver=Driver.new(main,1.0/60.0)
	if main.music!=null:main.music.set_volume(0)
	await driver.settle()
	var pub: Dictionary=main.mining_family_production_snapshot()
	if not _check(pub.get("enabled",false) and pub.get("valid",false) and pub.get("profile_sha256","")==PUBLISHED_SHA and main.mining_family_review_snapshot().is_empty() and not main.mineral_profile_fixture,"Normal published family remains official; source subclass opt-in only"):return false
	var shelf: Dictionary=main.material_source.snapshot()
	if not _check(shelf.valid and shelf.error.is_empty() and shelf.loads==1 and shelf.profile_loads==1 and shelf.verified_images==6 and shelf.cached_textures==6 and shelf.parsed_keys==5 and shelf.materials==4,"Four literal materials plus shared five body poses verified and cached once"):return false
	var definitions: Array=[]
	for path: String in [SMALL_VARIANT,LARGE_VARIANT]:definitions.append(JSON.parse_string(FileAccess.get_file_as_string(path)))
	if not _check(main.configure_tile_resource_review(definitions).get("valid",false),"Same original copper geometry installed"):return false
	var layer:=CanvasLayer.new();main.add_child(layer)
	cycle_caption=Label.new();cycle_caption.position=Vector2(14,88);cycle_caption.add_theme_color_override("font_color",Color("f3d1a0"));layer.add_child(cycle_caption)
	return true

func _cycle_case() -> bool:
	var before: int=failures.size()
	if not await _create_main():return false
	if case_capture and not await _acquire_focus():return false
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):return false
	_check(game.equipment==0 and game.world_seed==81427 and game.day==1,"Real fresh solo starter save");
	if not _reach_tier(material_tier):return false
	selected_tier_expected=material_tier
	if not _check(game.select_dungeon_generation(2,CAPABILITIES,SIZES,false).get("valid",false),"Explicit V2 selected before floor"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	main.set_region("mine",Vector2.ZERO,false,1,false)
	_check(main.world.data==canonical.data and main.enemies.size()==canonical.data.enemies.size() and main.world.resources.size()==canonical.data.ores.size()+canonical.data.chests.size(),"Every actual generated actor/resource retained")
	var chosen: Dictionary=_matrix_anchor()
	if not _check(not chosen.is_empty(),"Actual generated copper selected"):return false
	ore_id=str(chosen.id);ore_origin=chosen.tile_origin;target_template=chosen.duplicate(true);neighbors_before=_neighbors()
	_check(ore_id=="ore:1:1:false:1" and int(chosen.hp)==2 and _footprint_count(ore_id)==4,"Original HP2 copper identity and2x2 reservation")
	var approach: Dictionary=_pair_approach(chosen,current_pair)
	if not _check(approach.valid,"Original south route accessible") or not await _walk_pair(approach):return false
	_check(main.hero.distance_to(EXPECTED_FEET[0])<0.0001,"Same original center feet reached by navigation60Hz")
	await driver.tap_key(KEY_4)
	_check(main.tool==3 and game.equipment==material_tier,"Actual hotbar key4 explicitly selects intended real material before Space")
	var walk_trace: Array[Dictionary]=[]
	if probe_condition=="first_eligible":
		driver.steer(Vector2.DOWN)
		for tick: int in range(12):
			var previous: Vector2=main.hero;driver.step()
			var status: Dictionary=main.r8_snapshot()
			walk_trace.append({"tick":tick,"before":previous,"after":main.hero,"R8":status})
			if status.eligible:break
			if main.hero==previous:break
		driver.release_all();driver.step()
		if not _check(not walk_trace.is_empty() and bool(walk_trace.back().R8.eligible),"First sampled R8 eligible stance reached by normal walking"):return false
		_check(walk_trace.size()==1 or not walk_trace[walk_trace.size()-2].R8.eligible,"Previous sampled walking stance was denied")
	elif probe_condition=="first_collision":
		var collision: Dictionary=await _walk_until_first_collision(approach)
		if not collision.completed:return false
		_check(main.hero.distance_to(EXPECTED_FEET[1])<0.0001,"Same first natural collision feet, without placement")
	var eligible: bool=probe_condition!="center"
	_check(main.r8_snapshot().eligible==eligible and main.work_intent("pickaxe").cell==approach.cell,"Unmodified R8 classification and same selected cell")
	if stance_reference.has(probe_condition):_check(main.hero==stance_reference[probe_condition],"All gesture rates use identical naturally reached stance")
	else:stance_reference[probe_condition]=main.hero
	driver.dt=1.0/gesture_rate
	var row: Dictionary={"case":current_pair[0],"condition":probe_condition,"gesture_rate":gesture_rate,"navigation_rate":60,"feet":main.hero,"R8":main.r8_snapshot(),"walk_trace":walk_trace,"approach":approach,"mechanical_tier":game.equipment,"completed":false}
	contexts.append(row)
	if not await _cycle_frame("approach_idle",-1):return false
	if not await _strike_cycle(eligible):return false
	if eligible:hits+=1
	else:denials+=1
	_check(_neighbors()==neighbors_before and main.world.data==canonical.data and _footprint_count(ore_id)==(0 if eligible and material_tier>0 else 4),"No unrelated damage/layout mutation; depleted ore releases all four cells")
	if eligible and material_tier>0:
		for cell: Vector2i in _cells():_check(not main.world.navigation.is_point_solid(cell) and main.world.walkable(Grid.center(cell)),"Normal depletion releases navigation/collision:"+str(cell))
	row["strike"]=strike_rows.back();row["completed"]=failures.size()==before
	return failures.size()==before

func _strike_cycle(eligible: bool) -> bool:
	var before: int=failures.size();var feet: Vector2=main.hero;var direction: Vector2=main.facing
	var hp_before: int=game.get_resource_hp(ore_id,2);var copper: int=game.count("copper");var xp: int=int(game.skills.mining)
	var charges:=0;var spent:=0.0;var changes:=0;var previous_hp: int=hp_before;var token_count:=0
	await driver.tap_key(KEY_SPACE)
	var native: Dictionary=main.active_work_intent.duplicate(true);var pending: Dictionary=main.pending_tool_action.duplicate(true)
	if not _check(main.active_mining_family!=null and main.tool_action_timer>0 and Intent.validate(native) and native.tier==material_tier and game.equipment==material_tier,"Native official material capture independent of allowed/denied range"):return false
	var family: Dictionary=main.active_mining_family.snapshot()
	_check(family.family_id==PUBLISHED_FAMILY and family.intent==native and absf(main.tool_timeline_contact()-.190)<0.000000001 and absf(main.tool_timeline_duration()-.475)<0.000000001,"Native family intent and475/190ms duration/contact unchanged")
	_check(int(pending.get("strength",-1))==1+material_tier,"Pending force is the genuine captured material strength")
	# Guard has no material fixture and does not silently replace other tiers.
	_check(not main._s5_active("hero",Vector2.DOWN,"pickaxe",47,-1) and not main._s5_active("hero",Vector2.DOWN,"pickaxe",47,4) and not main._s5_active("hero",Vector2.UP,"pickaxe",47,material_tier) and not main._s5_active("hero",Vector2.DOWN,"hoe",47,material_tier),"Out-of-domain tier/view/action cannot enter authored family")
	var keys: Array[int]=[];var states: Array[Dictionary]=[];var completed_tick:=-1
	if not await _cycle_frame("cycle_start",0):return false
	var start_display: Dictionary=main.s5_cycle_snapshot()
	_check(start_display.enabled and start_display.source_key==0 and start_display.native_key==0,"Actual captured cycle begins in native/source K0")
	if start_display.enabled and start_display.source_key==0:keys.append(0)
	for tick: int in range(1,ceili(.475*gesture_rate)+2):
		if gesture_rate==60 and probe_condition=="first_eligible" and tick==5:
			if not await _pause_resume():return false
			if not await _selection_change():return false
		var expected_energy: float=_expected_energy_after_tick(driver.dt)
		var was_pending: bool=not main.pending_tool_action.is_empty()
		driver.step()
		if was_pending and main.pending_tool_action.is_empty():token_count+=1
		var debit: float=expected_energy-float(game.energy)
		if absf(debit)>.0001:charges+=1;spent+=debit
		var hp: int=game.get_resource_hp(ore_id,2)
		if hp!=previous_hp:changes+=1
		previous_hp=hp
		_check(main.hero==feet and main.facing==direction and game.equipment==selected_tier_expected,"Actor feet/direction remain frozen; selected tier follows declared public upgrade")
		var display: Dictionary=main.s5_cycle_snapshot()
		if main.tool_action_timer>0:
			var elapsed: float=main.tool_timeline_elapsed()
			var index: int=AuthoredCycle.key_for_elapsed(elapsed)
			_check(display.enabled and display.pose.get("valid",false) and display.source_key==index and display.native_key==index,"Native body clock/source key agree for every active sample")
			var native_motion: Dictionary=main.motion_snapshot()
			var native_pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2(native_motion.vector),"pickaxe",float(native_motion.phase),47,material_tier,false)
			_check(native_pose.get("valid",false) and int(native_pose.get("sample",{}).get("frame",-1))==index,"Normal family body/V3 frame still agrees with authored clock")
			_check(main.active_work_intent==native and main.action_equipment_tier==material_tier and main.tool_action_facing==direction and display.display_tier==material_tier,"Frozen native intent/captured tier/facing preserved")
			if elapsed<.190:_check(main.pending_tool_action==pending,"Pending token immutable before native contact")
			else:_check(main.pending_tool_action.is_empty(),"Native token consumed at/after190ms")
			_check(display.pose.contact_checked==(index==2),"Source contact claim restricted to K2")
			if index==4:_check(not display.pose.tool_visible and display.pose.commands.filter(func(command: Dictionary):return command.kind=="equipment").is_empty(),"K4 exact own idle has zero equipment commands")
			if index not in keys:keys.append(index)
		else:_check(not display.enabled and main.active_mining_family==null and main.active_work_intent.is_empty(),"Native completion disables authored source and clears family/intent")
		_check(display.last_error.is_empty() and display.source.loads==1 and display.source.cached_textures==6 and display.source.profile_loads==1,"No fallback/source error or repeated image parse during action")
		if not eligible and tick>=ceili(.190*gesture_rate):_check(main.active_mining_contact.is_empty(),"Denied range never gains authored contact")
		if not await _cycle_frame("cycle_tick",tick):return false
		states.append({"tick":tick,"elapsed":display.actual_elapsed,"native_key":display.native_key,"source_key":display.source_key,"enabled":display.enabled,"pending":not main.pending_tool_action.is_empty(),"hp":hp,"debit":debit})
		if main.tool_action_timer<=0:completed_tick=tick;break
	_check(keys==[0,1,2,3,4],"All five source/native keys visited in order")
	_check(completed_tick==ceili(.475*gesture_rate-.0000001),"Native duration ends on first simulation step reaching475ms")
	_check(main.pending_tool_action.is_empty() and main.tool_action_timer==0 and token_count==1,"Single gesture475ms returns idle with one native token consumption")
	_check(game.get_resource_hp(ore_id,2)==(maxi(0,hp_before-(1+material_tier)) if eligible else hp_before) and changes==(1 if eligible else 0) and charges==(1 if eligible else 0) and absf(spent-(4.0 if eligible else 0))<.0001,"One native strength1+tier hit and4energy debit; denied0/0, no inflated HP")
	var depleted: bool=eligible and material_tier>0
	_check(game.count("copper")==copper+(1 if depleted else 0) and int(game.skills.mining)==xp+(8 if depleted else 0),"Normal depletion rewards exactly one copper and8 miningXP; partial/denied0")
	_check(bool(game.removed.get(ore_id,false))==depleted,"Native HP2 ore is removed for strength2..4, never preserved for artwork")
	var fx: Dictionary=main.contact_fx_snapshot()
	_check(fx.events.size()==(1 if eligible else 0),"One witness per allowed native event, no witness for denied gesture")
	if eligible and fx.events.size()==1:
		var event: Dictionary=fx.events[0]
		var point: Vector2=Vector2(976,362) if probe_condition=="first_eligible" else Vector2(977.5,366.5)
		_check(event.success and event.witness.get("witness",false) and not event.PresentationRefused,"Combined S5 contact has a real raster witness")
		_check(event.witness.kind==("vertex" if probe_condition=="first_eligible" else "overlap") and Vector2(event.replacement).distance_to(point)<.0001,"Combined cycle preserves independently measured corner/overlap point")
		_check(event.witness.body_source_mode=="S5_full_cycle_K2" and event.witness.pose_freshly_prepared_at_hit and event.witness.captured_tier==material_tier and event.witness.display_tier==material_tier and event.witness.source==main.material_source.head(material_tier).source and event.witness.metal_palette==main.material_source.head(material_tier).metal_rgba32,"Witness freshly prepares actual S5 K2 at native effect event")
		_check(event.hp_before==2 and event.hp_after==(0 if material_tier>0 else 1) and is_equal_approx(event.energy_before-event.energy_after,4.0) and event.marks_after==event.marks_before+1,"FX location cannot change HP, cost or mark cardinality")
	for tick: int in range(3):driver.step()
	_check(main.tool_action_timer==0 and main.pending_tool_action.is_empty() and not main.s5_cycle_snapshot().enabled and main.motion_snapshot().equipment_kind.is_empty(),"Idle later has no tool/source residue")
	_check(game.count("copper")==copper+(1 if depleted else 0) and int(game.skills.mining)==xp+(8 if depleted else 0) and game.get_resource_hp(ore_id,2)==(maxi(0,hp_before-(1+material_tier)) if eligible else hp_before) and main.contact_fx_snapshot().events.size()==(1 if eligible else 0),"No delayed second HP/reward/witness event after recovery")
	_check(main.contact_marks.is_empty(),"Contact spark expires normally before later idle")
	if not eligible:_check(main.active_mining_contact.is_empty() and main.contact_marks.is_empty(),"Denied gesture leaves no contact/FX")
	if not await _cycle_frame("idle_after",-1):return false
	strike_rows.append({"case":current_pair[0],"rate":gesture_rate,"dt":driver.dt,"completed_tick":completed_tick,"timing_kind":"deterministic fixed simulation delta, not measured presentation FPS","feet":feet,"eligible":eligible,"native_intent":native,"family":family,"captured_tier":material_tier,"selected_tier_after":game.equipment,"hp_before":hp_before,"hp_after":game.get_resource_hp(ore_id,2),"hp_changes":changes,"charged":spent,"debits":charges,"token_count":token_count,"visited_keys":keys,"states":states,"fx":fx})
	return failures.size()==before

func _fund_upgrade() -> bool:
	var tier: int=game.equipment
	if tier<0 or tier>=3:return false
	var costs: Array=[{"copper":5,"wood":4},{"iron":6,"wood":6},{"crystal":8,"gear":2}]
	var receipt: String="review:S5_materials:"+str(current_case)+":"+str(tier)+":"+str(progression.size())
	var funded: Dictionary=game.grant_reward(receipt,{"source":"story","items":costs[tier],"money":100+tier*100},false)
	if not _check(funded.get("success",false),"Declared isolated progress grants exact upgrade cost"):return false
	if not _check(game.upgrade() and game.equipment==tier+1,"Public Game.upgrade consumes exact cost and selects next material"):return false
	progression.append({"receipt":receipt,"from":tier,"to":game.equipment,"items_granted_then_consumed":costs[tier],"money_granted_then_consumed":100+tier*100,"scope":"Owned review progress only; no target/body/HP adjustment"})
	return true

func _reach_tier(tier: int) -> bool:
	while game.equipment<tier:
		if not _fund_upgrade():return false
	return _check(game.equipment==tier,"Requested material reached only through public upgrades")

func _selection_change() -> bool:
	var before: int=failures.size();var intent: Dictionary=main.active_work_intent.duplicate(true)
	var pending: Dictionary=main.pending_tool_action.duplicate(true);var elapsed: float=main.tool_timeline_elapsed()
	await driver.tap_key(KEY_1)
	_check(main.tool==0 and main.active_work_intent==intent and main.pending_tool_action==pending and main.tool_timeline_elapsed()==elapsed,"Actual key1 slot change leaves committed mining gesture intact")
	if game.equipment<3:
		if not _fund_upgrade():return false
	else:
		var packed: Dictionary=game.pack()
		_check(not game.upgrade() and game.pack()==packed,"Lunar cap rejects upgrade without mutating progress")
	selected_tier_expected=game.equipment
	var display: Dictionary=main.s5_cycle_snapshot()
	_check(display.enabled and display.display_tier==material_tier and display.mechanical_tier==material_tier and main.active_work_intent==intent and main.pending_tool_action==pending and main.tool_timeline_elapsed()==elapsed,"Selected-tier upgrade never changes captured material, intent, clock or pending strength")
	lifecycle.append({"case":"slot_and_selected_tier_change","captured":material_tier,"selected":game.equipment,"slot":main.tool,"elapsed":elapsed,"completed":failures.size()==before})
	return failures.size()==before

func _pause_resume() -> bool:
	var before: int=failures.size();var elapsed: float=main.tool_timeline_elapsed();var intent: Dictionary=main.active_work_intent.duplicate(true);var pending: Dictionary=main.pending_tool_action.duplicate(true);var feet: Vector2=main.hero
	var hp: int=game.get_resource_hp(ore_id,2);var energy: float=game.energy
	await driver.tap_key(KEY_ESCAPE)
	_check(main.ui.modal,"Real Escape pauses active source cycle")
	for tick: int in range(4):driver.step()
	_check(main.tool_timeline_elapsed()==elapsed and main.active_work_intent==intent and main.pending_tool_action==pending and main.hero==feet and game.get_resource_hp(ore_id,2)==hp and game.energy==energy,"Pause freezes native/source clock, intent, pending, feet, HP and energy")
	if not await driver.activate_button("Continuar"):return false
	_check(not main.ui.modal and main.tool_timeline_elapsed()==elapsed and main.s5_cycle_snapshot().enabled,"Real pause-menu resume retains exact cycle stage")
	lifecycle.append({"case":"pause_resume_before_contact","elapsed":elapsed,"intent":intent,"pending":pending,"completed":failures.size()==before})
	return failures.size()==before

func _cancel_lifecycle() -> bool:
	var before: int=failures.size();var hp: int=game.get_resource_hp(ore_id,2)
	var events_before: int=main.contact_fx_snapshot().events.size()
	await driver.tap_key(KEY_4);await driver.tap_key(KEY_SPACE)
	_check(main.s5_cycle_snapshot().enabled,"Map cancellation begins an actual authored S cycle")
	var ledger: Dictionary=game.dungeon_state.duplicate(true)
	main.set_region("stone",Vector2(1184,312),false)
	for tick: int in range(ceili(.6/driver.dt)):driver.step()
	_check(not main.s5_cycle_snapshot().enabled and main.active_mining_family==null and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and game.dungeon_state==ledger,"Public map transition cancels entire source cycle without old-floor delayed damage")
	_check(main.contact_fx_snapshot().events.size()==events_before,"Map-cancelled gesture creates no delayed witness")
	lifecycle.append({"case":"map_cancel_before_contact","old_hp":hp,"ledger_unchanged":game.dungeon_state==ledger})
	await driver.tap_key(KEY_4);await driver.tap_key(KEY_SPACE)
	_check(main.tool_action_timer>0 and main.s5_cycle_snapshot().enabled,"Title cancellation begins a fresh native S cycle")
	main.show_title()
	for tick: int in range(ceili(.6/driver.dt)):driver.step()
	_check(main.active_mining_family==null and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and main.tool_action_timer==0 and not main.s5_cycle_snapshot().enabled and game.dungeon_state==ledger,"Public title cancellation cannot revive source tool or old contact")
	_check(main.contact_fx_snapshot().events.size()==events_before,"Title-cancelled gesture creates no delayed witness")
	lifecycle.append({"case":"title_cancel_before_contact","completed":failures.size()==before})
	return failures.size()==before

func _cycle_frame(stage: String,tick: int) -> bool:
	if case_capture and (sticky_focus_lost or not DisplayServer.window_is_focused()):sticky_focus_lost=true;_check(false,"Focus lost before S5 frame");return false
	cycle_caption.text="S5 CICLO COMPLETO EM REVISÃO · material "+MaterialShelf.MATERIALS[material_tier]+" · "+probe_condition+" · "+str(gesture_rate)+" passos/s\n475ms / contato190ms · "+stage+" · FX no contato fechado em revisão"
	main._process(0);main.queue_redraw()
	if case_capture:await process_frame;await RenderingServer.frame_post_draw
	var display: Dictionary=main.s5_cycle_snapshot()
	var row: Dictionary={"case":current_pair[0],"stage":stage,"action_tick":tick,"simulation_rate":gesture_rate,"navigation_rate":60,"simulation_seconds":driver.simulated_seconds,"wall_tick_usec":Time.get_ticks_usec(),"display":display,"motion":main.motion_snapshot(),"feet":main.hero,"R8":main.r8_snapshot(),"pending":main.pending_tool_action.duplicate(true),"native_contact":main.active_mining_contact.duplicate(true),"contact_FX":main.contact_marks.duplicate(true),"fx_witness":main.contact_fx_snapshot(),"hp":game.get_resource_hp(ore_id,2),"energy":game.energy,"mineral_pose":main.tile_resource_pose(target_template),"camera":main.camera.position,"canvas_transform":main.get_global_transform_with_canvas(),"capture":case_capture,"timing_claim":"fixed-step functional sampling only; not real-time movie FPS"}
	_check(display.last_error.is_empty(),"No source draw/partition error")
	if case_capture:
		_check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Focused original viewport readback")
		var image: Image=root.get_texture().get_image()
		_check(image.get_size()==Vector2i(960,540),"Original whole960x540 viewport")
		var path: String=output_root+"/frame_%03d.png"%frames.size()
		_check(image.save_png(path)==OK,"Save original S5 frame")
		var reopened:=Image.new();var okay: bool=reopened.load(path)==OK
		if okay:reopened.convert(image.get_format())
		_check(okay and reopened.get_data()==image.get_data(),"Exact original PNG pixel roundtrip")
		_check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Focus preserved after readback")
		row.merge({"path":path,"file_sha256":FileAccess.get_sha256(path),"pixel_sha256":_bytes_sha(image.get_data()),"dimensions":image.get_size(),"format":image.get_format()},true)
	frames.append(row)
	return failures.is_empty()

func _pin_graph(path: String,result: Dictionary,seen: Dictionary) -> void:
	if seen.has(path):return
	seen[path]=true
	_check(FileAccess.file_exists(path),"Transitive source exists:"+path)
	if not FileAccess.file_exists(path):return
	result[path]=FileAccess.get_sha256(path)
	var regex:=RegEx.new()
	regex.compile('res://[^"\r\n]+\\.(gd|tscn|tres)')
	for matched: RegExMatch in regex.search_all(FileAccess.get_file_as_string(path)):
		_pin_graph(matched.get_string(),result,seen)

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	var seen: Dictionary={}
	for path: String in [S5_MAIN,"res://tests/test_s5_materials_main01.gd","res://tests/review_main_s5_authored_cycle01.gd","res://tests/test_s5_authored_cycle_main01.gd","res://tests/test_s5_fx_combined_main01.gd","res://scripts/review/mining_s_materials_source01.gd","res://scenes/main.tscn"]:_pin_graph(path,result,seen)
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(SourceShelf.FIXTURE))
	result[SourceShelf.FIXTURE]=FileAccess.get_sha256(SourceShelf.FIXTURE)
	for path: String in raw.source_authority:result[path]=FileAccess.get_sha256(path)
	for path: String in raw.source_pins:result[path]=FileAccess.get_sha256(path)
	var profile: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PUBLISHED_PROFILE))
	for path: String in profile.source_hashes:result[path]=FileAccess.get_sha256(path)
	return result

func _finish_cycle() -> void:
	await _destroy_main()
	if owns_override:game.save_override=old_override
	var after: Dictionary=_hashes()
	if not source_before.is_empty():_check(after==source_before,"Every normal/runtime/source/helper/art byte remains stable")
	var expected: int=12 if only60 else 36
	_check(contexts.size()==expected and hits==expected*2/3 and denials==expected/3,"All declared stance/rate cases complete with two allowed and one denied per rate")
	_check(lifecycle.size()==16,"Four materials each pause/resume and slot/tier change, plus map/title cancellation")
	_check(not capture or not sticky_focus_lost,"Focused capture session")
	var report: Dictionary={"schema":"lv_S5_four_material_Main_review01","publication":false,"art_accepted":false,"range_accepted":false,"FX_accepted":false,"completed":failures.is_empty(),"checks":checks,"failures":failures,"only60":only60,"capture":capture,"contexts":contexts,"frames":frames,"strikes":strike_rows,"lifecycle":lifecycle,"progression_fixtures":progression,"hits":hits,"denials":denials,"sources_before":source_before,"sources_after":after,"owned_progress_root":owned_root,"save_override_restored":not owns_override or str(game.save_override)==old_override,"driver_sessions":driver_sessions,"teardowns":teardown_rows,"scope":"Opt-in five-key S4materials, literal published PNGs and shared body. Official family475/190ms, captured-tier intent/pending/strength unchanged. Public funded upgrades only in isolated progress; no oreHP inflation. Three naturally walked stances use navigation60Hz, then gesture delta30/60/144; --only-60 explicitly narrows to12cases. GPU images only60Hz cases and original full viewports. Fixed driver steps are not measured presentation FPS or a human playtest. Closed-raster contact witness affects presentation only, with independently measured sampled vertex/overlap expectations. No normal publication, other view approval or real-time FPS claim."}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write S5 report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("S5 MAIN CYCLE | contexts="+str(contexts.size())+" | frames="+str(frames.size())+" | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
