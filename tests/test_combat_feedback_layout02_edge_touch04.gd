extends "res://tests/test_combat_feedback_layout02_pair06.gd"
## Native safe-edge and two-finger touch coverage for the reviewed private layout.
const INSETS := Vector4(42,28,36,24)

class TouchReadback extends Node:
	var events: Array[Dictionary] = []

	func _input(event: InputEvent) -> void:
		record("input",event)

	func _unhandled_input(event: InputEvent) -> void:
		record("unhandled_input",event)

	func record(phase: String, event: InputEvent) -> void:
		if event is InputEventMouseButton:
			events.append({"phase": phase, "kind": "mouse", "device": event.device, "button": event.button_index,
				"pressed": event.pressed, "position": event.position})
		elif event is InputEventScreenTouch:
			events.append({"phase": phase, "kind": "touch", "device": event.device, "index": event.index,
				"pressed": event.pressed, "position": event.position})
		elif event is InputEventAction and event.action in [&"move_down",&"use_tool",&"pause"]:
			events.append({"phase":phase,"action":str(event.action),"pressed":event.pressed,"strength":event.strength})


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
	if capture and DisplayServer.get_name()=="headless":
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:
		quit(2)
		return
	only60=true
	if not await setup() or not check_release_selection("startup"):
		await finish("setup_failed")
		return
	var declared: Dictionary = read(ROUTES)
	var fixture: Dictionary = {}
	for route: Dictionary in declared.get("cases",[]):
		if route.view=="down" and route.tier==0 and route.expects_hit and route.species=="slime":
			fixture=route
			break
	if not check(not fixture.is_empty(),"Historical independent south/slime route exists"):
		await finish("fixture_failed")
		return
	for exposure: String in ["edge","touch"]:
		var state: Dictionary = await approach(declared.frozen_start,fixture,60)
		if not state.is_empty():
			await run_exposure(state,exposure)
			reports.append(state)
	check(reports.size()==2,"Both exposure routes produced records")
	await finish("completed" if failures.is_empty() else "case_failed")

func run_exposure(state: Dictionary, exposure: String) -> void:
	state.case = "south_pair_"+exposure+"_60"
	state["exposure"] = exposure
	state["schema"] = "lv_combat_feedback_layout02_edge_touch03"
	state["normal_base"] = release_receipt()
	var touch: Control = main.touch_controls
	touch.configure({"mode":"on" if exposure=="touch" else "off","safe_insets":INSETS})
	main._sync_safe_ui()
	main.update_camera(0.0,true)
	var viewport_safe: Rect2 = main.ui.safe_ui_rect()
	var expected_safe := Rect2(Vector2(INSETS.x,INSETS.y),Vector2(960.0-INSETS.x-INSETS.z,540.0-INSETS.y-INSETS.w))
	check(viewport_safe==expected_safe,"Actual viewport receives the asymmetric safe insets")
	var touch_state: Dictionary = touch.snapshot()
	check(touch_state.enabled==(exposure=="touch"),"Only the touch route has visible virtual controls")
	state["configured_controls"] = touch_state.duplicate(true)
	var touch_transform: Transform2D = touch.get_global_transform_with_canvas()
	var requested := Vector2(630.0,viewport_safe.position.y+12.0)
	if exposure=="touch":
		var use_control: Rect2 = touch_state.controls.get("use_tool",Rect2())
		if not check(use_control.has_area(),"Native Usar button has a live control rectangle"):
			return
		requested=touch_transform*(use_control.get_center()+Vector2(0,30))
	var canvas: Transform2D = root.get_canvas_transform()
	var central: Dictionary = main.enemies[0]
	var companion: Dictionary = central.duplicate(true)
	companion.id = "exposure:"+exposure
	companion.kind = "bat"
	companion.pos = canvas.affine_inverse()*requested
	var origin: Vector2 = state.origin
	if not check(main.world.walkable(companion.pos) and main.world.has_line_of_sight(origin,companion.pos)
		and driver.world_to_screen(companion.pos).is_equal_approx(requested),"Remote foe uses real camera projection and open terrain"):
		return
	main.enemies.append(companion)
	var profile: Dictionary = Own.capture("down",0)
	var shape: Dictionary = Own.local_shape(profile)
	var gap: float = Vector2(companion.pos).x-origin.x+BODY.bat.position.x-maxf(shape.a.x,shape.b.x)
	if not check(gap>float(shape.radius)+40.0,"Remote enemy is independently outside the authored capsule"):
		return
	state["outside_horizontal_gap"] = gap
	state["remote_id"] = companion.id
	state["original_remote_world"] = companion.pos
	active_fixtures = {
		central.id:{"feet":Vector2(central.pos),"kind":"slime","hit":true},
		companion.id:{"feet":Vector2(companion.pos),"kind":"bat","hit":false},
	}
	overlay_observations = {}
	state["overlay_observations"] = overlay_observations
	if exposure=="touch":
		await start_with_touch(state,touch)
	else:
		await driver.tap_key(KEY_SPACE)
	if not check(main.sword_active and main.sword_pending and main._s_action.profile==profile and game.energy==95.0,
		"Real input commits one south gesture and one energy fee"):
		return
	var shown: Dictionary = sample_pose(state)
	if capture:
		await save_frame(state,exposure+"_start",shown)
	for tick: int in range(ceili(Timeline.duration("sword")/driver.dt)+2):
		var pending: bool = main.sword_pending
		var due: bool = pending and maxf(0,main.attack_timer-driver.dt)<=Timeline.duration("sword")-Timeline.contact_time("sword")
		if capture and due:
			await save_frame(state,exposure+"_before_contact",main.family_snapshot())
		driver.step()
		var resolved: bool = pending and not main.sword_pending
		check(resolved==due,"Single expected native contact crossing")
		if resolved:
			state.contact={"resolved":true}
			if not verify_pair_contact(state,profile,shape,central):
				return
		if not main.sword_active:
			break
		shown=sample_pose(state)
		if capture and resolved:
			await save_frame(state,exposure+"_after_contact",shown)
	check(not state.contact.is_empty() and state.keys==[0,1,2,3,4,5,6,7,8] and main._s_action.is_empty()
		and central.hp==986.0 and companion.hp==1000.0 and game.energy==95.0 and main.hero==origin,
		"Native contact, keys, remote HP and fixed hero all match the ordinary gesture")
	driver.step()
	check(main.motion_snapshot().state=="idle","Ordinary idle recovery")
	if capture:
		await save_frame(state,exposure+"_returned_idle",main.family_snapshot())
	if exposure=="edge":
		if capture:
			await capture_outside_followup(state,companion)
	else:
		pause_with_touch(state,touch)

