extends "res://tests/test_r2_se_materials_main04.gd"
## Bounded joint diagnostic, not an eight-view publication or optical pass gate.
## Original generated resource never replaced, moved or fitted. Native input only.
const MINING8_MAIN="res://tests/review_main_neighbor8_SW8_02.gd"
const Neighbor=preload("res://scripts/review/cell_neighbor8_01.gd")
const DepthWitnessTest=preload("res://scripts/review/contact_fx_witness_depth01.gd")
const FREEZE8="res://docs/evidence/e1_mining_sw8_20261030/Main_freeze02.json"
const DIRECTIONS8=["down_left"]
const PAIR_INDICES8=[9]
const BASELINE24_FEET={"down|center":"(976.6426, 338.1376)","down|first_R2_eligible":"(976.6426, 345.6042)","down|first_collision":"(976.6426, 346.9969)","down_right|center":"(913.2852, 338.8561)","down_right|first_R2_eligible":"(919.8849, 345.4559)","down_right|first_collision":"(922.5248, 346.9975)","right|center":"(913.8318, 401.0029)","right|first_R2_eligible":"(917.5651, 401.0029)","right|first_collision":"(918.9943, 401.0029)","up_right|center":"(914.5901, 430.0027)","up_right|first_R2_eligible":"(922.5098, 422.083)","up_right|first_collision":"(923.8298, 421.0002)","up|center":"(976.6426, 430.7759)","up|first_R2_eligible":"(976.6426, 421.4426)","up|first_collision":"(976.6426, 421.0051)","up_left|center":"(1007.001, 431.3226)","up_left|first_R2_eligible":"(997.7617, 422.083)","up_left|first_collision":"(996.4418, 421.0002)","left|center":"(1005.135, 400.9483)","left|first_R2_eligible":"(1001.401, 400.9483)","left|first_collision":"(1001.0, 400.9483)","down_left|center":"(1007.001, 339.2154)","down_left|first_R2_eligible":"(1000.402, 345.8152)","down_left|first_collision":"(999.0817, 346.9959)"}
# Independent literal oracle, not read from candidate display or family clock.
const CONTACTS8={"down":190,"down_right":190,"right":140,"up_right":140,"up":140,"up_left":140,"left":140,"down_left":190}
var expected_pins8: Dictionary={}
var planned8: Array[Dictionary]=[]
var blocked8: Array[Dictionary]=[]
var active_direction8:=""
var capture_stage_counts8: Dictionary={}
var setup8_ready:=false
var visual_results8: Array[Dictionary]=[]

func _run() -> void:
	var options8: Dictionary={}
	for argument8: String in OS.get_cmdline_user_args():
		var option8: String=argument8.get_slice("=",0)
		if options8.has(option8):push_error("Duplicate diagnostic option:"+option8);quit(2);return
		options8[option8]=true
		if argument8=="--capture":capture=true
		elif argument8=="--only-60":only60=true
		elif argument8.begins_with("--evidence-root="):output_root=argument8.trim_prefix("--evidence-root=")
		else:push_error("Only --capture, --only-60, --evidence-root");quit(2);return
	if capture and (not only60 or DisplayServer.get_name()=="headless"):push_error("Capture requires real GPU plus explicit --only-60");quit(2);return
	var token8: String="%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if output_root.is_empty():output_root="res://test-results/R2_mining8_Main_"+token8
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("NEW bounded test-results output required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	game=root.get_node_or_null("Game")
	if not _check(game!=null,"Game exists before deferred loading any Main-derived Script"):await _finish8();return
	old_override=str(game.save_override);old_pack=game.pack().duplicate(true)
	if not _check(old_override.is_empty(),"No competing progress owner"):await _finish8();return
	if not _load_freeze8():await _finish8();return
	source_before=_hashes()
	owned_root="user://R2_mining8_Main_"+token8
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root)==OK,"Exclusively owned private diagnostic save root"):await _finish8();return
	owns_override=true
	_pure_range_guards()
	if not failures.is_empty():await _finish8();return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if capture:root.focus_exited.connect(_on_focus_exited)
	var rates8: Array[int]=[]
	if only60:rates8.append(60)
	else:rates8.append(30);rates8.append(60);rates8.append(144)
	for direction_index8: int in range(DIRECTIONS8.size()):
		for next_rate8: int in rates8:
			for stance8: String in ["center","first_R2_eligible","first_collision"]:
				planned8.append({"case":DIRECTIONS8[direction_index8]+"_"+str(next_rate8)+"_"+stance8,"direction":DIRECTIONS8[direction_index8],"rate":next_rate8,"condition":stance8,"PAIR_index":PAIR_INDICES8[direction_index8],"status":"not_attempted","completed":false})
	setup8_ready=true
	for row8: Dictionary in planned8:
		current_case=contexts.size();active_direction8=str(row8.direction);rate=int(row8.rate);probe_condition=str(row8.condition);case_capture=capture
		current_pair=PAIRS[int(row8.PAIR_index)].duplicate(true);probe_pair_id=str(current_pair[0]);current_pair[0]=str(row8.case)
		row8["conserved_stance_label"]=_conserved_stance_label8(str(row8.condition));row8["navigation_metric_only"]="historical_R2_not_gameplay_admission"
		contexts.append(row8);row8["case_index"]=current_case;row8["status"]="attempting"
		var directory8: String=owned_root+"/case_"+str(current_case)
		if not _check(DirAccess.make_dir_recursive_absolute(directory8)==OK,"Fresh per-case progress namespace"):row8.status="failed_setup";break
		game.save_override=directory8+"/state.json"
		print("SW8 TEMPORAL CANDIDATE | "+str(row8.case)+" | native starter0 | navigation60Hz")
		if not await _case8(row8):
			row8.status="failed_technical"
			# An engine/runtime function may return false without reaching _check.
			# Record an actual assertion even then; fail-stop cannot end as0/0.
			_record_setup_abort("mining8_case", "Case returned false; primary assertion/runtime setup retained and matrix incomplete",failures.is_empty())
			break
		await _destroy_main()
		if not failures.is_empty():break
	await _finish8()

func _load_freeze8() -> bool:
	var raw8: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE8))
	if not _check(raw8 is Dictionary and raw8.get("schema","")=="lv_SW8_Main_temporal_freeze02" and raw8.get("pins") is Dictionary,"Executable closed freeze has exact schema/pins"):return false
	if not _check(raw8.pins.size()>=231,"Complete R3 + normalWater runtime closure + SW7 candidates"):return false
	for path8: Variant in raw8.pins:
		if not _check(path8 is String and path8.begins_with("res://") and not path8.contains("..") and raw8.pins[path8] is String,"Closed bounded source identity"):return false
		if not _check(FileAccess.get_sha256(path8)==str(raw8.pins[path8]),"Closed source exact before setup:"+path8):return false
	expected_pins8=raw8.pins.duplicate(true)
	return true

func _hashes() -> Dictionary:
	var result8: Dictionary={}
	for path8: String in expected_pins8:result8[path8]=FileAccess.get_sha256(path8)
	result8[FREEZE8]=FileAccess.get_sha256(FREEZE8)
	return result8

