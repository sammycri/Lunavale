extends "res://tests/test_mining_head_cell_se01.gd"
## SW sibling of the archived SE proof. Same copper profiles and native hit checks.
const SHARED_PINS := "res://docs/evidence/e1_mining_joint_scene_20261112/tiers_pins01.json"
const SOUTH_MATERIALS := ["starter", "copper", "iron", "lunar"]
const UPGRADE_COSTS := [{"copper":5,"wood":4}, {"iron":6,"wood":6}, {"crystal":8,"gear":2}]
const NoticeLayout = preload("res://scripts/combat_feedback_layout.gd")
const NOTICE_INSETS := Vector4(42, 28, 36, 24)
var exposure := OS.get_environment("LUNAVALE_NOTICE_EXPOSURE")
var viewport_choice := OS.get_environment("LUNAVALE_NOTICE_VIEWPORT")
var logical_size := Vector2i(640, 360) if viewport_choice == "compact" else Vector2i(960, 540)
var exposure_sample: Dictionary = {}
var input_sample: Dictionary = {}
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
	if not _check(exposure in ["edge", "touch"] and viewport_choice in ["regular", "compact"] and only60 and not capture,
		"Explicit private headless edge or touch fixture at 60 Hz"):
		return false
	if not _check(shared_view == "down" and shared_size in ["1x1", "2x2"] and reviewed_tier >= 0, "Explicit view and footprint"):
		return false
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SHARED_PINS))
	if not _check(FileAccess.get_sha256(SHARED_PINS) == "88f172e87f32e9d6305a8209c9b9e3096f1c421d9bf96f95c23b61b78a0773e1",
		"Signed joint matrix"):
		return false
	expected_pins8 = raw.pins.duplicate(true)
	expected_pins8["res://scripts/combat_feedback_layout.gd"] = "9f2872fdbf3532952c190850d2419567de69b031e40bb33e6e0dd67aabc55e71"
	expected_pins8["res://tests/review_main_mining_notice_stable02.gd"] = "6033e4c244a0001bbf261e3c25f68cee35025ac8656cb00678bb8d02318a6a81"
	expected_pins8[get_script().resource_path] = FileAccess.get_sha256(get_script().resource_path)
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
	var review8: Script=load("res://tests/review_main_mining_notice_stable02.gd") as Script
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
	root.size = logical_size
	root.content_scale_size = logical_size
	await driver.settle()
	main.touch_controls.configure({"mode":"on" if exposure == "touch" else "off","safe_insets":NOTICE_INSETS})
	main._sync_safe_ui()
	await driver.settle()
	var expected_safe := Rect2(Vector2(NOTICE_INSETS.x, NOTICE_INSETS.y),
		Vector2(logical_size) - Vector2(NOTICE_INSETS.x + NOTICE_INSETS.z, NOTICE_INSETS.y + NOTICE_INSETS.w))
	if not _check(main.get_viewport_rect().size == Vector2(logical_size) and main.ui.safe_ui_rect() == expected_safe,
		"Actual viewport and HUD use the declared asymmetric safe area"):
		return false
	var published8: Dictionary=main.mining_family_production_snapshot()
	if not _check(published8.get("enabled",false) and published8.get("valid",false) and published8.get("profile_sha256","")==PUBLISHED_SHA and main.mining_family_review_snapshot().is_empty() and not main.mineral_profile_fixture,"Official immutable normal family retained; no catalog injection/reload"):return false
	if not _check(main.configure_common_copper(), "Exact shared copper profiles"):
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
		if not _check(main.hero.distance_to(start + Vector2(lane, 0)) < .003 and main.actor_direction(main.facing) == "down",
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
	exposure_sample = {}
	input_sample = {}
	if not await _begin_notice_gesture():
		return false
	var initial_intent: Dictionary=main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(initial_intent) and initial_intent.get("tier") == reviewed_tier and main.action_equipment_tier == reviewed_tier and main.active_mining_family!=null,"Real key begins complete gesture with or without ore"):return false
	driver.dt=1.0/rate
	var actual_contact: Dictionary={}
	var notices: Array[Dictionary] = []
	for tick: int in range(1,ceili(.475*rate)+2):
		var energy_expected: float=_expected_energy_after_tick(driver.dt)
		var pending: bool=not main.pending_tool_action.is_empty()
		driver.step()
		debit+=energy_expected-float(game.energy)
		var reward_rows: Array[Dictionary] = main.inspect_mineral_reward_rows(false)
		if not reward_rows.is_empty() and exposure_sample.is_empty():
			if not _expose_notice(reward_rows[0]):
				return false
		reward_rows = main.mineral_reward_rows()
		if not _check_notice(reward_rows, notices, tick):
			return false
		var snap: Dictionary = main.south_cycle_snapshot()
		if not snap.is_empty():
			var key: int = snap.key
			var gear: Dictionary = main.s8_material_source.equipment[reviewed_tier][key]
			if not _check(snap.valid and snap.tier == reviewed_tier and snap.feet == starting_feet
				and (not snap.paths.is_empty() if key < 4 else snap.paths.is_empty())
				and snap.paths.all(func(path): return path == gear.path), "Literal tier atlas at every authored key"):
				return false
			exact_keys[key] = snap.paths
		if case_capture and _full_cycle() and not await _small_capture(row.case + "_%02d" % tick):
			return false
		if pending and main.pending_tool_action.is_empty():
			consume+=1
			actual_contact=_probe_small(small)
			var geometry: Dictionary = main.tile_resource_pose(small)
			var target_after: bool = main.semantic_mining_layers(main.motion_snapshot()).is_empty() and geometry.sort_position.y > main.hero.y
			actual_contact["visible_contact"] = main.south_visible_contact(small, target_after)
			if not _check(should_hit or not actual_contact.visible_contact.contact,
				"South visible head and the native hit agree: " + str(actual_contact.visible_contact)):
				return false
			if OS.get_environment("LUNAVALE_MINING_SHARED_TRANSLATIONS") == "1" or (shared_view == "down_left" and main.planted_sw):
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
	var hp_after := maxi(0, hp_before - (1+reviewed_tier if should_hit else 0))
	var depleted := hp_after == 0
	if not _check(consume==1 and is_equal_approx(debit,4.0 if should_hit else 0.0)
		and game.get_resource_hp(ore_id,2)==hp_after and exact_keys.size() == 5
		and game.count("copper")-copper_before == int(depleted)
		and int(game.skills.get("mining", 0))-xp_before == (8 if depleted else 0),
		"One hit, correct strength, exact energy, five keys and one reward on depletion"):
		return false
	if not _check(_footprint_count(ore_id)==(0 if depleted else footprint_size().x*footprint_size().y) and _neighbors()==neighbors_before and main.world.data==canonical.data,"Original tile and neighbors remain intact"):return false
	if not _check(not actual_contact.is_empty() and actual_contact.optical.get("valid",false),"Real K2 and authored silhouette measured"):
		return false
	var events: Array=main.south_tier_events()
	if not _check(events.size()==int(should_hit),"Exactly one native feedback event on hit"):
		return false
	row.status="executed"
	small_rows.append({"case":row.case,"rate":rate,"condition":probe_condition,"resource":small.id,"tile":ore_origin,
		"approach":approach,"samples":samples,"chosen":chosen,"K2":actual_contact,"hits":int(should_hit),"debit":debit,
		"HP_after":game.get_resource_hp(ore_id,2),"outline":chosen.selection.requested,"feedback":events,"tier":reviewed_tier,"material":SOUTH_MATERIALS[reviewed_tier],"keys":exact_keys,"copper_delta":game.count("copper")-copper_before,"xp_delta":int(game.skills.get("mining",0))-xp_before})
	if should_hit:
		var event: Dictionary = events[0]
		if not _check(event.witness.get("witness",false) and event.marks_after == event.marks_before + 1
			and event.witness.captured_tier == reviewed_tier and event.witness.display_tier == reviewed_tier
			and event.witness.source == main.s8_material_source.head(reviewed_tier).source
			and event.strength == 1 + reviewed_tier,
			"South real hit emits one mark at the new contact"):
			return false
	if depleted and probe_condition == "first_collision":
		var sequence := _prove_notice_sequence(small)
		if sequence.is_empty():
			return false
		small_rows.back()["exposure"] = exposure_sample
		small_rows.back()["input"] = input_sample
		small_rows.back()["sequence"] = sequence
		return true
	var next_tick := ceili(.475 * rate) + 2
	while next_tick <= ceili(1.5 * rate):
		driver.step()
		if not _check_notice(main.mineral_reward_rows(), notices, next_tick):
			return false
		next_tick += 1
	var old_overlaps := notices.filter(func(item: Dictionary) -> bool: return item.legacy_overlap).size()
	if not _check((notices.is_empty() if not depleted else notices.size() >= 69 and old_overlaps > 0 and not exposure_sample.is_empty())
		and main.mineral_reward_rows().is_empty(),
		"Only depletion emits the protected label, historic overlap reproduced, particle expires"):
		return false
	small_rows.back()["exposure"] = exposure_sample
	small_rows.back()["input"] = input_sample
	small_rows.back()["notices"] = notices
	small_rows.back()["legacy_overlap_samples"] = old_overlaps
	return true

