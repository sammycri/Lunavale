extends SceneTree
## Experimental E/starter/slime contact contract; explicit replacement of75/30.
## Controlled fixtures, real input, native clocks/cost/AI/rewards; no production edits.
const PILOT_PATH := "res://scripts/review/main_melee_contact_e01.gd"
const FREEZE := "res://docs/evidence/e1_melee_contact_contract_20261030/pilot01/source_freeze01.json"
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const MS := [0,16,40,80,120,160,215,280,330]
const CONDITIONS := ["front12","front24","front36","limit_inside","limit_outside","front60","behind45","near_behind24","outside80","blocked24","lateral_down","lateral_up"]
var main: Node
var game: Node
var driver: RefCounted
var output_root := ""
var private_dir := ""
var old_override := ""
var old_pack: Dictionary = {}
var owns_progress := false
var before_sources: Dictionary = {}
var capture := false
var only60 := false
var checks := 0
var failures: Array[String] = []
var cases: Array[Dictionary] = []
var guards: Array[Dictionary] = []
var rows: Array[Dictionary] = []
var focus_lost := false
var focus_armed := false
var focus_ledger: Array[Dictionary] = []
var caption: Label
var png_count := 0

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
		if arg=="--capture" and not capture: capture=true
		elif arg=="--only-60" and not only60: only60=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty(): output_root=arg.trim_prefix("--evidence-root=")
		else: push_error("Only --capture/--only-60/one --evidence-root");quit(2);return
	if capture and DisplayServer.get_name()=="headless": quit(2);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root): quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK: quit(2);return
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary: quit(2);return
	before_sources=_hashes()
	for path: String in freeze.pins: check(before_sources[path]==str(freeze.pins[path]),"Pinned source before "+path)
	if not failures.is_empty(): await _finish("setup_failed");return
	game=root.get_node_or_null("Game")
	if not check(game!=null,"Game autoload registered before Main-derived load"): await _finish("setup_failed");return
	old_override=str(game.save_override);old_pack=game.pack().duplicate(true)
	if not check(old_override.is_empty(),"No competing private save owner"): await _finish("setup_failed");return
	private_dir="user://sword_E_Main_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir)==OK,"Exclusive private namespace"): await _finish("setup_failed");return
	game.save_override=private_dir+"/initial.json";owns_progress=true
	if not check(not game.has_save(),"Initial private namespace has no fabricated save"): await _finish("setup_failed");return
	# Late load is essential: preload(Main-derived) before Game autoload is invalid.
	var script: Script = load(PILOT_PATH) as Script
	if not check(script!=null and script.can_instantiate(),"Deferred presentation subclass compiles"): await _finish("setup_failed");return
	var instance: Variant = script.new()
	if not check(instance is Node2D,"Presentation Main instance created"): await _finish("setup_failed");return
	main=instance;main.sword_review_enabled=true;root.add_child(main);main.set_process(false)
	if not check(main.world!=null and main.ui!=null and main.art!=null and main.camera!=null and main.sword_review_source!=null and main.sword_review_source.valid,"Native Main and accepted source initialized"): await _finish("setup_failed");return
	driver=Driver.new(main,1.0/60.0)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if main.music!=null: main.music.set_volume(0)
	if capture and not await _focus_start(): await _finish("setup_failed");return
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		check(false,"Fresh title/prologue input failed; visible buttons: "+str(_buttons()));await _finish("setup_failed");return
	if not check(main.started and not main.ui.modal and game.equipment==0,"Actual new story starts starter0"): await _finish("setup_failed");return
	var layer := CanvasLayer.new();layer.layer=20;main.add_child(layer)
	caption=Label.new();caption.position=Vector2(12,88);caption.add_theme_color_override("font_color",Color("f3d1a0"));layer.add_child(caption)
	var rates: Array[int] = []
	if only60: rates.append(60)
	else: rates.assign([30,60,144])
	for rate: int in rates:
		for condition: String in CONDITIONS:
			var state: Dictionary = await _arena(condition,rate,"%s_%d"%[condition,rate])
			if state.is_empty() or not failures.is_empty(): await _finish("case_setup_failed");return
			await _begin(state)
			await _complete(state)
			cases.append(_summary(state))
			if not failures.is_empty(): await _finish("case_failed");return
	await _guard_large_delta()
	if not failures.is_empty(): await _finish("guard_failed");return
	await _guard_energy_repeat()
	if not failures.is_empty(): await _finish("guard_failed");return
	await _guard_frozen_input_upgrade()
	if not failures.is_empty(): await _finish("guard_failed");return
	await _guard_pause()
	if not failures.is_empty(): await _finish("guard_failed");return
	await _guard_map_cancel()
	if not failures.is_empty(): await _finish("guard_failed");return
	await _guard_sweep_reward()
	if not failures.is_empty(): await _finish("guard_failed");return
	await _guard_moving_mine()
	if not failures.is_empty(): await _finish("guard_failed");return
	await _guard_save()
	if not failures.is_empty(): await _finish("guard_failed");return
	await _guard_death()
	if not failures.is_empty(): await _finish("guard_failed");return
	await _guard_title()
	check(cases.size()==CONDITIONS.size()*rates.size(),"All twelve declared contexts at requested rates")
	check(guards.size()==10,"Ten focused lifecycle groups executed")
	await _finish("completed")

