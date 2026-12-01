extends SceneTree
## Resume the diagnosed floor through Continue. Combat uses only real keyboard events.

const Driver = preload("res://tests/real_input_driver.gd")
const Bridge = preload("res://tests/sword_private_regression_fixture01.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const FIXTURE := "res://docs/evidence/e1_campaign_sword_floor2_20261112/resume_fixture01.json"
const FIXTURE_SHA := "9eb8fb7354aeda5153a52e79b4636daa9840579d8b1ae919ccf0d9d389dcfb4e"
const BRIDGE_SHA := "b8c6687351bdef1e5353c86117293c3de4f5068e17f6e2b5d0c24172f8dd9fd7"
const DT := 1.0/60.0
const WALK_STEP := 112.0*DT
const CELL := 8
const MIN_MARGIN := 0.75
const DIRECTIONS := [Vector2.LEFT,Vector2.DOWN,Vector2.RIGHT,Vector2.UP,
	Vector2(-1,1),Vector2(1,1),Vector2(-1,-1),Vector2(1,-1)]

var main: Node
var game: Node
var driver: RefCounted
var original: Dictionary = {}
var output := ""
var isolated := ""
var capture := false
var focus_lost := false
var failures: Array[String] = []
var checks := 0
var floor_namespace := ""
var starting_ids: Array[String] = []
var attacks: Array[Dictionary] = []
var frames: Array[Dictionary] = []
var navigation := AStarGrid2D.new()
var macro_waypoint := Vector2.INF
var macro_target := Vector2.INF
var macro_id := ""
var recorded_steps: Array[Dictionary] = []
var battle: Dictionary = {}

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
		if arg=="--capture" and not capture:
			capture=true
		elif arg.begins_with("--evidence-root=") and output.is_empty():
			output=arg.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if not output.begins_with("res://test-results/") or ".." in output or output.contains(char(92)) or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if (capture and DisplayServer.get_name()=="headless") or DirAccess.make_dir_recursive_absolute(output)!=OK:
		quit(2)
		return
	if await setup():
		await fight()
	await finish()

func setup() -> bool:
	if not check(FileAccess.get_sha256(FIXTURE)==FIXTURE_SHA and
		FileAccess.get_sha256("res://tests/sword_private_regression_fixture01.gd")==BRIDGE_SHA,"Exact failed-campaign checkpoint and controller fixture"):
		return false
	var payload: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not check(payload.schema=="lv_sword_campaign_floor2_resume_fixture01" and payload.generated_floor==2,
		"Save5 checkpoint is the diagnosed floor"):
		return false
	game=root.get_node("Game")
	if not check(str(game.save_override).is_empty(),"Exclusive private save slot"):
		return false
	original=game.pack().duplicate(true)
	isolated="user://sword_floor2_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	if not check(DirAccess.make_dir_recursive_absolute(isolated)==OK,"Create private progress directory"):
		isolated=""
		return false
	game.save_override=isolated+"/state.json"
	if not check(game.unpack(payload.state),"Native Save5 accepts the original post-defeat state"):
		return false
	var generated: Dictionary = game.prepare_dungeon_floor(2,false)
	if not check(generated.valid and generated["namespace"]==payload.floor_namespace,"Native generation reopens the same recorded floor"):
		return false
	floor_namespace=generated["namespace"]
	var floor_record: Dictionary = game.dungeon_state.instances[floor_namespace]
	if not check(floor_record.layout_digest==payload.layout_digest and floor_record.removed.keys()==payload.initial_removed,
		"Same mine layout and original removals"):
		return false
	game.region="mine"
	game.flags["current_floor"]=2
	game.flags["endless_run"]=false
	game.player_pos=(Vector2(generated.data.spawn)+Vector2(.5,.5))*32.0
	if not check(game.save_game(),"Write only the derived isolated Continue slot"):
		return false
	main=Bridge.new_main()
	if not check(main!=null,"Exact diagnostic Main loads privately"):
		return false
	root.add_child(main)
	main.set_process(false)
	if not check(Bridge.select_sword(main),"Original signed eight-view sword loaded through its reader"):
		return false
	driver=Driver.new(main,DT)
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	root.title="Lunavale | aproximação real no piso 2"
	if main.music!=null:
		main.music.set_volume(0)
	if capture and not await focused_window():
		return false
	if not check(await driver.activate_button("Continuar"),"Open the actual isolated Continue entry"):
		return false
	if not check(main.started and not main.ui.modal and main.world.region=="mine" and main.world.floor_index==2
		and main.world.walkable(main.hero) and game.current_dungeon_namespace()==floor_namespace
		and game.quest_index==5 and game.equipment==0,"Resume the same native floor at valid feet with the starter sword"):
		return false
	for enemy: Dictionary in main.enemies:
		starting_ids.append(str(enemy.id))
	if not check(starting_ids.size()==2 and not starting_ids.has("enemy:3:2:false:0")
		and main.enemies.all(func(enemy: Dictionary) -> bool: return enemy.kind=="slime"),"The remaining generated floor-2 slimes are intact"):
		return false
	await driver.tap_key(KEY_5)
	if not check(main.tool==4,"Select sword via actual hotkey"):
		return false
	prepare_navigation()
	if capture:
		await photo("floor2_resume")
	return failures.is_empty()

func focused_window() -> bool:
	var steady := 0
	for i: int in range(120):
		if i%30==0:
			DisplayServer.window_move_to_foreground()
			root.grab_focus()
		await process_frame
		steady=steady+1 if DisplayServer.window_is_focused() else 0
		if steady>=8:
			root.focus_exited.connect(func(): focus_lost=true)
			return true
	return check(false,"Focused actual viewport unavailable")

func prepare_navigation() -> void:
	navigation.region=Rect2i(Vector2i.ZERO,Vector2i(main.world.bounds/float(CELL)))
	navigation.cell_size=Vector2.ONE*CELL
	navigation.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	navigation.update()
	for y: int in range(navigation.region.size.y):
		for x: int in range(navigation.region.size.x):
			var pos := Vector2(x,y)*CELL
			navigation.set_point_solid(Vector2i(x,y),not main.world.walkable(pos) or portal_at(pos))

func portal_at(point: Vector2, allow_leaving: bool = false) -> bool:
	for portal: Dictionary in main.world.portals:
		if portal.get("kind","")!="dungeon":
			continue
		var trigger: Rect2 = portal.trigger
		if not trigger.has_point(point):
			continue
		if allow_leaving and main.portal_latches.has(str(portal.id)) and trigger.has_point(main.hero):
			continue
		return true
	return false

func predicted_step(feet: Vector2, direction: Vector2) -> Vector2:
	var next: Vector2 = main.world.move_actor(feet,direction.normalized()*WALK_STEP)
	return Vector2.INF if portal_at(next,true) else next

func reach_margin(enemy: Dictionary, feet: Vector2, facing: Vector2) -> float:
	var target: Vector2 = enemy.pos
	if facing.dot(feet.direction_to(target))<.70:
		return -INF
	var view: String = main.actor_direction(facing)
	var family: RefCounted = main._sword_family
	var geometry: Dictionary = family.evaluate(family.capture(view,game.equipment),feet,str(enemy.kind),target)
	if not geometry.valid:
		return -INF
	var margin: float = float(geometry.radius)-sqrt(float(geometry.distance_squared))
	return margin if margin>=MIN_MARGIN and main.world.has_line_of_sight(feet,target) else -INF

func local_contact_step(enemy: Dictionary) -> Vector2:
	var feet: Vector2 = main.hero
	var best := Vector2.ZERO
	var best_margin := MIN_MARGIN-.001
	for direction: Vector2 in DIRECTIONS:
		var next := predicted_step(feet,direction)
		if not next.is_finite() or next.is_equal_approx(feet):
			continue
		var margin := reach_margin(enemy,next,direction.normalized())
		if margin>best_margin:
			best_margin=margin
			best=direction
	if best!=Vector2.ZERO:
		return best
	# A short sidestep followed by one direction-setting input, at native step size.
	for distance: int in range(1,7):
		for lead: Vector2 in DIRECTIONS:
			var staging := feet
			for i: int in range(distance):
				var next := predicted_step(staging,lead)
				if not next.is_finite() or next.is_equal_approx(staging):
					staging=Vector2.INF
					break
				staging=next
			if not staging.is_finite():
				continue
			for final_step: Vector2 in DIRECTIONS:
				var finish_feet := predicted_step(staging,final_step)
				if finish_feet.is_finite() and not finish_feet.is_equal_approx(staging) and reach_margin(enemy,finish_feet,final_step.normalized())>=MIN_MARGIN:
					return lead
	return Vector2.ZERO

func next_macro_waypoint(enemy: Dictionary) -> Vector2:
	var origin: Vector2 = main.hero
	var rounded := Vector2i((origin/CELL).round())
	var start := Vector2i(-1,-1)
	var best_start := INF
	for y: int in range(-2,3):
		for x: int in range(-2,3):
			var cell := rounded+Vector2i(x,y)
			if not navigation.is_in_boundsv(cell) or navigation.is_point_solid(cell):
				continue
			var point := Vector2(cell)*CELL
			var distance := origin.distance_squared_to(point)
			if distance<best_start and main.world.has_line_of_sight(origin,point):
				best_start=distance
				start=cell
	if start.x<0:
		return Vector2.INF
	var target := Vector2i((Vector2(enemy.pos)/CELL).round())
	var destinations: Array[Dictionary] = []
	for y: int in range(-7,8):
		for x: int in range(-7,8):
			var cell := target+Vector2i(x,y)
			if not navigation.is_in_boundsv(cell) or navigation.is_point_solid(cell):
				continue
			var point := Vector2(cell)*CELL
			for direction: Vector2 in DIRECTIONS:
				var aimed := direction.normalized()
				var predecessor := point-aimed*WALK_STEP
				if not main.world.walkable(predecessor) or portal_at(predecessor):
					continue
				var finish_feet := predicted_step(predecessor,aimed)
				if finish_feet.is_equal_approx(point) and reach_margin(enemy,point,aimed)>=MIN_MARGIN:
					destinations.append({"cell":cell,"distance":origin.distance_squared_to(point)})
					break
	destinations.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.distance<b.distance)
	for i: int in range(mini(24,destinations.size())):
		var route: PackedVector2Array = navigation.get_point_path(start,destinations[i].cell)
		if not route.is_empty():
			return route[1] if route.size()>1 and origin.distance_to(route[0])<=3.0 else route[0]
	return Vector2.INF

