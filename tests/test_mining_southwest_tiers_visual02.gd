extends "res://tests/test_mining_head_cell_se01.gd"
## SW sibling of the archived SE proof. Same copper profiles and native hit checks.
const SHARED_PINS := "res://docs/evidence/e1_mining_joint_scene_20261112/tiers_pins01.json"
const SOUTH_MATERIALS := ["starter", "copper", "iron", "lunar"]
const UPGRADE_COSTS := [{"copper":5,"wood":4}, {"iron":6,"wood":6}, {"crystal":8,"gear":2}]
var reviewed_tier := SOUTH_MATERIALS.find(OS.get_environment("LUNAVALE_SOUTH_TIER"))

func _install_review_tier() -> bool:
	for index: int in range(reviewed_tier):
		var price := 100 * (index + 1)
		var grant: Dictionary = game.grant_reward("review:south_tiers:%d" % index,
			{"source":"story", "items":UPGRADE_COSTS[index], "money":price}, false)
		var money: int = game.money
		if not _check(grant.get("success", false) and game.upgrade() and game.equipment == index + 1 and game.money == money-price,
			"Actual upgrade in an isolated story"):
			return false
	return _check(game.equipment == reviewed_tier, "Expected genuine equipment")

var shared_view := OS.get_environment("LUNAVALE_MINING_SHARED_VIEW")
var shared_size := OS.get_environment("LUNAVALE_MINING_SHARED_SIZE")

func _load_freeze8() -> bool:
	if not _check(shared_view == "down_left" and shared_size in ["1x1", "2x2"] and reviewed_tier >= 0, "Explicit view and footprint"):
		return false
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SHARED_PINS))
	expected_pins8 = raw.pins.duplicate(true)
	expected_pins8[SHARED_PINS] = FileAccess.get_sha256(SHARED_PINS)
	expected_pins8.merge(SW_TIER_PINS,true)
	expected_pins8[get_script().resource_path] = FileAccess.get_sha256(get_script().resource_path)
	for path: String in expected_pins8:
		if not _check(FileAccess.get_sha256(path) == expected_pins8[path], "Frozen shared input: " + path):
			return false
	return true

var visual_ore: Dictionary = {}
var small_rows: Array[Dictionary]=[]
var small_images: Array[Dictionary]=[]

func footprint_size() -> Vector2i:
	return Vector2i.ONE if shared_size == "1x1" else Vector2i(2, 2)

