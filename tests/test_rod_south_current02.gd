extends SceneTree
## Real private Save5/UI/input/session. Controlled arrival; natural lake untouched.
const PILOT_PATH="res://scripts/review/main_rod_south_cast_hold01.gd"
const FREEZE="res://docs/evidence/e1_rod_s_Main_20261031/source_freeze02.json"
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
var dry_rows02: Array[Dictionary]=[]
var dry_reference02: Dictionary={}

class DryReference02 extends Node2D:
	var source: RefCounted
	var pose: Dictionary={}
	var drawn: bool=false
	func _draw() -> void:
		drawn=source.draw_pose(self,pose,Color.WHITE)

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
	private_dir="user://rod_S_Main_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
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
	for rate: int in rates:
		for outcome: String in ["caught","early","late","held_late"]:
			var state: Dictionary=await _arena(rate,outcome+"_"+str(rate))
			if state.is_empty():await _finish("setup_failed");return
			await _trial(state,outcome)
			cases.append(_summary(state))
			if not failures.is_empty():await _finish("case_failed");return
	await _guard_dry_equipment_levels02()
	if not failures.is_empty():await _finish("guard_failed");return
	for guard: Callable in [_guard_dry,_guard_energy,_guard_gui_capture,_guard_camera_tint_save,_guard_pause,_guard_map,_guard_title]:
		await guard.call()
		if not failures.is_empty():await _finish("guard_failed");return
	check(cases.size()==rates.size()*4 and guards.size()==8,"Declared matrix and guards complete")
	var reference: Dictionary={}
	for entry: Dictionary in cases:
		if entry.case=="caught_30" or (only60 and entry.case=="caught_60"):reference=entry
	if not reference.is_empty():
		for entry: Dictionary in cases:
			if str(entry.case).begins_with("caught_"):
				check(entry.origin==reference.origin and entry.target==reference.target and entry.release_world==reference.release_world and entry.session_id==reference.session_id and entry.species_id==reference.species_id,"Same actual stance/target/RNG/session/release anchor across rates")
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
	game.minutes=480;game.energy=100;game.action_rest=30;game.rng.seed=81427
	main.damage_flash_timer=0;main.update_camera(0,true)
	driver.dt=1.0/rate
	var target: Vector2=main.fishing_target()
	if region=="lake" and not check(target.is_finite() and main.actor_direction(main.hero.direction_to(target))=="down" and main.world.water_at(target),"Native shoreline selects S actual water target"):return {}
	return {"case":label,"rate":rate,"ticks":0,"origin":main.hero,"target":target,"energy_before":float(game.energy),"pack_before":game.pack().duplicate(true),"session_id":"","species_id":"","source_keys":[],"state_keys":[],"continuous":capture and label=="caught_60","capture":capture and rate==60,"max_session_elapsed":0.0,"first_release_tick":-1.0,"first_hold_tick":-1.0,"result":"","session":null,"release_world":Vector2.INF}

func _begin(state: Dictionary) -> bool:
	await _record(state,"idle_before",true)
	driver.press_key(KEY_SPACE);await driver.settle(2)
	if not check(main.fishing!=null,"Actual Space starts real session"):return false
	state.session=main.fishing;state.session_id=str(main.fishing_session_id);state.species_id=str(main.fishing_species.id)
	check(main.fishing.state=="casting" and main.fishing.elapsed==0 and main.action_equipment_tier==0,"Real cast begins at0 and captures starter")
	check(game.energy==state.energy_before-3 and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"Cost3 once; session never fabricates WorkIntent")
	state.energy_oracle=float(game.energy)
	check(main.bobber==state.target and main.hero==state.origin,"No target/actor relocation at cast")
	var shown: Dictionary=main.rod_review_snapshot()
	if not check(shown.enabled and shown.valid and shown.pose.frame==0,"Selected actual source K0"):return false
	state.release_world=shown.capture.release_world
	check(state.release_world==main.rod_review_source.prepare(.27,state.origin,47).line_tip,"Release uses exact270 transformed source tip, independent of tick crossing")
	await _record(state,"cast_start",true)
	return true