func _create_main() -> bool:
	var scene8: PackedScene=load("res://scenes/main.tscn") as PackedScene
	var review8: Script=load(MINING8_MAIN) as Script
	if not _check(scene8!=null and scene8.can_instantiate() and review8!=null and review8.can_instantiate(),"Late-loaded Main scene and mining8 subclass compile/instantiate"):return false
	main=scene8.instantiate()
	if not _check(is_instance_valid(main),"Actual Main scene exists before script attachment"):return false
	main.set_script(review8)
	if not _check(main.get_script()==review8 and main.has_method("r2_snapshot") and main.has_method("mining8_pose_snapshot"),"Opt-in composed Main attached"):
		main.free();main=null;return false
	root.add_child(main);main.set_process(false)
	if not _check(is_instance_valid(main.world) and is_instance_valid(main.ui) and is_instance_valid(main.camera) and main.world.get_script().resource_path=="res://scripts/review/world_partial_step01.gd","Inherited partial World created before ready; UI/camera real"):return false
	driver=Driver.new(main,1.0/60.0)
	if main.music!=null:main.music.set_volume(0)
	await driver.settle()
	var published8: Dictionary=main.mining_family_production_snapshot()
	if not _check(published8.get("enabled",false) and published8.get("valid",false) and published8.get("profile_sha256","")==PUBLISHED_SHA and main.mining_family_review_snapshot().is_empty() and not main.mineral_profile_fixture,"Official immutable normal family retained; no catalog injection/reload"):return false
	var raw_sources8: Variant=main.mining8_source_snapshot()
	if not _check(raw_sources8 is Dictionary,"Source snapshot is a Dictionary; no Nil result accepted"):return false
	var sources8: Dictionary=raw_sources8
	if not _check(sources8.get("valid",false) and sources8.get("initialized_before_Main_ready",false),"Source bootstrap succeeded before normal Main ready"):return false
	for group8: String in ["S","SE","diagnostic","SW5"]:
		if not _check(sources8.has(group8) and sources8[group8] is Dictionary,"Required source shelf Dictionary present:"+group8):return false
	for side8: String in ["S","SE"]:
		var shelf8: Dictionary=sources8[side8]
		for field8: String in ["valid","error","loads","profile_loads","parsed_keys","materials"]:
			if not _check(shelf8.has(field8),"Required source field present:"+side8+":"+field8):return false
		if not _check(shelf8.valid and str(shelf8.error).is_empty() and int(shelf8.loads)==1 and int(shelf8.profile_loads)==1 and int(shelf8.parsed_keys)==5 and int(shelf8.materials)==4,"Accepted "+side8+" body/material caches initialized once"):return false
	var diagnostic_status8: Dictionary=sources8.diagnostic
	if not _check(diagnostic_status8.has("valid") and diagnostic_status8.has("heads") and bool(diagnostic_status8.valid) and int(diagnostic_status8.heads)==8,"Eight optical definitions valid before any action"):return false
	var sw5_status: Dictionary=sources8.SW5
	if not _check(sw5_status.get("valid",false) and int(sw5_status.get("loads",0))==1 and int(sw5_status.get("parsed_keys",0))==8 and int(sw5_status.get("verified_images",0))==15,"Candidate SW7 shelf initialized once, eightkeys/fifteenPNGs; temporal verdict pending"):return false
	var definitions8: Array=[]
	for path8: String in [SMALL_VARIANT,LARGE_VARIANT]:definitions8.append(JSON.parse_string(FileAccess.get_file_as_string(path8)))
	if not _check(main.configure_tile_resource_review(definitions8).get("valid",false),"Original copper1x1/2x2 review art/geometry without fitting"):return false
	var layer8:=CanvasLayer.new();main.add_child(layer8);caption=Label.new();caption.position=Vector2(14,88);caption.add_theme_color_override("font_color",Color("f3d1a0"));layer8.add_child(caption)
	return true

func _blocked_context8(row8: Dictionary,reason8: String,details8: Dictionary={}) -> bool:
	row8["status"]="blocked_context";row8["block_reason"]=reason8;row8["block_details"]=details8;row8["action_executed"]=false;row8["completed"]=false
	blocked8.append({"case":row8.case,"reason":reason8,"details":details8})
	if is_instance_valid(main):
		row8["blocked_feet"]=main.hero;row8["blocked_native_intent"]=main.work_intent("pickaxe");row8["blocked_R2"]=main.r2_snapshot()
		if not _check(main.world.data==canonical.data and _neighbors()==neighbors_before and game.get_resource_hp(ore_id,2)==2 and _footprint_count(ore_id)==4,"Blocked context preserves original canonical world/ore/neighbors"):return false
	print("R2 MINING8 BLOCKED | "+str(row8.case)+" | "+reason8)
	return true

func _case8(row8: Dictionary) -> bool:
	var before8: int=failures.size()
	if not await _create_main():return false
	if case_capture and not await _acquire_focus():return false
	if not await _start_private_story("mining8_case_"+str(current_case)):return false
	if not _check(game.equipment==0 and game.world_seed==81427 and game.day==1,"Genuine new-story starter0/world seed/day"):return false
	if not _check(game.select_dungeon_generation(2,CAPABILITIES,SIZES,false).get("valid",false),"Explicit V2 fixture selection before floor"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	main.set_region("mine",Vector2.ZERO,false,1,false)
	if not _check(_in_floor() and main.world.data==canonical.data and main.enemies.size()==canonical.data.enemies.size() and main.world.resources.size()==canonical.data.ores.size()+canonical.data.chests.size(),"Complete canonical floor/resources/actors retained"):return false
	var chosen8: Dictionary=_resource("ore:1:1:false:1")
	if not _check(not chosen8.is_empty() and Grid.footprint(chosen8).size==Vector2i(2,2) and str(chosen8.kind)=="copper","Fixed original generated2x2 copper exists; NO alternative anchor search"):return false
	ore_id=str(chosen8.id);ore_origin=chosen8.tile_origin;target_template=chosen8.duplicate(true);neighbors_before=_neighbors()
	if not _check(int(chosen8.hp)==2 and game.get_resource_hp(ore_id,2)==2 and _footprint_count(ore_id)==4,"Generated HP2 and four-cell ownership unchanged"):return false
	row8.merge({"resource_id":ore_id,"resource_origin":ore_origin,"resource_template":target_template.duplicate(true),"layout_digest":Dispatch.layout_digest(2,main.world.data),"namespace":str(game.current_dungeon_namespace()),"save_override":str(game.save_override),"navigation_rate":60,"Game_world_seed":game.world_seed,"effective_seed":"82424","actors":main.enemies.size()},true)
	var approach8: Dictionary=_pair_approach(chosen8,current_pair)
	row8["approach"]=approach8
	if not approach8.get("valid",false):return _blocked_context8(row8,"fixed_outside_or_navigation_blocked",approach8)
	# Same input operations as inherited _walk_pair; selected-cell divergence is
	# retained as blocked context instead of turning it into a fitted endpoint.
	if not _check(await driver.walk_to(Grid.center(approach8.outside),2.0),"Real input reaches originally requested exterior path"):return false
	if not _check(_in_floor() and not main.ui.modal,"Actual live-world walk remains on original floor"):return false
	var heading8: Vector2=Vector2(approach8.step).normalized()
	driver.steer(heading8);driver.step();driver.release_all();driver.step()
	var centered8: Dictionary=main.work_intent("pickaxe")
	if centered8.get("cell")!=approach8.cell or Intent.heading(main.facing)!=heading8:return _blocked_context8(row8,"center_input_selects_other_cell",{"native":centered8,"requested":approach8.cell})
	row8["center_feet"]=main.hero
	await driver.tap_key(KEY_4)
	if not _check(main.tool==3 and game.equipment==0,"Actual key4 selects starter pickaxe"):return false
	var stop8: Dictionary={"trace":[],"stop":"center"}
	if probe_condition!="center":stop8=_advance_stance8(approach8,probe_condition)
	row8["walk_trace"]=stop8
	if not failures.is_empty():return false
	if stop8.get("stop","")=="collateral_obstruction":return _blocked_context8(row8,"another_obstacle_is_first_physical_blocker",stop8)
	if stop8.get("stop","")=="limit_without_first_condition":return _blocked_context8(row8,"bounded_walk_did_not_reach_requested_condition",stop8)
	var status8: Dictionary=main.r2_snapshot()
	var oracle8: Dictionary=_independent_R2_oracle8(main.work_intent("pickaxe"),main.pointer_work_point)
	if not _check(status8.eligible==oracle8.eligible and absf(float(status8.distance_squared)-float(oracle8.distance_squared))<.00001,"Independent neighbor8 admission agrees with candidate; body distance remains diagnostic"):return false
	var occupant8: Dictionary=Grid.resource_at(main.world.resources,status8.cell,game.removed)
	row8.merge({"R2":status8,"independent_R2_oracle":oracle8,"selected_occupant":occupant8,"feet":main.hero},true)
	if status8.cell!=approach8.cell or occupant8.get("status","")!="found" or occupant8.resource.id!=ore_id:return _blocked_context8(row8,"first_stop_selects_different_original_cell_or_resource",stop8)
	if probe_condition=="first_R2_eligible" and not status8.eligible:return _blocked_context8(row8,"physical_block_before_any_R2_eligible_sample",stop8)
	var live_preview8: Dictionary=main.mining_preview(main.work_intent("pickaxe"))
	row8["native_preview_before_input"]=live_preview8
	if status8.eligible and not live_preview8.get("allowed",false):return _blocked_context8(row8,"native_line_of_sight_or_resource_context_denies_original_target",{"R2":status8,"preview":live_preview8,"walk":stop8})
	if not _check(str(main.hero)==str(BASELINE24_FEET[active_direction8+"|"+probe_condition]) and bool(status8.eligible) and status8.get("spatial_admission_schema","")==Neighbor.SCHEMA and not status8.get("body_distance_is_admission",true),"Same original24 sampled points via real navigation; neighbor8 admission independent of bodydistance"):return false
	var old_context8: Dictionary=status8.get("context_snapshot",{})
	if not _check(old_context8.get("valid",false) and bool(old_context8.get("eligible",false))==(probe_condition!="center") and old_context8.get("reason_code","")==("out_of_range" if probe_condition=="center" else "") and old_context8.cell==status8.cell and old_context8.origin==status8.origin,"Preserve original center denial/other2permissions beside NEW admission, never relabel original R2"):return false
	row8["candidate_admission"]=status8.duplicate(true);row8["preserved_R2_spatial_decision"]=old_context8.duplicate(true)
	var reference8: String=active_direction8+"|"+probe_condition
	if stance_reference.has(reference8):
		if not _check(main.hero==stance_reference[reference8],"Same naturally reached directional stance across action rates"):return false
	else:stance_reference[reference8]=main.hero
	driver.dt=1.0/rate
	row8["action_executed"]=true
	if not await _gesture8(row8,bool(status8.eligible),Vector2i(approach8.cell)):return false
	if status8.eligible:hits+=1
	else:denials+=1
	if not _check(_neighbors()==neighbors_before and main.world.data==canonical.data and _footprint_count(ore_id)==4,"Only permitted partial HP mutation; all world geometry and neighbors intact"):return false
	var saved8: bool=game.save_game()
	var save8: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(game.save_override))) if saved8 else null
	if not _check(saved8 and save8 is Dictionary and int(save8.get("version",-1))==5,"Native private Save5 after actual partial or denied action"):return false
	row8["private_save"]={"path":str(game.save_override),"sha256":FileAccess.get_sha256(str(game.save_override)),"saved":saved8,"load_roundtrip_tested":false}
	if active_direction8=="down_left" and probe_condition=="first_collision" and rate==(60 if only60 else 144):
		if not await _binding_guards():return false
	row8["status"]="executed";row8["completed"]=failures.size()==before8
	return failures.size()==before8

