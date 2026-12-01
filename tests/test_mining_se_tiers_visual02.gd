extends "res://tests/test_mining_head_cell_se_bevel01.gd"

const SE_COMMON_PINS := {
	"res://tests/review_main_mining_se_tiers02.gd": "fd7d180a0894942398f40bfa6684742031026b8a6b8c78172539de1c408be178",
	"res://tests/review_main_mining_se_free03.gd": "edc591dda12f8da2e718ed88da7736140f96e1baefbe809ba92e3221f8fd3df4",
	"res://docs/evidence/e1_discovery_next_gate/local_wayfinding_release01.json": "e905346ca80f0f490f8558a243d1b60630d0897d57cec42f3cd226a2a7f50baf",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/shared_copper01/receipt01.json": "481f7c3405c3c7188f235bc38889d095c82a8f077a449d7f8c93c0300b27b00d",
	"res://scripts/main.gd": "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26",
	"res://scripts/dungeon_landmarks.gd": "2b4f92de9c03f35147a7da674e4f40b8d70cb5ec5bae5f115194a1eea90134ef",
	"res://tools/test.ps1": "43f17af5d08a34e0534ece95ef94523f27b99d8d2ab0d7ee5b5e4af876869e2f",
	"res://tests/review_main_mining_se_common01.gd": "42c105b12027e51d5ae0c52fde76cac634f11c579d72d706a235480834fd5013",
	"res://project.godot": "5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06",
	"res://scripts/touch_controls.gd": "4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c",
	"res://scripts/world.gd": "0afd5a481d0d4021fbdd786acb9180f187056af6e1e3c27d3560b823f4db7f27",
	"res://scripts/outdoor_layouts.gd": "1caa4aab9c231d4782c8c0ea25ad70efb381e9918ce5d16735791e0055576c1c",
	"res://scripts/game_state.gd": "c7d448cbe94f4b2584a48855a56c6df679cf7ba248256e6d29ba1823cef99014",
	"res://assets/art/rigid_actions_v1/sword/publication.json": "065ed2aad26eb5074eac71d3772fc64e37b815ae4985e1db18a3908d8e7f3f91",
	"res://assets/art/rod_actions_v1/publication.json": "c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7",
	"res://assets/art/net_actions_v1/publication.json": "3723cd9f4c0697f8de064d37dbae8388a1c3bcc8665ca6007ef42b61f30c27de",
	"res://tests/test_discovery_approach_native01.gd": "1f8c20798cc07b208bd62514df7f579c6022633205775b092c75ddc5f040e441",
	"res://docs/evidence/e1_mining_SE_fixed_gesture_20261031/Main_freeze02.json": "c19a303e2c26cf33bb244111b4c37437704bea3e3d024d81cfe165c383035d30",
	"res://docs/evidence/e1_mining_head_cell_20261111/source_freeze01.json": "90b5463af7fcc7d51f46c2588f9476a7247eef8244d6a9f2c6e2918e284153d1",
	"res://docs/evidence/e1_mining_SE_bevel_20261111/source_freeze01.json": "92e4ef9863556de24cab91d8b746f50b257bb2bb3bc4a48a7027684db187eb40",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/variant_pending01.json": "a9e676e6f96746904028e31a83904b2df5a9dfdf49680712efeaa01880ff7355",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/source.png": "52e90122384045f69e01f1b964dead1e13a5866b7bd2647e2c35f18722e63e21",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/variant_pending01.json": "faa3b18fe9c186b3ab37cc4e16f3f556e55867db3ca643b9480c31175dead45c",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png": "71fcf8278516bcce2652b17aee14b08e3ba4008259384625929ea8c5a8684303"
}