func _buttons() -> Array[String]:
	var result: Array[String] = []
	if is_instance_valid(main) and is_instance_valid(main.ui.panel):
		for button: Button in main.ui.panel.find_children("*","Button",true,false):
			if button.is_visible_in_tree(): result.append(button.text)
	return result

func _enemy(id: String,at: Vector2,hp: float=1000.0) -> Dictionary:
	return {"id":id,"kind":"slime","pos":at,"hp":hp,"max_hp":hp,"cooldown":10.0,"windup":0.0,"hurt":0.0,"path":PackedVector2Array(),"moving":false,"anim_time":0.0}

func _arena(condition: String,rate: int,label: String,energy: float=100.0) -> Dictionary:
	driver.release_all();main.ui.close()
	game.save_override=private_dir+"/"+label+".json"
	game.equipment=0;game.hp=game.max_hp();game.energy=100;game.action_rest=30;game.minutes=480
	main.set_region("farm",Vector2(640,640),false)
	# Declared controlled presentation arena. It is NOT an unmodified farm/dungeon.
	for field: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(field).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.world.refresh_resource_navigation()
	driver.dt=1.0/60.0
	var arrival: Vector2=main.hero
	driver.steer(Vector2.RIGHT)
	for tick: int in range(16): driver.step()
	driver.release_all();driver.step();await driver.settle(2)
	if not check(main.hero.x>arrival.x+20 and main.facing==Vector2.RIGHT,"Real movement establishes E approach "+label): return {}
	await driver.tap_key(KEY_5)
	if not check(main.tool==4 and main.world.walkable(main.hero),"Actual key5 selects sword in walkable arena "+label): return {}
	var offset := Vector2(24,0)
	if condition=="front12": offset=Vector2(12,0)
	elif condition=="front36": offset=Vector2(36,0)
	elif condition=="limit_inside": offset=Vector2(46.0-1.0/64.0,0)
	elif condition=="limit_outside": offset=Vector2(46.0+1.0/64.0,0)
	elif condition=="lateral_down": offset=Vector2(24,30)
	elif condition=="lateral_up": offset=Vector2(24,-40)
	elif condition=="front60": offset=Vector2(60,0)
	elif condition=="behind45": offset=Vector2(-45,0)
	elif condition=="near_behind24": offset=Vector2(-24,0)
	elif condition=="outside80": offset=Vector2(80,0)
	main.enemies.append(_enemy("sword:"+label,main.hero+offset))
	var fixture_wall := Rect2()
	if condition=="blocked24":
		fixture_wall=Rect2(main.hero+Vector2(12,-32),Vector2(4,64));main.world.obstacles.append(fixture_wall)
	var los: bool=main.world.has_line_of_sight(main.hero,main.enemies[0].pos)
	if not check(los==(condition!="blocked24"),"Declared LOS fixture classification "+label): return {}
	driver.dt=1.0/rate
	game.energy=energy;game.action_rest=30
	var expected_hit: bool=condition in ["front12","front24","front36","limit_inside"]
	return {"case":label,"condition":condition,"rate":rate,"origin":main.hero,"arrival":arrival,"wall":fixture_wall,"fixture_scope":"Controlled farm, static slime and optional collider; revised E volume, native sword clock/input; not dungeon AI proof","expected_hit":expected_hit,"energy_before":float(game.energy),"damage":float(game.damage()),"captured_damage":0.0,"captured_tier":0,"facing":Vector2.RIGHT,"tokens":0,"hp_changes":0,"expected_hp":1000.0,"began":false,"ticks":0,"keys":[],"capture":capture and rate==60,"money_before":int(game.money),"items_before":game.inventory.duplicate(true),"skills_before":game.skills.duplicate(true)}

func _declared_offset(condition: String) -> Vector2:
	var offsets: Dictionary={"front12":Vector2(12,0),"front24":Vector2(24,0),"front36":Vector2(36,0),"limit_inside":Vector2(46.0-1.0/64.0,0),"limit_outside":Vector2(46.0+1.0/64.0,0),"front60":Vector2(60,0),"behind45":Vector2(-45,0),"near_behind24":Vector2(-24,0),"outside80":Vector2(80,0),"blocked24":Vector2(24,0),"lateral_down":Vector2(24,30),"lateral_up":Vector2(24,-40)}
	return offsets.get(condition,Vector2.INF)

func _begin(state: Dictionary) -> void:
	if not check(not state.is_empty(),"Context fixture exists before real sword input"): return
	await _record(state,"idle_before")
	await driver.tap_key(KEY_SPACE)
	state.began=main.sword_active
	state.captured_damage=float(main.action_damage);state.captured_tier=int(main.action_equipment_tier);state.facing=main.sword_facing
	check(main.sword_active and main.sword_pending and main.attack_timer==0.34,"Real Space begins native340ms and pending token "+str(state.case))
	check(float(game.energy)==float(state.energy_before)-5 and main.action_damage==state.damage,"Native cost5 at start and damage captured")
	check(main.action_equipment_tier==0 and main.sword_facing==Vector2.RIGHT,"Starter tier and E facing captured")
	check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"Sword creates no fake WorkIntent/tool target")
	check(main.melee_profile=={"id":"starter.E.impact01","revision":1,"view":"right","tier":0} and main.melee_origin==state.origin,"Explicit E starter profile/origin captured at begin")
	var initial: Dictionary=main.sword_review_snapshot()
	check(initial.enabled and initial.valid and initial.frame==0 and initial.pose.frame==0 and initial.pose.commands.size()==1,"Actual begin samples canonical source bookend0 with no visible legacy weapon")
	state.keys.append(0)
	await _record(state,"action_start")

