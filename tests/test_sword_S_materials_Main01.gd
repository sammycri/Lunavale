extends SceneTree
## Private S four-material controller, reusing approved S0 transactions and real input.
const PILOT_PATH := "res://scripts/review/main_sword_s_materials_probe01.gd"
const FREEZE := "res://docs/evidence/e1_sword_S_materials_Main_20261111/source_freeze01.json"
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const Contact=preload("res://scripts/review/melee_contact_s_materials01.gd")
const StarterContact=preload("res://scripts/review/melee_contact_s01.gd")
const MATERIAL_PATH="res://assets/art/action_v6/sword_s_materials01/fixture01.json"
const MATERIALS=["starter","copper","iron","lunar"]
const KEY_PROJECTIONS=["prepare","draw","prepare","prepare","impact","impact","brake","recover","prepare"]
const HIT_BY_TIER=["slime_hit","bat_hit","machine_hit","guardian_hit"]
const LOCAL_BODIES={"slime":Rect2(-10,-18,20,16),"bat":Rect2(-7,-25,14,18),"machine":Rect2(-12,-24,24,18),"guardian":Rect2(-29,-56,58,54)}
const MS=[0,16,40,80,120,160,215,280,330]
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
var only60 := false
var checks := 0
var failures: Array[String]=[]
var cases: Array[Dictionary]=[]
var guards: Array[Dictionary]=[]
var rows: Array[Dictionary]=[]
var focus_lost := false
var focus_armed := false
var focus_ledger: Array[Dictionary]=[]
var caption: Label
var png_count := 0
var material_catalog: Dictionary={}
var geometry_equivalence: Array[Dictionary]=[]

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
	private_dir="user://sword_S_materials_Main_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir)==OK,"Exclusive private namespace"): await _finish("setup_failed");return
	game.save_override=private_dir+"/initial.json";owns_progress=true
	if not check(not game.has_save(),"Initial private namespace has no fabricated save"): await _finish("setup_failed");return
	# Late load is essential: preload(Main-derived) before Game autoload is invalid.
	var script: Script = load(PILOT_PATH) as Script
	if not check(script!=null and script.can_instantiate(),"Deferred presentation subclass compiles"): await _finish("setup_failed");return
	var instance: Variant = script.new()
	if not check(instance is Node2D,"Presentation Main instance created"): await _finish("setup_failed");return
	main=instance;main.sword_review_enabled=true;main.sword_s_enabled=true;root.add_child(main);main.set_process(false)
	if not check(main.world!=null and main.ui!=null and main.art!=null and main.camera!=null and main.sword_review_source!=null and main.sword_review_source.valid and main.sword_s_source!=null and main.sword_s_source.valid and main.sword_s_source.material_valid,"Native Main and both accepted material sources initialized"): await _finish("setup_failed");return
	material_catalog=JSON.parse_string(FileAccess.get_file_as_string(MATERIAL_PATH))
	_geometry_equivalence()
	if not failures.is_empty():await _finish("geometry_failed");return
	driver=Driver.new(main,1.0/60.0)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if main.music!=null: main.music.set_volume(0)
	if capture and not await _focus_start(): await _finish("setup_failed");return
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		check(false,"Fresh title/prologue input failed; visible buttons: "+str(_buttons()));await _finish("setup_failed");return
	if not check(main.started and not main.ui.modal and game.equipment==0,"Actual new story starts starter0"): await _finish("setup_failed");return
	var layer := CanvasLayer.new();layer.layer=20;main.add_child(layer)
	caption=Label.new();caption.position=Vector2(12,88);caption.add_theme_color_override("font_color",Color("f3d1a0"));layer.add_child(caption)
	var rates: Array[int]=[]
	if only60:rates.append(60)
	else:rates.assign([30,60,144])
	for rate: int in rates:
		for tier: int in range(4):
			for scenario: String in [HIT_BY_TIER[tier],"limit_outside","empty"]:
				var label: String="%s_%s_%d"%[MATERIALS[tier],scenario,rate]
				var state: Dictionary=await _arena(scenario,rate,label,100.0,tier)
				if state.is_empty() or not failures.is_empty():await _finish("case_setup_failed");return
				state.continuous=scenario==HIT_BY_TIER[tier]
				await _begin(state);await _complete(state);cases.append(_summary(state))
				if not failures.is_empty():await _finish("case_failed");return
	for guard: Callable in [_guard_energy_reentry,_guard_frozen_inputs,_guard_pause,_guard_contexts,_guard_native_reward,_guard_native_AI]:
		await guard.call()
		if not failures.is_empty():await _finish("guard_failed");return
	check(cases.size()==12*rates.size(),"Four materials by hit/outside/empty per native controller rate")
	check(geometry_equivalence.size()==240,"240 independent differential geometry comparisons")
	check(guards.size()==6,"Six actual guard groups, no inherited E matrix relabeled")
	await _finish("completed")