func legal_steer(desired: Vector2) -> Vector2:
	if not desired.is_finite() or desired.length_squared()<.01:
		return Vector2.ZERO
	var feet: Vector2 = main.hero
	var best := Vector2.ZERO
	var best_score := .05
	for direction: Vector2 in DIRECTIONS:
		var next := predicted_step(feet,direction)
		if not next.is_finite() or next.is_equal_approx(feet):
			continue
		var score := feet.direction_to(next).dot(desired.normalized())
		if score>best_score:
			best=direction
			best_score=score
	return best

func approach_direction(enemy: Dictionary, tick: int) -> Vector2:
	var feet: Vector2 = main.hero
	var target: Vector2 = enemy.pos
	if feet.distance_to(target)<=62.0:
		var local := local_contact_step(enemy)
		if local!=Vector2.ZERO:
			return local
	if tick%8==0 or macro_id!=str(enemy.id) or not macro_waypoint.is_finite() or feet.distance_to(macro_waypoint)<=3.0 or target.distance_to(macro_target)>=8.0:
		macro_waypoint=next_macro_waypoint(enemy)
		macro_id=str(enemy.id)
		macro_target=target
	var planned := legal_steer(macro_waypoint-feet)
	if planned!=Vector2.ZERO:
		return planned
	if feet.distance_to(target)>54.0:
		return legal_steer(target-feet)
	# Leave the enemy's 25px standstill range when a nearby wall blocks the stance.
	return legal_steer(feet-target)

