extends SceneTree
## Focused SW native controller for slime/bat, preserving accepted S and E wiring.
const PILOT_PATH := "res://scripts/review/main_sword_sw_probe01.gd"
const FREEZE := "res://docs/evidence/e1_sword_SW_contact_Main_20261111/source_freeze01.json"
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const Contact=preload("res://scripts/review/melee_contact_s_sw01.gd")
const ARC_FIXTURE="res://assets/art/action_v6/sword_own_arc6_source01/fixture03.json"
const SOUTH_FIXTURE="res://assets/art/action_v6/sword_s_materials01/fixture01.json"
const MATERIALS=["starter","copper","iron","lunar"]
const S_PROJECTIONS=["prepare","draw","prepare","prepare","impact","impact","brake","recover","prepare"]
const SW:=Vector2(-0.7071067811865475,0.7071067811865475)
const LOCAL_BODIES={"slime":Rect2(-10,-18,20,16),"bat":Rect2(-7,-25,14,18),"machine":Rect2(-12,-24,24,18),"guardian":Rect2(-29,-56,58,54)}
const SCENARIOS=["slime_approach","bat_approach","far","blocked","empty"]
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
var arc_fixture: Dictionary={}
var south_fixture: Dictionary={}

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
	private_dir="user://sword_SW_contact_Main_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir)==OK,"Exclusive private namespace"): await _finish("setup_failed");return
	game.save_override=private_dir+"/initial.json";owns_progress=true
	if not check(not game.has_save(),"Initial private namespace has no fabricated save"): await _finish("setup_failed");return
	# Late load is essential: preload(Main-derived) before Game autoload is invalid.
	var script: Script = load(PILOT_PATH) as Script
	if not check(script!=null and script.can_instantiate(),"Deferred presentation subclass compiles"): await _finish("setup_failed");return
	var instance: Variant = script.new()
	if not check(instance is Node2D,"Presentation Main instance created"): await _finish("setup_failed");return
	main=instance;main.sword_review_enabled=true;main.sword_s_enabled=true;main.sword_sw_enabled=true;root.add_child(main);main.set_process(false)
	if not check(main.world!=null and main.ui!=null and main.art!=null and main.camera!=null and main.sword_review_source!=null and main.sword_review_source.valid and main.sword_s_source!=null and main.sword_s_source.valid and main.sword_s_source.material_valid and main.sword_sw_source!=null and main.sword_sw_source.valid,"Native Main and E/S/SW sources initialized"): await _finish("setup_failed");return
	arc_fixture=JSON.parse_string(FileAccess.get_file_as_string(ARC_FIXTURE))
	south_fixture=JSON.parse_string(FileAccess.get_file_as_string(SOUTH_FIXTURE))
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
		for scenario: String in SCENARIOS:
			var state: Dictionary=await _arena(scenario,rate,scenario+"_"+str(rate))
			if state.is_empty() or not failures.is_empty():await _finish("case_setup_failed");return
			await _begin(state);await _complete(state);cases.append(_summary(state))
			if not failures.is_empty():await _finish("case_failed");return
	for guard: Callable in [_guard_inherited_wiring,_guard_SW_context]:
		await guard.call()
		if not failures.is_empty():await _finish("guard_failed");return
	check(cases.size()==SCENARIOS.size()*rates.size(),"Five isolated SW contexts per native controller rate")
	check(guards.size()==2,"Two real guard groups: inherited wiring and SW cancellation")
	await _finish("completed")
func _buttons() -> Array[String]:
	var result: Array[String] = []
	if is_instance_valid(main) and is_instance_valid(main.ui.panel):
		for button: Button in main.ui.panel.find_children("*","Button",true,false):
			if button.is_visible_in_tree(): result.append(button.text)
	return result

func _enemy(kind: String,id: String,at: Vector2,hp: float=1000.0) -> Dictionary:
	return {"id":id,"kind":kind,"pos":at,"hp":hp,"max_hp":hp,"cooldown":10.0,"windup":0.0,"hurt":0.0,"path":PackedVector2Array(),"moving":false,"anim_time":0.0}

