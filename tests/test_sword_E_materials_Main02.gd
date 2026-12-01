extends SceneTree
## E four-material controller increment; composed with prior four-species E0 gates.
const PILOT_PATH := "res://scripts/review/main_melee_E_materials_probe01.gd"
const FREEZE := "res://docs/evidence/e1_sword_E_materials_Main_20261030/source_freeze02.json"
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const MATERIALS := ["starter","copper","iron","lunar"]
const Geometry04 = preload("res://scripts/review/melee_contact_e04.gd")
const Geometry05 = preload("res://scripts/review/melee_contact_e05.gd")
const CONDITIONS := ["hit24","miss_outside","empty"]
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
var geometry_equivalence: Array[Dictionary]=[]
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
	private_dir="user://sword_E_materials_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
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
	_geometry_equivalence()
	for rate: int in rates:
		for tier: int in range(4):
			for condition: String in CONDITIONS:
				var state: Dictionary=await _arena(condition,rate,"%s_%s_%d"%[MATERIALS[tier],condition,rate],tier)
				if state.is_empty() or not failures.is_empty(): await _finish("case_setup_failed");return
				await _begin(state);await _complete(state);cases.append(_summary(state))
				if not failures.is_empty(): await _finish("case_failed");return
	for guard: Callable in [_guard_real_upgrades,_guard_cancel_tint,_guard_pause_save,_guard_low_energy]:
		await guard.call()
		if not failures.is_empty(): await _finish("guard_failed");return
	check(cases.size()==4*CONDITIONS.size()*rates.size(),"Exact four-material hit/miss/empty matrix")
	check(geometry_equivalence.size()==240,"Exactly240 pure tier/body equivalence comparisons, not240 Main sessions")
	check(guards.size()==4,"Four focused groups; prior species/lifecycle evidence not rerun or relabeled")
	await _finish("completed")

func _buttons() -> Array[String]:
	var result: Array[String] = []
	if is_instance_valid(main) and is_instance_valid(main.ui.panel):
		for button: Button in main.ui.panel.find_children("*","Button",true,false):
			if button.is_visible_in_tree(): result.append(button.text)
	return result

func _enemy(kind: String,id: String,at: Vector2,hp: float=1000.0) -> Dictionary:
	return {"id":id,"kind":kind,"pos":at,"hp":hp,"max_hp":hp,"cooldown":10.0,"windup":0.0,"hurt":0.0,"path":PackedVector2Array(),"moving":false,"anim_time":0.0}

func _arena(condition: String,rate: int,label: String,tier: int=0,energy: float=100.0) -> Dictionary:
	driver.release_all();main.ui.close()
	game.save_override=private_dir+"/"+label+".json"
	game.equipment=tier;game.skills.combat=0;game.food_buff=0;game.hunger=100;game.hp=game.max_hp();game.energy=100;game.action_rest=30;game.minutes=480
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
	var offset:=Vector2(46.0+1.0/64.0,0) if condition=="miss_outside" else Vector2(24,0)
	if condition!="empty":main.enemies.append(_enemy("slime","material_probe:"+label,main.hero+offset))
	var fixture_wall:=Rect2()
	driver.dt=1.0/rate
	game.energy=energy;game.action_rest=30
	var expected_hit: bool=condition=="hit24"
	return {"tier":tier,"kind":"slime","initial_enemy":main.hero+offset,"case":label,"condition":condition,"rate":rate,"origin":main.hero,"arrival":arrival,"wall":fixture_wall,"fixture_scope":"Controlled Farm/slime-or-empty, initial selected tier declared. Native14+8tier with combat0/buff0/full hunger, no AI/reward claim. Four bodies composed via prior E0 gate and literal tier-independent geometry, not rerun in Main.","expected_hit":expected_hit,"energy_before":float(game.energy),"damage":14.0+tier*8,"captured_damage":0.0,"captured_tier":0,"facing":Vector2.RIGHT,"tokens":0,"hp_changes":0,"expected_hp":0.0 if condition=="empty" else 1000.0,"began":false,"ticks":0,"keys":[],"capture":capture and rate==60,"money_before":int(game.money),"items_before":game.inventory.duplicate(true),"skills_before":game.skills.duplicate(true)}