func _step(state: Dictionary) -> void:
	var old_timer: float=main.attack_timer
	var was_pending: bool=main.sword_pending
	var active: bool=main.started and not main.ui.modal
	var crossing: bool=active and was_pending and maxf(0,old_timer-driver.dt)<=0.34-0.12
	var before_hp: float=_health()
	if crossing and bool(state.expected_hit): state.expected_hp=float(state.expected_hp)-float(state.captured_damage)
	driver.step();state.ticks=int(state.ticks)+1
	if was_pending and not main.sword_pending:
		state.tokens=int(state.tokens)+1
		check(crossing,"Pending consumed only at native120ms crossing")
		check(not main.melee_records.is_empty(),"Actual revised eligibility recorded before knockback")
		var event_record: Dictionary=main.melee_records.back()
		check(event_record.sequence==main.melee_sequence and event_record.origin==state.origin and event_record.admitted==state.expected_hit,"Profile event, original actor and independent context agree")
		if bool(event_record.admitted):
			check(event_record.enemy_before==state.origin+_declared_offset(str(state.condition)),"Logical evaluation precedes native12px knockback")
		var contact_pose: Dictionary=main.sword_review_snapshot()
		check(contact_pose.enabled and contact_pose.valid and contact_pose.frame==4,"First real120ms crossing displays literal accepted cut K2")
	if _health()!=before_hp: state.hp_changes=int(state.hp_changes)+1
	check(absf(_health()-float(state.expected_hp))<0.000001,"Independent context HP oracle each tick "+str(state.case))
	check(main.hero==state.origin,"No fitting/repositioning during native sword lock")
	check(absf(float(game.energy)-(float(state.energy_before)-5))<0.000001,"One upfront fee, never a contact fee/refund")
	if main.sword_active:
		check(main.sword_facing==state.facing and main.action_equipment_tier==state.captured_tier and main.action_damage==state.captured_damage,"Captured direction/tier/damage remain immutable")
		var motion: Dictionary=main.motion_snapshot()
		check(motion.equipment_kind=="sword" and motion.direction=="right" and int(motion.equipment_tier)==int(state.captured_tier),"Native motion uses committed sword values")
		var shown: Dictionary=main.sword_review_snapshot()
		check(shown.enabled and shown.valid and shown.source_loads==1 and shown.cached_sources==12,"Own E starter source available from one strong cache")
		var wanted := 0
		for key: int in range(MS.size()):
			if 0.34-main.attack_timer>=float(MS[key])/1000.0: wanted=key
		check(int(shown.frame)==wanted and int(shown.pose.frame)==wanted and absf(float(shown.phase)-float(motion.phase))<1e-12,"Actual native elapsed selects exact source key/phase")
		if not state.keys.has(wanted): state.keys.append(wanted)
	await _record(state,"active" if main.sword_active else "idle_after")

func _health() -> float:
	return float(main.enemies[0].hp) if not main.enemies.is_empty() else 0.0

func _complete(state: Dictionary) -> void:
	if not bool(state.get("began",false)): return
	for tick: int in range(ceili(0.34*float(state.rate))+2):
		await _step(state)
		if not main.sword_active: break
	check(not main.sword_active and not main.sword_pending and main.attack_timer==0 and int(state.tokens)==1,"Native340ms completion and one token")
	check(int(state.hp_changes)==(1 if state.expected_hit else 0),"Exactly one context-dependent HP change")
	check(state.keys==[0,1,2,3,4,5,6,7,8],"Every authored key visited at actual controller rate")
	check(game.inventory==state.items_before and int(game.money)==state.money_before and game.skills==state.skills_before,"Nonlethal six-context gestures grant no items/money/XP")
	for index: int in range(2): driver.step();await _record(state,"idle_bookend")
	var origin: Vector2=main.hero
	# The blocked24 fixture has a wall12px east; its capsule clearance is3px.
	# A30Hz east step is3.733px and must stay blocked. Test unlock along free UP.
	var post_lock_direction: Vector2=Vector2.UP if str(state.condition)=="blocked24" else Vector2.RIGHT
	var post_lock_endpoint: Vector2=origin+post_lock_direction*112.0*driver.dt
	check(main.world.walkable(post_lock_endpoint),"Declared post-lock movement endpoint is free")
	driver.steer(post_lock_direction);driver.step();driver.release_all()
	var travelled: Vector2=main.hero-origin
	check(travelled.dot(post_lock_direction)>0 and absf(travelled.cross(post_lock_direction))<0.001 and not main.sword_active,"Movement resumes after native lock")
	state.post_lock_motion={"direction":post_lock_direction,"before":origin,"free_endpoint":post_lock_endpoint,"after":main.hero,"displacement":travelled}
	await _record(state,"walk_after")
	var saved: bool=game.save_game()
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(game.save_override))) if saved else null
	check(saved and parsed is Dictionary and int(parsed.get("version",-1))==5,"Native private Save5 after context")
	state.private_save={"path":str(game.save_override),"sha256":FileAccess.get_sha256(str(game.save_override)) if saved else "","version":5}