func _create_main() -> bool:
	var scene8: PackedScene=load("res://scenes/main.tscn") as PackedScene
	var review8: Script=load("res://tests/review_main_mining_southwest_tiers01.gd") as Script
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
	if not _check(main.sw_materials.valid and main.configure_common_copper(), "Exact signed SW tiers and shared copper profiles"):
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
	if not await _start_private_story("small_"+str(current_case)) or not _install_review_tier():return false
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
	visual_ore = small
	ore_id=small.id
	ore_origin=small.tile_origin
	neighbors_before=_neighbors()
	if not _check(_footprint_count(ore_id)==footprint_size().x*footprint_size().y and game.get_resource_hp(ore_id,2)==2,"Original footprint and HP2"):return false
	if not _check(await _walk_pair(approach),"Native approach preserves hero and ore registration"):return false
	var lane := int(OS.get_environment("LUNAVALE_SOUTH_LANE"))
	if lane != 0:
		var start: Vector2 = main.hero
		var prior_dt: float = driver.dt
		driver.steer(Vector2(signi(lane), 0))
		driver.dt = absf(float(lane)) / float(main.WALK_SPEED)
		driver.step()
		driver.steer(Vector2.DOWN)
		driver.dt = .00001
		driver.step()
		driver.release_all()
		driver.dt = prior_dt
		driver.step()
		if not _check(main.hero.distance_to(start + Vector2(lane, 0)) < .003 and main.actor_direction(main.facing) == "down_left",
			"Physical lateral approach reaches requested lane"):
			return false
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
	var copper_before: int=game.count("copper")
	var xp_before := int(game.skills.get("mining", 0))
	var starting_feet: Vector2 = main.hero
	var exact_keys: Dictionary = {}
	var debit:=0.0
	var consume:=0
	if case_capture and _full_cycle() and not await _small_capture(row.case + "_00"):
		return false
	await driver.tap_key(KEY_SPACE)
	var initial_intent: Dictionary=main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(initial_intent) and initial_intent.get("tier") == reviewed_tier and main.action_equipment_tier == reviewed_tier and main.active_mining_family!=null,"Real key begins complete gesture with or without ore"):return false
	driver.dt=1.0/rate
	var actual_contact: Dictionary={}
	for tick: int in range(1,ceili(.475*rate)+2):
		var energy_expected: float=_expected_energy_after_tick(driver.dt)
		var pending: bool=not main.pending_tool_action.is_empty()
		driver.step()
		debit+=energy_expected-float(game.energy)
		if main.active_mining_family != null:
			var key: int = main.SW8_SOURCE.Authored.key_for_elapsed(main.tool_timeline_elapsed())
			var pose: Dictionary = main._joint_sw_pose(main.hero) if main._new_sw_active() else main._sw5_pose(main.hero)
			var original: Dictionary = main._sw_reference_pose(main.hero,main._new_sw_active())
			if not _check(_verify_sw_pose(pose,original,starting_feet,reviewed_tier),"All eight native SW frames keep the signed body, gear geometry and captured atlas"):
				return false
			exact_keys[key] = pose.commands.filter(func(command):return command.kind=="equipment").map(func(command):return command.path)
		if case_capture and _full_cycle() and not await _small_capture(row.case + "_%02d" % tick):
			return false
		if pending and main.pending_tool_action.is_empty():
			consume+=1
			actual_contact=_probe_small(small)
			var geometry: Dictionary = main.tile_resource_pose(small)
			var target_after: bool = main.semantic_mining_layers(main.motion_snapshot()).is_empty() and geometry.sort_position.y > main.hero.y
			actual_contact["visible_contact"] = main.southwest_visible_contact(small, target_after)
			if not _check(bool(actual_contact.visible_contact.witness) == should_hit,
				"South visible head and the native hit agree: " + str(actual_contact.visible_contact)):
				return false
			if case_capture and not _full_cycle() and not await _small_capture(row.case):return false
	var hp_after := maxi(0, hp_before - (1+reviewed_tier if should_hit else 0))
	var depleted := hp_after == 0
	if not _check(consume==1 and is_equal_approx(debit,4.0 if should_hit else 0.0)
		and game.get_resource_hp(ore_id,2)==hp_after and exact_keys.size() == 8
		and game.count("copper")-copper_before == int(depleted)
		and int(game.skills.get("mining", 0))-xp_before == (8 if depleted else 0),
		"One hit, correct strength, exact energy, five keys and one reward on depletion"):
		return false
	if not _check(_footprint_count(ore_id)==(0 if depleted else footprint_size().x*footprint_size().y) and _neighbors()==neighbors_before and main.world.data==canonical.data,"Original tile and neighbors remain intact"):return false
	if not _check(not actual_contact.is_empty() and actual_contact.optical.get("valid",false),"Real K2 and authored silhouette measured"):
		return false
	var events: Array=main.contact_fx_snapshot().events
	if not _check(events.size()==int(should_hit),"Exactly one native feedback event on hit"):
		return false
	row.status="executed"
	small_rows.append({"case":row.case,"rate":rate,"condition":probe_condition,"resource":small.id,"tile":ore_origin,
		"approach":approach,"samples":samples,"chosen":chosen,"K2":actual_contact,"hits":int(should_hit),"debit":debit,
		"HP_after":game.get_resource_hp(ore_id,2),"outline":chosen.selection.requested,"feedback":events,"tier":reviewed_tier,"material":SOUTH_MATERIALS[reviewed_tier],"keys":exact_keys,"copper_delta":game.count("copper")-copper_before,"xp_delta":int(game.skills.get("mining",0))-xp_before})
	if should_hit:
		var event: Dictionary = events[0]
		if not _check(event.visual_status == "closed_contact" and event.witness.get("witness",false) and event.marks_after == event.marks_before + 1
			and event.witness.captured_tier == reviewed_tier and event.witness.get("display_tier",0) == reviewed_tier
			and event.witness.source == main.sw_materials.paths[reviewed_tier] and (reviewed_tier == 0 or event.witness.gear_source == event.witness.source)
			and event.strength == 1 + reviewed_tier,
			"South real hit emits one mark at the new contact"):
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
	small_images.append(_sw_signed_visual_frame(path))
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
		"cases":small_rows,"images":small_images,"scope":"Private Southwest original GPU cycles with signed tier pose and planted feet.",
		"normal_publication":false,"sources_before":source_before,"sources_after":_hashes(),"lane":int(OS.get_environment("LUNAVALE_SOUTH_LANE")),"restored":restored,"view":shared_view,"footprint":shared_size}, "	",true,true))
	file.close()
	print("S BEVEL HEAD CELL | checks=%d failures=%d samples=%d"%[checks,failures.size(),small_rows.size()])
	quit(0 if failures.is_empty() else 1)