func _begin(state: Dictionary) -> void:
	if not check(not state.is_empty(),"Context fixture exists before real sword input"): return
	await _record(state,"idle_before")
	await driver.tap_key(KEY_SPACE)
	state.began=main.sword_active
	state.captured_damage=float(main.action_damage);state.captured_tier=int(main.action_equipment_tier);state.facing=main.sword_facing
	check(main.sword_active and main.sword_pending and main.attack_timer==0.34,"Real Space begins native340ms and pending token "+str(state.case))
	check(float(game.energy)==float(state.energy_before)-5 and main.action_damage==state.damage,"Native cost5 at start and damage captured")
	check(main.action_equipment_tier==state.tier and main.sword_facing==Vector2.RIGHT,"Actual selected tier and E facing captured")
	check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"Sword creates no fake WorkIntent/tool target")
	check(main.melee_profile=={"id":"family.E.impact05","revision":5,"view":"right","tier":int(state.tier)} and main.melee_origin==state.origin,"Explicit E material profile/origin captured at begin")
	var initial: Dictionary=main.sword_review_snapshot()
	check(initial.enabled and initial.valid and initial.frame==0 and initial.pose.frame==0 and initial.pose.commands.size()==1,"Actual begin samples canonical source bookend0 with no visible legacy weapon")
	state.records_before=main.melee_records.size()
	check(main.sword_review_source.material_valid and main.sword_review_source.material_loads==1,"One material reader extends one base cache, no duplicate source load")
	state.keys.append(0)
	await _record(state,"action_start")