func _summary(state: Dictionary) -> Dictionary:
	var result: Dictionary=state.duplicate(true)
	result.hp_final=_health();result.energy_final=game.energy;result.completed=not main.sword_active and state.tokens==1
	return result

func _record(state: Dictionary,stage: String) -> void:
	var motion: Dictionary=main.motion_snapshot()
	var shown: Dictionary=main.sword_review_snapshot()
	var row: Dictionary={"case":state.case,"condition":state.condition,"rate":state.rate,"stage":stage,"action_tick":state.ticks,"timer":main.attack_timer,"elapsed":0.34-main.attack_timer if main.sword_active else 0.34 if state.began else 0.0,"active":main.sword_active,"pending":main.sword_pending,"modal":main.ui.modal,"started":main.started,"hero":[main.hero.x,main.hero.y],"facing":[main.facing.x,main.facing.y],"captured_facing":[main.sword_facing.x,main.sword_facing.y],"captured_tier":main.action_equipment_tier,"captured_damage":main.action_damage,"selected_tier":game.equipment,"slot":main.tool,"energy":game.energy,"hp":_health(),"motion":motion,"source":shown,"melee_profile":main.melee_profile.duplicate(true),"melee_sequence":main.melee_sequence,"melee_pre_knockback_records":main.melee_records.duplicate(true),"enemies":main.enemies.duplicate(true),"fixture_wall":state.wall,"real_input_events":driver.event_count,"simulation_seconds":driver.simulated_seconds,"png":""}
	if bool(state.get("capture",false)):
		caption.text="SWORD E / STARTER | "+str(state.case)+" | "+stage+" | "+str(row.elapsed)+" s | source "+str(shown.frame)+" | controlled fixture"
		main.queue_redraw()
		for wait_index: int in range(2): await process_frame
		await RenderingServer.frame_post_draw
		check(DisplayServer.window_is_focused() and not focus_lost and not main._app_interrupted,"Capture remains focused with no hidden pause")
		var image: Image=root.get_texture().get_image()
		check(image.get_size()==Vector2i(960,540),"Native original viewport960x540")
		var path: String=output_root+"/%03d_%s_%s.png"%[png_count,str(state.case),stage]
		check(image.save_png(path)==OK,"Save original real-controller readback")
		row.png=path;row.png_sha256=FileAccess.get_sha256(path);row.png_size=[960,540]
		var screen: Vector2=driver.world_to_screen(main.hero)
		row.hero_screen=[screen.x,screen.y];row.actor_crop=[floori(screen.x)-48,floori(screen.y)-80,96,100]
		png_count+=1
	rows.append(row)

func _guard_large_delta() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("front24",60,"guard_large_delta")
	if state.is_empty(): guards.append({"guard":"large_delta_event_once","passed":false});return
	await _begin(state)
	var before_records: int=main.melee_records.size()
	driver.dt=0.5;driver.step()
	check(not main.sword_active and not main.sword_pending and main.attack_timer==0,"Large native step ends340ms gesture")
	check(_health()==1000-state.captured_damage and game.energy==95 and main.melee_records.size()==before_records+1,"Large step crosses one revised contact, damage once and upfront fee preserved")
	driver.step()
	check(_health()==1000-state.captured_damage and main.melee_records.size()==before_records+1,"Later large step cannot repeat event")
	driver.dt=1.0/60.0
	guards.append({"guard":"large_delta_event_once","passed":failures.size()==start})

func _guard_energy_repeat() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("front24",60,"guard_no_energy",4)
	if state.is_empty(): guards.append({"guard":"energy_and_repeat","passed":false});return
	await driver.tap_key(KEY_SPACE)
	check(not main.sword_active and not main.sword_pending and main.attack_timer==0 and game.energy==4 and _health()==1000,"Energy<5 rejects native begin without cost or damage")
	state=await _arena("front24",60,"guard_repeat")
	if state.is_empty(): guards.append({"guard":"energy_and_repeat","passed":false});return
	await _begin(state);await driver.tap_key(KEY_SPACE)
	check(main.attack_timer==0.34 and game.energy==95 and main.sword_pending,"Repeated input cannot restart timer or debit twice")
	await _complete(state)
	guards.append({"guard":"energy_and_repeat","passed":failures.size()==start})

func _guard_frozen_input_upgrade() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("front24",60,"guard_capture")
	if state.is_empty(): guards.append({"guard":"captured_slot_direction_paid_tier_damage","passed":false});return
	await _begin(state)
	game.money=1000;game.inventory.copper=10;game.inventory.wood=10
	check(game.upgrade() and game.equipment==1 and game.money==900 and game.count("copper")==5 and game.count("wood")==6,"Actual paid upgrade during active attack")
	await driver.tap_key(KEY_6)
	await driver.mouse_click_world(main.hero-Vector2(90,0))
	check(main.facing.x<0 and main.sword_facing==Vector2.RIGHT and main.action_equipment_tier==0 and main.action_damage==state.captured_damage and main.attack_timer==0.34 and game.energy==95,"Pointer/slot/tier mutation cannot retarget active sword")
	# Upgrade changes inventories deliberately; these are fixture transaction results.
	state.items_before=game.inventory.duplicate(true);state.money_before=game.money;state.skills_before=game.skills.duplicate(true)
	await _complete(state)
	await driver.tap_key(KEY_5)
	await driver.mouse_click_world(main.hero+Vector2(90,0))
	check(main.sword_active and main.action_equipment_tier==1 and main.action_damage==game.damage() and not main.sword_review_snapshot().enabled,"Next sword uses new tier/damage and delegates outside starter pilot")
	for tick: int in range(24): driver.step()
	guards.append({"guard":"captured_slot_direction_paid_tier_damage","passed":failures.size()==start})

