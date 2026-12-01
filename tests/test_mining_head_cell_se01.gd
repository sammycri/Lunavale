extends "res://tests/test_neighbor8_SEfixed06_02.gd"
## Real mine, original approaches and gesture probes; new whole-cell policy.
const HEAD_MAIN := "res://tests/review_main_head_cell_se01.gd"
const HeadCell = preload("res://scripts/review/mining_head_cell_se01.gd")
const HEAD_FREEZE := "res://docs/evidence/e1_mining_head_cell_20261111/source_freeze01.json"

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	var extra: Variant=JSON.parse_string(FileAccess.get_file_as_string(HEAD_FREEZE))
	if not _check(extra is Dictionary and extra.size()==3,"Three private pilot files frozen"):
		return false
	for path: String in extra:
		if not _check(FileAccess.get_sha256(path)==extra[path],"Pilot source exact: "+path):
			return false
		expected_pins8[path]=extra[path]
	expected_pins8[HEAD_FREEZE]=FileAccess.get_sha256(HEAD_FREEZE)
	return true

func _pure_range_guards() -> void:
	super._pure_range_guards()
	for origin: Vector2 in [Vector2(913.2852,338.8561),Vector2(919.8849,345.4559),Vector2(-30,-12),Vector2(32-HeadCell.HEAD_X,64-HeadCell.HEAD_Y)]:
		var reached: Dictionary={}
		for tier: int in range(4):
			var intent: Dictionary=Intent.capture(origin,Intent.DIRECTIONS[1],"mine","pickaxe",tier,1)
			var selected: Dictionary=HeadCell.select_cell(intent,Vector2.INF)
			var oracle:=Vector2i(floori((float(origin.x)+29.252246796617893)/32.0),floori((float(origin.y)+11.134309663386276)/32.0))
			_check(selected.accepted and selected.reached==oracle,"Scalar floor before display; also negative tiles")
			var cell_rect: Rect2=Grid.rect(oracle)
			for offset: Vector2 in [Vector2(.125,.125),Vector2(31.875,.125),Vector2(.125,31.875),Vector2(31.875,31.875)]:
				var pointed: Dictionary=HeadCell.select_cell(intent,cell_rect.position+offset)
				_check(pointed.accepted and pointed.requested==oracle,"Any point in this reached tile has the same effect when SE is the committed view")
			var refused: Dictionary=HeadCell.select_cell(intent,Grid.center(oracle+Vector2i.DOWN))
			_check(not refused.accepted and refused.reached==oracle and refused.requested==oracle+Vector2i.DOWN,"Unreachable explicit cell cannot redirect to the reached cell")
			_check(reached.is_empty() or selected==reached,"Same semantic projection for all four tiers in pure selector")
			reached=selected
	_check(HeadCell.select_cell({},Vector2.INF).is_empty(),"Malformed native intent rejected")

