extends "res://tests/probe_copper_large_approach_distance.gd"
## R8 hypothesis only. Real repeated six approaches; isolated extra fixtures.
## Published stroke remains literal. No Main/Work/core edits or art approval.
const ReachR8=preload("res://scripts/review/cell_reach_r8.gd")
const R8_MAIN="res://tests/review_main_cell_reach_r8.gd"
const ORIGINAL_PROBE_SHA="0a419d5b3ffb4ae3d0472ee4467ae70244c6a21887bc399d492c1cee8482719b"
const EXPECTED_FEET=[Vector2(976.642578125,338.1375732421875),Vector2(976.642578125,345.604248046875),Vector2(913.28515625,338.85614013671875),Vector2(922.5247802734375,346.77581787109375),Vector2(913.8318481445312,401.0029296875),Vector2(917.5651245117188,401.0029296875)]
var boundary_rows: Array[Dictionary]=[]
var auxiliary_rows: Array[Dictionary]=[]
var basic_hits:=0
var basic_denials:=0
var range_badge: Label

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture" and not capture:capture=true
		elif argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture requires GPU");quit(2);return
	var token: String="%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if output_root.is_empty():output_root="res://test-results/cell_reach_R8_"+token
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("NEW bounded evidence directory required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	game=root.get_node("Game");old_override=str(game.save_override)
	if not _check(old_override.is_empty(),"No other progress owner"):await _finish_r8();return
	owned_root="user://cell_reach_R8_"+token
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root)==OK,"Unique isolated progress root"):await _finish_r8();return
	owns_override=true;source_before=_hashes()
	_check(FileAccess.get_sha256("res://tests/probe_copper_large_approach_distance.gd")==ORIGINAL_PROBE_SHA,"Original six-condition probe remains executed frozen source")
	_check(FileAccess.get_sha256("res://tests/test_copper_large_visual_matrix.gd")==MATRIX_SHA and FileAccess.get_sha256("res://tests/test_copper_large_main_flow.gd")==BASE_SHA,"Executed inherited navigation/render/base helpers remain literal")
	_pure_boundaries()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if capture:root.focus_exited.connect(_on_focus_exited)
	capture_environment={"is_gate":false,"hypothesis":"R8 occupant-blind support-to-cell","capture":capture,"display_server":DisplayServer.get_name(),"configured_renderer":ProjectSettings.get_setting("rendering/renderer/rendering_method",""),"rendering_device_available":RenderingServer.get_rendering_device()!=null,"viewport":[960,540],"published_family":PUBLISHED_FAMILY,"published_profile_sha256":PUBLISHED_SHA,"S03_or_front_surface_installed":false}
	if failures.is_empty():
		var stop:=false
		for pair: Array in PROBE_PAIRS:
			for condition: String in CONDITIONS:
				current_case=probe_rows.size();probe_condition=condition;probe_pair_id=str(pair[0]);current_pair=pair.duplicate(true);current_pair[0]=probe_pair_id+"_"+condition
				var directory: String=owned_root+"/case_%02d"%current_case
				if not _check(DirAccess.make_dir_recursive_absolute(directory)==OK,"Fresh basic condition slot"):stop=true;break
				game.save_override=directory+"/state.json"
				print("R8 | basic "+str(current_case+1)+"/6 | "+str(current_pair[0]))
				if not await _basic_condition():stop=true;break
				await _destroy_main()
			if stop:break
		if not stop:await _auxiliary_scene()
	await _finish_r8()

func _create_main() -> bool:
	main=load("res://scenes/main.tscn").instantiate();main.set_script(load(R8_MAIN))
	root.add_child(main);main.set_process(false);driver=Driver.new(main,1.0/60.0)
	if main.music!=null:main.music.set_volume(0)
	await driver.settle()
	var publication: Dictionary=main.mining_family_production_snapshot()
	if not _check(not main.mineral_profile_fixture and publication.get("enabled",false) and publication.get("valid",false) and publication.get("profile_sha256","")==PUBLISHED_SHA and main.mining_family_review_snapshot().is_empty(),"R8 subclass retains actual published mining family without animation review"):return false
	var definitions: Array=[]
	for path: String in [SMALL_VARIANT,LARGE_VARIANT]:definitions.append(JSON.parse_string(FileAccess.get_file_as_string(path)))
	var installed: Dictionary=main.configure_tile_resource_review(definitions)
	if not _check(installed.get("valid",false),"Exact small+large copper deployment, no fitting"):return false
	var snapshot: Dictionary=main.tile_resource_review_snapshot()
	if review_pack.is_empty():review_pack=snapshot.duplicate(true)
	_check(snapshot==review_pack and snapshot.size()==2,"Same two original copper variants each scene")
	review_installs.append({"scene":review_installs.size()+1,"variants":snapshot,"published_mining":publication,"R8_subclass":R8_MAIN})
	var layer:=CanvasLayer.new();main.add_child(layer)
	range_badge=Label.new();range_badge.position=Vector2(14,88);range_badge.add_theme_color_override("font_color",Color("f0c0b0"));layer.add_child(range_badge)
	return true