func _guard_pause() -> void:
	var start: int=failures.size()
	for after_contact: bool in [false,true]:
		var state: Dictionary=await _arena("front24",60,"guard_pause_"+str(after_contact))
		if state.is_empty(): guards.append({"guard":"pause_before_and_after_contact","passed":false});return
		await _begin(state)
		for tick: int in range(9 if after_contact else 3): await _step(state)
		await driver.tap_key(KEY_ESCAPE)
		check(main.ui.modal,"Real pause opened")
		var timer: float=main.attack_timer;var hp: float=_health();var pending: bool=main.sword_pending
		for tick: int in range(6): await _step(state)
		check(main.attack_timer==timer and _health()==hp and main.sword_pending==pending,"Pause freezes timer, source and pending/effect")
		await driver.tap_key(KEY_ESCAPE)
		check(not main.ui.modal,"Real pause input resumes")
		await _complete(state)
	guards.append({"guard":"pause_before_and_after_contact","passed":failures.size()==start})

func _guard_map_cancel() -> void:
	var start: int=failures.size()
	for after_contact: bool in [false,true]:
		var state: Dictionary=await _arena("front24",60,"guard_map_"+str(after_contact))
		if state.is_empty(): guards.append({"guard":"map_cancel_before_and_after_contact","passed":false});return
		await _begin(state)
		for tick: int in range(9 if after_contact else 3): await _step(state)
		var old_enemy: Dictionary=main.enemies[0]
		var hp: float=old_enemy.hp
		main.set_region("forest",Vector2(640,640),false)
		check(not main.sword_active and not main.sword_pending and main.attack_timer==0 and not main.sword_review_snapshot().enabled,"Native map transition cancels pending presentation")
		for tick: int in range(25): driver.step()
		check(float(old_enemy.hp)==hp and game.energy==95,"Map cancellation has no delayed damage or refund")
	guards.append({"guard":"map_cancel_before_and_after_contact","passed":failures.size()==start})

