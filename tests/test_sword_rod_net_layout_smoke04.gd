extends SceneTree
## Both complete profiles selected by the real Main, with native inputs and Save5 isolation.

const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const Routes = preload("res://tests/test_rod_directional_family01.gd")
const MAIN := "res://scripts/main.gd"
const MAIN_SHA := "514a4e2232c2d0bc92e024335f5ca946041a9351a65412033be43b7255e1befa"
const ROD_POINTER := "res://assets/art/rod_actions_v1/publication.json"
const ROD_SHA := "c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7"
const NET_POINTER := "res://assets/art/net_actions_v1/publication.json"
const NET_PROFILE := "res://assets/art/net_actions_v1/family_raised_candidate01.json"
const NET_PROFILE_SHA := "6a6f504086bfcefb651e91a1fb0bc73ad035060247638edc07e9776f8e97f3da"

const Sword = preload("res://scripts/sword_action_family02.gd")
const Feedback = preload("res://scripts/combat_feedback_layout.gd")
const FEEDBACK_PATH := "res://scripts/combat_feedback_layout.gd"
const FEEDBACK_SHA := "9f2872fdbf3532952c190850d2419567de69b031e40bb33e6e0dd67aabc55e71"
const SWORD_PROFILE := "res://assets/art/rigid_actions_v1/sword/profile_candidate01.json"
const SWORD_PROFILE_SHA := "d3ab419528c5f285514f7b5196f73b4fe597760b5478c0a2eb5fd432a4b75588"
const SWORD_ROUTES := "res://docs/evidence/e1_sword_family32_Main_20261111/approach_routes01.json"
const SWORD_ROUTES_SHA := "7d240237194711fdba557ae385eec46121a634b3ccb745d9031b16d4ba366869"
const CANDIDATE := "res://docs/evidence/e1_sword_rod_net_bridge_20261112/main_rod_net_sword_layout_candidate03.gd.txt"
const CANDIDATE_SHA := "a40672cf1a2b7fa3bab95fda50d009609a7bccbb57c3a2b73f8a21a564fef4a9"
const NET_POINTER_SHA := "99e762ea55b174e67b3fbd7cae52b6ab8f9c0aebadfec42e91e95a060aedbf18"

var sword_raw: Dictionary = {}
var main: Node
var game: Node
var driver: RefCounted
var progress := ""
var original: Dictionary = {}
var output := ""
var checks := 0
var failures: Array[String] = []
var cases: Array[Dictionary] = []
var captures: Array[Dictionary] = []
var capture := false
var focus_lost := false
var initial_sources: Dictionary = {}

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)
	return ok

func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture" and not capture:
			capture = true
		elif arg.begins_with("--evidence-root=") and output.is_empty():
			output = arg.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if (capture and DisplayServer.get_name() == "headless") or DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	if await setup() and await fish_at_lake():
		await net_at_forest()
		if failures.is_empty():
			await net_capture()
		if failures.is_empty():
			await sword_cases()
	check(cases.size() == 7, "All rod, net and sword cases completed on the same Main")
	await finish()

func source_hashes() -> Dictionary:
	return {"Main": FileAccess.get_sha256(MAIN), "rod": FileAccess.get_sha256(ROD_POINTER),
		"net": FileAccess.get_sha256(NET_POINTER), "net_profile": FileAccess.get_sha256(NET_PROFILE),
		"sword_pointer": FileAccess.file_exists(Sword.PUBLICATION), "sword_profile":FileAccess.get_sha256(SWORD_PROFILE),
		"sword_routes":FileAccess.get_sha256(SWORD_ROUTES), "candidate":FileAccess.get_sha256(CANDIDATE),
		"combat_feedback":FileAccess.get_sha256(FEEDBACK_PATH)}

