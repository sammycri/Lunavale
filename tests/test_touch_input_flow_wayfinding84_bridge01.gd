extends SceneTree
## Input integration with explicit fixtures, not a native-device/visual review.
## Automatic mouse emulation is disabled ONLY in this harness; we inject the
## corresponding DEVICE_ID_EMULATION stream explicitly to test its ordering.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const TOUCH_ACTIONS: Array[String]=["move_left","move_right","move_up","move_down","run","use_tool","dash","interact","pause","inventory","journal"]
const NetFixture = preload("res://tests/net_opening_regression_wayfinding_fixture01.gd")
var net_fixture := NetFixture.new()
var main: Node
var game: Node
var driver: RefCounted
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var touches: Dictionary={}
var events:=0
var directory:=""
var case_name:="startup"
var probe_clicks:=0
var saved_emulation:=false
var source_before: Dictionary={}
var input_trace: Array[Dictionary]=[]
var tracing:=false

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok:
		var text:=case_name+": "+message
		failures.append(text)
		push_error(text)

func _run() -> void:
	tracing=OS.get_cmdline_user_args().has("--trace-input")
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://touch_flow_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	var preferences:=ConfigFile.new()
	preferences.set_value("preferences","touch_controls","on")
	preferences.set_value("preferences","music",0.0)
	preferences.set_value("preferences","sfx",0.0)
	preferences.save(directory+"/preferences.cfg")
	saved_emulation=Input.emulate_mouse_from_touch
	Input.emulate_mouse_from_touch=false
	source_before=_hashes()
	main=load("res://scenes/main.tscn").instantiate()
	if tracing:
		main.set_script(load("res://tests/touch_input_observer.gd"))
		main.trace_sink=_trace_input
	root.add_child(main)
	if tracing:
		main.touch_controls.action_emitted.connect(func(action: String, pressed: bool, strength: float):
			var event:=InputEventAction.new()
			event.action=action
			event.pressed=pressed
			event.strength=strength
			_trace_input("touch_emit_before_parse",event))
	main.set_process(false)
	driver=Driver.new(main)
	_check(await _gui_button("Nova história"),"Title starts through touch plus explicit emulated GUI mouse")
	_check(await _gui_button("Abrir a porta"),"Prologue closes through touch GUI input")
	_check(main.started and not main.ui.modal and main.touch_controls.enabled(),"Saved preview preference enables touch in gameplay only")
	_check_modal_ownership()
	await _native_gui_toolbar()
	await _movement()
	await _farm_contact()
	var normal_active := net_fixture.ready(main)
	_check(normal_active,"Pinned normal net and rod are both active")
	if normal_active:
		await _net()
		await _net_old_cone_miss()
	await _fishing()
	await _menus()
	await _hidden_touch_recovery()
	for failure: String in driver.failures: _check(false,"Driver: "+failure)
	_release_all()
	_check(_all_released(),"No action remains pressed at the end of the gameplay cases")
	var keyboard_events: int=driver.event_count
	driver.main=null
	driver.tree=null
	driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	_check(teardown.released,"Scene and audio release without retained resources")
	Input.emulate_mouse_from_touch=saved_emulation
	var report: Dictionary={"checks":checks,"failures":failures,"touch_mouse_events":events,"keyboard_fixture_cleanup_events":keyboard_events,"observations":observations,"source_before":source_before,"source_after":_hashes(),"teardown":teardown,"personal_save_accessed":false,"display_server":DisplayServer.get_name(),"renderer":RenderingServer.get_current_rendering_method(),"trace_observer":tracing,"scope":"Godot real InputEvent pipeline; fixed60Hz clock; declared local state fixtures. Mouse emulation disabled in harness and injected explicitly after each touch. Optional test observer delegates production callbacks once without handling input. No physical Android/iOS/browser or visual approval."}
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var output:=FileAccess.open("res://test-results/touch_input_flow_net01.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	if tracing:
		var trace_output:=FileAccess.open("res://test-results/touch_input_trace_net01_"+DisplayServer.get_name()+".json",FileAccess.WRITE)
		trace_output.store_string(JSON.stringify({"source_before":source_before,"source_after":_hashes(),"failures":failures,"entries":input_trace,"display_server":DisplayServer.get_name()},"\t"))
		trace_output.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d integrated touch checks; %d touch/mouse events; %d failures."%[checks,events,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/interface.gd","res://scripts/touch_controls.gd","res://scripts/game_state.gd","res://scripts/player_preferences.gd","res://tests/test_touch_input_flow_wayfinding84_bridge01.gd","res://tests/net_opening_regression_wayfinding_fixture01.gd",NetFixture.PROFILE,"res://project.godot"]: result[path]=FileAccess.get_sha256(path)
	if tracing: result["res://tests/touch_input_observer.gd"]=FileAccess.get_sha256("res://tests/touch_input_observer.gd")
	return result

