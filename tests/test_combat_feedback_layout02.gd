extends SceneTree
## Same family32 input/pose/contact oracles, with the private feedback layout enabled.
const PILOT := "res://scripts/review/main_sword_feedback_probe02.gd"
const E_BODY := "res://assets/art/action_v6/sword_east_cycle01/rig_cycle01/fixture_pending01.json"
const E_GEAR := "res://assets/art/action_v6/sword_e_materials01/fixture01.json"
const S_GEAR := "res://assets/art/action_v6/sword_s_materials01/fixture01.json"
const ARC_GEAR := "res://assets/art/action_v6/sword_own_arc6_source01/fixture03.json"
const ROUTES := "res://docs/evidence/e1_sword_family32_Main_20261111/approach_routes01.json"
const FREEZE := "res://docs/evidence/e1_combat_feedback_layout_20261111/source_freeze02.json"
const Driver = preload("res://tests/real_input_driver.gd")
const Layout = preload("res://scripts/review/combat_feedback_layout02.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const E = preload("res://scripts/review/melee_contact_e05.gd")
const Own = preload("res://scripts/review/melee_contact_s_arc6_01.gd")
const Timeline = preload("res://scripts/action_definitions.gd")
const KEYS := [0,16,40,80,120,160,215,280,330]
const BODY := {
	"slime":Rect2(-10,-18,20,16), "bat":Rect2(-7,-25,14,18),
	"machine":Rect2(-12,-24,24,18), "guardian":Rect2(-29,-56,58,54),
}

var main: Node
var game: Node
var driver: RefCounted
var caption: Label
var output := ""
var private_dir := ""
var owns_progress := false
var old_override := ""
var old_pack: Dictionary = {}
var freeze: Dictionary = {}
var capture := false
var only60 := false
var focused := false
var focus_lost := false
var checks := 0
var failures: Array[String] = []
var reports: Array[Dictionary] = []
var frames: Array[Dictionary] = []
var capture_count := 0
var east_body: Dictionary
var east_gear: Dictionary
var south_gear: Dictionary
var arc_gear: Dictionary
var safe_guard: Dictionary={}

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, label: String) -> bool:
	checks += 1
	if not condition:
		failures.append(label)
		push_error(label)
	return condition

func read(path: String) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return data if data is Dictionary else {}

func pins(phase: String) -> void:
	for path: String in freeze.pins:
		check(FileAccess.get_sha256(path) == freeze.pins[path], phase + " source pin " + path)

func _lose_focus() -> void:
	if not focused:
		return
	focus_lost = true
	var file := FileAccess.open(output+"/focus_abort01.json",FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"completed":reports.size(),"PNG":capture_count,"last_frame":frames.back() if not frames.is_empty() else {}}, "\t",true,true))
		file.close()
	quit(2)

func arm_focus() -> bool:
	root.focus_exited.connect(_lose_focus)
	var stable := 0
	for tick: int in range(120):
		if tick % 30 == 0:
			DisplayServer.window_move_to_foreground()
			root.grab_focus()
		await process_frame
		stable = stable+1 if DisplayServer.window_is_focused() else 0
		if stable >= 8:
			focused = true
			return check(not main.started,"Stable actual window focus at the private title")
	return check(false,"OS did not grant stable focus")