func _advance_stance8(approach8: Dictionary,condition8: String) -> Dictionary:
	var heading8: Vector2=Vector2(approach8.step).normalized()
	var result8: Dictionary={"trace":[],"stop":"limit_without_first_condition","method":"Held original heading, stop first eligible sample or first physical movement deviation; no occupancy query until stop"}
	if condition8=="first_R2_eligible" and bool(_conserved_navigation_R2().eligible):
		result8["stop"]="already_eligible_at_center";result8["initial_R2"]=_conserved_navigation_R2();return result8
	var reservation8:=Rect2(Vector2(ore_origin)*Grid.SIZE,Vector2(Grid.footprint(target_template).size)*Grid.SIZE)
	driver.steer(heading8)
	for tick8: int in range(180):
		var before8: Vector2=main.hero
		var expected8: Vector2=heading8*float(main.WALK_SPEED)*float(driver.dt)
		driver.step()
		if not _check(_in_floor() and not main.ui.modal,"Original live floor remains uninterrupted during stance walk"):break
		var delta8: Vector2=main.hero-before8
		var deviation8: bool=delta8.distance_to(expected8)>.001
		var status8: Dictionary=_conserved_navigation_R2()
		var step8: Dictionary={"tick":tick8,"before":before8,"after":main.hero,"expected_delta":expected8,"actual_delta":delta8,"deviated":deviation8,"R2":status8}
		result8.trace.append(step8)
		# Admission is checked before any occupant query. A first-eligible sample
		# remains first even if the simultaneous movement was constrained.
		if condition8=="first_R2_eligible" and bool(status8.eligible):result8["stop"]="first_R2_eligible";break
		if deviation8:
			var proposed8: Vector2=before8+expected8
			var body8:=Rect2(proposed8-main.world.BODY_HALF,main.world.BODY_HALF*2)
			var terrain8: bool=main.world._ground_walkable(proposed8) and main.world._ground_walkable(before8+Vector2(expected8.x,0)) and main.world._ground_walkable(before8+Vector2(0,expected8.y))
			var overlaps8: Array[String]=[]
			for resource8: Dictionary in main.world.resources:
				if bool(game.removed.get(resource8.id,false)):continue
				var footprint8: Rect2i=Grid.footprint(resource8)
				if footprint8.has_area() and Rect2(Vector2(footprint8.position)*Grid.SIZE,Vector2(footprint8.size)*Grid.SIZE).intersects(body8,true):overlaps8.append(str(resource8.id))
			overlaps8.sort()
			step8.merge({"proposed_body":body8,"target_reservation":reservation8,"terrain_clear":terrain8,"overlapping_ids":overlaps8},true)
			result8["stop"]="first_target_collision" if terrain8 and reservation8.intersects(body8,true) and overlaps8==[ore_id] else "collateral_obstruction"
			break
	driver.release_all();driver.step()
	result8["end_feet"]=main.hero
	return result8

func _independent_R2_oracle8(intent8: Dictionary,pointer8: Vector2) -> Dictionary:
	var cell8: Vector2i=Grid.cell_at(pointer8) if pointer8.is_finite() else Vector2i(intent8.cell)
	var origin8: Vector2=intent8.origin
	var current8: Vector2i=Grid.cell_at(origin8)
	var rect8: Rect2=Grid.rect(cell8)
	# Written from closed interval distances, independent of RangeR2.assess.
	var low8: Vector2=origin8-Vector2(9,5)
	var high8: Vector2=origin8+Vector2(9,5)
	var dx8: float=maxf(0,maxf(rect8.position.x-high8.x,low8.x-rect8.end.x))
	var dy8: float=maxf(0,maxf(rect8.position.y-high8.y,low8.y-rect8.end.y))
	var neighbor8: bool=cell8!=current8 and absi(cell8.x-current8.x)<=1 and absi(cell8.y-current8.y)<=1
	var square8: float=dx8*dx8+dy8*dy8
	return {"eligible":neighbor8 and cell8==intent8.cell,"distance_squared":square8,"cell":cell8,"native_cell":intent8.cell,"actor_cell":current8,"body":Rect2(low8,Vector2(18,10)),"whole_cell":rect8,"occupant_query_performed":false,"source_pixel_query_performed":false}

func _oracle_key8(elapsed8: float) -> int:
	var starts8: Array=[0,60,150,190,230,330,360,400]
	var result8:=0
	for index8: int in range(1,8):
		if elapsed8+0.000000001>=float(starts8[index8])/1000.0:result8=index8
	return result8

func _oracle_native_key8(elapsed8: float) -> int:
	var event8: int=int(CONTACTS8[active_direction8])
	var starts8: Array=[0,150,190,230,400] if event8==190 else [0,100,140,180,400]
	var result8:=0
	for index8: int in range(1,5):
		if elapsed8+0.000000001>=float(starts8[index8])/1000.0:result8=index8
	return result8