func _step(state: Dictionary) -> void:
	var old_timer: float=main.attack_timer
	var was_pending: bool=main.sword_pending
	var active: bool=main.started and not main.ui.modal
	var crossing: bool=active and was_pending and maxf(0,old_timer-driver.dt)<=0.34-0.12
	var before_hp: float=_health()
	var pre_enemy: Vector2=main.enemies[0].pos if not main.enemies.is_empty() else Vector2.INF
	var expected_knock: Vector2=main.world.move_actor(pre_enemy,(pre_enemy-main.hero).normalized()*12) if crossing and state.expected_hit else pre_enemy
	if crossing and bool(state.expected_hit): state.expected_hp=float(state.expected_hp)-float(state.captured_damage)
	if crossing: await _record(state,"before_contact")
	driver.step();state.ticks=int(state.ticks)+1
	if crossing: await _record(state,"after_contact")
	if was_pending and not main.sword_pending:
		state.tokens=int(state.tokens)+1
		check(crossing,"Pending consumed only at native120ms crossing")
		if state.condition=="empty":
			check(main.melee_records.size()==int(state.records_before),"Empty free gesture consumes native contact without a fictitious victim")
		else:
			check(main.melee_records.size()==int(state.records_before)+1,"Exactly one record for current controlled victim")
			var event_record: Dictionary=main.melee_records.back()
			check(event_record.sequence==main.melee_sequence and event_record.origin==state.origin and event_record.admitted==state.expected_hit,"Captured event and independent context agree")
			check(event_record.enemy_before==state.initial_enemy and event_record.kind=="slime" and event_record.profile=={"id":"family.E.impact05","revision":5,"view":"right","tier":int(state.tier)},"Version5 actual tier and pre-knockback victim captured")
			check(main.enemies[0].pos==expected_knock,"Native twelve-pixel collision-aware push, or unchanged denied victim")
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
		check(shown.enabled and shown.valid and shown.source_loads==1 and shown.cached_sources==24,"Own E four-material source available from one strong24PNG cache")
		var wanted := 0
		for key: int in range(MS.size()):
			if 0.34-main.attack_timer>=float(MS[key])/1000.0: wanted=key
		check(int(shown.frame)==wanted and int(shown.pose.frame)==wanted and absf(float(shown.phase)-float(motion.phase))<1e-12,"Actual native elapsed selects exact source key/phase")
		_assert_material(shown,int(state.captured_tier))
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
	check(game.inventory==state.items_before and int(game.money)==state.money_before and game.skills==state.skills_before,"Nonlethal material gestures grant no items/money/XP")
	for index: int in range(2): driver.step();await _record(state,"idle_bookend")
	var origin: Vector2=main.hero
	# These controlled Farm fixtures contain no wall; real east input tests unlock.
	var post_lock_direction: Vector2=Vector2.RIGHT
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
	var row: Dictionary={"case":state.case,"condition":state.condition,"rate":state.rate,"stage":stage,"action_tick":state.ticks,"timer":main.attack_timer,"elapsed":0.34-main.attack_timer if main.sword_active else 0.34 if state.began else 0.0,"active":main.sword_active,"pending":main.sword_pending,"modal":main.ui.modal,"started":main.started,"hero":[main.hero.x,main.hero.y],"facing":[main.facing.x,main.facing.y],"captured_facing":[main.sword_facing.x,main.sword_facing.y],"captured_tier":main.action_equipment_tier,"captured_damage":main.action_damage,"selected_tier":game.equipment,"slot":main.tool,"energy":game.energy,"hp":_health(),"motion":motion,"source":shown,"melee_profile":main.melee_profile.duplicate(true),"melee_sequence":main.melee_sequence,"latest_contact":main.melee_records.back().duplicate(true) if not main.melee_records.is_empty() and main.melee_records.back().sequence==main.melee_sequence else {},"probe_draws":main.material_probe_draws,"probe_last_draw":main.material_probe_last.duplicate(true),"enemies":main.enemies.duplicate(true),"fixture_wall":state.wall,"real_input_events":driver.event_count,"simulation_seconds":driver.simulated_seconds,"png":""}
	row.world_elapsed=main.elapsed;row.damage_flash_timer=main.damage_flash_timer
	row.probe_epoch="not_render_synchronized"
	var native_tint: Color=Color(1,.65,.6) if main.damage_flash_timer>0 and int(main.elapsed*15)%2==0 else Color.WHITE
	row.native_expected_hero_tint_RGBA=[native_tint.r,native_tint.g,native_tint.b,native_tint.a]
	if bool(state.get("capture",false)) and stage in ["idle_before","before_contact","after_contact","idle_bookend","tint","after_cancel"] and (stage!="idle_bookend" or not bool(state.get("idle_captured",false))):
		if stage=="idle_bookend": state.idle_captured=true
		caption.text="SWORD E / "+MATERIALS[int(state.tier)]+" | "+str(state.case)+" | "+stage+" | "+str(row.elapsed)+" s | source "+str(shown.frame)+" | controlled fixture"
		main.queue_redraw()
		for wait_index: int in range(2): await process_frame
		await RenderingServer.frame_post_draw
		check(DisplayServer.window_is_focused() and not focus_lost and not main._app_interrupted,"Capture remains focused with no hidden pause")
		# Refresh observer metadata after THIS completed draw, not when scheduling it.
		row.probe_draws_before_readback=row.probe_draws
		row.probe_draws=main.material_probe_draws;row.probe_last_draw=main.material_probe_last.duplicate(true);row.probe_epoch="post_render"
		check(main.elapsed==float(row.world_elapsed) and main.damage_flash_timer==float(row.damage_flash_timer) and main.attack_timer==float(row.timer),"Readback does not advance native world/flash/action clocks")
		var image: Image=root.get_texture().get_image()
		check(image.get_size()==Vector2i(960,540),"Native original viewport960x540")
		var path: String=output_root+"/%03d_%s_%s.png"%[png_count,str(state.case),stage]
		check(image.save_png(path)==OK,"Save original real-controller readback")
		row.png=path;row.png_sha256=FileAccess.get_sha256(path);row.png_size=[960,540]
		var screen: Vector2=driver.world_to_screen(main.hero)
		row.hero_screen=[screen.x,screen.y];row.actor_crop=[floori(screen.x)-48,floori(screen.y)-80,96,100]
		png_count+=1
	rows.append(row)