func _buttons() -> Array[String]:
	var result: Array[String] = []
	if is_instance_valid(main) and is_instance_valid(main.ui.panel):
		for button: Button in main.ui.panel.find_children("*","Button",true,false):
			if button.is_visible_in_tree(): result.append(button.text)
	return result

func _enemy(kind: String,id: String,at: Vector2,hp: float=1000.0) -> Dictionary:
	return {"id":id,"kind":kind,"pos":at,"hp":hp,"max_hp":hp,"cooldown":10.0,"windup":0.0,"hurt":0.0,"path":PackedVector2Array(),"moving":false,"anim_time":0.0}

func _arena(scenario: String,rate: int,label: String,energy: float=100.0,tier: int=0) -> Dictionary:
	driver.release_all();main.ui.close();game.save_override=private_dir+"/"+label+".json"
	game.equipment=tier;game.skills.combat=0;game.food_buff=0;game.hunger=100;game.hp=game.max_hp();game.energy=100;game.action_rest=30;game.minutes=480
	main.set_region("farm",Vector2(640,640),false)
	# Controlled initial farm arena; no claim of intact-map AI/natural encounter.
	for field: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:main.world.get(field).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.world.refresh_resource_navigation()
	driver.dt=1.0/60.0;var arrival: Vector2=main.hero
	driver.steer(Vector2.DOWN)
	for tick: int in range(16):driver.step()
	driver.release_all();driver.step();await driver.settle(2)
	if not check(main.hero.y>arrival.y+20 and main.facing==Vector2.DOWN,"Real down movement before S gesture "+label):return {}
	await driver.tap_key(KEY_5)
	if not check(main.tool==4 and main.world.walkable(main.hero),"Real sword selection/free origin "+label):return {}
	var kind: String=scenario.trim_suffix("_hit") if scenario.ends_with("_hit") else "slime"
	var local: Rect2=LOCAL_BODIES[kind];var offset:=Vector2(0,-local.position.y+5)
	if scenario in ["limit_inside","limit_outside"]:offset=Vector2(0,Contact.B.y+Contact.RADIUS+18+(-1.0/64.0 if scenario=="limit_inside" else 1.0/64.0))
	elif scenario=="lateral":offset=Vector2(-17,6)
	elif scenario=="behind":offset=Vector2(0,-20)
	if scenario!="empty":main.enemies.append(_enemy(kind,"S_controlled:"+label,main.hero+offset))
	var wall:=Rect2()
	if scenario=="blocked":wall=Rect2(main.hero+Vector2(-16,12),Vector2(32,4));main.world.obstacles.append(wall)
	if scenario!="empty" and not check(main.world.has_line_of_sight(main.hero,main.enemies[0].pos)==(scenario!="blocked"),"Declared native LOS classification "+label):return {}
	driver.dt=1.0/rate;game.energy=energy;game.action_rest=30
	return {"case":label,"tier":tier,"scenario":scenario,"kind":kind,"rate":rate,"origin":main.hero,"arrival":arrival,"initial_enemy":main.hero+offset,"wall":wall,"expected_hit":scenario.ends_with("_hit") or scenario=="limit_inside","expected_hp":0.0 if scenario=="empty" else 1000.0,"energy_before":float(game.energy),"damage":14.0+float(tier)*8.0,"captured_damage":0.0,"captured_tier":0,"tokens":0,"hp_changes":0,"began":false,"ticks":0,"keys":[],"contacts":[],"capture":capture and rate==60,"items_before":game.inventory.duplicate(true),"money_before":int(game.money),"skills_before":game.skills.duplicate(true),"E_history_before":main.melee_records.size(),"scope":"Controlled static farm. One hit species per material plus slime outside/empty; no natural encounter or lethal fabricated-ID claim."}
func _health() -> float:return float(main.enemies[0].hp) if not main.enemies.is_empty() else 0.0
func _begin(state: Dictionary) -> void:
	await _record(state,"idle_before");await driver.tap_key(KEY_SPACE)
	state.began=main.sword_active;state.captured_damage=float(main.action_damage);state.captured_tier=int(main.action_equipment_tier)
	check(main.sword_active and main.sword_pending and main.attack_timer==.34,"Real Space starts340/pending "+str(state.case))
	check(game.energy==float(state.energy_before)-5 and main.action_damage==state.damage and main.action_equipment_tier==int(state.tier) and main.sword_facing==Vector2.DOWN,"Native upfront5/damage/tier/direction captured")
	check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"No invented sword WorkIntent")
	var shown: Dictionary=main.sword_s_snapshot()
	check(shown.enabled and shown.valid and shown.frame==0 and shown.pose.commands.size()==1,"Own S source begins at whole canonical idle, no legacy second sword")
	check(shown.state.profile==Contact.capture("down",int(state.tier)) and shown.state.origin_at_begin==state.origin and shown.state.token_pending and shown.state.resolve_count==0,"Own profile/origin/token captured")
	_assert_material(shown,int(state.tier));state.keys.append(0);await _record(state,"action_start")