func snapshot_geometry(enemy: Dictionary, profile: Dictionary) -> Dictionary:
	var family: RefCounted = main._sword_family
	var feet: Vector2 = main.hero
	var target: Vector2 = enemy.pos
	var geometry: Dictionary = family.evaluate(profile,feet,str(enemy.kind),target)
	return {"id":str(enemy.id),"kind":str(enemy.kind),"hero":[feet.x,feet.y],"enemy":[target.x,target.y],
		"hp":enemy.hp,"profile":profile,"geometry":geometry,"LOS":main.world.has_line_of_sight(feet,target)}

func fight() -> void:
	var before_receipts: Dictionary = game.reward_receipts.duplicate(true)
	var before_copper: int = game.count("copper")
	var before_money: int = game.money
	var before_xp: int = game.skills.combat
	var idle_ticks := 0
	var hit_count := 0
	var moved_count := 0
	for tick: int in range(3600):
		if main.enemies.is_empty():
			break
		if not check(main.world.region=="mine" and main.world.floor_index==2 and not main.ui.modal,"Stay alive on the same floor "+str(tick)):
			return
		var enemy: Dictionary = main.enemies[0]
		for candidate: Dictionary in main.enemies:
			if main.hero.distance_squared_to(candidate.pos)<main.hero.distance_squared_to(enemy.pos):
				enemy=candidate
		var input_direction := Vector2.ZERO
		if main.attack_timer<=0.0:
			var facing: Vector2 = main.facing
			if game.energy>=5.0 and reach_margin(enemy,main.hero,facing)>=MIN_MARGIN:
				driver.release_all()
				var view: String = main.actor_direction(facing)
				var profile: Dictionary = main._sword_family.capture(view,game.equipment)
				var windup := snapshot_geometry(enemy,profile)
				var energy: float = game.energy
				await driver.tap_key(KEY_SPACE)
				if not check(main.sword_pending and main._sword_action.profile==profile and game.energy==energy-5.0,
					"One actual key press commits one paid signed gesture"):
					return
				attacks.append({"tick":tick,"windup":windup,"energy_before":energy,"energy_after":game.energy,"contact":[]})
			else:
				input_direction=approach_direction(enemy,tick)
		driver.steer(input_direction)
		var before: Vector2 = main.hero
		var due: bool = main.sword_pending and main.attack_timer-DT<=.22
		var admitted := 0
		var expected: Dictionary = {}
		if due:
			for live: Dictionary in main.enemies:
				var row := snapshot_geometry(live,main._sword_action.profile)
				row["admitted"]=bool(row.geometry.hit) and bool(row.LOS)
				expected[row.id]=row
				admitted+=int(row.admitted)
			if capture and attacks.size()==1:
				await photo("floor2_first_before_contact")
		driver.step()
		if main.hero.distance_squared_to(before)>.001:
			moved_count+=1
			idle_ticks=0
			if recorded_steps.size()<160 or before.distance_to(enemy.pos)<36.0 and recorded_steps.size()<300:
				recorded_steps.append({"tick":tick,"input":input_direction,"before":before,"after":main.hero,"facing":main.facing,"enemy":enemy.pos})
		else:
			idle_ticks+=1
		if due:
			if not check(not main.sword_pending and main._sword_action.consumed and main._sword_action.marks.size()==admitted,
				"Actual signed crossing consumes one token and matches the live oracle"):
				return
			var remaining: Dictionary = {}
			for live: Dictionary in main.enemies:
				remaining[str(live.id)]=live
			for id: String in expected:
				var row: Dictionary = expected[id]
				var hp: float = float(row.hp)-main.action_damage if row.admitted else float(row.hp)
				if hp>0:
					check(remaining.has(id) and float(remaining[id].hp)==hp,"Native HP delta agrees for "+id)
				else:
					check(not remaining.has(id) and game.reward_receipts.has("combat:"+floor_namespace+":"+id),"Native kill and reward agree for "+id)
			attacks.back()["contact"]=expected.values()
			attacks.back()["admitted"]=admitted
			hit_count+=admitted
			if admitted>0:
				idle_ticks=0
			if capture and attacks.size()==1:
				await photo("floor2_first_after_contact")
		if not failures.is_empty():
			return
		if idle_ticks>=360:
			check(false,"No legitimate stance reached within six seconds at "+str(main.hero)+" toward "+str(enemy.pos))
			return
		if tick%120==0:
			await process_frame
	driver.release_all()
	battle={"hit_count":hit_count,"paid":attacks.size(),"moved_input_ticks":moved_count,"remaining":main.enemies.size(),
		"copper_delta":game.count("copper")-before_copper,"money_delta":game.money-before_money,"xp_delta":game.skills.combat-before_xp,
		"new_receipts":game.reward_receipts.size()-before_receipts.size(),"HP":game.hp}
	check(main.enemies.is_empty() and hit_count>0 and moved_count>0,"Both original generated enemies defeated through actual inputs")
	check(attacks.size()<=12 and hit_count>=attacks.size()-2,"Bounded real swings with at most two misses against moving enemies")
	check(game.reward_receipts.size()==before_receipts.size()+starting_ids.size()
		and game.count("copper")==before_copper+starting_ids.size() and game.money==before_money+5*starting_ids.size()
		and game.skills.combat==before_xp+10*starting_ids.size(),"Exact two unique native rewards")
	if capture and failures.is_empty():
		await photo("floor2_cleared")