func _check_notice(rows: Array[Dictionary], notices: Array[Dictionary], tick: int) -> bool:
	if rows.is_empty():
		return true
	if not _check(rows.size() == 1, "Exactly one deplete label in this fixture"):
		return false
	var row: Dictionary = rows[0]
	var placed: Rect2 = row.placed
	if not _check(row.id == ore_id and row.text == "+1 " + game.item_name("copper")
		and placed.has_area() and Rect2(row.safe).encloses(placed)
		and row.blockers.all(func(block: Rect2) -> bool: return not placed.intersects(block))
		and not row.actor.is_empty(), "Full reward label stays inside safe bounds and clears body, tool, FX and controls"):
		return false
	row["tick"] = tick
	row["legacy_overlap"] = row.actor.any(func(actor: Rect2) -> bool: return Rect2(row.legacy).intersects(actor))
	if not notices.is_empty():
		var previous: Dictionary = notices.back()
		if not _check(float(row.life) < float(previous.life) and row.tick == previous.tick + 1,
			"One contiguous notice with no hidden frames"):
			return false
	var expected_mode := "hud" if exposure == "edge" and viewport_choice == "compact" else "world"
	if not _check(row.mode == expected_mode, "Presentation mode chosen before first draw: " + str([row.mode, expected_mode, row.placed, row.preferred])):
		return false
	if not notices.is_empty():
		var previous: Dictionary = notices.back()
		var current_position: Vector2 = placed.position if row.mode == "hud" else Rect2(row.local).position
		var previous_position: Vector2 = Rect2(previous.placed).position if row.mode == "hud" else Rect2(previous.local).position
		if not _check(current_position.distance_to(previous_position) <= 1.01,
			"No visible notice jump: " + str([previous.tick, tick, previous_position, current_position])):
			return false
	if exposure == "touch":
		var use_rect := _use_rect()
		if not _check(use_rect.has_area() and row.blockers.has(use_rect.grow(NoticeLayout.MARGIN)) and not placed.intersects(use_rect),
			"Actual Usar rect is a registered blocker in every live frame"):
			return false
	row["preferred_hazard"] = _preferred_hazard(row)
	notices.append(row)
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
		"cases":small_rows,"images":small_images,"scope":"Stable mineral notice and HUD fallback at safe edge and actual touch controls.", "exposure":exposure,"viewport":logical_size,
		"normal_publication":false,"sources_before":source_before,"sources_after":_hashes(),"lane":int(OS.get_environment("LUNAVALE_SOUTH_LANE")),"restored":restored,"view":shared_view,"footprint":shared_size}, "	",true,true))
	file.close()
	print("S BEVEL HEAD CELL | checks=%d failures=%d samples=%d"%[checks,failures.size(),small_rows.size()])
	quit(0 if failures.is_empty() else 1)