func _step(state: Dictionary) -> void:
	var active: bool=main.started and not main.ui.modal;var pending: bool=main.sword_pending
	var crossing: bool=active and pending and maxf(0,main.attack_timer-driver.dt)<=.34-.12
	var hp_before: float=_health();var pre: Vector2=main.enemies[0].pos if not main.enemies.is_empty() else Vector2.INF
	var pushed: Vector2=main.world.move_actor(pre,(pre-main.hero).normalized()*12) if crossing and state.expected_hit else pre
	if crossing:
		if state.expected_hit:state.expected_hp=float(state.expected_hp)-float(state.captured_damage)
		await _record(state,"before_contact")
	driver.step();state.ticks=int(state.ticks)+1
	if pending and not main.sword_pending:
		state.tokens=int(state.tokens)+1;check(crossing,"Only real120 crossing consumes native pending")
		var own: Dictionary=main.sword_s_snapshot()
		check(own.enabled and own.valid and own.frame==4 and own.state.resolve_count==1 and not own.state.token_pending,"Own source120 and token consumed before callbacks")
		state.contacts=own.state.contacts.duplicate(true);state.callback_evidence=main.s_probe_callbacks.duplicate(true)
		check(state.contacts.size()==(0 if state.scenario=="empty" else 1),"Exactly actual victim count in current action, empty stays empty")
		if state.scenario!="empty":
			var event: Dictionary=state.contacts[0];var local: Rect2=LOCAL_BODIES[str(state.kind)];var body:=Rect2(pre+local.position,local.size)
			check(event.enemy_before==pre and event.origin==state.origin and event.kind==state.kind and event.geometry.body==body,"Current enemy position/body evaluated before knockback")
			check(event.admitted==state.expected_hit and event.LOS==(state.scenario!="blocked") and event.profile==Contact.capture("down",int(state.tier)),"Independent scenario/LOS/profile agrees")
			check(event.token_consumed_before_callbacks and main.enemies[0].pos==pushed,"Token first; native collision-aware12px push only on admission")
			if event.admitted:check(Contact.Backend.closed_contains(body,event.point_before_knockback),"Witness belongs to actual pre-knockback body")
		await _record(state,"after_contact")
	if _health()!=hp_before:state.hp_changes=int(state.hp_changes)+1
	check(_health()==float(state.expected_hp),"Independent per-tick HP expectation "+str(state.case))
	check(main.hero==state.origin and game.energy==float(state.energy_before)-5,"No actor/target fit; one cost5 and no refund")
	if main.sword_active:
		var shown: Dictionary=main.sword_s_snapshot();var motion: Dictionary=main.motion_snapshot();var wanted: int=0
		for i: int in range(MS.size()):
			if .34-main.attack_timer>=float(MS[i])/1000.0:wanted=i
		check(shown.enabled and shown.valid and shown.frame==wanted and shown.source_loads==1 and shown.material_loads==1 and shown.cached_sources==46,"Actual340 clock chooses own S key/cache")
		check(motion.equipment_kind=="sword" and motion.direction=="down" and int(motion.equipment_tier)==int(state.captured_tier) and main.action_damage==state.captured_damage,"Captured S presentation/damage remain fixed")
		_assert_material(shown,int(state.captured_tier))
		if not state.keys.has(wanted):state.keys.append(wanted)
	await _record(state,"active" if main.sword_active else "idle_after")
func _complete(state: Dictionary) -> void:
	if not state.began:return
	for tick: int in range(ceili(.34*float(state.rate))+2):
		await _step(state)
		if not main.sword_active:break
	check(not main.sword_active and not main.sword_pending and main.attack_timer==0 and int(state.tokens)==1,"Native completion and one event token")
	check(state.hp_changes==(1 if state.expected_hit else 0) and state.keys==[0,1,2,3,4,5,6,7,8],"One independent HP mutation and all nine controller keys")
	check(main._s_action.is_empty() and main.melee_records.size()==int(state.E_history_before),"S state discarded at completion; no append to E history")
	check(game.inventory==state.items_before and int(game.money)==state.money_before and game.skills==state.skills_before,"Nonlethal static contexts grant no fake rewards")
	for tick: int in range(2):driver.step()
	await _record(state,"idle_bookend")
	var origin: Vector2=main.hero;driver.steer(Vector2.UP);driver.step();driver.release_all()
	check(main.hero.y<origin.y and not main.sword_active,"Native movement unlock after340")
	var saved: bool=game.save_game();var packed: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(game.save_override))) if saved else null
	check(saved and packed is Dictionary and int(packed.get("version",-1))==5 and int(packed.get("equipment",-1))==int(game.equipment),"Actual private Save5 write persists current global material")
	state.private_save={"path":str(game.save_override),"sha256":FileAccess.get_sha256(str(game.save_override)),"version":5}