func setup() -> bool:
	freeze = read(FREEZE)
	if not check(freeze.get("schema") == "lv_combat_feedback_private_Main_freeze02","Finite family source manifest"):
		return false
	pins("before")
	if not failures.is_empty():
		return false
	game = root.get_node_or_null("Game")
	if not check(game != null,"Native autoload available"):
		return false
	old_override = str(game.save_override)
	old_pack = game.pack().duplicate(true)
	if not check(old_override.is_empty(),"Exclusive private save ownership"):
		return false
	private_dir = "user://combat_feedback_stable_Main_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir) == OK,"Create fresh private progress namespace"):
		return false
	game.save_override = private_dir+"/initial.json"
	owns_progress = true
	if not check(not game.has_save(),"No preloaded test progress"):
		return false
	var script: Script = load(PILOT) as Script
	if not check(script != null and script.can_instantiate(),"Late-load the private native controller"):
		return false
	main = script.new()
	main.sword_review_enabled = true
	main.sword_s_enabled = true
	main.sword_arc_enabled = true
	main.combat_feedback_layout_enabled=true
	root.add_child(main)
	main.set_process(false)
	if not check(main.sword_review_source.valid and main.sword_s_source.material_valid and main.sword_arc_source.valid,"All three independent source readers initialized"):
		return false
	check(main.sword_review_source.textures.size() == 24 and main.sword_s_source.textures.size() == 46 and main.sword_arc_source.textures.size() == 310,"Exact finite source caches for E/S/Arc6")
	driver = Driver.new(main,1.0/60.0)
	root.size = Vector2i(960,540)
	root.content_scale_size = Vector2i(960,540)
	root.title = "Lunavale - private sword family 8x4 controller"
	if main.music != null:
		main.music.set_volume(0)
	if capture and not await arm_focus():
		return false
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return check(false,"Fresh title and prologue input failed")
	if not check(main.started and not main.ui.modal and game.equipment == 0,"Actual new story selected"):
		return false
	var layer := CanvasLayer.new()
	layer.layer = 20
	main.add_child(layer)
	caption = Label.new()
	caption.position = Vector2(12,88)
	caption.add_theme_color_override("font_color",Color("f3d1a0"))
	layer.add_child(caption)
	east_body = read(E_BODY)
	east_gear = read(E_GEAR)
	south_gear = read(S_GEAR)
	arc_gear = read(ARC_GEAR)
	return failures.is_empty()

func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture" and not capture:
			capture = true
		elif arg == "--only-60" and not only60:
			only60 = true
		elif arg.begins_with("--evidence-root=") and output.is_empty():
			output = arg.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if not output.begins_with("res://test-results/") or ".." in output or output.contains(char(92)) or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if capture and DisplayServer.get_name() == "headless":
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	if not await setup():
		await finish("setup_failed")
		return
	var declared := read(ROUTES)
	if not check(declared.schema == "lv_sword_family32_fixed_routes01" and declared.cases.size() == 64,"Independent 8x4 routes for two outcomes"):
		await finish("fixture_failed")
		return
	var rates: Array[int] = [60]
	if not only60:
		rates.assign([30,60,144])
	for rate: int in rates:
		for fixture: Dictionary in declared.cases:
			var state: Dictionary = await approach(declared.frozen_start,fixture,rate)
			if not state.is_empty():
				await gesture(state)
				reports.append(state)
			if not failures.is_empty():
				await finish("case_failed")
				return
	check(reports.size() == rates.size()*64,"Every real input route executed exactly once per rate")
	check_feedback_pure()
	if capture and failures.is_empty():
		await check_feedback_safe_area(declared)
	await finish("completed")

func approach(start: Dictionary, fixture: Dictionary, rate: int) -> Dictionary:
	var label := "%s_%s_%s_%d" % [fixture.view,fixture.material,fixture.outcome,rate]
	driver.release_all()
	main.ui.close()
	game.save_override = private_dir+"/"+label+".json"
	game.equipment = int(fixture.tier)
	game.skills.combat = 0
	game.food_buff = 0
	game.hunger = 100
	game.hp = game.max_hp()
	game.energy = 100
	game.action_rest = 30
	game.minutes = 480
	var arrival := Vector2(start.arrival[0],start.arrival[1])
	main.set_region("farm",arrival,false)
	for field: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:
		main.world.get(field).clear()
	main.world.water_polygon = PackedVector2Array()
	main.enemies.clear()
	main.world.refresh_resource_navigation()
	main.family_probe_draw.clear()
	main.family_probe_enemy.clear()
	var axis := Vector2(fixture.axis[0],fixture.axis[1])
	var target := arrival + axis*float(start.initial_spacing)
	main.enemies.append({"id":"family:"+label,"kind":fixture.species,"pos":target,"hp":1000.0,"max_hp":1000.0,
		"cooldown":10.0,"windup":0.0,"hurt":0.0,"path":PackedVector2Array(),"moving":false,"anim_time":0.0})
	driver.dt = 1.0/float(rate)
	driver.steer(axis)
	var steps := 0
	var stop: float = float(fixture.approach_stop)
	for tick: int in range(256):
		if (target-main.hero).dot(axis) <= stop:
			break
		driver.step()
		steps += 1
	driver.release_all()
	driver.step()
	var origin: Vector2 = main.hero
	var offset := target-origin
	var center := offset.dot(axis)
	if not check(steps > 5 and center <= stop and center >= stop-112.0/float(rate)-0.002 and absf(offset.cross(axis)) < 0.012,"Native fixed-target approach within first step interval "+label):
		return {}
	if not check(main.enemies[0].pos == target and main.actor_direction(main.facing) == fixture.view and main.world.has_line_of_sight(origin,target) and main.world.walkable(origin),"Fixed enemy, actual facing, free actor and native LOS "+label):
		return {}
	await driver.tap_key(KEY_5)
	if not check(main.tool == 4,"Real sword hotkey "+label):
		return {}
	game.energy = 100.0
	game.action_rest = 30
	return {
		"case":label,"view":fixture.view,"tier":int(fixture.tier),"material":fixture.material,"species":fixture.species,
		"expects_hit":fixture.expects_hit,"rate":rate,"arrival":arrival,"origin":origin,"fixed_target":target,
		"center_distance":center,"walk_steps":steps,"weapon_cost":5.0,"expected_damage":14.0+8.0*int(fixture.tier),
		"keys":[],"contact":{},"before_hp":1000.0,"after_hp":1000.0,"fee":0.0,
		"capture":capture and rate == 60,"sequence_capture":capture and rate == 60 and int(fixture.tier) == 0 and fixture.expects_hit,
	}