func _pure_boundaries() -> void:
	var epsilon:=0.01
	var root_cell:=Vector2i(10,10)
	var anchors=[Vector2(303,336),Vector2(305.3431457505,309.3431457505),Vector2(336,307),Vector2(366.6568542495,309.3431457505),Vector2(369,336),Vector2(366.6568542495,362.6568542495),Vector2(336,365),Vector2(305.3431457505,362.6568542495)]
	# Work.DIRECTIONS order E/SE/S/SW/W/NW/N/NE; numeric±.01 safely exceeds
	# float32 coordinate rounding. No visual/pixel tolerance is introduced.
	for index: int in range(8):
		var heading: Vector2=Intent.DIRECTIONS[index]
		for offset: float in [-epsilon,epsilon]:
			var origin: Vector2=anchors[index]+heading*offset
			var native: Dictionary=Intent.capture(origin,heading,"mine","pickaxe",0,1)
			var original: Dictionary=native.duplicate(true)
			var result: Dictionary=ReachR8.assess(native)
			_check(native.cell==root_cell and result.eligible==(offset>0),"R8 boundary±.01 in eight headings:"+str([index,offset]))
			_check(native==original and Intent.validate(native),"Pure range does not modify or forge native intent")
			boundary_rows.append({"heading":heading,"offset":offset,"origin":origin,"decision":result})
	var exact: Dictionary=Intent.capture(Vector2(303,336),Vector2.RIGHT,"mine","pickaxe",0,1)
	_check(ReachR8.assess(exact).eligible,"Literal cardinal distance8 includes its closed boundary")
	var binding: Dictionary=ReachR8.capture(exact)
	_check(ReachR8.matches(binding,exact,exact.origin,"mine"),"Captured range binds canonical validated intent")
	var later: Dictionary=exact.duplicate(true);later.sequence=2
	_check(not ReachR8.matches(binding,later,later.origin,"mine") and not ReachR8.matches(binding,exact,exact.origin,"stone"),"Pure old sequence and map binding refuse")
	var altered: Dictionary=binding.duplicate(true);altered.decision.eligible=false
	_check(not ReachR8.matches(altered,exact,exact.origin,"mine"),"Caller cannot forge cached range decision")
	altered=binding.duplicate(true);altered.schema=1
	_check(not ReachR8.matches(altered,exact,exact.origin,"mine"),"Wrong schema type refuses without a string comparison crash")