func _gesture8(row8: Dictionary,eligible8: bool,cell8: Vector2i) -> bool:
	var before8: int=failures.size()
	var feet8: Vector2=main.hero
	var facing8: Vector2=main.facing
	var hp8: int=game.get_resource_hp(ore_id,2)
	var copper8: int=game.count("copper")
	var xp8: int=int(game.skills.mining)
	var first_observation8: int=observations.size()
	capture_stage_counts8={}
	if not await _frame8("idle_before",0,true):return false
	await driver.tap_key(KEY_SPACE)
	var native8: Dictionary=main.active_work_intent.duplicate(true)
	var pending8: Dictionary=main.pending_tool_action.duplicate(true)
	if not _check(main.active_mining_family!=null and Intent.validate(native8) and native8.cell==cell8 and native8.tier==0 and int(pending8.get("strength",-1))==1,"Actual original-cell starter native intent/family/strength captured"):return false
	var binding8: Dictionary=main.r2_binding_snapshot()
	if not _check(ReachR2.matches(binding8.committed,native8,feet8,main.world.region) and not binding8.admitting and binding8.admission.is_empty(),"Actual committed R2 binding intact; synchronous admission cleared"):return false
	if not _check(main.active_mining_contact==main.mining_preview(native8) and (not main.active_mining_contact.is_empty())==eligible8,"Native preview agrees with independent R2 decision, no alpha admission"):return false
	var family8: Dictionary=main.active_mining_family.snapshot()
	var contact8: float=float(CONTACTS8[active_direction8])/1000.0
	if not _check(family8.family_id==PUBLISHED_FAMILY and family8.intent==native8 and absf(main.tool_timeline_duration()-.475)<.000000001 and absf(main.tool_timeline_contact()-contact8)<.000000001,"Native475ms and literal direction-specific140/190ms event"):return false
	if not await _frame8("K0_start",0,false):return false
	var keys8: Array[int]=[0]
	var debit_count8:=0
	var spent8:=0.0
	var changes8:=0
	var previous_hp8: int=hp8
	var tokens8:=0
	var event_observation8: int=-1
	var firstK2_8:=false
	var firstK3_8:=false
	for tick8: int in range(1,ceili(.475*rate)+2):
		var energy_expected8: float=_expected_energy_after_tick(driver.dt)
		var was_pending8: bool=not main.pending_tool_action.is_empty()
		driver.step()
		var consumed8: bool=was_pending8 and main.pending_tool_action.is_empty()
		if consumed8:tokens8+=1;event_observation8=observations.size()
		var debit8: float=energy_expected8-float(game.energy)
		if absf(debit8)>.0001:debit_count8+=1;spent8+=debit8
		var next_hp8: int=game.get_resource_hp(ore_id,2)
		if next_hp8!=previous_hp8:changes8+=1
		previous_hp8=next_hp8
		if not _check(main.hero==feet8 and main.facing==facing8 and game.equipment==0,"No fitted/repositioned hero, altered direction or tier during action"):return false
		if main.tool_action_timer>0:
			if not _check(main.active_work_intent==native8 and main.action_equipment_tier==0,"Immutable actual captured intent/tier stays constant"):return false
			var elapsed8: float=main.tool_timeline_elapsed()
			if elapsed8+0.000000001<contact8:_check(main.pending_tool_action==pending8,"Pending exact before own native contact")
			else:_check(main.pending_tool_action.is_empty(),"Pending consumed once after own native contact")
			var display8: Dictionary=main.mining8_pose_snapshot()
			var key8: int=int(display8.get("source_key",-1))
			if not _check(display8.enabled and key8==_oracle_key8(elapsed8) and int(display8.native_key)==_oracle_native_key8(elapsed8) and display8.pose.get("valid",false),"Separate visual8 and unchanged native5 clocks match independent literal oracles"):return false
			if not keys8.has(key8):keys8.append(key8)
			var shot8:=false
			var stage8: String="V%d_tick%d"%[key8,tick8]
			if key8==2 and elapsed8+driver.dt+0.000000001>=contact8:shot8=true;stage8="last_legacy_K1"
			elif key8==3 and not firstK2_8:firstK2_8=true;shot8=true;stage8="first_legacy_K2_contact"
			elif key8==4 and not firstK3_8:firstK3_8=true;shot8=true;stage8="first_legacy_K3"
			if not await _frame8(stage8,tick8,shot8):return false
		else:
			if not await _frame8("idle_after",tick8,false):return false
			break
	if not _check(keys8==_expected_sampled_visual_keys8(rate) and main.pending_tool_action.is_empty() and main.active_work_intent.is_empty() and main.active_mining_family==null and main.tool_action_timer==0 and tokens8==1,"All independently expected sampled visual8keys accounted; native pending token consumed exactly once"):return false
	if not _check(game.get_resource_hp(ore_id,2)==hp8-(1 if eligible8 else 0) and changes8==(1 if eligible8 else 0) and debit_count8==(1 if eligible8 else 0) and absf(spent8-(4.0 if eligible8 else 0))<.0001,"Native allowedHP2to1/cost4once or deniedzero, independent of visual contact"):return false
	if not _check(game.count("copper")==copper8 and int(game.skills.mining)==xp8,"No partial-hit/denied reward or XP"):return false
	var hit_events8: Array=main.mining8_hit_events
	if not _check(hit_events8.size()==(1 if eligible8 else 0),"Exactly one native hit callback when allowed; none when denied"):return false
	if eligible8:
		var hit8: Dictionary=hit_events8[0]
		if not _check(hit8.success and hit8.hp_before==hp8 and hit8.hp_after==hp8-1 and hit8.strength==1 and hit8.cost==4.0 and hit8.intent==native8 and hit8.direction==active_direction8,"Before/after native callback records genuine captured action"):return false
		# A gap or complete own-actor occlusion is retained diagnostic data.
		# Context validity is structural/source integrity, NOT witness=true.
		if not _check(hit8.fresh_K2_diagnostic.get("observer_context_valid",false),"Fresh actual K2 source context valid at callback; witness may be false"):return false
	var accepted_fx8: Array=main.contact_fx_snapshot().events
	row8["native_event_FX_records"]=accepted_fx8.duplicate(true)
	row8["native_hit_callback_records"]=hit_events8.duplicate(true)
	if not _check(accepted_fx8.size()==(1 if eligible8 else 0),"Exactly one unified fresh native-event FX record per allowed hit; no duplicated S/SE callback"):return false
	if eligible8:
		var fx8: Dictionary=accepted_fx8[0]
		var witness8: Dictionary=fx8.get("witness",{})
		if not _check(fx8.get("protocol_valid",false) and fx8.get("success",false) and witness8.get("pose_freshly_prepared_at_hit",false) and witness8.get("intent",{})==native8 and witness8.get("direction","")==active_direction8,"Fresh source/rig protocol valid at native callback, independent of visible contact"):return false
		if not _check(fx8.hp_before==hp8 and fx8.hp_after==hp8-1 and fx8.strength==1 and fx8.energy_cost==4.0,"Presentation wrapper preserves native single HP/cost/strength"):return false
		if witness8.get("witness",false):
			if not _check(fx8.replacement==witness8.point and Vector2(fx8.replacement).is_finite() and fx8.marks_after==fx8.marks_before+1 and fx8.visual_status=="closed_contact","Closed visible source contact places exactly one mark at witnessed point"):return false
		else:
			if not _check(fx8.PresentationRefused and not Vector2(fx8.replacement).is_finite() and fx8.marks_after==fx8.marks_before and fx8.visual_failure,"No contact suppresses ONLY invented fallback FX; explicit visual failure retained despite native damage"):return false
			if str(fx8.visual_status).begins_with("indeterminate"):_check(fx8.measured_visible_gap==null,"Occluded contact is indeterminate, NEVER zero gap")
			if fx8.visual_status=="visible_gap":_check(fx8.measured_visible_gap!=null and float(fx8.measured_visible_gap)>0,"Visible gap reported as positive distance")
		if not _check(event_observation8>=0 and event_observation8<observations.size(),"Real post-contact viewport row retained for FX witness comparison"):return false
		var actual_marks8: Array=observations[event_observation8].presentation_FX
		if not _check(actual_marks8.size()==int(fx8.marks_after),"Native actual contact mark count agrees with callback snapshot"):return false
		if witness8.get("witness",false):
			var mark_match8:=false
			for mark8: Dictionary in actual_marks8:
				if mark8.kind=="mineral" and Vector2(mark8.position)==Vector2(witness8.point):mark_match8=true
			if not _check(mark_match8,"Actual native contact mark uses the fresh witnessed point, not another surface"):return false
		visual_results8.append({"case":row8.case,"direction":active_direction8,"stance":_conserved_stance_label8(probe_condition),"internal_old_probe_condition":probe_condition,"rate":rate,"visual_status":fx8.visual_status,"visible_gap":fx8.measured_visible_gap,"protocol_valid":fx8.protocol_valid,"FX":fx8.duplicate(true),"normal_publication":false})
	for settle8: int in range(3):driver.step()
	if not _check(not main.mining8_pose_snapshot().enabled and main.motion_snapshot().equipment_kind.is_empty(),"Normal idle resumes without authored pose residue"):return false
	if not await _frame8("idle_settled",-1,true):return false
	var expected_shots8: Dictionary={"idle_before":1,"last_K1":1,"first_K2":1,"first_K3":1,"idle_settled":1}
	if case_capture:
		if active_direction8=="down_left" and rate==60:
			var captured_SW_rows8:=0
			for index8: int in range(first_observation8,observations.size()):
				if observations[index8].has("path"):captured_SW_rows8+=1
			if not _check(captured_SW_rows8==observations.size()-first_observation8 and captured_SW_rows8==ceili(.475*60)+3 and int(capture_stage_counts8.get("idle_before",0))==1 and int(capture_stage_counts8.get("K0_start",0))==1 and int(capture_stage_counts8.get("idle_after",0))==1 and int(capture_stage_counts8.get("idle_settled",0))==1,"SW60 captures EVERY actual controller sample and native bookend once, no static-frame reconstruction"):return false
		else:
			if not _check(capture_stage_counts8==expected_shots8,"Other21 cases retain five declared sparse originals"):return false
	var triplet8: Array[int]=[]
	if event_observation8>first_observation8 and event_observation8+1<observations.size():triplet8.append(event_observation8-1);triplet8.append(event_observation8);triplet8.append(event_observation8+1)
	if not _check(triplet8.size()==3,"Actual contact-crossing before/event/after rows retained without false key labels"):return false
	strike_rows.append({"case":row8.case,"eligible":eligible8,"rate":rate,"direction":active_direction8,"intent":native8,"family":family8,"keys_seen":keys8,"expected_sampled_visual_keys":_expected_sampled_visual_keys8(rate),"historical_source_name":"sw-recover370-source01","actual_withdrawal_start_ms":360,"first_observation_index":first_observation8,"last_observation_index":observations.size()-1,"event_triplet_indices":triplet8,"HP_before":hp8,"HP_after":game.get_resource_hp(ore_id,2),"charged":spent8,"debits":debit_count8,"HP_changes":changes8,"token_count":tokens8,"hit_events":hit_events8.duplicate(true),"unified_FX_events":accepted_fx8.duplicate(true),"capture_stages":capture_stage_counts8.duplicate(true),"scope":"Diagnostic mechanical collection may be valid despite optical gap; all gap/occlusion findings retained, no optical publication."})
	row8["strike_index"]=strike_rows.size()-1
	return failures.size()==before8

