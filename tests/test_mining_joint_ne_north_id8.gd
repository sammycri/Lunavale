extends "res://tests/test_mining_joint_four_fixture01.gd"

const ROUTES := [
	{"view":"up_right","id":"ore:1:1:false:8","pair":10,"size":Vector2i.ONE},
	{"view":"up","id":"ore:1:1:false:1","pair":2,"size":Vector2i(2,2)},
	{"view":"up_right","id":"ore:1:1:false:7","pair":10,"size":Vector2i(2,2)},
]
var sequence: Array[Dictionary] = []
var logical_inputs := 0
var controller_id := 0
var shared_world_id := 0

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root="):
			output_root = arg.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or char(92) in output_root or DirAccess.dir_exists_absolute(output_root):
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output_root) != OK:
		quit(2)
		return
	game = root.get_node_or_null("Game")
	if not _check(game != null and str(game.save_override).is_empty(), "No conflicting progress owner"):
		await _finish_joint()
		return
	old_pack = game.pack().duplicate(true)
	old_override = str(game.save_override)
	if not _load_freeze8():
		await _finish_joint()
		return
	source_before = _hashes()
	owned_root = "user://mining_southern_joint_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not _check(DirAccess.make_dir_recursive_absolute(owned_root) == OK, "Private progress root"):
		await _finish_joint()
		return
	owns_override = true
	game.save_override = owned_root + "/story.json"
	if not await _create_main() or not await _start_private_story("joint_south"):
		await _finish_joint()
		return
	if not _check(game.equipment == 0 and game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false),
		"New story with starter and the private V2 floor"):
		await _finish_joint()
		return
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	controller_id = main.get_instance_id()
	shared_world_id = main.world.get_instance_id()
	for route: Dictionary in ROUTES:
		if not await _run_route(route):
			break
	logical_inputs = driver.event_count
	for error: String in driver.failures:
		_check(false, error)
	await _finish_joint()

func _run_route(entry: Dictionary) -> bool:
	var ore: Dictionary = _resource(entry.id)
	if not _check(not ore.is_empty() and Grid.footprint(ore).size == entry.size and _in_floor() and
		main.world.data == canonical.data and main.get_instance_id() == controller_id and main.world.get_instance_id() == shared_world_id,
		"The same Main and generated floor own every route"):
		return false
	var pair: Array = PAIRS[entry.pair].duplicate()
	if entry.size == Vector2i.ONE:
		pair[2] = Vector2i.ZERO
	var route := _pair_approach(ore, pair)
	if not _check(route.valid and main.world.has_line_of_sight(Grid.center(route.outside), Grid.center(route.cell), str(ore.id)),
		"Native generated route is available"):
		return false
	if entry.view in ["up","up_right"]:
		var far: Vector2i = route.outside - route.step
		if not _check(main.world.walkable(Grid.center(far)) and await driver.walk_to(Grid.center(far), 2.0),
			"Walk to the existing generated exterior stance"):
			return false
		driver.steer(Vector2(route.step).normalized())
		driver.step()
		driver.release_all()
		driver.step()
	elif not await _walk_pair(route):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.actor_direction(main.facing) == entry.view and main.tool == 3 and main.mining_preview().is_empty(),
		"Keyboard reaches the free stance and the selected view"):
		return false
	if not await _joint_gesture(entry, ore, false):
		return false
	var heading: Vector2 = Vector2(route.step).normalized()
	driver.steer(heading)
	var reached := false
	for step: int in range(35):
		driver.step()
		var preview: Dictionary = main.mining_preview()
		if preview.get("resource_id") == entry.id and preview.get("cell") == route.cell:
			reached = true
			break
	driver.release_all()
	driver.step()
	if not _check(reached and main.actor_direction(main.facing) == entry.view and main.mining_preview().get("resource_id") == entry.id,
		"Physical movement reaches the exact admitted tile"):
		return false
	return await _joint_gesture(entry, ore, true)

