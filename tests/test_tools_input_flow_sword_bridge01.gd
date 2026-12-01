extends SceneTree
## E0 input integration, not an art review or campaign playthrough.
## All tool/interact/menu requests use RealInputDriver through the viewport.
## Fixtures reset the test world and place targets; they are recorded below.
const Driver := preload("res://tests/real_input_driver.gd")
const SceneShutdown := preload("res://tests/scene_shutdown.gd")
const NormalClock := preload("res://tests/normal_mining_test_contract.gd")
const Grid := preload("res://scripts/world_grid.gd")
const CELL := Vector2i(18,20)
const FEET := Vector2(592,631)
var game: Node
const NetFixture = preload("res://tests/net_opening_regression_fixture01.gd")
var net_fixture := NetFixture.new()
const Bridge = preload("res://tests/sword_private_regression_fixture01.gd")
var main: Node
var driver: RefCounted
var directory := ""
var checks := 0
var failures: Array[String] = []
var fixtures: Array[Dictionary] = []

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		push_error(message)

func _run() -> void:
	root.size = Vector2i(960,540)
	root.content_scale_size = Vector2i(960,540)
	game = root.get_node("Game")
	directory = "user://tools_input_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override = directory+"/state.json"
	main = Bridge.new_main()
	if main == null:
		push_error("Exact private sword bridge unavailable")
		quit(2)
		return
	root.add_child(main)
	if not Bridge.select_sword(main):
		push_error("Exact private sword profile unavailable")
		quit(2)
		return
	main.set_process(false)
	driver = Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Title starts a new journey through keyboard focus")
	_check(await driver.activate_button("Abrir a porta"),"Prologue closes through the real focused button")
	_check(main.started and not main.ui.modal,"Real input reaches playable world")
	main.music.set_volume(0)
	await _farm_inputs()
	await _pause_and_map_cancel()
	await _resource_inputs()
	await _empty_and_out_of_reach()
	await _mining_inputs()
	await _sword_inputs()
	await _fishing_inputs()
	var normal_active := net_fixture.ready(main)
	_check(normal_active,"Pinned normal net and rod are both active")
	if normal_active: await _net_inputs()
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var report := {"scope":"E0 real viewport input with explicit local fixtures; no campaign or visual-animation claim","checks":checks,"failures":failures,"fixtures":fixtures,"event_count":driver.event_count,"simulated_seconds":driver.simulated_seconds,"trace":driver.trace,"personal_save":"not used"}
	driver.release_all()
	driver.main = null
	driver.tree = null
	driver = null
	var shutdown_result: Dictionary = await SceneShutdown.shutdown(self,main)
	main = null
	if not shutdown_result.released: failures.append("Scene/audio teardown: "+str(shutdown_result.retained))
	report.teardown = shutdown_result
	var output := FileAccess.open("res://test-results/tools_input_flow_sword_bridge01.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	game.save_override = ""
	# Only this process's explicitly named isolated slot is removed.
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d E0 tool input checks, %d real input events, %d failures. Fixtures documented; no personal save or E1 art claim."%[checks,report.event_count,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _fixture(label: String, region: String = "farm", feet: Vector2 = FEET, look: Vector2 = Vector2.DOWN) -> void:
	driver.release_all()
	for attempt: int in range(4):
		if not main.ui.modal: break
		await driver.tap_key(KEY_ESCAPE)
	game.new_game()
	main.set_region(region,feet,false)
	main.facing = look
	main.elapsed = 0.0
	main.world.resources.clear()
	main.world.bugs.clear()
	main.enemies.clear()
	main.camera.position_smoothing_enabled = false
	main.camera.force_update_scroll()
	fixtures.append({"case":label,"region":region,"feet":[feet.x,feet.y],"facing":[look.x,look.y],"setup":"fresh in-memory Game; initial spawn/orientation; clear ambient resources/bugs/enemies; original world geometry retained"})
	_check(main.world.walkable(feet),label+": fixture feet are walkable")
	await driver.advance(0.0)

func _slot(index: int) -> void:
	await driver.tap_key(KEY_1+index)
	_check(main.tool==index,"Number key selects real hotbar slot%d"%(index+1))

func _use(index: int, seconds: float = 0.5) -> void:
	await _slot(index)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(seconds)

func _farm_inputs() -> void:
	await _fixture("agriculture: untouched soil, then prepare/plant/water/harvest")
	var seeds: int = game.count("seed")
	for index: int in [1,2,3]:
		await _slot(index)
		await driver.tap_key(KEY_SPACE)
		# BL-007.03 deliberately starts the gesture on incompatible/empty ground;
		# only its contact transaction is refused. Historical rejection-before-
		# animation expectations remain preserved in the earlier evidence.
		_check(not main.pending_tool_action.is_empty() and main.tool_action_timer>0,"Untouched soil still allows the selected free gesture:slot%d"%(index+1))
		await driver.advance(0.5)
		_check(not game.plot_status(CELL).tilled and not game.plot_status(CELL).planted,"Wrong tool cannot prepare untouched soil:slot%d"%(index+1))
		_check(game.count("seed")==seeds and is_equal_approx(game.energy,100),"Invalid farm target consumes no seed/energy:slot%d"%(index+1))
		_check(main.pending_tool_action.is_empty() and main.tool_action_timer<=0,"Invalid farm target leaves no queued contact")
	await _slot(0)
	await driver.tap_key(KEY_SPACE)
	_check(not game.plot_status(CELL).tilled and main.tool_action_timer>0,"Hoe starts animation without preparing before contact")
	var captured_tier: int = main.action_equipment_tier
	var captured_target: Vector2 = main.tool_action_target
	var captured_facing: Vector2 = main.tool_action_facing
	await _slot(2)
	game.equipment = 2
	fixtures.append({"case":"hoe snapshot stress","setup":"equipment tier changed after input to check immutable action tier; no player upgrade claimed"})
	driver.press_key(KEY_D)
	await driver.advance(0.12)
	driver.release_key(KEY_D)
	_check(main.action_equipment_tier==captured_tier and main.tool_action_target==captured_target and main.tool_action_facing==captured_facing,"Started hoe keeps tier, target and direction while slot/input change")
	await driver.advance(0.12)
	_check(game.plot_status(CELL).tilled and not game.plot_status(CELL).watered,"Original hoe contact survives selection of watering can")
	_check(is_equal_approx(game.energy,97),"Preparing soil spends exactly3 energy at its single contact")
	await driver.advance(0.2)
	_check(is_equal_approx(game.energy,97),"Recovery cannot charge the same hoe contact again")
	game.equipment = 0
	await _use(0)
	_check(game.plot_status(CELL).tilled and game.count("seed")==seeds,"Repeated hoe preserves prepared empty soil")
	await _use(2)
	_check(game.plot_status(CELL).watered and not game.plot_status(CELL).planted,"Prepared empty soil can be watered before planting")
	game.energy = 100
	await _use(2)
	_check(is_equal_approx(game.energy,100),"Watering twice on the same day has no cost")
	await _use(1)
	_check(game.plot_status(CELL).planted and game.count("seed")==seeds-1,"Planting through input consumes exactly one selected seed")
	game.energy = 100
	await _use(1)
	_check(game.count("seed")==seeds-1 and is_equal_approx(game.energy,100),"Occupied plot cannot consume another seed or energy")
	fixtures.append({"case":"crop maturity","setup":"Game.sleep_day invoked explicitly twice for crop aging; second day's watering still uses input. This does not validate bed UI or campaign."})
	game.sleep_day()
	await _use(2)
	game.sleep_day()
	_check(game.plot_status(CELL).ready,"Two watered sleep steps grow the real crop")
	var turnips: int = game.count("turnip")
	seeds = game.count("seed")
	var ripe_plot: Dictionary = game.plots["18,20"].duplicate(true)
	for index: int in [1,2,3]:
		# Independent negative cases even if an earlier tool incorrectly harvested.
		game.plots["18,20"] = ripe_plot.duplicate(true)
		game.inventory.turnip = turnips
		game.inventory.seed = seeds
		game.energy = 100
		await _use(index)
		_check(game.plot_status(CELL).ready and game.count("turnip")==turnips and game.count("seed")==seeds,"Seed/watering/pickaxe cannot harvest ripe crop:slot%d"%(index+1))
		_check(is_equal_approx(game.energy,100),"Wrong tool on ripe crop spends nothing")
	game.plots["18,20"] = ripe_plot.duplicate(true)
	game.inventory.turnip = turnips
	game.inventory.seed = seeds
	fixtures.append({"case":"ripe tool matrix","setup":"same matured crop snapshot restored before each disallowed tool and manual harvest, so one regression cannot invalidate later cases"})
	await driver.tap_key(KEY_E)
	await driver.advance(0.5)
	_check(not game.plot_status(CELL).planted and game.count("turnip")==turnips+1,"E manually harvests the ripe crop despite selected pickaxe")
	await driver.tap_key(KEY_E)
	await driver.advance(0.4)
	_check(game.count("turnip")==turnips+1,"Repeated interaction does not duplicate harvest")
	game.plots["18,20"] = ripe_plot.duplicate(true)
	fixtures.append({"case":"hoe harvest","setup":"restore matured crop snapshot to independently test the second authorized harvest input"})
	await _use(0)
	_check(not game.plot_status(CELL).planted and game.count("turnip")==turnips+2,"Hoe also performs the authorized manual harvest")

func _pause_and_map_cancel() -> void:
	await _fixture("pause before contact and resume")
	await _slot(0)
	await driver.tap_key(KEY_SPACE)
	await driver.tap_key(KEY_ESCAPE)
	var remaining: float = main.tool_action_timer
	var energy: float = game.energy
	await driver.advance(1.0)
	_check(main.ui.modal and main.ui.screen_id=="pause" and is_equal_approx(main.tool_action_timer,remaining),"Pause freezes the pending contact timer")
	_check(not game.plot_status(CELL).tilled and is_equal_approx(game.energy,energy),"Paused tool cannot modify soil or spend energy")
	await driver.tap_key(KEY_ESCAPE)
	await driver.advance(0.45)
	_check(game.plot_status(CELL).tilled and main.pending_tool_action.is_empty(),"Resume completes original contact exactly once")
	await _fixture("map travel cancels a pending contact")
	game.flags.visited_town = true
	fixtures.append({"case":"map cancel","setup":"Lunavale marked visited solely to expose existing fast-travel button"})
	await _slot(0)
	await driver.tap_key(KEY_SPACE)
	await driver.tap_key(KEY_M)
	_check(await driver.activate_button("Lunavale"),"Map destination activated by real keyboard focus")
	await driver.advance(0.6)
	_check(main.world.region=="town" and not game.plot_status(CELL).tilled,"Map change cancels old farm contact without applying it elsewhere")
	_check(main.pending_tool_action.is_empty() and main.tool_action_timer<=0 and not main.sword_pending,"Map change clears pending tool/sword state")
	var previous: Vector2 = main.hero
	driver.press_key(KEY_D)
	await driver.advance(0.15)
	driver.release_key(KEY_D)
	_check(main.hero.distance_to(previous)>2,"Cancelled action does not leave movement locked forever")

func _resource_inputs() -> void:
	for kind: String in ["wood","fiber","herb","chest"]:
		var resource: Dictionary
		var inventory: Dictionary
		var money: int
		for index: int in [0,1,2,3]:
			await _fixture("manual %s tool%d"%[kind,index+1],"forest",Vector2(800,544))
			resource = {"id":"e0_manual_"+kind,"kind":kind,"pos":main.hero+Vector2(0,28)}
			main.world.resources.append(resource)
			fixtures.append({"case":kind,"setup":"independent loose resource/chest28px ahead for this tool; original collision retained"})
			inventory = game.inventory.duplicate(true)
			money = game.money
			await _slot(index)
			await driver.tap_key(KEY_SPACE)
			_check(not main.pending_tool_action.is_empty() and main.tool_action_timer>0,"Selected free gesture starts near manual resource without turning into pickup")
			await driver.advance(0.5)
			_check(not game.removed.has(resource.id) and game.inventory==inventory and game.money==money,"Tool slot%d cannot collect manual %s"%[index+1,kind])
			_check(is_equal_approx(game.energy,100),"No accidental energy charge from tool near manual "+kind)
		await _fixture("manual E "+kind,"forest",Vector2(800,544))
		resource = {"id":"e0_manual_"+kind,"kind":kind,"pos":main.hero+Vector2(0,28)}
		main.world.resources.append(resource)
		inventory = game.inventory.duplicate(true)
		money = game.money
		await driver.tap_key(KEY_E)
		await driver.advance(0.35)
		_check(game.removed.has(resource.id),"E collects manual "+kind)
		if kind=="chest":
			_check(game.count("relic")==int(inventory.get("relic",0))+1 and game.count("stew")==int(inventory.get("stew",0))+1 and game.money==money+30,"Chest awards its real contents exactly once")
		else:
			_check(game.count(kind)==int(inventory.get(kind,0))+(2 if kind in ["wood","fiber"] else 1),"Manual collection awards correct quantity: "+kind)
		inventory = game.inventory.duplicate(true)
		money = game.money
		await driver.tap_key(KEY_E)
		await driver.advance(0.3)
		_check(game.inventory==inventory and game.money==money,"Repeated E cannot duplicate "+kind)

func _empty_and_out_of_reach() -> void:
	await _fixture("empty ground and resource outside reach","forest",Vector2(800,544))
	var inventory: Dictionary = game.inventory.duplicate(true)
	for index: int in [0,1,2,3]:
		game.energy = 100
		await _use(index)
		_check(game.inventory==inventory and is_equal_approx(game.energy,100),"Empty ground cannot consume resources/energy:slot%d"%(index+1))
	var distant := {"id":"e0_far_ore","kind":"copper","pos":main.hero+Vector2(0,140),"hp":2}
	main.world.resources.append(distant)
	fixtures.append({"case":"range","setup":"deposit140px ahead, outside normal tool/interact reach"})
	await _use(3)
	await driver.tap_key(KEY_E)
	await driver.advance(0.4)
	_check(distant.hp==2 and game.inventory==inventory and is_equal_approx(game.energy,100),"Out-of-reach deposit cannot be mined or interacted with")

func _mining_inputs() -> void:
	var origin_cell := Vector2i(25,21)
	var target_cell := Vector2i(25,22)
	await _fixture("mining input and frozen strength","stone",Grid.center(origin_cell))
	var ore := {"id":"e0_copper","kind":"copper","pos":Grid.center(target_cell),"tile_origin":target_cell,"tile_size":Vector2i.ONE,"hp":2}
	main.world.resources.append(ore)
	fixtures.append({"case":"mining","feet_cell":[25,21],"tile_origin":[25,22],"tile_size":[1,1],"setup":"copper deposit2HP centered in the adjacent DOWN cell; explicit whole1x1 occupancy, no Q25/face alignment; mining strength starts at1"})
	_check(main.hero==Grid.center(origin_cell) and main.world.walkable(main.hero),"Mining fixture feet remain at their declared walkable center outside the occupied target cell")
	var planned: Dictionary=main.work_intent("pickaxe")
	var preview: Dictionary=main.mining_preview(planned)
	_check(planned.get("cell")==target_cell and preview.get("cell")==target_cell and preview.get("resource_id")==ore.id,"Mining intent and preview select the same declared adjacent cell and resource ID")
	await _slot(3)
	await driver.tap_key(KEY_E)
	await driver.advance(0.1)
	_check(ore.hp==2 and is_equal_approx(game.energy,100),"E on ore explains picaxe but cannot mine or spend energy")
	await driver.mouse_click_world(main.hero+Vector2.DOWN*80)
	_check(ore.hp==2 and main.tool_action_timer>0,"Mouse tool input starts mining before impact")
	_check(NormalClock.capture_matches(main,NormalClock.expected(main,Vector2.DOWN)),"Normal downward mining captures literal475/190 or fallback420/210")
	var target: Vector2 = main.tool_action_target
	var look: Vector2 = main.tool_action_facing
	await _slot(2)
	game.equipment = 2
	fixtures.append({"case":"mining strength stress","setup":"tier raised after swing began; first contact must keep tier0 strength"})
	await driver.advance(0.23)
	_check(ore.hp==1 and not game.removed.has(ore.id),"First mining contact uses original strength once")
	_check(main.action_equipment_tier==0 and main.tool_action_target==target and main.tool_action_facing==look,"Mining retains original tier/direction/target after slot swap")
	await driver.advance(0.3)
	_check(ore.hp==1 and main.tool_action_timer<=0,"Complete mining recovery cannot hit the deposit twice")
	var copper: int = game.count("copper")
	await _use(3)
	_check(game.removed.has(ore.id) and game.count("copper")==copper+1,"Next pickaxe action uses upgraded strength and awards copper once")
	game.energy = 100
	await _use(3)
	_check(game.count("copper")==copper+1 and is_equal_approx(game.energy,100),"Missing/depleted mining target spends nothing")

func _sword_inputs() -> void:
	await _fixture("sword input snapshot","farm",Vector2(900,700))
	var enemy := {"id":"e0_target","kind":"slime","pos":main.hero+Vector2(0,23),"hp":100.0,"max_hp":100.0,"cooldown":100.0,"windup":0.0,"hurt":0.0,"path":PackedVector2Array()}
	var family: RefCounted = main._sword_family
	var profile: Dictionary = family.capture("down", game.equipment)
	var positive: Dictionary = family.evaluate(profile,main.hero,"slime",enemy.pos)
	_check(positive.valid and positive.hit and main.world.has_line_of_sight(main.hero,enemy.pos),"Signed S target is in reach and unobstructed")
	main.enemies.append(enemy)
	fixtures.append({"case":"sword","setup":"100HP passive target in exterior,23px ahead within the signed S blade; verifies attack resolution, not enemy AI/combat encounter"})
	var damage: float = game.damage()
	await _slot(4)
	await driver.tap_key(KEY_SPACE)
	_check(enemy.hp==100 and main.sword_pending,"Sword input precedes impact")
	await _slot(2)
	game.equipment = 2
	fixtures.append({"case":"sword damage stress","setup":"tier raised after attack start to verify captured damage"})
	await driver.advance(0.12)
	_check(is_equal_approx(enemy.hp,100-damage) and main.action_equipment_tier==0,"Sword hit retains original damage and tier")
	await driver.advance(0.3)
	_check(is_equal_approx(enemy.hp,100-damage) and not main.sword_pending and not main.sword_active,"Sword contact is consumed once and action ends")

	await _fixture("sword former 38px reach","farm",Vector2(900,700))
	var old_enemy := {"id":"e0_old_target","kind":"slime","pos":main.hero+Vector2(0,38),"hp":100.0,
		"max_hp":100.0,"cooldown":100.0,"windup":0.0,"hurt":0.0,"path":PackedVector2Array()}
	main.enemies.append(old_enemy)
	var old_profile: Dictionary = family.capture("down",game.equipment)
	var legacy: Dictionary = family.evaluate(old_profile,main.hero,"slime",old_enemy.pos)
	_check(legacy.valid and not legacy.hit and main.world.has_line_of_sight(main.hero,old_enemy.pos),"Former S target is a clear old-cone miss outside the blade")
	await _slot(4)
	var energy: float = game.energy
	await driver.tap_key(KEY_SPACE)
	_check(main.sword_pending and game.energy==energy-5.0,"Old-cone miss still starts one paid sword swing")
	await driver.advance(0.15)
	_check(not main.sword_pending and main._sword_action.consumed and main._sword_action.marks.is_empty()
		and old_enemy.hp==100.0 and game.energy==energy-5.0,"Old S fixture remains a native miss without another fee")

func _fishing_inputs() -> void:
	await _fixture("fishing held cast/release/bite","lake",Vector2(1120,620),Vector2.RIGHT)
	var fish: int = game.count("fish")
	await _slot(5)
	driver.press_key(KEY_SPACE)
	await driver.advance(0.05)
	_check(main.fishing!=null and not main.ui.modal,"Rod input casts in the actual world without modal minigame")
	if main.fishing!=null:
		for attempt: int in range(240):
			if main.fishing==null or main.fishing.state=="bite": break
			await driver.advance(0.05)
		_check(main.fishing!=null and main.fishing.state=="bite" and game.count("fish")==fish,"Holding cast key does not automatically catch fish")
		if main.fishing!=null:
			_check(float(main.fishing.snapshot().bobber_depth)>=0.99,"Bite state really submerges the bobber")
			driver.release_key(KEY_SPACE)
			await driver.tap_key(KEY_SPACE)
			await driver.advance(0.1)
			_check(main.fishing==null and game.count("fish")==fish+2,"Fresh input at submerged float catches exactly once")
	driver.release_all()
	await driver.advance(0.4)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.1)
	_check(main.fishing!=null,"A new cast can start after the previous recovery")
	var before: int = game.count("fish")
	await driver.tap_key(KEY_ESCAPE)
	_check(main.fishing==null and game.count("fish")==before,"Escape cancels casting without granting fish")