func expected_gear(state: Dictionary, key: int) -> Array[String]:
	var paths: Array[String] = []
	if key in [0,8]:
		return paths
	var view: String = state.view
	var tier: int = state.tier
	var material: String = state.material
	if view == "right":
		var row: Dictionary = east_body.rows[key].pose
		paths.append(row.gear_path if tier == 0 else east_gear.gear_paths[material][row.gear_view])
	elif view == "down":
		var projection: String = south_gear.key_views[key]
		paths.append(south_gear.starter_paths[projection] if tier == 0 else south_gear.gear_paths[material][projection])
	else:
		var fixture: Dictionary = arc_gear.views[view]
		paths.append(fixture.equipment_paths[material][fixture.rows[key].projection])
	return paths

func actual_gear(commands: Array) -> Array[String]:
	var paths: Array[String] = []
	for command: Dictionary in commands:
		if command.kind == "equipment" and not paths.has(command.path):
			paths.append(command.path)
	return paths

func sample_pose(state: Dictionary) -> Dictionary:
	var snapshot: Dictionary = main.family_snapshot()
	var elapsed: float = Timeline.duration("sword")-main.attack_timer
	var expected_key := 0
	for key: int in range(KEYS.size()):
		if elapsed >= float(KEYS[key])/1000.0:
			expected_key = key
	if not check(snapshot.enabled and snapshot.valid and snapshot.view == state.view and snapshot.frame == expected_key and snapshot.captured_tier == state.tier,"Actual source choice from committed direction/tier/clock "+str(state.case)):
		return snapshot
	check(snapshot.source_loads == 1 and snapshot.cached_sources == (24 if state.view=="right" else (46 if state.view=="down" else 310)),"No per-step source loads")
	check(actual_gear(snapshot.pose.commands) == expected_gear(state,expected_key),"Exactly the selected rigid material texture")
	var motion: Dictionary = main.motion_snapshot()
	check(motion.equipment_kind == "sword" and motion.direction == state.view and int(motion.equipment_tier) == state.tier and main.action_damage == state.expected_damage,"Native motion still uses the immutable capture")
	if not state.keys.has(expected_key):
		state.keys.append(expected_key)
	return snapshot