const SW_TIER_PINS := {
	"res://docs/evidence/e1_mining_joint_scene_20261112/southwest_tiers01/sw_tier_geometry01.json":"a91f4633dacc4923620e4da2e4f3a9ba5e0386d1368bba5ab0188c3f070a1749",
	"res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json":"fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae",
	"res://assets/art/action_v6/mining_southwest_cycle8_01/profile_pending02.json":"9a4f5397341f02988087d005a3f55c4ee3323a2fc495492c8eab97cb4ac5d4b0",
	"res://assets/art/action_v6/mining_SW_fixed_gesture01/contact01/fixture01.json":"b927078b43bb66cd3adce1d26e35bc6f95bee47926b45feef1b2bc7a89999089",
	"res://assets/art/action_v6/mining_southwest_projection01/tool01/source01.png":"2a0029a68e07dfd4970d27f9c29189357763c51c6d58e7c600ee4c27aac54831",
	"res://assets/art/action_v6/mining_lunavale_tiers03_expansion01/SW/native_sources01/sw-copper03/full.png":"37b4b58887b88dae71f9954201c428d6a1faf43bfc469f3e79a40bde43061fb2",
	"res://assets/art/action_v6/mining_lunavale_tiers03_expansion01/SW/native_sources01/sw-iron03/full.png":"6222b8a76c0e9089206fbdfce67aacd51ded80c48bcaec20f5467043552b9965",
	"res://assets/art/action_v6/mining_lunavale_tiers03_expansion01/SW/native_sources01/sw-lunar03/full.png":"35bf2b3876c39ac17c51ee2c8b79a31c19379842b0a142475cbb2dac7ed064ba",
	"res://tests/mining_southwest_tier_layer01.gd":"6786965eb072795c70e6bc94682a9a459c9c8f5a1665325ed38b0c835ea9de09",
	"res://tests/review_main_mining_southwest_tiers01.gd":"d9765a287a968499e5de7f5dc54c060bdb00541650dc94736d1a2ebc82ca7459",
}

func _verify_sw_pose(pose: Dictionary,original: Dictionary,feet: Vector2,tier: int) -> bool:
	if not pose.get("valid",false) or not original.get("valid",false) or pose.feet != feet or pose.commands.size() != original.commands.size():
		return false
	for i: int in range(pose.commands.size()):
		var expected: Dictionary = original.commands[i].duplicate()
		if expected.kind == "equipment":
			expected.path = main.sw_materials.paths[tier]
			if main.sw5_source.texture(expected.path) == null:
				return false
		if expected != pose.commands[i]:
			return false
	return true

func _sw_signed_visual_frame(path: String) -> Dictionary:
	var active: bool = main.active_mining_family != null and main.tool_action_timer > 0
	var elapsed: float = main.tool_timeline_elapsed()
	var key: int = main.SW8_SOURCE.Authored.key_for_elapsed(elapsed) if active else -1
	var pose: Dictionary = {}
	var partition: Dictionary = {}
	if active:
		pose = main._joint_sw_pose(main.hero) if main._new_sw_active() else main._sw5_pose(main.hero)
		partition = main.semantic_mining_layers(main.motion_snapshot())
	var geometry: Dictionary = main.tile_resource_pose(visual_ore)
	return {"path":path,"sha256":FileAccess.get_sha256(path),"feet_screen":driver.world_to_screen(main.hero),
		"actor_feet":main.hero,"elapsed":elapsed,"key":key,"focused":DisplayServer.window_is_focused(),
		"clock":main.active_mining_family.contact_seconds() if active else -1.0,
		"pose":pose,"partitioned":partition.get("split",false),"rock_sort_y":geometry.get("sort_position",Vector2.ZERO).y}