func _trace_input(stage: String, event: InputEvent) -> void:
	if not is_instance_valid(main) or not is_instance_valid(main.ui): return
	var entry: Dictionary={"case":case_name,"stage":stage,"event":event.get_class(),"pressed":event.is_pressed(),"handled":root.is_input_handled(),"started":main.started,"modal":main.ui.modal,"screen":main.ui.screen_id,"app_interrupted":main._app_interrupted,"window_focus":root.has_focus(),"window_size":str(root.size),"viewport_transform":str(root.get_final_transform()),"touch":main.touch_controls.snapshot(),"tool":main.tool,"dash_timer":main.dash_timer,"tool_timer":main.tool_action_timer,"net_pending":main.net_pending}
	if event is InputEventAction:
		entry.action=str(event.action)
		entry.strength=event.strength
	elif event is InputEventScreenTouch:
		entry.index=event.index
		entry.position=str(event.position)
	elif event is InputEventMouseButton:
		entry.device=event.device
		entry.position=str(event.position)
	input_trace.append(entry)

func _raw_touch(index: int, position: Vector2, pressed: bool) -> void:
	var event:=InputEventScreenTouch.new()
	event.index=index
	event.position=position
	event.pressed=pressed
	if tracing: _trace_input("harness_touch_before",event)
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	if tracing: _trace_input("harness_touch_after",event)
	events+=1

func _emulated_mouse(position: Vector2, pressed: bool) -> void:
	var motion:=InputEventMouseMotion.new()
	motion.position=position
	motion.global_position=position
	motion.device=InputEvent.DEVICE_ID_EMULATION
	Input.parse_input_event(motion)
	var event:=InputEventMouseButton.new()
	event.position=position
	event.global_position=position
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=pressed
	event.device=InputEvent.DEVICE_ID_EMULATION
	event.button_mask=MOUSE_BUTTON_MASK_LEFT if pressed else 0
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	events+=2

func _center(id: String) -> Vector2:
	return main.touch_controls.get_global_transform_with_canvas()*main.touch_controls.control_rect(id).get_center()

func _press(index: int, id: String, emulation: bool=true) -> Vector2:
	var position:=_center(id)
	touches[index]=position
	_raw_touch(index,position,true)
	if emulation: _emulated_mouse(position,true)
	return position

func _release(index: int) -> void:
	if not touches.has(index): return
	var position: Vector2=touches[index]
	touches.erase(index)
	_raw_touch(index,position,false)
	_emulated_mouse(position,false)

func _drag(index: int, position: Vector2) -> void:
	var event:=InputEventScreenDrag.new()
	event.index=index
	event.position=position
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	events+=1

func _tap(id: String, index: int=1) -> void:
	_press(index,id)
	_release(index)
	await driver.settle(2)

func _release_all() -> void:
	for index: int in touches.keys(): _release(index)
	if driver!=null: driver.release_all()

func _all_released() -> bool:
	for action: String in TOUCH_ACTIONS:
		if Input.is_action_pressed(action): return false
	return true

func _gui_at(position: Vector2, index: int=90) -> void:
	_raw_touch(index,position,true)
	_emulated_mouse(position,true)
	_raw_touch(index,position,false)
	_emulated_mouse(position,false)
	await driver.settle(3)