func _arena(scenario: String,rate: int,label: String) -> Dictionary:
	driver.release_all();main.ui.close();game.save_override=private_dir+"/"+label+".json"
	var view: String="right" if scenario=="wiring_E" else ("down" if scenario=="wiring_S" else "down_left")
	var direction: Vector2=Vector2.RIGHT if view=="right" else (Vector2.DOWN if view=="down" else SW)
	var tier: int=3 if scenario=="bat_approach" else (2 if scenario=="empty" or scenario=="wiring_S" else (1 if scenario=="wiring_E" else 0))
	var kind: String="bat" if scenario in ["bat_approach","blocked"] else "slime"
	var remaining: float=48.0 if scenario=="far" else (28.0 if kind=="bat" else 24.0)
	var initial_spacing: float=72.0
	game.equipment=tier;game.skills.combat=0;game.food_buff=0;game.hunger=100;game.hp=game.max_hp();game.energy=100;game.action_rest=30;game.minutes=480
	main.set_region("farm",Vector2(640,640),false)
	# Static controlled farm geometry; target is installed BEFORE the real approach.
	for field: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:main.world.get(field).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.world.refresh_resource_navigation()
	driver.dt=1.0/60.0
	var arrival: Vector2=main.hero
	var fixed_target: Vector2=arrival+direction*initial_spacing
	if scenario!="empty":main.enemies.append(_enemy(kind,"SW_controlled:"+label,fixed_target))
	driver.steer(direction)
	var steps:=0
	for tick: int in range(40):
		if (fixed_target-main.hero).dot(direction)<=remaining:break
		driver.step();steps+=1
	driver.release_all();driver.step();await driver.settle(2)
	var offset: Vector2=fixed_target-main.hero
	var center: float=offset.dot(direction)
	if not check(steps>5 and main.actor_direction(main.facing)==view and center<=remaining and center>=remaining-3.0 and absf(offset.cross(direction))<.01,"Real input fixed-target approach "+label):return {}
	if scenario!="empty" and not check(main.enemies[0].pos==fixed_target,"No victim fitting during approach "+label):return {}
	await driver.tap_key(KEY_5)
	if not check(main.tool==4 and main.world.walkable(main.hero),"Real sword selection and free origin "+label):return {}
	var wall:=Rect2()
	if scenario=="blocked":
		wall=Rect2(main.hero+direction*12.0-Vector2(4,4),Vector2(8,8));main.world.obstacles.append(wall)
	if scenario!="empty" and not check(main.world.has_line_of_sight(main.hero,fixed_target)==(scenario!="blocked"),"Declared native LOS class "+label):return {}
	driver.dt=1.0/rate;game.energy=100.0;game.action_rest=30
	return {"case":label,"scenario":scenario,"kind":kind,"tier":tier,"view":view,"direction":direction,"rate":rate,"origin":main.hero,"arrival":arrival,"initial_enemy":fixed_target,"approach_steps":steps,"center_distance":center,"wall":wall,"expected_hit":scenario in ["slime_approach","bat_approach","wiring_S","wiring_E"],"expected_hp":0.0 if scenario=="empty" else 1000.0,"energy_before":float(game.energy),"damage":14.0+float(tier)*8.0,"captured_damage":0.0,"captured_tier":0,"tokens":0,"hp_changes":0,"began":false,"ticks":0,"keys":[],"contacts":[],"capture":capture and rate==60,"items_before":game.inventory.duplicate(true),"money_before":int(game.money),"skills_before":game.skills.duplicate(true),"E_history_before":main.melee_records.size(),"scope":"Native player movement toward a fixed controlled enemy, no natural encounter or AI claim."}