func _step(state: Dictionary) -> void:
	var expected_energy: float=game.energy
	if main.started and not main.ui.modal:
		var after_rest: float=maxf(0,float(game.action_rest)-driver.dt)
		var after_hunger: float=maxf(0,float(game.hunger)-driver.dt*.035)
		if after_rest<=0:expected_energy=minf(game.max_energy(),expected_energy+driver.dt*(6.0 if after_hunger>=15 else 2.5))
	driver.step();state.ticks+=1
	state.energy_oracle=expected_energy
	check(absf(float(game.energy)-expected_energy)<.00001,"Native regeneration after700ms, no extra fishing charge/refund")
	if main.fishing==null:return
	var session: RefCounted=main.fishing
	var shown: Dictionary=main.rod_review_snapshot()
	check(shown.valid and shown.source_loads==26,"Valid selected source and bounded strong cache")
	check(main.hero==state.origin and main.bobber==state.target,"Native fishing locks hero and target")
	check(shown.capture.release_world==state.release_world,"World release anchor cannot follow camera or pose")
	var seconds: float=session.elapsed
	state.max_session_elapsed=maxf(state.max_session_elapsed,seconds)
	if seconds>=.27 and state.first_release_tick<0:
		state.first_release_tick=seconds
		check(seconds<=.27+driver.dt+.000001,"First release observation is within one native tick of270")
	if seconds>=.48 and state.first_hold_tick<0:
		state.first_hold_tick=seconds
		check(seconds<=.48+driver.dt+.000001 and session.state!="casting","Native480 endpoint enters hold within one tick")
	var expected: Vector2=state.target
	if seconds<.27:expected=shown.line_tip;check(shown.visual_phase=="attached_preparation","Attached presentation before270")
	elif seconds<.48:
		var p: float=(seconds-.27)/.21
		expected=Vector2(state.release_world).lerp(state.target,p)+Vector2(0,-sin(p*PI)*52)
		check(shown.visual_phase=="released_flight","Released presentation270..480")
	else:check(shown.visual_phase=="native_target_hold" and shown.pose.frame==7,"After480 source holds K7, never loops")
	check(Vector2(shown.float_world).distance_to(expected)<.0001,"Exact presentation flight at native elapsed")
	check(shown.pose.primary_error<=2 and (not shown.pose.secondary_active or shown.pose.secondary_error<=2),"Native F32 prepared grips")
	var new_key: bool=not state.source_keys.has(int(shown.pose.frame))
	var new_state: bool=not state.state_keys.has(str(session.state))
	if new_key:state.source_keys.append(int(shown.pose.frame))
	if new_state:state.state_keys.append(str(session.state))
	if (state.continuous and seconds<=.55) or new_key or new_state:await _record(state,"tick_%04d"%state.ticks,state.continuous and seconds<=.55 or new_key or new_state)