func start_with_touch(state: Dictionary, touch: Control) -> void:
	var controls: Dictionary = touch.snapshot().controls
	var stick: Rect2 = controls.get("joystick",Rect2())
	var button: Rect2 = controls.get("use_tool",Rect2())
	if not check(stick.has_area() and button.has_area(),"Both real touch targets exist"):
		return
	var tx: Transform2D = touch.get_global_transform_with_canvas()
	var stick_pos: Vector2 = tx*(stick.get_center()+Vector2(0,stick.size.y*.20))
	var button_pos: Vector2 = tx*button.get_center()
	var events: Array[Dictionary] = []
	var record := func(action: String, pressed: bool, strength: float) -> void:
		events.append({"action":action,"pressed":pressed,"strength":strength})
	touch.action_emitted.connect(record)
	var probe := TouchReadback.new()
	root.add_child(probe)
	var gameplay := {"before":action_readback(), "mouse_emulation": Input.is_emulating_mouse_from_touch(),
		"stick_position": stick_pos, "button_position": button_pos}
	send_touch(31,stick_pos,true)
	await process_frame
	gameplay["held_joystick"] = action_readback()
	send_touch(32,button_pos,true)
	gameplay["tool_press"] = action_readback()
	await process_frame
	gameplay["tool_held_frame"] = action_readback()
	var held: Dictionary = touch.snapshot()
	check(held.owners.get(31)=="joystick" and held.owners.get(32)=="use_tool"
		and Input.is_action_pressed("move_down") and Input.is_action_pressed("use_tool"),
		"Two simultaneous native touches own movement and Usar separately")
	send_touch(32,button_pos,false)
	send_touch(31,stick_pos,false)
	await process_frame
	gameplay["released"] = action_readback()
	touch.action_emitted.disconnect(record)
	var delivery := probe.events.duplicate(true)
	probe.queue_free()
	var use_edges: Array[bool] = []
	for event: Dictionary in events:
		if event.action=="use_tool":
			use_edges.append(bool(event.pressed))
	check(use_edges==[true,false] and touch.snapshot().owners.is_empty() and not Input.is_action_pressed("move_down")
		and not Input.is_action_pressed("use_tool"),"One tool press/release and no leaked finger input")
	state["touch_input"]={"held":held,"after":touch.snapshot(),"events":events,"viewport_delivery":delivery,"gameplay":gameplay}

func action_readback() -> Dictionary:
	var focused_control: Control = root.gui_get_focus_owner()
	return {
		"tool":main.tool,"started":main.started,"modal":main.ui.modal,"focused_control":str(focused_control.get_path()) if focused_control!=null else "",
		"hero":main.hero,"facing":main.facing,"elapsed":main.elapsed,"attack_timer":main.attack_timer,"energy":game.energy,
		"sword_active":main.sword_active,"sword_pending":main.sword_pending,"sword_state":main._s_action.duplicate(true),
		"fishing_active":main.fishing!=null,"net_pending":main.net_pending,"app_interrupted":main._app_interrupted,
	}

