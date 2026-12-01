extends SceneTree
## Real private Save5/UI/input/session. Controlled arrival; natural lake untouched.
const PILOT_PATH="res://scripts/review/main_rod_south_exit01.gd"
const FREEZE="res://docs/evidence/e1_rod_s_exit_Main_20261111/source_freeze01.json"
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
var main: Node
var game: Node
var driver: RefCounted
var output_root: String=""
var private_dir: String=""
var old_override: String=""
var old_pack: Dictionary={}
var baseline_pack: Dictionary={}
var owns_progress: bool=false
var before_sources: Dictionary={}
var capture: bool=false
var only60: bool=false
var checks: int=0
var failures: Array[String]=[]
var cases: Array[Dictionary]=[]
var guards: Array[Dictionary]=[]
var rows: Array[Dictionary]=[]
var focus_lost: bool=false
var focus_armed: bool=false
var focus_ledger: Array[Dictionary]=[]
var caption: Label
var png_count: int=0
const PATH_IDS=["abortK0","abortK1","abortK2","abortK3","abortK4","abortK5","abortK6","lowerK7","catchK7"]

func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> bool:
	checks+=1
	if not ok:failures.append(label);push_error(label)
	return ok
func _hashes() -> Dictionary:
	var result: Dictionary={}
	var freeze: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	for path: String in freeze.pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE)
	return result