func photo(stage: String) -> void:
	main.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	if not check(not focus_lost and DisplayServer.window_is_focused(),stage+" focused"):
		return
	var path := output+"/"+stage+".png"
	var image: Image = root.get_texture().get_image()
	if check(image.get_size()==Vector2i(960,540) and image.save_png(path)==OK,stage+" actual original"):
		frames.append({"stage":stage,"path":path,"sha256":FileAccess.get_sha256(path),"hero":main.hero,"attack_timer":main.attack_timer})

func finish() -> void:
	var input_events := 0
	if driver!=null:
		input_events=driver.event_count
		driver.release_all()
		for failure: String in driver.failures:
			check(false,failure)
		driver.main=null
		driver.tree=null
		driver=null
	if is_instance_valid(main):
		var teardown: Dictionary = await Shutdown.shutdown(self,main)
		check(teardown.released,"Private scene and audio released")
		main=null
	var restored := false
	if not isolated.is_empty():
		restored=game.unpack(original)
		game.save_override=""
		for name: String in DirAccess.get_files_at(isolated):
			check(DirAccess.remove_absolute(isolated+"/"+name)==OK,"Remove only owned save files")
		check(DirAccess.remove_absolute(isolated)==OK and restored,"Original in-memory save restored")
	var report := {"schema":"lv_sword_campaign_floor2_native01","passed":failures.is_empty(),"checks":checks,"failures":failures,
		"fixture_sha256":FIXTURE_SHA,"candidate_sha256":Bridge.MAIN_SHA,"floor_namespace":floor_namespace,"original_generated_ids":starting_ids,
		"input_events":input_events,"battle":battle,"attacks":attacks,"movement":recorded_steps,"frames":frames,"focus_lost":focus_lost,
		"progress_restored":restored,"normal_publication":false}
	var file := FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file!=null:
		file.store_string(JSON.stringify(report,"\t",true,true))
		file.close()
	print(JSON.stringify({"passed":report.passed,"checks":checks,"failures":failures.size(),"attacks":attacks.size(),"PNG":frames.size()}))
	quit(0 if report.passed else 1)