func _frame8(stage8: String,tick8: int,wants_PNG8: bool) -> bool:
	var continuous_SW8: bool=case_capture and active_direction8=="down_left" and rate==60
	var readback8: bool=case_capture and (wants_PNG8 or continuous_SW8)
	if case_capture and (sticky_focus_lost or not DisplayServer.window_is_focused()):sticky_focus_lost=true;_check(false,"Focus lost; mining8 originals invalid");return false
	caption.text="SW8 TEMPORAL CANDIDATE PILOT - starter0 - "+active_direction8+" - "+_conserved_stance_label8(probe_condition)+"\n"+stage8+" | preserved native clock / no fit / not publication"
	main._process(0.0);main.queue_redraw()
	if readback8:await process_frame;await RenderingServer.frame_post_draw
	if not _check(_in_floor() and not main.ui.modal,"Actual canonical floor still active at sampled action/idle row"):return false
	var display8: Dictionary=main.mining8_pose_snapshot()
	var motion8: Dictionary=main.motion_snapshot()
	var pixel8: Dictionary=main.mining8_pixel_observation(_resource(ore_id))
	if not _check(str(display8.get("last_error","")).is_empty(),"No source draw/partition error"):return false
	if display8.enabled:
		var expected_mode8: String="accepted_S5" if active_direction8=="down" else "accepted_SE5" if active_direction8=="down_right" else "candidate_SW8_starter_source" if active_direction8=="down_left" else "literal_published_normal"
		if not _check(display8.mode==expected_mode8 and display8.captured_tier==0 and display8.intent==main.active_work_intent and display8.pose.get("valid",false),"Actual display mode/body source/captured tier match declared direction"):return false
		if int(display8.native_key)==2 and not _check(pixel8.get("observer_context_valid",false),"Actual K2 source context valid; witness/gap/occlusion are recorded results"):return false
	var transform8: Transform2D=main.get_global_transform_with_canvas()
	var row8: Dictionary={"case":str(current_pair[0]),"case_index":current_case,"direction":active_direction8,"stage":stage8,"action_tick":tick8,"rate":rate,"navigation_rate":60,"feet":main.hero,"facing":main.facing,"camera":main.camera.position,"canvas_transform":transform8,"screen_feet":transform8*Vector2(main.hero),"display":display8,"motion":motion8,"pixel_diagnostic":pixel8,"R2":main.r2_snapshot(),"native_intent":main.active_work_intent.duplicate(true),"pending":main.pending_tool_action.duplicate(true),"native_contact":main.active_mining_contact.duplicate(true),"presentation_FX":main.contact_marks.duplicate(true),"resource":_resource(ore_id).duplicate(true),"mineral_pose":main.tile_resource_pose(_resource(ore_id)),"HP":game.get_resource_hp(ore_id,2),"energy":game.energy,"player_HP":game.hp,"live_enemies":main.enemies.size(),"capture_requested":readback8,"continuous_SW_native_readback":continuous_SW8,"wall_tick_usec":Time.get_ticks_usec(),"source_mode_is_authority_only_for_rendering":true,"optical_contact_not_a_hit_or_collection_gate":true}
	if readback8:
		if not _check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Focused sparse original readback"):return false
		var image8: Image=root.get_texture().get_image()
		var path8: String=output_root+"/case_%03d_%s.png"%[current_case,stage8]
		if not _check(image8.get_size()==Vector2i(960,540) and image8.save_png(path8)==OK,"Save whole unmodified960x540 original"):return false
		var reopened8:=Image.new()
		var okay8: bool=reopened8.load(path8)==OK
		if okay8:reopened8.convert(image8.get_format())
		if not _check(okay8 and reopened8.get_data()==image8.get_data(),"PNG exact pixel roundtrip"):return false
		if not _check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Focus remains clean after original readback"):return false
		row8.merge({"path":path8,"file_sha256":FileAccess.get_sha256(path8),"pixel_sha256":_bytes_sha(image8.get_data()),"dimensions":image8.get_size(),"format":image8.get_format()},true)
		capture_stage_counts8[stage8]=int(capture_stage_counts8.get(stage8,0))+1
	observations.append(row8)
	return failures.is_empty()