func _gui_button(prefix: String) -> bool:
	await driver.settle(4)
	if not is_instance_valid(main.ui.panel): return false
	for candidate: Node in main.ui.panel.find_children("*","Button",true,false):
		if candidate.text.begins_with(prefix) and candidate.is_visible_in_tree() and not candidate.disabled:
			await _gui_at(candidate.get_global_rect().get_center())
			return true
	return false

func _close_modal() -> void:
	await driver.settle(3)
	if not main.ui.modal: return
	var close: Button=main.ui.panel.find_child("CloseScreen",true,false)
	if close!=null: await _gui_at(close.get_global_rect().get_center())
	else: _check(await _gui_button("Voltar"),"Modal has a touch-operable return")
	await driver.settle(2)
	_check_modal_ownership()

func _check_modal_ownership() -> void:
	var orphaned: Array[String]=[]
	for child: Node in main.ui.root.get_children():
		if child is PanelContainer and child.is_visible_in_tree() and child!=main.ui.panel: orphaned.append(str(child.get_path()))
	_check(orphaned.is_empty(),"No visible orphan modal may intercept gameplay GUI: "+str(orphaned))

func _toolbar(slot: int) -> void:
	await driver.settle(2)
	var button: Button=main.ui.tools_row.get_child(slot)
	var old_facing: Vector2=main.facing
	var old_energy: float=game.energy
	var point: Vector2=button.get_global_rect().get_center()
	await _gui_at(point)
	if main.tool!=slot:
		var hover: Control=root.gui_get_hovered_control()
		print("TOOLBAR DIAGNOSTIC ",{"wanted":slot,"actual":main.tool,"point":point,"modal":main.ui.modal,"screen":main.ui.screen_id,"captured":main.touch_controls.captures_screen_position(point),"guards":main.touch_controls.snapshot().emulation_guards,"button_visible":button.is_visible_in_tree(),"button_disabled":button.disabled,"shade_visible":main.ui.shade.visible,"hover":str(hover.get_path()) if hover!=null else "none"})
	_check(main.tool==slot,"Toolbar touch chooses slot%d"%slot)
	_check(main.facing.is_equal_approx(old_facing) and is_equal_approx(game.energy,old_energy),"Toolbar GUI touch neither aims nor executes a world tool")

func _native_gui_toolbar() -> void:
	case_name="native_gui_touch_only"
	await driver.settle(3)
	var before: float=game.energy
	var facing: Vector2=main.facing
	var seed_button: Button=main.ui.tools_row.get_child(1)
	var point: Vector2=seed_button.get_global_rect().get_center()
	_raw_touch(95,point,true)
	_raw_touch(95,point,false)
	await driver.settle(2)
	if main.tool!=1 or main.ui.modal: print("NATIVE DIAGNOSTIC ",{"tool":main.tool,"modal":main.ui.modal,"screen":main.ui.screen_id,"point":point,"captured":main.touch_controls.captures_screen_position(point)})
	_check(main.tool==1 and not main.ui.modal,"Native GUI touch alone selects seeds exactly once, without opening the repeated-selection menu")
	_check(main.facing==facing and is_equal_approx(game.energy,before),"Native GUI touch does not change world aim or spend energy")
	var hoe_button: Button=main.ui.tools_row.get_child(0)
	point=hoe_button.get_global_rect().get_center()
	_raw_touch(96,point,true)
	_raw_touch(96,point,false)
	await driver.settle(2)
	_check(main.tool==0 and not main.ui.modal,"A second native GUI touch selects another toolbar item normally")
	observations.append({"case":case_name,"fixture":"Toolbar only: raw ScreenTouchDown/Up; no emulated mouse injected. No Game state changes."})