func setup() -> bool:
	initial_sources = source_hashes()
	var net_pointer: Variant = JSON.parse_string(FileAccess.get_file_as_string(NET_POINTER))
	if not check(initial_sources.Main == MAIN_SHA and initial_sources.rod == ROD_SHA
		and initial_sources.net == NET_POINTER_SHA and initial_sources.net_profile == NET_PROFILE_SHA and net_pointer is Dictionary
		and initial_sources.sword_pointer == false and initial_sources.sword_profile == SWORD_PROFILE_SHA
		and initial_sources.sword_routes == SWORD_ROUTES_SHA and initial_sources.candidate == CANDIDATE_SHA
		and initial_sources.combat_feedback == FEEDBACK_SHA
		and net_pointer.get("path") == NET_PROFILE and net_pointer.get("sha256") == NET_PROFILE_SHA,
		"Exact combined Main, rod pointer and signed net profile"):
		return false
	game = root.get_node_or_null("Game")
	if not check(game != null and str(game.save_override).is_empty(), "Exclusive test progress ownership"):
		return false
	original = game.pack().duplicate(true)
	var candidate := "user://normal_rod_net_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(candidate) and DirAccess.make_dir_recursive_absolute(candidate) == OK,
		"Own empty save directory"):
		return false
	progress = candidate
	game.save_override = progress + "/story.json"
	var script := GDScript.new()
	script.source_code = FileAccess.get_file_as_string(CANDIDATE)
	if not check(script.reload() == OK and script.can_instantiate(), "Exact combined Main compiles privately"):
		return false
	main = script.new()
	root.add_child(main)
	main.set_process(false)
	if not check(main._rod_selected and main._rod_presentation != null and main._net_selected and main._net_motion != null
		and not main._sword_selected and main._sword_family == null and main._sword_feedback_layout == null,
		"Native rod/net selected and the absent sword pointer leaves its layout inactive"):
		return false
	sword_raw = JSON.parse_string(FileAccess.get_file_as_string(SWORD_PROFILE))
	var family: RefCounted = Sword.new()
	if not check(family.configure(sword_raw, Callable(main.art, "motion_texture")), "Signed sword family configured through production reader"):
		return false
	main._sword_family = family
	main._sword_selected = true
	main._sword_feedback_layout = Feedback.new()
	driver = Driver.new(main, 1.0 / 60.0)
	root.size = Vector2i(960, 540)
	root.content_scale_size = Vector2i(960, 540)
	root.title = "Lunavale | espada, vara e rede"
	if main.music != null:
		main.music.set_volume(0)
	if capture and not await focus_capture():
		return false
	return check(await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"),
		"Normal title and prologue inputs")

func fish_at_lake() -> bool:
	var route: Array = Routes.ROUTES[0]
	main.set_region(route[1], route[2], false)
	if not check(await driver.walk_to(route[3], 3.0), "Approach the verified east shore by movement input"):
		return false
	driver.steer(route[4])
	driver.step()
	driver.release_all()
	driver.step()
	await driver.tap_key(KEY_6)
	game.minutes = 480
	game.energy = 100
	game.action_rest = 30
	game.rng.seed = 81427
	game.equipment = 0
	main.update_camera(0, true)
	var origin: Vector2 = main.hero
	var target: Vector2 = main.fishing_target()
	if not check(main.tool == 5 and target.is_finite() and main.actor_direction(origin.direction_to(target)) == "right",
		"Real slot input and native water target"):
		return false
	await driver.tap_key(KEY_SPACE)
	if not check(main.fishing != null and main.bobber == target and game.energy == 97 and main._net_context.is_empty(),
		"One paid cast with no net action"):
		return false
	await driver.tap_key(KEY_7)
	if not check(main.fishing != null and main.tool == 5, "Live fishing owns input until retrieval"):
		return false
	for index: int in range(20 * 60):
		if main.fishing == null or main.fishing.state == "bite":
			break
		driver.step()
		if index % 120 == 119:
			await process_frame
	if not check(main.fishing != null and main.fishing.snapshot().can_reel, "Native bite accepts a fresh press"):
		return false
	var cast: Dictionary = main._hero_rod_visual(origin)
	if not check(cast.get("valid", false) and cast.pose.pose_id == "K7" and cast.has("tip")
		and not main.net_action_pose(origin).get("valid", false), "Only the installed rod pose and line are active"):
		return false
	await photo("lake_bite")
	var id: String = main.fishing_session_id
	var specimen: String = main.fishing_species.id
	var inventory: int = game.count("fish")
	var discoveries: int = game.collection.get(specimen, 0)
	var receipts: int = game.reward_receipts.size()
	await driver.tap_key(KEY_SPACE)
	var exit: Dictionary = main._hero_rod_visual(origin)
	if not check(main.fishing == null and main.attack_timer == 0.35 and exit.get("valid", false)
		and exit.pose.commands == cast.pose.commands, "Catch enters the authored withdrawal and native cooldown"):
		return false
	if not check(game.count("fish") == inventory + 2 and game.collection.get(specimen, 0) == discoveries + 1
		and game.reward_receipts.size() == receipts + 1 and game.reward_receipts.has("fishing:" + id),
		"One fish award, one discovery and one receipt"):
		return false
	await photo("lake_withdrawal")
	var caught: Dictionary = reward_state()
	await driver.tap_key(KEY_7)
	if not check(main.tool == 6 and main._hero_rod_visual(origin).is_empty() and main.attack_timer == 0.35,
		"Switching to net clears rod art without shortening its cooldown"):
		return false
	await driver.tap_key(KEY_SPACE)
	if not check(main.net_timer == 0.0 and not main.net_pending and reward_state() == caught,
		"Net cannot bypass rod cooldown or duplicate the award"):
		return false
	await driver.advance(0.40)
	cases.append({"region": "lake", "view": "right", "fish_receipt": id, "slot_changed_during_withdrawal": true})
	return check(main.attack_timer == 0.0 and main.fishing == null, "Rod cooldown ends normally")