func _guard_sweep_reward() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("front24",60,"guard_sweep")
	if state.is_empty(): guards.append({"guard":"native_sweep_and_single_reward","passed":false});return
	main.enemies.assign([_enemy("sword:sweep:front",main.hero+Vector2(24,0)),_enemy("sword:sweep:front36",main.hero+Vector2(36,0)),_enemy("sword:sweep:back",main.hero-Vector2(24,0))])
	await driver.tap_key(KEY_SPACE)
	for tick: int in range(9): driver.step()
	check(main.enemies[0].hp==1000-state.damage and main.enemies[1].hp==1000-state.damage and main.enemies[2].hp==1000,"Revised sweep affects two frontal bodies once each and refuses near-behind")
	for tick: int in range(15): driver.step()
	state=await _arena("front24",60,"guard_reward")
	if state.is_empty(): guards.append({"guard":"native_sweep_and_single_reward","passed":false});return
	# Transaction fixture, not a natural dungeon encounter: unlock is setup only.
	# The real entry button performs normal set_region/prepare/register/cache/Save5.
	game.set_flag("talk_rony")
	main.show_mine_entry(false)
	if not await driver.activate_button("Entrar no piso 1"):
		check(false,"Native mine entry button unavailable: "+str(_buttons()))
		guards.append({"guard":"native_sweep_and_single_reward","passed":false});return
	var ledger_namespace: String=game.current_dungeon_namespace()
	if not check(main.world.region=="mine" and game.region=="mine" and main.world.floor_index==1 and not main.world.endless and not ledger_namespace.is_empty(),"Actual native entry binds normal floor1 reward namespace"):
		guards.append({"guard":"native_sweep_and_single_reward","passed":false});return
	var generated: Dictionary={}
	for actor: Dictionary in main.enemies:
		if str(actor.kind)=="slime" and game._valid_current_dungeon_id(str(actor.id)):
			generated=actor.duplicate(true);break
	if not check(not generated.is_empty(),"Generated slime owns a valid current-floor ID"):
		guards.append({"guard":"native_sweep_and_single_reward","passed":false});return
	var origin: Vector2=main.hero
	var target := Vector2.INF
	for offset: Vector2 in [Vector2(24,0)]:
		var candidate: Vector2=origin+offset
		if main.world.walkable(candidate) and main.world.has_line_of_sight(origin,candidate): target=candidate;break
	if not check(target.is_finite(),"Declared near24 transaction target is free in the native entry area"):
		guards.append({"guard":"native_sweep_and_single_reward","passed":false});return
	# Preserve native ID/species; controlled HP/placement/cooldown are explicit.
	# At24px native AI stays still (<25), without an AI override or per-tick fit.
	var victim: Dictionary=generated.duplicate(true)
	victim.pos=target;victim.hp=1.0;victim.cooldown=10.0;victim.windup=0.0;victim.path=PackedVector2Array();victim.moving=false
	main.enemies.assign([victim])
	var native_id: String=str(victim.id)
	var receipt: String="combat:"+ledger_namespace+":"+native_id
	var reward: Dictionary={"source":"combat","items":{"copper":1},"money":5,"removed_id":native_id,"xp":{"combat":10},"flags":{}}
	check(game._valid_current_dungeon_id(native_id) and game._valid_reward(reward) and not game.reward_receipts.has(receipt),"Exact generated ID/reward validates before native hit")
	var item_before: int=game.count("copper");var money_before: int=game.money;var xp_before: int=game.skills.combat;var receipts_before: int=game.reward_receipts.size()
	var energy_before: float=game.energy;var pending_before: int=game.pending_rewards.size()
	await driver.tap_key(KEY_SPACE)
	check(main.sword_active and main.sword_pending and main.sword_facing==Vector2.RIGHT and main.action_equipment_tier==0 and game.energy==energy_before-5,"Real starter sword begins with its single upfront fee")
	for tick: int in range(24):
		check(main.hero==origin,"Reward fixture never repositions actor during the gesture")
		if main.sword_pending: check(victim.pos==target and victim.hp==1.0,"Victim stays at declared position/HP until native contact; no per-frame fitting")
		driver.step()
	check(main.enemies.is_empty() and game.count("copper")==item_before+1 and game.money==money_before+5 and game.skills.combat==xp_before+10 and game.reward_receipts.size()==receipts_before+1,"Native kill grants one item/money/XP receipt")
	check(game.removed.has(native_id) and game.reward_receipts.has(receipt) and game.pending_rewards.size()==pending_before and game.energy==energy_before-5,"Current-floor removal/receipt committed once, direct item delivery and fee5 preserved")
	var duplicate: Dictionary=game.grant_reward(receipt,reward,true)
	check(duplicate.get("success",false) and duplicate.get("reason_code","")=="already_applied","Actual duplicate reward attempt is idempotent in the same valid namespace")
	for tick: int in range(8): driver.step()
	check(game.count("copper")==item_before+1 and game.reward_receipts.size()==receipts_before+1,"Killed actor cannot pay duplicate reward after recovery")
	check(game.money==money_before+5 and game.skills.combat==xp_before+10 and game.energy==energy_before-5 and game.current_dungeon_namespace()==ledger_namespace,"Deduplicated XP/money/fee and floor identity remain exact")
	guards.append({"guard":"native_sweep_and_single_reward","passed":failures.size()==start,"reward_evidence":{"scope":"Controlled transaction at real native mine entry; not natural encounter/AI or source optical acceptance","namespace":ledger_namespace,"floor":1,"generated_actor":generated,"controlled_target":target,"fixed_hero":origin,"ID_and_species_preserved":victim.id==generated.id and victim.kind==generated.kind,"native_knockback_on_hit_preserved":true,"receipt":receipt,"duplicate_result":duplicate,"energy_before":energy_before,"energy_after":game.energy,"item_before":item_before,"item_after":game.count("copper"),"money_before":money_before,"money_after":game.money,"xp_before":xp_before,"xp_after":game.skills.combat,"receipts_before":receipts_before,"receipts_after":game.reward_receipts.size(),"removed":game.removed.has(native_id),"remaining_actors":main.enemies.size()}})