func _fixture(label: String, region: String="forest", feet: Vector2=Vector2(800,544), look: Vector2=Vector2.RIGHT) -> void:
	case_name=label
	_release_all()
	for attempt: int in range(5):
		if not main.ui.modal: break
		await driver.tap_key(KEY_ESCAPE)
	game.new_game()
	main.set_region(region,feet,false)
	main.facing=look
	main.elapsed=0
	main.autosave=0
	main.world.resources.clear()
	main.world.bugs.clear()
	main.enemies.clear()
	if region=="forest": main.world.obstacles.clear()
	main.camera.position_smoothing_enabled=false
	main.camera.force_update_scroll()
	game.action_rest=20.0
	await driver.advance(0)
	_check(main.started and not main.ui.modal and main.touch_controls.enabled(),"Fixture remains in touch-enabled gameplay")
	observations.append({"case":label,"fixture":"Fresh in-memory Game, named region/spawn/aim; ambient targets removed; forest obstacles cleared only for deterministic movement; action_rest20 blocks regeneration masking costs. Preference on was loaded from isolated settings.","region":region,"feet":[feet.x,feet.y],"facing":[look.x,look.y]})

func _movement() -> void:
	await _fixture("move_run_dash")
	for amount: float in [0.35,0.40]:
		var partial_start: Vector2=main.hero
		var center:=_press(9,"joystick")
		_drag(9,center+Vector2(74.0*amount,0))
		var strength:=Input.get_action_strength("move_right")
		var input_vector:=Input.get_vector("move_left","move_right","move_up","move_down")
		await driver.advance(0.25)
		var moved: float=main.hero.distance_to(partial_start)
		_check(moved>0.5 and moved<27.0,"Partial joystick %d%% must move slower than full walking instead of stopping"%roundi(amount*100))
		_check(absf(moved-28.0*(amount-0.18)/0.82)<0.05 and absf(strength-amount)<0.00001,"Raw touch strength is remapped exactly once by the shared0.18 deadzone")
		_check(main.walking and main.facing==Vector2.RIGHT and main.motion_snapshot().vector==Vector2.RIGHT,"Partial movement and body direction agree")
		observations.append({"case":"partial_stick","radius_ratio":amount,"action_deadzone":InputMap.action_get_deadzone("move_right"),"emitted_strength":strength,"vector_length":input_vector.length(),"distance_in_quarter_second":moved,"expected":"positive movement below full walking speed; one radial deadzone"})
		_release(9)
	var start: Vector2=main.hero
	var stick:=_press(10,"joystick")
	_drag(10,stick+Vector2(74,0))
	await driver.advance(0.25)
	_check(absf(main.hero.distance_to(start)-28.0)<0.2 and main.walking and not main.running,"Stick moves at the walking speed")
	_press(11,"run")
	start=main.hero
	await driver.advance(0.25)
	_check(absf(main.hero.distance_to(start)-44.5)<0.2 and main.running,"Second finger holds run at178px/s")
	_release(11)
	_release(10)
	_check(_all_released(),"Releasing stick/run clears movement actions")
	var energy: float=game.energy
	start=main.hero
	await _tap("dash",12)
	_check(main.dash_timer>0 and main.dash_direction==Vector2.RIGHT,"Dash input preserves current world direction despite emulated screen mouse")
	await driver.advance(0.3)
	_check(absf(main.hero.distance_to(start)-100.8)<0.2 and is_equal_approx(game.energy,energy-9),"Dash performs one movement and one charge")
	_check(_all_released(),"Dash release leaves no commands held")

func _farm_contact() -> void:
	await _fixture("toolbar_farm_tier","farm",Vector2(592,631),Vector2.DOWN)
	await _toolbar(0)
	var energy: float=game.energy
	_press(20,"use_tool")
	_check(main.tool_action_timer>0 and not game.plot_status(Vector2i(18,20)).tilled,"Touch begins hoe windup without premature soil mutation")
	_check(main.tool_action_facing==Vector2.DOWN,"Emulated control mouse does not redirect the hoe")
	await driver.advance(0.1)
	_check(not game.plot_status(Vector2i(18,20)).tilled and is_equal_approx(game.energy,energy),"Soil and energy remain unchanged before contact")
	game.equipment=3
	observations.back().extra_fixture="Equipment tier changed0→3 after windup to stress immutable action metadata; no earned upgrade claimed."
	await _toolbar(3)
	_check(main.motion_snapshot().equipment_tier==0 and main.tool_action=="hero_hoe","Toolbar/tier changes do not replace the active hoe")
	await driver.advance(0.15)
	_check(game.plot_status(Vector2i(18,20)).tilled and is_equal_approx(game.energy,energy-3),"Touch hoe commits exactly at its one contact")
	_release(20)
	await driver.advance(0.3)
	_check(is_equal_approx(game.energy,energy-3) and _all_released(),"Recovery/release does not duplicate the transaction")

