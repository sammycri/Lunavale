extends "res://tests/test_mining_head_cell_se01.gd"
## SW sibling of the archived SE proof. Same copper profiles and native hit checks.
var small_rows: Array[Dictionary]=[]
var small_images: Array[Dictionary]=[]

func footprint_size() -> Vector2i:
	return Vector2i.ONE

func _create_main() -> bool:
	var scene8: PackedScene=load("res://scenes/main.tscn") as PackedScene
	var review8: Script=load("res://tests/review_main_head_cell_sw01.gd") as Script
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
	var definitions: Array=[]
	for path: String in [SMALL_VARIANT,LARGE_VARIANT]:
		definitions.append(JSON.parse_string(FileAccess.get_file_as_string(path)))
	if not _check(main.configure_tile_resource_review(definitions).get("valid",false),"Exact copper art profiles"):
		return false
	var layer:=CanvasLayer.new()
	main.add_child(layer)
	caption=Label.new()
	caption.position=Vector2(14,88)
	layer.add_child(caption)
	return true

func _case8(row: Dictionary) -> bool:
	row.case=str(row.case).replace("down_right","down_left")
	if not await _create_main():return false
	if case_capture and not await _acquire_focus():return false
	if not await _start_private_story("small_"+str(current_case)):return false
	if not _check(game.select_dungeon_generation(2,CAPABILITIES,SIZES,false).get("valid",false),"Generated V2 copper footprints"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	main.set_region("mine",Vector2.ZERO,false,1,false)
	if not _check(_in_floor() and main.world.data==canonical.data,"Unedited native floor"):return false
	if not _check(main.sw_contact!=null and main.sw_contact.valid,"Frozen SW starter art composed in review Main"):
		return false
	var small: Dictionary={}
	var approach: Dictionary={}
	for candidate: Dictionary in main.world.resources:
		if candidate.kind!="copper" or Grid.footprint(candidate).size!=footprint_size():
			continue
		var pair: Array=PAIRS[9].duplicate()
		if footprint_size()==Vector2i.ONE:
			pair[2]=Vector2i.ZERO
		var route: Dictionary=_pair_approach(candidate,pair)
		if route.get("valid",false) and main.world.has_line_of_sight(Grid.center(route.outside),Grid.center(route.cell),str(candidate.id)):
			small=candidate
			approach=route
			break
	if not _check(not small.is_empty(),"First ordinal copper of declared footprint with a valid SW route"):return false
	ore_id=small.id
	ore_origin=small.tile_origin
	neighbors_before=_neighbors()
	if not _check(_footprint_count(ore_id)==footprint_size().x*footprint_size().y and game.get_resource_hp(ore_id,2)==2,"Original footprint and HP2"):return false
	if not _check(await _walk_pair(approach),"Native approach preserves hero and ore registration"):return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool==3,"Actual pickaxe slot"):
		return false
	var samples: Array[Dictionary]=[_probe_small(small)]
	var stopped:=probe_condition=="center"
	if not stopped:
		var heading:=Vector2(-1,1).normalized()
		var natural_delta: Vector2=heading*float(main.WALK_SPEED)*driver.dt
		driver.steer(heading)
		for step: int in range(1,21):
			var before: Vector2=main.hero
			driver.step()
			var sample: Dictionary=_probe_small(small)
			samples.append(sample)
			var first_reach: bool=probe_condition=="first_R2_eligible" and sample.selection.get("reached")==approach.cell
			var first_block: bool=probe_condition=="first_collision" and (main.hero-before).distance_to(natural_delta)>.001
			if first_reach or first_block:
				stopped=true
				break
		driver.release_all()
		driver.step()
	if not _check(stopped,"Native path reaches intended stance or physical collision"):
		return false
	var chosen: Dictionary=_probe_small(small)
	var should_hit: bool=probe_condition!="center"
	if not _check(chosen.preview_matches==should_hit,"Expected center free swing or genuine ore cell"):
		return false
	var hp_before: int=game.get_resource_hp(ore_id,2)
	var debit:=0.0
	var consume:=0
	await driver.tap_key(KEY_SPACE)
	var initial_intent: Dictionary=main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(initial_intent) and main.active_mining_family!=null,"Real key begins complete gesture with or without ore"):return false
	driver.dt=1.0/rate
	var actual_contact: Dictionary={}
	for tick: int in range(1,ceili(.475*rate)+2):
		var energy_expected: float=_expected_energy_after_tick(driver.dt)
		var pending: bool=not main.pending_tool_action.is_empty()
		driver.step()
		debit+=energy_expected-float(game.energy)
		if pending and main.pending_tool_action.is_empty():
			consume+=1
			actual_contact=_probe_small(small)
			if case_capture and not await _small_capture(row.case):return false
	if not _check(consume==1 and is_equal_approx(debit,4.0 if should_hit else 0.0) and game.get_resource_hp(ore_id,2)==hp_before-(1 if should_hit else 0),"Native selection charges and changes HP at most once"):return false
	if not _check(_footprint_count(ore_id)==footprint_size().x*footprint_size().y and _neighbors()==neighbors_before and main.world.data==canonical.data,"Original tile and neighbors remain intact"):return false
	if not _check(not actual_contact.is_empty() and actual_contact.optical.get("valid",false),"Real K2 and authored silhouette measured"):
		return false
	var events: Array=main.contact_fx_snapshot().events
	if not _check(events.size()==int(should_hit),"Exactly one native feedback event on hit"):
		return false
	row.status="executed"
	small_rows.append({"case":row.case,"rate":rate,"condition":probe_condition,"resource":small.id,"tile":ore_origin,
		"approach":approach,"samples":samples,"chosen":chosen,"K2":actual_contact,"hits":int(should_hit),"debit":debit,
		"HP_after":game.get_resource_hp(ore_id,2),"outline":chosen.selection.requested,"feedback":events})
	if should_hit:
		var event: Dictionary=events[0]
		if not _check(event.visual_status=="closed_contact" and event.marks_after==event.marks_before+1,
			"Actual hit closes visibly and emits one mark at the witness"):
			return false
	return true

