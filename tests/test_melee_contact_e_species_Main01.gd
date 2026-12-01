extends SceneTree
## Three new species private integration only; no inherited slime10guard claim.
const PILOT_PATH := "res://scripts/review/main_melee_contact_e05.gd"
const FREEZE := "res://docs/evidence/e1_melee_species_Main_20261030/source_freeze01.json"
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const KINDS := ["bat","machine","guardian"]
const CONDITIONS := ["front24","limit_inside","limit_outside","blocked24"]
const LOCAL_BODIES := {"bat":Rect2(-7,-25,14,18),"machine":Rect2(-12,-24,24,18),"guardian":Rect2(-29,-56,58,54)}
const INNER_X := {"bat":42.8125,"machine":47.984375,"guardian":64.984375}
const OUTER_X := {"bat":42.84375,"machine":48.015625,"guardian":65.015625}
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

const MS := [0,16,40,80,120,160,215,280,330]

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
	private_dir="user://species_E_Main_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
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
		for kind: String in KINDS:
			for condition: String in CONDITIONS:
				var state: Dictionary=await _arena(kind,condition,rate,"%s_%s_%d"%[kind,condition,rate])
				if state.is_empty() or not failures.is_empty(): await _finish("case_setup_failed");return
				await _begin(state);await _complete(state);cases.append(_summary(state))
				if not failures.is_empty(): await _finish("case_failed");return
	for kind: String in KINDS:
		await _native_species(kind)
		if not failures.is_empty(): await _finish("native_species_failed");return
	check(cases.size()==KINDS.size()*CONDITIONS.size()*rates.size(),"Complete declared species/context/rate matrix")
	check(guards.size()==3,"Exactly three native species AI/reward groups, not inherited slime guards")
	await _finish("completed")

func _buttons() -> Array[String]:
	var result: Array[String] = []
	if is_instance_valid(main) and is_instance_valid(main.ui.panel):
		for button: Button in main.ui.panel.find_children("*","Button",true,false):
			if button.is_visible_in_tree(): result.append(button.text)
	return result

func _enemy(kind: String,id: String,at: Vector2,hp: float=1000.0) -> Dictionary:
	return {"id":id,"kind":kind,"pos":at,"hp":hp,"max_hp":hp,"cooldown":10.0,"windup":0.0,"hurt":0.0,"path":PackedVector2Array(),"moving":false,"anim_time":0.0}

func _offset(kind: String,condition: String) -> Vector2:
	return Vector2(float(INNER_X[kind]) if condition=="limit_inside" else float(OUTER_X[kind]) if condition=="limit_outside" else 24.0,0)