func gesture(state: Dictionary) -> void:
	var east: bool = state.view == "right"
	var expected: Dictionary = E.capture(state.view,state.tier) if east else Own.capture(state.view,state.tier)
	var history: int = main.melee_records.size()
	var inventory: Dictionary = game.inventory.duplicate(true)
	var money: int = game.money
	var skill: Dictionary = game.skills.duplicate(true)
	await driver.tap_key(KEY_SPACE)
	if not check(main.sword_active and main.sword_pending and main.attack_timer == .34 and game.energy == 95.0,"Native real-input attack, 340ms and one fee"):
		return
	var actual_profile: Dictionary = main.melee_profile if east else main._s_action.get("profile",{})
	check(not expected.is_empty() and actual_profile == expected,"Selected actual contact profile has no alternate direction")
	var shown := sample_pose(state)
	if state.sequence_capture:
		await save_frame(state,"action_start",shown)
	var tokens := 0
	var changed := 0
	for step: int in range(ceili(.34*float(state.rate))+2):
		var pending: bool = main.sword_pending
		var event_due: bool = pending and maxf(0.0,main.attack_timer-driver.dt) <= Timeline.duration("sword")-Timeline.contact_time("sword")
		var hp: float = main.enemies[0].hp
		var enemy_before: Vector2 = main.enemies[0].pos
		if event_due and state.capture:
			await save_frame(state,"before_contact",main.family_snapshot())
		driver.step()
		var just_contact: bool = pending and not main.sword_pending
		check(just_contact == event_due,"One native 120ms crossing")
		if just_contact:
			tokens += 1
			var contacts: Array = main.melee_records.slice(history) if east else main._s_action.contacts
			if not check(contacts.size() == 1,"Single actual pre-recoil record"):
				return
			var event: Dictionary = contacts[0]
			var local: Rect2 = BODY[state.species]
			var target_body := Rect2(enemy_before+local.position,local.size)
			var motion_push: Vector2 = (enemy_before-Vector2(state.origin)).normalized()*12.0
			var enemy_after: Vector2 = main.world.move_actor(enemy_before,motion_push) if state.expects_hit else enemy_before
			check(event.profile == expected and event.origin == state.origin and event.captured_origin == state.origin and event.enemy_before == enemy_before and event.geometry.body == target_body,"Correct immutable profile/current victim body before native recoil")
			check(event.LOS and event.admitted == state.expects_hit and event.geometry.hit == state.expects_hit and main.enemies[0].pos == enemy_after,"Independent route oracle, native LOS and exact recoil")
			if state.expects_hit:
				check(Own.Backend.closed_contains(target_body,event.point_before_knockback),"Contact witness belongs to the actual pre-recoil vulnerable body")
			if not east:
				check(not main._s_action.token_pending and main._s_action.resolve_count == 1,"Shared resolver consumes exactly one token")
			state.contact = event.duplicate(true)
			state.enemy_after = enemy_after
		if float(main.enemies[0].hp) != hp:
			changed += 1
		var expected_hp: float = 1000.0 - (float(state.expected_damage) if tokens == 1 and state.expects_hit else 0.0)
		check(float(main.enemies[0].hp) == expected_hp and game.energy == 95.0 and main.hero == state.origin,"No extra HP/cost mutation or actor position fitting")
		if not main.sword_active:
			break
		shown = sample_pose(state)
		if state.capture and (just_contact or state.sequence_capture):
			await save_frame(state,"after_contact" if just_contact else "active",shown)
		if not failures.is_empty():
			return
	check(tokens == 1 and changed == int(state.expects_hit) and state.keys == [0,1,2,3,4,5,6,7,8],"Actual 340ms completion has nine keys and one contact event")
	check(not main.sword_active and not main.sword_pending and main._s_action.is_empty() and main.attack_timer == 0.0,"Native end discards the active contact state")
	check(main.melee_records.size() == history+(1 if east else 0),"E remains inherited, all other views use the shared resolver")
	check(game.inventory == inventory and game.money == money and game.skills == skill,"Controlled nonlethal route grants no synthetic rewards")
	state.after_hp = float(main.enemies[0].hp)
	state.fee = 100.0-float(game.energy)
	state.tokens = tokens
	state.hp_changes = changed
	driver.step()
	check(main.motion_snapshot().state == "idle","Native visual state returns to idle")
	if state.capture and state.expects_hit:
		await save_frame(state,"returned_idle",main.family_snapshot())

