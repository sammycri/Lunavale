extends SceneTree
## API3 real viewport input. Natural01 coordinates are INITIAL calibrations here,
## never a claim of natural walking, animation approval or a retaken Natural01.
const Grid=preload("res://scripts/world_grid.gd")
const Intent=preload("res://scripts/work_intent.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const Catalog=preload("res://scripts/production_kit_catalog.gd")
const Actions=preload("res://scripts/action_definitions.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const NormalClock=preload("res://tests/normal_mining_test_contract.gd")
const FEET:=[Vector2(803.76806640625,665.128173828125),Vector2(842.01171875,673.128173828125)]
const LOOK:=[Vector2(0.7071067811865476,0.7071067811865476),Vector2(-0.7071067811865476,0.7071067811865476)]
const ORE_CELL:=Vector2i(25,21)
const POINT:=Vector2(816.25,688.75)
var main: Node
var game: Node
var driver: RefCounted
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var materials: Array[Dictionary]=[]
var captures: Array[String]=[]
var events:=0
var case_name:="startup"
var directory:=""
var capture:=false
var saved_emulation:=false
var output_root:="res://test-results/pointer_work_input"

func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(case_name+": "+message);push_error(case_name+": "+message)
func _xy(point: Vector2) -> Array: return [point.x,point.y]
func _cell(cell: Vector2i) -> Array: return [cell.x,cell.y]
func _pointer_is(point: Vector2) -> bool:
	var actual: Variant=main.get("pointer_work_point")
	return actual is Vector2 and Vector2(actual).distance_to(point)<0.01
func _pointer_clear() -> bool: return main.get("pointer_work_point")==Vector2.INF

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/touch_controls.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://scripts/action_definitions.gd","res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd",Catalog.PATH,"res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://tests/normal_mining_test_contract.gd","res://tests/test_pointer_work_input.gd","res://project.godot"]: result[path]=FileAccess.get_sha256(path)
	for kind: String in Catalog.MINERAL_IDS:
		var entry:=Catalog.mineral_result(kind)
		if entry.success:
			result[str(entry.path)]=FileAccess.get_sha256(str(entry.path))
			result[str(entry.definition.path)]=FileAccess.get_sha256(str(entry.definition.path))
	return result

func _run() -> void:
	capture="--capture" in OS.get_cmdline_user_args()
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
	if capture and DisplayServer.get_name()=="headless": push_error("Pointer stills require a renderer");quit(1);return
	Catalog.reload();Geometry.use_legacy_fixture()
	var before:=_hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://pointer_work_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	var prefs:=ConfigFile.new()
	prefs.set_value("preferences","touch_controls","on");prefs.set_value("preferences","music",0.0);prefs.set_value("preferences","sfx",0.0)
	prefs.save(directory+"/preferences.cfg")
	saved_emulation=Input.emulate_mouse_from_touch
	main=load("res://scenes/main.tscn").instantiate()
	_check(not main.mineral_profile_fixture,"Use normal ProductionKit publication, not authoring fixtures")
	root.add_child(main);main.set_process(false);driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Start isolated story through title input")
	_check(await driver.activate_button("Abrir a porta"),"Finish prologue through keyboard input")
	main.music.set_volume(0)
	_check(Intent.REVISION=="work-intent-3-tile-aim" and Actions.contact_time("pickaxe")==0.21 and Actions.duration("pickaxe")==0.42,"Exercise API3 with unchanged Actions fallback; verify selected Main clock per real click")
	var ready:=_materials()
	if capture: DisplayServer.window_move_to_foreground();await driver.settle(8)
	if ready:
		for kind: String in Catalog.MINERAL_IDS:
			for rate: int in [30,60,144]:
				for origin_index: int in range(2): await _mouse_hit(kind,rate,origin_index)
		for variant: String in ["empty","wall","removed","moved"]: await _refusal(variant)
		for variant: String in ["self","far"]: await _fallback(variant)
		for origin_index: int in range(2): await _soil(origin_index)
		Input.emulate_mouse_from_touch=false # Harness only; production config untouched.
		await _touch_and_gui()
		await _movement_and_clear()
		Input.emulate_mouse_from_touch=saved_emulation
		await _transitions()
	for failure: String in driver.failures: _check(false,"Driver: "+failure)
	_check(captures.size()<=3,"Optional output is at most three hover stills")
	Input.emulate_mouse_from_touch=saved_emulation
	_check(Input.emulate_mouse_from_touch==saved_emulation,"Restore automatic mouse-emulation setting")
	var after:=_hashes()
	_check(before==after,"Runtime/tests/four real sources remain byte-identical")
	var report: Dictionary={"contract":Intent.REVISION,"checks":checks,"failures":failures,"materials":materials,"cases":observations,"input_events":driver.event_count+events,"captures":captures,"source_before":before,"source_after":after,"hashes_stable":before==after,"emulation_restored":Input.emulate_mouse_from_touch==saved_emulation,
		"scope":"Real viewport MouseMotion/MouseLeft/ScreenTouch and explicit DEVICE_ID_EMULATION; four normal ProductionKit sources x three rates x two initial Natural01-coordinate calibrations, not natural walking. Exact neighbouring tile/hover/immutable active intent, refusal/fallback, real hoe/seed/watering transactions, keyboard and touch joystick clearing, virtual button and GUI separation, menu/title/region cleanup. Automatic mouse emulation is disabled only by the harness for the explicit touch stream then restored. Cleared isolated arenas and initial facing fixtures; no animation, native-device, campaign or Natural01-pass claim. No source/asset copies; optional three hover stills only."}
	report.capture_presentation={"performed":capture,"refresh_before_still":"Main._process(0.0)","simulation_delta":0.0,"toolbar_selected_state_certified":false,"limit":"Toolbar highlight has no public semantic selected-state API; style/private state is not mirrored by this harness."}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release scene/audio after pointer input tests")
	report.teardown=teardown;report.checks=checks
	DirAccess.make_dir_recursive_absolute(output_root)
	var output:=FileAccess.open(output_root+("/gpu.json" if capture else "/headless.json"),FileAccess.WRITE)
	if output: output.store_string(JSON.stringify(report,"\t"));output.close()
	else: _check(false,"Write pointer input report")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d pointer-work input checks; %d events; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,report.input_events,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _materials() -> bool:
	var valid:=true
	for kind: String in Catalog.MINERAL_IDS:
		var entry:=Catalog.mineral_result(kind)
		_check(entry.success,"Normal catalog resolves real material: "+kind)
		if not entry.success: valid=false;continue
		var active:=Geometry.profile(kind)
		var exact: bool=active.get("source","")==entry.definition.path and active.get("revision","")==entry.definition.geometry_revision and bool(active.get("art_approved",false)) and not bool(active.get("provisional",true))
		var hashed: bool=FileAccess.get_sha256(str(entry.definition.path))==str(entry.definition.source_sha256)
		_check(exact and hashed,"Normal startup installs exact approved PNG/metadata: "+kind)
		valid=valid and exact and hashed
		materials.append({"id":kind,"source":str(entry.definition.path),"source_sha256":str(entry.definition.source_sha256),"metadata":str(entry.path),"revision":str(entry.definition.geometry_revision)})
	return valid

func _fixture(label: String, region: String="stone", feet: Vector2=Vector2(803.76806640625,665.128173828125), look: Vector2=Vector2(0.7071067811865476,0.7071067811865476)) -> void:
	case_name=label;driver.release_all();main.ui.close();game.new_game()
	main.set_region(region,feet,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear()
	# Declared calibration at setup only; this test never calls it a walk route.
	main.facing=look;main.cancel_tool_action();main.attack_timer=0;main.autosave=0
	game.energy=100;game.action_rest=30;driver.nav_key=""
	_check(main.hero==feet and main.world.walkable(feet),"Initial calibration is literal and walkable")
	_check(main.mining_stroke_review_profile.is_empty(),"No authoring stroke/solver override")
	await driver.advance(0)

func _ore(kind: String="copper") -> Dictionary:
	var resource: Dictionary={"id":"test:pointer:"+case_name,"kind":kind,"pos":Grid.center(ORE_CELL),"tile_origin":ORE_CELL,"tile_size":Vector2i.ONE,"hp":3}
	main.world.resources.append(resource);main.world.refresh_resource_navigation()
	return resource

func _motion(world: Vector2) -> void:
	var point: Vector2=driver.world_to_screen(world)
	var event:=InputEventMouseMotion.new();event.position=point;event.global_position=point
	Input.parse_input_event(event);Input.flush_buffered_events();events+=1
	await driver.settle(2)

func _mouse_hit(kind: String, rate: int, origin_index: int) -> void:
	driver.dt=1.0/float(rate)
	await _fixture("mouse_%s_%d_origin%d"%[kind,rate,origin_index],"stone",FEET[origin_index],LOOK[origin_index])
	var resource:=_ore(kind)
	await driver.tap_key(KEY_4);await _motion(POINT)
	var preview: Dictionary=main.mining_preview()
	_check(preview.get("resource_id","")==resource.id and preview.get("cell")==ORE_CELL,"Hover points at exact mineral cell before click")
	_check(_pointer_is(POINT) and main.work_intent("pickaxe").get("pointer_point") is Vector2,"Hover records an explicit pointer, not a guessed target")
	_check(Intent.preview(main.hero,LOOK[origin_index]).cell!=ORE_CELL,"Calibration distinguishes explicit cell from directional SIGN")
	if capture and kind=="stone" and rate==60: await _picture("hover_origin%d"%origin_index)
	var feet: Vector2=main.hero
	var sequence: int=main.work_sequence
	await driver.mouse_click_world(POINT)
	var active: Dictionary=main.active_work_intent.duplicate(true)
	var facing: Vector2=main.facing
	_check(main.tool_action_timer>0 and active.get("cell")==ORE_CELL and active.get("pointer_point") is Vector2 and main.work_sequence==sequence+1,"MouseLeft captures exactly one explicit-cell action")
	_check(NormalClock.capture_matches(main,NormalClock.expected(main,Intent.heading(facing))),"Real pointer capture follows independent directional normal mining contract")
	_check(resource.hp==3 and game.energy==100,"Click begins without premature effect/cost")
	await _motion(Grid.center(ORE_CELL+Vector2i.RIGHT))
	_check(main.active_work_intent==active and main.facing==facing and main.hero==feet,"Mid-action MouseMotion cannot retarget, turn or snap active gesture")
	await driver.advance(0.1)
	_check(resource.hp==3 and game.energy==100,"Windup has no effect")
	await driver.advance(0.13)
	_check(resource.hp==2 and game.energy==96 and main.pending_tool_action.is_empty(),"Explicit tile contact applies HP3-to2 and one cost4")
	_check(main.active_work_intent==active and main.hero==feet,"Contact preserves captured pointer identity and origin")
	await driver.advance(0.25)
	_check(resource.hp==2 and game.energy==96 and main.work_sequence==sequence+1 and main.tool_action_timer<=0,"Complete recovery cannot duplicate click effect/cost")
	observations.append({"case":case_name,"rate":rate,"initial_feet":_xy(feet),"selected_cell":_cell(active.get("cell",Vector2i(-1,-1))),"pointer":str(active.get("pointer_point")),"hp_after":resource.hp,"energy_after":game.energy,"sequence_delta":main.work_sequence-sequence})

func _refusal(variant: String) -> void:
	driver.dt=1.0/60.0;await _fixture("refusal_"+variant)
	var resource:=_ore();await driver.tap_key(KEY_4)
	var point: Vector2=Grid.center(ORE_CELL+Vector2i.RIGHT) if variant=="empty" else POINT
	if variant=="wall": main.world.obstacles.append(Rect2(795,674,40,2))
	await driver.mouse_click_world(point)
	var active: Dictionary=main.active_work_intent.duplicate(true)
	_check(main.tool_action_timer>0 and active.get("pointer_point") is Vector2,"Refused effect still starts the selected free gesture")
	if variant=="removed": game.removed[resource.id]=true
	elif variant=="moved": resource.tile_origin+=Vector2i.RIGHT;resource.pos=Grid.center(resource.tile_origin)
	await driver.advance(0.5)
	_check(resource.hp==3 and game.energy==100 and main.pending_tool_action.is_empty(),"Empty/walled/removed/moved selected tile cannot redirect to the neighbouring ore")
	observations.append({"case":case_name,"selected_cell":str(active.get("cell")),"hp_after":resource.hp,"energy_after":game.energy})

func _fallback(variant: String) -> void:
	driver.dt=1.0/60.0;await _fixture("fallback_"+variant)
	await driver.tap_key(KEY_4)
	var point: Vector2=Grid.center(Grid.cell_at(main.hero)) if variant=="self" else main.hero+Vector2(160,0)
	await driver.mouse_click_world(point)
	var active: Dictionary=main.active_work_intent.duplicate(true)
	_check(main.tool_action_timer>0 and not active.has("pointer_point") and active.get("cell")==Intent.preview(main.hero,main.facing).cell,"Self/far pointer falls back to current directional cell without pointer metadata")
	await driver.advance(0.5)
	_check(game.energy==100 and main.pending_tool_action.is_empty(),"Fallback in an explicitly empty arena has no effect/cost")
	observations.append({"case":case_name,"fallback_cell":str(active.get("cell")),"arena_empty":true})

func _soil(origin_index: int) -> void:
	driver.dt=1.0/60.0
	var feet: Vector2=FEET[origin_index]-Vector2(224,32)
	await _fixture("soil_origin%d"%origin_index,"farm",feet,LOOK[origin_index])
	var target:=Vector2i(18,20)
	var point:=Vector2(592.25,656.75)
	var untouched: Vector2i=Intent.preview(feet,LOOK[origin_index]).cell
	var seeds: int=game.count("seed")
	_check(target!=untouched and main.is_farm_cell(target),"Fractional soil calibration distinguishes clicked neighbour from SIGN")
	for slot: int in [0,1,2]:
		await driver.tap_key(KEY_1+slot);await _motion(point)
		_check(main.farm_target_cell()==target,"Hoe/seed/watering hover uses exact soil cell")
		if capture and origin_index==0 and slot==0: await _picture("soil_hover")
		await driver.mouse_click_world(point)
		_check(main.active_work_intent.get("cell")==target and main.active_work_intent.has("pointer_point"),"Soil action captures clicked cell and pointer")
		await driver.advance(0.45)
		var status: Dictionary=game.plot_status(target)
		_check(status.tilled and (slot<1 or status.planted) and (slot<2 or status.watered),"Real transaction changes the clicked plot in hoe/seed/water order")
		_check(game.energy==100-3*(slot+1) and game.count("seed")==seeds-(0 if slot==0 else 1),"Soil input pays once and planting consumes exactly one seed")
		_check(not game.plot_status(untouched).tilled and main.hero==feet,"Directional fallback neighbour stays untouched; no actor snap")
	observations.append({"case":case_name,"feet":_xy(feet),"clicked_cell":_cell(target),"untouched_SIGN_cell":_cell(untouched),"energy_after":game.energy,"seed_delta":game.count("seed")-seeds})

func _raw_touch(index: int, point: Vector2, pressed: bool) -> void:
	var event:=InputEventScreenTouch.new();event.index=index;event.position=point;event.pressed=pressed
	Input.parse_input_event(event);Input.flush_buffered_events();events+=1

func _emulated_mouse(point: Vector2, pressed: bool) -> void:
	var motion:=InputEventMouseMotion.new();motion.device=InputEvent.DEVICE_ID_EMULATION;motion.position=point;motion.global_position=point
	Input.parse_input_event(motion)
	var event:=InputEventMouseButton.new();event.device=InputEvent.DEVICE_ID_EMULATION;event.position=point;event.global_position=point
	event.button_index=MOUSE_BUTTON_LEFT;event.pressed=pressed;event.button_mask=MOUSE_BUTTON_MASK_LEFT if pressed else 0
	Input.parse_input_event(event);Input.flush_buffered_events();events+=2

func _touch_and_gui() -> void:
	driver.dt=1.0/60.0;await _fixture("native_world_touch")
	var resource:=_ore();await driver.tap_key(KEY_4)
	_check(main.touch_controls.enabled(),"Touch adapter is enabled by isolated preferences")
	var screen: Vector2=driver.world_to_screen(POINT)
	_check(not main.touch_controls.captures_screen_position(screen),"Native world tap is outside virtual controls")
	var sequence: int=main.work_sequence
	_raw_touch(41,screen,true);await driver.settle(2)
	_check(main.work_sequence==sequence+1 and main.active_work_intent.get("cell")==ORE_CELL and main.active_work_intent.has("pointer_point"),"Native ScreenTouch alone starts one explicit-cell world action")
	_raw_touch(41,screen,false);await driver.advance(0.5)
	_check(resource.hp==2 and game.energy==96,"Native world tap has one real transaction")
	_emulated_mouse(screen,true);_emulated_mouse(screen,false);await driver.settle(2)
	_check(_pointer_is(POINT),"Late world-touch emulated motion/buttons preserve the original world pointer")
	_check(main.work_sequence==sequence+1 and main.tool_action_timer<=0,"Corresponding emulated mouse arriving AFTER recovery cannot begin a second gesture")
	await driver.advance(0.1)
	_check(resource.hp==2 and game.energy==96 and main.pending_tool_action.is_empty(),"Late touch emulation has no residual second effect")
	var facing: Vector2=main.facing
	var button: Button=main.ui.tools_row.get_child(0)
	var gui: Vector2=button.get_global_rect().get_center()
	_raw_touch(42,gui,true);_raw_touch(42,gui,false);await driver.settle(2)
	_emulated_mouse(gui,true);_emulated_mouse(gui,false);await driver.settle(2)
	_check(main.tool==0 and main.work_sequence==sequence+1 and main.tool_action_timer<=0 and main.facing==facing,"Native toolbar GUI selects hoe without world use/reaim")
	observations.append({"case":case_name,"automatic_emulation_disabled_in_harness":not Input.emulate_mouse_from_touch,"native_sequence_delta":main.work_sequence-sequence,"hp_after":resource.hp,"energy_after":game.energy})
	await _fixture("virtual_use_button")
	await driver.tap_key(KEY_4);await _motion(POINT)
	sequence=main.work_sequence
	var use_point: Vector2=main.touch_controls.get_global_transform_with_canvas()*main.touch_controls.control_rect("use_tool").get_center()
	_raw_touch(43,use_point,true);await driver.settle(2)
	_check(main.work_sequence==sequence+1 and not main.active_work_intent.has("pointer_point"),"Virtual Usar button uses directional fallback, not the previous world pointer")
	_raw_touch(43,use_point,false);await driver.advance(0.5)
	_emulated_mouse(use_point,true);_emulated_mouse(use_point,false);await driver.settle(2)
	_check(_pointer_clear() and not main.work_intent("pickaxe").has("pointer_point"),"Late virtual-button emulated motion/buttons cannot rearm world pointer aim")
	_check(main.work_sequence==sequence+1 and main.tool_action_timer<=0 and game.energy==100,"Virtual button emulation cannot reaim/reuse in the empty arena")
	await _fixture("non_work_touch_domains")
	await _motion(POINT)
	for slot: int in [4,5,6]:
		await driver.tap_key(KEY_1+slot)
		sequence=main.work_sequence
		screen=driver.world_to_screen(POINT)
		_raw_touch(50+slot,screen,true);_raw_touch(50+slot,screen,false);await driver.settle(2)
		_check(main.work_sequence==sequence and main.tool_action_timer<=0 and main.attack_timer<=0 and main.net_timer<=0 and main.fishing==null,"World tile tap does not replace sword/fishing/net input domains")
		if slot==5:
			var rod: Dictionary=main.work_intent("rod")
			_check(not rod.has("pointer_point") and rod.get("heading")==Intent.heading(main.facing),"Fishing work snapshot never inherits a tile pointer or its facing")

func _movement_and_clear() -> void:
	driver.dt=1.0/60.0;await _fixture("movement_clears_pointer")
	await driver.tap_key(KEY_4);await _motion(POINT)
	_check(_pointer_is(POINT),"Arm explicit hover before keyboard movement")
	driver.press_key(KEY_D);driver.step();driver.release_all()
	_check(_pointer_clear() and not main.work_intent("pickaxe").has("pointer_point"),"Keyboard movement clears pointer aim before subsequent work")
	await _motion(POINT)
	var stick: Vector2=main.touch_controls.get_global_transform_with_canvas()*(main.touch_controls.control_rect("joystick").get_center()+Vector2(0,-45))
	_raw_touch(44,stick,true);driver.step();_raw_touch(44,stick,false)
	_check(_pointer_clear() and not main.work_intent("pickaxe").has("pointer_point"),"Touch joystick movement clears pointer aim too")
	await _motion(POINT);main.release_gameplay_inputs()
	_check(_pointer_clear(),"Gameplay input release explicitly clears transient pointer")

func _transitions() -> void:
	driver.dt=1.0/60.0;await _fixture("transient_pointer_cleanup")
	await driver.tap_key(KEY_4);await _motion(POINT);await driver.tap_key(KEY_ESCAPE)
	_check(main.ui.modal and _pointer_clear(),"Opening pause clears transient pointer aim")
	await driver.tap_key(KEY_ESCAPE);await _motion(POINT);await driver.tap_key(KEY_I)
	_check(main.ui.modal and _pointer_clear(),"Opening inventory clears transient pointer aim")
	await driver.tap_key(KEY_I);await _motion(POINT)
	main.set_region("farm",Vector2(800,700),false)
	_check(_pointer_clear() and not main.work_intent("pickaxe").has("pointer_point"),"Region transition clears pointer instead of carrying coordinates across maps")
	await _motion(Vector2(816,688));await driver.tap_key(KEY_ESCAPE)
	_check(main.ui.modal,"Open real pause before returning to title")
	_check(await driver.activate_button("Menu principal"),"Return through pause Menu principal, including the real isolated save")
	_check(not main.started and _pointer_clear() and game.has_save(),"Successful save/title transition clears pointer state")
	var packed: Dictionary=game.pack()
	_check(not packed.has("pointer_work_point") and not packed.has("pointer_point"),"Transient pointer is not written into save state")

func _picture(label: String) -> void:
	# tap_key/motion only settle engine frames while Main processing is disabled.
	# Refresh the real HUD with zero elapsed time before freezing the still.
	# Button highlight has only private/style state; don't mirror its colours.
	main._process(0.0)
	main.queue_redraw();main.world.queue_redraw();await driver.settle(3);await RenderingServer.frame_post_draw
	_check(DisplayServer.window_is_focused(),"Hover still retains renderer focus")
	DirAccess.make_dir_recursive_absolute(output_root+"/stills")
	var path:=output_root+"/stills/"+label+".png"
	_check(root.get_texture().get_image().save_png(path)==OK,"Save real hover indicator still")
	captures.append(path)