func _guard_moving_mine() -> void:
	var start: int=failures.size()
	driver.release_all();main.ui.close();game.equipment=0;game.energy=100;game.action_rest=30
	main.set_region("mine",Vector2.ZERO,false,1,false)
	var chosen := Vector2.INF
	for y: int in range(2,int(main.world.data.height)-2):
		for x: int in range(2,int(main.world.data.width)-4):
			var point:=Vector2(x*32+16,y*32+16)
			if main.world.walkable(point) and main.world.walkable(point+Vector2(80,0)) and main.world.has_line_of_sight(point,point+Vector2(80,0)):
				chosen=point;break
		if chosen.is_finite(): break
	if not check(chosen.is_finite(),"Real generated mine has a clear initial AI observation corridor"):
		guards.append({"guard":"moving_mine","passed":false});return
	main.set_region("mine",chosen,false,1,false)
	# Declared nonlethal slime at50 observes entry into revised aligned boundary46.
	# The ordinary enemy factory supplies initial state; never replace its path
	# or nav_timer after setup, never override update_enemies or move its position.
	main.enemies.assign([_enemy("sword:moving",main.hero+Vector2(50,0))])
	driver.dt=1.0/60.0
	var fixture_spawn: Vector2=main.enemies[0].pos
	var fixture_nav_timer: float=main.nav_timer
	driver.steer(Vector2.RIGHT);driver.step();driver.release_all()
	await driver.tap_key(KEY_5)
	var fixed_hero: Vector2=main.hero
	var warm_start: Vector2=main.enemies[0].pos
	var warm_trace: Array[Dictionary]=[]
	var observed_native_move := false
	#45 native steps = bounded0.75 simulated seconds, covering normal0.5s cache.
	# Stop at the FIRST genuine move with a live path, not a favorable hit point.
	for warm_tick: int in range(45):
		var before_pos: Vector2=main.enemies[0].pos
		var before_timer: float=main.nav_timer
		var before_path: PackedVector2Array=main.enemies[0].path.duplicate()
		driver.step()
		var after_pos: Vector2=main.enemies[0].pos
		var after_path: PackedVector2Array=main.enemies[0].path.duplicate()
		var moved: float=after_pos.distance_to(before_pos)
		warm_trace.append({"native_tick":warm_tick+1,"dt":driver.dt,"hero":main.hero,"pos_before":before_pos,"pos_after":after_pos,"nav_timer_before":before_timer,"nav_timer_after":main.nav_timer,"path_before":before_path,"path_after":after_path,"moved":moved,"range_to_current_hero":after_pos.distance_to(main.hero)})
		check(main.hero==fixed_hero and main.world.region=="mine" and not main.ui.modal,"Native warmup stays on declared actor/floor with no input movement")
		if after_path.size()>1 and moved>0.01:
			observed_native_move=true;break
	if not check(observed_native_move,"Bounded native prep observes real path plus enemy motion before attack"):
		guards.append({"guard":"moving_mine","passed":false,"warmup_evidence":warm_trace,"fixture_nav_timer":fixture_nav_timer,"fixture_spawn":fixture_spawn});return
	var attack_start_pos: Vector2=main.enemies[0].pos
	var attack_start_range: float=attack_start_pos.distance_to(main.hero)
	if not check(attack_start_range>46.0,"Moving slime is still outside authored46 aligned boundary at begin; no position fitting"):
		guards.append({"guard":"moving_mine","passed":false,"warmup_evidence":warm_trace,"attack_start_pos":attack_start_pos,"attack_start_range":attack_start_range});return
	var energy_before: float=game.energy
	await driver.tap_key(KEY_SPACE)
	check(main.sword_active and main.sword_pending and main.sword_facing==Vector2.RIGHT and game.energy==energy_before-5,"Real E sword begins after observed native AI preparation, unchanged fee5")
	var captured_damage: float=main.action_damage
	var captured_facing: Vector2=main.sword_facing
	var hit_from := Vector2.INF
	var hit_at := Vector2.INF
	var expected := false
	var hp_before := 1000.0
	var contact_evidence: Dictionary={}
	var windup_trace: Array[Dictionary]=[]
	for tick: int in range(24):
		var next_crossing: bool=main.sword_pending and maxf(0,main.attack_timer-driver.dt)<=0.34-0.12
		var pre_pos: Vector2=main.enemies[0].pos
		var pre_timer: float=main.nav_timer
		var pre_path: PackedVector2Array=main.enemies[0].path.duplicate()
		if next_crossing:
			# Main0355 resolves sword FIRST (line420), AI later (line478).
			# Thus this pre-step position is the correct contact position; AI
			# movement from earlier ticks has happened, this tick's has NOT.
			hit_from=main.hero;hit_at=pre_pos
			var offset: Vector2=hit_at-hit_from
			check(absf(offset.y)<0.001,"Declared clear native AI corridor stays horizontal for independent analytic boundary")
			expected=offset.x>=7.0 and offset.x<=46.0 and absf(offset.y)<0.001 and main.world.has_line_of_sight(hit_from,hit_at)
			hp_before=main.enemies[0].hp
			contact_evidence={"native_tick":tick+1,"timer_before":main.attack_timer,"hero_before":hit_from,"enemy_before":hit_at,"nav_timer_before":pre_timer,"path_before":pre_path,"distance_before":offset.length(),"expected_hit":expected,"damage_captured":captured_damage,"order":"resolve_sword_hit before update_enemies in this same driver.step"}
		driver.step()
		windup_trace.append({"tick":tick+1,"next_crossing":next_crossing,"enemy_before":pre_pos,"enemy_after":main.enemies[0].pos,"nav_timer_before":pre_timer,"nav_timer_after":main.nav_timer,"path_before":pre_path,"path_after":main.enemies[0].path.duplicate(),"hp_after":main.enemies[0].hp,"pending_after":main.sword_pending})
		check(main.hero==fixed_hero,"Native action locks actor while target AI remains live")
		if not main.sword_pending: break
	check(hit_at.is_finite() and hit_at.distance_to(attack_start_pos)>0.1,"Unmodified native mine AI moved enemy during windup before contact")
	check(hit_at.is_finite() and hit_at.distance_to(hit_from)<46.0 and expected,"Observed native AI crosses outside46 to inside46 at the unchanged120ms event")
	check(main.enemies[0].hp==hp_before-(captured_damage if expected else 0.0),"Native current-position/LOS oracle, not frozen spawn target")
	var evidence: Dictionary={"fixture_spawn":fixture_spawn,"fixture_nav_timer":fixture_nav_timer,"warmup_start_pos":warm_start,"warmup_evidence":warm_trace,"attack_start_enemy":attack_start_pos,"attack_start_range":attack_start_range,"actual_precontact_hero":hit_from,"actual_precontact_enemy":hit_at,"contact_evidence":contact_evidence,"windup_evidence":windup_trace,"expected_hit":expected,"native_hp":main.enemies[0].hp,"actual_damage":captured_damage,"AI_overridden":false,"timer_or_path_mutated":false,"initial_spawn_fixture":chosen,"scope":"Controlled single nonlethal actor in real mine; native AI preparation/current-position transaction only, not natural encounter/FPS/optical approval"}
	for tick: int in range(24): driver.step()
	guards.append({"guard":"moving_mine","passed":failures.size()==start,"evidence":evidence})

