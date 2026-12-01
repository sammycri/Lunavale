extends SceneTree
## Bounded real-input approach on ONE untouched native forest instance.
const PILOT_PATH := "res://scripts/review/main_net_east_opening02.gd"
const FREEZE := "res://docs/evidence/e1_net_natural_approach_20261030/source_freeze02.json"
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const MAX_STEPS := 1200 #20simulated seconds at60Hz, not a FPS benchmark.
const MAX_ATTEMPTS := 2
var main: Node
var game: Node
var driver: RefCounted
var output_root := ""
var private_dir := ""
var old_override := ""
var old_pack: Dictionary={}
var owns_progress := false
var before_sources: Dictionary={}
var capture := false
var checks := 0
var failures: Array[String]=[]
var routes: Array[Dictionary]=[]
var attempts: Array[Dictionary]=[]
var trace: Array[Dictionary]=[]
var rows: Array[Dictionary]=[]
var native_forest: Dictionary={}
var initial_bugs: Array=[]
var steps := 0
var focus_lost := false
var focus_armed := false
var focus_ledger: Array[Dictionary]=[]
var caption: Label
var png_count := 0
var arrival: Dictionary={}
var selected_navigation_id := ""
var native_sort_metadata_seen := false
func _initialize() -> void: _run.call_deferred()

func check(ok: bool,label: String) -> bool:
	checks+=1
	if not ok: failures.append(label);push_error(label)
	return ok

func _hashes() -> Dictionary:
	var result: Dictionary = {}
	var freeze: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	for path: String in freeze.pins: result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE)
	return result

func _focus_event(event: String) -> void:
	focus_ledger.append({"event":event,"tick_usec":Time.get_ticks_usec(),"focused":DisplayServer.window_is_focused(),"armed":focus_armed,"started":main.started if is_instance_valid(main) else false})
	if event!="out" or not focus_armed: return
	focus_lost=true
	var file := FileAccess.open(output_root+"/focus_abort01.json",FileAccess.WRITE)
	if file!=null:
		file.store_string(JSON.stringify({"reason":"Focus left after first-game-input epoch was armed; no reset/reacquire/optical acceptance","focus_ledger":focus_ledger,"last_completed_row":rows.back() if not rows.is_empty() else {},"personal_save_accessed":false},"\t",true,true));file.close()
	quit(2)