func _use_rect() -> Rect2:
	var touch: Control = main.touch_controls
	return touch.get_global_transform_with_canvas() * touch.control_rect("use_tool")

func _begin_notice_gesture() -> bool:
	var sequence: int = main.work_sequence
	if exposure == "edge":
		await driver.tap_key(KEY_SPACE)
		input_sample = {"keyboard": true}
	else:
		var touch: Control = main.touch_controls
		var ready: Dictionary = touch.snapshot()
		var use := _use_rect()
		if not _check(ready.enabled and ready.gameplay_active and use.has_area(), "Native Usar control is live"):
			return false
		var edges: Array[bool] = []
		var record := func(action: String, pressed: bool, _strength: float) -> void:
			if action == "use_tool":
				edges.append(pressed)
		touch.action_emitted.connect(record)
		_notice_touch(37, use.get_center(), true)
		await driver.settle(2)
		var held: Dictionary = touch.snapshot()
		_notice_touch(37, use.get_center(), false)
		await driver.settle(2)
		touch.action_emitted.disconnect(record)
		var after: Dictionary = touch.snapshot()
		if not _check(held.owners.get(37) == "use_tool" and edges == [true, false] and after.owners.is_empty()
			and not Input.is_action_pressed("use_tool"), "Actual touch presses and releases one Use action"):
			return false
		input_sample = {"button": use, "held": held.owners, "released": after.owners, "edges": edges}
	return _check(main.work_sequence == sequence + 1 and main.tool == 3 and not main.pending_tool_action.is_empty(),
		"One native gesture from the declared input")