func save_frame(state: Dictionary, stage: String, shown: Dictionary) -> void:
	var before: int = main.family_draw_count(state.view)
	var world_time: float = main.elapsed
	var timer: float = main.attack_timer
	var expected_tint: Color = Color(1,.65,.6) if main.damage_flash_timer>0 and int(world_time*15)%2 == 0 else Color.WHITE
	caption.text = "%s | %s | %s | %s | %.1f ms" % [state.view,state.material,state.species,stage,1000.0*(.34-timer)]
	main.family_probe_enemy.clear()
	main.queue_redraw()
	for tick: int in range(2):
		await process_frame
	await RenderingServer.frame_post_draw
	if focus_lost:
		return
	check(DisplayServer.window_is_focused() and not main._app_interrupted,"Actual native focused readback")
	check(main.elapsed == world_time and main.attack_timer == timer,"Capture does not advance native clock")
	var readback: Dictionary = main.family_probe_draw.duplicate(true)
	if shown.enabled:
		check(main.family_draw_count(state.view)>before and readback.draws==1 and readback.view==state.view and readback.tier==state.tier and readback.frame==shown.frame and readback.gear_paths==expected_gear(state,shown.frame) and readback.tint==expected_tint,"Exactly the visible captured material draw reached the actual viewport")
	else:
		check(main.family_draw_count(state.view)==before,"Returned native idle has no active weapon draw")
	var image: Image = root.get_texture().get_image()
	check(image.get_size()==Vector2i(960,540),"Native viewport image size")
	var path := output+"/%03d_%s_%s.png" % [capture_count,state.case,stage]
	check(image.save_png(path)==OK,"Save scoped native original")
	var hero: Vector2 = driver.world_to_screen(main.hero)
	var enemy: Vector2 = driver.world_to_screen(main.enemies[0].pos)
	var pose: Dictionary = shown.pose if shown.enabled else {}
	var feedback: Dictionary=main.combat_feedback_snapshot()
	check_feedback_frame(feedback,state,stage)
	frames.append({
		"case":state.case,"view":state.view,"tier":state.tier,"stage":stage,"elapsed":.34-timer,
		"frame":shown.frame,"hero_screen":[hero.x,hero.y],"enemy_screen":[enemy.x,enemy.y],
		"hero_world":[main.hero.x,main.hero.y],"enemy_world":[main.enemies[0].pos.x,main.enemies[0].pos.y],
		"enemy_sprite":main.family_probe_enemy.duplicate(true),"path":path,"sha256":FileAccess.get_sha256(path),
		"pose":pose,"draw":readback,"feedback":feedback,
	})
	capture_count += 1

func check_feedback_frame(layout: Dictionary,state: Dictionary,stage: String) -> void:
	if not check(not layout.is_empty() and layout.safe.has_area(),"Native frame has safe overlay scope"):
		return
	var rects: Array[Rect2]=[]
	for index: int in range(int(layout.base_blocker_count)):
		rects.append(layout.blockers[index])
	check(layout.bars.size()==1,"Exactly one real enemy bar requested in controlled route")
	for item: Dictionary in layout.bars.values():
		var chosen: Rect2=item.placed
		check(chosen.has_area() and Layout.fits(chosen,layout.safe,rects),"Native bar remains visible, safe and clear of hero/gear/FX/HUD")
		if item.enemy.has_area():
			check(not chosen.intersects(item.enemy),"Native bar clears its own enemy silhouette")
		rects.append(chosen)
	var want_number: bool=bool(state.expects_hit) and not state.contact.is_empty()
	check(layout.numbers.size()==int(want_number),"A native sword damage number exists exactly when current route hit")
	for item: Dictionary in layout.numbers:
		var chosen: Rect2=item.placed
		check(chosen.has_area() and Layout.fits(chosen,layout.safe,rects),"Native number remains visible, safe and clear of actor/gear/bar/FX/HUD")
		rects.append(chosen)
	check(layout.texture_reads==layout.source_bounds_cache,"At most one source read for each finite region")
	if stage=="returned_idle":
		check(layout.bars.size()==1 and layout.numbers.size()==1,"Readable feedback remains through normal animation end")

func check_feedback_pure() -> void:
	var safe:=Rect2(8,8,144,100)
	var wanted:=Rect2(32,38,36,4)
	var none: Array[Rect2]=[]
	check(Layout.place(wanted,safe,none)==wanted,"Existing safe original placement remains exact")
	var actor: Array[Rect2]=[Rect2(41,14,20,63)]
	var moved: Rect2=Layout.place(wanted,safe,actor)
	check(moved.has_area() and moved!=wanted and Layout.fits(moved,safe,actor),"Close actor gets a nonoverlapping relocation")
	var edge:=Rect2(-9,32,36,4)
	check(Layout.place(edge,safe,none).position.x==safe.position.x,"Safe margin clamps an edge placement")
	var crowded: Array[Rect2]=[safe]
	check(not Layout.place(wanted,safe,crowded).has_area(),"No overlay is drawn in a wholly blocked safe area")

