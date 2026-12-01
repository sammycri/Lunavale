extends SceneTree
## Functional contact regression, not animation or hardware certification.
## Actions/menu requests use InputEvent via RealInputDriver. Each case declares
## its isolated world/energy/capacity fixture; no capture or reward is injected.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const CONTACT := 0.16
const FEET := Vector2(800,544)
const NetFixture = preload("res://tests/net_opening_regression_wayfinding_fixture01.gd")
var net_fixture := NetFixture.new()
var main: Node
var game: Node
var driver: RefCounted
var checks := 0
var failures: Array[String] = []
var observations: Array[Dictionary] = []
var fixture_name := ""
var directory := ""
var fps := 60

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok:
		var text := "%d Hz / %s: %s"%[fps,fixture_name,message]
		failures.append(text)
		push_error(text)

func _run() -> void:
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://net_contact_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Title starts through focused button")
	_check(await driver.activate_button("Abrir a porta"),"Prologue closes through focused button")
	main.music.set_volume(0)
	var normal_active := net_fixture.ready(main)
	_check(normal_active,"Pinned normal net and rod are both active")
	for rate: int in ([30,60,144] if normal_active else []):
		fps=rate
		driver.dt=1.0/fps
		await _single_contact_and_snapshot()
		await _pause()
		await _map_cancel()
		await _title_cancel()
		await _saturated_collection()
		for rejection: String in ["empty","behind","far","legacy_cone_outside_mouth","blocked","stack_full","no_energy_at_start","no_energy_at_contact","target_removed"]:
			await _rejection(rejection)
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	var event_count: int=driver.event_count
	var simulated_seconds: float=driver.simulated_seconds
	driver.release_all()
	driver.main=null
	driver.tree=null
	driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	_check(teardown.released,"Scene/audio resources released")
	var hashes: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/action_definitions.gd","res://scripts/game_state.gd","res://tests/test_net_contact_wayfinding84_bridge01.gd","res://tests/net_opening_regression_wayfinding_fixture01.gd","res://tests/real_input_driver.gd",NetFixture.PROFILE]:
		hashes[path]=FileAccess.get_sha256(path)
	var report := {"checks":checks,"failures":failures,"input_events":event_count,"rates":[30,60,144],"simulated_seconds":simulated_seconds,"observations":observations,"source_sha256":hashes,"teardown":teardown,"personal_save_accessed":false,"scope":"Headless controller/contact regression with explicit fixtures. No visual-animation, human-playtest or physical-gamepad approval."}
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var output:=FileAccess.open("res://test-results/net_contact_opening01.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d net-contact checks; %d input events; 30/60/144 Hz; %d failures."%[checks,event_count,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _fixture(label: String) -> Dictionary:
	fixture_name=label
	driver.release_all()
	for attempt: int in range(4):
		if not main.ui.modal: break
		await driver.tap_key(KEY_ESCAPE)
	game.new_game()
	main.set_region("forest",FEET,false)
	main.facing=Vector2.DOWN
	main.elapsed=0.0
	main.autosave=0.0
	main.world.resources.clear()
	main.world.bugs.clear()
	main.world.obstacles.clear()
	main.enemies.clear()
	main.camera.position_smoothing_enabled=false
	main.camera.force_update_scroll()
	# Prevent passive regeneration masking a rejected charge. This is fixture
	# state, not an earned food effect or a change to the production clock.
	game.action_rest=10.0
	var bug := net_fixture.aimed(main, "net:%d:%s"%[fps,label], "down", NetFixture.contact_step(driver.dt))
	main.world.bugs.append(bug)
	_check(main.started and not main.ui.modal,"Playable fixture is active")
	_check(main.world.walkable(FEET),"Fixture starts on walkable ground")
	observations.append({"case":label,"rate":fps,"fixture":"Positive target reaches the signed mouth at the contact tick through native orbit. Fresh in-memory Game; forest feet(800,544), down aim; ambient resources/bugs/enemies/obstacles cleared; one named animated insect; action_rest10 prevents regeneration masking costs. No removed/collection/XP reward injected."})
	await driver.advance(0.0)
	return bug

func _balances(bug: Dictionary) -> Dictionary:
	var species: Dictionary=main.bug_species(bug)
	return {"energy":game.energy,"category":str(species.category),"item_count":game.count(str(species.category)),"species":str(species.id),"species_count":int(game.collection.get(species.id,0)),"nature_xp":int(game.skills.get("nature",0))}

func _unchanged(bug: Dictionary, before: Dictionary, message: String) -> void:
	_check(is_equal_approx(game.energy,before.energy) and game.count(before.category)==before.item_count and int(game.collection.get(before.species,0))==before.species_count and int(game.skills.get("nature",0))==before.nature_xp and not game.removed.has(bug.id),message)

func _start() -> void:
	await driver.tap_key(KEY_7)
	await driver.tap_key(KEY_SPACE)

func _before_contact(bug: Dictionary, before: Dictionary) -> float:
	var elapsed:=0.0
	while elapsed+driver.dt<CONTACT-0.0000001:
		driver.step()
		elapsed+=driver.dt
		_unchanged(bug,before,"Every pre-contact update preserves energy, item, collection, XP and live insect")
	_check(main.net_pending and main.net_timer>0.16,"Contact remains pending strictly before its boundary")
	return elapsed

func _consume() -> float:
	var elapsed:=0.0
	for iteration: int in range(100):
		if not main.net_pending: break
		driver.step()
		elapsed+=driver.dt
	_check(not main.net_pending,"Pending contact is consumed")
	var bug_id := "net:%d:%s"%[fps,fixture_name]
	for bug: Dictionary in main.world.bugs:
		if str(bug.id) != bug_id: continue
		var point: Vector2 = main.bug_position(bug)
		var intersects := net_fixture.intersects("down", FEET, point)
		observations.back().live_point_at_contact = [point.x, point.y]
		observations.back().opening_intersects = intersects
		if fixture_name in ["behind", "far", "legacy_cone_outside_mouth"]:
			_check(not intersects,"Rejected live point lies outside the signed aperture")
		else:
			_check(intersects,"Orbit brings the live insect into the signed aperture")
		if fixture_name == "legacy_cone_outside_mouth":
			_check(NetFixture.in_legacy_cone(FEET, Vector2.DOWN, point) and main.world.has_line_of_sight(FEET, point),"Former S capture is unobstructed in the old cone and outside the current opening")
		if fixture_name == "blocked":
			_check(not main.world.has_line_of_sight(FEET, point),"Obstacle rejects a target that would otherwise intersect the aperture")
		break
	return elapsed

func _captured_once(bug: Dictionary, before: Dictionary) -> void:
	_check(game.removed.has(bug.id),"Successful contact removes the live insect")
	_check(is_equal_approx(game.energy,before.energy-3),"Successful contact charges exactly3 energy")
	_check(game.count(before.category)==before.item_count+1,"Successful contact grants exactly1 inventory item")
	_check(int(game.collection.get(before.species,0))==before.species_count+1,"Successful contact registers exactly1 species encounter")
	_check(int(game.skills.get("nature",0))==before.nature_xp+18,"Successful contact grants exactly18 nature XP")

func _single_contact_and_snapshot() -> void:
	var bug: Dictionary=await _fixture("single_contact_snapshot")
	var behind: Dictionary={"id":str(bug.id)+":behind","kind":"butterfly","pos":FEET-Vector2(0,34),"phase":0.0}
	main.world.bugs.append(behind)
	var before:=_balances(bug)
	await _start()
	_unchanged(bug,before,"Starting windup gives no reward and charges nothing")
	_check(main.net_pending and main.net_timer>0,"Input starts pending swing")
	var original: Dictionary=main.motion_snapshot()
	await driver.tap_key(KEY_1)
	await driver.mouse_click_world(FEET-Vector2(0,60))
	game.equipment=3 # Deliberate snapshot stress; no upgrade acquisition claimed.
	observations.back().perturbation="Slot1 and opposite mouse aim via input, tier0→3 injected after start solely to verify active snapshot immutability. A second insect behind distinguishes wrong facing from a harmless no-op."
	var changed: Dictionary=main.motion_snapshot()
	_check(main.tool==0 and main.facing.y<0,"Competing slot/mouse input actually changed the idle selection and facing")
	_check(changed.state==original.state and changed.direction==original.direction and changed.vector==original.vector and is_equal_approx(changed.phase,original.phase),"Active body state, facing and phase survive slot/aim/tier changes")
	_check(changed.equipment_tier==original.equipment_tier,"Active equipment tier is captured independently of current selection")
	var sample_before: Dictionary=main.art.motion_sample("hero",original.state,original.direction,original.phase)
	var sample_after: Dictionary=main.art.motion_sample("hero",changed.state,changed.direction,changed.phase)
	_check(sample_before==sample_after,"Changing equipment does not select a different body frame or hand socket")
	await driver.tap_key(KEY_SPACE)
	_check(main.net_timer==0.32,"Competing press does not restart the active swing")
	var elapsed:=_before_contact(bug,before)
	elapsed+=_consume()
	_check(elapsed>=CONTACT-0.000001 and elapsed-CONTACT<=driver.dt+0.000001,"Observed contact occurs within one update step of0.16s")
	_captured_once(bug,before)
	_check(not game.removed.has(behind.id),"Frozen down-facing sweep does not turn toward the opposite mouse click")
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.45)
	_captured_once(bug,before)
	_check(not main.net_pending and main.net_timer<=0,"Recovery finishes without a repeated contact")
	observations.back().contact_elapsed=elapsed

func _pause() -> void:
	var bug: Dictionary=await _fixture("pause_resume")
	var before:=_balances(bug)
	await _start()
	_before_contact(bug,before)
	await driver.tap_key(KEY_ESCAPE)
	var remaining: float=main.net_timer
	var phase: float=main.motion_snapshot().phase
	await driver.advance(1.0)
	_check(main.ui.modal and main.ui.screen_id=="pause" and main.net_pending,"Pause preserves the pending event")
	_check(is_equal_approx(main.net_timer,remaining) and is_equal_approx(main.motion_snapshot().phase,phase),"Pause freezes timer and body phase")
	_unchanged(bug,before,"Pause does not capture or charge")
	await driver.tap_key(KEY_ESCAPE)
	_consume()
	_captured_once(bug,before)
	await driver.advance(0.4)
	_captured_once(bug,before)

func _map_cancel() -> void:
	var bug: Dictionary=await _fixture("map_cancel")
	var before:=_balances(bug)
	game.flags.visited_town=true
	observations.back().extra_fixture="Lunavale visited flag exposes the existing fast-travel button; travel itself is performed through keyboard focus."
	await _start()
	_before_contact(bug,before)
	await driver.tap_key(KEY_M)
	_check(await driver.activate_button("Lunavale"),"Fast-travel destination activated through UI input")
	_check(main.world.region=="town" and not main.net_pending and main.net_timer<=0,"Map transition cancels the pending net action")
	await driver.advance(0.5)
	_unchanged(bug,before,"Map cancellation preserves original insect/rewards/energy")

func _title_cancel() -> void:
	var bug: Dictionary=await _fixture("title_cancel_continue")
	var before:=_balances(bug)
	await _start()
	_before_contact(bug,before)
	await driver.tap_key(KEY_ESCAPE)
	_check(await driver.activate_button("Menu principal"),"Pause saves and returns to title through UI input")
	_check(not main.started and not main.net_pending and main.net_timer<=0,"Title itself clears the pending net before Continue")
	await driver.advance(0.5)
	_unchanged(bug,before,"No delayed capture occurs behind the title")
	_check(await driver.activate_button("Continuar"),"Continue uses the isolated save through UI input")
	await driver.advance(0.1)
	_check(main.started and not main.net_pending and main.net_timer<=0,"Continue does not restore a half-complete net action")
	# action_rest is not persisted, so passive energy recovery after Continue is
	# allowed. Check saved inventory/collection/XP and that no insect was awarded.
	_check(game.count(before.category)==before.item_count and int(game.collection.get(before.species,0))==before.species_count and int(game.skills.get("nature",0))==before.nature_xp and not game.removed.has(bug.id),"Continue preserves the pre-contact rewards state")

func _saturated_collection() -> void:
	var bug: Dictionary=await _fixture("lifetime_collection_saturated")
	var species: Dictionary=main.bug_species(bug)
	game.collection[str(species.id)]=game.MAX_COUNT
	var before:=_balances(bug)
	observations.back().extra_fixture="Lifetime species counter at MAX_COUNT with available inventory space. Saturating statistics must not reject a valid new capture."
	await _start()
	_before_contact(bug,before)
	_consume()
	_check(game.removed.has(bug.id) and game.count(before.category)==before.item_count+1,"Saturated lifetime counter still permits one captured insect/item")
	_check(is_equal_approx(game.energy,before.energy-3) and int(game.skills.get("nature",0))==before.nature_xp+18,"Valid capture at saturated lifetime counter charges once and grants XP")
	_check(int(game.collection.get(before.species,0))==game.MAX_COUNT,"Lifetime counter saturates without overflow or wrapping")
	await driver.advance(0.4)
	_check(game.count(before.category)==before.item_count+1 and is_equal_approx(game.energy,before.energy-3) and int(game.collection.get(before.species,0))==game.MAX_COUNT,"Recovery cannot duplicate or overflow the saturated-counter capture")

func _rejection(kind: String) -> void:
	var bug: Dictionary=await _fixture(kind)
	match kind:
		"empty": main.world.bugs.clear()
		"behind": bug.pos=FEET-Vector2(0,40)
		"far": bug.pos=FEET+Vector2(0,110)
		"legacy_cone_outside_mouth": bug.pos=FEET+Vector2(0,34)
		"blocked":
			# The live point remains inside the distal rim. The thin blocker
			# leaves both feet walkable even after the body margin expands it.
			bug.pos = Vector2(bug.pos) + Vector2(0,2)
			main.world.obstacles.append(Rect2(FEET+Vector2(-32,6),Vector2(64,1)))
			var point := NetFixture.future(main, bug, NetFixture.contact_step(driver.dt))
			_check(net_fixture.intersects("down", FEET, point),"Blocked insect would intersect the new signed opening")
			_check(main.world.walkable(FEET) and main.world.walkable(point)
				and not main.world.has_line_of_sight(FEET,point),"Blocked opening has two valid endpoints and an obstructed route")
		"stack_full": game.inventory[str(main.bug_species(bug).category)]=game.MAX_COUNT
		"no_energy_at_start": game.energy=2.0
	var before:=_balances(bug)
	await _start()
	if kind=="no_energy_at_start":
		_check(not main.net_pending and main.net_timer<=0,"Insufficient energy rejects the start without an active gesture")
	else:
		_check(main.net_pending,"Valid start still permits the visible swing before its contact decision")
		_before_contact(bug,before)
		if kind=="no_energy_at_contact":
			game.energy=2.0
			before.energy=2.0
			observations.back().extra_fixture="Energy reduced to2 after windup, before contact, to test revalidation."
		elif kind=="target_removed":
			main.world.bugs.clear()
			observations.back().extra_fixture="Live target removed from the world list before contact; no removed/reward flags injected."
		_consume()
	await driver.advance(0.4)
	_unchanged(bug,before,"Rejected/missing target grants no item/collection/XP, consumes no energy and is not removed")
	_check(not main.net_pending and main.net_timer<=0,"Rejected sweep cannot leave a deferred contact or active animation")
