extends SceneTree
## Behavioral acceptance tests for the actual player controller. Real action
## events and actual frame updates are used; the empty collision area is an
## explicit fixture. This does not certify the artistic quality of the poses.
var game: Node
const NetFixture = preload("res://tests/net_opening_regression_wayfinding_fixture01.gd")
var net_fixture := NetFixture.new()
var main: Node
var failures: Array[String] = []
var checks := 0
var isolated_directory: String
var measurements: Dictionary = {}
const MOVE_ACTIONS := ["move_left", "move_right", "move_up", "move_down"]
const Shutdown := preload("res://tests/scene_shutdown.gd")
var directions: Array[Vector2] = [Vector2.RIGHT, Vector2(1,1).normalized(), Vector2.DOWN, Vector2(-1,1).normalized(), Vector2.LEFT, Vector2(-1,-1).normalized(), Vector2.UP, Vector2(1,-1).normalized()]

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	game = root.get_node("Game")
	isolated_directory = "user://motion_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(isolated_directory)
	game.save_override = isolated_directory + "/state.json"
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.hide()
	main.set_process(false)
	main.new_game()
	main.ui.close()
	if main.music: main.music.set_volume(0.0)
	_test_eight_facing_sectors()
	_test_walk_distance_and_stop()
	_test_running()
	_test_dash_input_lifecycle()
	_test_dash_frame_rate()
	_test_dash_damage_feedback()
	_test_authored_dash_timing()
	_test_dash_collision_and_cost()
	_test_pause_and_transfer()
	_test_action_exclusion_and_cooldown()
	_test_npc_approach_and_pause()
	_test_equipment_action_invariance()
	_test_watering_contact_and_cancel()
	_test_field_tool_states()
	if "--controller-only" not in OS.get_cmdline_user_args(): _test_directional_clip_coverage()
	_release_movement()
	Input.action_release("run")
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	_check(bool(teardown.released),"Motion scene and audio resources must release before exit: "+str(teardown.retained))
	measurements.teardown=teardown
	main=null
	game.save_override = ""
	for filename: String in ["state.json", "state.json.bak", "state.json.tmp"]:
		if FileAccess.file_exists(isolated_directory + "/" + filename): DirAccess.remove_absolute(isolated_directory + "/" + filename)
	DirAccess.remove_absolute(isolated_directory)
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var report := FileAccess.open("res://test-results/motion_report_runstop64_net01.json", FileAccess.WRITE)
	report.store_string(JSON.stringify({"checks":checks,"failures":failures,"measurements":measurements,"art_coverage_included":"--controller-only" not in OS.get_cmdline_user_args(),"scope":"Real controller input, update, collision and action lifecycle; visual animation must also be reviewed in the GPU film."}, "\t"))
	report.close()
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL") + ": %d motion checks; %d failures. %s" % [checks, failures.size(), JSON.stringify(measurements)])
	quit(0 if failures.is_empty() else 1)

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition: failures.append(message)

func _fixture() -> void:
	_release_movement()
	Input.action_release("run")
	main.ui.close()
	main.set_region("farm", Vector2(800,800), false)
	main.world.obstacles.clear()
	main.world.resources.clear()
	main.world.bugs.clear()
	main.world.exits.clear()
	main.enemies.clear()
	main.hero = Vector2(800,800)
	main.facing = Vector2.RIGHT
	main.elapsed = 0.0
	main.hurt_timer = 0.0
	main.damage_flash_timer = 0.0
	game.energy = 100.0
	game.hunger = 100.0
	game.minutes = 600.0

func _release_movement() -> void:
	for action: String in MOVE_ACTIONS: Input.action_release(action)

func _move(direction: Vector2) -> void:
	_release_movement()
	if direction.x < -0.01: Input.action_press("move_left", absf(direction.x))
	if direction.x > 0.01: Input.action_press("move_right", absf(direction.x))
	if direction.y < -0.01: Input.action_press("move_up", absf(direction.y))
	if direction.y > 0.01: Input.action_press("move_down", absf(direction.y))