func check_feedback_safe_area(declared: Dictionary) -> void:
	var fixture: Dictionary={}
	for row: Dictionary in declared.cases:
		if row.view=="down" and int(row.tier)==0 and row.expects_hit:
			fixture=row
			break
	if not check(not fixture.is_empty(),"Native safe-area fixture exists"):
		return
	var state: Dictionary=await approach(declared.frozen_start,fixture,60)
	if state.is_empty():
		return
	state.case="safe_area_down_starter"
	state.sequence_capture=false
	main.ui.set_safe_insets(Vector4(42,28,36,24))
	await gesture(state)
	var current: Dictionary=main.combat_feedback_snapshot()
	var area: Rect2=main.ui.safe_ui_rect()
	check(current.safe==area.grow(-2.0),"Live simulated safe insets match actual HUD bounds")
	main.float_text(main.hero+Vector2(-34,17),"Coleta",Color("e6cca0"))
	var ordinary: Dictionary=main.particles.back()
	check(not ordinary.has("sword_feedback_enemy"),"Existing noncombat text has no sword layout tag")
	await save_frame(state,"safe_area_legacy_text",main.family_snapshot())
	current=main.combat_feedback_snapshot()
	check(current.unchanged_legacy_texts==1 and current.numbers.size()==1,"Native unrelated text uses literal old draw branch")
	check(ordinary.pos==main.hero+Vector2(-34,17)-Vector2(0,42),"Existing unrelated world binding remains exact")
	safe_guard={"safe":current.safe,"hud":area,"legacy_text":ordinary.duplicate(true),
		"number_count":current.numbers.size(),"untagged_draw_count":current.unchanged_legacy_texts,
		"scope":"Simulated insets in the actual viewport, not a physical phone claim"}
	main.ui.set_safe_insets(Vector4.ZERO)

func finish(status: String) -> void:
	if driver != null:
		for message: String in driver.failures:
			check(false,"RealInputDriver "+message)
		driver.release_all()
		driver.main=null
		driver.tree=null
		driver=null
	if is_instance_valid(main):
		check(main.sword_review_errors.is_empty() and main.melee_errors.is_empty() and main.sword_s_errors.is_empty(),"No actual source or selected contact fallback error")
	if focused:
		check(DisplayServer.window_is_focused() and not focus_lost,"Actual focus intact at end")
	focused = false
	if not freeze.is_empty():
		pins("after")
	var teardown: Dictionary = {"released":true}
	if is_instance_valid(main):
		teardown = await Shutdown.shutdown(self,main)
		main = null
		check(teardown.released,"Scene and audio released")
	var restored := false
	if owns_progress:
		restored = game.unpack(old_pack)
		check(restored,"Restore pre-assay autoload pack")
		game.save_override = old_override
		for name: String in DirAccess.get_files_at(private_dir):
			check(DirAccess.remove_absolute(private_dir+"/"+name)==OK,"Remove only owned private save")
		check(DirAccess.remove_absolute(private_dir)==OK,"Remove only owned private namespace")
	var report := {
		"schema":"lv_combat_feedback_private_Main_native02","status":status,
		"passed":status=="completed" and failures.is_empty(),"checks":checks,"failures":failures,
		"cases":reports,"PNG":capture_count,"frames":frames,"capture":capture,"only60":only60,"safe_area_guard":safe_guard,
		"focus_lost":focus_lost,"teardown":teardown,"autoload_pack_restored":restored,
		"private_override_restored":not owns_progress or game.save_override==old_override,
		"composed_guard_scope":freeze.get("composed_guards",{}),
		"scope":"Private fixed-target farm arena. Native walking, gesture and contact. No natural mine encounter or release.",
		"personal_save_accessed":false,"normal_publication":false,"E1_complete":false,
	}
	var file := FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report,"\t",true,true))
		file.close()
	print(JSON.stringify({"status":status,"checks":checks,"failures":failures.size(),"cases":reports.size(),"PNG":capture_count}))
	quit(0 if report.passed else 1)

