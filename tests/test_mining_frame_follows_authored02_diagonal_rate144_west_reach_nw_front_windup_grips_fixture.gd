extends "res://tests/test_mining_head_cell_se01.gd"
## SW sibling of the archived SE proof. Same copper profiles and native hit checks.
const BUNDLE_FIXTURE := "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/follow02/frame_follows_authored02_diagonal_rate144_west_reach_nw_front_windup_grips/fixture_bundle_west04.json"
const FrameBundle = preload("res://scripts/mining_frame_bundle.gd")
const SHARED_PINS := "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/follow02/frame_follows_authored02_diagonal_rate144_west_reach_nw_front_windup_grips/sources01.json"
var shared_view := OS.get_environment("LUNAVALE_MINING_SHARED_VIEW")
var shared_size := OS.get_environment("LUNAVALE_MINING_SHARED_SIZE")

func _load_freeze8() -> bool:
	if not _check(shared_view in ["down", "down_left"] and shared_size in ["1x1", "2x2"], "Explicit view and footprint"):
		return false
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SHARED_PINS))
	expected_pins8 = raw.pins.duplicate(true)
	expected_pins8[SHARED_PINS] = FileAccess.get_sha256(SHARED_PINS)
	for path: String in expected_pins8:
		if not _check(FileAccess.get_sha256(path) == expected_pins8[path], "Frozen shared input: " + path):
			return false
	return true

var small_rows: Array[Dictionary]=[]
var small_images: Array[Dictionary]=[]

func footprint_size() -> Vector2i:
	return Vector2i.ONE if shared_size == "1x1" else Vector2i(2, 2)

func _create_main() -> bool:
	var scene8: PackedScene=load("res://scenes/main.tscn") as PackedScene
	var review8: Script=load("res://tests/main_mining_frame_follows_authored02_diagonal_rate144_west_reach_nw_front_windup_grips.gd") as Script
	if not _check(scene8!=null and scene8.can_instantiate() and review8!=null and review8.can_instantiate(),"Late-loaded Main scene and mining8 subclass compile/instantiate"):return false
	main=scene8.instantiate()
	if not _check(is_instance_valid(main),"Actual Main scene exists before script attachment"):return false
	main.set_script(review8)
	if not _check(main.get_script()==review8 and main.has_method("_install_mining_publication"),"Opt-in composed Main attached"):
		main.free();main=null;return false
	root.add_child(main);main.set_process(false)
	if not _check(is_instance_valid(main.world) and is_instance_valid(main.ui) and is_instance_valid(main.camera) and main.world.get_script().resource_path=="res://scripts/world.gd","Normal World, UI and camera created before ready"):return false
	driver=Driver.new(main,1.0/60.0)
	if main.music!=null:main.music.set_volume(0)
	await driver.settle()
	var published8: Dictionary=main.mining_family_production_snapshot()
	if not _check(published8.get("enabled",false) and published8.get("valid",false) and published8.get("profile_sha256","")==PUBLISHED_SHA and main.mining_family_review_snapshot().is_empty() and not main.mineral_profile_fixture,"Installed v3 is selected by ordinary startup before applying the fixture"):return false
	if not _check(_configure_signed_profile(), "Complete family and signed copper surfaces installed together"):
		return false
	var layer:=CanvasLayer.new()
	main.add_child(layer)
	caption=Label.new()
	caption.position=Vector2(14,88)
	layer.add_child(caption)
	return true