func _focus_start() -> bool:
	root.focus_entered.connect(func():_focus_event("in"))
	root.focus_exited.connect(func():_focus_event("out"))
	_focus_event("establishing_private_title")
	var stable := 0
	for tick: int in range(120):
		if tick%30==0: DisplayServer.window_move_to_foreground();root.grab_focus()
		await process_frame
		stable=stable+1 if DisplayServer.window_is_focused() else 0
		if stable>=8:
			focus_armed=true;_focus_event("armed_before_first_game_input")
			return check(not main.started,"Stable focused title precedes first game input")
	return check(false,"OS did not grant stable title focus")

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var freeze: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary:quit(2);return
	before_sources=_hashes()
	for path: String in freeze.pins:check(before_sources[path]==str(freeze.pins[path]),"Finite source before "+path)
	if not failures.is_empty():await _finish("setup_failed");return
	game=root.get_node_or_null("Game")
	if not check(game!=null,"Game autoload exists before late Main load"):await _finish("setup_failed");return
	old_pack=game.pack().duplicate(true);old_override=str(game.save_override)
	if not check(old_override.is_empty(),"No competing private save owner"):await _finish("setup_failed");return
	private_dir="user://net_E_natural_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir)==OK,"Fresh private progress namespace"):await _finish("setup_failed");return
	game.save_override=private_dir+"/story.json";owns_progress=true
	var script: Script=load(PILOT_PATH) as Script
	if not check(script!=null and script.can_instantiate(),"Deferred accepted private Net Main compiles"):await _finish("setup_failed");return
	var instance: Variant=script.new()
	if not check(instance is Node2D,"Native presentation instance"):await _finish("setup_failed");return
	main=instance;main.net_review_enabled=true;root.add_child(main);main.set_process(false)
	if not check(main.net_review_source!=null and main.net_review_source.valid,"Accepted17PNG source initialized once"):await _finish("setup_failed");return
	driver=Driver.new(main,1.0/60.0);root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if main.music!=null:main.music.set_volume(0)
	if capture and not await _focus_start():await _finish("setup_failed");return
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		check(false,"Actual title/prologue unavailable: "+str(_buttons()));await _finish("setup_failed");return
	if not check(main.started and not main.ui.modal and game.equipment==0,"Actual fresh story starter0"):await _finish("setup_failed");return
	# The only declared map arrival. No hero/world/bug/clock changes follow.
	main.set_region("forest",Vector2(800,544),false)
	arrival={"requested":[800,544],"native_resolved":[main.hero.x,main.hero.y],"scope":"One declared map arrival, not walking the Farm→Town→Forest campaign route"}
	native_forest=_immutable_world();initial_bugs=main.world.bugs.duplicate(true)
	await driver.tap_key(KEY_7)
	if not check(main.tool==6 and main.world.region=="forest","Actual7 selects net in native forest"):await _finish("setup_failed");return
	var layer:=CanvasLayer.new();layer.layer=20;main.add_child(layer);caption=Label.new();caption.position=Vector2(12,88);layer.add_child(caption)
	await _photo("native_forest_arrival")
	var choice: Dictionary=_choose_navigation_target()
	if choice.is_empty():await _finish("bounded_not_demonstrated");return
	selected_navigation_id=choice.id
	var first_mode: String=choice.mode
	for number: int in range(MAX_ATTEMPTS):
		if steps>MAX_STEPS-30:break
		var mode: String=first_mode if number==0 else "mouth"
		var relative: Vector2=Vector2(24,0) if mode=="near24" else Vector2(58.75,-94.0/7.0)
		var reached: bool=await _approach(selected_navigation_id,relative)
		if not reached:break
		await _photo("positioned_"+mode)
		var result: Dictionary=await _attempt(number+1,mode)
		attempts.append(result)
		if not failures.is_empty():await _finish("invariant_failed");return
		if result.get("captured",false):
			check(_immutable_world()==native_forest,"Untouched native forest geometry/bug bases/phases after actual capture")
			await _finish("completed");return
	check(_immutable_world()==native_forest,"Native forest remains intact on bounded unsuccessful approach")
	await _finish("bounded_not_demonstrated")

func _buttons() -> Array[String]:
	var result: Array[String]=[]
	if is_instance_valid(main) and is_instance_valid(main.ui.panel):
		for button: Button in main.ui.panel.find_children("*","Button",true,false):
			if button.is_visible_in_tree():result.append(button.text)
	return result

func _immutable_world() -> Dictionary:
	var props: Array=main.world.props.duplicate(true)
	var indexed:=0
	var correct_indices:=true
	for index: int in range(props.size()):
		var prop: Dictionary=props[index]
		prop.erase("occlusion_alpha") #Native visibility fade, never physics.
		# Main0355 shallow drawing list writes this native sort-only cache.
		# Probe01 proved exactly29 index additions; retain type/order checks.
		if prop.has("stable_index"):
			indexed+=1
			if not prop.stable_index is int or prop.stable_index!=index:correct_indices=false
		prop.erase("stable_index") #COPY only; native world marker remains intact.
	check(correct_indices,"Native renderer stable_index is integer and equals original prop array index")
	check(indexed==0 or indexed==props.size(),"Native renderer sort metadata is wholly absent or complete")
	if indexed>0:native_sort_metadata_seen=true
	check(not native_sort_metadata_seen or indexed==props.size(),"Native sort metadata cannot disappear after first observed draw")
	return {"region":main.world.region,"props":props,"obstacles":main.world.obstacles.duplicate(true),"resources":main.world.resources.duplicate(true),"bugs":main.world.bugs.duplicate(true),"water":main.world.water_polygon.duplicate(),"exits":main.world.exits.duplicate(true),"portals":main.world.portals.duplicate(true)}

func _bug(id: String) -> Dictionary:
	for bug: Dictionary in main.world.bugs:
		if str(bug.id)==id:return bug
	return {}

func _exit_at(point: Vector2) -> bool:
	for route: Dictionary in main.world.exits:
		if route.get("trigger") is Rect2 and route.trigger.has_point(point):return true
	for portal: Dictionary in main.world.portals:
		if portal.get("trigger") is Rect2 and portal.trigger.has_point(point):return true
	return false