func _trial(state: Dictionary,outcome: String) -> void:
	if not await _begin(state):return
	if outcome!="held_late":driver.release_key(KEY_SPACE);await driver.settle(2)
	var session: RefCounted=state.session
	if outcome=="early":
		await _step(state);driver.press_key(KEY_SPACE);await driver.settle(2);driver.release_key(KEY_SPACE)
	else:
		for tick: int in range(2000):
			if main.fishing==null:break
			await _step(state)
			if main.fishing!=null and main.fishing.state=="bite" and outcome=="caught":
				await _record(state,"submerged_before_fresh_press",true)
				check(main.fishing.bobber_depth==1 and main.fishing.snapshot().can_reel,"Full submerged cue is real catch window")
				driver.press_key(KEY_SPACE);await driver.settle(2);driver.release_key(KEY_SPACE)
	driver.release_all()
	state.result=str(session.result_reason)
	check(main.fishing==null and not main.rod_review_snapshot().enabled and main.attack_timer==.35,"Finish synchronous;350 is cooldown, source immediately off")
	check(state.result==("caught" if outcome=="caught" else "early" if outcome=="early" else "late"),"Expected native outcome "+outcome)
	check(absf(float(game.energy)-float(state.energy_oracle))<.00001,"No extra synchronous finish/input charge or refund; native regeneration retained")
	var expected_receipt: String="fishing:"+str(state.session_id)
	if outcome=="caught":
		check(game.reward_receipts.has(expected_receipt),"Native named receipt committed")
		check(game.count("fish")==int(state.pack_before.inventory.get("fish",0))+2,"Native generic fish item reward exactly2; species stays collection identity")
		check(int(game.collection.get(state.species_id,0))==int(state.pack_before.collection.get(state.species_id,0))+1,"Collection increments once")
		var after: Dictionary=game.pack().duplicate(true)
		main.finish_fishing(session,true,"caught");session.reel();session.cancel();session.tick(100)
		var duplicate: Dictionary=game.fishing_result(state.species_id,state.session_id)
		check(duplicate.success and duplicate.reason_code=="already_applied" and game.pack()==after,"Terminal callbacks plus duplicate native receipt are idempotent")
	else:
		check(game.inventory==state.pack_before.inventory and game.collection==state.pack_before.collection and game.reward_receipts==state.pack_before.reward_receipts,"Failed/held sessions add no item/collection/receipt")
	if outcome!="early":
		check(state.source_keys.size()==8 and state.state_keys.has("waiting") and state.state_keys.has("nibbling") and state.state_keys.has("bite"),"All8 source keys and real wait/fake-bite/bite observed")
	await _record(state,"finished_synchronous",true)
	for tick: int in range(ceili(.36/driver.dt)):driver.step()
	await _record(state,"idle_after",true)
	state.session=null # Release completed RefCounted; closure is weak.

func _summary(state: Dictionary) -> Dictionary:
	var result: Dictionary=state.duplicate(true);result.erase("session");result.erase("pack_before")
	result.energy_final=game.energy;result.hero_final=main.hero;result.receipt_count=game.reward_receipts.size()
	return result

func _record(state: Dictionary,stage: String,photo: bool=false) -> void:
	var shown: Dictionary=main.rod_review_snapshot()
	var row: Dictionary={"case":state.case,"rate":state.rate,"stage":stage,"tick":state.ticks,"hero":main.hero,"facing":main.facing,"target":main.bobber,"energy":game.energy,"camera":main.camera.position,"canvas":root.get_canvas_transform(),"session":main.fishing.snapshot() if main.fishing!=null else {},"source_enabled":shown.enabled,"source_valid":shown.valid,"visual_phase":shown.visual_phase,"float_world":shown.float_world,"line_tip":shown.line_tip,"capture":shown.capture,"source_frame":int(shown.pose.frame) if shown.valid else -1,"real_input_events":driver.event_count,"png":""}
	if photo and state.capture:
		caption.text="ROD S / SINGLE VISUAL0 | "+str(state.case)+" | "+stage+" | CAST480 / RELEASE270 / no reel source"
		main.queue_redraw()
		for wait_tick: int in range(2):await process_frame
		await RenderingServer.frame_post_draw
		check(DisplayServer.window_is_focused() and not focus_lost and not main._app_interrupted,"Strict native focus at readback")
		var image: Image=root.get_texture().get_image()
		check(image.get_size()==Vector2i(960,540),"Native960x540 readback")
		var path: String=output_root+"/%03d_%s_%s.png"%[png_count,str(state.case),stage]
		check(image.save_png(path)==OK,"Save original")
		row.native_elapsed_post_draw=main.elapsed;row.native_blink_index_post_draw=int(main.elapsed*15);row.native_flash_timer_post_draw=main.damage_flash_timer;row.native_expected_tint_post_draw=_color_values02(_native_hero_tint02());row.source_observed_tint_post_draw=_color_values02(main.rod_review_last_tint)
		row.png=path;row.png_sha256=FileAccess.get_sha256(path);row.hero_screen=driver.world_to_screen(main.hero);row.target_screen=driver.world_to_screen(main.bobber);row.line_tip_screen=driver.world_to_screen(shown.line_tip) if shown.valid else Vector2.INF
		png_count+=1
	rows.append(row)