func _action(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	main._unhandled_input(event)

func _simulate(seconds: float, fps: int) -> void:
	var remaining := seconds
	while remaining > 0.000001:
		var step := minf(1.0/fps,remaining)
		main._process(step)
		remaining -= step

func _test_eight_facing_sectors() -> void:
	var observed: Array[String] = []
	for direction: Vector2 in directions:
		var sector: String = main.actor_direction(direction)
		observed.append(sector)
		_check(main.actor_direction(direction.rotated(0.10)) == sector and main.actor_direction(direction.rotated(-0.10)) == sector, "Facing flickers around the center of sector %s" % str(direction))
	var unique: Dictionary = {}
	for sector: String in observed: unique[sector] = true
	_check(unique.size() == 8, "All eight movement headings need distinct art sectors: %s" % str(observed))
	measurements["facing_sectors"] = observed

func _test_walk_distance_and_stop() -> void:
	var distances: Array[float] = []
	for direction: Vector2 in directions:
		_fixture()
		var start: Vector2 = main.hero
		_move(direction)
		_simulate(0.5,60)
		var displacement: Vector2 = main.hero-start
		distances.append(displacement.length())
		_check(displacement.normalized().dot(direction)>0.999, "Movement does not follow requested eight-way heading")
		_check(main.walking, "Movement is not marked walking after actual displacement")
		_release_movement()
		var stopped: Vector2 = main.hero
		_simulate(0.1,60)
		_check(main.hero.distance_to(stopped)<0.01 and not main.walking, "Release must return to idle without drifting")
	_check(distances.max()-distances.min()<0.1, "Diagonal movement must have the same travel speed as cardinal movement")
	measurements["walk_half_second_distances"] = distances

func _test_running() -> void:
	var shift := InputEventKey.new()
	shift.physical_keycode = KEY_SHIFT
	var control := InputEventKey.new()
	control.physical_keycode = KEY_CTRL
	_check(InputMap.action_has_event("run",shift) and not InputMap.action_has_event("dash",shift),"Shift must exclusively hold run, not trigger dash")
	_check(InputMap.action_has_event("dash",control),"Ctrl must trigger dash")
	var distances: Dictionary = {}
	for fps: int in [30,60,144]:
		var values: Array[float] = []
		for direction: Vector2 in directions:
			_fixture()
			var start: Vector2 = main.hero
			_move(direction)
			Input.action_press("run")
			_simulate(0.5,fps)
			values.append(main.hero.distance_to(start))
			_check(main.motion_snapshot().state=="run" and main.running,"Held Shift must select the running clip")
			_check(main.dash_timer<=0 and game.energy>99.0,"Exploration run must not dash or consume tool energy")
			_check(absf(main.hero.distance_to(start)-89.0)<0.1,"Run speed must be 178 px/s regardless of direction or FPS")
			var phase: float = main.gait_phase
			Input.action_release("run")
			start = main.hero
			_simulate(0.05,fps)
			_check(main.motion_snapshot().state=="walk" and not main.running,"Releasing Shift must return to walk immediately")
			_check(absf(main.hero.distance_to(start)-5.6)<0.1,"Releasing Shift must restore walk speed")
			_check(absf(main.gait_phase-fposmod(phase+5.6/main.WALK_CYCLE_DISTANCE,1.0))<0.002,"Gait change must preserve the stride phase")
		distances[str(fps)] = values
	measurements["run_half_second_distances"] = distances
	_fixture()
	_move(Vector2.RIGHT)
	Input.action_press("run")
	_simulate(0.07,60)
	var position: Vector2 = main.hero
	var paused_phase: float = main.gait_phase
	main.show_pause()
	_simulate(0.5,60)
	_check(main.hero==position and main.gait_phase==paused_phase,"Pause must freeze run movement and animation")
	main.ui.close()
	_action("dash")
	_simulate(0.05,60)
	_check(main.motion_snapshot().state=="dash" and not main.running,"Dash must take priority over held run")
	_simulate(0.4,60)
	_check(main.motion_snapshot().state=="run", "Held Shift must resume running after the dash ends")
	# Complete published run-stop family replaces the old unconditional100ms idle.
	# Keep the mapped Shift/run action held while releasing only movement.
	var outgoing: Dictionary=main.motion_snapshot()
	var motion_catalog: Script=load("res://scripts/actor_motion_catalog.gd")
	var transition_catalog: Script=load("res://scripts/actor_transitions.gd")
	var outgoing_sample: Dictionary=motion_catalog.sample("hero",str(outgoing.state),str(outgoing.direction),float(outgoing.phase))
	var authored_stop: Dictionary=transition_catalog.choose(motion_catalog.visual("hero"),"run",str(outgoing.direction),int(outgoing_sample.get("frame",-1)))
	var stopped_at: Vector2=main.hero
	_release_movement()
	_simulate(1.0/60.0,60)
	var stopped_motion: Dictionary=main.motion_snapshot()
	var duration: float=float(authored_stop.get("duration_seconds",0))
	var valid_duration: bool=is_finite(duration) and duration>0 and duration<=0.5
	_check(authored_stop.get("available",false) and str(stopped_motion.state)==str(authored_stop.get("state","")),"Release with Shift held must enter its exact approved authored stop after one tick")
	_check(valid_duration,"Published stop must declare a finite positive duration no longer than500ms")
	_check(not main.running and Input.is_action_pressed("run"),"Held mapped Shift/run must remain pressed without running in place during stop")
	_check(main.hero==stopped_at,"Authored release must not slide the actor on its entry tick")
	_check(not main.motion_transition.is_empty() and main.motion_transition.get("source_state","")=="run" and int(main.motion_transition.get("source_frame",-1))==int(outgoing_sample.get("frame",-1)),"Actual controller stop preserves the authored outgoing run-frame identity")
	# Invalid metadata has already failed above; bound the wait to avoid hanging.
	_simulate((duration if valid_duration else 0.0)+1.0/60.0,60)
	_check(main.motion_snapshot().state=="idle" and not main.running and main.motion_transition.is_empty(),"Finite authored stop must finish at ordinary idle while Shift remains held")
	_check(main.hero==stopped_at and Input.is_action_pressed("run"),"Stop recovery must retain world position and the held Shift/run input")
	measurements["held_run_stop"]={"source_frame":outgoing_sample.get("frame"),"state":stopped_motion.state,"duration_seconds":duration,"position":str(stopped_at),"run_still_held":Input.is_action_pressed("run")}
	_fixture()
	main.world.obstacles.append(Rect2(825,700,6,220))
	_move(Vector2.RIGHT)
	Input.action_press("run")
	_simulate(1.0,30)
	_check(main.hero.x<825 and main.world.walkable(main.hero),"Run must not tunnel through a thin collision footprint")
	_check(main.motion_snapshot().state=="idle" and not main.running,"A blocked runner must stop animating locomotion")
	Input.action_release("run")
	_release_movement()

func _test_dash_input_lifecycle() -> void:
	_fixture()
	var start: Vector2 = main.hero
	_action("dash")
	_check(main.dash_timer>0.0, "Dash should start while standing, using the remembered facing")
	var paid_energy: float = game.energy
	_action("dash")
	_check(is_equal_approx(game.energy,paid_energy), "Repeated dash input during one dash must not charge twice")
	_simulate(0.30,60)
	var delta: Vector2 = main.hero-start
	_check(delta.x>60 and absf(delta.y)<0.01, "Standing dash must move along remembered facing without needing movement held")
	_check(main.dash_timer<=0 and not main.walking, "A completed dash must settle back to idle when movement is released")
	_fixture()
	_move(Vector2.RIGHT)
	_action("dash")
	_simulate(0.05,60)
	_release_movement()
	start=main.hero
	_simulate(0.08,60)
	_check(main.hero.x-start.x>15, "Releasing movement must not cancel momentum in the middle of a dash")
	_move(Vector2.DOWN)
	start=main.hero
	_simulate(0.06,60)
	_check(main.hero.x>start.x+8 and absf(main.hero.y-start.y)<0.01, "Changing stick direction during the dash must not bend its committed trajectory")
	_release_movement()

func _test_dash_frame_rate() -> void:
	var distances: Dictionary = {}
	for fps: int in [30,60,144]:
		_fixture()
		var start: Vector2 = main.hero
		_action("dash")
		_simulate(0.4,fps)
		distances[str(fps)] = main.hero.distance_to(start)
	var values: Array = distances.values()
	_check(float(values.max())-float(values.min())<1.0, "Dash distance varies with display frame rate: %s" % str(distances))
	_check(absf(float(values.min())-100.8)<1.0, "Dash must travel its designed 100.8 pixels in an unobstructed area")
	measurements["dash_distance_by_fps"] = distances

func _test_dash_damage_feedback() -> void:
	_fixture()
	var health: float=game.hp
	_action("dash")
	_check(main.hurt_timer>0 and main.damage_flash_timer==0,"Dash invulnerability never starts a damage flash")
	main.hurt(12)
	_check(game.hp==health and main.damage_flash_timer==0,"An avoided hit cannot flash red or subtract health")
	_simulate(0.30,60)
	main.hurt(12)
	_check(game.hp<health and main.damage_flash_timer>0,"An actual hit starts visible feedback after dodge invulnerability ends")
	var flash: float=main.damage_flash_timer
	main.ui.open("Test pause")
	_simulate(0.1,60)
	_check(main.damage_flash_timer==flash,"Pause preserves the remaining damage flash")
	main.ui.close()
	_simulate(0.9,60)
	_check(main.damage_flash_timer==0,"Damage feedback expires normally")
	game.hp=health

func _test_authored_dash_timing() -> void:
	var catalog:=preload("res://scripts/actor_motion_catalog.gd")
	var clip: Dictionary={"frames":[3,4,5,6,7,0],"phase_starts":[0,0.18,0.48,0.80,0.88,0.96]}
	for entry: Array in [[0,0],[0.179,0],[0.18,1],[0.479,1],[0.48,2],[0.799,2],[0.80,3],[0.88,4],[0.96,5],[1.0,5]]:
		_check(catalog.phase_index(clip,float(entry[0]))==int(entry[1]),"Authored intervals select the correct impulse/recovery at their exact boundaries")
	for starts: Variant in [[],[0,0.18],[0,0.18,0.18,0.8,0.88,0.96],[0.1,0.18,0.48,0.8,0.88,0.96],[0,0.18,0.48,0.8,0.88,1],[0,0.18,0.48,0.8,0.88,NAN]]:
		var invalid:=clip.duplicate(true)
		invalid.phase_starts=starts
		_check(catalog.phase_index(invalid,0.4)==-1,"Malformed timing cannot silently recover uniform phase selection")
	_check(catalog.phase_index({"frames":[1,2,3]},0.5)==1,"Legacy clips keep uniform timing")
	_fixture()
	var original: Dictionary=catalog.visual("hero").states.dash.right.duplicate(true)
	var candidate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/motion_v5/dash_east/candidate_controller.json"))
	catalog.visual("hero").states.dash.right=candidate.clip.duplicate(true)
	_action("dash")
	_simulate(0.05,60)
	_check(not main.dash_trails.is_empty(),"Real dash emits a sampled afterimage")
	if not main.dash_trails.is_empty():
		var trail: Dictionary=main.dash_trails.back()
		var snapshot: Dictionary=main.motion_snapshot()
		_check(is_equal_approx(float(trail.phase),float(snapshot.phase)),"A newly emitted afterimage records the visual clock of its body")
		_check(catalog.sample("hero","dash","right",float(trail.phase)).frame==catalog.sample("hero","dash","right",float(snapshot.phase)).frame,"Nonuniform impulse/recovery timing cannot put a different pose in the fresh afterimage")
	catalog.visual("hero").states.dash.right=original

func _test_dash_collision_and_cost() -> void:
	_fixture()
	main.world.obstacles.append(Rect2(825,700,6,220))
	_action("dash")
	_simulate(0.4,30)
	_check(main.hero.x<825, "Dash tunnels through a thin wall")
	_check(main.world.walkable(main.hero), "Dash leaves feet overlapping solid geometry")
	_fixture()
	game.energy=1.0
	var start: Vector2 = main.hero
	_action("dash")
	_simulate(0.05,60)
	_check(main.dash_timer<=0 and main.hero==start, "Insufficient energy must refuse dash before starting movement")
	_fixture()
	main.hero=Vector2(624,656)
	main.facing=Vector2.DOWN
	main.tool=0
	var intent: Dictionary=main.work_intent("hoe")
	_check(main.begin_tool_action("hero_hoe",{"kind":"farm","cell":intent.cell,"tool":0,"intent":intent}),"Coherent farm action starts before dash exclusion")
	var before: float = game.energy
	_action("dash")
	_check(main.dash_timer<=0 and is_equal_approx(before,game.energy), "Committed tool action must reject dash without charging energy")

func _test_pause_and_transfer() -> void:
	_fixture()
	_action("dash")
	_simulate(0.05,60)
	main.show_pause()
	var before_position: Vector2 = main.hero
	var before_dash: float = main.dash_timer
	var before_clock: float = game.minutes
	_simulate(0.8,60)
	_check(main.hero==before_position and is_equal_approx(main.dash_timer,before_dash), "Pause must freeze active motion and its animation phase")
	_check(is_equal_approx(game.minutes,before_clock), "Pause advances the game clock")
	main.ui.close()
	_simulate(0.03,60)
	_check(main.hero.x>before_position.x, "Unpause must resume the remaining committed dash")
	main.set_region("town",Vector2(96,544),false)
	var arrival: Vector2=main.hero
	_simulate(0.1,60)
	_check(main.dash_timer<=0 and main.hero==arrival, "Map transfer must cancel old-map dash state and momentum")
	_fixture()
	_move(Vector2.RIGHT)
	_simulate(0.15,60)
	var before_motion: Dictionary=main.motion_snapshot()
	main.show_pause()
	_simulate(0.8,60)
	var paused_motion: Dictionary=main.motion_snapshot()
	_check(paused_motion.state==before_motion.state and is_equal_approx(float(paused_motion.phase),float(before_motion.phase)),"Pausing a walking character must freeze the current pose rather than replace it with idle")
	_release_movement()
	main.ui.close()
	_simulate(0.03,60)
	_check(main.motion_snapshot().state=="idle","A movement release during pause must settle to idle when gameplay resumes")

func _test_action_exclusion_and_cooldown() -> void:
	_fixture()
	main.attack()
	var before: float=game.energy
	_action("dash")
	_check(main.dash_timer<=0 and is_equal_approx(game.energy,before), "Sword attack must reject dash without spending dash energy")
	_fixture()
	_action("dash")
	_simulate(0.35,60)
	before=game.energy
	_action("dash")
	_check(main.dash_timer<=0 and is_equal_approx(game.energy,before), "Dash cooldown must prevent repeated bursts after motion finishes")
	_simulate(0.36,60)
	_action("dash")
	_check(main.dash_timer>0 and game.energy<before, "Dash must become available again after the cooldown")
	_fixture()
	main.show_pause()
	before=game.energy
	_action("dash")
	_check(main.dash_timer<=0 and is_equal_approx(game.energy,before), "Menus must not consume dash input or energy")
	main.ui.close()

func _test_directional_clip_coverage() -> void:
	if not ResourceLoader.exists("res://scripts/actor_motion_catalog.gd"):
		_check(false, "Eight-direction motion catalog is missing")
		return
	var catalog: Script=load("res://scripts/actor_motion_catalog.gd")
	var coverage: Dictionary={}
	for id: String in ["hero","rony","clovis"]:
		var states: Array=["idle","walk","run","dash","swing","pour"] if id=="hero" else ["idle","walk"]
		coverage[id]={}
		for state: String in states:
			var clip_assets: Dictionary={}
			var directions_found:=0
			for direction: String in ["down","down_right","right","up_right","up","up_left","left","down_left"]:
				var sample: Dictionary=catalog.sample(id,state,direction,0.0)
				var exists: bool=not sample.is_empty() and sample.get("state","")==state and sample.get("direction","")==direction
				_check(exists,"Missing authored %s/%s/%s clip; idle/cardinal fallback is not eight-way animation" % [id,state,direction])
				if not exists: continue
				directions_found+=1
				clip_assets[str(sample.path)+str(sample.rect)]=true
				_check(int(sample.frame_count)>=6 if state in ["walk","run"] else int(sample.frame_count)>=1,"Locomotion needs a complete alternating stride: %s/%s" % [id,direction])
				var start_scale: float=sample.scale_height
				var start_size: Vector2=sample.rect.size
				for phase: float in [0.25,0.5,0.75,0.9999]:
					var later: Dictionary=catalog.sample(id,state,direction,phase)
					_check(is_equal_approx(float(later.scale_height),start_scale) and later.rect.size==start_size,"Animation changes body scale/canvas mid-cycle: %s/%s/%s" % [id,state,direction])
			coverage[id][state]={"authored_directions":directions_found,"distinct_asset_regions":clip_assets.size()}
			_check(clip_assets.size()==8,"Eight facing directions must use their own authored poses: %s/%s" % [id,state])
	measurements["authored_clip_coverage"]=coverage

func _test_npc_approach_and_pause() -> void:
	_release_movement()
	main.ui.close()
	main.set_region("marsh",Vector2(300,300),false)
	game.minutes=720 # Lunch starts a real daily route, instead of a 24-second patrol loop.
	main.enemies.clear()
	var moved:=false
	# Select a moment in the real daily patrol. Collision remains enabled; a
	# resident should never animate walking merely because it has a destination.
	for second in range(24):
		main.elapsed=float(second)
		main.update_npcs(0.1)
		if bool(main.npc_states.get("rony",{}).get("moving",false)):
			moved=true
			break
	_check(moved,"Rony's real patrol never finds a traversable walking segment")
	if not moved: return
	var state: Dictionary=main.npc_states.rony
	_check(float(state.time)>0 and float(state.distance)>0,"A moving NPC must advance animation from actual distance")
	main.show_pause()
	var paused_state: Dictionary=state.duplicate(true)
	_simulate(0.8,60)
	_check(state.pos==paused_state.pos and is_equal_approx(float(state.time),float(paused_state.time)),"Pause must freeze NPC position and animation phase")
	main.ui.close()
	main.hero=Vector2(state.pos)+Vector2(0,48)
	var stop_position: Vector2=state.pos
	main.update_npcs(0.1)
	_check(not state.moving and state.pos==stop_position and is_zero_approx(float(state.time)),"Approaching Rony must select idle rather than freeze the current stride")
	_check(Vector2(state.facing).dot(Vector2.DOWN)>0.99,"A resting NPC should acknowledge the nearby player's direction")

func _test_equipment_action_invariance() -> void:
	var damages: Array[float]=[]
	var reference_phase := -1.0
	for tier in range(4):
		var baseline_damage := 0.0
		for mutate_during_swing: bool in [false,true]:
			_fixture()
			game.equipment=tier
			main.tool=4
			var target := {"id":"motion:target","kind":"slime","pos":main.hero+Vector2(32,0),"hp":100.0,"max_hp":100.0,"hurt":0.0}
			# A stationary target in the fixture removes AI movement from the
			# comparison; attack range, line of sight and damage remain real.
			main.enemies=[target]
			_move(Vector2.RIGHT)
			var start: Vector2=main.hero
			_action("use_tool")
			_simulate(0.1,60)
			var before: Dictionary=main.motion_snapshot()
			_check(main.hero==start,"Planted sword action must not slide while movement is held")
			_check(is_equal_approx(float(target.hp),100.0),"Sword damage was applied before the authored contact moment")
			_check(before.state=="swing" and before.equipment_tier==tier,"Swing uses the wrong equipment layer or state")
			if reference_phase<0: reference_phase=before.phase
			_check(is_equal_approx(float(before.phase),reference_phase),"Changing equipment tier changed the body action or its timing")
			if mutate_during_swing: game.equipment=3-tier
			_release_movement()
			_simulate(0.05,60)
			var damage: float=100.0-float(target.hp)
			_check(damage>0.0,"Sword contact did not affect the target after the impact moment")
			if mutate_during_swing:
				_check(is_equal_approx(damage,baseline_damage),"Mid-action equipment change altered damage after its visual tier was captured")
				_check(main.motion_snapshot().equipment_tier==tier,"Mid-action equipment change swapped the held visual before recovery")
			else:
				baseline_damage=damage
				damages.append(damage)
			_simulate(0.25,60)
			_check(is_equal_approx(float(target.hp),100.0-damage),"A single swing applied its contact more than once")
			_check(main.motion_snapshot().state=="idle","Sword recovery failed to return to neutral idle")
	for tier in range(1,4):
		_check(damages[tier]>damages[tier-1],"Upgraded equipment must keep its progression benefit despite sharing the body animation")
	measurements["sword_damage_by_tier"]=damages

func _test_watering_contact_and_cancel() -> void:
	for direction: Vector2 in directions:
		_fixture()
		main.hero=Vector2(624,656)
		main.facing=direction
		main.tool=2
		var cell:=Vector2i((main.hero+direction*25)/32)
		var key:="%d,%d" % [cell.x,cell.y]
		game.plots[key]={"tilled":true,"planted":true,"watered":false,"age":0}
		_action("use_tool")
		var snapshot: Dictionary=main.motion_snapshot()
		_check(snapshot.state=="pour" and Vector2(snapshot.vector).dot(direction)>0.99,"Watering must select its own reach action and preserve the requested orientation")
		_check(main.tool_action_target.is_equal_approx(main.hero+direction*25) and main.active_work_intent.cell==cell,"Water keeps Q25 in the selected cell without snapping to its center")
		_simulate(0.1,60)
		_check(not game.plots[key].watered,"Watering changed the plot before contact")
		main.show_pause()
		_simulate(0.5,60)
		_check(not game.plots[key].watered,"Paused watering delivered its contact while the pose was frozen")
		main.ui.close()
		_simulate(0.12,60)
		_check(game.plots[key].watered,"Watering contact did not affect the selected plot")
		_simulate(0.25,60)
		_check(main.motion_snapshot().state=="idle","Watering recovery failed to return to neutral idle")
	_fixture()
	main.hero=Vector2(624,656)
	main.facing=Vector2.DOWN
	main.tool=2
	game.plots["19,21"]={"tilled":true,"planted":true,"watered":false,"age":0}
	_action("use_tool")
	_simulate(0.1,60)
	main.set_region("town",Vector2(96,544),false)
	_simulate(0.5,60)
	_check(not game.plots["19,21"].watered,"A map transfer must cancel pending watering instead of applying it in another scene")

func _test_field_tool_states() -> void:
	var normal_active := net_fixture.ready(main)
	_check(normal_active,"Pinned normal net and rod are both active")
	for index in range(directions.size() if normal_active else 0):
		var direction: Vector2=directions[index]
		_fixture()
		main.facing=direction
		main.tool=6
		var bug_id:="motion:bug:"+str(index)
		game.removed.erase(bug_id)
		var view: String = main.actor_direction(direction)
		var bug := net_fixture.aimed(main, bug_id, view, NetFixture.contact_step(1.0/60.0))
		main.world.bugs=[bug]
		_action("use_tool")
		_check(not game.removed.has(bug_id) and main.net_pending,"Net windup must wait for the sweep contact without introducing a minigame")
		_check(main.motion_snapshot().state=="swing","Net must animate the arm instead of leaving the body idle")
		var start: Vector2=main.hero
		_move(-direction)
		_simulate(0.1,60)
		_check(main.hero==start and Vector2(main.motion_snapshot().vector).dot(direction)>0.99,"Net swing must keep its planted body and committed direction")
		var before: float=game.energy
		_check(not main.begin_dash() and is_equal_approx(game.energy,before),"Net swing must exclude dash without charging it")
		var future_point := NetFixture.future(main, bug, NetFixture.contact_step(1.0/60.0) - 0.1)
		_check(net_fixture.intersects(view, main.hero, future_point) and main.world.has_line_of_sight(main.hero, future_point),"Moving insect is in the signed opening at contact in "+view)
		_simulate(0.07,60)
		_check(game.removed.has(bug_id) and not main.net_pending,"Net must capture exactly at the committed sweep contact")
		main.world.region="lake"
		main.world.decks.clear()
		var pond_center: Vector2=main.hero+direction*96
		main.world.water_polygon=PackedVector2Array([pond_center+Vector2(-24,-24),pond_center+Vector2(24,-24),pond_center+Vector2(24,24),pond_center+Vector2(-24,24)])
		main.start_fishing()
		_check(main.fishing==null,"Rod must not begin while the net is committed")
		main.show_pause()
		var before_phase: float=main.motion_snapshot().phase
		_simulate(0.5,60)
		_check(is_equal_approx(float(main.motion_snapshot().phase),before_phase),"Pause must freeze the net arm phase")
		main.ui.close()
		_release_movement()
		_simulate(0.3,60)
		_check(main.motion_snapshot().state=="idle","Net recovery must return to neutral idle")
	if normal_active: _test_old_net_cone()
	for direction: Vector2 in directions:
		_fixture()
		main.world.region="lake"
		main.world.decks.clear()
		main.facing=direction
		main.tool=5
		var water_center: Vector2=main.hero+direction*96
		# A small reachable pond isolates all eight casting orientations. The
		# production shoreline and line-of-sight checks still select the bobber.
		main.world.water_polygon=PackedVector2Array([water_center+Vector2(-24,-24),water_center+Vector2(24,-24),water_center+Vector2(24,24),water_center+Vector2(-24,24)])
		_action("use_tool")
		_check(main.fishing!=null,"Rod fixture failed to cast into reachable water")
		if main.fishing==null: continue
		_check(main.motion_snapshot().state=="pour" and Vector2(main.motion_snapshot().vector).dot(direction)>0.99,"Rod must use its authored low reach in the casting direction")
		var start: Vector2=main.hero
		_move(-direction)
		_simulate(0.6,60)
		_check(main.hero==start and main.fishing!=null,"Fishing must hold the player at the shore")
		var snapshot: Dictionary=main.motion_snapshot()
		_simulate(0.15,60)
		_check(is_equal_approx(float(main.motion_snapshot().phase),float(snapshot.phase)),"Waiting with a rod must hold its reach pose rather than swing repeatedly")
		var before: float=game.energy
		_check(not main.swing_net() and not main.begin_dash() and is_equal_approx(game.energy,before),"Fishing must exclude net and dash without extra energy cost")
		_release_movement()
		main.cancel_fishing()
		_simulate(0.03,60)
		_check(main.fishing==null and main.motion_snapshot().state=="idle","Cancelling the rod must clear the held pose and return to idle")

func _test_old_net_cone() -> void:
	var result: Array[Dictionary] = []
	var delay := NetFixture.contact_step(1.0/60.0)
	for direction: Vector2 in directions:
		var view: String = main.actor_direction(direction)
		var cases: Array[Dictionary] = [{"phase":0.0,"source":"former_cone","hit":false}]
		if view in ["up_left", "up_right"]:
			cases.append({"phase":PI/2.0,"source":"former_cone","hit":false})
			cases.append({"phase":0.0,"source":"rear_opening","hit":true})
		for case: Dictionary in cases:
			_fixture()
			main.facing = direction
			main.tool = 6
			var id := "motion:net_retake:%s:%s:%s"%[view,str(case.source),str(case.phase)]
			var should_hit: bool = case.hit
			var bug: Dictionary
			if should_hit:
				bug = net_fixture.aimed(main, id, view, delay)
			else:
				bug = {"id":id,"kind":"butterfly","pos":main.hero + direction*40 - Vector2(0,9),"phase":case.phase}
			main.world.bugs = [bug]
			var point := NetFixture.future(main, bug, delay)
			var category: String = main.bug_species(bug).category
			var before: int = game.count(category)
			var energy: float = game.energy
			game.action_rest = 10.0
			_check(main.world.has_line_of_sight(main.hero, point),"Fixture remains unobstructed in "+view)
			if not should_hit:
				_check(NetFixture.in_legacy_cone(main.hero, direction, point),"Former point still exercises the old cone in "+view)
			_check(net_fixture.intersects(view, main.hero, point)==should_hit,"Moving target matches its independently signed aperture condition in "+view)
			_action("use_tool")
			_check(main.net_pending and not game.removed.has(id),"Every target still allows a windup in "+view)
			_simulate(delay,60)
			if main.net_pending:
				_simulate(0.001,60)
			_check(not main.net_pending and game.removed.has(id)==should_hit,"Actual contact matches the signed opening in "+view)
			var received: int = game.count(category) - before
			var cost: float = energy - game.energy
			_check(received==(1 if should_hit else 0) and is_equal_approx(cost,3.0 if should_hit else 0.0),"Contact preserves the one-hit transaction in "+view)
			result.append({"view":view,"phase":case.phase,"source":case.source,"expected_capture":should_hit,"captured":game.removed.has(id),"point":[point.x,point.y],"energy_cost":cost,"items":received})
	measurements.net_old_cone = result