func _net_inputs() -> void:
	await _fixture("net direct capture","forest",Vector2(800,544))
	var bug := net_fixture.aimed(main, "e0_butterfly", "down", NetFixture.contact_step(driver.dt))
	main.world.bugs.append(bug)
	fixtures.append({"case":"net","setup":"one moving butterfly orbiting into the signed mouth; no capture/collection flags granted"})
	var count: int = game.count("butterfly")
	await _use(6,0.05)
	_check(not game.removed.has(bug.id) and game.count("butterfly")==count and is_equal_approx(game.energy,100),"Net windup grants no insect and spends no energy before contact")
	_check(not main.ui.modal and main.fishing==null and main.net_timer>0,"Net uses a swing without opening a minigame")
	var point := NetFixture.future(main, bug, NetFixture.contact_step(driver.dt) - 3.0 * driver.dt)
	_check(net_fixture.intersects("down", main.hero, point) and main.world.has_line_of_sight(main.hero, point),"Moving butterfly reaches the signed opening through unobstructed space")
	await driver.advance(0.12)
	_check(game.removed.has(bug.id) and game.count("butterfly")==count+1,"Net captures the nearby insect at its sweep contact through input")
	await driver.advance(0.4)
	await _use(6)
	_check(game.count("butterfly")==count+1,"Net cannot award the same insect again")

	await _fixture("net former cone misses opening","forest",Vector2(800,544))
	var old_bug := {"id":"e0_butterfly_old_cone","kind":"butterfly","pos":main.hero+Vector2(0,34),"phase":0.0}
	main.world.bugs.append(old_bug)
	var old_point := NetFixture.future(main, old_bug, NetFixture.contact_step(driver.dt))
	var energy: float = game.energy
	var items: int = game.count("butterfly")
	_check(NetFixture.in_legacy_cone(main.hero, Vector2.DOWN, old_point) and main.world.has_line_of_sight(main.hero, old_point),"Former keyboard fixture is unobstructed and in the old cone")
	_check(not net_fixture.intersects("down", main.hero, old_point),"Former keyboard target is outside the visible mouth")
	await _use(6,0.05)
	_check(main.net_pending,"The empty opening still permits a keyboard swing")
	await driver.advance(0.12)
	_check(not main.net_pending and not game.removed.has(old_bug.id) and game.count("butterfly")==items and is_equal_approx(game.energy,energy),"The native keyboard miss grants nothing and costs no energy")