func _guard_save() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("front24",60,"guard_save")
	if state.is_empty(): guards.append({"guard":"private_Save5_active_write_only","passed":false});return
	await _begin(state)
	for tick: int in range(3): await _step(state)
	var timer: float=main.attack_timer;var pending: bool=main.sword_pending
	check(game.save_game(),"Native Save5 write during active sword")
	var data: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(game.save_override)))
	check(data is Dictionary and int(data.get("version",-1))==5 and main.attack_timer==timer and main.sword_pending==pending,"Private Save5 is real and does not restart/consume contact")
	await _complete(state)
	guards.append({"guard":"private_Save5_active_write_only","passed":failures.size()==start,"load_roundtrip_claimed":false})

func _guard_death() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("front24",60,"guard_death")
	if state.is_empty(): guards.append({"guard":"native_enemy_death_cancel","passed":false});return
	await _begin(state)
	main.set_region("mine",Vector2.ZERO,false,1,false)
	# A second actual begin, then an already-winding native enemy deals damage.
	main.enemies.assign([_enemy("sword:death",main.hero)])
	main.enemies[0].windup=0.001;game.hp=1;game.energy=100;game.action_rest=30
	await driver.tap_key(KEY_SPACE)
	driver.step()
	check(main.world.region=="farm" and game.hp>0 and main.ui.modal and not main.sword_active and not main.sword_pending and main.attack_timer==0,"Native enemy/death recovery cancels sword; no presentation resurrection")
	check(game.energy==game.max_energy(),"Death uses native stamina recovery, distinct from ordinary cancellation refund")
	main.ui.close()
	guards.append({"guard":"native_enemy_death_cancel","passed":failures.size()==start})

func _guard_title() -> void:
	var start: int=failures.size()
	var state: Dictionary=await _arena("front24",60,"guard_title")
	if state.is_empty(): guards.append({"guard":"title_cancel_real_restart","passed":false});return
	await _begin(state)
	for tick: int in range(3): await _step(state)
	var enemy: Dictionary=main.enemies[0];var hp: float=enemy.hp
	await driver.tap_key(KEY_ESCAPE)
	check(await driver.activate_button("Menu principal"),"Real pause UI saves and returns to title")
	check(not main.started and not main.sword_active and not main.sword_pending and main.attack_timer==0,"Native title cancels active sword")
	for tick: int in range(25): driver.step()
	check(enemy.hp==hp and game.energy==95,"Title has no delayed hit/refund")
	var saved: bool=game.has_save()
	check(await driver.activate_button("Nova história"),"New story chosen through real title UI")
	if saved: check(await driver.activate_button("Iniciar nova jornada"),"Existing private save requires real confirmation")
	check(await driver.activate_button("Abrir a porta"),"Real prologue after title cancellation")
	check(main.started and not main.sword_active and not main.sword_pending and not main.sword_review_snapshot().enabled and game.equipment==0,"New story has no captured sword leakage")
	guards.append({"guard":"title_cancel_real_restart","passed":failures.size()==start,"had_private_save":saved})

func _finish(status: String) -> void:
	if driver!=null:
		for message: String in driver.failures: check(false,"RealInputDriver "+message)
		driver.release_all();driver.main=null;driver.tree=null;driver=null
	if is_instance_valid(main):
		check(main.sword_review_errors.is_empty(),"No selected sword source or draw error")
		check(main.melee_errors.is_empty(),"No revised geometry identity errors")
		if capture: check(main.sword_review_draws>0 and not focus_lost,"Own source actually drawn, focus intact")
	if capture and focus_armed:
		check(DisplayServer.window_is_focused(),"Focused after final readback")
		_focus_event("all_readbacks_finished");focus_armed=false
	var after: Dictionary=_hashes() if not before_sources.is_empty() else {}
	if not before_sources.is_empty(): check(after==before_sources,"Finite sources and normal baselines stable")
	var teardown: Dictionary={"released":true,"not_instantiated":true}
	if is_instance_valid(main): teardown=await Shutdown.shutdown(self,main);main=null;check(teardown.released,"Main/scene/audio released")
	var pack_restored := false
	if owns_progress:
		pack_restored=game.unpack(old_pack)
		check(pack_restored,"Restore pre-test autoload pack without personal file access")
		game.save_override=old_override
		for name: String in DirAccess.get_files_at(private_dir): check(DirAccess.remove_absolute(private_dir+"/"+name)==OK,"Remove owned private progress file")
		check(DirAccess.remove_absolute(private_dir)==OK,"Remove owned private namespace")
	var report: Dictionary={"schema":"lv_melee_E_starter_slime_Main_pilot01","scope":"Explicit revised E starter/slime logical capsule; twelve controlled contexts, ten lifecycle groups, native mine AI observation. Fixed-rate simulation, not FPS benchmark. Other profiles/normal/E1 not approved.","status":status,"passed":failures.is_empty() and status=="completed","checks":checks,"failures":failures,"capture":capture,"only60":only60,"cases":cases,"guards":guards,"rows":rows,"PNGs":png_count,"focus_lost":focus_lost,"focus_ledger":focus_ledger,"sources_before":before_sources,"sources_after":after,"teardown":teardown,"personal_save_accessed":false,"autoload_pack_restored":pack_restored,"private_save_override_restored":not owns_progress or game.save_override==old_override,"Save5_load_roundtrip_claimed":false,"publication":false,"E1_complete":false}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null: file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"cases":cases.size(),"guards":guards.size(),"PNGs":png_count,"report":output_root+"/report01.json"}))
	quit(0 if report.passed else 1)