func _path(goal: Vector2) -> PackedVector2Array:
	if not main.world.walkable(goal) or _exit_at(goal):return PackedVector2Array()
	driver._prepare_nav()
	var from: Vector2i=driver._grid_near(main.hero)
	var to: Vector2i=driver._grid_near(goal)
	if from.x<0 or to.x<0:return PackedVector2Array()
	var path: PackedVector2Array=driver.nav.get_point_path(from,to)
	if not path.is_empty():path.append(goal)
	return path

func _choose_navigation_target() -> Dictionary:
	var options: Array[Dictionary]=[]
	for mode: String in ["near24","mouth"]:
		for bug: Dictionary in main.world.bugs:
			if game.removed.has(bug.id):continue
			var at: Vector2=main.bug_position(bug)
			var relative: Vector2=Vector2(24,0) if mode=="near24" else Vector2(58.75,-94.0/7.0)
			var goal: Vector2=at-relative
			var path: PackedVector2Array=_path(goal)
			var distance:=0.0
			var previous: Vector2=main.hero
			for point: Vector2 in path:distance+=previous.distance_to(point);previous=point
			var accepted: bool=not path.is_empty() and main.world.has_line_of_sight(goal,at) and distance/112.0<12.0
			routes.append({"event":"initial_candidate","id":str(bug.id),"mode":mode,"observed":[at.x,at.y],"goal":[goal.x,goal.y],"path_points":path.size(),"estimated_path_length":distance,"accepted_for_navigation":accepted,"refusal":"blocked/no_path/exit/LOS/over12s" if not accepted else ""})
			if accepted:options.append({"id":str(bug.id),"mode":mode,"length":distance})
		if not options.is_empty():break #Near miss is optional, never manufacture it.
	if options.is_empty():return {}
	options.sort_custom(func(a: Dictionary,b: Dictionary):return float(a.length)<float(b.length))
	return options[0].duplicate(true)

func _tick() -> bool:
	if steps>=MAX_STEPS:return false
	if main.world.region!="forest" or main.ui.modal or not main.started:return false
	driver.step();steps+=1
	if steps%6==0:trace.append({"step":steps,"simulated_seconds":steps/60.0,"native_elapsed":main.elapsed,"hero":[main.hero.x,main.hero.y],"facing":[main.facing.x,main.facing.y],"net_timer":main.net_timer,"pending":main.net_pending,"energy":game.energy})
	return true

func _approach(id: String,relative: Vector2) -> bool:
	var stalled:=0
	while steps<MAX_STEPS-30:
		var bug: Dictionary=_bug(id)
		if bug.is_empty() or game.removed.has(id):return false
		var at: Vector2=main.bug_position(bug)
		var goal: Vector2=at-relative
		if main.hero.distance_to(goal)<=3.0:
			var endpoint: Vector2=main.hero+Vector2.RIGHT*112.0*driver.dt
			if not main.world.walkable(endpoint) or _exit_at(endpoint):
				routes.append({"event":"face_E_refused","goal":goal,"hero":main.hero});return false
			driver.steer(Vector2.RIGHT)
			var advanced: bool=_tick();driver.release_all()
			return advanced and main.facing==Vector2.RIGHT
		var path: PackedVector2Array=_path(goal)
		if path.is_empty() or not main.world.has_line_of_sight(goal,at):
			routes.append({"event":"current_route_refused","id":id,"step":steps,"goal":goal,"observed_bug":at,"reason":"native_collision/no_path/LOS/exit"});driver.release_all();return false
		routes.append({"event":"observe_and_replan","id":id,"step":steps,"goal":goal,"observed_bug":at,"path_points":path.size(),"relative":relative})
		var segment_end: int=mini(MAX_STEPS-30,steps+30) #Observe/replan at most twice/sec.
		for waypoint: Vector2 in path:
			while main.hero.distance_to(waypoint)>2.0 and steps<segment_end:
				var direction: Vector2=waypoint-main.hero
				var input_axis:=Vector2(signf(direction.x) if absf(direction.x)>.15 else 0.0,signf(direction.y) if absf(direction.y)>.15 else 0.0)
				var endpoint: Vector2=main.hero+input_axis.normalized()*112.0*driver.dt
				if _exit_at(endpoint):routes.append({"event":"route_exit_refused","step":steps});driver.release_all();return false
				var before: Vector2=main.hero
				driver.steer(direction)
				if not _tick():driver.release_all();return false
				stalled=stalled+1 if main.hero.distance_to(before)<.01 else 0
				if stalled>=12:routes.append({"event":"native_collision_stall","step":steps,"hero":main.hero,"waypoint":waypoint});driver.release_all();return false
			if steps>=segment_end:break
		driver.release_all()
		await process_frame
	return false