func _health() -> float:return float(main.enemies[0].hp) if not main.enemies.is_empty() else 0.0
func _begin(state: Dictionary) -> void:
	await _record(state,"idle_before");await driver.tap_key(KEY_SPACE)
	state.began=main.sword_active;state.captured_damage=float(main.action_damage);state.captured_tier=int(main.action_equipment_tier)
	check(main.sword_active and main.sword_pending and main.attack_timer==.34,"Real Space starts340/pending "+str(state.case))
	check(game.energy==float(state.energy_before)-5 and main.action_damage==state.damage and main.action_equipment_tier==int(state.tier) and main.actor_direction(main.sword_facing)==state.view,"Native upfront5/damage/tier/direction captured")
	check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"No invented sword WorkIntent")
	var shown: Dictionary=main.sword_s_snapshot()
	check(shown.enabled and shown.valid and shown.frame==0 and shown.pose.commands.size()==1,"Own captured source begins at whole canonical idle, no legacy second sword")
	check(shown.state.profile==Contact.capture(str(state.view),int(state.tier)) and shown.state.origin_at_begin==state.origin and shown.state.token_pending and shown.state.resolve_count==0,"Own profile/origin/token captured")
	_assert_material(state,shown);state.keys.append(0);await _record(state,"action_start")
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
			check(event.admitted==state.expected_hit and event.LOS==(state.scenario!="blocked") and event.profile==Contact.capture(str(state.view),int(state.tier)),"Independent scenario/LOS/profile agrees")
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
		check(shown.enabled and shown.valid and shown.frame==wanted and shown.source_loads==1 and shown.cached_sources==(46 if state.view=="down" else 310),"Actual340 clock chooses native own key/cache")
		check(motion.equipment_kind=="sword" and motion.direction==state.view and int(motion.equipment_tier)==int(state.tier) and main.action_damage==state.captured_damage,"Captured S presentation/damage remain fixed")
		_assert_material(state,shown)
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
	check(saved and packed is Dictionary and int(packed.get("version",-1))==5,"Actual private Save5 write")
	state.private_save={"path":str(game.save_override),"sha256":FileAccess.get_sha256(str(game.save_override)),"version":5}
func _summary(state: Dictionary) -> Dictionary:
	var result: Dictionary=state.duplicate(true);result.hp_final=_health();result.energy_final=game.energy;result.completed=not main.sword_active and state.tokens==1;return result
func _record(state: Dictionary,stage: String) -> void:
	var shown: Dictionary=main.sword_s_snapshot();var motion: Dictionary=main.motion_snapshot()
	var row: Dictionary={"case":state.case,"scenario":state.get("scenario","native"),"view":state.view,"tier":state.tier,"rate":state.rate,"stage":stage,"tick":state.ticks,"timer":main.attack_timer,"elapsed":.34-main.attack_timer if main.sword_active else .34 if state.began else 0.0,"world_elapsed":main.elapsed,"active":main.sword_active,"pending":main.sword_pending,"modal":main.ui.modal,"hero":[main.hero.x,main.hero.y],"energy":game.energy,"player_hp":game.hp,"enemy_hp":_health(),"enemies":main.enemies.duplicate(true),"source":shown,"motion":motion,"S_sequence":main.sword_s_sequence,"E_history_size":main.melee_records.size(),"probe":main.s_probe_last_draw.duplicate(true),"callback_probe":main.s_probe_callbacks.duplicate(true),"PNG":""}
	var keep: bool=stage in ["idle_before","before_contact","after_contact","idle_bookend","after_cancel"]
	row.region=main.world.region;row.floor=main.world.floor_index;row["namespace"]=game.current_dungeon_namespace();row.camera_world=main.camera.global_position
	if state.get("scenario","") in ["slime_approach","bat_approach"] and stage in ["action_start","active","idle_after"]:keep=true # Real60Hz sequence, not repeated static reconstruction.
	if bool(state.get("capture",false)) and keep:
		caption.text="SWORD SW / "+str(MATERIALS[int(state.tier)])+" | "+str(state.case)+" | "+stage+" | "+str(row.elapsed)+"s | K"+str(shown.frame)
		var draws_before: int=main.sword_s_draws;main.queue_redraw()
		for tick: int in range(2):await process_frame
		await RenderingServer.frame_post_draw
		check(DisplayServer.window_is_focused() and not focus_lost and not main._app_interrupted,"Focused actual controller readback")
		check(main.elapsed==float(row.world_elapsed) and main.attack_timer==float(row.timer),"Readback does not advance native action/world")
		if shown.enabled:
			var probe: Dictionary=main.s_probe_last_draw
			check(main.sword_s_draws>draws_before and probe.frame==shown.frame and probe.tier==state.tier,"Fresh own SW draw from captured profile")
			check(probe.equipment_paths==_material_paths(state,int(shown.frame)),"Actual delegated draw shows only selected rigid blade")
		row.probe=main.s_probe_last_draw.duplicate(true);row.actual_draws=main.sword_s_draws
		var image: Image=root.get_texture().get_image();check(image.get_size()==Vector2i(960,540),"Native960x540 viewport")
		var path: String=output_root+"/%03d_%s_%s.png"%[png_count,str(state.case),stage]
		check(image.save_png(path)==OK,"Save actual controller original");row.PNG=path;row.PNG_sha256=FileAccess.get_sha256(path)
		var screen: Vector2=driver.world_to_screen(main.hero);row.hero_screen=[screen.x,screen.y];row.actor_crop=[floori(screen.x)-48,floori(screen.y)-80,96,104];png_count+=1
	rows.append(row)