func _basic_condition() -> bool:
	var before: int=failures.size()
	var row: Dictionary={"case":current_pair[0],"condition":probe_condition,"pair":probe_pair_id,"completed":false,"is_gate":false}
	probe_rows.append(row)
	if not await _create_main():return false
	if capture and not await _acquire_focus():return false
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):return false
	if not _check(game.select_dungeon_generation(2,CAPABILITIES,SIZES,false).get("valid",false),"Select V2 before first floor"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	main.set_region("mine",Vector2.ZERO,false,1,false)
	_check(main.world.data==canonical.data and main.enemies.size()==canonical.data.enemies.size() and main.world.resources.size()==canonical.data.ores.size()+canonical.data.chests.size(),"Unchanged canonical floor and every generated actor/resource retained")
	if not _check_review_coverage():return false
	var chosen: Dictionary=_matrix_anchor()
	if not _check(not chosen.is_empty(),"Actual generated copper target found without insertion"):return false
	ore_id=str(chosen.id);ore_origin=chosen.tile_origin;target_template=chosen.duplicate(true);neighbors_before=_neighbors()
	_check(ore_id=="ore:1:1:false:1" and ore_origin==Vector2i(29,11),"Exact original target identity")
	var approach: Dictionary=_pair_approach(chosen,current_pair)
	if not _check(approach.valid,"Original declared route accessible") or not await _walk_pair(approach):return false
	row["center_setup_feet"]=_xy(main.hero)
	if probe_condition=="first_collision":
		row["natural_collision_approach"]=await _walk_until_first_collision(approach)
		if not row.natural_collision_approach.completed:return false
	_check(main.hero.distance_to(EXPECTED_FEET[current_case])<0.0001,"Same original six real-input endpoints, no actor placement/fitting")
	await driver.tap_key(KEY_4)
	var status: Dictionary=main.r8_snapshot()
	var expected: bool=current_case not in [0,2]
	_check(status.eligible==expected and status.cell==approach.cell and Intent.validate(main.work_intent("pickaxe")),"New range classifies exact six cells using unchanged valid intent")
	row.merge({"feet":_xy(main.hero),"range":status,"expected_eligible":expected,"mineral_pose":main.tile_resource_pose(chosen),"approach":approach},true)
	current_cycle=0;current_action_tick=-1
	if not await _visual_frame("range_preview"):return false
	if not await _r8_gesture(expected,2,1 if expected else 2,false,true):return false
	if expected:basic_hits+=1
	else:basic_denials+=1
	_check(_neighbors()==neighbors_before and main.world.data==canonical.data and _footprint_count(ore_id)==4,"R8 partial/denied swing never rewrites layout, neighbours or footprint")
	row["strike"]=strike_rows.back();row["completed"]=failures.size()==before
	if current_case==5 and failures.size()==before:
		if not await _fallback_and_lifecycle(approach.cell):return false
	return failures.size()==before

func _r8_gesture(eligible: bool,hp_before: int,hp_after: int,mouse: bool=false,film: bool=false) -> bool:
	var before: int=failures.size();var copper: int=game.count("copper");var xp: int=int(game.skills.mining)
	var original_feet: Vector2=main.hero
	if not mouse:await driver.tap_key(KEY_SPACE)
	var native: Dictionary=main.active_work_intent.duplicate(true)
	var binding: Dictionary=main.r8_binding_snapshot()
	_check(not native.is_empty() and Intent.validate(native) and ReachR8.matches(binding,native,main.hero,main.world.region),"Actual free gesture retains canonical native intent and matching range binding")
	_check(binding.decision.eligible==eligible and main.tool_action_timer>0 and main.active_mining_family!=null,"Gesture starts independent of eligibility using published rigid family")
	current_action_tick=0;current_keys.clear();current_token_events=0
	if film and not await _visual_frame("gesture_start"):return false
	var family: Dictionary=main.active_mining_family.snapshot()
	_check(family.family_id==PUBLISHED_FAMILY and family.intent==native and absf(main.tool_timeline_duration()-0.475)<0.000000001,"Native family/timer/intent unchanged by range guard")
	var contact_tick: int=ceili(main.tool_timeline_contact()*60.0-0.0000001)
	var count:=0;var cost_sum:=0.0;var hp_changes:=0;var previous_hp:=hp_before;var ticks: Array[Dictionary]=[]
	for tick: int in range(1,61):
		var expected_energy: float=_expected_energy_after_tick(driver.dt)
		var pending: bool=not main.pending_tool_action.is_empty();driver.step();current_action_tick=tick
		if pending and main.pending_tool_action.is_empty():current_token_events+=1
		var cost: float=expected_energy-float(game.energy)
		if absf(cost)>0.0001:count+=1;cost_sum+=cost
		var hp: int=game.get_resource_hp(ore_id,2)
		if hp!=previous_hp:hp_changes+=1
		previous_hp=hp
		ticks.append({"tick":tick,"hp":hp,"cost":cost,"pending":not main.pending_tool_action.is_empty()})
		_check(main.hero==original_feet,"R8 does not move actor to satisfy reach")
		if not eligible and tick>=contact_tick:_check(main.active_mining_contact.is_empty() and main.contact_marks.is_empty(),"Denied range has no fallback geometry or FX at/after contact")
		if film and tick in [contact_tick-1,contact_tick,contact_tick+1]:
			if not await _visual_frame("before_contact" if tick<contact_tick else "contact" if tick==contact_tick else "after_contact"):return false
		if main.tool_action_timer<=0:break
	_check(main.pending_tool_action.is_empty() and current_token_events==1 and main.tool_action_timer==0,"Native contact token consumed once for allowed and denied gesture")
	_check(game.get_resource_hp(ore_id,2)==hp_after and hp_changes==(1 if hp_after<hp_before else 0),"Objective shared HP delta at whole-cell event")
	_check(count==(1 if hp_after<hp_before else 0) and absf(cost_sum-(4.0 if hp_after<hp_before else 0))<0.0001,"Exactly4 energy for actual hit; denied/empty/incompatible costs0")
	_check(game.count("copper")==copper and int(game.skills.mining)==xp,"Partial/denied/empty gesture never rewards copper orXP")
	if not eligible:_check(main.active_mining_contact.is_empty() and main.contact_marks.is_empty(),"Denied R8 cannot leave fallback hit geometry/FX")
	strike_rows.append({"case":current_pair[0],"eligible":eligible,"hp_before":hp_before,"hp_after":game.get_resource_hp(ore_id,2),"charged":cost_sum,"debit_count":count,"hp_changes":hp_changes,"native_intent":native,"binding":binding,"family_capture":family,"ticks":ticks})
	if film and not await _visual_frame("idle"):return false
	return failures.size()==before

func _fallback_and_lifecycle(cell: Vector2i) -> bool:
	var far: Vector2=Grid.center(Grid.cell_at(main.hero)+Vector2i(4,0))
	var screen: Vector2=driver.world_to_screen(far)
	if capture:root.warp_mouse(screen);await process_frame
	await driver.mouse_click_world(far)
	var status: Dictionary=main.r8_snapshot()
	_check(main.active_work_intent.cell==cell and not main.active_work_intent.has("pointer_point") and status.cell==Grid.cell_at(far) and not status.eligible and status.reason_code=="pointer_fallback_blocked","Far click exposes requested unavailable cell while native fallback still validates")
	_check(main.mining_target_cell_snapshot().cell==Grid.cell_at(far) and not main.mining_target_cell_snapshot().eligible,"No false gold fallback indicator")
	current_action_tick=-1
	if not await _r8_gesture(false,1,1,true,true):return false
	auxiliary_rows.append({"case":"far_pointer_with_real_ore_in_native_fallback","range":status,"strike":strike_rows.back()})
	# Aim at actual cell without moving actor; begin, cancel through the public
	# lifecycle API before contact, then start a new sequence through input.
	var point:=Vector2(Grid.center(cell).x,main.hero.y)
	if capture:root.warp_mouse(driver.world_to_screen(point));await process_frame
	var motion:=InputEventMouseMotion.new();motion.position=driver.world_to_screen(point)
	Input.parse_input_event(motion);Input.flush_buffered_events()
	await driver.tap_key(KEY_SPACE)
	var old: Dictionary=main.r8_binding_snapshot();var old_intent: Dictionary=main.active_work_intent.duplicate(true)
	_check(old.decision.eligible,"Cancellation starts an otherwise eligible action, not another range refusal")
	main.cancel_tool_action()
	_check(not main.r8_snapshot().binding_active and main.pending_tool_action.is_empty(),"Public cancel deactivates old range binding")
	for tick: int in range(32):driver.step()
	_check(game.get_resource_hp(ore_id,2)==1,"Cancelled gesture has no later contact")
	await driver.tap_key(KEY_SPACE)
	var fresh: Dictionary=main.active_work_intent.duplicate(true)
	_check(fresh.sequence==old_intent.sequence+1 and not ReachR8.matches(old,fresh,main.hero,main.world.region),"New real sequence refuses previous binding")
	var dungeon_before: Dictionary=game.dungeon_state.duplicate(true)
	main.set_region("stone",Vector2(1184,312),false)
	_check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and not main.r8_snapshot().binding_active and not ReachR8.matches(old,old_intent,main.hero,main.world.region),"Public map lifecycle prevents old binding/contact revival")
	for tick: int in range(32):driver.step()
	_check(game.dungeon_state==dungeon_before,"Map-cancelled new gesture never mutates old floor ledgers")
	auxiliary_rows.append({"case":"cancel_map_new_sequence","old_intent":old_intent,"new_intent":fresh,"old_floor_state_unchanged":game.dungeon_state==dungeon_before})
	return failures.is_empty()