func _probe_small(resource: Dictionary) -> Dictionary:
	var selection: Dictionary=main.mining_head_cell_snapshot()
	var preview: Dictionary=main.mining_preview()
	return {"feet":main.hero,"selection":selection,"preview_matches":preview.get("resource_id")==resource.id,
		"optical":main.bevel_optical(resource),"rect":main.tile_resource_pose(resource).draw_rect}

func _small_capture(label: String) -> bool:
	caption.text="Cobre "+str(footprint_size())+" | "+label+" | contato nativo"
	main.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	if not _check(DisplayServer.window_is_focused() and not sticky_focus_lost,"Focused native K2"):return false
	var path:=output_root+"/"+label+".png"
	var image: Image=root.get_texture().get_image()
	if not _check(image.get_size()==Vector2i(960,540) and image.save_png(path)==OK,"Original K2 viewport"):return false
	small_images.append({"path":path,"sha256":FileAccess.get_sha256(path),"feet_screen":driver.world_to_screen(main.hero)})
	return true

func _finish8() -> void:
	await _destroy_main()
	var restored:=false
	if owns_override:
		restored=game.unpack(old_pack)
		game.save_override=old_override
		_check(restored and str(game.save_override)==old_override,"Private game state restored")
	if not source_before.is_empty():
		_check(_hashes()==source_before,"Pinned native inputs preserved")
	var count: int=3 if only60 else 9
	_check(small_rows.size()==count and small_images.size()==(count if capture else 0) and not sticky_focus_lost,"Complete native matrix and focus")
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:quit(2);return
	file.store_string(JSON.stringify({"passed":failures.is_empty(),"checks":checks,"failures":failures,
		"cases":small_rows,"images":small_images,"scope":"Private SW starter, real whole cell selection and native authored witness. Three footsteps on one generated ore of this size per clock.",
		"normal_publication":false,"restored":restored}, "	",true,true))
	file.close()
	print("SW BEVEL HEAD CELL | checks=%d failures=%d samples=%d"%[checks,failures.size(),small_rows.size()])
	quit(0 if failures.is_empty() else 1)