func _create_main() -> bool:
	var scene8: PackedScene=load("res://scenes/main.tscn") as PackedScene
	var review8: Script=load(HEAD_MAIN) as Script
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
	if not _check(sw5_status.get("valid",false) and int(sw5_status.get("loads",0))==1 and int(sw5_status.get("parsed_keys",0))==5 and int(sw5_status.get("verified_images",0))==8,"Accepted SW5 shelf initialized once, fivekeys/eightPNGs; Main cycle not yet accepted"):return false
	var source06: Dictionary=sources8.get("SE_source06",{})
	if not _check(source06.get("valid",false) and source06.get("loads",0)==1 and source06.get("verified_images",0)==3 and source06.get("cached_textures",0)==3,"Source06 own posture + rigid published tool decoded once with three strong textures"):return false
	for feet05: Vector2 in [Vector2(.125,.25),Vector2(120.5,220.75),Vector2(-5.875,999.875)]:
		var pose05: Dictionary=main.contact_source06.pose(feet05)
		if not _check(pose05.get("valid",false) and pose05.get("target_input_used",true)==false and pose05.get("canonical_contact_claim",true)==false and pose05.native_working_edge.distance_to(main.contact_source06.authored_edge)<.001 and pose05.primary_error<=2.0 and pose05.secondary_error<=2.0,"Source06 independent fractional-origin composition keeps own edge/two grips; no target/oldQ25 fitting"):return false
	if not _check(not main.contact_source06.pose(Vector2.INF).get("valid",true) and not main.contact_source06.pose(Vector2.ZERO,94).get("valid",true),"Source06 rejects invalid feet/non47 composition; literal2x is not new body geometry"):return false
	var definitions8: Array=[]
	for path8: String in [SMALL_VARIANT,LARGE_VARIANT]:definitions8.append(JSON.parse_string(FileAccess.get_file_as_string(path8)))
	if not _check(main.configure_tile_resource_review(definitions8).get("valid",false),"Original copper1x1/2x2 review art/geometry without fitting"):return false
	var layer8:=CanvasLayer.new();main.add_child(layer8);caption=Label.new();caption.position=Vector2(14,88);caption.add_theme_color_override("font_color",Color("f3d1a0"));layer8.add_child(caption)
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
	var expected_cell := Vector2i(29,10) if probe_condition=="center" else Vector2i(29,11)
	var expected_hit := probe_condition!="center"
	var selection: Dictionary=main.mining_head_cell_snapshot()
	var preview: Dictionary=main.mining_preview()
	var outline: Dictionary=main.mining_target_cell_snapshot()
	if not _check(str(main.hero)==BASELINE24_FEET[active_direction8+"|"+probe_condition],"Identical native input approaches and feet to preserved Source06"):
		return false
	if not _check(selection.accepted and selection.reached==expected_cell and selection.requested==expected_cell and outline.cell==expected_cell,"Projected metal centre selects the declared whole tile and indicator"):
		return false
	if not _check((not preview.is_empty())==expected_hit and (not expected_hit or preview.resource_id==ore_id),"Far cell leaves original copper alone; either near cell resolves current original copper"):
		return false
	# Check visual authoring metadata against the exact anchor frozen in the
	# selection helper. The displayed vector is for observation only.
	var prepared: Dictionary=main.contact_source06.pose(main.hero)
	var head: Dictionary=main.contact_source06.head()
	var metal_centre: Vector2=head.head_region.get_center()-head.command_source.position
	var grip: Vector2=main.contact_source06.equipment.grip_primary
	var authored_origin: Vector2=main.contact_source06.native_origin
	var unsnapped: Vector2=main.hero+(authored_origin-Vector2(32,60)+(metal_centre-grip).rotated(head.rotation))*prepared.scale
	var snapped: Vector2=prepared.tool_origin+(metal_centre-grip).rotated(head.rotation)*prepared.scale
	if not _check(unsnapped.distance_to(selection.head)<.001 and snapped.distance_to(selection.head)<.708,"Semantic centre matches authored rig; renderer snaps by at most half a pixel per axis"):
		return false
	driver.dt=1.0/rate
	row8["action_executed"]=true
	row8["head_selection"]=selection
	row8["head_outline"]=outline
	if not await _gesture8(row8,expected_hit,Vector2i(approach8.cell)):
		return false
	if expected_hit:
		hits+=1
		if not _check(visual_results8[-1].visual_status=="closed_contact","Close, legal hit has real visual contact and witnessed effect"):
			return false
	else:
		denials+=1
		row8["empty_cell_free_swing"]=true
	if not _check(_neighbors()==neighbors_before and main.world.data==canonical.data and _footprint_count(ore_id)==4,"Only permitted partial HP mutation; all world geometry and neighbors intact"):return false
	var saved8: bool=game.save_game()
	var save8: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(game.save_override))) if saved8 else null
	if not _check(saved8 and save8 is Dictionary and int(save8.get("version",-1))==5,"Native private Save5 after actual partial or denied action"):return false
	row8["private_save"]={"path":str(game.save_override),"sha256":FileAccess.get_sha256(str(game.save_override)),"saved":saved8,"load_roundtrip_tested":false}
	row8["status"]="executed";row8["completed"]=failures.size()==before8
	return failures.size()==before8

func _finish8() -> void:
	await _destroy_main()
	if owns_override:
		pack_restored=game.unpack(old_pack)
		game.save_override=old_override
		_check(pack_restored and str(game.save_override)==old_override,"Private save and Game restored")
	var after: Dictionary=_hashes()
	if not source_before.is_empty():
		_check(after==source_before,"Pilot and frozen predecessors byte-exact")
	var expected: int=3 if only60 else 9
	var pngs: int=0
	for row: Dictionary in observations:
		if row.has("path"):
			pngs+=1
	_check(strike_rows.size()==expected and hits==expected*2/3 and denials==expected/3,"Two closed hits and one free empty swing per rate")
	_check(visual_results8.size()==hits and pngs==(15 if capture else 0) and not sticky_focus_lost,"All witnessed hits and focused native images accounted")
	var output:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if output==null:
		push_error("Cannot write head-cell pilot report")
		quit(2)
		return
	var report: Dictionary={
		"schema":"lv_mining_head_cell_SE_private_Main01",
		"passed":failures.is_empty(),
		"checks":checks,"failures":failures,"capture":capture,"focus_lost":sticky_focus_lost,
		"hits":hits,"empty_free_swings":denials,"PNGs":pngs,
		"contexts":contexts,"strikes":strike_rows,"observations":observations,"visual_results":visual_results8,
		"pack_restored":pack_restored,"save_override_restored":not owns_override or str(game.save_override)==old_override,
		"publication":false,"E1_complete":false,
		"scope":"Same SE starter on one native 2x2 copper, three old approaches, original action clock and pose. No small ore, other views, temporal cycle, production or full reach acceptance."
	}
	output.store_string(JSON.stringify(report,"	",true,true))
	output.close()
	print("HEAD CELL SE | checks=%d failures=%d hits=%d empty=%d PNGs=%d"%[checks,failures.size(),hits,denials,pngs])
	quit(0 if failures.is_empty() else 1)