func _flat(canvas: CanvasItem) -> void:canvas.draw_rect(Rect2(0,0,4096,4096),Color("48513d"))
func _auxiliary_scene() -> void:
	await _destroy_main()
	var directory: String=owned_root+"/auxiliary"
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	if not await _create_main():return
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):return
	for size: Vector2i in [Vector2i.ONE,Vector2i(2,2)]:
		for kind: String in ["empty","wood"]:
			main.set_region("farm",Vector2(822,700.25),false)
			for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:main.world.get(key).clear()
			main.world.bounds=Vector2(4096,4096);main.world.water_polygon=PackedVector2Array();main.world.set_visual_terrain(_flat,func(_point: Vector2):return false)
			main.enemies.clear();main.npc_states.clear()
			var cell:=Vector2i(26,21);var id: String="review:incompatible:"+str(size)
			if kind!="empty":main.world.resources.append({"id":id,"kind":kind,"hp":2,"tile_origin":cell,"tile_size":size,"pos":Vector2(cell)*32+Vector2(size)*16})
			var point:=Vector2(848,main.hero.y);var event:=InputEventMouseMotion.new();event.position=driver.world_to_screen(point)
			if capture:root.warp_mouse(event.position);await process_frame
			Input.parse_input_event(event);Input.flush_buffered_events();await driver.tap_key(KEY_4)
			var status: Dictionary=main.r8_snapshot();var original: Array=main.world.resources.duplicate(true)
			_check(status.eligible and status.cell==cell,"Same eligible geometry for explicit empty/incompatible1x1/2x2 fixture")
			ore_id=id;current_pair=["aux_"+kind+str(size),"right"];await driver.tap_key(KEY_SPACE)
			# _r8_gesture's tick accounting is independent of floor geometry. These
			# auxiliary fixtures deliberately have no GPU/art/natural-floor claim.
			if not await _r8_gesture(true,2,2,true,false):return
			_check(main.world.resources==original,"Incompatible/empty fixture never changes occupant or footprint")
			auxiliary_rows.append({"case":"explicit_fixture_"+kind,"size":size,"range":status,"strike":strike_rows.back(),"natural_floor_claim":false})