func _net() -> void:
	await _fixture("touch_net","forest",Vector2(800,544),Vector2.DOWN)
	var bug := net_fixture.aimed(main, "touch_insect", "down", NetFixture.contact_step(driver.dt))
	main.world.bugs.append(bug)
	await _toolbar(6)
	var before: int=game.count("butterfly")
	var energy: float=game.energy
	await _tap("use_tool",30)
	_check(main.net_pending and not game.removed.has(bug.id),"Touch net does not capture at button-down")
	await driver.advance(0.1)
	_check(not game.removed.has(bug.id) and is_equal_approx(game.energy,energy),"Touch net remains inert before contact")
	var contact_point := NetFixture.future(main, bug, NetFixture.contact_step(driver.dt) - 6.0 * driver.dt)
	_check(net_fixture.intersects("down", main.hero, contact_point),"Native orbit places the insect in the signed aperture at contact")
	await driver.advance(0.1)
	_check(game.removed.has(bug.id) and game.count("butterfly")==before+1 and is_equal_approx(game.energy,energy-3),"Touch net captures and charges once at contact")
	await driver.advance(0.3)
	_check(_all_released(),"Net leaves no held command")

func _net_old_cone_miss() -> void:
	await _fixture("touch_net_old_cone_miss","forest",Vector2(800,544),Vector2.DOWN)
	var bug := {"id":"touch_insect_old_cone","kind":"butterfly","pos":main.hero+Vector2(0,34),"phase":0.0}
	main.world.bugs.append(bug)
	await _toolbar(6)
	var before: int = game.count("butterfly")
	var energy: float = game.energy
	var contact_point := NetFixture.future(main, bug, NetFixture.contact_step(driver.dt))
	_check(NetFixture.in_legacy_cone(main.hero, Vector2.DOWN, contact_point) and main.world.has_line_of_sight(main.hero, contact_point),"Former touch target remains in the old cone with clear line of sight")
	_check(not net_fixture.intersects("down", main.hero, contact_point),"Former touch target is outside the visible aperture")
	await _tap("use_tool",31)
	_check(main.net_pending,"Touch still starts a swing outside the aperture")
	await driver.advance(0.2)
	_check(not main.net_pending and not game.removed.has(bug.id) and game.count("butterfly")==before and is_equal_approx(game.energy,energy),"Touch swing misses cleanly without cost or reward")
	await driver.advance(0.3)
	_check(_all_released(),"Touch miss releases all held commands")

func _fishing() -> void:
	await _fixture("touch_fishing_fresh_press","lake",Vector2(1120,620),Vector2.RIGHT)
	await _toolbar(5)
	var before: int=game.count("fish")
	_press(40,"use_tool")
	_check(main.fishing!=null and not main.ui.modal,"Touch casts in the world")
	if main.fishing!=null:
		for attempt: int in range(240):
			if main.fishing==null or main.fishing.state=="bite": break
			await driver.advance(0.05)
		_check(main.fishing!=null and main.fishing.state=="bite" and game.count("fish")==before,"Holding the cast touch through bite never catches automatically")
		if main.fishing!=null:
			_release(40)
			_check(main.fishing!=null,"Releasing a held cast does not reel")
			await _tap("use_tool",41)
			await driver.advance(0.1)
			_check(main.fishing==null and game.count("fish")==before+2,"Fresh touch after release catches once when the bobber is submerged")
	_release_all()
	await driver.advance(0.4)
	_check(_all_released(),"Fishing ends with no held tool/mouse-derived action")