func _guard_dry() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_dry","farm")
	if state.is_empty():return
	await driver.tap_key(KEY_SPACE)
	check(main.fishing==null and main.tool_action=="hero_rod" and not main.rod_review_snapshot().enabled,"Dry ground preserves normal empty rod gesture; no fabricated session")
	check(game.energy==100 and game.reward_receipts==state.pack_before.reward_receipts,"Dry cast costs/rewards nothing")
	await _record(state,"dry_legacy",true)
	guards.append({"guard":"real_dry_gesture","passed":failures.size()==before})
func _guard_energy() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_low_energy")
	if state.is_empty():return
	game.energy=2;var rng_before: int=game.rng.state
	await driver.tap_key(KEY_SPACE)
	check(main.fishing==null and main.tool_action_timer==0 and game.energy==2 and game.rng.state==rng_before,"Low energy rejects before session, RNG and fee")
	guards.append({"guard":"native_energy_precheck","passed":failures.size()==before})
func _guard_gui_capture() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_GUI_capture")
	if state.is_empty() or not await _begin(state):return
	driver.release_key(KEY_SPACE);await driver.settle(2)
	# A real GUI STOP region owns this press; no callback/handled-flag injection.
	var blocker:=Button.new();blocker.text="PRIVATE GUI INPUT CONTROL";blocker.position=Vector2(350,95);blocker.size=Vector2(220,40)
	var gui:=CanvasLayer.new();gui.layer=40;main.add_child(gui);gui.add_child(blocker)
	await driver.mouse_click(Vector2(400,110));check(main.fishing==state.session and main.fishing.elapsed==0,"GUI-owned mouse press cannot early-hook")
	await driver.tap_key(KEY_1);check(main.tool==5 and main.fishing==state.session,"Keyboard toolbar change blocked during native session")
	gui.queue_free();await process_frame
	game.equipment=1 # Adversarial outside gameplay UI; captured tier remains0.
	await _step(state);check(main.action_equipment_tier==0 and main.rod_review_snapshot().enabled,"Captured starter not live global tier")
	game.equipment=0;main.cancel_fishing();state.session=null
	guards.append({"guard":"GUI_ownership_and_captured_equipment","passed":failures.size()==before})
func _guard_camera_tint_save() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_camera_tint_Save5")
	if state.is_empty() or not await _begin(state):return
	driver.release_key(KEY_SPACE)
	for tick: int in range(19):await _step(state)
	var shown: Dictionary=main.rod_review_snapshot();var tip: Vector2=shown.line_tip;var release: Vector2=shown.capture.release_world;var float_world: Vector2=shown.float_world
	main.camera.position+=Vector2(32,16);main.camera.force_update_scroll()
	shown=main.rod_review_snapshot()
	check(shown.line_tip==tip and shown.float_world==float_world and shown.capture.release_world==release,"Real camera transform cannot move world anchors/flight")
	main.update_camera(0,true)
	main.damage_flash_timer=.3
	var blink_first: int=int(main.elapsed*15)%2
	await _record(state,"hurt_tint_flight",true)
	if capture:check(main.rod_review_last_tint==_native_hero_tint02(),"Exact native blink-phase tint reaches body and rigid rod once")
	for native_tick: int in range(8):
		if int(main.elapsed*15)%2!=blink_first:break
		await _step(state)
	check(main.damage_flash_timer>0 and int(main.elapsed*15)%2!=blink_first,"Native steps observe both flash phases without forcing elapsed")
	await _record(state,"hurt_tint_other_native_phase",true)
	if capture:check(main.rod_review_last_tint==_native_hero_tint02(),"Exact opposite native blink-phase tint reaches body and rigid rod once")
	var elapsed_before: float=main.fishing.elapsed
	check(game.save_game(),"Real private active-session Save5 write")
	var saved: Variant=JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
	check(saved is Dictionary and int(saved.get("version",-1))==5 and not saved.has("fishing") and not saved.has("fishing_session") and main.fishing.elapsed==elapsed_before,"Save5 stores progression, not deferred session or visual clock")
	main.cancel_fishing();check(game.energy==97,"Cancellation never refunds fee")
	state.session=null
	guards.append({"guard":"world_camera_tint_private_Save5","passed":failures.size()==before,"load_roundtrip_claimed":false})