## Reuse signed SE input and record optical misses independently from native effects.
const SE_COMMON_MAIN := "res://tests/review_main_mining_se_tiers02.gd"
const SE_BEVEL_FREEZE := "res://docs/evidence/e1_mining_SE_bevel_20261111/source_freeze01.json"
const SE_MATERIALS := ["starter", "copper", "iron", "lunar"]
const UPGRADE_COSTS := [{"copper": 5, "wood": 4}, {"iron": 6, "wood": 6}, {"crystal": 8, "gear": 2}]
var tier := SE_MATERIALS.find(OS.get_environment("LUNAVALE_SE_TIER"))
var using_common_se := false

func _equip_review_tier() -> bool:
	for index: int in range(tier):
		var price := 100 * (index + 1)
		var grant: Dictionary = game.grant_reward("review:se_upgrade:%d" % index,
			{"source": "story", "items": UPGRADE_COSTS[index], "money": price}, false)
		var funds: int = game.money
		if not _check(grant.get("success", false) and game.upgrade() and game.equipment == index + 1 and game.money == funds - price,
			"Authentic isolated tier upgrade"):
			return false
	return _check(game.equipment == tier, "Equipped material")

var se_common_size := Vector2i.ONE

func _run() -> void:
	var source := OS.get_environment("LUNAVALE_MINING_REVIEW_SE_ART")
	var footprint := OS.get_environment("LUNAVALE_MINING_REVIEW_FOOTPRINT")
	if source != "common" or footprint not in ["1x1", "2x2"] or tier < 0:
		push_error("Choose original/common copper and 1x1/2x2 for SE headless review")
		quit(2)
		return
	using_common_se = source == "common"
	se_common_size = Vector2i.ONE if footprint == "1x1" else Vector2i(2, 2)
	await super._run()

func footprint_size() -> Vector2i:
	return se_common_size

func _load_freeze8() -> bool:
	var core: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE8))
	var pilot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HEAD_FREEZE))
	var bevel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SE_BEVEL_FREEZE))
	if not _check(core.pins.size() >= 231 and pilot.size() == 3 and bevel.pins.size() == 6,
		"Original mining, authored selection and SE bevel closures"):
		return false
	expected_pins8 = core.pins.duplicate(true)
	expected_pins8.merge(pilot, true)
	expected_pins8.merge(bevel.pins, true)
	expected_pins8.merge(SE_COMMON_PINS, true)
	var own: String = get_script().resource_path
	expected_pins8[own] = FileAccess.get_sha256(own)
	for path: String in expected_pins8:
		if not _check(FileAccess.get_sha256(path) == str(expected_pins8[path]), "Pinned current SE input " + path):
			return false
	return true

func _probe_small(resource: Dictionary) -> Dictionary:
	var result := super._probe_small(resource)
	var geometry: Dictionary = main.tile_resource_pose(resource)
	result["asset"] = geometry.source
	result["variant"] = geometry.variant_id
	result["anchor"] = geometry.get("ground_anchor_world")
	result["partitioned"] = main.bevel_optical(resource, float(geometry.sort_position.y) > float(main.hero.y))
	result["pose_continuity"] = main.free_pose_continuity()
	result["pose_branch"] = main.free_pose_branch_snapshot()
	return result

func _se_slide(ore: Dictionary) -> Array[Dictionary]:
	var trace: Array[Dictionary] = []
	driver.dt = 1.0 / rate
	driver.steer(Vector2(1, 1).normalized())
	for tick: int in range(ceili(.2 * rate)):
		driver.step()
		var sample := _probe_small(ore)
		trace.append(sample)
		if not sample.preview_matches or not _in_floor():
			break
	driver.release_all()
	driver.step()
	return trace

func _create_main() -> bool:
	var scene8: PackedScene=load("res://scenes/main.tscn") as PackedScene
	var review8: Script=load(SE_COMMON_MAIN) as Script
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
	if not _check(main.configure_se_common_art(using_common_se), "Selected copper assets compile privately"):
		return false
	var layer:=CanvasLayer.new()
	main.add_child(layer)
	caption=Label.new()
	caption.position=Vector2(14,88)
	layer.add_child(caption)
	return true