func _finish8() -> void:
	await _destroy_main()
	if owns_override:
		pack_restored=game.unpack(old_pack)
		_check(pack_restored,"Initial autoload pack restored with no personal file load")
		game.save_override=old_override
	var after8: Dictionary=_hashes()
	if not source_before.is_empty():_check(after8==source_before,"Complete explicitly rebased cohort remains byte-exact before/after")
	var executed8:=0
	var blocked_count8:=0
	var not_attempted8:=0
	for row8: Dictionary in planned8:
		if row8.status=="executed":executed8+=1
		elif row8.status=="blocked_context":blocked_count8+=1
		elif row8.status=="not_attempted":not_attempted8+=1
	var png_count8:=0
	for row8: Dictionary in observations:
		if row8.has("path"):png_count8+=1
	var expected8: int=3 if only60 else 9
	if setup8_ready and setup_abort.is_empty():
		_check(executed8==expected8 and blocked_count8==0 and hits==expected8 and denials==0,"All same three SW stances execute9/3 actions; blockedcontext cannot pass collection")
		var lifecycle_count8:=0
		for guard8: Dictionary in guard_rows:
			if guard8.get("case","")=="actual_binding_lifecycle":lifecycle_count8+=1
		_check(lifecycle_count8==1,"One genuine binding/pointer/slot/pause/cancel/map/title lifecycle completed")
	if setup8_ready and setup_abort.is_empty():
		_check(planned8.size()==expected8 and contexts.size()==expected8 and executed8+blocked_count8==expected8,"All planned rows accounted; blocked contexts remain unexecuted, never passed off as actions")
		_check(hits+denials==executed8 and strike_rows.size()==executed8,"Only actually executed actions count as hits/denials/strikes")
		var expected_PNG8:=0
		for context8: Dictionary in contexts:
			if capture and context8.status=="executed":expected_PNG8+=ceili(.475*60)+3 if str(context8.direction)=="down_left" and int(context8.rate)==60 else 5
		_check(png_count8==expected_PNG8,"Declared96 originals for three SW60casesx32; headless0")
	_check(not capture or not sticky_focus_lost,"No lost-focus capture accepted")
	var matrix_finished8: bool=setup8_ready and setup_abort.is_empty() and contexts.size()==expected8 and executed8+blocked_count8==expected8 and not_attempted8==0
	if not matrix_finished8 and failures.is_empty():_check(false,"Incomplete/setup-aborted diagnostic cannot report success or exit0")
	if matrix_finished8 and failures.is_empty():_check(visual_results8.size()==executed8,"Every native action has one explicit closed/gap/occlusion visual result")
	var collection_okay8: bool=matrix_finished8 and failures.is_empty()
	var status8: String="failed" if not collection_okay8 else "collection_complete_with_blocked_contexts" if blocked_count8>0 else "collection_complete"
	var visual_bad8: Array[Dictionary]=[]
	var visual_unknown8: Array[Dictionary]=[]
	for visual8: Dictionary in visual_results8:
		if visual8.visual_status!="closed_contact":visual_bad8.append(visual8)
		if str(visual8.visual_status).begins_with("indeterminate"):visual_unknown8.append(visual8)
	var report8: Dictionary={"schema":"lv_SW8_Main_temporal_collection02","spatial_admission_policy":"neighbor8","context_capsule_policy":"unchanged_R2_binding","context_is_distinct_from_admission":true,"status":status8,"collection_completed":collection_okay8,"all_actions_executed":failures.is_empty() and executed8==expected8,"visual_results":visual_results8,"visual_failures":visual_bad8,"visual_indeterminate":visual_unknown8,"observed_all_contacts_closed":executed8==expected8 and visual_bad8.is_empty(),"all8_Main_family_accepted":false,"optical_accepted":false,"publication":false,"E1_complete":false,"capture":capture,"only60":only60,"visual_starts_ms":[0,60,150,190,230,330,360,400],"historical_source_name":"sw-recover370-source01","withdrawal_actual_start_ms":360,"checks":checks,"failures":failures,"setup_abort":setup_abort,"expected_planned":expected8,"attempted":contexts.size(),"executed":executed8,"blocked_contexts":blocked_count8,"not_attempted":not_attempted8,"planned":planned8,"contexts":contexts,"blocked":blocked8,"observations":observations,"strikes":strike_rows,"story_routes":story_routes,"pure_range_guards":guard_rows,"hits":hits,"denials":denials,"PNGs":png_count8,"capture_policy":{"SW60":"EVERY actual Main fixed-step sample plus bookends;32native readbacks percase","remaining21":"Not sampled in this SW-only temporal successor; predecessor preserved","expected_full_GPU_PNGs":96,"reconstructed_static_movie":false,"wall_clock_FPS_guaranteed":false},"sources_before":source_before,"sources_after":after8,"owned_progress_root":owned_root,"save_override_restored":not owns_override or str(game.save_override)==old_override,"autoload_pack_restored":not owns_override or pack_restored,"personal_save_accessed":false,"Game_load_roundtrip_tested":false,"driver_sessions":driver_sessions,"teardowns":teardown_rows,"source_modes":{"S":"literal accepted S5","SE":"literal accepted SE5","SW":"candidate SW8 built from accepted7 plus one approved rig370, actual start360; Main temporal pending","remaining_five":"literal published fca2/e46"},"other_views_optical_acceptance_pending":true,"extra_cardinal_PAIRS_pending":[0,2,4,6],"fast30Hz_speed420_diagonal_conditions_pending":12,"scope":"SW8 starter temporal candidate only: same3original stances x3native rates=9; GPU3at60 with96real readbacks. Source named370 starts360 before idle400, by documented pretrial design decision. Visual8 clock distinct from native5 event clock. Old R3 policies/FX/cost/Save5/lifecycle remain literal. Other7directions not re-approved. Gaps/occlusion recorded unchanged; no fit, tiers, fastapproach, publication or E1 approval."}
	var file8:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file8==null:push_error("Cannot write mining8 report");quit(2);return
	file8.store_string(JSON.stringify(report8,"\t",true,true));file8.close()
	print("SW8 TEMPORAL CANDIDATE | "+status8+" | attempted="+str(contexts.size())+" | executed="+str(executed8)+" | blocked="+str(blocked_count8)+" | PNG="+str(png_count8)+" | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if collection_okay8 else 1)

func _source7_exact(a: Variant,b: Variant) -> bool:
	if typeof(a)!=typeof(b):return false
	if a is Dictionary:
		if a.size()!=b.size():return false
		for key: Variant in a:
			if not b.has(key) or not _source7_exact(a[key],b[key]):return false
		return true
	if a is Array:
		if a.size()!=b.size():return false
		for index: int in range(a.size()):
			if not _source7_exact(a[index],b[index]):return false
		return true
	return a==b

func _expected_sampled_visual_keys8(sample_rate: int) -> Array[int]:
	# Independent ideal controller sampling from literal starts; never force a source frame.
	var expected: Array[int]=[]
	for tick: int in range(ceili(.475*sample_rate)+1):
		var elapsed: float=float(tick)/float(sample_rate)
		if elapsed>=.475:break
		var key: int=_oracle_key8(elapsed)
		if not expected.has(key):expected.append(key)
	return expected

func _source8_guards() -> void:
	var candidate: RefCounted=load("res://scripts/review/mining_sw8_source02.gd").new()
	var previous7: RefCounted=load("res://scripts/review/mining_sw7_source01.gd").new()
	if not _check(candidate.valid and previous7.valid,"Previous7 and candidate8 sources configure"):return
	var cache_before: Dictionary=candidate.snapshot()
	var mapped: Array=[0,1,2,3,4,5,-1,6]
	var differential_count:=0
	var new_still_count:=0
	for index: int in range(8):
		for feet: Vector2 in [Vector2.ZERO,Vector2(120.25,230.375),Vector2(17.125,31.875)]:
			var actual: Dictionary=candidate.pose(index,feet)
			_check(actual.get("valid",false),"Actual source8 pose / "+str(index)+" / "+str(feet))
			if index!=6:
				var expected: Dictionary=previous7.pose(int(mapped[index]),feet)
				_check(_source7_exact(actual,expected),"Every prior7 prepared dictionary exact / "+str(index)+" / "+str(feet))
				differential_count+=1
			else:
				_check(actual.get("still_id")=="sw-recover370-source01" and not actual.has("key_index"),"Historical source ID370, never fake native key_index")
				_check(actual.get("secondary_active",true)==false and actual.get("contact_checked",true)==false and actual.get("contact_expected") == null,"Single primary, free far hand and no-contact explicit")
				_check(actual.body_size==Vector2(54,54) and candidate.samples[index].canvas==Vector2(64,64) and candidate.samples[index].pivot==Vector2(32,60) and candidate.samples[index].registration_offset==Vector2.ZERO,"Strict64 near-idle shares exact root/pivot/registration")
				_check(float(actual.primary_error)<=2.0 and actual.tool_visible,"Real held primary grip <=2px; inactive far hand is not constrained to shaft")
				_check(actual.commands.size()==5,"Three own body layers plus two partitions of SAME rigid tool")
				new_still_count+=1
		_check(candidate.raw["keys"][index].cycle_index==index,"Explicit visual deck8order")
	var literal_starts: Array=[0,60,150,190,230,330,360,400]
	for index: int in range(8):
		var boundary: float=float(literal_starts[index])/1000.0
		_check(candidate.Authored.key_for_elapsed(boundary)==index,"Exact visual boundary "+str(index))
		_check(candidate.Authored.key_for_elapsed(boundary+0.000001)==index,"Boundary plus1us "+str(index))
		_check(candidate.Authored.key_for_elapsed(boundary-0.000001)==index-1,"Boundary minus1us "+str(index))
	_check(candidate.Authored.key_for_elapsed(.475)==7 and candidate.Authored.key_for_elapsed(.475001)==-1,"Visual end475 exact and beyond refused")
	_check(candidate.Authored.key_for_elapsed(NAN)==-1 and candidate.Authored.key_for_elapsed(INF)==-1,"Nonfinite visual time refuses")
	_check(candidate.Authored.key_for_elapsed(.190)==3 and previous7.Authored.key_for_elapsed(.190)==3,"Contact visual entry3 unchanged; native logicalK2 retained separately")
	var Recover: Script=load("res://scripts/review/authored_sw_recover370_pose01.gd")
	var modified: Dictionary=candidate.samples[6].duplicate(true);modified.sockets.secondary_active=true
	_check(not Recover.prepare(modified,candidate.equipment[6],Vector2.ZERO,candidate.contracts.recover,candidate.authority,47).get("valid",false),"Recover-only contract refuses secondary active")
	modified=candidate.samples[6].duplicate(true);modified.canvas=Vector2(64,96)
	_check(not Recover.prepare(modified,candidate.equipment[6],Vector2.ZERO,candidate.contracts.recover,candidate.authority,47).get("valid",false),"Recover-only contract refuses96canvas")
	modified=candidate.samples[6].duplicate(true);modified.still_id="other_still"
	_check(not Recover.prepare(modified,candidate.equipment[6],Vector2.ZERO,candidate.contracts.recover,candidate.authority,47).get("valid",false),"Recover-only contract refuses other ID")
	var cache_after: Dictionary=candidate.snapshot()
	_check(differential_count==21 and new_still_count==3 and int(cache_after.loads)==1 and int(cache_after.verified_images)==15 and int(cache_after.cached_textures)==15 and cache_before.pins==cache_after.pins,"Prior7 exact21diffs + new3origins; unique15PNGs decoded once")
	guard_rows.append({"case":"SW8_source_differential_and_boundaries","old_prepares_exact":differential_count,"new_still_prepares":new_still_count,"visual_starts_ms":literal_starts,"historical_source_name":"sw-recover370-source01","actual_start_ms":360,"native_duration_ms":475,"native_contact_ms":190,"new_images":0,"cache":cache_after,"scope":"Source equivalence/support only, never fluency verdict"})

func _pure_range_guards() -> void:
	super._pure_range_guards()
	_source8_guards()
	var comparisons: Array[Dictionary]=[]
	for offset: float in [-.01,.01]:
		var native: Dictionary=Intent.capture(Vector2(309+offset,336),Vector2.RIGHT,"mine","pickaxe",0,1)
		var before: Dictionary=native.duplicate(true)
		var old_decision: Dictionary=ReachR2.assess(native)
		var candidate: Dictionary=Neighbor.assess(native)
		_check(candidate.valid and candidate.eligible and native==before and candidate.cell==old_decision.cell and candidate.origin==old_decision.origin,"Neighbor8 removes ONLY2px boundary; intent/cell/origin never rewritten")
		comparisons.append({"offset":offset,"original_R2":old_decision,"neighbor8":candidate})
	var native: Dictionary=Intent.capture(Vector2(309,336),Vector2.RIGHT,"mine","pickaxe",0,1)
	var binding: Dictionary=Neighbor.capture(native)
	_check(Neighbor.matches(binding,native,native.origin,"mine"),"Neighbor candidate own snapshot schema matches exact context")
	var altered: Dictionary=binding.duplicate(true);altered.decision.eligible=false
	_check(not Neighbor.matches(altered,native,native.origin,"mine"),"Forged neighbor cached decision refused")
	altered=binding.duplicate(true);altered.schema=ReachR2.SCHEMA
	_check(not Neighbor.matches(altered,native,native.origin,"mine"),"Old R2 admission capsule cannot impersonate neighbor schema")
	for field: String in ["sequence","tier"]:
		var changed: Dictionary=native.duplicate(true);changed[field]=int(changed[field])+1
		_check(not Neighbor.matches(binding,changed,changed.origin,"mine"),"Candidate rejects changed native "+field)
	_check(not Neighbor.matches(binding,native,native.origin,"stone"),"Candidate rejects changed region")
	var far: Vector2=Grid.center(Grid.cell_at(native.origin)+Vector2i(4,4))
	var rejected: Dictionary=Neighbor.assess(Intent.capture(native.origin,Vector2.RIGHT,"mine","pickaxe",0,1,far),far)
	_check(not rejected.eligible and rejected.reason_code=="pointer_fallback_blocked","Far pointer never turns into allowed neighbor fallback")
	guard_rows.append({"case":"neighbor8_pure_admission_and_unchanged_R2_controls","rows":comparisons,"rejected_pointer":rejected,"native_world_claim":false})
	_depth_witness_guards8()

func _binding_guards() -> bool:
	# Separate bounded lifecycle checks after the nine/three fresh HP2 cases.
	var before: int=failures.size();var feet: Vector2=main.hero
	var tier_before_guard: int=int(game.equipment)
	if not _check(tier_before_guard==material_tier,"Guard begins with the actual tier reached through public upgrades"):return false
	var hp: int=game.get_resource_hp(ore_id,2);var copper: int=game.count("copper")
	var cell: Vector2i=main.work_intent("pickaxe").cell
	await _pointer_motion(Grid.center(cell))
	await driver.tap_key(KEY_SPACE)
	var native: Dictionary=main.active_work_intent.duplicate(true)
	var binding: Dictionary=main.r2_binding_snapshot().committed.duplicate(true)
	if not _check(Intent.validate(native) and native.tier==tier_before_guard and main.action_equipment_tier==tier_before_guard and bool(main.r2_snapshot().eligible) and ReachR2.matches(binding,native,feet,main.world.region),"Guard starts one actual eligible gesture with genuinely captured tier"):return false
	var rejected_contexts: Array[Dictionary]=[]
	for field: String in ["sequence","tier","region"]:
		var forged: Dictionary=native.duplicate(true)
		if field=="region":forged[field]="stone"
		else:forged[field]=int(forged[field])+3
		var refused: Dictionary=main.r2_snapshot(forged)
		_check(not refused.get("valid",false) and not refused.get("eligible",true) and not refused.has("spatial_admission_schema"),"Neighbor wrapper never reassesses INVALID captured context:"+field)
		rejected_contexts.append({"field":field,"forged":forged,"refused":refused})
	var forged_binding: Dictionary=binding.duplicate(true);forged_binding.decision.eligible=not bool(forged_binding.decision.eligible)
	_check(not ReachR2.matches(forged_binding,native,feet,main.world.region) and main.active_work_intent==native and main.r2_binding_snapshot().committed==binding,"Forged original cached decision refused; read-only probes preserve genuine capsule")
	guard_rows.append({"case":"neighbor8_invalid_context_not_spatial_denial","rows":rejected_contexts,"actual_native":native,"original_context_binding":binding})
	var pending: Dictionary=main.pending_tool_action.duplicate(true)
	var rejected: bool=main.begin_tool_action("hero_pickaxe",pending)
	_check(not rejected and main.active_work_intent==native and main.pending_tool_action==pending and main.r2_binding_snapshot().committed==binding and not bool(main.r2_binding_snapshot().admitting),"False begin during active action preserves committed intent/binding/pending and clears admission")
	# Actual input changes hover, selected tool and requested facing. No actor/tier assignment.
	var far: Vector2=Grid.center(Grid.cell_at(feet)+Vector2i(4,4))
	await _pointer_motion(far);await driver.tap_key(KEY_1)
	driver.steer(Vector2.UP);driver.step();driver.release_all()
	_check(main.hero==feet and main.active_work_intent==native and main.action_equipment_tier==int(native.tier) and main.tool==0 and main.r2_binding_snapshot().committed==binding and bool(main.r2_snapshot().eligible),"Changed pointer/slot/direction input cannot rewrite captured feet, heading, tier or R2 binding")
	await driver.tap_key(KEY_ESCAPE)
	var paused_timer: float=main.tool_action_timer
	var paused_pending: Dictionary=main.pending_tool_action.duplicate(true)
	var paused_binding: Dictionary=main.r2_binding_snapshot().committed.duplicate(true)
	for tick: int in range(4):driver.step()
	_check(main.ui.modal and main.tool_action_timer==paused_timer and main.pending_tool_action==paused_pending and main.r2_binding_snapshot().committed==paused_binding and main.active_work_intent==native,"Actual pause retains frozen timeline/context without contact")
	await driver.tap_key(KEY_ESCAPE)
	_check(not main.ui.modal and main.tool_action_timer==paused_timer,"Actual resume keeps paused action time")
	main.cancel_tool_action()
	_check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and not bool(main.r2_snapshot().binding_active),"Public cancel deactivates binding and pending contact")
	var invalid: Dictionary=pending.duplicate(true);invalid.intent=invalid.intent.duplicate(true);invalid.intent.sequence=int(invalid.intent.sequence)+3
	var cancelled_binding: Dictionary=main.r2_binding_snapshot().committed.duplicate(true)
	var invalid_begin: bool=main.begin_tool_action("hero_pickaxe",invalid)
	_check(not invalid_begin and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and main.r2_binding_snapshot().committed==cancelled_binding and not bool(main.r2_binding_snapshot().admitting),"False begin with invalid next sequence leaves no active action and preserves prior binding")
	var returned: Dictionary=main.r2_binding_snapshot();returned.committed.clear()
	_check(main.r2_binding_snapshot().committed==cancelled_binding,"Diagnostic binding accessor returns independent deep copy")
	for tick: int in range(ceili(.55/driver.dt)):driver.step()
	_check(game.get_resource_hp(ore_id,2)==hp,"Cancelled gesture has no delayed damage")
	await driver.tap_key(KEY_4);await _pointer_motion(far)
	var preview: Dictionary=main.work_intent("pickaxe")
	# use_pointer_tool aims BEFORE capturing. A far (+4,+4) cell click snaps
	# the canonical fallback to SE even when this guard started facing SW.
	# Predict from the input, never from returned native cell or selected ore.
	var click_heading: Vector2=Vector2(1,1).normalized()
	var click_fallback: Vector2i=Grid.cell_at(feet)+Vector2i(1,1)
	var facing_before_click: Vector2=main.facing
	var sequence_before_click: int=int(main.work_sequence)
	var screen_click: Vector2=driver.world_to_screen(far)
	var click_transform: Transform2D=main.get_global_transform_with_canvas()
	var hovered: Control=root.gui_get_hovered_control()
	var hovered_state: Dictionary={"present":hovered!=null}
	if hovered!=null:hovered_state.merge({"path":str(hovered.get_path()),"mouse_filter":hovered.mouse_filter,"visible":hovered.is_visible_in_tree(),"rect":hovered.get_global_rect()},true)
	_check(main.tool==3 and not main.ui.modal and main.pointer_aim_available() and main.hero==feet and Rect2(Vector2.ZERO,Vector2(root.size)).has_point(screen_click) and (click_transform.affine_inverse()*screen_click).distance_to(far)<0.001 and main.pointer_work_point.distance_to(far)<0.001 and Intent.heading(far-feet)==click_heading,"Far real event preconditions: idle world viewport, same feet, pickaxe, camera roundtrip, explicit far pointer and predicted SE heading")
	await driver.mouse_click_world(far)
	var far_native: Dictionary=main.active_work_intent.duplicate(true)
	var far_range: Dictionary=main.r2_snapshot()
	var far_binding: Dictionary=main.r2_binding_snapshot()
	_check(Intent.validate(far_native) and not far_native.has("pointer_point") and far_native.cell==click_fallback and far_range.cell==Grid.cell_at(far) and not bool(far_range.eligible) and far_range.reason_code=="pointer_fallback_blocked","Far real click keeps rejected pointer metadata in own binding while canonical fallback follows click heading and has none")
	_check(far_native.origin==feet and far_native.heading==click_heading and Intent.heading(main.facing)==click_heading and int(far_native.sequence)==sequence_before_click+1 and int(main.work_sequence)==int(far_native.sequence) and far_native.work_point.is_equal_approx(feet+click_heading*25.0) and bool(far_range.binding_active) and far_range.binding_stage=="committed_actual_native_intent" and far_range.native_cell==click_fallback and far_range.pointer==far and far_binding.committed.pointer==far and far_binding.committed.native_intent==far_native and ReachR2.matches(far_binding.committed,far_native,feet,main.world.region),"Real click reached world exactly once; captured origin/heading/sequence/fallback and rejected pointer remain bound, never a GUI-only action")
	guard_rows.append({"case":"far_click_direction_oracle02","pre_click_preview":preview,"pre_click_facing":facing_before_click,"pre_click_work_sequence":sequence_before_click,"input_world_point":far,"input_screen_point":screen_click,"canvas_transform":click_transform,"hovered_control":hovered_state,"predicted_heading":click_heading,"predicted_fallback_cell":click_fallback,"native_after_real_click":far_native,"R2_after":far_range,"binding_after":far_binding,"old_preview_cell_equals_actual":preview.cell==far_native.cell,"reason":"World use_pointer_tool changes look before capture; pre-click work_intent is not a post-click cell oracle.","no_position_or_state_assignment":true})
	_check(main.active_mining_contact.is_empty() and main.mining_target_cell_snapshot().cell==Grid.cell_at(far) and not bool(main.mining_target_cell_snapshot().eligible),"Far request has no initial fallback geometry or false eligible indicator")
	var debit_count:=0;var spent:=0.0
	for tick: int in range(ceili(.6/driver.dt)):
		var expected_energy: float=_expected_energy_after_tick(driver.dt);driver.step()
		var cost: float=expected_energy-float(game.energy)
		if absf(cost)>.0001:debit_count+=1;spent+=cost
	_check(main.active_work_intent.is_empty() and game.get_resource_hp(ore_id,2)==hp and debit_count==0 and absf(spent)<.0001 and main.contact_marks.is_empty(),"Far fallback gesture completes with no HP/energy/FX effects")
	await _pointer_motion(Grid.center(cell));await driver.tap_key(KEY_SPACE)
	var fresh: Dictionary=main.active_work_intent.duplicate(true)
	_check(Intent.validate(fresh) and fresh.sequence>native.sequence and not ReachR2.matches(binding,fresh,feet,main.world.region),"New actual sequence never reuses old R2 binding")
	var floor_state: Dictionary=game.dungeon_state.duplicate(true)
	main.set_region("stone",Vector2(1184,312),false)
	_check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and not bool(main.r2_snapshot().binding_active) and not ReachR2.matches(binding,native,main.hero,main.world.region),"Public map transition cancels and invalidates old context")
	for tick: int in range(ceili(.55/driver.dt)):driver.step()
	_check(game.dungeon_state==floor_state and game.count("copper")==copper,"Map-cancelled action never affects old floor/rewards")
	# Title/new-game lifecycle without copying _ready or swapping configured World.
	main.show_title()
	_check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and not bool(main.r2_snapshot().binding_active),"Public title clears action context")
	if not await _start_private_story("binding_guard_tier_"+str(tier_before_guard)):return false
	_check(game.equipment==0,"Actual new-story reset starts at tier0, independently of prior guard tier")
	await driver.tap_key(KEY_4);await driver.tap_key(KEY_SPACE)
	var new_game_native: Dictionary=main.active_work_intent.duplicate(true)
	var new_game_binding: Dictionary=main.r2_binding_snapshot()
	_check(Intent.validate(new_game_native) and new_game_native.tier==0 and main.action_equipment_tier==0 and not bool(new_game_binding.admitting) and new_game_binding.admission.is_empty() and ReachR2.matches(new_game_binding.committed,new_game_native,main.hero,main.world.region) and not ReachR2.matches(binding,new_game_native,main.hero,main.world.region),"Actual new game begins fresh binding without reviving old region/native context")
	main.cancel_tool_action()
	guard_rows.append({"case":"actual_binding_lifecycle","native":native,"binding":binding,"far_native":far_native,"far_range":far_range,"fresh_native":fresh,"new_game_native":new_game_native,"false_begin_return":rejected,"tier_mutation_scope":"Actual pre-guard selected/captured tier frozen under input; public new-story reset0. No progression assignment in guard.","tier_before_guard":tier_before_guard,"captured_guard_tier":native.tier,"new_game_tier":new_game_native.tier,"pending_floor_unchanged_before_new_game":true})
	return failures.size()==before