func _guard_pause() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_pause")
	if state.is_empty() or not await _begin(state):return
	driver.release_key(KEY_SPACE);await _step(state)
	await driver.tap_key(KEY_ESCAPE)
	check(main.fishing==null and state.session.result_reason=="cancelled" and not main.rod_review_snapshot().enabled,"Real first Esc cancels session and source")
	await driver.tap_key(KEY_ESCAPE);check(main.ui.modal,"Second real Esc opens pause")
	var elapsed_before: float=main.elapsed
	for tick: int in range(6):driver.step()
	check(main.elapsed==elapsed_before and game.energy==97,"Paused processing neither advances world nor refunds session")
	await _record(state,"cancelled_pause",true);main.ui.close();state.session=null
	guards.append({"guard":"real_pause_cancel","passed":failures.size()==before})
func _guard_map() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_map")
	if state.is_empty() or not await _begin(state):return
	driver.release_key(KEY_SPACE);await _step(state)
	main.set_region("town",Vector2(1000,544),false) # Actual lifecycle API, not a traversal claim.
	check(main.fishing==null and state.session.result_reason=="cancelled" and not main.rod_review_snapshot().enabled and game.energy==97,"Actual region lifecycle cancels source/session without refund")
	await _record(state,"region_cancelled",true);state.session=null
	guards.append({"guard":"real_region_lifecycle","passed":failures.size()==before,"boundary_traversal_claimed":false})
func _guard_title() -> void:
	var before: int=failures.size();var state: Dictionary=await _arena(60,"guard_title")
	if state.is_empty() or not await _begin(state):return
	driver.release_key(KEY_SPACE);await driver.tap_key(KEY_ESCAPE);await driver.tap_key(KEY_ESCAPE)
	if not check(await driver.activate_button("Menu principal"),"Actual pause title button"):return
	check(not main.started and main.fishing==null and not main.rod_review_snapshot().enabled,"Real title cancels session/source")
	var had_save: bool=game.has_save()
	if not check(await driver.activate_button("Nova história"),"Actual new story after title"):return
	if had_save and not check(await driver.activate_button("Iniciar nova jornada"),"Real private existing-save confirmation"):return
	if not check(await driver.activate_button("Abrir a porta"),"Actual prologue after cancellation"):return
	check(main.fishing==null and not main.rod_review_snapshot().enabled,"No source/session leak into next story")
	state.session=null;guards.append({"guard":"real_title_and_new_story","passed":failures.size()==before})

func _native_hero_tint02() -> Color:
	# Literal Main rule. No broad accepted-color set, tolerance or fixed red guess.
	return Color(1,0.65,0.6) if main.damage_flash_timer>0 and int(main.elapsed*15)%2==0 else Color.WHITE

func _color_values02(color: Color) -> Array:
	return [color.r,color.g,color.b,color.a]