func _attempt(number: int,mode: String) -> Dictionary:
	var before_inventory: Dictionary=game.inventory.duplicate(true)
	var before_collection: Dictionary=game.collection.duplicate(true)
	var before_skills: Dictionary=game.skills.duplicate(true)
	var before_removed: Dictionary=game.removed.duplicate(true)
	var before_receipts: Dictionary=game.reward_receipts.duplicate(true)
	var before_energy: float=game.energy
	var origin: Vector2=main.hero
	var record_count: int=main.net_opening_records.size()
	await driver.tap_key(KEY_SPACE)
	check(main.net_pending and main.net_timer==.32 and main.attack_timer==.36 and main.net_facing==Vector2.RIGHT and main.action_equipment_tier==0,"Real E0 swing starts native320/160/360 without frozen target")
	check(game.energy==before_energy and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"No upfront fee or fabricated target intent")
	var tokens:=0
	while main.attack_timer>0 and steps<MAX_STEPS:
		var crossing: bool=main.net_pending and maxf(0,main.net_timer-driver.dt)<=.16
		if crossing:await _photo("attempt%d_before_contact"%number)
		var pending: bool=main.net_pending
		if not _tick():break
		if pending and not main.net_pending:tokens+=1
		if main.net_timer>0:
			var shown: Dictionary=main.net_review_snapshot()
			check(shown.enabled and shown.valid and shown.source_loads==1 and shown.cached_sources==17,"Accepted native source strong cache during natural approach action")
			check(main.hero==origin,"Natural active gesture locks feet without fitting them")
		if crossing:await _photo("attempt%d_after_contact"%number)
	check(tokens==1 and main.net_timer==0 and main.attack_timer==0,"One native contact and full360ms recovery")
	check(main.net_opening_records.size()==record_count+1,"One current forest selection record, no target frozen by navigation")
	var event_record: Dictionary=main.net_opening_records.back()
	var newly_removed: Array[String]=[]
	for id: String in game.removed:
		if not before_removed.has(id):newly_removed.append(id)
	check(newly_removed.size()<=1,"Natural event captures at most one native insect")
	var captured: bool=newly_removed.size()==1
	var actual_id: String=newly_removed[0] if captured else ""
	var species: Dictionary={}
	var expected_inventory: Dictionary=before_inventory.duplicate(true)
	var expected_collection: Dictionary=before_collection.duplicate(true)
	var expected_skills: Dictionary=before_skills.duplicate(true)
	var expected_removed: Dictionary=before_removed.duplicate(true)
	if captured:
		var bug: Dictionary=_bug(actual_id)
		species=main.bug_species(bug)
		check(actual_id==str(event_record.choice.id) and event_record.choice.found and actual_id.begins_with("bug:forest:"+str(game.day)+":"),"Actual current native insect, not navigation ID injected as capture target")
		expected_inventory[species.category]=int(expected_inventory.get(species.category,0))+1
		expected_collection[species.category]=int(expected_collection.get(species.category,0))+1;expected_collection[species.id]=int(expected_collection.get(species.id,0))+1
		expected_skills.nature=int(expected_skills.nature)+18;expected_removed[actual_id]=true
	check(game.inventory==expected_inventory and game.collection==expected_collection and game.skills==expected_skills and game.removed==expected_removed,"Native collection/inventory/natureXP/removal match actual single capture or miss")
	check(game.energy==before_energy-(3 if captured else 0) and game.reward_receipts==before_receipts,"Natural miss is free, success costs3 once, no combat receipt")
	check(_immutable_world()==native_forest,"No authored bug base/phase/ID/props/collider/resource changes")
	await _photo("attempt%d_recovered"%number)
	return {"number":number,"mode":mode,"navigation_id":selected_navigation_id,"actual_captured_id":actual_id,"captured":captured,"actual_species":species,"energy_before":before_energy,"energy_after":game.energy,"tokens":tokens,"steps_at_end":steps,"native_choice":event_record.duplicate(true),"all_native_map_data_intact":_immutable_world()==native_forest}

