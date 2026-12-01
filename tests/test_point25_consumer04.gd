extends SceneTree
## Logic-only integration. One declared placement per fixture; no art approval.
const Pilot="res://scripts/review/main_point25_operation02.gd"
const Freeze="res://docs/evidence/e1_point25_consumer_20261030/source_freeze04.json"
const Plan=preload("res://scripts/review/point25_operation_plan02.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
var main: Node
var game: Node
var driver: RefCounted
var output := ""
var checks := 0
var failures: Array[String]=[]
var rows: Array[Dictionary]=[]
var old_pack: Dictionary={}
var baseline: Dictionary={}
var old_override := ""
var owns := false
var source_before: Dictionary={}
func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> bool:
	checks+=1
	if not ok:failures.append(label);push_error(label)
	return ok
func hashes() -> Dictionary:
	var result: Dictionary={}
	var frozen: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Freeze))
	for path: String in frozen.pins:result[path]=FileAccess.get_sha256(path)
	return result
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or DirAccess.dir_exists_absolute(output):quit(2);return
	DirAccess.make_dir_recursive_absolute(output)
	source_before=hashes()
	var frozen: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Freeze))
	for path: String in frozen.pins:check(source_before[path]==frozen.pins[path],"Finite source before "+path)
	game=root.get_node("Game");old_pack=game.pack().duplicate(true);old_override=str(game.save_override)
	if not check(old_override.is_empty(),"No competing save owner"):await finish();return
	var private_dir: String="user://point25_logic_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir)==OK,"Exclusive private namespace"):await finish();return
	game.save_override=private_dir+"/story.json";owns=true
	var script: Script=load(Pilot) as Script
	if not check(script!=null and script.can_instantiate(),"Deferred private consumer compiles"):await finish();return
	main=script.new();main.point25_enabled=true;root.add_child(main);main.set_process(false)
	if main.music!=null:main.music.set_volume(0)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	driver=Driver.new(main,1.0/60.0)
	if not await driver.activate_button("Nova histÃƒÂ³ria") or not await driver.activate_button("Abrir a porta"):
		check(false,"Real title and prologue navigation");await finish();return
	baseline=game.pack().duplicate(true)
	for rate: int in [30,60,144]:
		for view: String in Plan.VIEWS:
			await trial(view,rate,0)
			if not failures.is_empty():await finish();return
	for tier: int in [1,2,3]:
		await trial("right",60,tier)
		if not failures.is_empty():await finish();return
	await guards()
	await finish()

func fixture(view: String,tier: int=0) -> Dictionary:
	driver.release_all();main.cancel_tool_action();game.unpack(baseline.duplicate(true));game.equipment=tier
	main.set_region("mine",Vector2(160,160),false,1,false)
	var direction: Vector2=main.WorkIntentScript.DIRECTIONS[Plan.VIEWS.find(view)]
	for resource: Dictionary in main.world.resources:
		if not main.ResourceGeometry.supports(str(resource.kind)) or game.removed.has(resource.id):continue
		var cell: Vector2i=main.WorldGridScript.cell_at(resource.pos)
		for fx: int in [16,6,26]:
			for fy: int in [16,6,26]:
				var position: Vector2=Vector2(cell)*32+Vector2(fx,fy)-direction*25
				if not main.world.walkable(position):continue
				main.hero=position;main.facing=direction;main.tool=3;main.pointer_work_point=Vector2.INF
				var plan: Dictionary=main.point25_preview()
				if not plan.get("valid",false) or plan.effect_selection.cell!=cell:continue
				var geometry: Dictionary=main.mining_preview()
				if geometry.get("resource_id","")!=str(resource.id):continue
				return {"resource":resource,"origin":position,"cell":cell,"id":str(resource.id),"view":view,"tier":tier}
	check(false,"Generated native floor has admissible "+view+" mineral fixture")
	return {}

func step(dt: float) -> void:
	driver.dt=dt;driver.step();await process_frame

