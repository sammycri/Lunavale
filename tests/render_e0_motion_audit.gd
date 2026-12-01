extends SceneTree
## Reproducible E0 audit, not a campaign or human playtest.
## All tested actions go through Input.parse_input_event. Explicit fixtures
## establish initial position, item tier and target states, never outcomes.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Motion := preload("res://scripts/actor_motion_catalog.gd")
const OUTPUT := "res://docs/evidence/"
const CELL := Vector2i(18,20)
const TARGET := Vector2(592,656)
var DIRECTIONS: Array[Vector2] = [Vector2.DOWN,Vector2(1,1).normalized(),Vector2.RIGHT,Vector2(1,-1).normalized(),Vector2.UP,Vector2(-1,-1).normalized(),Vector2.LEFT,Vector2(-1,1).normalized()]
const NAMES: Array[String] = ["down","down_right","right","up_right","up","up_left","left","down_left"]
var game: Node
var main: Node
var driver: RefCounted
var fps := 60
var film := false
var devices_only := false
var film_frame := 0
var film_credit := 0.0
var directory := ""
var frames_directory := ""
var checks := 0
var failures: Array[String] = []
var fixtures: Array[Dictionary] = []
var samples: Array[Dictionary] = []
var segments: Array[Dictionary] = []
var measurements: Array[Dictionary] = []
var overlay: AuditOverlay
var source_hashes: Dictionary = {}
var synthetic_events := 0
var connected_devices: Array = []

class AuditOverlay:
	extends Node2D
	var caption := ""
	var detail := ""
	var target := Vector2.INF
	func _draw() -> void:
		draw_rect(Rect2(0,48,960,45),Color(0.035,0.08,0.07,0.94))
		draw_string(ThemeDB.fallback_font,Vector2(12,65),caption,HORIZONTAL_ALIGNMENT_LEFT,936,14,Color("f1ddb0"))
		draw_string(ThemeDB.fallback_font,Vector2(12,83),detail,HORIZONTAL_ALIGNMENT_LEFT,936,12,Color("c3d7d2"))
		if target.is_finite():
			draw_circle(target,4,Color("50e8ee"),false,1)
			draw_line(target+Vector2(-6,0),target+Vector2(6,0),Color("50e8ee"))
			draw_line(target+Vector2(0,-6),target+Vector2(0,6),Color("50e8ee"))

func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--fps="): fps=int(argument.trim_prefix("--fps="))
		if argument=="--film": film=true
		if argument=="--devices-only": devices_only=true
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	checks+=1
	if not ok:
		failures.append(label)
		push_error("Motion audit: "+label)