func _assert_material(shown: Dictionary,tier: int) -> void:
	check(shown.enabled and shown.valid and shown.captured_tier==tier and shown.cached_sources==24 and shown.source_loads==1,"Captured tier selects one24PNG material cache")
	var frame: int=shown.frame
	var expected: String=main.sword_review_source.gears[frame].path
	if tier>0:
		var view: String=main.sword_review_source.raw.rows[frame].pose.gear_view
		expected=str(main.sword_review_source.material_data.gear_paths[MATERIALS[tier]][view])
	for command: Dictionary in shown.pose.commands:
		if command.kind=="equipment":check(command.path==expected,"Actual sampled key uses captured material projection "+MATERIALS[tier])

func _geometry_equivalence() -> void:
	for origin: Vector2 in [Vector2.ZERO,Vector2(.25,-.375),Vector2(-1024.5,512.25)]:
		for kind: String in ["slime","bat","machine","guardian"]:
			for offset: Vector2 in [Vector2(24,0),Vector2(46-1.0/64.0,0),Vector2(65+1.0/64.0,0),Vector2(-24,0),Vector2(24,30)]:
				var base: Dictionary=Geometry04.evaluate(Geometry04.capture("right",0),origin,kind,origin+offset)
				for tier: int in range(4):
					var current: Dictionary=Geometry05.evaluate(Geometry05.capture("right",tier),origin,kind,origin+offset)
					var left: Dictionary=base.duplicate(true);var right: Dictionary=current.duplicate(true)
					left.erase("profile");left.erase("revision");right.erase("profile");right.erase("revision")
					check(current.valid and left==right,"Tier-independent exact04→05 body/distance/witness equivalence")
					geometry_equivalence.append({"origin":[origin.x,origin.y],"offset":[offset.x,offset.y],"kind":kind,"tier":tier,"hit":current.hit,"distance_squared":current.distance_squared,"all_nonversion_fields_equal":left==right})
	for tier: int in [-1,4]:check(Geometry05.capture("right",tier).is_empty(),"Undeclared tier remains unsupported")