func _photo(stage: String) -> void:
	var insects: Array[Dictionary]=[]
	for bug: Dictionary in main.world.bugs:
		var at: Vector2=main.bug_position(bug)
		insects.append({"id":str(bug.id),"native_base":[bug.pos.x,bug.pos.y],"native_phase":bug.phase,"current_position":[at.x,at.y],"removed":game.removed.has(bug.id)})
	var row: Dictionary={"stage":stage,"step":steps,"simulation_seconds":steps/60.0,"native_elapsed":main.elapsed,"hero":[main.hero.x,main.hero.y],"facing":[main.facing.x,main.facing.y],"energy":game.energy,"bugs":insects,"net_timer":main.net_timer,"recovery_timer":main.attack_timer,"source":main.net_review_snapshot(),"png":""}
	if capture:
		caption.text="NATIVE FOREST / NET E0 | "+stage+" | "+str(steps/60.0)+" simulated seconds"
		main.queue_redraw()
		for tick: int in range(2):await process_frame
		await RenderingServer.frame_post_draw
		check(DisplayServer.window_is_focused() and not focus_lost and not main._app_interrupted,"Strict focus for actual natural-map readback")
		var image: Image=root.get_texture().get_image()
		var path: String=output_root+"/%02d_%s.png"%[png_count,stage]
		check(image.get_size()==Vector2i(960,540) and image.save_png(path)==OK,"Original960x540 natural approach readback")
		row.png=path;row.png_sha256=FileAccess.get_sha256(path);png_count+=1
	rows.append(row)

func _finish(status: String) -> void:
	if driver!=null:
		for message: String in driver.failures:check(false,"RealInputDriver "+message)
		driver.release_all();driver.main=null;driver.tree=null;driver=null
	if is_instance_valid(main):
		check(main.net_review_errors.is_empty() and main.net_opening_errors.is_empty(),"No selected source/profile error")
		check(steps<=MAX_STEPS and attempts.size()<=MAX_ATTEMPTS,"Hard20simulated seconds/two attempts bound")
	if capture and focus_armed:_focus_event("all_readbacks_finished");focus_armed=false
	var after: Dictionary=_hashes() if not before_sources.is_empty() else {}
	if not before_sources.is_empty():check(after==before_sources,"Finite sources/normal unchanged")
	var teardown: Dictionary={"released":true,"not_instantiated":true}
	if is_instance_valid(main):teardown=await Shutdown.shutdown(self,main);main=null;check(teardown.released,"Scene/audio released")
	var restored:=false
	if owns_progress:
		restored=game.unpack(old_pack);check(restored,"Pretest autoload pack restored");game.save_override=old_override
		for name: String in DirAccess.get_files_at(private_dir):check(DirAccess.remove_absolute(private_dir+"/"+name)==OK,"Remove only owned private progress file")
		check(DirAccess.remove_absolute(private_dir)==OK,"Private namespace removed")
	var report: Dictionary={"schema":"lv_net_E_native_forest_approach01","status":status,"passed":status=="completed" and failures.is_empty(),"checks":checks,"failures":failures,"scope":"One declared arrival, untouched native forest/bugs/props/resources; real input waypoints and current observations. At most20simulated seconds/two E0 actions. Not human/universal/FPS/normal/family approval.","arrival":arrival,"native_initial_bugs":initial_bugs,"native_map_fingerprint":hash(JSON.stringify(native_forest)),"props_fingerprint_excludes_only_native_occlusion_alpha":false,"native_renderer_metadata_policy":{"excluded_from_COPY_only":["occlusion_alpha","stable_index"],"stable_index_type_and_array_order_checked":true,"stable_index_seen":native_sort_metadata_seen},"navigation_id":selected_navigation_id,"steps60Hz":steps,"simulated_seconds":steps/60.0,"routes":routes,"trace":trace,"attempts":attempts,"rows":rows,"PNGs":png_count,"focus_lost":focus_lost,"focus_ledger":focus_ledger,"sources_before":before_sources,"sources_after":after,"teardown":teardown,"autoload_pack_restored":restored,"private_override_restored":not owns_progress or game.save_override==old_override,"personal_save_accessed":false,"no_post_arrival_teleport_or_clock_fit":true,"bugs_and_world_not_modified_by_test":true,"Save5_load_roundtrip_claimed":false,"normal_publication":false,"E1_complete":false}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write bounded approach report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"status":status,"checks":checks,"failures":failures.size(),"steps":steps,"attempts":attempts.size(),"report":output_root+"/report01.json"}))
	quit(0 if report.passed else 1)