func trial(view: String,rate: int,tier: int) -> void:
	var state: Dictionary=fixture(view,tier)
	if state.is_empty():return
	var resource: Dictionary=state.resource
	var hp: int=int(resource.hp)
	var before_sequence: int=main.work_sequence
	driver.press_key(KEY_SPACE);await driver.settle(2);driver.release_key(KEY_SPACE)
	if not check(main.point25_pending and main.work_sequence==before_sequence+1,"Actual use input commits "+view):return
	check(main.active_work_intent.is_empty(),"No forged WorkIntent3 is stored")
	var captured: Dictionary=main.point25_plan.duplicate(true)
	var strength: int=main.point25_strength
	var expected_cell: Vector2i=state.cell
	main.pointer_work_point=Vector2(900,700);game.equipment=3-tier
	check(main.mining_target_cell_snapshot().cell==expected_cell,"Frozen indicator ignores subsequent pointer/tier")
	var contacts := 0
	while main.tool_action_timer>0:
		var pending: bool=main.point25_pending
		var energy: float=game.energy
		await step(1.0/rate)
		if pending and not main.point25_pending:
			contacts+=1
			check(main.point25_last_result.get("effect",false),"Native transaction applied to frozen current cell")
			check(main.point25_last_result.get("id")==state.id and main.point25_last_result.get("tier")==tier and main.point25_last_result.get("strength")==strength,"Captured identity/tier/strength retained")
			check(absf(game.energy-(minf(game.max_energy(),energy+6.0/rate)-4.0))<0.001,"Native regen then cost4 exactly once")
	check(contacts==1 and int(resource.hp)==maxi(0,hp-strength),"One HP effect across clock crossing")
	check(main.point25_plan==captured,"Plan is immutable over encounter")
	var final_hp: int=int(resource.hp);var final_energy: float=game.energy
	main.resolve_tool_contact()
	check(int(resource.hp)==final_hp and game.energy==final_energy,"Repeated resolver has no effect")
	rows.append({"view":view,"rate":rate,"tier_fixture":tier,"id":state.id,"origin":state.origin,"cell":state.cell,"hp_before":hp,"hp_after":resource.hp,"contacts":contacts,"normal_art_accepted":false})

func guards() -> void:
	var state: Dictionary=fixture("right")
	if state.is_empty():return
	main.pointer_work_point=main.hero+Vector2(200,0)
	var hp: int=int(state.resource.hp)
	var before_guard: Dictionary={"started":main.started,"modal":main.ui.modal,"attack_timer":main.attack_timer,"tool_timer":main.tool_action_timer,"net_timer":main.net_timer,"dash_timer":main.dash_visual_timer,"fishing_present":main.fishing!=null,"preview":main.point25_preview()}
	if not check(main.begin_free_tool_action(3),"Unreachable pointer still begins a free gesture"):
		rows.append({"failed_guard_context":before_guard,"plan_after":main.point25_plan});return
	check(not main.point25_plan.effect_selection.accepted and not main.mining_target_cell_snapshot().effect_accepted,"Unreachable requested cell is explicitly red/refused")
	await step(0.25)
	check(main.point25_last_result.get("reason")=="pointer_cell_unreachable" and int(state.resource.hp)==hp,"No fallback damage to nearby mineral")
	main.cancel_tool_action();check(main.point25_plan.is_empty() and not main.point25_pending,"Cancellation clears bounded action state")
	state=fixture("right");hp=int(state.resource.hp)
	check(main.begin_free_tool_action(3),"Begin before region cancellation")
	main.set_region("farm",Vector2(800,544),false)
	main.resolve_tool_contact()
	check(not main.point25_pending and main.point25_plan.is_empty() and int(state.resource.hp)==hp,"Map cancellation cannot replay old contact")
	state=fixture("right");hp=int(state.resource.hp)
	check(main.begin_free_tool_action(3),"Begin before pause")
	main.show_pause();var old_timer: float=main.tool_action_timer
	await step(0.25)
	check(main.tool_action_timer==old_timer and int(state.resource.hp)==hp,"Pause freezes native timer and contact")
	main.ui.cancel_modal();await step(0.25)
	check(main.point25_last_result.get("effect",false),"Large resumed delta crosses contact once")
	main.cancel_tool_action()

func finish() -> void:
	var teardown: Dictionary={}
	if driver!=null:driver.release_all()
	if is_instance_valid(main):teardown=await Shutdown.shutdown(self,main);main=null;check(teardown.get("released",false),"Scene releases native resources")
	var restored := false
	if owns:restored=game.unpack(old_pack);game.save_override=old_override;check(restored,"Autoload pack restored")
	check(hashes()==source_before,"Selected sources remain unchanged")
	var report: Dictionary={"schema":"lv_point25_private_consumer_logic01","checks":checks,"failures":failures,"cases":rows,"input_failures":driver.failures if driver!=null else [],"source_before":source_before,"source_after":hashes(),"autoload_restored":restored,"teardown":teardown,"normal_publication":false,"art_contact_accepted":false,"E1_complete":false}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"cases":rows.size()}))
	quit(0 if failures.is_empty() else 1)