func _conserved_navigation_R2() -> Dictionary:
	# Only the fixed TEST stop criterion from original72contexts; never admission.
	var candidate: Dictionary=main.r2_snapshot()
	return candidate.get("context_snapshot",candidate).duplicate(true)

func _depth_witness_guards8() -> void:
	# Minimal synthetic protocol witnesses only, not game art or native contact.
	var metal:=Image.create_empty(4,4,false,Image.FORMAT_RGBA8);metal.set_pixel(1,1,Color.RED)
	var stone:=Image.create_empty(4,4,false,Image.FORMAT_RGBA8);stone.set_pixel(0,0,Color.GREEN)
	var body:=Image.create_empty(4,4,false,Image.FORMAT_RGBA8);body.set_pixel(1,1,Color.WHITE)
	var images: Dictionary={"res://tests/fx_head.png":metal,"res://tests/fx_stone.png":stone,"res://tests/fx_body.png":body}
	var resolver: Callable=func(path: String):return images.get(path)
	var head: Dictionary={"source":"res://tests/fx_head.png","source_sha256":"a".repeat(64),"command_source":Rect2(0,0,4,4),"command_destination":Rect2(0,0,4,4),"rotation":0.0,"factor":1.0,"head_region":Rect2(1,1,1,1),"metal_rgba32":[0xff0000ff]}
	var surface: Dictionary={"source":"res://tests/fx_stone.png","source_sha256":"a".repeat(64),"variant_id":"synthetic_no_shadow","native_canvas":Vector2(4,4),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}
	var geometry: Dictionary={"valid":true,"source":surface.source,"source_sha256":surface.source_sha256,"variant_id":surface.variant_id,"draw_rect":Rect2(11,11,4,4)}
	var subject=DepthWitnessTest.new()
	var cases: Array[Dictionary]=[]
	for depth: int in [10,-10]:
		var commands: Array=[{"kind":"equipment","path":head.source,"source":head.command_source,"destination":head.command_destination,"origin":Vector2(10,10),"rotation":0.0,"factor":1.0,"depth":depth}]
		var visible: Dictionary=subject.evaluate(commands,geometry,resolver,head,surface,Vector2(11.6,11.6),depth,false)
		_check(visible.get("witness",false) and visible.point==Vector2(11.5,11.5),"Official positive/negative head depth yields same closed source point when visible")
		commands.append({"kind":"body","path":"res://tests/fx_body.png","source":Rect2(0,0,4,4),"destination":Rect2(10,10,4,4),"depth":0})
		var actor: Dictionary=subject.evaluate(commands,geometry,resolver,head,surface,Vector2(11.6,11.6),depth,false)
		_check(bool(actor.get("witness",false))==(depth==10),"Depth0 body hides only the negative-depth head, actual command order preserved")
		if depth==-10:_check(int(actor.get("visible_head_pixels",-1))==0 and not Vector2(actor.point).is_finite(),"Fully actor-occluded head has no contact point or zero-gap substitution")
		commands.resize(1)
		var covered: Dictionary=subject.evaluate(commands,geometry,resolver,head,surface,Vector2(11.6,11.6),depth,true)
		_check(not covered.get("witness",false) and int(covered.get("target_hidden_head_pixels",0))==1,"Later opaque target cannot supply a visible hidden-head witness")
		var mismatch: Dictionary=subject.evaluate(commands,geometry,resolver,head,surface,Vector2(11.6,11.6),-depth,false)
		_check(not mismatch.get("witness",false) and mismatch.reason_code=="head_command_missing","Wrong expected official depth is a protocol refusal, never a visual gap")
		cases.append({"depth":depth,"visible":visible,"body_occluded":actor,"target_covered":covered,"wrong_depth":mismatch})
	guard_rows.append({"case":"synthetic_witness_depth_and_occlusion","rows":cases,"game_art_or_native_approval":false})

func _conserved_stance_label8(condition: String) -> String:
	return "former_R2_eligible" if condition=="first_R2_eligible" else condition