func _material_paths(state: Dictionary,key: int) -> Array[String]:
	var paths: Array[String]=[]
	if key in [0,8]:return paths
	var tier: String=MATERIALS[int(state.tier)]
	if state.view=="down":
		var projection: String=S_PROJECTIONS[key]
		paths.append(south_fixture.starter_paths[projection] if state.tier==0 else south_fixture.gear_paths[tier][projection])
	else:
		var profile: Dictionary=arc_fixture.views[state.view]
		paths.append(profile.equipment_paths[tier][profile.rows[key].projection])
	return paths

func _assert_material(state: Dictionary,shown: Dictionary) -> void:
	if not check(shown.enabled and shown.valid and shown.captured_tier==state.tier,"Actual captured material source is valid"):return
	var paths: Array[String]=[]
	for command: Dictionary in shown.pose.commands:
		if command.kind=="equipment":paths.append(command.path)
	check(paths==_material_paths(state,int(shown.frame)),"Selected key uses literal captured material")

func _guard_inherited_wiring() -> void:
	var start: int=failures.size()
	var south: Dictionary=await _arena("wiring_S",60,"guard_inherited_S")
	if south.is_empty():return
	south.capture=false;await _begin(south);await _complete(south)
	var south_summary: Dictionary=_summary(south)
	var east: Dictionary=await _arena("wiring_E",60,"guard_inherited_E")
	if east.is_empty():return
	await driver.tap_key(KEY_SPACE)
	check(main.sword_active and main.sword_pending and main.attack_timer==.34 and main._s_action.is_empty(),"E remains in inherited action path")
	var visible: Dictionary=main.sword_review_snapshot()
	check(visible.valid and visible.captured_tier==1 and main.action_damage==22,"Inherited E own copper source and damage")
	var history: int=main.melee_records.size()
	for tick: int in range(24):driver.step()
	check(main.melee_records.size()==history+1 and main.melee_records.back().admitted and _health()==978 and game.energy==95,"Inherited E geometry, one hit and native cost preserved")
	guards.append({"guard":"actual_inherited_S_iron_and_E_copper","passed":failures.size()==start,"south":south_summary,"east":{"damage":22,"enemy_hp":_health(),"energy":game.energy}})

func _guard_SW_context() -> void:
	var start: int=failures.size()
	for after: bool in [false,true]:
		var state: Dictionary=await _arena("slime_approach",60,"guard_SW_cancel_"+str(after))
		if state.is_empty():return
		state.capture=capture;await _begin(state)
		for tick: int in range(9 if after else 3):await _step(state)
		var victim: Dictionary=main.enemies[0];var hp: float=victim.hp
		main.set_region("forest",main.hero,false)
		check(not main.sword_active and not main.sword_pending and main._s_action.is_empty() and not main.sword_s_snapshot().enabled,"Same-call SW map cancellation clears captured contact and source")
		await _record(state,"after_cancel")
		for tick: int in range(24):driver.step()
		check(victim.hp==hp and hp==(986 if after else 1000) and game.energy==95,"No late damage or refund after SW map cancel")
	guards.append({"guard":"SW_before_and_after_contact_cancel","passed":failures.size()==start})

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
	var report: Dictionary={"schema":"lv_sword_SW_contact_Main01","scope":"Private SW two species. 15 focused real-input contexts at30/60/144 or5GPU60. Native fixed-target approaches, LOS and free misses, one inherited S/E wiring group, SW cancellation. No all-species AI/reward, natural encounter, full tier matrix, normal or E1 approval.","status":status,"passed":failures.is_empty() and status=="completed","checks":checks,"failures":failures,"capture":capture,"only60":only60,"cases":cases,"guards":guards,"rows":rows,"PNGs":png_count,"focus_lost":focus_lost,"focus_ledger":focus_ledger,"sources_before":before_sources,"sources_after":after,"teardown":teardown,"personal_save_accessed":false,"autoload_pack_restored":pack_restored,"private_save_override_restored":not owns_progress or game.save_override==old_override,"Save5_load_roundtrip_claimed":false,"publication":false,"E1_complete":false}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null: file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"cases":cases.size(),"guards":guards.size(),"PNGs":png_count,"report":output_root+"/report01.json"}))
	quit(0 if report.passed else 1)