func _summary(state: Dictionary) -> Dictionary:
	var result: Dictionary=state.duplicate(true);result.hp_final=_health();result.energy_final=game.energy;result.completed=not main.sword_active and state.tokens==1;return result
func _record(state: Dictionary,stage: String) -> void:
	var shown: Dictionary=main.sword_s_snapshot();var motion: Dictionary=main.motion_snapshot()
	var row: Dictionary={"case":state.case,"tier":state.tier,"scenario":state.get("scenario","native"),"rate":state.rate,"stage":stage,"tick":state.ticks,"timer":main.attack_timer,"elapsed":.34-main.attack_timer if main.sword_active else .34 if state.began else 0.0,"world_elapsed":main.elapsed,"active":main.sword_active,"pending":main.sword_pending,"modal":main.ui.modal,"hero":[main.hero.x,main.hero.y],"energy":game.energy,"player_hp":game.hp,"enemy_hp":_health(),"enemies":main.enemies.duplicate(true),"source":shown,"motion":motion,"S_sequence":main.sword_s_sequence,"E_history_size":main.melee_records.size(),"probe":main.s_probe_last_draw.duplicate(true),"callback_probe":main.s_probe_callbacks.duplicate(true),"PNG":""}
	var keep: bool=stage in ["idle_before","before_contact","after_contact","idle_bookend","after_cancel","tint"]
	row.region=main.world.region;row.floor=main.world.floor_index;row["namespace"]=game.current_dungeon_namespace();row.camera_world=main.camera.global_position
	if state.get("continuous",false) and stage in ["action_start","active","idle_after"]:keep=true # Real60Hz sequence, not repeated static reconstruction.
	var expected_tint: Color=Color(1,.65,.6) if main.damage_flash_timer>0 and int(main.elapsed*15)%2==0 else Color.WHITE
	row.native_expected_tint=[expected_tint.r,expected_tint.g,expected_tint.b,expected_tint.a]
	if bool(state.get("capture",false)) and keep:
		caption.text="SWORD S / "+str(MATERIALS[int(state.tier)])+" | "+str(state.case)+" | "+stage+" | "+str(row.elapsed)+"s | K"+str(shown.frame)
		var draws_before: int=main.sword_s_draws;main.queue_redraw()
		for tick: int in range(2):await process_frame
		await RenderingServer.frame_post_draw
		check(DisplayServer.window_is_focused() and not focus_lost and not main._app_interrupted,"Focused actual controller readback")
		check(main.elapsed==float(row.world_elapsed) and main.attack_timer==float(row.timer),"Readback does not advance native action/world")
		if shown.enabled:
			var probe: Dictionary=main.s_probe_last_draw
			check(main.sword_s_draws>draws_before and probe.frame==shown.frame and int(probe.tier)==int(state.tier),"Fresh own S draw selects actual captured material")
			check(probe.equipment_paths==_expected_paths(int(shown.frame),int(state.tier)),"Fresh delegated draw uses exact captured projection")
			check(probe.tint==expected_tint,"Fresh draw uses current native red or white blink phase")
		row.probe=main.s_probe_last_draw.duplicate(true);row.actual_draws=main.sword_s_draws
		var image: Image=root.get_texture().get_image();check(image.get_size()==Vector2i(960,540),"Native960x540 viewport")
		var path: String=output_root+"/%03d_%s_%s.png"%[png_count,str(state.case),stage]
		check(image.save_png(path)==OK,"Save actual controller original");row.PNG=path;row.PNG_sha256=FileAccess.get_sha256(path)
		var screen: Vector2=driver.world_to_screen(main.hero);row.hero_screen=[screen.x,screen.y];row.actor_crop=[floori(screen.x)-48,floori(screen.y)-80,96,104];png_count+=1
	rows.append(row)
func _expected_paths(key: int,tier: int) -> Array[String]:
	var paths: Array[String]=[]
	if key in [0,8]:return paths
	var projection: String=KEY_PROJECTIONS[key]
	var path: String=material_catalog.starter_paths[projection] if tier==0 else material_catalog.gear_paths[MATERIALS[tier]][projection]
	paths.append(path)
	return paths

func _assert_material(shown: Dictionary,tier: int) -> void:
	if not check(shown.enabled and shown.valid and shown.captured_tier==tier and shown.source_loads==1 and shown.material_loads==1 and shown.cached_sources==46,"Captured tier uses finite 46-texture S source"):
		return
	var key: int=int(shown.frame)
	var starter: Dictionary=main.sword_s_source.prepare_key(key,main.hero)
	var selected: Dictionary=shown.pose.duplicate(true)
	var observed: Array[String]=[]
	for command: Dictionary in selected.commands:
		if command.kind=="equipment":
			observed.append(command.path)
			command.path=material_catalog.starter_paths[KEY_PROJECTIONS[key]]
	check(observed==_expected_paths(key,tier),"Only the approved captured material projection is visible at current key")
	check(starter.commands==selected.commands and starter.working_edge==selected.working_edge and starter.primary_error==selected.primary_error and starter.contact_error==selected.contact_error,"Selected material preserves starter body order, grip and edge")