# Additive controlled dry-ground fixtures. Every cast uses actual Space input.
# Global tier context0..3 is NOT four material sources: source art remains tier0.
func _guard_dry_equipment_levels02() -> void:
	var before: int=failures.size()
	for captured_tier: int in range(4):
		var state: Dictionary=await _arena(60,"guard_dry_level_%d"%captured_tier,"farm")
		if state.is_empty():return
		game.equipment=captured_tier
		var pack_before: Dictionary=game.pack().duplicate(true)
		var rng_before: int=game.rng.state
		var keys: Array[int]=[]
		await driver.tap_key(KEY_SPACE)
		check(main.fishing==null and main._south_dry_selected() and main.tool_action=="hero_rod","Tier%d real dry Space chooses own S source without Session"%captured_tier)
		check(main.action_equipment_tier==captured_tier and main.tool_timeline_duration()==.48,"Tier%d captured context and native480 dry clock"%captured_tier)
		await _dry_sample02(state,captured_tier,0,keys)
		for tick: int in range(1,33):
			if main.tool_action_timer<=0:break
			driver.step()
			if tick==10:game.equipment=(captured_tier+1)%4 # Explicit adversarial live change, not UI upgrade claim.
			if main.tool_action_timer>0:
				check(main.fishing==null and main._south_dry_selected() and main.action_equipment_tier==captured_tier,"Captured dry context survives live tier change")
				await _dry_sample02(state,captured_tier,tick,keys)
		check(main.tool_action_timer==0 and not main._south_dry_selected() and not main.rod_review_snapshot().enabled,"Tier%d dry finishes without fabricated K7 hold/session"%captured_tier)
		check(keys==[0,1,2,3,4,5,6],"Tier%d visits all active dry source keys;480 end is idle, not infinite hold"%captured_tier)
		check(main.hero==state.origin and game.energy==100 and game.rng.state==rng_before,"Tier%d dry does not relocate, charge or draw fishing RNG"%captured_tier)
		check(game.inventory==pack_before.inventory and game.collection==pack_before.collection and game.reward_receipts==pack_before.reward_receipts and game.skills==pack_before.skills,"Tier%d dry has no fish/reward/XP receipt"%captured_tier)
		check(main.pending_tool_action.is_empty() and main.active_work_intent.is_empty(),"Tier%d dry clears native pending work on completion"%captured_tier)
		var draws_before: int=main.rod_review_draws
		await _record(state,"dry_level_%d_idle_after"%captured_tier,true)
		if capture:check(main.rod_review_draws==draws_before,"Tier%d idle stops selected dry drawing"%captured_tier)
	guards.append({"guard":"dry_same_S_source_global_context0to3","passed":failures.size()==before,"visual_material_tier":0,"global_contexts":[0,1,2,3],"real_input":"Space via RealInputDriver","placement":"Existing controlled farm arrival; no traversal claim","GPU_requires_actual_source_pixels":true})

func _dry_sample02(state: Dictionary,captured_tier: int,tick: int,keys: Array[int]) -> void:
	var elapsed: float=main.tool_timeline_elapsed()
	var pose: Dictionary=main.rod_review_source.prepare(elapsed,main.hero,47.0)
	check(pose.get("valid",false) and pose.commands.size()==5 and main.rod_review_source.textures.size()==26,"Dry uses same cached26 textures/four body layers/one own rod")
	if not pose.get("valid",false):return
	var key: int=int(pose.frame)
	var fresh: bool=not keys.has(key)
	if fresh:keys.append(key)
	var refkey: String=str(tick)
	var values: Dictionary={"commands":pose.commands.duplicate(true),"primary_hand":pose.anchors_world.primary,"secondary_hand":pose.anchors_world.support,"line_tip":pose.line_tip,"frame":key}
	if captured_tier==0:dry_reference02[refkey]=values
	else:check(dry_reference02.has(refkey) and values==dry_reference02[refkey],"Global dry context changes no source path, command, grip or projection")
	check(not main.rod_review_snapshot().enabled,"Dry source is separate from real Session presentation")
	if not fresh:return
	var row: Dictionary={"tier_captured":captured_tier,"tier_live":game.equipment,"visual_material_tier":0,"tick":tick,"elapsed":elapsed,"key":key,"hero":main.hero,"primary":pose.anchors_world.primary,"secondary":pose.anchors_world.support,"line_tip":pose.line_tip,"source_paths":[],"session_absent":main.fishing==null,"GPU_actual_source_pixel_check":{}}
	for command: Dictionary in pose.commands:row.source_paths.append(command.path)
	if capture and key in[0,3,4,6]:row.GPU_actual_source_pixel_check=await _dry_source_pixels02(state,pose,captured_tier,key)
	dry_rows02.append(row)