func _menus() -> void:
	for menu: String in ["pause","inventory","journal"]:
		await _fixture("menu_residual_"+menu)
		var stick:=_press(50,"joystick")
		_drag(50,stick+Vector2(74,0))
		_press(51,"run")
		var start: Vector2=main.hero
		var minutes: float=game.minutes
		var point:=_press(52,menu,false)
		_check(main.ui.modal and not main.touch_controls.enabled(),"Touch menu opens and disables gameplay controls synchronously")
		_check(_all_released() and main.touch_controls.snapshot().owners.is_empty(),"Opening menu releases every captured finger/action")
		await driver.advance(0.2)
		_check(main.hero==start and game.minutes==minutes,"Modal freezes movement and world clock")
		# Explicit GUI probe at the previous control coordinate. This represents
		# a menu button appearing under the same finger, and records an observable
		# click-through rather than assuming current menu text happens to be there.
		var probe:=Button.new()
		probe.text="Residual input probe"
		probe.position=point-Vector2(48,20)
		probe.size=Vector2(96,40)
		probe.z_index=100
		probe.pressed.connect(func(): probe_clicks+=1)
		main.ui.root.add_child(probe)
		await driver.settle(2)
		var before:=probe_clicks
		_emulated_mouse(point,true)
		_release(52)
		await driver.settle(2)
		_check(probe_clicks==before,"Emulated mouse from the menu-opening touch must not click the newly opened GUI")
		observations.back().residual_probe={"position":[point.x,point.y],"clicks":probe_clicks-before,"fixture":"Temporary GUI Button at the old touch-menu coordinate, added after the menu opened; callback only counts input, never mutates Game."}
		probe.queue_free()
		await driver.settle(2)
		_release(50)
		_release(51)
		await _close_modal()
		_check(not main.ui.modal and main.touch_controls.enabled(),"Fresh GUI close touch returns to playable controls")
		await driver.advance(0.1)
		_check(main.hero==start and _all_released(),"Closing modal does not resurrect fingers released during pause")

func _native_button(prefix: String) -> bool:
	await driver.settle(3)
	if is_instance_valid(main.ui.panel):
		for candidate: Node in main.ui.panel.find_children("*","Button",true,false):
			if candidate.text.begins_with(prefix) and candidate.is_visible_in_tree() and not candidate.disabled:
				var point: Vector2=candidate.get_global_rect().get_center()
				_raw_touch(97,point,true)
				_raw_touch(97,point,false)
				await driver.settle(3)
				return true
	return false

func _hidden_touch_recovery() -> void:
	await _fixture("hidden_touch_recovery")
	observations.back().preference_fixture="Both off and on are applied through main.change_preference in the isolated preference file; this case validates the recovery path with native ScreenTouch only, not OptionButton selection. No keyboard or emulated mouse is injected in this case."
	main.change_preference("touch_controls","off")
	await driver.settle(3)
	var before: Vector2=main.hero
	var energy: float=game.energy
	var facing: Vector2=main.facing
	_check(not main.touch_controls.enabled() and main.ui.pause_button.is_visible_in_tree(),"Hidden overlay retains a visible touch-operable Pausa button")
	var point: Vector2=main.ui.pause_button.get_global_rect().get_center()
	_raw_touch(97,point,true)
	_raw_touch(97,point,false)
	await driver.settle(3)
	_check(main.ui.modal and main.ui.screen_id=="pause","Native touch on fallback Pausa opens the real pause screen")
	_check(await _native_button("Opções"),"Options remain reachable from fallback pause without a keyboard")
	_check(main.ui.screen_id=="settings", "Fallback recovery reaches the real settings screen")
	if main.ui.screen_id=="settings":
		var selector: OptionButton=main.ui.panel.find_child("TouchControlsMode",true,false)
		_check(selector!=null and selector.selected==2,"Settings display the actual hidden preference")
	# Explicit preference fixture: the selector callback is covered separately
	# by the UI contract; this tests that closing its menus restores controls.
	main.change_preference("touch_controls","on")
	_check(await _native_button("×"),"Native close returns from settings to pause")
	_check(await _native_button("Continuar"),"Native Continuar returns from pause to gameplay")
	_check(not main.ui.modal and main.touch_controls.enabled() and not main.ui.pause_button.visible,"Re-enabled touch controls return without a duplicate fallback button")
	_check(main.hero==before and main.facing==facing and is_equal_approx(game.energy,energy) and _all_released(),"Recovery touches neither move/aim/use a tool nor leave a held command")
	_check_modal_ownership()