func _geometry_equivalence() -> void:
	for origin: Vector2 in [Vector2.ZERO,Vector2(688.125,576.375),Vector2(-811.25,1532.125)]:
		for kind: String in LOCAL_BODIES:
			for offset: Vector2 in [Vector2(0,23),Vector2(-17,6),Vector2(0,-20),Vector2(0,31.40625),Vector2(0,31.421875)]:
				var expected: Dictionary=StarterContact.evaluate(StarterContact.capture("down",0),origin,kind,origin+offset)
				for tier: int in range(4):
					var profile: Dictionary=Contact.capture("down",tier)
					var actual: Dictionary=Contact.evaluate(profile,origin,kind,origin+offset)
					check(profile.tier==tier and actual==expected,"Full existing S0 body/witness exact after material identity validation")
					geometry_equivalence.append({"kind":kind,"tier":tier,"origin":origin,"offset":offset,"matched":actual==expected})
	for tier: Variant in [-1,4,1.0,true,"1"]:check(Contact.capture("down",tier).is_empty(),"Malformed material tier rejected")
	check(Contact.capture("right",0).is_empty(),"Other view excluded from the S material profile")
	var bad: Dictionary=Contact.capture("down",1);bad.revision=99
	check(not Contact.evaluate(bad,Vector2.ZERO,"slime",Vector2.ZERO).valid,"Invalid material profile refused")

func _guard_energy_reentry() -> void:
	var start: int=failures.size()
	for tier: int in range(4):
		var low: Dictionary=await _arena("empty",60,"guard_energy_%d"%tier,4.0,tier)
		if low.is_empty():return
		var sequence: int=main.sword_s_sequence;await driver.tap_key(KEY_SPACE)
		check(not main.sword_active and not main.sword_pending and game.energy==4 and main.sword_s_sequence==sequence and main._s_action.is_empty(),"Low energy rejects every material without fee, token or pose")
	var state: Dictionary=await _arena("slime_hit",60,"guard_token_reentry",100.0,3)
	if state.is_empty():return
	state.capture=false;main.s_probe_reenter=true
	await _begin(state);var hp: float=_health();var own: Dictionary=main._s_action.duplicate(true)
	main.resolve_sword_hit();check(_health()==hp and main._s_action==own and main.sword_pending,"Premature resolver invocation cannot consume pending token")
	await driver.tap_key(KEY_SPACE);check(game.energy==95 and main.attack_timer==.34,"Repeated real input cannot start overlapping action")
	await _complete(state)
	check(main.s_probe_reentered==1 and state.callback_evidence.size()==1 and not state.callback_evidence[0].token_pending and state.callback_evidence[0].resolve_count==1,"Lunar real hit callback reenters only after token consumed; no duplicate damage")
	guards.append({"guard":"all_material_energy_and_lunar_token_before_reentry","passed":failures.size()==start,"action":_summary(state)})

func _guard_frozen_inputs() -> void:
	var start: int=failures.size()
	var evidence: Array[Dictionary]=[]
	var prices: Array[int]=[100,200,300]
	var ingredients: Array[Dictionary]=[{"copper":5,"wood":4},{"iron":6,"wood":6},{"crystal":8,"gear":2}]
	for tier: int in range(3):
		var state: Dictionary=await _arena("slime_hit",60,"guard_upgrade_%d"%tier,100.0,tier)
		if state.is_empty():return
		state.capture=false
		game.money=1000
		for item: String in ["copper","wood","iron","crystal","gear"]:game.inventory[item]=20
		var expected: Dictionary=game.inventory.duplicate(true)
		for item: String in ingredients[tier]:expected[item]=int(expected[item])-int(ingredients[tier][item])
		await _begin(state)
		var profile: Dictionary=main._s_action.profile.duplicate(true)
		var sequence: int=main.sword_s_sequence
		check(game.upgrade() and game.equipment==tier+1 and game.money==1000-prices[tier] and game.inventory==expected,"Real paid upgrade consumes exact native cost")
		await driver.tap_key(KEY_6);await driver.mouse_click_world(main.hero-Vector2(0,90))
		check(main.facing.y<0 and main.tool==5 and main.sword_s_sequence==sequence and main.sword_facing==Vector2.DOWN and main.action_equipment_tier==tier and main.action_damage==14.0+tier*8 and main._s_action.profile==profile,"Real slot/pointer/upgrade cannot alter active direction, profile, tier or damage")
		state.items_before=game.inventory.duplicate(true);state.money_before=game.money
		await _complete(state)
		var old_action: Dictionary=_summary(state)
		var victim: Dictionary=main.enemies[0]
		var before_approach: Vector2=main.hero
		var victim_after_first: Vector2=victim.pos
		driver.steer(Vector2.DOWN)
		for tick: int in range(12):
			if victim.pos.y-main.hero.y<=25.0:break
			driver.step()
		driver.release_all();driver.step()
		var offset: Vector2=victim.pos-main.hero
		check(main.hero.y>before_approach.y and victim.pos==victim_after_first and absf(offset.x)<0.01 and offset.y>18.0 and offset.y<=25.0 and main.facing==Vector2.DOWN and main.world.has_line_of_sight(main.hero,victim.pos),"Real re-approach after knockback, without fitting enemy position")
		await driver.tap_key(KEY_5)
		var next: Dictionary=state.duplicate(true)
		next.case="guard_upgraded_next_%d"%(tier+1);next.tier=tier+1
		next.origin=main.hero;next.initial_enemy=victim.pos;next.damage=14.0+(tier+1)*8
		next.energy_before=float(game.energy);next.expected_hp=_health()
		next.tokens=0;next.hp_changes=0;next.began=false;next.ticks=0;next.keys=[];next.contacts=[]
		next.items_before=game.inventory.duplicate(true);next.money_before=game.money;next.skills_before=game.skills.duplicate(true)
		await _begin(next);await _complete(next)
		check(next.captured_tier==tier+1 and next.captured_damage==14.0+(tier+1)*8,"Next actual S attack selects paid material and corresponding damage")
		evidence.append({"from":tier,"to":tier+1,"price":prices[tier],"ingredients":ingredients[tier],"first":old_action,"next":_summary(next),"reapproach_from":before_approach,"victim_after_first":victim_after_first})
	guards.append({"guard":"three_paid_upgrades_preserve_active_and_next_S_material","passed":failures.size()==start,"transactions":evidence})