func _dry_source_pixels02(state: Dictionary,pose: Dictionary,tier: int,key: int) -> Dictionary:
	# Render the SAME frozen source into an isolated transparent reference viewport.
	# Match the actual world's viewport transform; compare every opaque reference
	# pixel with the real Main image. This is a render assertion, not only a timer.
	var center: Vector2=driver.world_to_screen(main.hero)
	var crop:=Rect2i(Vector2i(floori(center.x)-48,floori(center.y)-86),Vector2i(96,128))
	if not check(Rect2i(Vector2i.ZERO,Vector2i(960,540)).encloses(crop),"Actual dry source crop inside native viewport"):return {}
	var viewport:=SubViewport.new()
	viewport.size=crop.size;viewport.transparent_bg=true;viewport.disable_3d=true;viewport.world_2d=World2D.new()
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var reference:=DryReference02.new()
	reference.source=main.rod_review_source;reference.pose=pose
	reference.transform=Transform2D(0.0,-Vector2(crop.position))*root.get_canvas_transform()
	viewport.add_child(reference);root.add_child(viewport)
	var draws_before: int=main.rod_review_draws
	var suppressed_before: int=main.rod_review_legacy_suppressed
	caption.text="ROD S / DRY / GLOBAL%d / VISUAL0 / K%d"%[tier,key]
	main.queue_redraw();reference.queue_redraw()
	for wait_tick: int in range(2):await process_frame
	await RenderingServer.frame_post_draw
	check(DisplayServer.window_is_focused() and not focus_lost and not main._app_interrupted,"Focused actual dry render")
	check(main.rod_review_draws>draws_before and main.rod_review_legacy_suppressed>suppressed_before,"Dry Main actually drew own source and suppressed legacy rod/line")
	check(reference.drawn,"Independent cached source reference drawn")
	var actual: Image=root.get_texture().get_image()
	var expected: Image=viewport.get_texture().get_image()
	check(actual.get_size()==Vector2i(960,540) and expected.get_size()==crop.size,"Dry actual/reference raster sizes")
	var opaque: int=0
	var mismatches: int=0
	for y: int in range(crop.size.y):
		for x: int in range(crop.size.x):
			var color: Color=expected.get_pixel(x,y)
			if color.a==1.0:
				opaque+=1
				if actual.get_pixel(crop.position.x+x,crop.position.y+y)!=color:mismatches+=1
	check(opaque>100 and mismatches==0,"Actual dry source opaque pixels equal cached S reference exactly")
	var actual_path: String=output_root+"/dry_global%d_key%d_actual.png"%[tier,key]
	var reference_path: String=output_root+"/dry_global%d_key%d_source_reference.png"%[tier,key]
	check(actual.save_png(actual_path)==OK and expected.save_png(reference_path)==OK,"Save actual dry and literal source reference")
	png_count+=2
	var result: Dictionary={"actual":actual_path,"actual_SHA256":FileAccess.get_sha256(actual_path),"reference":reference_path,"reference_SHA256":FileAccess.get_sha256(reference_path),"opaque_pixels":opaque,"mismatches":mismatches,"crop":{"position":[crop.position.x,crop.position.y],"size":[crop.size.x,crop.size.y]},"draws_delta":main.rod_review_draws-draws_before,"legacy_suppressed_delta":main.rod_review_legacy_suppressed-suppressed_before,"camera_transform":root.get_canvas_transform(),"scope":"Same source pixels on real dry Main; no bobber/session fabricated. Transparent/background equality not claimed."}
	viewport.queue_free();await process_frame
	return result

func _json(value: Variant) -> Variant:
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
		if capture:check(main.rod_review_draws>0 and main.rod_review_legacy_suppressed>0 and not focus_lost,"Source and transformed line actually rendered; old rod suppressed")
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
	var report: Dictionary={"schema":"lv_rod_S_single_visual_real_Main02","status":status,"passed":failures.is_empty() and status=="completed","checks":checks,"failures":failures,"cases":cases,"guards":guards,"rows":rows,"dry_tier_samples02":dry_rows02,"capture":capture,"PNGs":png_count,"focus_lost":focus_lost,"focus_ledger":focus_ledger,"sources_before":before_sources,"sources_after":after,"teardown":teardown,"autoload_pack_restored":restored,"private_override_restored":not owns_progress or game.save_override==old_override,"personal_save_accessed":false,"fixed_rate_simulation_not_FPS":true,"source_scope":"S/single_visual480cast and hold only; release270 presentation approved by Root. Session/target/clock/input/fees/rewards remain native.","reel_or_exit_source_accepted":false,"normal_publication":false,"E1_complete":false}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(_json(report),"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failed":failures.size(),"cases":cases.size(),"guards":guards.size(),"PNGs":png_count,"report":output_root+"/report01.json"}))
	quit(0 if report.passed else 1)