func pause_with_touch(state: Dictionary, touch: Control) -> void:
	var controls: Dictionary = touch.snapshot().controls
	var stick: Rect2 = controls.get("joystick",Rect2())
	var pause: Rect2 = controls.get("pause",Rect2())
	if not check(stick.has_area() and pause.has_area(),"Native pause and joystick controls exist"):
		return
	var tx: Transform2D = touch.get_global_transform_with_canvas()
	var stick_pos: Vector2 = tx*(stick.get_center()+Vector2(0,stick.size.y*.20))
	var pause_pos: Vector2 = tx*pause.get_center()
	send_touch(34,stick_pos,true)
	send_touch(35,pause_pos,true)
	var paused: Dictionary = touch.snapshot()
	check(main.ui.modal and not paused.enabled and paused.owners.is_empty() and not Input.is_action_pressed("move_down"),
		"Touch pause releases the live joystick without residual movement")
	send_touch(35,pause_pos,false)
	send_touch(34,stick_pos,false)
	state["touch_pause"] = paused
	main.ui.close()

static func send_touch(index: int, position: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index=index
	event.position=position
	event.pressed=pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func check_feedback_frame(layout: Dictionary, state: Dictionary, stage: String) -> void:
	if not check(layout.has("enemy_occupancy") and layout.safe.has_area() and layout.bars.size()==2
		and layout.bars.has(state.remote_id),"Two actual bar requests with enemy occupancy and safe bounds"):
		return
	var avoid: Array[Rect2] = []
	for index: int in range(int(layout.base_blocker_count)):
		avoid.append(layout.blockers[index])
	var remote: Dictionary = layout.bars[state.remote_id]
	var remote_body: Rect2 = remote.enemy
	if state.exposure=="edge":
		check(remote_body.position.y<layout.safe.position.y and remote_body.end.y>layout.safe.position.y
			and (remote.preferred as Rect2).position.y<layout.safe.position.y,"Actual bat and original bar straddle the upper safe edge")
	else:
		var touch: Control = main.touch_controls
		var tx: Transform2D = touch.get_global_transform_with_canvas()
		var use_area: Rect2 = tx*touch.control_rect("use_tool")
		check((remote.preferred as Rect2).intersects(use_area),"Unadjusted remote bar would cross actual Usar control")
	for id: String in layout.bars:
		var bar: Dictionary = layout.bars[id]
		var placed: Rect2 = bar.placed
		check(placed.has_area() and Layout.fits(placed,layout.safe,avoid) and layout.enemy_occupancy.get(id,Rect2())==bar.enemy,
			"Placed bar clears both enemy silhouettes, hero, effects and the actual interface")
		var allowed_gap: float = 52.0 if id==state.remote_id and state.exposure=="touch" else 24.0
		check(rect_gap(placed,bar.enemy)<=allowed_gap,"Bar remains locally attached to its own target")
		avoid.append(placed.grow(2.0))
	var wanted: bool = not state.contact.is_empty()
	check(layout.numbers.size()==int(wanted),"Only the confirmed hit creates a visible damage number")
	for number: Dictionary in layout.numbers:
		var placed: Rect2 = number.placed
		check(number.enemy!=state.remote_id and placed.has_area() and Layout.fits(placed,layout.safe,avoid)
			and rect_gap(placed,layout.bars[number.enemy].enemy)<=24.0,"Number keeps the central target binding and clears the HUD")
	if state.exposure=="touch":
		var touch: Control = main.touch_controls
		var tx: Transform2D = touch.get_global_transform_with_canvas()
		var boxes: Dictionary = touch.snapshot().controls
		for control: Rect2 in boxes.values():
			var screen_control: Rect2 = tx*control
			for bar: Dictionary in layout.bars.values():
				check(not screen_control.intersects(bar.placed),"Actual virtual control is clear of both health bars")
			for number: Dictionary in layout.numbers:
				check(not screen_control.intersects(number.placed),"Actual virtual control is clear of the damage glyph")
	overlay_observations[stage]={"layout":layout,"configured_safe":main.ui.safe_ui_rect()}

func capture_outside_followup(state: Dictionary, companion: Dictionary) -> void:
	# A separate idle control moves only the fixture enemy beyond the camera.
	companion.pos=root.get_canvas_transform().affine_inverse()*Vector2(630,-12)
	main.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	if focus_lost:
		return
	var layout: Dictionary = main.combat_feedback_snapshot()
	var remote: Dictionary = layout.bars.get(state.remote_id,{})
	if not check(not remote.is_empty(),"Native hidden enemy still reaches the bar renderer"):
		return
	var silhouette: Rect2 = remote.enemy
	check(silhouette.end.y<=0.0 and not silhouette.intersects(layout.safe) and not (remote.placed as Rect2).has_area()
		and not layout.enemy_occupancy.has(state.remote_id),"Entirely offscreen enemy never pins a health bar to the viewport")
	var drawn_ids: Array[String] = []
	for item: Dictionary in main.foreground_bars:
		drawn_ids.append(str(item.id))
	check(not drawn_ids.has(state.remote_id),"The actual foreground pass declines the offscreen bar")
	var image: Image = root.get_texture().get_image()
	var path := output+"/%03d_%s_hidden_idle.png" % [capture_count,state.case]
	check(image.save_png(path)==OK,"Actual no-pinned-bar viewport PNG")
	frames.append({"case":state.case,"stage":"edge_hidden_idle","path":path,"sha256":FileAccess.get_sha256(path),"feedback":layout,"foreground_drawn_ids":drawn_ids})
	capture_count+=1