func _guard_real_upgrades() -> void:
	var start: int=failures.size()
	var detail: Array[Dictionary]=[]
	var prices: Array[int]=[100,200,300]
	var costs: Array[Dictionary]=[{"copper":5,"wood":4},{"iron":6,"wood":6},{"crystal":8,"gear":2}]
	for tier: int in range(3):
		var state: Dictionary=await _arena("hit24",60,"guard_upgrade_"+str(tier),tier)
		if state.is_empty():return
		game.money=1000
		for item: String in ["copper","wood","iron","crystal","gear"]:game.inventory[item]=20
		state.items_before=game.inventory.duplicate(true);state.money_before=game.money
		var inventory_expected: Dictionary=game.inventory.duplicate(true)
		for item: String in costs[tier]:inventory_expected[item]=int(inventory_expected[item])-int(costs[tier][item])
		await _begin(state)
		var sequence: int=main.melee_sequence
		var captured_profile: Dictionary=main.melee_profile.duplicate(true)
		check(game.upgrade() and game.equipment==tier+1 and game.inventory==inventory_expected and game.money==1000-prices[tier],"Actual paid upgrade consumes exact native ingredients/price "+str(tier))
		await driver.tap_key(KEY_6);await driver.mouse_click_world(main.hero-Vector2(90,0))
		check(main.facing.x<0 and main.tool==5 and main.melee_sequence==sequence and main.melee_profile==captured_profile and main.sword_facing==Vector2.RIGHT and main.action_equipment_tier==tier and main.action_damage==14.0+tier*8,"Slot/pointer/actual upgrade cannot replace active tier/profile/direction/damage")
		state.items_before=game.inventory.duplicate(true);state.money_before=game.money
		await _complete(state)
		var old_action: Dictionary=_summary(state)
		await driver.tap_key(KEY_5)
		var next: Dictionary=state.duplicate(true)
		next.case="guard_upgraded_next_"+str(tier+1);next.tier=tier+1;next.origin=main.hero;next.initial_enemy=main.enemies[0].pos;next.damage=14.0+(tier+1)*8;next.energy_before=float(game.energy);next.expected_hp=_health();next.tokens=0;next.hp_changes=0;next.began=false;next.ticks=0;next.keys=[];next.idle_captured=false;next.items_before=game.inventory.duplicate(true);next.money_before=game.money;next.skills_before=game.skills.duplicate(true)
		var offset: Vector2=main.enemies[0].pos-main.hero
		check(offset.x>7 and offset.x<46 and absf(offset.y)<.001,"Next real gesture remains independently inside unchanged E slime volume")
		await _begin(next);await _complete(next)
		check(next.captured_tier==tier+1 and next.captured_damage==14.0+(tier+1)*8,"Next actual sword uses the paid upgrade and new material/damage")
		detail.append({"from_tier":tier,"to_tier":tier+1,"price":prices[tier],"ingredients":costs[tier],"old_action":old_action,"next_action":_summary(next)})
	guards.append({"guard":"three_real_paid_upgrades_frozen_active_inputs_and_next_material","passed":failures.size()==start,"transactions":detail})

func _guard_cancel_tint() -> void:
	var start: int=failures.size()
	var detail: Array[Dictionary]=[]
	var saw_red:=false
	var saw_white:=false
	for tier: int in range(4):
		for after_contact: bool in [false,true]:
			var state: Dictionary=await _arena("hit24",60,"guard_tint_cancel_%d_%s"%[tier,str(after_contact)],tier)
			if state.is_empty():return
			await _begin(state);main.damage_flash_timer=.3
			for tick: int in range(9 if after_contact else 3):await _step(state)
			var before_draws: int=main.material_probe_draws
			var world_before: float=main.elapsed
			var flash_before: float=main.damage_flash_timer
			var expected_tint: Color=Color(1,.65,.6) if flash_before>0 and int(world_before*15)%2==0 else Color.WHITE
			await _record(state,"tint")
			var actual: Dictionary=main.material_probe_last.duplicate(true)
			var tint_ok:=false
			if capture:
				tint_ok=main.material_probe_draws>before_draws and actual.get("tint")==expected_tint and actual.get("tier")==tier and main.elapsed==world_before and main.damage_flash_timer==flash_before
				check(tint_ok,"Native exact blink phase/tier reaches fresh delegated draw without advancing action/world clock")
				if actual.get("tint")==Color(1,.65,.6):saw_red=true
				if actual.get("tint")==Color.WHITE:saw_white=true
			var victim: Dictionary=main.enemies[0]
			var hp_before: float=victim.hp
			main.set_region("forest",main.hero,false)
			for tick: int in range(24):driver.step()
			check(not main.sword_active and not main.sword_pending and main.attack_timer==0 and not main.sword_review_snapshot().enabled,"Native map cancellation immediately closes material pose/FX scope")
			check(victim.hp==hp_before and game.energy==95 and hp_before==1000-(14+tier*8 if after_contact else 0),"No delayed contact/duplicate/refund after native cancellation")
			await _record(state,"after_cancel")
			detail.append({"tier":tier,"cancel_after_contact":after_contact,"hp_preserved":hp_before,"source_closed":not main.sword_review_snapshot().enabled,"tint_GPU_checked":capture,"tint_assertion_passed":tint_ok if capture else null,"native_world_elapsed":world_before,"native_damage_flash_timer":flash_before,"native_blink_index":int(world_before*15),"expected_tint_RGBA":[expected_tint.r,expected_tint.g,expected_tint.b,expected_tint.a],"completed_active_draw":actual,"draws_before":before_draws})
	if capture:check(saw_red and saw_white,"Both actual native red and white hurt-blink phases observed across the eight material contexts")
	guards.append({"guard":"four_material_hurt_tint_and_native_map_cancel_before_after_contact","passed":failures.size()==start,"subcontexts":detail,"native_red_phase_observed":saw_red if capture else null,"native_white_phase_observed":saw_white if capture else null,"map_UI_route_claimed":false})