func _guard_pause() -> void:
	var start: int=failures.size()
	for after: bool in [false,true]:
		var tier: int=3 if after else 0
		var state: Dictionary=await _arena("slime_hit",60,"guard_pause_"+str(after),100.0,tier)
		if state.is_empty():return
		state.capture=false;await _begin(state)
		for tick: int in range(9 if after else 3):await _step(state)
		await driver.tap_key(KEY_ESCAPE);var timer: float=main.attack_timer;var hp: float=_health();var own: Dictionary=main._s_action.duplicate(true)
		for tick: int in range(6):driver.step()
		check(main.ui.modal and main.attack_timer==timer and _health()==hp and main._s_action==own,"Actual pause freezes native timer/Sstate/effects")
		check(game.save_game() and main.attack_timer==timer,"Private Save5 during pause leaves contact pending/completed unchanged")
		await driver.tap_key(KEY_ESCAPE);await _complete(state)
	guards.append({"guard":"real_pause_before_after_contact_and_private_Save5","passed":failures.size()==start})
func _guard_contexts() -> void:
	var start: int=failures.size()
	var evidence: Array[Dictionary]=[]
	for tier: int in range(4):
		for after: bool in [false,true]:
			var state: Dictionary=await _arena("slime_hit",60,"guard_map_%d_%s"%[tier,str(after)],100.0,tier)
			if state.is_empty():return
			state.capture=capture
			await _begin(state)
			main.damage_flash_timer=.3
			for tick: int in range(9 if after else 2):await _step(state)
			var red: bool=not after
			for tick: int in range(4):
				if (int(main.elapsed*15)%2==0)==red:break
				await _step(state)
			check(main.damage_flash_timer>0 and (int(main.elapsed*15)%2==0)==red and main.sword_pending==(not after),"Native clock reaches requested red before contact or white after contact")
			await _record(state,"tint")
			var actual: Dictionary=main.s_probe_last_draw.duplicate(true)
			var victim: Dictionary=main.enemies[0];var hp: float=victim.hp
			check(hp==1000.0-(14.0+tier*8 if after else 0.0),"Before/after contact target HP follows captured material")
			main.set_region("forest",main.hero,false)
			check(not main.sword_active and not main.sword_pending and main._s_action.is_empty() and not main.sword_s_snapshot().enabled,"Same-call map cancellation clears source/contact/FX state")
			await _record(state,"after_cancel")
			for tick: int in range(24):driver.step()
			check(victim.hp==hp and game.energy==95,"No delayed damage/refund after map cancel")
			evidence.append({"tier":tier,"after_contact":after,"expected_red":red,"gpu_checked":capture,"actual_draw":actual})
	var state: Dictionary=await _arena("slime_hit",60,"guard_title",100.0,3)
	if state.is_empty():return
	state.capture=false;await _begin(state)
	for tick: int in range(3):await _step(state)
	await driver.tap_key(KEY_ESCAPE)
	check(await driver.activate_button("Menu principal"),"Actual pause Menu principal/save callback")
	check(not main.started and main._s_action.is_empty() and not main.sword_active,"Title immediately clears transient Sstate")
	check(await driver.activate_button("Continuar") and main.started and main._s_action.is_empty() and game.equipment==3,"Real private Save5 continues lunar equipment without transient attack")
	guards.append({"guard":"all_material_native_tint_map_cancel_and_lunar_continue","passed":failures.size()==start,"subcontexts":evidence,"map_UI_route_claimed":false})