func net_at_forest() -> void:
	# Same untouched forest arrival as the verified south net route.
	main.set_region("forest", Vector2(800, 544), false)
	driver.steer(Vector2.DOWN)
	driver.step()
	driver.release_all()
	game.energy = 100
	game.action_rest = 30
	game.equipment = 3
	main.update_camera(0, true)
	var origin: Vector2 = main.hero
	var ledger: Dictionary = reward_state()
	if not check(main.world.region == "forest" and main.tool == 6 and main.actor_direction(main.facing) == "down"
		and main._hero_rod_visual(origin).is_empty() and not main.world.bugs.is_empty(),
		"Forest arrival preserves the net slot with no lake pose and natural insects"):
		return
	await driver.tap_key(KEY_SPACE)
	if not check(main.net_pending and main.net_timer == 0.32 and main.attack_timer == 0.36
		and main._net_context.get("region") == "forest" and main._net_context.get("view") == "down"
		and main._net_context.get("origin") == origin and main._net_context.get("level") == 3
		and main.net_action_pose(origin).get("valid", false), "Native net gesture selects the signed south pose"):
		return
	for index: int in range(4):
		driver.step()
	await driver.tap_key(KEY_ESCAPE)
	var paused_time: float = main.net_timer
	var paused_clock: float = main.elapsed
	var paused_context: Dictionary = main._net_context.duplicate(true)
	await driver.tap_key(KEY_6)
	for index: int in range(12):
		driver.step()
	if not check(main.ui.screen_id == "pause" and main.tool == 6 and main.net_pending
		and main.net_timer == paused_time and main.elapsed == paused_clock and main._net_context == paused_context
		and reward_state() == ledger, "Pause freezes the net and refuses slot change"):
		return
	await photo("forest_paused_net")
	await driver.tap_key(KEY_ESCAPE)
	if not check(not main.ui.modal and main.net_pending, "Resume keeps the original net action"):
		return
	for index: int in range(20):
		if not main.net_pending:
			break
		driver.step()
	if not check(not main.net_pending and main._net_context.get("consumed", false)
		and main.net_timer > 0.0 and main.attack_timer > 0.0 and main.net_action_pose(origin).get("valid", false)
		and reward_state() == ledger, "One empty contact consumes the net event without a reward"):
		return
	var recovery: Dictionary = main._net_context.duplicate(true)
	await driver.tap_key(KEY_6)
	await driver.tap_key(KEY_SPACE)
	if not check(main.tool == 5 and main.fishing == null and main.tool_action_timer == 0.0
		and main._net_context == recovery and main.net_action_pose(origin).get("valid", false)
		and main._hero_rod_visual(origin).is_empty(), "Rod selection during net recovery preserves its pose and lock"):
		return
	await photo("forest_net_recovery")
	await driver.advance(0.40)
	if not check(main.net_timer == 0.0 and main.attack_timer == 0.0 and main._net_context.is_empty(),
		"Net recovery clears before the next rod action"):
		return
	await driver.tap_key(KEY_SPACE)
	var dry: Dictionary = main._hero_rod_visual(origin)
	if not check(main.fishing == null and dry.get("valid", false) and dry.pose.pose_id == "K0"
		and not dry.has("tip") and not main.net_action_pose(origin).get("valid", false),
		"Dry rod action can start after net recovery, with no line or net pose"):
		return
	await photo("forest_dry_rod")
	await driver.advance(0.50)
	check(main._hero_rod_visual(origin).is_empty() and main._net_context.is_empty()
		and reward_state() == ledger, "Both actions return to idle and preserve the lake reward")
	cases.append({"region": "forest", "view": "down", "net_contact_consumed": true,
		"slot_blocked_during_pause": true, "slot_changed_during_recovery": true})