func _case8(row: Dictionary) -> bool:
	row.case=str(row.case).replace("down_right", shared_view)
	if not await _create_main():return false
	if case_capture and not await _acquire_focus():return false
	if not await _start_private_story("small_"+str(current_case)):return false
	if not _check(game.select_dungeon_generation(2,CAPABILITIES,SIZES,false).get("valid",false),"Generated V2 copper footprints"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	main.set_region("mine",Vector2.ZERO,false,1,false)
	if not _check(_in_floor() and main.world.data==canonical.data,"Unedited native floor"):return false
	if not _check((main.s8_material_source.valid if shared_view == "down" else main.sw_contact.valid), "Signed direction source"):
		return false
	var small: Dictionary={}
	var approach: Dictionary={}
	for candidate: Dictionary in main.world.resources:
		if candidate.kind!="copper" or Grid.footprint(candidate).size!=footprint_size():
			continue
		var pair: Array=PAIRS[1 if shared_view == "down" else 9].duplicate()
		if footprint_size()==Vector2i.ONE:
			pair[2]=Vector2i.ZERO
		var route: Dictionary=_pair_approach(candidate,pair)
		if route.get("valid",false) and main.world.has_line_of_sight(Grid.center(route.outside),Grid.center(route.cell),str(candidate.id)):
			small=candidate
			approach=route
			break
	if not _check(not small.is_empty(),"First ordinal copper of declared footprint with a valid S route"):return false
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
		var heading := Vector2.DOWN if shared_view == "down" else Vector2(-1, 1).normalized()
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
	if case_capture and _full_cycle() and not await _small_capture(row.case + "_00"):
		return false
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
		if case_capture and _full_cycle() and not await _small_capture(row.case + "_%02d" % tick):
			return false
		if pending and main.pending_tool_action.is_empty():
			consume+=1
			actual_contact=_probe_small(small)
			if OS.get_environment("LUNAVALE_MINING_SHARED_TRANSLATIONS") == "1" or main.planted_sw:
				var translations: Dictionary = main.probe_contact_translations(small)
				if not _check(translations.valid, "Visible contact offset audit: " + str(translations.get("reason", ""))):
					return false
				actual_contact["translations"] = translations
				if main.planted_sw:
					var centered: Dictionary = translations.results[76]
					if not _check(centered.delta == [0, 0] and centered.contact == should_hit,
						"Planted SW visible contact matches the actual admitted cell"):
						return false
			if case_capture and not _full_cycle() and not await _small_capture(row.case):return false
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
	if main.planted_sw and should_hit:
		var event: Dictionary = events[0]
		if not _check(event.visual_status == "closed_contact" and event.marks_after == event.marks_before + 1,
			"Planted SW real hit emits one mark at the new contact"):
			return false
	return true

func _probe_small(resource: Dictionary) -> Dictionary:
	var selection: Dictionary=main.mining_head_cell_snapshot()
	var preview: Dictionary=main.mining_preview()
	return {"feet":main.hero,"selection":selection,"preview_matches":preview.get("resource_id")==resource.id,
		"optical":main.bevel_optical(resource),"rect":main.tile_resource_pose(resource).draw_rect,"surface":main.tile_resource_pose(resource).source}

func _full_cycle() -> bool:
	return OS.get_environment("LUNAVALE_MINING_SW_FULL_CYCLE") == "1"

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
	_check(small_rows.size()==count and small_images.size()==(count * (31 if _full_cycle() else 1) if capture else 0) and not sticky_focus_lost,"Complete native matrix and focus")
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:quit(2);return
	file.store_string(JSON.stringify({"passed":failures.is_empty(),"checks":checks,"failures":failures,
		"cases":small_rows,"images":small_images,"scope":"Private S starter, real whole cell selection and native authored witness. Three footsteps on one generated ore of this size per clock.",
		"normal_publication":false,"restored":restored,"view":shared_view,"footprint":shared_size}, "	",true,true))
	file.close()
	print("S BEVEL HEAD CELL | checks=%d failures=%d samples=%d"%[checks,failures.size(),small_rows.size()])
	quit(0 if failures.is_empty() else 1)

func _configure_signed_profile() -> bool:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BUNDLE_FIXTURE))
	var installed: Dictionary = main.mining_family_production_snapshot()
	var pointer_before := FileAccess.get_sha256(main.MiningFamilyCatalogScript.PATH)
	var load_fixture: Dictionary = FrameBundle.load_fixture(raw,main.art.motion_texture)
	if not _check(load_fixture.valid and load_fixture.family != null and load_fixture.variants.size() == 2,
		"The signed fixture assembles all poses, surfaces and the contact observer"):
		return false
	var not_approved := FrameBundle.load_manifest(raw,main.art.motion_texture)
	if not _check(not not_approved.valid and not_approved.family == null and not_approved.variants.is_empty(),
		"The same pending source is rejected by the production reader"):
		return false
	var metadata := {"valid":true,"enabled":true,"reason_code":"","profile_path":BUNDLE_FIXTURE,
		"profile_sha256":FileAccess.get_sha256(BUNDLE_FIXTURE),"family_id":load_fixture.family_id,
		"family":load_fixture.family}
	var incomplete := metadata.duplicate()
	incomplete.frame_bundle = {"variants":load_fixture.variants,"contact":null}
	if not _check(not main._install_mining_publication(incomplete) and main._mining_family_production == null
		and main._mining_production_variants.is_empty()
		and main.mining_family_production_snapshot().reason_code == "publication_frame_bundle_missing",
		"Incomplete payload exposes neither the family nor mineral variants"):
		return false
	var legacy: Dictionary = main.MiningFamilyCatalogScript.load_production(main.art.motion_texture)
	if not _check(main._install_mining_publication(legacy) and main.mining_family_production_snapshot() == installed
		and main._mining_production_variants.is_empty(), "Installed v3 reload preserves its public status"):
		return false
	metadata.frame_bundle = {"variants":load_fixture.variants,"contact":load_fixture.contact}
	if not _check(main._install_mining_publication(metadata) and main._mining_family_production == load_fixture.family
		and main._mining_frame_contact == load_fixture.contact and main._mining_production_variants == load_fixture.variants
		and main.tile_resource_review_snapshot().is_empty(), "Ordinary install path owns the full fixture result"):
		return false
	var cuff: Dictionary = load_fixture.family.configure_south_cuff(main.art.motion_texture)
	if not _check(cuff.get("valid",false),"Candidate south cuff matches the signed source: "+str(cuff)):
		return false
	var southeast: Dictionary = load_fixture.family.configure_southeast_cuffs(main.art.motion_texture)
	if not _check(southeast.get("valid",false),"Candidate southeast cuffs match the signed sources: "+str(southeast)):
		return false
	var north: Dictionary = load_fixture.family.configure_north_follow(main.art.motion_texture)
	if not _check(north.get("valid",false),"Candidate north reach matches the signed sources: "+str(north)):
		return false
	var edge: Dictionary = load_fixture.family.configure_northwest_w03(main.art.motion_texture,true)
	if not _check(edge.get("valid",false),"Candidate northwest edge matches the signed sources: "+str(edge)):
		return false
	var northeast: Dictionary = load_fixture.family.configure_northeast_reach(main.art.motion_texture,true)
	if not _check(northeast.get("valid",false),"Candidate northeast reach and recovery match the signed sources: "+str(northeast)):
		return false
	var west_reach: Dictionary = load_fixture.family.configure_west_reach(main.art.motion_texture)
	if not _check(west_reach.get("valid",false),"Candidate west reach and recovery match the signed sources: "+str(west_reach)):
		return false
	var front: Dictionary = load_fixture.family.configure_northwest_front(main.art.motion_texture)
	if not _check(front.get("valid",false),"Candidate northwest front matches the signed atlas: "+str(front)):
		return false
	var snapshot: Dictionary = main.mining_family_production_snapshot()
	return _check(not snapshot.has("family") and not snapshot.has("frame_bundle")
		and snapshot.profile_sha256 == metadata.profile_sha256
		and FileAccess.get_sha256(main.MiningFamilyCatalogScript.PATH) == pointer_before,
		"Status contains only metadata and the installed pointer stays literal")