func _case8(row: Dictionary) -> bool:
	if not await _create_main():return false
	if case_capture and not await _acquire_focus():return false
	if not _check(not case_capture or only60, "Capture at 60 Hz"):return false
	if not await _start_private_story("small_"+str(current_case)) or not _equip_review_tier():return false
	if not _check(game.select_dungeon_generation(2,CAPABILITIES,SIZES,false).get("valid",false),"Generated V2 copper footprints"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	main.set_region("mine",Vector2.ZERO,false,1,false)
	if not _check(_in_floor() and main.world.data==canonical.data,"Unedited native floor"):return false
	var small: Dictionary={}
	var approach: Dictionary={}
	for candidate: Dictionary in main.world.resources:
		if candidate.kind!="copper" or Grid.footprint(candidate).size!=footprint_size():
			continue
		var route: Dictionary=_pair_approach(candidate,PAIRS[8])
		if route.get("valid",false) and main.world.has_line_of_sight(Grid.center(route.outside),Grid.center(route.cell),str(candidate.id)):
			small=candidate
			approach=route
			break
	if not _check(not small.is_empty(),"First ordinal copper of declared footprint with a valid SE route"):return false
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
		var heading:=Vector2(1,1).normalized()
		var natural_delta: Vector2=heading*float(main.WALK_SPEED)*driver.dt
		driver.steer(heading)
		for step: int in range(1,21):
			var before: Vector2=main.hero
			driver.step()
			var sample: Dictionary=_probe_small(small)
			samples.append(sample)
			var first_reach: bool=probe_condition=="first_R2_eligible" and sample.selection.get("reached")==ore_origin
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
	var copper_before: int = game.count("copper")
	var xp_before: int = int(game.skills.get("mining", 0))
	var keys := {}
	if case_capture and not await _small_capture(row.case + "_00"):return false
	await driver.tap_key(KEY_SPACE)
	var initial_intent: Dictionary=main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(initial_intent) and main.active_mining_family != null and initial_intent.tier == tier and main.pending_tool_action.get("strength") == tier + 1,"Real key begins complete gesture with or without ore"):return false
	driver.dt=1.0/rate
	var actual_contact: Dictionary={}
	for tick: int in range(1,ceili(.475*rate)+2):
		var energy_expected: float=_expected_energy_after_tick(driver.dt)
		var pending: bool=not main.pending_tool_action.is_empty()
		driver.step()
		debit+=energy_expected-float(game.energy)
		if case_capture and not await _small_capture(row.case + "_%02d" % tick):return false
		var pose: Dictionary = main.se_tier_readback()
		if not pose.is_empty():
			if not _check(pose.valid and pose.feet == initial_intent.origin and pose.paths == ([] if pose.key == 4 else [pose.expected]),
				"Authored body registration and own tier atlas in every key"):
				return false
			keys[pose.key] = pose.expected
		if pending and main.pending_tool_action.is_empty():
			consume+=1
			actual_contact=_probe_small(small)
	var hp_after := maxi(0, hp_before - tier - 1) if should_hit else hp_before
	var depleted := hp_after == 0
	var copper_delta: int = game.count("copper") - copper_before
	var xp_delta: int = int(game.skills.get("mining", 0)) - xp_before
	var occupied := 0 if depleted else footprint_size().x * footprint_size().y
	if not _check(keys.size() == 5 and consume == 1 and is_equal_approx(debit, 4.0 if should_hit else 0.0)
		and game.get_resource_hp(ore_id, 2) == hp_after and copper_delta == int(depleted) and xp_delta == (8 if depleted else 0),
		"One native contact, exact tier force, energy and once-only reward"):
		return false
	if not _check(_footprint_count(ore_id) == occupied and _neighbors() == neighbors_before and main.world.data == canonical.data,
		"Only a depleted reservation is released"):
		return false
	if not _check(not actual_contact.is_empty() and actual_contact.optical.get("valid",false),"Real K2 and authored silhouette measured"):
		return false
	var events: Array=main.contact_fx_snapshot().events
	if not _check(events.size()==int(should_hit),"Exactly one native feedback event on hit"):
		return false
	var event: Dictionary = events[0] if should_hit else {}
	var effect_pass: bool = not should_hit or (event.get("visual_status") == "closed_contact" and int(event.marks_after) == int(event.marks_before) + 1)
	var contact_pass: bool = (float(chosen.optical.get("nearest_gap",INF)) == 0.0) == should_hit
	var trace: Array[Dictionary] = []
	if probe_condition == "first_collision" and not depleted:
		trace = _se_slide(small)
	row.status="executed"
	small_rows.append({"case":row.case,"rate":rate,"condition":probe_condition,"resource":small.id,"tile":ore_origin,
		"approach":approach,"samples":samples,"chosen":chosen,"K2":actual_contact,"hits":int(should_hit),"debit":debit,
		"HP_after":game.get_resource_hp(ore_id,2),"outline":chosen.selection.requested,"effect":event,
		"tier":tier,"keys":keys,"depleted":depleted,"copper_delta":copper_delta,"xp_delta":xp_delta,
		"optical_passed":contact_pass,"effect_passed":effect_pass,"slide":trace})
	var continuity: Dictionary = actual_contact.pose_continuity
	if not _check(continuity.get("valid", false) and continuity.get("free") == not should_hit
		and continuity.same_feet and continuity.same_body_registration
		and float(continuity.primary_error) <= 2.0 and float(continuity.secondary_error) <= 2.0,
		"Actual K2 proves the bounded two-hand pose and unchanged body registration"):
		return false
	if not _check(Vector2(continuity.shift).length() <= 6.0
		and Vector2(continuity.prepare_to_hit).dot(Vector2(continuity.prepare_to_pose)) > 0.0
		and Vector2(continuity.hit_to_recover).dot(Vector2(continuity.pose_to_recover)) > 0.0,
		"The empty pose keeps both phases in their original direction"):
		return false
	if not _check(contact_pass and effect_pass and (float(actual_contact.optical.nearest_gap) == 0.0) == should_hit
		and int(actual_contact.optical.head_pixels) == (45 if should_hit else 42),
		"Free K2 and admitted K2 use independent masks and keep native effects"):
		return false
	if using_common_se:
		for sample: Dictionary in samples + trace:
			if not _check(sample.optical.get("valid", false) and (float(sample.optical.nearest_gap) == 0.0) == bool(sample.preview_matches),
				"Whole-cell admission and projected metal agree on common-copper approach/slide"):
				return false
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
	_check(small_rows.size()==count and small_images.size()==(count * 31 if capture else 0) and not sticky_focus_lost,"Complete native matrix and focus")
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:quit(2);return
	file.store_string(JSON.stringify({"passed":failures.is_empty(),"checks":checks,"failures":failures,
		"cases":small_rows,"images":small_images,"art": "common" if using_common_se else "original",
		"sources_before":source_before,"sources_after":_hashes(),"footprint":[se_common_size.x,se_common_size.y],"scope":"Private SE tier matrix, native whole-cell selection, exact signed atlas, contact and reward. Slide projection is available on the retained starter stone.",
		"normal_publication":false,"restored":restored}, "	",true,true))
	file.close()
	print("BEVEL HEAD CELL | checks=%d failures=%d samples=%d"%[checks,failures.size(),small_rows.size()])
	quit(0 if failures.is_empty() else 1)

func _small_capture(label: String) -> bool:
	if not await super._small_capture(label):
		return false
	var frame: Dictionary = small_images.back()
	var pose: Dictionary = main.se_tier_readback()
	frame.animation_key = pose.get("key", -1)
	frame.actor_feet = main.hero
	frame.focused = DisplayServer.window_is_focused()
	frame.elapsed = main.tool_timeline_elapsed()
	return true