func net_capture() -> void:
	if not check(failures.is_empty() and main.world.region == "forest", "Forest route completed before capture fixture"):
		return
	await driver.tap_key(KEY_7)
	var id := "sword-bridge:net-capture"
	var before := reward_state()
	var center: Vector2 = main.hero + main._net_motion.opening_center("down")
	var clock: float = main.elapsed + 10.0 * driver.dt
	var bug := {"id":id, "kind":"butterfly", "phase":0.0,
		"pos":center - Vector2(sin(clock * 0.8) * 20.0, cos(clock) * 9.0)}
	var species: Dictionary = main.bug_species(bug)
	var category: String = species.category
	var inventory: int = game.count(category)
	var species_count: int = game.collection.get(species.id, 0)
	var nature: int = game.skills.get("nature", 0)
	main.world.bugs.append(bug)
	await driver.tap_key(KEY_SPACE)
	if not check(main.net_pending and reward_state() == before, "A native net windup remains free"):
		return
	for index: int in range(12):
		if not main.net_pending:
			break
		driver.step()
	check(not main.net_pending and main._net_context.get("consumed", false) and game.removed.has(id)
		and game.count(category) == inventory + 1 and int(game.collection.get(species.id, 0)) == species_count + 1
		and game.energy == float(before.energy) - 3.0 and int(game.skills.get("nature", 0)) == nature + 18
		and game.reward_receipts == before.receipts, "The corrected net commits one native capture")
	check(main.ui.toast_label.text == str(species.name) + " registrado no caderno de campo."
		and main.particles.all(func(item: Dictionary) -> bool: return str(item.text) != str(species.name)),
		"The field guide message is visible without a world duplicate")
	check(not main.sword_active and main._sword_action.is_empty() and main._hero_rod_visual(main.hero).is_empty(),
		"Capture cannot enable either other held action")
	await photo("forest_capture")
	await driver.advance(0.40)
	cases.append({"region":"forest", "capture":id, "field_guide":true, "world_duplicate":false})


func sword_cases() -> void:
	var routes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SWORD_ROUTES))
	var selected := 0
	for row: Dictionary in routes.cases:
		if (row.view == "right" and row.tier == 0) or (row.view == "up" and row.tier == 3):
			await sword_gesture(routes.frozen_start, row)
			selected += 1
			if not failures.is_empty():
				return
	check(selected == 4, "Two directions, two materials and two distinct contact outcomes")