static func _notice_touch(index: int, position: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = position
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _preferred_hazard(row: Dictionary) -> bool:
	var preferred: Rect2 = row.preferred
	if exposure == "edge":
		var safe: Rect2 = row.safe
		return preferred.position.x < safe.position.x and preferred.end.x > safe.position.x
	return preferred.intersects(_use_rect())

func _expose_notice(row: Dictionary) -> bool:
	var wanted: Rect2 = row.preferred
	var safe: Rect2 = row.safe
	var hero_before: Vector2 = main.hero
	var work_before: Dictionary = main.active_work_intent.duplicate(true)
	var desired := Vector2(safe.position.x - 10.0, wanted.position.y)
	if exposure == "touch":
		var use := _use_rect()
		desired = Vector2(use.position.x + 12.0 - wanted.size.x, use.position.y + 4.0)
	var shift := desired - wanted.position
	var basis: Transform2D = main.get_global_transform_with_canvas().affine_inverse()
	main.camera.offset -= basis.basis_xform(shift)
	main.camera.force_update_scroll()
	var recomposed: Array[Dictionary] = main.inspect_mineral_reward_rows(false)
	if not _check(recomposed.size() == 1 and _preferred_hazard(recomposed[0]) and main.hero == hero_before
		and main.active_work_intent == work_before, "Camera-only test exposure moves the preferred label across the declared hazard: "
		+ str([wanted, shift, recomposed[0].preferred if not recomposed.is_empty() else Rect2(), _use_rect()])):
		return false
	var placed: Rect2 = recomposed[0].placed
	var actor: Array = recomposed[0].actor
	if not _check(placed.has_area() and Rect2(recomposed[0].safe).encloses(placed)
		and actor.any(func(bounds: Rect2) -> bool: return Rect2(recomposed[0].safe).intersects(bounds)),
		"Placed notice and part of the actor remain visible under the real transform"):
		return false
	exposure_sample = {"offset": main.camera.offset, "preferred": recomposed[0].preferred, "safe": recomposed[0].safe,
		"placed": placed, "button": _use_rect() if exposure == "touch" else Rect2(), "feet": hero_before}
	return true

func _prove_notice_sequence(first: Dictionary) -> Dictionary:
	var active: Array[Dictionary] = main.mineral_reward_rows()
	if not _check(active.size() == 1 and active[0].id == first.id, "First actual gesture still has one notice"):
		return {}
	var initial: Dictionary = active[0]
	var second: Dictionary = {}
	var farthest := 0.0
	for candidate: Dictionary in main.world.resources:
		if candidate.kind != "copper" or candidate.id == first.id or game.removed.has(candidate.id):
			continue
		var distance := Vector2(candidate.pos).distance_to(main.hero)
		if distance > farthest:
			second = candidate
			farthest = distance
	if not _check(not second.is_empty(), "Another real generated copper deposit exists"):
		return {}
	# Isolate notification concurrency. This second transaction calls the native
	# resource callback with a real deposit, without simulating a second walk.
	var inventory_before: int = game.count("copper")
	var xp_before := int(game.skills.get("mining", 0))
	var energy_before: float = game.energy
	var hp: int = game.get_resource_hp(second.id, int(second.hp))
	if not _check(main.resolve_resource_hit(second, hp, 4.0) and game.get_resource_hp(second.id, int(second.hp)) == 0
		and game.count("copper") == inventory_before + 1 and int(game.skills.get("mining",0)) == xp_before + 8
		and is_equal_approx(game.energy, energy_before - 4.0), "Second native depletion grants one copper and one charge"):
		return {}
	var timeline: Array[Dictionary] = []
	var previous: Dictionary = {}
	for tick: int in range(75):
		var rows: Array[Dictionary] = main.mineral_reward_rows()
		var frame: Array[Dictionary] = []
		var seen: Dictionary = {}
		for entry: Dictionary in rows:
			var area: Rect2 = entry.placed
			var position: Vector2 = area.position if entry.mode == "hud" else Rect2(entry.local).position
			if not _check(entry.id in [first.id, second.id] and not seen.has(entry.serial)
				and entry.text == "+1 " + game.item_name("copper") and area.has_area() and Rect2(entry.safe).encloses(area)
				and entry.blockers.all(func(block: Rect2) -> bool: return not area.intersects(block)),
				"Both actual notices keep unique identity, fit the viewport, and avoid each other"):
				return {}
			if previous.has(entry.serial):
				var before: Dictionary = previous[entry.serial]
				if not _check(entry.mode == before.mode and position.distance_to(before.position) <= 1.01,
					"Active notice holds its mode and position through new and expired siblings"):
					return {}
			seen[entry.serial] = {"mode":entry.mode,"position":position}
			frame.append({"id":entry.id,"serial":entry.serial,"mode":entry.mode,"placed":area,"life":entry.life,
				"leader":entry.group_leader,"count":entry.group_count})
		if frame.size() == 2 and exposure == "edge" and viewport_choice == "compact":
			if not _check(frame[0].placed == frame[1].placed and frame[0].leader and frame[0].count == 2 and not frame[1].leader,
				"Two equal texts are rendered once with a count in the same safe HUD card"):
				return {}
		elif frame.size() == 2:
			if not _check(not Rect2(frame[0].placed).intersects(frame[1].placed) and frame.all(func(entry: Dictionary) -> bool: return entry.leader),
				"Different world/HUD lanes remain independently visible"):
				return {}
		elif frame.size() == 1:
			if not _check(frame[0].leader and frame[0].count == 1, "The remaining notice keeps its slot and reverts to one occurrence"):
				return {}
		if tick == 0:
			if not _check(frame.size() == 2 and frame[0].id == first.id and frame[1].id == second.id
				and frame[0].serial < frame[1].serial and frame[0].mode == initial.mode and frame[0].placed == initial.placed
				and frame[1].mode == "hud", "Second reward visible immediately and preserves the first placement"):
				return {}
		timeline.append({"tick":tick,"notices":frame})
		previous = seen
		driver.step()
	var first_frames := timeline.filter(func(f: Dictionary) -> bool: return f.notices.size() == 2).size()
	var tail_frames := timeline.filter(func(f: Dictionary) -> bool: return f.notices.size() == 1).size()
	if not _check(first_frames > 40 and tail_frames > 0 and timeline[-1].notices.is_empty(),
		"Both notices overlap in time, then expire independently in original order"):
		return {}
	return {"source":"First normal Space/Usar, second isolated native depletion callback on generated copper",
		"first":first.id,"second":second.id,"overlap_frames":first_frames,"tail_frames":tail_frames,"timeline":timeline}