func _focus_event(event: String) -> void:
	focus_ledger.append({"event":event,"tick_usec":Time.get_ticks_usec(),"focused":DisplayServer.window_is_focused(),"armed":focus_armed})
	if event!="out" or not focus_armed:return
	focus_lost=true
	var file:=FileAccess.open(output_root+"/focus_abort01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify({"reason":"Actual focus loss; abort without reacquisition","ledger":focus_ledger},"\t",true,true));file.close()
	quit(2)
func _focus_start() -> bool:
	root.focus_entered.connect(func():_focus_event("in"))
	root.focus_exited.connect(func():_focus_event("out"))
	var stable: int=0
	for tick: int in range(120):
		if tick%30==0:DisplayServer.window_move_to_foreground();root.grab_focus()
		await process_frame
		stable=stable+1 if DisplayServer.window_is_focused() else 0
		if stable>=8:focus_armed=true;_focus_event("armed_before_first_game_input");return check(not main.started,"Focused title precedes first input")
	return check(false,"No stable title focus")

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg=="--only-60" and not only60:only60=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var freeze: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary:quit(2);return
	before_sources=_hashes()
	for path: String in freeze.pins:check(before_sources[path]==str(freeze.pins[path]),"Source before "+path)
	if not failures.is_empty():await _finish("setup_failed");return
	game=root.get_node_or_null("Game")
	if not check(game!=null,"Game exists before deferred Main load"):await _finish("setup_failed");return
	old_override=str(game.save_override);old_pack=game.pack().duplicate(true)
	if not check(old_override.is_empty(),"No competing save owner"):await _finish("setup_failed");return
	private_dir="user://rod_S_exit_Main_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir)==OK,"Own exclusive progress directory"):await _finish("setup_failed");return
	game.save_override=private_dir+"/initial.json";owns_progress=true
	if not check(not game.has_save(),"Private namespace precedes has_save"):await _finish("setup_failed");return
	var script: Script=load(PILOT_PATH) as Script
	if not check(script!=null and script.can_instantiate(),"Deferred private Main compiles"):await _finish("setup_failed");return
	var instance: Variant=script.new()
	if not check(instance is Node2D,"Private instance"):await _finish("setup_failed");return
	main=instance;main.rod_review_enabled=true;root.add_child(main);main.set_process(false)
	if not check(main.rod_review_source!=null and main.rod_review_source.error.is_empty(),"Source configured with strong26 textures"):await _finish("setup_failed");return
	driver=Driver.new(main,1.0/60.0);root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if main.music!=null:main.music.set_volume(0)
	if capture and not await _focus_start():await _finish("setup_failed");return
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		check(false,"Actual title/prologue navigation");await _finish("setup_failed");return
	baseline_pack=game.pack().duplicate(true)
	var layer:=CanvasLayer.new();layer.layer=20;main.add_child(layer)
	caption=Label.new();caption.position=Vector2(12,88);layer.add_child(caption)
	var rates: Array[int]=[]
	if only60:rates.append(60)
	else:rates.assign([30,60,144])
	if not check(main.rod_exit_source!=null and main.rod_exit_source.valid and main.rod_exit_source.textures.size()==49 and main.rod_exit_source.loads==1,"Exit source configured once with49 strong resources"):await _finish("setup_failed");return
	for rate: int in rates:
		for path: String in PATH_IDS:
			var state: Dictionary=await _arena(rate,path+"_"+str(rate))
			if state.is_empty():await _finish("setup_failed");return
			await _exit_trial(state,path)
			cases.append(_summary(state))
			if not failures.is_empty():await _finish("case_failed");return
	for guard: Callable in [_guard_exit_pause,_guard_exit_inputs,_guard_exit_capture,_guard_exit_save_load,_guard_exit_region,_guard_exit_death,_guard_exit_title,_guard_exit_tint]:
		await guard.call()
		if not failures.is_empty():await _finish("guard_failed");return
	check(cases.size()==rates.size()*9 and guards.size()==8,"Nine real entry paths per rate and8 focused guard groups complete")
	await _finish("completed")

func _arena(rate: int,label: String,region: String="lake") -> Dictionary:
	driver.release_all();main.ui.close();main.cancel_fishing()
	game.save_override=private_dir+"/"+label+".json"
	if not check(game.unpack(baseline_pack.duplicate(true)),"Restore explicit fresh-story pack fixture"):return {}
	# One declared arrival, no world clearing, shoreline edits, per-frame fitting.
	main.set_region(region,Vector2(1370,464) if region=="lake" else Vector2(800,544),false)
	driver.dt=1.0/60.0
	if region=="lake":
		if not check(await driver.walk_to(Vector2(1370,528)),"Real collision navigation to fixed bank stance"):return {}
	driver.steer(Vector2.DOWN);driver.step();driver.release_all();driver.step()
	await driver.tap_key(KEY_6)
	game.equipment=maxi(PATH_IDS.find(label.get_slice("_",0)),0)%4
	game.minutes=480;game.energy=100;game.action_rest=30;game.rng.seed=81427
	main.damage_flash_timer=0;main.update_camera(0,true)
	driver.dt=1.0/rate
	var target: Vector2=main.fishing_target()
	if region=="lake" and not check(target.is_finite() and main.actor_direction(main.hero.direction_to(target))=="down" and main.world.water_at(target),"Native shoreline selects S actual water target"):return {}
	return {"case":label,"rate":rate,"ticks":0,"origin":main.hero,"target":target,"energy_before":float(game.energy),"pack_before":game.pack().duplicate(true),"captured_tier":game.equipment,"session_id":"","species_id":"","source_keys":[],"state_keys":[],"continuous":capture and label=="catchK7_60","capture":capture and rate==60,"max_session_elapsed":0.0,"first_release_tick":-1.0,"first_hold_tick":-1.0,"result":"","session":null,"release_world":Vector2.INF}

func _begin(state: Dictionary) -> bool:
	await _record(state,"idle_before",true)
	driver.press_key(KEY_SPACE);await driver.settle(2)
	if not check(main.fishing!=null,"Actual Space starts real session"):return false
	state.session=main.fishing;state.session_id=str(main.fishing_session_id);state.species_id=str(main.fishing_species.id)
	check(main.fishing.state=="casting" and main.fishing.elapsed==0 and main.action_equipment_tier==state.captured_tier,"Real cast begins at0 and captures current global equipment")
	check(game.energy==state.energy_before-3 and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"Cost3 once; session never fabricates WorkIntent")
	state.energy_oracle=float(game.energy)
	check(main.bobber==state.target and main.hero==state.origin,"No target/actor relocation at cast")
	var shown: Dictionary=main.rod_review_snapshot()
	if not check(shown.enabled and shown.valid and shown.pose.frame==0,"Selected actual source K0"):return false
	state.release_world=shown.capture.release_world
	check(state.release_world==main.rod_review_source.prepare(.27,state.origin,47).line_tip,"Release uses exact270 transformed source tip, independent of tick crossing")
	await _record(state,"cast_start",true)
	return true

func _summary(state: Dictionary) -> Dictionary:
	var result: Dictionary=state.duplicate(true);result.erase("session");result.erase("pack_before")
	result.energy_final=game.energy;result.hero_final=main.hero;result.receipt_count=game.reward_receipts.size()
	return result

func _record(state: Dictionary,stage: String,photo: bool=false) -> void:
	var shown: Dictionary=main.rod_review_snapshot()
	var exit_pose: Dictionary=main.rod_exit_snapshot()
	var row: Dictionary={"case":state.case,"rate":state.rate,"stage":stage,"tick":state.ticks,"clock":main.elapsed,"hero":main.hero,"facing":main.facing,"target":main.bobber,"energy":game.energy,"cooldown":main.attack_timer,"camera":main.camera.position,"session":main.fishing.snapshot() if main.fishing!=null else {},"exit":exit_pose,"cast_enabled":shown.enabled,"source_frame":int(shown.pose.frame) if shown.valid else -1,"real_input_events":driver.event_count,"png":""}
	if photo and state.capture:
		caption.text="ROD EXIT S | "+str(state.case)+" | "+stage+" | actual native finish; no deferred reward or lock"
		main.queue_redraw()
		for wait_tick: int in range(2):await process_frame
		await RenderingServer.frame_post_draw
		check(DisplayServer.window_is_focused() and not focus_lost and not main._app_interrupted,"Strict native focus at exit readback")
		var image: Image=root.get_texture().get_image()
		check(image.get_size()==Vector2i(960,540),"Original960x540 exit readback")
		var path: String=output_root+"/%03d_%s_%s.png"%[png_count,str(state.case),stage]
		check(image.save_png(path)==OK,"Save exit original")
		row.png=path;row.png_sha256=FileAccess.get_sha256(path);row.hero_screen=driver.world_to_screen(main.hero)
		row.rendered_tint=main.rod_exit_last_tint;row.exit_draws=main.rod_exit_draws
		png_count+=1
	rows.append(row)

func _values_only(value: Variant) -> bool:
	if value is Object or value is Callable or value is Signal:return false
	if value is Dictionary:
		for child: Variant in value.values():
			if not _values_only(child):return false
	elif value is Array:
		for child: Variant in value:
			if not _values_only(child):return false
	return true

func _entry(state: Dictionary,path: String) -> bool:
	if not await _begin(state):return false
	driver.release_key(KEY_SPACE);await driver.settle(2)
	var entry: int=PATH_IDS.find(path)
	entry=mini(entry,7)
	if not check(entry>=0,"Declared exit path"):return false
	var starts: Array=main.rod_review_source.START_MS
	for tick: int in range(2000):
		if main.fishing==null:break
		if path=="catchK7":
			if main.fishing.state=="bite":break
		elif main.rod_review_source.frame_for_elapsed(float(main.fishing.elapsed))==entry:break
		driver.step();state.ticks+=1
	if not check(main.fishing==state.session and main.rod_review_source.frame_for_elapsed(float(main.fishing.elapsed))==entry,"Real native clock reaches requested entry without time injection"):return false
	if path=="catchK7" and not check(main.fishing.state=="bite" and main.fishing.snapshot().can_reel,"Catch entry requires real fully submerged native bite"):return false
	state.entry_key=entry;state.entry_seconds=float(main.fishing.elapsed)
	state.terminal_pack_before=game.pack().duplicate(true)
	state.entry_source=main.rod_review_source.prepare(float(starts[entry])/1000.0,main.hero,47.0)
	state.line_draws_after_finish=-1
	await _record(state,"entry_K"+str(entry),true)
	# The actual terminating input also creates the visual; no direct finish/reel injection.
	if path=="catchK7":await driver.tap_key(KEY_SPACE)
	else:await driver.tap_key(KEY_ESCAPE)
	var shown: Dictionary=main.rod_exit_snapshot()
	if not check(main.fishing==null and shown.enabled and shown.valid and shown.values.path==path,"Same terminal input survives and selects exact entry path"):return false
	check(main.attack_timer==.35 and shown.pose.exit_elapsed==0,"Finish synchronous;350ms cooldown distinct from exit clock")
	check(shown.values.entry_key==entry and shown.values.tier==state.captured_tier and shown.pose.commands==state.entry_source.commands,"First exit key is literal actual cast key, never forced K7")
	check(main.rod_review_session==null and main.rod_review_capture.is_empty() and _values_only(main.rod_exit_values) and main.rod_exit_values.size()==8,"One bounded8-field value packet; no retained Session/closure/receipt")
	check(main.rod_exit_source.loads==1 and shown.source_loads==49 and main.rod_review_source==main.rod_exit_source.cast,"Source cache stable and cast reader shared")
	state.result=str(state.session.result_reason);state.exit_path=path
	var old: Dictionary=state.terminal_pack_before
	if path=="catchK7":
		check(state.result=="caught" and game.reward_receipts.has("fishing:"+state.session_id),"Real catch native receipt committed before first exit draw")
		check(game.count("fish")==int(old.inventory.get("fish",0))+2 and int(game.collection.get(state.species_id,0))==int(old.collection.get(state.species_id,0))+1,"Native item2 and collection1 committed synchronously")
	else:
		check(state.result=="cancelled" and game.inventory==old.inventory and game.collection==old.collection and game.reward_receipts==old.reward_receipts,"Real cancel has no item, species or receipt")
	check(game.energy==old.energy,"Finish/visual neither charges nor refunds energy")
	await _record(state,"exit_start",true)
	state.line_draws_after_finish=main.rod_review_legacy_suppressed
	return true

func _exit_trial(state: Dictionary,path: String) -> void:
	if not await _entry(state,path):return
	var entry_values: Dictionary=main.rod_exit_values.duplicate(true)
	var native_after: Dictionary=game.pack().duplicate(true)
	var session: RefCounted=state.session
	main.finish_fishing(session,path=="catchK7",state.result);session.reel();session.cancel()
	check(main.rod_exit_values==entry_values and game.pack()==native_after,"Duplicate completed callbacks cannot restart exit or duplicate reward")
	state.session=null;session=null
	var prior_key: int=-1
	for tick: int in range(64):
		var shown: Dictionary=main.rod_exit_snapshot()
		if not shown.enabled:break
		var age: float=main.elapsed-float(entry_values.started_elapsed)
		check(shown.valid and shown.pose.exit_frame==main.rod_exit_source.key_for_elapsed(path,age),"Source key follows Main.elapsed with no retiming")
		check(main.hero==state.origin and main.fishing==null and not main.rod_review_snapshot().enabled,"Stationary exit has neither fishing lock nor old line/float")
		check(main.rod_exit_values==entry_values and main.rod_exit_source.textures.size()==49,"Bounded values and strong cache do not grow during exit")
		var key: int=int(shown.pose.exit_frame)
		if key!=prior_key or state.continuous:await _record(state,"exit_%02d_tick%02d"%[key,tick],true)
		check(main.rod_review_legacy_suppressed==int(state.line_draws_after_finish),"No old fishing line/float draw after synchronous finish")
		prior_key=key;driver.step();state.ticks+=1
	check(not main.rod_exit_snapshot().enabled and main.rod_exit_values.is_empty(),"Source endpoint returns to native idle without looping")
	await _record(state,"native_idle",true)
	# Movement is already native-unlocked even though350ms cooldown may remain.
	var feet: Vector2=main.hero
	driver.steer(Vector2.UP);driver.step();driver.release_all()
	check(main.hero.y<feet.y,"Locomotion resumes independently from exit/cooldown")
	state.erase("entry_source");state.erase("terminal_pack_before")

func _guard_exit_pause() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_exit_pause")
	if state.is_empty() or not await _entry(state,"abortK3"):return
	# First Esc ended fishing. Second Esc pauses the new exit rather than clearing it.
	await driver.tap_key(KEY_ESCAPE)
	var snapshot: Dictionary=main.rod_exit_snapshot();var clock: float=main.elapsed
	check(main.ui.modal and snapshot.enabled,"Actual pause retains new exit")
	for tick: int in range(8):driver.step()
	check(main.elapsed==clock and main.rod_exit_snapshot()==snapshot,"Pause conserves native clock and entire prepared exit")
	await _record(state,"paused_exit",true)
	await driver.tap_key(KEY_ESCAPE);driver.step()
	check(not main.ui.modal and main.elapsed>clock and main.rod_exit_snapshot().enabled,"Resume advances native clock without restarting exit")
	state.session=null;guards.append({"guard":"real_pause_native_clock","passed":failures.size()==before})

func _guard_exit_inputs() -> void:
	var before: int=failures.size()
	for command: int in [KEY_W,KEY_CTRL,KEY_SPACE]:
		var state: Dictionary=await _arena(60,"guard_exit_command_"+str(command))
		if state.is_empty() or not await _entry(state,"abortK2"):return
		var before_energy: float=game.energy;var native_cooldown: float=main.attack_timer
		await driver.tap_key(command)
		check(main.rod_exit_values.is_empty() and main.fishing==null,"New movement/dash/use input clears old exit even while native cooldown rejects action")
		check(game.energy==before_energy and main.attack_timer==native_cooldown,"Visual clear does not bypass native cooldown/fee")
		if command==KEY_W:
			driver.steer(Vector2.UP);driver.step();driver.release_all();check(main.hero.y<state.origin.y,"Real movement unblocked by exit")
		state.session=null
	guards.append({"guard":"movement_dash_new_gesture_inputs","subcases":3,"passed":failures.size()==before})

func _guard_exit_capture() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_exit_capture")
	if state.is_empty() or not await _entry(state,"abortK4"):return
	var captured: Dictionary=main.rod_exit_values.duplicate(true)
	game.equipment=2
	check(main.rod_exit_snapshot().enabled and main.rod_exit_values==captured and captured.tier==0,"Live tier change cannot recolor or replace captured starter")
	var foreign: RefCounted=load("res://scripts/fishing_session.gd").new()
	main.finish_fishing(foreign,false,"cancelled")
	check(main.rod_exit_values==captured,"Foreign finish cannot replace a committed exit")
	game.equipment=0;state.session=null;foreign=null
	guards.append({"guard":"captured_tier_foreign_finish","passed":failures.size()==before})

func _guard_exit_save_load() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_exit_Save5")
	if state.is_empty() or not await _entry(state,"abortK5"):return
	var captured: Dictionary=main.rod_exit_values.duplicate(true)
	check(game.save_game(),"Real private Save5 during exit")
	var saved: Variant=JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
	check(saved is Dictionary and int(saved.get("version",-1))==5 and not saved.has("fishing") and not saved.has("rod_exit_values") and main.rod_exit_values==captured,"Save stores no Session or visual exit and does not restart it")
	main.continue_game() # Actual load lifecycle; no fabricated unpack in this guard.
	check(main.fishing==null and main.rod_exit_values.is_empty(),"Actual load clears visual, never restores old line/session")
	state.session=null;guards.append({"guard":"private_Save5_and_actual_load","passed":failures.size()==before})

func _guard_exit_region() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_exit_region")
	if state.is_empty() or not await _entry(state,"lowerK7"):return
	main.set_region("town",Vector2(1000,544),false)
	check(main.rod_exit_values.is_empty() and main.fishing==null,"Region lifecycle clears exit")
	await _record(state,"new_region",true);state.session=null
	guards.append({"guard":"actual_region_API_not_traversal","passed":failures.size()==before})

func _guard_exit_death() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_exit_death")
	if state.is_empty() or not await _entry(state,"abortK6"):return
	main.hurt_timer=0;game.hp=2;main.hurt(999)
	check(main.world.region=="farm" and main.ui.modal and main.rod_exit_values.is_empty() and main.fishing==null,"Native lethal hurt recovery clears visual")
	state.session=null;guards.append({"guard":"native_death_recovery","passed":failures.size()==before})

func _guard_exit_title() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_exit_title")
	if state.is_empty() or not await _entry(state,"abortK1"):return
	await driver.tap_key(KEY_ESCAPE)
	if not check(await driver.activate_button("Menu principal"),"Real pause title button"):return
	check(not main.started and main.rod_exit_values.is_empty() and main.fishing==null,"Title clears exit with no stale source")
	var had_save: bool=game.has_save()
	if not check(await driver.activate_button("Nova história"),"Actual new story after exit"):return
	if had_save and not check(await driver.activate_button("Iniciar nova jornada"),"Actual private existing-save confirmation"):return
	if not check(await driver.activate_button("Abrir a porta"),"Actual prologue after exit"):return
	check(main.rod_exit_values.is_empty() and main.fishing==null,"Next story has no exit/session leak")
	state.session=null;guards.append({"guard":"real_title_new_story","passed":failures.size()==before})

func _guard_exit_tint() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_exit_tint")
	if state.is_empty() or not await _entry(state,"abortK2"):return
	var seen: Array[Color]=[]
	for tick: int in range(9):
		main.damage_flash_timer=.4 # Controlled hurt presentation only; no clock reset.
		var expected: Color=Color(1,.65,.6) if int(main.elapsed*15)%2==0 else Color.WHITE
		await _record(state,"hurt_exit_"+str(tick),capture)
		if capture:
			check(main.rod_exit_last_tint==expected,"Native exact blink phase reaches body and rigid rod after render")
			if not seen.has(expected):seen.append(expected)
		driver.step();state.ticks+=1
	if capture:check(seen.has(Color.WHITE) and seen.has(Color(1,.65,.6)),"Both native blink phases actually read back")
	state.session=null;guards.append({"guard":"forwarded_native_blink_tint","passed":failures.size()==before,"rendered_phases":seen})

func _json(value: Variant) -> Variant:
	if value is Color:return [value.r,value.g,value.b,value.a]
	if value is Vector2:return [value.x,value.y] if value.is_finite() else null
	if value is Rect2:return {"position":_json(value.position),"size":_json(value.size)}
	if value is Transform2D:return {"x":_json(value.x),"y":_json(value.y),"origin":_json(value.origin)}
	if value is Dictionary:
		var result: Dictionary={}
		for key: Variant in value:result[str(key)]=_json(value[key])
		return result
	if value is Array:
		var result: Array=[]
		for item: Variant in value:result.append(_json(item))
		return result
	return value

func _finish(status: String) -> void:
	if driver!=null:
		for message: String in driver.failures:check(false,"RealInputDriver "+message)
		driver.release_all();driver.main=null;driver.tree=null;driver=null
	if is_instance_valid(main):
		check(main.rod_review_errors.is_empty(),"No selected source/line error")
		if capture:check(main.rod_review_draws>0 and main.rod_exit_draws>0 and not focus_lost,"Native cast plus exit actually rendered with valid focus")
	if capture and focus_armed:check(DisplayServer.window_is_focused(),"Focused final readback");_focus_event("readbacks_finished");focus_armed=false
	var after: Dictionary=_hashes() if not before_sources.is_empty() else {}
	if not before_sources.is_empty():check(after==before_sources,"Finite source and normal bytes unchanged")
	var teardown: Dictionary={"released":true,"not_instantiated":true}
	if is_instance_valid(main):teardown=await Shutdown.shutdown(self,main);main=null;check(teardown.released,"Scene/audio released")
	var restored: bool=false
	if owns_progress:
		restored=game.unpack(old_pack);check(restored,"Restore original in-memory pack");game.save_override=old_override
		for name: String in DirAccess.get_files_at(private_dir):check(DirAccess.remove_absolute(private_dir+"/"+name)==OK,"Remove own progress file")
		check(DirAccess.remove_absolute(private_dir)==OK,"Remove own private directory")
	var report: Dictionary={"schema":"lv_rod_S_exit_real_Main01","status":status,"passed":failures.is_empty() and status=="completed","checks":checks,"failures":failures,"cases":cases,"guards":guards,"rows":rows,"capture":capture,"PNGs":png_count,"focus_lost":focus_lost,"focus_ledger":focus_ledger,"sources_before":before_sources,"sources_after":after,"teardown":teardown,"autoload_pack_restored":restored,"private_override_restored":not owns_progress or game.save_override==old_override,"personal_save_accessed":false,"fixed_rate_simulation_not_FPS":true,"source_scope":"Private south single-visual actual finish exit;9 entry paths from accepted source, global tiers0..3. Native Session/target/clock/input/fees/rewards/cooldown unchanged.","exit_source_gate_consumed":true,"exit_Main_acceptance_pending":true,"normal_publication":false,"E1_complete":false}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(_json(report),"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failed":failures.size(),"cases":cases.size(),"guards":guards.size(),"PNGs":png_count,"report":output_root+"/report01.json"}))
	quit(0 if report.passed else 1)