func sword_gesture(start: Dictionary, fixture: Dictionary) -> void:
	var view: String = fixture.view
	var tier: int = int(fixture.tier)
	var expected_hit: bool = fixture.expects_hit
	var expected_kind: String = fixture.species
	var axis := Vector2(fixture.axis[0], fixture.axis[1])
	var arrival := Vector2(start.arrival[0], start.arrival[1])
	var target := arrival + axis * float(start.initial_spacing)
	main.set_region("farm", arrival, false)
	for field: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:
		main.world.get(field).clear()
	main.world.water_polygon = PackedVector2Array()
	main.world.refresh_resource_navigation()
	main.enemies.clear()
	main.enemies.append({"id":"sword-bridge:" + view, "kind":expected_kind, "pos":target, "hp":1000.0,
		"max_hp":1000.0, "cooldown":10.0, "windup":0.0, "hurt":0.0, "path":PackedVector2Array(),
		"moving":false, "anim_time":0.0})
	game.equipment = tier
	game.skills.combat = 0
	game.food_buff = 0
	game.hunger = 100
	game.energy = 100.0
	game.action_rest = 30
	driver.steer(axis)
	for index: int in range(150):
		if (target - Vector2(main.hero)).dot(axis) <= float(fixture.approach_stop):
			break
		driver.step()
	driver.release_all()
	driver.step()
	var origin: Vector2 = main.hero
	var profile: Dictionary = main._sword_family.capture(view, tier)
	var contact: Dictionary = main._sword_family.evaluate(profile, origin, expected_kind, target)
	if not check(main.actor_direction(main.facing) == view and main.world.has_line_of_sight(origin, target)
		and contact.valid and contact.hit == expected_hit and main.enemies[0].pos == target,
		"Actual approach reaches the signed hit/miss fixture " + view):
		return
	await driver.tap_key(KEY_5)
	var damage: float = game.damage()
	await driver.tap_key(KEY_SPACE)
	if not check(main.tool == 4 and main.sword_active and main.sword_pending and main.attack_timer == 0.34
		and main._sword_action.profile == profile and game.energy == 95.0 and main._sword_context_valid(),
		"The real sword input starts one paid selected gesture " + view):
		return
	game.equipment = (tier + 1) % 4
	var frames: Array[int] = []
	var events := 0
	for tick: int in range(24):
		if not main.sword_active:
			break
		var age: float = 0.34 - main.attack_timer
		var pose: Dictionary = main._sword_family.prepare(view, age, origin, 47.0, tier)
		var motion: Dictionary = main.motion_snapshot()
		if not check(pose.valid and motion.equipment_kind == "sword" and motion.equipment_tier == tier
			and motion.direction == view and main.hero == origin and main.action_damage == damage,
			"Each real clock update retains its selected pose and damage " + view):
			return
		var key: int = pose.frame
		if not frames.has(key):
			frames.append(key)
			var row: Dictionary = sword_raw.clips[view].rows[key]
			var actual: Dictionary = {}
			for command: Dictionary in pose.commands:
				if command.kind == "equipment":
					actual[command.path] = true
			var expected: Array = [row.gear.paths[tier]] if row.visible else []
			check(actual.keys() == expected, "Rendered commands keep the signed tier sprite " + view)
		var pending: bool = main.sword_pending
		if pending and main.attack_timer - driver.dt <= 0.22 and expected_hit:
			await photo("sword_" + view + "_before")
		driver.step()
		if pending and not main.sword_pending:
			events += 1
			check(main._sword_action.consumed and main._sword_action.marks.size() == int(expected_hit),
				"Native contact consumes exactly one token " + view)
			if expected_hit:
				var mark: Dictionary = main._sword_action.marks[0]
				check(Vector2(mark.point).distance_to(contact.impact_point) < 0.001
					and main.enemies[0].pos == main.world.move_actor(target, axis * 12.0), "Native hit marks the signed pre-recoil contact " + view)
				check(main.particles.any(func(item: Dictionary) -> bool:
					return (item.text == str(int(damage)) and item.get("sword_feedback_enemy") == main.enemies[0].id
						and item.get("sword_feedback_start") == main.enemies[0].pos-Vector2(0,42))),
					"Native sword number keeps the post-recoil source and actual enemy identity")
				await photo("sword_" + view + "_contact")
			var hp: float = main.enemies[0].hp
			main.resolve_sword_hit()
			check(main.enemies[0].hp == hp, "Consumed event cannot damage twice " + view)
		check(main.enemies[0].hp == 1000.0 - (damage if expected_hit and events == 1 else 0.0)
			and game.energy == 95.0 and not main.net_pending and main._hero_rod_visual(origin).is_empty(),
			"Only the expected native sword result changes HP or energy " + view)
	check(events == 1 and frames == [0,1,2,3,4,5,6,7,8] and main._sword_action.is_empty()
		and main.attack_timer == 0.0 and main.motion_snapshot().state == "idle", "Nine poses, one event and neutral recovery " + view)
	cases.append({"region":"farm", "view":view, "tier":tier, "hit":expected_hit, "frames":frames,
		"events":events, "damage":damage if expected_hit else 0.0})