func _arena(kind: String,condition: String,rate: int,label: String,energy: float=100.0) -> Dictionary:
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
	var offset: Vector2=_offset(kind,condition)
	main.enemies.append(_enemy(kind,"species_probe:"+label,main.hero+offset))
	var fixture_wall := Rect2()
	if condition=="blocked24":
		fixture_wall=Rect2(main.hero+Vector2(12,-32),Vector2(4,64));main.world.obstacles.append(fixture_wall)
	var los: bool=main.world.has_line_of_sight(main.hero,main.enemies[0].pos)
	if not check(los==(condition!="blocked24"),"Declared LOS fixture classification "+label): return {}
	driver.dt=1.0/rate
	game.energy=energy;game.action_rest=30
	var expected_hit: bool=condition in ["front24","limit_inside"]
	return {"kind":kind,"initial_enemy":main.hero+offset,"case":label,"condition":condition,"rate":rate,"origin":main.hero,"arrival":arrival,"wall":fixture_wall,"fixture_scope":"Controlled farm, static candidate species and optional collider; no AI here, no lethal/fake-ID reward claim","expected_hit":expected_hit,"energy_before":float(game.energy),"damage":float(game.damage()),"captured_damage":0.0,"captured_tier":0,"facing":Vector2.RIGHT,"tokens":0,"hp_changes":0,"expected_hp":1000.0,"began":false,"ticks":0,"keys":[],"capture":capture and rate==60,"money_before":int(game.money),"items_before":game.inventory.duplicate(true),"skills_before":game.skills.duplicate(true)}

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
	check(main.melee_profile=={"id":"starter.E.impact04","revision":4,"view":"right","tier":0} and main.melee_origin==state.origin,"Explicit E starter profile/origin captured at begin")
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
	var pre_enemy: Vector2=main.enemies[0].pos
	var expected_knock: Vector2=main.world.move_actor(pre_enemy,(pre_enemy-main.hero).normalized()*12) if crossing and state.expected_hit else pre_enemy
	if crossing and bool(state.expected_hit): state.expected_hp=float(state.expected_hp)-float(state.captured_damage)
	if crossing: await _record(state,"before_contact")
	driver.step();state.ticks=int(state.ticks)+1
	if crossing: await _record(state,"after_contact")
	if was_pending and not main.sword_pending:
		state.tokens=int(state.tokens)+1
		check(crossing,"Pending consumed only at native120ms crossing")
		check(not main.melee_records.is_empty(),"Actual revised eligibility recorded before knockback")
		var event_record: Dictionary=main.melee_records.back()
		check(event_record.sequence==main.melee_sequence and event_record.origin==state.origin and event_record.admitted==state.expected_hit,"Profile event, original actor and independent context agree")
		if bool(event_record.admitted):
			check(event_record.enemy_before==state.initial_enemy,"Logical evaluation precedes native12px knockback")
		check(event_record.kind==state.kind and event_record.profile=={"id":"starter.E.impact04","revision":4,"view":"right","tier":0},"Actual event owns correct species and captured profile")
		var local_body: Rect2=LOCAL_BODIES[str(state.kind)]
		var body: Rect2=Rect2(pre_enemy+local_body.position,local_body.size)
		check(event_record.geometry.body==body,"Reported body equals independent declared species rectangle")
		check(main.enemies[0].pos==expected_knock,"Exact native twelve-pixel collision-aware knockback, or no push on denial")
		if state.expected_hit:
			var witness: Vector2=event_record.point_before_knockback
			check(witness.x>=body.position.x and witness.x<=body.end.x and witness.y>=body.position.y and witness.y<=body.end.y,"Pre-knockback witness belongs to closed actual body")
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
	check(game.inventory==state.items_before and int(game.money)==state.money_before and game.skills==state.skills_before,"Nonlethal static species gestures grant no items/money/XP")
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
	var row: Dictionary={"case":state.case,"condition":state.condition,"rate":state.rate,"stage":stage,"action_tick":state.ticks,"timer":main.attack_timer,"elapsed":0.34-main.attack_timer if main.sword_active else 0.34 if state.began else 0.0,"active":main.sword_active,"pending":main.sword_pending,"modal":main.ui.modal,"started":main.started,"hero":[main.hero.x,main.hero.y],"facing":[main.facing.x,main.facing.y],"captured_facing":[main.sword_facing.x,main.sword_facing.y],"captured_tier":main.action_equipment_tier,"captured_damage":main.action_damage,"selected_tier":game.equipment,"slot":main.tool,"energy":game.energy,"hp":_health(),"motion":motion,"source":shown,"melee_profile":main.melee_profile.duplicate(true),"melee_sequence":main.melee_sequence,"latest_contact":main.melee_records.back().duplicate(true) if not main.melee_records.is_empty() else {},"enemies":main.enemies.duplicate(true),"fixture_wall":state.wall,"real_input_events":driver.event_count,"simulation_seconds":driver.simulated_seconds,"png":""}
	if bool(state.get("capture",false)) and stage in ["idle_before","before_contact","after_contact","idle_bookend"] and (stage!="idle_bookend" or not bool(state.get("idle_captured",false))):
		if stage=="idle_bookend": state.idle_captured=true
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