func _joint_gesture(entry: Dictionary, ore: Dictionary, admitted: bool) -> bool:
	var feet: Vector2 = main.hero
	var hp: int = game.get_resource_hp(entry.id, 2)
	var effects: int = main.contact_fx_snapshot().events.size()
	var copper: int = game.count("copper")
	var xp := int(game.skills.get("mining", 0))
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(intent) and intent.origin == feet and main.actor_direction(intent.heading) == entry.view,
		"Fresh input captures the current direction on the same controller"):
		return false
	var debit := 0.0
	var contact: Dictionary = {}
	var count := 0
	var preparation: Dictionary = {}
	for tick: int in range(30):
		var energy: float = _expected_energy_after_tick(driver.dt)
		var pending: bool = not main.pending_tool_action.is_empty()
		driver.step()
		debit += energy - float(game.energy)
		if not admitted and main.active_mining_family != null:
			var key: int = main.active_mining_family.key_for_elapsed(main.tool_timeline_elapsed())
			if key in [0,1] and not preparation.has(key):
				if entry.view == "up_right":
					var pose: Dictionary = main.ne_windup_optical(ore,key,0)
					if not _check(main._windup_active_key()==key and pose.get("valid",false) and not pose.closed and pose.visible_head>0,
						"NE free prep uses the signed new head, separated from copper"):
						return false
					preparation[key] = pose
				else:
					var pose: Dictionary = main.north_windup_optical(ore,key,0)
					if not _check(main._north_uses_free_pose() and pose.get("valid",false) and pose.nearest_gap>0,
						"Inherited North free preparation remains separated"):
						return false
					preparation[key] = pose
		if pending and main.pending_tool_action.is_empty():
			count += 1
			var geometry: Dictionary = main.tile_resource_pose(ore)
			var target_after: bool = main.semantic_mining_layers(main.motion_snapshot()).is_empty() and geometry.sort_position.y > main.hero.y
			var visible: bool
			if entry.view == "down":
				visible = main.south_visible_contact(ore, target_after).contact
			elif entry.view == "down_left":
				var measured: Dictionary = main.southwest_visible_contact(ore, target_after)
				if not _check(measured.witness or measured.reason_code == "PresentationRefused:no_closed_pixel_contact",
					"Sudoeste uses the signed presentation"):
					return false
				visible = measured.witness
			else:
				var measured: Dictionary = main.bevel_optical(ore, target_after)
				if not _check(measured.get("valid", false), "Current direction uses the signed presentation"):
					return false
				visible = measured.nearest_gap == 0.0
			contact = {"view":entry.view,"id":entry.id,"admitted":admitted,"visible":visible,
				"cell":intent.cell,"feet":feet,"reticle":main.mining_target_cell_snapshot()}
		if not _check(main.hero == feet and _in_floor() and not main.ui.modal,
			"Gesture retains planted feet and world"):
			return false
	if not _check(preparation.size() == (0 if admitted else 2), "Both free preparation keys run after switching directions"):
		return false
	contact["preparation"] = preparation
	var after_hp: int = game.get_resource_hp(entry.id, 2)
	var depleted := admitted and after_hp == 0
	var events: Array = main.contact_fx_snapshot().events
	contact.merge({"hp_before":hp,"hp_after":after_hp,"energy":debit,"depleted":depleted,
		"copper_delta":game.count("copper")-copper,"xp_delta":int(game.skills.get("mining", 0))-xp})
	if not _check(count == 1 and not contact.is_empty() and after_hp == hp - int(admitted) and
		is_equal_approx(debit, 4.0 if admitted else 0.0) and events.size() - effects == int(admitted) and
		game.count("copper")-copper == int(depleted) and int(game.skills.get("mining", 0))-xp == (8 if depleted else 0),
		"One native transaction, no cross-view duplicate effect or reward"):
		return false
	sequence.append(contact)
	if admitted:
		var event: Dictionary = events[-1]
		contact["effect"] = event
		contact["optical"] = main.bevel_optical(ore)
		if not _check(contact.visible and event.visual_status == "closed_contact" and event.witness.direction == entry.view
			and event.marks_after == event.marks_before + 1, "Fresh visual effect comes from the current direction"):
			return false
	elif not _check(not contact.visible, "Free gesture keeps the visible head off the stone"):
		return false
	await driver.advance(.1)
	return _check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and main.active_mining_family == null,
		"Action cleared before the next orientation")