func _visual_frame(stage: String) -> bool:
	var status: Dictionary=main.r8_snapshot()
	if is_instance_valid(range_badge):range_badge.text="R8 · célula disponível (inclusive vazia)" if status.get("eligible",false) else "R8 · Fora do alcance — aproxime-se"
	if not await super._visual_frame(stage):return false
	visual_frames.back()["R8"]=status
	visual_frames.back()["R8_indicator"]=main.mining_target_cell_snapshot()
	_check(not status.get("eligible",false) or main.mining_target_cell_snapshot().get("eligible",false),"Captured indicator cannot contradict R8 availability")
	return true
func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	for path: String in [R8_MAIN,"res://scripts/review/cell_reach_r8.gd","res://tests/test_cell_reach_r8_main.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://docs/evidence/e1_copper2x2_20261029/cell_reach_candidate02/proposal02.json"]:result[path]=FileAccess.get_sha256(path)
	return result
func _finish_r8() -> void:
	await _destroy_main()
	if owns_override:game.save_override=old_override
	var after: Dictionary=_hashes()
	if not source_before.is_empty():_check(source_before==after,"All normal, source, original-probe and new-review files remain unchanged")
	_check(probe_rows.size()==6 and basic_hits==4 and basic_denials==2,"Six real conditions produce exactly4partialhits and2rangerefusals")
	_check(not capture or not sticky_focus_lost,"Optional captures retain focus")
	var report: Dictionary={"schema":"lv_cell_reach_R8_isolated_experiment01","is_gate":false,"hypothesis_accepted":false,"normal_publication":false,"checks":checks,"failures":failures,"experiment_completed":failures.is_empty(),"basic_hits":basic_hits,"basic_denials":basic_denials,"conditions":probe_rows,"boundaries":boundary_rows,"auxiliary":auxiliary_rows,"strikes":strike_rows,"frames":visual_frames,"capture":capture,"environment":capture_environment,"sources_before":source_before,"sources_after":after,"progress_override_restored":not owns_override or str(game.save_override)==old_override,"owned_progress_root":owned_root,"driver_sessions":driver_sessions,"teardowns":teardown_rows,"scope":"R8 hypothesis only. Original six actual input routes/first-collision endpoints with every generated actor/resource retained; published fca2 stroke and copper small/large art unchanged. Basic expected4partialhits/2denials. Supplemental declared dry empty/wood1x1/2x2 fixtures are separate, not generated minerals. Boundary±.01 numerical tests are not comfort/universal coverage. Far click denies native fallback effects; public cancel/map/newsequence guards remain native. No source03/frontFX, art/contact/cycle/range contract/publication approval."}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write R8 report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("R8 EXPERIMENT | cases="+str(probe_rows.size())+" | hits="+str(basic_hits)+" | denied="+str(basic_denials)+" | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