func _guard_pause_save() -> void:
	var start: int=failures.size()
	for tier: int in [0,3]:
		var state: Dictionary=await _arena("hit24",60,"guard_pause_Save5_"+str(tier),tier)
		if state.is_empty():return
		await _begin(state)
		for tick: int in range(3):await _step(state)
		await driver.tap_key(KEY_ESCAPE)
		var timer: float=main.attack_timer
		var profile: Dictionary=main.melee_profile.duplicate(true)
		var hp_before: float=_health()
		for tick: int in range(6):driver.step()
		check(main.ui.modal and main.attack_timer==timer and main.sword_pending and main.melee_profile==profile and _health()==hp_before,"Endpoint tier pause freezes actual event/source/profile")
		var saved: bool=game.save_game()
		var packed: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(game.save_override))) if saved else null
		check(saved and packed is Dictionary and packed.get("version",-1)==5 and main.attack_timer==timer and main.sword_pending,"Real private Save5 write during pause does not resolve native contact")
		await driver.tap_key(KEY_ESCAPE);await _complete(state)
	guards.append({"guard":"endpoint_tiers_pause_and_private_Save5_write","passed":failures.size()==start,"tiers":[0,3],"load_roundtrip_claimed":false})

func _guard_low_energy() -> void:
	var start: int=failures.size()
	for tier: int in range(4):
		var state: Dictionary=await _arena("empty",60,"guard_low_energy_"+str(tier),tier,4.0)
		if state.is_empty():return
		var sequence: int=main.melee_sequence
		var profile: Dictionary=main.melee_profile.duplicate(true)
		await driver.tap_key(KEY_SPACE)
		check(not main.sword_active and not main.sword_pending and main.attack_timer==0 and game.energy==4.0 and main.melee_sequence==sequence and main.melee_profile==profile,"Actual energy<5 rejects every material without capturing profile, fee or pose")
	guards.append({"guard":"four_material_native_energy_precheck","passed":failures.size()==start})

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
	var report: Dictionary={"schema":"lv_sword_E_four_material_Main01","scope":"Private E four-material increment.36 hit/miss/empty contexts at30/60/144 or12GPU60; four focused groups for real upgrades, captured inputs, cancel+tint, endpoint pause/Save5 and low energy. Other species compose prior E0 evidence and pure tier-equivalence only, not a new Main Cartesian product. No FPS/normal/E1 claim.","status":status,"passed":failures.is_empty() and status=="completed","checks":checks,"failures":failures,"capture":capture,"only60":only60,"cases":cases,"guards":guards,"geometry_equivalence":geometry_equivalence,"rows":rows,"PNGs":png_count,"focus_lost":focus_lost,"focus_ledger":focus_ledger,"sources_before":before_sources,"sources_after":after,"teardown":teardown,"personal_save_accessed":false,"autoload_pack_restored":pack_restored,"private_save_override_restored":not owns_progress or game.save_override==old_override,"Save5_load_roundtrip_claimed":false,"publication":false,"E1_complete":false}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file!=null: file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"cases":cases.size(),"guards":guards.size(),"PNGs":png_count,"report":output_root+"/report01.json"}))
	quit(0 if report.passed else 1)