func _finish_joint() -> void:
	await _destroy_main()
	var restored := false
	if owns_override:
		restored = game.unpack(old_pack)
		game.save_override = old_override
		_check(restored and str(game.save_override) == old_override, "Isolated progress restored")
	if not source_before.is_empty():
		_check(_hashes() == source_before, "Signed sources stayed literal")
	_check(sequence.size() == 6, "All three routes executed on the same scene")
	var file := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if file == null:
		quit(2)
		return
	file.store_string(JSON.stringify({"schema":"lv_mining_joint_ne_north01","passed":failures.is_empty(),
		"checks":checks,"failures":failures,"controller_instance":controller_id,"world_instance":shared_world_id,
		"cases":sequence,"inputs":logical_inputs,"sources_before":source_before,"sources_after":_hashes(),"restored":restored,"normal_publication":false}, "\t", true, true))
	file.close()
	print("NE NORTH JOINT | checks=%d actions=%d failures=%d" % [checks, sequence.size(), failures.size()])
	quit(0 if failures.is_empty() else 1)


const NE_JOINT_PINS := {
	"res://docs/evidence/e1_mining_joint_scene_20261112/north01/sources01.json": "dc3a85f0ee34f7327c4b0d567f84eac208d4e2966b29b2354c39b20c57b2a953",
	"res://tests/review_main_mining_joint_north_windup01.gd": "c6086085ff05947d7e6bfa8c4d3c9c8f86adda5bdd281611c58ac36529b51721",
	"res://tests/review_main_mining_joint_ne_contact01.gd": "5a7ebe604320cdbb41262b0ac15146fc85af7f08bf2c4183dd5877f4aeed27fa",
	"res://tests/review_main_mining_joint_ne_windup01.gd": "2b4a6e2d3af1ab7f6bbd5812d27d022969fb6673b05bbcf3b8fd59d6b51ea536",
	"res://docs/evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/tiers01/review_main_mining_ne_tiers01.gd.txt": "2688a1fd6bec3b0527c4721f3e9ee981e899022ee3c4391579711acc35276759",
	"res://docs/evidence/e1_mining_published_four_20261111/northeast_shared01/fix01/visual01/windup02/review_main_mining_ne_windup02.gd.txt": "dfac02d485e4f1478ab46c56a08f3f226a4529e7e9216d7b6b6eec8d4e1abddf"
}

func _load_freeze8() -> bool:
	shared_view = "down"
	shared_size = "2x2"
	if not super._load_freeze8():
		return false
	expected_pins8.merge(NE_JOINT_PINS,true)
	var own: String = get_script().resource_path
	expected_pins8[own] = FileAccess.get_sha256(own)
	for path: String in NE_JOINT_PINS:
		if not _check(FileAccess.get_sha256(path)==str(expected_pins8[path]), "Signed NE adapter input " + path):
			return false
	return true

func _create_main() -> bool:
	var scene8: PackedScene=load("res://scenes/main.tscn") as PackedScene
	var review8: Script=load("res://tests/review_main_mining_joint_ne_windup01.gd") as Script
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
	if not _check(main.north_windup_ready and main.ne_windup_ready and main.configure_common_copper(), "Exact shared copper profiles"):
		return false
	var layer:=CanvasLayer.new()
	main.add_child(layer)
	caption=Label.new()
	caption.position=Vector2(14,88)
	layer.add_child(caption)
	return true