func _clear_mine_fixture() -> void:
	# Declared initial controlled arena: retain generated walls/nav and floor IDs.
	# Clear interactable props/resources only, never touch nav_timer/path mid-action.
	for field: String in ["props","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(field).clear()
	main.world.refresh_resource_navigation()

func _native_species(kind: String) -> void:
	var start: int=failures.size()
	driver.release_all();main.ui.close();game.equipment=0;game.energy=100;game.hp=game.max_hp();game.action_rest=30
	game.save_override=private_dir+"/native_"+kind+".json"
	if main.world.region!="mine":
		game.set_flag("talk_rony") # Declared entry unlock, not a campaign traversal claim.
		main.show_mine_entry(false)
		if not check(await driver.activate_button("Entrar no piso 1"),"Actual mine entry button for genuine reward namespace: "+str(_buttons())): return
	var floor_number: int=3 if kind=="bat" else 7 if kind=="machine" else 4
	main.set_region("mine",Vector2.ZERO,false,floor_number,false)
	_clear_mine_fixture()
	var generated: Dictionary={}
	for actor: Dictionary in main.enemies:
		if actor.kind==kind and game._valid_current_dungeon_id(str(actor.id)):
			generated=actor.duplicate(true);break
	if not check(not generated.is_empty(),"Genuine generated requested species/ID on declared floor "+kind): return
	var chosen:=Vector2.INF
	for y: int in range(2,int(main.world.data.height)-2):
		for x: int in range(2,int(main.world.data.width)-4):
			var point:=Vector2(x*32+16,y*32+16)
			var clear: bool=main.world.has_line_of_sight(point,point+Vector2(88,0))
			for dx: int in range(0,89,4): clear=clear and main.world.walkable(point+Vector2(dx,0))
			if clear: chosen=point;break
		if chosen.is_finite(): break
	if not check(chosen.is_finite(),"Generated native geometry has an initial clear horizontal observation corridor "+kind): return
	main.set_region("mine",chosen,false,floor_number,false);_clear_mine_fixture();main.enemies.clear()
	driver.dt=1.0/60.0;driver.steer(Vector2.RIGHT);driver.step();driver.release_all();await driver.tap_key(KEY_5)
	var fixed_hero: Vector2=main.hero
	var victim: Dictionary=generated.duplicate(true)
	victim.pos=fixed_hero+Vector2(80,0);victim.hp=1000.0;victim.max_hp=1000.0;victim.cooldown=10.0;victim.windup=0.0;victim.hurt=0.0
	# Factory path is preserved literally. There are no timer/path mutations below.
	main.enemies.assign([victim])
	var native_id: String=str(victim.id)
	var floor_namespace: String=game.current_dungeon_namespace()
	check(victim.kind==generated.kind and victim.id==generated.id and game._valid_current_dungeon_id(native_id) and not floor_namespace.is_empty(),"Species/ID/namespace preserved from native generated floor")
	var warm_trace: Array[Dictionary]=[]
	var observed_path_motion:=false
	var ready:=false
	for tick: int in range(180):
		var pre: Vector2=victim.pos
		var nav_before: float=main.nav_timer
		var path_before: PackedVector2Array=victim.path.duplicate()
		driver.step()
		var after: Vector2=victim.pos
		var offset: Vector2=after-fixed_hero
		if after.distance_to(pre)>0.01 and victim.path.size()>1: observed_path_motion=true
		warm_trace.append({"tick":tick+1,"pos_before":pre,"pos_after":after,"path_before":path_before,"path_after":victim.path.duplicate(),"nav_timer_before":nav_before,"nav_timer_after":main.nav_timer,"range":offset.length()})
		check(main.hero==fixed_hero and main.world.region=="mine" and not main.ui.modal,"Bounded warmup uses live AI and fixed actor "+kind)
		if observed_path_motion and offset.x>=30 and offset.x<=32 and absf(offset.y)<0.001: ready=true;break
	if not check(ready,"Native AI reaches declared common30..32 horizontal interval without timer/path injection "+kind):
		guards.append({"guard":"native_species_"+kind,"passed":false,"warmup":warm_trace});return
	var state: Dictionary={"case":"native_"+kind,"kind":kind,"condition":"liveAI_then_real_reward","rate":60,"ticks":0,"began":false,"capture":capture,"wall":Rect2()}
	await _record(state,"idle_before")
	var record_count: int=main.melee_records.size()
	var attack_start: Vector2=victim.pos
	var energy_before: float=game.energy
	await driver.tap_key(KEY_SPACE)
	state.began=true
	var damage: float=main.action_damage
	check(main.sword_active and main.sword_pending and main.sword_facing==Vector2.RIGHT and main.action_equipment_tier==0 and game.energy==energy_before-5,"Native E starter begins with captured damage and one upfront fee5 "+kind)
	var hit_evidence: Dictionary={}
	var windup_trace: Array[Dictionary]=[]
	for tick: int in range(24):
		var crossing: bool=main.sword_pending and maxf(0,main.attack_timer-driver.dt)<=0.22
		var pre: Vector2=victim.pos
		var pre_hp: float=victim.hp
		var nav_before: float=main.nav_timer
		var expected_push: Vector2=main.world.move_actor(pre,(pre-fixed_hero).normalized()*12)
		if crossing: await _record(state,"before_contact")
		driver.step();state.ticks=int(state.ticks)+1
		windup_trace.append({"tick":tick+1,"next_crossing":crossing,"before":pre,"after":victim.pos,"hp_after":victim.hp,"nav_timer_before":nav_before,"nav_timer_after":main.nav_timer,"path_after":victim.path.duplicate()})
		check(main.hero==fixed_hero,"No actor/target fitting during live native gesture "+kind)
		if crossing:
			# Same-tick native order: sword resolves BEFORE update_enemies.
			var off: Vector2=pre-fixed_hero
			var event_record: Dictionary=main.melee_records.back()
			check(absf(off.y)<0.001 and off.x>=20 and off.x<=32 and main.world.has_line_of_sight(fixed_hero,pre),"Independent pre-step aligned safe hit interval and LOS "+kind)
			check(event_record.id==native_id and event_record.kind==kind and event_record.enemy_before==pre and event_record.admitted,"Actual current AI position, species and ID determine event "+kind)
			check(victim.hp==pre_hp-damage,"Live target damage once at native120ms "+kind)
			var speed: float=49 if kind=="guardian" else 63
			check(Vector2(victim.pos).distance_to(expected_push)<=speed*driver.dt+0.0001 and Vector2(victim.pos).x>pre.x,"Native12px push followed only by bounded same-tick AI movement "+kind)
			hit_evidence={"enemy_at_begin":attack_start,"enemy_precontact":pre,"enemy_after":victim.pos,"predicted_native_knock":expected_push,"post_hit_AI_bound":speed*driver.dt,"record":event_record.duplicate(true),"order":"resolve_sword_hit BEFORE update_enemies in this same step"}
			await _record(state,"after_contact");break
	check(main.melee_records.size()==record_count+1,"One logical record for first nonlethal native contact "+kind)
	check(not hit_evidence.is_empty() and Vector2(hit_evidence.enemy_precontact).distance_to(attack_start)>0.1,"Observed live target advances during windup before actual event "+kind)
	for tick: int in range(24): driver.step()
	check(not main.sword_active and not main.sword_pending and game.energy==energy_before-5,"One nonlethal native gesture completes without a second fee/event "+kind)
	# Controlled transactional HP fixture AFTER genuine live-AI test. No fitting.
	victim.hp=1.0
	var item: String="crystal" if floor_number>=5 else "copper"
	var expected_items: Dictionary={item:1}
	if kind=="guardian": expected_items["crystal"]=int(expected_items.get("crystal",0))+3;expected_items["stew"]=2
	var counts_before: Dictionary={}
	for key: String in expected_items: counts_before[key]=game.count(key)
	var receipt: String="combat:"+floor_namespace+":"+native_id
	var money_before: int=game.money
	var xp_before: int=game.skills.combat
	var receipts_before: int=game.reward_receipts.size()
	var pending_before: int=game.pending_rewards.size()
	energy_before=game.energy
	check(not game.reward_receipts.has(receipt) and not game.removed.has(native_id),"Real native reward not already applied "+kind)
	await driver.tap_key(KEY_SPACE)
	check(main.sword_pending and game.energy==energy_before-5,"Actual lethal gesture pays fee once "+kind)
	for tick: int in range(24): driver.step()
	for key: String in expected_items: check(game.count(key)==int(counts_before[key])+int(expected_items[key]),"Exact native item reward "+kind+"/"+key)
	check(main.melee_records.size()==record_count+2,"One additional record for lethal contact "+kind)
	check(main.enemies.is_empty() and game.removed.has(native_id) and game.reward_receipts.has(receipt) and game.reward_receipts.size()==receipts_before+1 and game.pending_rewards.size()==pending_before,"Genuine ID removed and one committed direct-delivery receipt "+kind)
	check(game.money==money_before+(25 if kind=="guardian" else 5) and game.skills.combat==xp_before+(45 if kind=="guardian" else 10),"Species-specific native money and XP exact "+kind)
	if kind=="guardian": check(game.flag("boss%d"%floor_number),"Actual guardian reward sets native floor boss flag")
	var inventory_after: Dictionary=game.inventory.duplicate(true)
	var money_after: int=game.money
	var xp_after: int=game.skills.combat
	await driver.tap_key(KEY_SPACE)
	for tick: int in range(24): driver.step()
	check(main.melee_records.size()==record_count+2,"Empty sweep adds no fictitious target record "+kind)
	check(game.inventory==inventory_after and game.money==money_after and game.skills.combat==xp_after and game.reward_receipts.size()==receipts_before+1 and game.energy==energy_before-10,"Later real empty sweep charges5 and cannot duplicate prior native reward "+kind)
	await _record(state,"idle_bookend")
	var saved: bool=game.save_game()
	var packed: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(game.save_override))) if saved else null
	check(saved and packed is Dictionary and packed.get("version",-1)==5,"Real private Save5 writes generated-ID transaction "+kind)
	guards.append({"guard":"native_species_"+kind,"passed":failures.size()==start,"scope":"Declared native generated-floor/controlled initial80 spawn/cooldown10/HP1000 then HP1 transaction. Live native AI, not natural encounter, broad lifecycle or Load roundtrip.","kind":kind,"floor":floor_number,"namespace":floor_namespace,"generated_actor":generated,"native_id":native_id,"fixed_hero":fixed_hero,"initial_spawn":fixed_hero+Vector2(80,0),"warmup":warm_trace,"windup":windup_trace,"hit":hit_evidence,"reward":{"receipt":receipt,"items":expected_items,"money":25 if kind=="guardian" else 5,"combat_XP":45 if kind=="guardian" else 10,"committed":game.reward_receipts.has(receipt),"removed":game.removed.has(native_id)},"Save5_load_roundtrip_claimed":false,"AI_overridden":false,"path_timer_mutated":false})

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
	var report: Dictionary={"schema":"lv_melee_E_three_species_Main01","scope":"Private E starter, three candidate species.36 static contexts at30/60/144, or12 GPU60; three bounded native AI/generated-ID reward groups. Not ten slime guards, natural dungeon encounter, FPS benchmark, other views/tiers/normal/E1 approval.","status":status,"passed":failures.is_empty() and status=="completed","checks":checks,"failures":failures,"capture":capture,"only60":only60,"cases":cases,"guards":guards,"rows":rows,"PNGs":png_count,"focus_lost":focus_lost,"focus_ledger":focus_ledger,"sources_before":before_sources,"sources_after":after,"teardown":teardown,"personal_save_accessed":false,"autoload_pack_restored":pack_restored,"private_save_override_restored":not owns_progress or game.save_override==old_override,"Save5_load_roundtrip_claimed":false,"publication":false,"E1_complete":false}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null: file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"cases":cases.size(),"guards":guards.size(),"PNGs":png_count,"report":output_root+"/report01.json"}))
	quit(0 if report.passed else 1)