func reward_state() -> Dictionary:
	return {"inventory": game.inventory.duplicate(true), "collection": game.collection.duplicate(true),
		"skills": game.skills.duplicate(true), "removed": game.removed.duplicate(true),
		"receipts": game.reward_receipts.duplicate(true), "energy": game.energy}

func focus_capture() -> bool:
	var stable := 0
	for index: int in range(120):
		if index % 30 == 0:
			DisplayServer.window_move_to_foreground()
			root.grab_focus()
		await process_frame
		stable = stable + 1 if DisplayServer.window_is_focused() else 0
		if stable >= 8:
			break
	if not check(stable >= 8 and not main.started, "Stable focus before the first input"):
		return false
	root.focus_exited.connect(func(): focus_lost = true)
	return true

func photo(stage: String) -> void:
	if not capture:
		return
	main.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	if not check(not focus_lost and DisplayServer.window_is_focused() and not main._app_interrupted,
		stage + " focused normal readback"):
		return
	var path := output + "/" + stage + ".png"
	var image := root.get_texture().get_image()
	if check(image.get_size() == Vector2i(960, 540) and image.save_png(path) == OK, stage + " native image"):
		var entry := {"stage":stage,"path":path,"sha256":FileAccess.get_sha256(path)}
		if stage.begins_with("sword_"):
			var layout: Dictionary = main._sword_feedback_layout.snapshot()
			check(main.combat_feedback_visible() and layout.bars.size() == 1 and layout.safe.has_area(),
				stage+" actual normal-layout draw")
			var avoid: Array[Rect2] = []
			for index: int in range(int(layout.base_blocker_count)):
				avoid.append(layout.blockers[index])
			for bar: Dictionary in layout.bars.values():
				check(bar.placed.has_area() and Feedback.fits(bar.placed,layout.safe,avoid),
					stage+" one foreground bar stays in the safe area and clear of live silhouettes")
				avoid.append((bar.placed as Rect2).grow(Feedback.MARGIN))
			check(layout.numbers.size() == int(stage.ends_with("_contact")),stage+" only a hit creates its tagged number")
			for item: Dictionary in layout.numbers:
				check(item.placed.has_area() and Feedback.fits(item.placed,layout.safe,avoid),
					stage+" damage number stays clear of bodies, HUD and bar")
			entry["layout"] = layout
		else:
			check(not main.combat_feedback_visible(),stage+" rod and net use their ordinary presentation path")
		captures.append(entry)

func finish() -> void:
	if capture:
		check(not focus_lost and captures.size() == 10, "Ten focused native captures")
	if driver != null:
		for label: String in driver.failures:
			check(false, label)
		driver.release_all()
		driver.main = null
		driver.tree = null
		driver = null
	if is_instance_valid(main):
		var result: Dictionary = await Shutdown.shutdown(self, main)
		check(result.released, "Normal scene released")
		main = null
	var progress_restored := false
	if not progress.is_empty():
		progress_restored = check(game.unpack(original), "Original in-memory progress restored")
		game.save_override = ""
		for name: String in DirAccess.get_files_at(progress):
			check(DirAccess.remove_absolute(progress + "/" + name) == OK, "Delete own test save")
		progress_restored = check(DirAccess.remove_absolute(progress) == OK, "Delete own private save directory") and progress_restored
	check(source_hashes() == initial_sources, "Main and both source selections remain exact")
	var report := {"schema": "lv_sword_rod_net_layout_smoke03", "passed": failures.is_empty(), "checks": checks,
		"failures": failures, "cases": cases, "images": captures, "capture_focus_lost": focus_lost,
		"Main_sha256": initial_sources.get("Main"), "rod_pointer_sha256": initial_sources.get("rod"),
		"net_pointer_sha256": initial_sources.get("net"), "net_profile_sha256": initial_sources.get("net_profile"),
		"personal_save_accessed": false, "progress_restored": progress_restored,
		"candidate_Main_sha256":CANDIDATE_SHA, "sword_profile_sha256":SWORD_PROFILE_SHA,
		"sword_pointer_written":false, "sword_selected_privately":true, "layout_changed":true,"combat_feedback_sha256":FEEDBACK_SHA}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print(JSON.stringify({"checks": checks, "failures": failures.size(), "cases": cases.size(), "images": captures.size()}))
	quit(0 if failures.is_empty() else 1)