func _native_corridor(floor_number: int) -> Vector2:
	main.set_region("mine",Vector2.ZERO,false,floor_number,false)
	for y: int in range(2,int(main.world.data.height)-5):
		for x: int in range(2,int(main.world.data.width)-2):
			var p:=Vector2(x*32+16,y*32+16);var clear: bool=main.world.has_line_of_sight(p,p+Vector2(0,80))
			for dy: int in range(0,81,4):clear=clear and main.world.walkable(p+Vector2(0,dy))
			if clear:return p
	return Vector2.INF
func _guard_native_reward() -> void:
	var start: int=failures.size();driver.release_all();main.ui.close();game.save_override=private_dir+"/guard_reward.json";game.equipment=3;game.energy=100;game.action_rest=30;game.hp=game.max_hp()
	game.set_flag("talk_rony");main.show_mine_entry(false)
	if not check(await driver.activate_button("Entrar no piso 1"),"Actual native mine entry/reward namespace"):return
	var chosen: Vector2=_native_corridor(1)
	if not check(chosen.is_finite(),"Intact generated mine has predeclared vertical corridor"):return
	main.set_region("mine",chosen,false,1,false)
	var generated: Dictionary={}
	for actor: Dictionary in main.enemies:
		if actor.kind=="slime" and game._valid_current_dungeon_id(str(actor.id)):generated=actor.duplicate(true);break
	if not check(not generated.is_empty(),"Generated native slime ID/species"):return
	driver.dt=1.0/60.0;main.enemies.clear();driver.steer(Vector2.DOWN);driver.step();driver.release_all();await driver.tap_key(KEY_5)
	var origin: Vector2=main.hero;var victim: Dictionary=generated.duplicate(true);victim.pos=origin+Vector2(0,23);victim.hp=1.0;victim.cooldown=10.0;victim.windup=0.0;victim.path=PackedVector2Array();main.enemies.assign([victim])
	var dungeon_namespace: String=game.current_dungeon_namespace();var id: String=victim.id;var receipt: String="combat:"+dungeon_namespace+":"+id
	game.inventory.copper=game.MAX_COUNT;var money: int=game.money;var xp: int=game.skills.combat;var n: int=game.pending_rewards.size();var energy: float=game.energy
	await driver.tap_key(KEY_SPACE)
	check(main.action_equipment_tier==3 and main._s_action.profile==Contact.capture("down",3),"Real generated-ID reward action captured lunar")
	for tick: int in range(24):driver.step()
	check(main.enemies.is_empty() and game.removed.has(id) and game.reward_receipts.has(receipt) and game.pending_rewards.size()==n+1,"Native generated-ID kill commits removal and pending receipt at full capacity")
	check(game.count("copper")==game.MAX_COUNT and game.money==money and game.skills.combat==xp+10 and game.energy==energy-5,"Capacity preserves item/money pending, XPonce/cost5 immediate")
	var reward: Dictionary={"source":"combat","items":{"copper":1},"money":5,"removed_id":id,"xp":{"combat":10},"flags":{}}
	var duplicate: Dictionary=game.grant_reward(receipt,reward,true)
	check(duplicate.success and duplicate.reason_code=="already_applied" and game.pending_rewards.size()==n+1 and game.skills.combat==xp+10,"Receipt retry is idempotent")
	game.inventory.copper=game.MAX_COUNT-1;var claimed: Dictionary=game.claim_pending_rewards()
	check(claimed.success and not game.pending_rewards.has(receipt) and game.count("copper")==game.MAX_COUNT and game.money==money+5 and game.skills.combat==xp+10,"Real claim delivers pending once after freeing capacity")
	check(game.save_game(),"Actual private Save5 persists generated-ID transaction")
	guards.append({"guard":"real_generated_slime_reward_capacity_receipt_claim","passed":failures.size()==start,"generated_actor":generated,"namespace":dungeon_namespace,"receipt":receipt,"initial_target":origin+Vector2(0,23),"fixed_hero":origin,"scope":"Controlled HP1/initial23/cooldown10, native ID/reward; not natural encounter or all-species reward campaign."})
