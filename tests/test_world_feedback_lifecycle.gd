extends SceneTree
## BL-007.06: real Space creates the transient text; no particle injection.
## Cleared initial arenas exercise normal Main/input and the original farm edge.
## Empty draw input proves lifecycle cleanup, not visual quality or a campaign.
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Grid=preload("res://scripts/world_grid.gd")
const NormalClock=preload("res://tests/normal_mining_test_contract.gd")
const ORIGIN=Vector2(1552,560)
const ORE_CELL=Vector2i(48,18)
var game: Node
var main: Node
var driver: RefCounted
var directory: String
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var sources_before: Dictionary={}

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message);push_error(message)

func _sources() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["scripts/main.gd","scripts/game_state.gd","scripts/world.gd","scripts/world_grid.gd","scripts/work_intent.gd","scripts/action_definitions.gd","tests/real_input_driver.gd","tests/scene_shutdown.gd","tests/normal_mining_test_contract.gd","tests/test_world_feedback_lifecycle.gd","project.godot"]:
		result[path]=FileAccess.get_sha256("res://"+path)
	return result

func _run() -> void:
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	sources_before=_sources()
	_quantity_comparison_contract()
	game=root.get_node("Game")
	directory="user://world_feedback_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Start an isolated new story through title input")
	_check(await driver.activate_button("Abrir a porta"),"Close the prologue through actual keyboard focus")
	main.music.set_volume(0)
	for rate: int in [30,60,144]:
		driver.dt=1.0/float(rate)
		await _partial_no_text(rate)
		await _edge_transition(rate)
	driver.dt=1.0/60.0
	await _title_and_continue()
	await _same_region_reload()
	await _new_story()
	await _natural_expiry()
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	var sources_after:=_sources()
	_check(sources_before==sources_after,"Observed runtime/test/project sources remain unchanged during execution")
	var report: Dictionary={"scope":"BL-007.06 transient world-text lifecycle, no visual/campaign approval. Real partial mining without text at30/60/144 and real reward text on depletion, pause/map cancellation, farm-to-town boundary input at30/60/144, title/Continue input, explicit same-region reload/new_game APIs, natural expiry. No directly injected particles, no feedback provenance inferred from screenshots.",
		"observations":observations,"input_events":driver.event_count,"updates":driver.frame_count,"trace":driver.trace,
		"sources_before":sources_before,"sources_after":sources_after,"personal_save":"not used"}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release scene and audio without retained resources")
	report.teardown=teardown;report.checks=checks;report.failures=failures
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var output:=FileAccess.open("res://test-results/world_feedback_lifecycle.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"));output.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d world-feedback lifecycle checks; %d input events; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,report.input_events,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _strike_fixture(label: String, depleted: bool = true) -> Dictionary:
	driver.release_all();main.ui.close();game.new_game()
	main.set_region("farm",ORIGIN,false)
	var exits: Array=main.world.exits.duplicate(true)
	var portals: Array=main.world.portals.duplicate(true)
	var bounds: Vector2=main.world.bounds
	# Only initial calibration: remove ambient collisions/targets, retain real
	# boundary/portal definitions and bounds. No actor assignments after input.
	for key: String in ["props","obstacles","decks","resources","bugs"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear()
	main.hero=ORIGIN;main.facing=Vector2.DOWN;game.player_pos=ORIGIN
	var ore: Dictionary={"id":"test:feedback_"+label,"kind":"copper","tile_origin":ORE_CELL,"tile_size":Vector2i.ONE,"pos":Grid.center(ORE_CELL),"hp":1 if depleted else 3}
	main.world.resources.append(ore)
	_check(main.world.bounds==bounds and main.world.exits==exits and main.world.portals==portals,"Initial arena preserves original boundary and portal configuration: "+label)
	_check(main.world.walkable(ORIGIN),"Initial feet remain outside the mineral footprint: "+label)
	_check(main.world.boundary_transition(ORIGIN).is_empty(),"Initial position has not already entered the real edge: "+label)
	_check(not main.mining_preview().is_empty(),"Adjacent southern tile is a normal compatible mining target: "+label)
	await driver.tap_key(KEY_4)
	_check(main.tool==3,"Real hotbar input selects pickaxe: "+label)
	var inventory: Dictionary=game.inventory.duplicate(true)
	var skills: Dictionary=game.skills.duplicate(true)
	var money: int=game.money
	await driver.tap_key(KEY_SPACE)
	var initial_hp:=1 if depleted else 3
	_check(ore.hp==initial_hp and main.tool_action_timer>0,"Space begins the gesture before applying damage: "+label)
	var normal_clock:=NormalClock.expected(main,Vector2.DOWN)
	_check(NormalClock.capture_matches(main,normal_clock),"Feedback strike captures the independent literal normal clock: "+label)
	var gesture_start: float=driver.simulated_seconds
	await driver.advance(0.24)
	var active_elapsed: float=driver.simulated_seconds-gesture_start
	var remaining_hp:=0 if depleted else 2
	_check(ore.hp==remaining_hp and game.get_resource_hp(ore.id,initial_hp)==remaining_hp,"One real strike changes the shared HP exactly once: "+label)
	_check(is_equal_approx(game.energy,96),"One real strike costs exactly4 energy: "+label)
	var expected_inventory: Dictionary=inventory.duplicate(true)
	var expected_skills: Dictionary=skills.duplicate(true)
	if depleted:
		expected_inventory["copper"]=int(inventory.get("copper",0))+1
		expected_skills["mining"]=int(skills.get("mining",0))+8
		_check(main.particles.size()==1 and str(main.particles[0].text)=="+1 Minério de cobre" and float(main.particles[0].life)>0,"Real depletion creates one live reward text, without particle injection: "+label)
	else:
		_check(main.particles.is_empty(),"Partial mining keeps the actor free of overhead text: "+label)
	_check(game.inventory==expected_inventory and game.skills==expected_skills and game.money==money and game.removed.has(ore.id)==depleted,"Exact reward/XP only on depletion, never on partial strike: "+label)
	_check(not main.contact_marks.is_empty(),"Existing mineral contact feedback accompanies the real hit: "+label)
	observations.append({"case":label,"phase":"real_depletion" if depleted else "real_partial_hit","rate":1.0/driver.dt,"initial_feet":str(ORIGIN),"ore_cell":str(ORE_CELL),"hp":ore.hp,"energy":game.energy,"normal_clock":normal_clock,"active_elapsed_seconds":active_elapsed,"particles":main.particles.duplicate(true),"fixture":"cleared initial farm arena, original exits/portals/bounds; initial feet/direction only, no repositioning after input"})
	return {"ore":ore,"inventory":expected_inventory,"skills":expected_skills,"money":money,"remaining_hp":remaining_hp,"depleted":depleted,"normal_clock":normal_clock,"active_elapsed_seconds":active_elapsed}

func _partial_no_text(rate: int) -> void:
	var state:=await _strike_fixture("partial%d"%rate,false)
	await driver.advance(0.45)
	_check(main.particles.is_empty() and main.contact_marks.is_empty(),"Partial hit creates no delayed text and its contact mark expires normally at%dHz"%rate)
	_no_second_transaction(state,"partial%d"%rate)

func _no_second_transaction(state: Dictionary, label: String) -> void:
	_check(state.ore.hp==state.remaining_hp and game.get_resource_hp(state.ore.id,3)==state.remaining_hp,"No repeated or deferred mineral damage: "+label)
	var readback: Dictionary={"case":label,"phase":"transaction_readback",
		"expected":{"inventory":state.inventory.duplicate(true),"skills":state.skills.duplicate(true),"money":state.money,"removed":state.depleted},
		"actual":{"inventory":game.inventory.duplicate(true),"skills":game.skills.duplicate(true),"money":game.money,"removed":game.removed.has(state.ore.id)},
		"expected_types":{"inventory":_value_types(state.inventory),"skills":_value_types(state.skills),"money":type_string(typeof(state.money))},
		"actual_types":{"inventory":_value_types(game.inventory),"skills":_value_types(game.skills),"money":type_string(typeof(game.money))}}
	observations.append(readback)
	# Save/load decodes JSON numbers as floats. Compare exact quantities and
	# key membership, never Dictionary numeric-Variant identity or truncation.
	_check(_same_quantities(state.inventory,game.inventory) and _same_quantities(state.skills,game.skills) and game.money==state.money and game.removed.has(state.ore.id)==state.depleted,"No duplicated loot/XP/reward/depletion: "+label+" | "+JSON.stringify(readback))

func _same_quantities(expected: Dictionary, actual: Dictionary) -> bool:
	if expected.size()!=actual.size(): return false
	for key: Variant in expected:
		if not actual.has(key): return false
		var before: Variant=expected[key]
		var after: Variant=actual[key]
		if not _valid_quantity(before) or not _valid_quantity(after): return false
		if before!=after: return false
	return true

func _valid_quantity(value: Variant) -> bool:
	if typeof(value)==TYPE_INT: return value>=0
	if typeof(value)!=TYPE_FLOAT: return false
	return is_finite(value) and value>=0 and value==floor(value)

func _quantity_comparison_contract() -> void:
	_check(_same_quantities({"seed":12,"herb":5},{"herb":5.0,"seed":12.0}),"Accept exact integral JSON quantities with the same keys")
	for actual: Dictionary in [{"seed":12.9,"herb":5},{"seed":12,"herb":-5},{"seed":12,"herb":true},{"seed":12,"herb":"5"},{"seed":12,"herb":NAN},{"seed":12,"herb":INF},{"seed":12},{"seed":12,"herb":5,"copper":1},{"seed":12,"herb":6}]:
		_check(not _same_quantities({"seed":12,"herb":5},actual),"Refuse fractional/invalid/changed quantities and missing/extra keys: "+str(actual))

func _value_types(values: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for key: Variant in values: result[str(key)]=type_string(typeof(values[key]))
	return result

func _edge_transition(rate: int) -> void:
	var state: Dictionary=await _strike_fixture("edge%d"%rate)
	var particles: Array=main.particles.duplicate(true)
	var marks: Array=main.contact_marks.duplicate(true)
	var action_time: float=main.tool_action_timer
	await driver.tap_key(KEY_ESCAPE)
	_check(main.ui.modal,"Escape opens the actual pause screen")
	await driver.advance(0.5)
	_check(main.particles==particles and main.contact_marks==marks and main.tool_action_timer==action_time,"Pause freezes feedback life/position and the action clock at%dHz"%rate)
	_check(await driver.activate_button("Continuar"),"Resume through the actual pause button")
	await driver.tap_key(KEY_M)
	_check(main.ui.modal and main.world.region=="farm","M opens the map without a region transition")
	await driver.advance(0.5)
	_check(main.particles==particles and main.contact_marks==marks and main.tool_action_timer==action_time,"Map browsing preserves existing feedback at%dHz"%rate)
	_check(await driver.activate_button("Voltar"),"Cancel map through its real back button")
	_check(not main.ui.modal and main.world.region=="farm" and main.particles==particles,"Canceling map does not discard transient feedback at%dHz"%rate)
	# Exclude simulated time spent inside paused menus. Expected remaining time
	# comes from the literal contract and active fixture ticks, never the current
	# production timer or its contact selector. Round only to the sampling tick.
	var remaining: float=maxf(0.0,float(state.normal_clock.duration_seconds)-float(state.active_elapsed_seconds))
	var recovery_steps: int=ceili(remaining/driver.dt)
	for step: int in range(recovery_steps): driver.step()
	await driver.settle(2)
	_check(main.tool_action_timer<=0 and main.pending_tool_action.is_empty() and main.attack_timer<=0,"Finish the gesture before boundary movement")
	_check(main.particles.size()==1 and float(main.particles[0].life)>0,"Reward text remains live before walking to the boundary")
	var last_life: float=-1
	var last_feet: Vector2=main.hero
	var steps:=0
	var walking_budget_seconds:=0.4
	var walking_budget_updates:=ceili(walking_budget_seconds/driver.dt)
	driver.press_key(KEY_D)
	while main.world.region=="farm" and steps<walking_budget_updates:
		last_life=float(main.particles[0].life) if not main.particles.is_empty() else -1.0
		last_feet=main.hero
		driver.step();steps+=1
	driver.release_key(KEY_D)
	await driver.settle(2)
	_check(main.world.region=="town" and game.region=="town","Walking D crosses the original farm-to-town edge at%dHz"%rate)
	_check(last_life>driver.dt,"The reward text had not naturally expired when the boundary was crossed")
	_check(main.particles.is_empty(),"New region has no old text for the Main draw loop")
	_check(main.contact_marks.is_empty() and main.dash_trails.is_empty(),"Preserve existing contact-mark/trail cleanup on region changes")
	_check(main.pending_tool_action.is_empty() and main.active_work_intent.is_empty(),"Region transition leaves no old queued effect")
	_check(is_equal_approx(game.energy,96),"Transition cannot charge the completed strike a second time")
	_no_second_transaction(state,"edge%d"%rate)
	await driver.advance(0.1)
	_check(main.particles.is_empty(),"Old text cannot reappear on a subsequent new-region update")
	_no_second_transaction(state,"new-region update%d"%rate)
	observations.append({"case":"edge%d"%rate,"phase":"real_boundary_transition","walking_updates":steps,"walking_budget_seconds":walking_budget_seconds,"walking_budget_updates":walking_budget_updates,"last_farm_feet":str(last_feet),"last_old_text_life":last_life,"arrival":str(main.hero),"region":main.world.region,"remaining_particles":main.particles.size(),"old_ore_hp":state.ore.hp,"energy":game.energy})

func _title_and_continue() -> void:
	var state: Dictionary=await _strike_fixture("title_continue")
	await driver.tap_key(KEY_ESCAPE)
	_check(await driver.activate_button("Menu principal"),"Save and return to title through actual pause input")
	_check(not main.started and main.ui.modal and main.particles.is_empty(),"Title is a session boundary with no previous world text")
	_check(game.has_save() and bool(game.last_save_result.get("success",false)),"Title transition saves the isolated session successfully")
	_check(await driver.activate_button("Continuar"),"Continue the saved session through real title input")
	_check(main.started and not main.ui.modal and main.world.region=="farm","Continue restores the saved region")
	_check(main.particles.is_empty() and main.contact_marks.is_empty() and main.dash_trails.is_empty(),"Continue starts with fresh transient world feedback")
	_check(is_equal_approx(game.energy,96),"Continue preserves the single committed energy cost")
	_no_second_transaction(state,"title/Continue")
	observations.append({"case":"title_continue","path":"actual Escape/Menu principal/Continuar keyboard input","particles_after":main.particles.size(),"hp_persisted":game.get_resource_hp(state.ore.id,3),"energy":game.energy})

func _same_region_reload() -> void:
	var state: Dictionary=await _strike_fixture("same_region_reload")
	await driver.tap_key(KEY_ESCAPE)
	_check(await driver.activate_button("Salvar"),"Save through the real pause button before API reload")
	_check(bool(game.last_save_result.get("success",false)) and not main.particles.is_empty(),"Saving alone preserves the still-live feedback")
	var old_region: String=main.world.region
	# Explicit session-reload API observation, not an additional human-input path.
	main.continue_game()
	_check(main.started and not main.ui.modal and main.world.region==old_region,"Direct reload reconstructs the same region without a title intermediary")
	_check(main.particles.is_empty() and main.contact_marks.is_empty(),"Same-region reload clears old session text and contact marks")
	_check(is_equal_approx(game.energy,96),"Same-region reload preserves the committed energy cost")
	_no_second_transaction(state,"same-region reload API")
	observations.append({"case":"same_region_reload","path":"real Space/pause/Salvar, then explicit Main.continue_game API while feedback is live","region":old_region,"particles_after":main.particles.size()})

func _new_story() -> void:
	var state: Dictionary=await _strike_fixture("new_story")
	# Explicit reset API: starting a new world must not inherit live session text.
	main.new_game()
	_check(main.started and main.ui.modal and main.world.region=="farm","New-story API starts its normal farm/prologue")
	_check(main.particles.is_empty() and main.contact_marks.is_empty() and main.dash_trails.is_empty(),"New story discards the previous session's transient feedback")
	_check(game.energy==100 and game.get_resource_hp(state.ore.id,3)==3 and game.count("copper")==0 and int(game.skills.mining)==0,"New story resets progression instead of replaying the old hit/reward")
	_check(state.ore.hp==0,"Reset does not apply another hit to the discarded old resource")
	_check(await driver.activate_button("Abrir a porta"),"Close the new story's normal prologue through real input")
	observations.append({"case":"new_story","path":"real Space, then explicit Main.new_game reset API","particles_after":main.particles.size(),"new_energy":game.energy,"old_ore_hp":state.ore.hp})

func _natural_expiry() -> void:
	var state: Dictionary=await _strike_fixture("natural_expiry")
	var particle: Dictionary=main.particles[0].duplicate(true) if not main.particles.is_empty() else {}
	await driver.advance(0.1)
	_check(main.particles.size()==1 and not particle.is_empty() and float(main.particles[0].life)<float(particle.get("life",0)) and Vector2(main.particles[0].pos).y<Vector2(particle.get("pos",Vector2.ZERO)).y,"Unpaused same-region text still ages and rises normally")
	await driver.advance(1.25)
	_check(main.world.region=="farm" and main.particles.is_empty() and main.contact_marks.is_empty(),"Ordinary same-region feedback still expires naturally")
	_no_second_transaction(state,"natural expiry")
	_check(game.energy>=96 and game.energy<=100,"Normal regeneration remains enabled after the single strike cost")