func _run() -> void:
	if fps not in [30,60,144] or (film and DisplayServer.get_name()=="headless"):
		push_error("Use --fps=30/60/144; --film requires GPU.")
		quit(1)
		return
	root.size=Vector2i(960,540)
	root.content_scale_size=root.size
	for path: String in ["project.godot","scripts/main.gd","scripts/world.gd","scripts/actor_motion_catalog.gd","scripts/equipment_visuals.gd","scripts/tool_action_rules.gd","assets/art/motion_v3/catalog.json","assets/art/motion_v3/actions.json","assets/art/motion_v4/catalog.json","assets/art/equipment_v3/equipment.json","tests/render_e0_motion_audit.gd"]:
		source_hashes[path]=FileAccess.get_sha256("res://"+path)
	connected_devices=Input.get_connected_joypads()
	game=root.get_node("Game")
	directory="user://e0_motion_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	frames_directory="res://test-results/e0_motion_%d%s_frames/"%[fps,"_devices" if devices_only else ""]
	if film: DirAccess.make_dir_recursive_absolute(frames_directory)
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver=Driver.new(main,1.0/fps)
	_check(await driver.activate_button("Nova história"),"Title: real keyboard starts new game")
	_check(await driver.activate_button("Abrir a porta"),"Title: real keyboard closes prologue")
	main.music.set_volume(0)
	var layer:=CanvasLayer.new()
	layer.layer=128
	overlay=AuditOverlay.new()
	layer.add_child(overlay)
	root.add_child(layer)
	if not devices_only:
		await _locomotion()
		await _tool_directions()
		await _other_tools()
	await _interruptions_and_devices()
	# Save/continue is a real UI route. Source context is a declared test fixture,
	# not the player's historical save or a completed campaign.
	await driver.tap_key(KEY_ESCAPE)
	_check(await driver.activate_button("Salvar"),"Save current controlled session through menu")
	if main.ui.modal: await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	_check(await driver.activate_button("Menu principal"),"Return to title through keyboard")
	_check(await driver.activate_button("Continuar"),"Continue isolated controlled save")
	_check(main.started and not main.ui.modal,"Continue returns control")
	await _segment("CONTINUAR / slot isolado",0.2)
	var changed_sources: Array[String]=[]
	for path: String in source_hashes:
		if FileAccess.get_sha256("res://"+path)!=source_hashes[path]: changed_sources.append(path)
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	var report: Dictionary={
		"scope":"E0 real input and explicit fixtures; functional audit plus GPU evidence, not art approval or human playtest",
		"version":ProjectSettings.get_setting("application/config/version"),"engine":Engine.get_version_info().string,
		"renderer":DisplayServer.get_name(),"render_device":RenderingServer.get_video_adapter_name(),
		"simulation_hz":fps,"video_fps":30 if film else 0,"video_frames":film_frame,
		"logical_and_capture_size":[960,540],"checks":checks,"failures":failures,
		"source_sha256":source_hashes,"sources_changed_during_run":changed_sources,
		"entry":"Title -> New story -> prologue; end Save -> title -> Continue",
		"fixtures":fixtures,"segments":segments,"samples":samples,"measurements":measurements,
		"input_events":driver.event_count+synthetic_events,"trace":driver.trace,
		"joypads_connected_before_test":connected_devices,
		"hardware_limits":"Synthetic joypad events only; no physical controller, stick noise, rumble, OS driver or device latency validation. Mouse/keyboard are injected through the real viewport.",
		"audio":"Silent capture. No listening or audio-hardware approval; action-state checks only.",
		"personal_save":"Never loaded/written. Process-specific slot removed in teardown.",
	}
	driver.release_all()
	_joy_axis(JOY_AXIS_LEFT_X,0.0)
	_joy_axis(JOY_AXIS_LEFT_Y,0.0)
	driver.main=null
	driver.tree=null
	driver=null
	report.teardown=await Shutdown.shutdown(self,main)
	main=null
	layer.queue_free()
	_check(report.teardown.released,"Scene and audio references released")
	report.checks=checks
	report.failures=failures
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var suffix:=("_devices" if devices_only else "")+("_gpu" if film else "")
	var full_path: String="res://test-results/e0_motion_audit_%d%s_full.json"%[fps,suffix]
	var full_file:=FileAccess.open(full_path,FileAccess.WRITE)
	full_file.store_string(JSON.stringify(report))
	full_file.close()
	report.full_trace=full_path
	report.trace_count=report.trace.size()
	report.erase("trace")
	report.sample_count=samples.size()
	report.samples=_selected_samples()
	var file:=FileAccess.open(OUTPUT+"e0_motion_audit_%d%s.json"%[fps,suffix],FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s E0 motion %dHz: %d checks, %d input events, %d video frames, %d failures."%["PASS" if failures.is_empty() else "FAIL",fps,checks,report.input_events,film_frame,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _fixture(label: String, feet: Vector2, look: Vector2=Vector2.DOWN, region: String="farm") -> void:
	driver.release_all()
	_joy_axis(JOY_AXIS_LEFT_X,0.0)
	_joy_axis(JOY_AXIS_LEFT_Y,0.0)
	if main.ui.modal: await driver.tap_key(KEY_ESCAPE)
	game.new_game()
	main.set_region(region,feet,false)
	main.facing=look
	main.elapsed=0.0
	main.autosave=0.0
	main.world.resources.clear()
	main.world.bugs.clear()
	main.enemies.clear()
	main.camera.position_smoothing_enabled=false
	main.camera.force_update_scroll()
	fixtures.append({"label":label,"region":region,"feet":[feet.x,feet.y],"look":[look.x,look.y],"setup":"New in-memory state and initial spawn; original geometry retained, ambient resources/enemies/insects cleared. No outcomes injected."})
	_check(main.world.walkable(feet),label+": starting position is walkable")
	await driver.settle(2)

func _free_stand(direction: Vector2, distance: float) -> Vector2:
	var origin:=Vector2(640,672)
	var best:=Vector2.INF
	var score:=INF
	for y: int in range(360,880,32):
		for x: int in range(320,1240,32):
			var start:=Vector2(x,y)
			if start.distance_squared_to(origin)>=score: continue
			var valid:=true
			for offset: int in range(0,ceili(distance)+9,8):
				if not main.world.walkable(start+direction*offset):
					valid=false
					break
			if valid:
				best=start
				score=start.distance_squared_to(origin)
	return best

func _segment(label: String, seconds: float) -> void:
	var begin:=film_frame
	var start_time: float=driver.simulated_seconds
	var tick_count:=roundi(seconds*fps)
	for index: int in range(maxi(1,tick_count)):
		driver.step()
		var motion: Dictionary=main.motion_snapshot()
		var sample: Dictionary=Motion.sample("hero",str(motion.state),str(motion.direction),float(motion.phase))
		overlay.caption="%d Hz / %s / fixture declarada"%[fps,label]
		overlay.detail="estado=%s  frame=%d  fase=%.3f  ferramenta=%d  energia=%.1f  [ciano = alvo solicitado]"%[motion.state,int(sample.get("frame",-1)),motion.phase,main.tool+1,game.energy]
		overlay.target=driver.world_to_screen(main.tool_action_target) if main.tool_action_target.is_finite() else Vector2.INF
		overlay.queue_redraw()
		film_credit+=30.0/fps
		if film and film_credit>=1.0-0.00001:
			film_credit-=1.0
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(frames_directory+"%05d.png"%film_frame)
			_sample(label,motion,sample,film_frame)
			film_frame+=1
		elif not film and (index==0 or index==tick_count-1 or index%maxi(1,roundi(fps/30.0))==0):
			_sample(label,motion,sample,-1)
		if not film and index%120==0: await process_frame
	segments.append({"label":label,"from_frame":begin,"to_frame":film_frame-1,"simulation_start":start_time,"duration":driver.simulated_seconds-start_time,"feet":[main.hero.x,main.hero.y]})
	await driver.settle(1)

func _sample(label: String, motion: Dictionary, sample: Dictionary, frame: int) -> void:
	samples.append({"segment":label,"video_frame":frame,"time":driver.simulated_seconds,"feet":[main.hero.x,main.hero.y],"state":motion.state,"direction":motion.direction,"phase":motion.phase,"source":sample.get("path",""),"source_frame":sample.get("frame",-1),"tier":motion.equipment_tier,"family":motion.equipment_kind,"tool_slot":main.tool,"energy":game.energy,"pending_contact":not main.pending_tool_action.is_empty(),"modal":main.ui.modal})

func _selected_samples() -> Array[Dictionary]:
	var by_label: Dictionary={}
	for sample: Dictionary in samples:
		var label: String=sample.segment
		if not by_label.has(label): by_label[label]={"first":sample,"last":sample,"contact":sample}
		by_label[label].last=sample
		if absf(float(sample.phase)-0.5)<absf(float(by_label[label].contact.phase)-0.5):
			by_label[label].contact=sample
	var selected: Array[Dictionary]=[]
	for label: String in by_label:
		for slot: String in ["first","contact","last"]:
			var entry: Dictionary=by_label[label][slot].duplicate()
			entry.selection=slot
			selected.append(entry)
	return selected

func _locomotion() -> void:
	await _fixture("free path search",Vector2(640,672))
	for index: int in range(8):
		var look: Vector2=DIRECTIONS[index]
		var spawn:=_free_stand(look,270.0)
		_check(spawn.is_finite(),"Unobstructed motion fixture "+NAMES[index])
		if not spawn.is_finite(): continue
		await _fixture("locomotion "+NAMES[index],spawn,look)
		var start: Vector2=main.hero
		driver.steer(look)
		await _segment("ANDAR "+NAMES[index],0.55)
		var walked: float=main.hero.distance_to(start)
		_check(absf(walked-112.0*roundi(0.55*fps)/fps)<0.1,"Walk speed/direction "+NAMES[index])
		_check(main.motion_snapshot().direction==NAMES[index],"Eight-way authored facing "+NAMES[index])
		start=main.hero
		driver.press_key(KEY_SHIFT)
		await _segment("CORRER "+NAMES[index],0.5)
		var ran: float=main.hero.distance_to(start)
		_check(absf(ran-89.0)<0.1 and main.motion_snapshot().state=="run","Continuous run "+NAMES[index])
		driver.release_all()
		start=main.hero
		await driver.tap_key(KEY_CTRL)
		await _segment("DASH "+NAMES[index],0.3)
		var dashed: float=main.hero.distance_to(start)
		_check(absf(dashed-100.8)<0.1 and main.dash_timer<=0,"Dash fixed displacement "+NAMES[index])
		await _segment("IDLE "+NAMES[index],0.15)
		_check(main.motion_snapshot().state=="idle","Return to idle "+NAMES[index])
		measurements.append({"kind":"locomotion","direction":NAMES[index],"walk_distance":walked,"run_distance":ran,"dash_distance":dashed})
	await _fixture("south walk two complete cycles",_free_stand(Vector2.DOWN,170.0),Vector2.DOWN)
	driver.press_key(KEY_S)
	await _segment("SUL / caminhada contínua e emenda",1.3)
	driver.release_all()
	await _segment("SUL / retorno ao repouso",0.2)

func _slot(index: int) -> void:
	await driver.tap_key(KEY_1+index)
	_check(main.tool==index,"Number key selects slot "+str(index+1))

func _tool_directions() -> void:
	for index: int in range(8):
		var look:=DIRECTIONS[index]
		var feet:=TARGET-look*24
		await _fixture("hoe "+NAMES[index],feet,look)
		await _slot(0)
		await driver.tap_key(KEY_SPACE)
		_check(main.tool_action=="hero_hoe","Hoe intent starts "+NAMES[index])
		await _segment("ENXADA "+NAMES[index],0.5)
		_check(game.plot_status(CELL).tilled and is_equal_approx(game.energy,97),"Hoe effect/cost "+NAMES[index])
		await _slot(2)
		await driver.tap_key(KEY_SPACE)
		await _segment("REGADOR "+NAMES[index],0.5)
		_check(game.plot_status(CELL).watered and is_equal_approx(game.energy,94),"Water effect/cost "+NAMES[index])
		await _fixture("pickaxe "+NAMES[index],Vector2(800,544),look,"forest")
		var ore: Dictionary={"id":"audit_ore","kind":"stone","hp":1,"pos":main.hero+look*24}
		main.world.resources.append(ore)
		await _slot(3)
		await driver.tap_key(KEY_SPACE)
		await _segment("PICARETA "+NAMES[index],0.5)
		_check(game.removed.has("audit_ore") and game.count("stone")==2,"Pickaxe effect "+NAMES[index])

func _other_tools() -> void:
	await _fixture("planting and mature crop",TARGET-Vector2(0,24))
	game.plots["18,20"]={"tilled":true,"planted":false,"watered":false,"age":0,"crop_id":"","regrowing":false}
	fixtures.append({"label":"prepared soil","setup":"Prepared empty plot only; planting outcome must come from input."})
	await _slot(1)
	await driver.tap_key(KEY_SPACE)
	await _segment("SEMENTE / plantar",0.35)
	_check(game.plot_status(CELL).planted and game.count("seed")==11,"Seed input consumes one seed")
	game.plots["18,20"].age=2
	fixtures.append({"label":"harvest target","setup":"Crop age2 fixture, no harvested items granted."})
	await _slot(3)
	await driver.tap_key(KEY_E)
	await _segment("E / colher com picareta selecionada",0.3)
	_check(game.count("turnip")==1,"E harvest is manual")
	await _fixture("sword and net",Vector2(640,672))
	await _slot(4)
	await driver.tap_key(KEY_SPACE)
	await _segment("ESPADA / gesto de corte",0.5)
	_check(is_equal_approx(game.energy,95),"Sword existing empty-swing cost")
	await _slot(6)
	main.world.bugs.append({"id":"audit_bug","kind":"butterfly","pos":main.hero+Vector2(0,34),"phase":0.0})
	fixtures.append({"label":"net target","setup":"One live animated butterfly34px ahead; input must capture it."})
	await driver.tap_key(KEY_SPACE)
	measurements.append({"kind":"net_contact","immediate_capture":game.removed.has("audit_bug"),"timer":main.net_timer,"phase":main.motion_snapshot().phase})
	await _segment("REDE / captura e retorno",0.5)
	_check(game.count("butterfly")==1,"Net captures exactly one insect")
	await _fixture("fishing cast release bite",Vector2(1120,620),Vector2.RIGHT,"lake")
	await _slot(5)
	driver.press_key(KEY_SPACE)
	await _segment("VARA / lançar e soltar",0.5)
	driver.release_key(KEY_SPACE)
	var guard:=0
	while main.fishing!=null and main.fishing.state!="bite" and guard<50:
		await _segment("VARA / observar boia",0.2)
		guard+=1
	_check(main.fishing!=null and main.fishing.state=="bite","Fishing reaches visible submerged float")
	if main.fishing!=null:
		await driver.tap_key(KEY_SPACE)
		await _segment("VARA / recolher na mordida",0.4)
	_check(game.count("fish")==2,"Fresh cast-button press catches once")

func _interruptions_and_devices() -> void:
	await _fixture("slot tier pause stress",TARGET-Vector2(0,24))
	await _slot(0)
	await driver.tap_key(KEY_SPACE)
	await _segment("TROCA / enxada iniciou",0.1)
	await _slot(2)
	game.equipment=3
	fixtures.append({"label":"tier snapshot stress","setup":"Equipment tier set3 after action start solely to test captured tier. No upgrade progression claimed."})
	var locked: Dictionary=main.motion_snapshot()
	_check(locked.equipment_kind=="hoe" and locked.equipment_tier==0,"Active action keeps family/tier when selection changes")
	await driver.tap_key(KEY_ESCAPE)
	var timer: float=main.tool_action_timer
	await _segment("PAUSA / contato pendente congelado",0.5)
	_check(main.ui.modal and is_equal_approx(main.tool_action_timer,timer) and not game.plot_status(CELL).tilled,"Pause freezes timer and outcome")
	await driver.tap_key(KEY_ESCAPE)
	await _segment("RETOMAR / contato único original",0.4)
	_check(game.plot_status(CELL).tilled and not game.plot_status(CELL).watered and is_equal_approx(game.energy,97),"Resume commits original hoe once")
	await _slot(2)
	await driver.tap_key(KEY_SPACE)
	await _segment("NOVO TIER / regador lunar",0.5)
	_check(main.action_equipment_tier==3 and game.plot_status(CELL).watered,"Next action uses new tier")
	await _fixture("mouse field action",TARGET-Vector2(0,24),Vector2.LEFT)
	await _slot(0)
	await _mouse_click_world(TARGET)
	await _segment("MOUSE / esquerda aponta e usa enxada",0.5)
	_check(game.plot_status(CELL).tilled and main.tool_action_facing.y>0.9,"Mouse click aims at real target and uses tool")
	await driver.mouse_click(Vector2(700,360),MOUSE_BUTTON_WHEEL_DOWN)
	_check(main.tool==1,"Mouse wheel changes hotbar slot")
	game.plots["18,20"]={"tilled":true,"planted":true,"watered":false,"age":2,"crop_id":"turnip","regrowing":false}
	fixtures.append({"label":"mouse harvest fixture","setup":"Mature turnip restored independently for right-click interaction."})
	await _mouse_click_world(TARGET,MOUSE_BUTTON_RIGHT)
	await _segment("MOUSE / direita colhe",0.3)
	_check(game.count("turnip")==1,"Right mouse button performs manual harvest")
	await _fixture("synthetic joypad",Vector2(640,672))
	var start: Vector2=main.hero
	_joy_axis(JOY_AXIS_LEFT_X,1.0)
	await _segment("JOYPAD SINTÉTICO / eixo leste",0.3)
	_check(main.hero.x>start.x+25 and main.motion_snapshot().direction=="right","Synthetic analog axis moves east")
	_joy_button(JOY_BUTTON_LEFT_STICK,true)
	await _segment("JOYPAD SINTÉTICO / correr L3",0.3)
	_check(main.motion_snapshot().state=="run","Synthetic L3 holds run")
	_joy_button(JOY_BUTTON_LEFT_STICK,false)
	_joy_axis(JOY_AXIS_LEFT_X,0.0)
	_joy_button(JOY_BUTTON_B,true)
	_joy_button(JOY_BUTTON_B,false)
	await _segment("JOYPAD SINTÉTICO / dash B",0.3)
	_check(main.dash_timer<=0 and main.dash_cooldown>0,"Synthetic B starts finite dash")
	await _fixture("synthetic joypad tool",TARGET-Vector2(0,24))
	await _slot(0)
	_joy_button(JOY_BUTTON_X,true)
	_joy_button(JOY_BUTTON_X,false)
	await _segment("JOYPAD SINTÉTICO / ferramenta X",0.5)
	_check(game.plot_status(CELL).tilled,"Synthetic X uses selected tool")
	_joy_button(JOY_BUTTON_RIGHT_SHOULDER,true)
	_joy_button(JOY_BUTTON_RIGHT_SHOULDER,false)
	_check(main.tool==1,"Synthetic RB switches tool")
	_joy_button(JOY_BUTTON_START,true)
	_joy_button(JOY_BUTTON_START,false)
	await _segment("JOYPAD SINTÉTICO / pausa Start",0.2)
	_check(main.ui.modal,"Synthetic Start pauses")
	_joy_button(JOY_BUTTON_START,true)
	_joy_button(JOY_BUTTON_START,false)
	_check(not main.ui.modal,"Synthetic Start resumes")

func _joy_axis(axis: int, value: float) -> void:
	var event:=InputEventJoypadMotion.new()
	event.device=0
	event.axis=axis
	event.axis_value=value
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	synthetic_events+=1

func _mouse_click_world(point: Vector2, button: int = MOUSE_BUTTON_LEFT) -> void:
	var screen: Vector2=driver.world_to_screen(point)
	# A real display can overwrite injected mouse motion with the OS cursor
	# between events. Position that cursor inside this test viewport as well.
	# This is test input preparation, never actor movement or direct use_tool.
	if DisplayServer.get_name()!="headless":
		root.warp_mouse(screen)
		await process_frame
	await driver.mouse_click(screen,button)
	measurements.append({"kind":"mouse_coordinates","expected_world":[point.x,point.y],"event_screen":[screen.x,screen.y],"viewport_mouse":[root.get_mouse_position().x,root.get_mouse_position().y],"observed_world":[main.get_global_mouse_position().x,main.get_global_mouse_position().y],"button":button,"os_cursor_positioned":DisplayServer.get_name()!="headless"})

func _joy_button(button: int, pressed: bool) -> void:
	var event:=InputEventJoypadButton.new()
	event.device=0
	event.button_index=button
	event.pressed=pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	synthetic_events+=1