func _guard_native_AI() -> void:
	var start: int=failures.size();driver.release_all();main.ui.close();game.save_override=private_dir+"/guard_AI.json";game.equipment=3;game.energy=100;game.action_rest=30;game.hp=game.max_hp()
	var chosen: Vector2=_native_corridor(1)
	if not check(chosen.is_finite(),"Intact mine vertical observation corridor"):return
	main.set_region("mine",chosen,false,1,false);var generated: Dictionary={}
	for actor: Dictionary in main.enemies:
		if actor.kind=="slime" and game._valid_current_dungeon_id(str(actor.id)):generated=actor.duplicate(true);break
	if not check(not generated.is_empty(),"Second live generated slime ID"):return
	main.enemies.clear();driver.dt=1.0/60.0;driver.steer(Vector2.DOWN);driver.step();driver.release_all();await driver.tap_key(KEY_5)
	var origin: Vector2=main.hero;var victim: Dictionary=generated.duplicate(true);victim.pos=origin+Vector2(0,40);victim.hp=1000.0;victim.max_hp=1000.0;victim.cooldown=10.0;victim.windup=0.0;main.enemies.assign([victim])
	var warm: Array[Dictionary]=[];var moved: bool=false
	for tick: int in range(45):
		var pre: Vector2=victim.pos;driver.step();warm.append({"before":pre,"after":victim.pos,"path":victim.path.duplicate(),"nav_timer":main.nav_timer})
		if Vector2(victim.pos).distance_to(pre)>.01 and victim.path.size()>1:moved=true;break
	if not check(moved,"Bounded warmup observes FIRST real native AI move, no hit-point fitting"):return
	var at_begin: Vector2=victim.pos;var energy: float=game.energy;await driver.tap_key(KEY_SPACE);var damage: float=main.action_damage;var evidence: Dictionary={}
	for tick: int in range(24):
		var crossing: bool=main.sword_pending and maxf(0,main.attack_timer-driver.dt)<=.22;var pre: Vector2=victim.pos;var hp: float=victim.hp
		var expected: Dictionary=StarterContact.evaluate(StarterContact.capture("down",0),main.hero,"slime",pre);var los: bool=main.world.has_line_of_sight(main.hero,pre)
		driver.step()
		check(main.hero==origin,"Live native AI gesture has fixed real actor")
		if crossing:
			var own: Dictionary=main.sword_s_snapshot();check(own.enabled and own.state.contacts.size()==1,"Actual AI event exists at native120")
			var event: Dictionary=own.state.contacts[0];var admitted: bool=expected.hit and los
			check(event.profile==Contact.capture("down",3) and main.action_equipment_tier==3,"Live generated enemy checks actual lunar capture")
			check(event.enemy_before==pre and event.geometry==expected and event.LOS==los and event.admitted==admitted,"Current pre-AI-tick geometry/LOS, not begin snapshot, decides contact")
			check(victim.hp==hp-(damage if admitted else 0),"Live native HP matches current-position predicate")
			evidence={"begin":at_begin,"precontact":pre,"event":event.duplicate(true),"post_same_tick_AI":victim.pos,"expected_from_approved_pure_helper":admitted};break
	check(not evidence.is_empty() and Vector2(evidence.precontact).distance_to(at_begin)>.01,"AI genuinely moves during windup")
	for tick: int in range(24):driver.step()
	check(not main.sword_active and main._s_action.is_empty() and game.energy==energy-5,"Live gesture completes with bounded state and native fee")
	guards.append({"guard":"one_live_generated_slime_AI_current_position","passed":failures.size()==start,"scope":"Controlled initial40/HP1000/cooldown10. No path/nav_timer/AI override or mid-action position mutation; hit outcome observed, not forced.","warmup":warm,"contact":evidence})
func _finish(status: String) -> void:
	if driver!=null:
		for message: String in driver.failures: check(false,"RealInputDriver "+message)
		driver.release_all();driver.main=null;driver.tree=null;driver=null
	if is_instance_valid(main):
		check(main.sword_review_errors.is_empty(),"No selected sword source or draw error")
		check(main.melee_errors.is_empty() and main.sword_s_errors.is_empty(),"No inherited or own S identity/source errors")
		if capture: check(main.sword_s_draws>0 and not focus_lost,"Own S source actually drawn, focus intact")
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
	var report: Dictionary={"schema":"lv_sword_S_four_material_Main01","scope":"Private S×4: 36 controlled material hit/outside/empty contexts at30/60/144 or12GPU60. Four species nonlethal; six native guard groups. 240 pure S0 equivalence comparisons. One generated slime lunar pending reward and one lunar live-AI observation only. No all-species AI/reward, natural encounter, FPS, normal or E1 approval.","status":status,"passed":failures.is_empty() and status=="completed","checks":checks,"failures":failures,"capture":capture,"only60":only60,"cases":cases,"guards":guards,"geometry_equivalence":geometry_equivalence,"rows":rows,"PNGs":png_count,"focus_lost":focus_lost,"focus_ledger":focus_ledger,"sources_before":before_sources,"sources_after":after,"teardown":teardown,"personal_save_accessed":false,"autoload_pack_restored":pack_restored,"private_save_override_restored":not owns_progress or game.save_override==old_override,"Save5_load_roundtrip_claimed":"private_lunar_title_continue_only","publication":false,"E1_complete":false}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null: file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"cases":cases.size(),"guards":guards.size(),"PNGs":png_count,"report":output_root+"/report01.json"}))
	quit(0 if report.passed else 1)
