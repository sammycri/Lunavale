extends SceneTree
## BL013: real Main/input/camera with an explicit, isolated replacement world.
## Simulation update rates are controlled; capture FPS is not a performance result.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Catalog := preload("res://scripts/visual_prop_catalog.gd")
const TerrainCatalog := preload("res://assets/art/pilot_v1/pilot_catalog.gd")
const Terrain := preload("res://assets/art/pilot_v1/pilot_terrain.gd")
const Geometry := preload("res://scripts/visual_prop_geometry.gd")
const PixelCamera := preload("res://scripts/pixel_camera.gd")
const OUTPUT := "res://docs/evidence/e1_visual_space/"
const SAFE := Vector4(40,24,28,20)
const PLACEMENTS := [["house",Vector2(252,284)],["workshop",Vector2(496,284)],["tree",Vector2(730,180)],["arch",Vector2(537,444)],["well",Vector2(282,434)]]
var game: Node
var main: Node
var driver: RefCounted
var directory := ""
var checks := 0
var failures: Array[String] = []
var fixtures: Array[Dictionary] = []
var runs: Array[Dictionary] = []
var stills: Array[Dictionary] = []
var windows: Array[Dictionary] = []
var current_run: Dictionary = {}
var capture_accumulator := 0.0
var capture_count := 0
var touch_events := 0
var source_before: Dictionary = {}
var active_touch := Vector2.INF
var focus_observer: Node

class FocusObserver extends Node:
	var events: Array[Dictionary] = []
	func _notification(what: int) -> void:
		if what in [NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_RESUMED]:
			events.append({"notification":what,"ticks_ms":Time.get_ticks_msec()})

func _initialize() -> void: _run.call_deferred()

func _check(value: bool, message: String) -> void:
	checks+=1
	if not value:
		failures.append(message)
		push_error(message)

func _point(value: Vector2) -> Array: return [value.x,value.y]
func _rect(value: Rect2) -> Array: return [value.position.x,value.position.y,value.size.x,value.size.y]
func _transform(value: Transform2D) -> Array: return [_point(value.x),_point(value.y),_point(value.origin)]

func _hashes() -> Dictionary:
	var result: Dictionary = {}
	for path: String in ["res://project.godot","res://scripts/main.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://scripts/visual_space.gd","res://scripts/pixel_camera.gd","res://scripts/visual_prop_geometry.gd","res://scripts/resource_geometry.gd","res://scripts/interface.gd","res://scripts/touch_controls.gd","res://scripts/fishing_session.gd","res://scripts/actor_motion_catalog.gd","res://scripts/art_library.gd","res://scripts/action_definitions.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://assets/art/pilot_v1/manifest.json","res://assets/art/pilot_v1/pilot_catalog.gd","res://assets/art/pilot_v1/pilot_terrain.gd","res://assets/art/pilot_v1/pilot_scene.gd","res://tests/render_visual_space.gd"]:
		if FileAccess.file_exists(path): result[path]=FileAccess.get_sha256(path)
	for path: String in ["res://scripts/visual_prop_catalog.gd","res://assets/art/space_v1/manifest.json"]:
		result[path]=FileAccess.get_sha256(path)
	for entry: Dictionary in Catalog.manifest().entries.values()+TerrainCatalog.manifest().entries.values():
		for key: String in ["path","metadata"]:
			var path := str(entry.get(key,""))
			if FileAccess.file_exists(path): result[path]=FileAccess.get_sha256(path)
	return result

func _fixture(id: String, region: String, spawn: Vector2, rate: int) -> void:
	if driver!=null: driver.release_all()
	game.new_game()
	game.minutes=480.0 # Explicit daytime fixture, not elapsed campaign progression.
	main.ui.close()
	main.set_region(region,spawn,false)
	main.started=true
	main.autosave=0.0
	main.world.props.clear()
	main.world.obstacles.clear()
	main.world.resources.clear()
	main.world.portals.clear()
	main.world.exits.clear()
	main.world.interactions.clear()
	main.world.bugs.clear()
	main.world.decks.clear()
	main.world.bounds=Vector2(960,540)
	main.world.layout.clear()
	main.world.layout.ground="6a6b41"
	for placement: Array in PLACEMENTS:
		var result: Dictionary=main.world.add_visual_prop(placement[0],Catalog.definition(placement[0]),placement[1],true)
		_check(bool(result.success),id+": native prop accepted "+str(placement[0])+" "+str(result))
	_check(main.world.set_visual_terrain(Terrain.draw,Terrain.wet),id+": production terrain adapter accepted")
	# Sole spawn assignment for this independent fixture, after replacing geometry.
	# set_region may have adjusted the same request against the original map.
	main.hero=spawn
	game.player_pos=spawn
	main.npc_routine.configure(main.world)
	var moved_npcs: Array[String] = []
	for npc: Dictionary in main.available_npcs():
		var destination: Dictionary=main.npc_routine.destination(npc,game.minutes,game.is_raining())
		main.npc_states[npc.id]={"pos":Vector2(9000,9000),"facing":Vector2.DOWN,"moving":false,"time":0.0,"idle_time":0.0,"distance":0.0,"route":PackedVector2Array(),"routine_key":destination.key,"retry":0.0,"activity":"Fixture outside view"}
		moved_npcs.append(str(npc.id))
	main.touch_controls.configure({"mode":"on","safe_insets":SAFE})
	main.touch_controls.set_gameplay_active(true)
	main.touch_controls.set_input_focus(true)
	main._refresh_touch_layout()
	driver=Driver.new(main,1.0/float(rate))
	await driver.tap_key(KEY_6) # Real toolbar selection avoids a farm-target overlay.
	main._process(0.0)
	main.update_camera(0.0,true)
	_check(main.hero.distance_to(spawn)<0.01,id+": initial spawn was preserved by set_region")
	_check(main.world.walkable(main.hero),id+": initial body is on walkable ground")
	fixtures.append({"id":id,"region":region,"initial_spawn":_point(spawn),"simulation_updates_per_second":rate,"replacement":"Only this test instance: five selected pilot010 PNGs through add_visual_prop, production bases from space_v1 manifest (houses48 native px deep, authored projection), Terrain010 renderer/water through production adapter, bounds960x540; ambient resources, markers, exits, portals, bugs and decks cleared","npc_position_fixture":moved_npcs,"npc_note":"Named NPC instances placed9000,9000 outside view; no routine or narrative claim","clock_fixture":"fresh isolated game at08:00; no earned progression","touch_fixture":"Preference on; manual logical safe insets40,24,28,20, not a measured device notch","position_policy":"One initial position per independent rate run; no hero assignment during its route"})
	await driver.settle(3)

func _start_run(id: String, rate: int) -> void:
	capture_count=0
	capture_accumulator=0.0
	current_run={"id":id,"simulation_updates_per_second":rate,"capture_fps":30,"performance_claim":false,"frames":[],"waypoints":[],"pressure_probes":[],"sampling_failures":[],"interruptions":[]}
	var controls: Dictionary = {}
	for key: String in main.touch_controls.snapshot().controls:
		controls[key]=_rect(main.touch_controls.control_rect(key))
	current_run.touch_control_rectangles=controls
	DirAccess.make_dir_recursive_absolute(OUTPUT+id)

func _snapshot() -> Dictionary:
	var canvas := root.get_canvas_transform()
	var safe: Rect2=main.ui.safe_ui_rect()
	var play := PixelCamera.play_rect(safe,main.fishing!=null)
	var body := Geometry.actor_rect(main.hero,47.0,26.0)
	var body_screen := Rect2(canvas*body.position,body.size)
	var alpha: Dictionary = {}
	for prop: Dictionary in main.world.props: alpha[str(prop.visual_id)]=float(prop.get("occlusion_alpha",1.0))
	var result := {"simulation_time":driver.simulated_seconds,"updates":driver.frame_count,"hero":_point(main.hero),"facing":_point(main.facing),"canvas_transform":_transform(canvas),"camera_position":_point(main.camera.position),"body_screen":_rect(body_screen),"play_band":_rect(play),"safe":_rect(safe),"occlusion_alpha":alpha,"world_walkable":main.world.walkable(main.hero),"screen":str(main.ui.screen_id),"modal":main.ui.modal,"app_interrupted":main._app_interrupted,"window_focused":DisplayServer.window_is_focused(),"energy":game.energy}
	if main.fishing!=null:
		var focus: Rect2=main.fishing_frame_bounds()
		var focus_screen := Rect2(canvas*focus.position,focus.size)
		result.fishing=main.fishing.snapshot()
		result.bobber_world=_point(main.bobber)
		result.bobber_screen=_point(canvas*main.bobber)
		result.casting_body_bobber_bounds=_rect(focus_screen)
		result.fishing_bounds_in_band=play.grow(1.0).encloses(focus_screen)
	return result

func _record_frame() -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var path := OUTPUT+str(current_run.id)+"/%05d.png"%capture_count
	var image := root.get_texture().get_image()
	if image.save_png(path)!=OK: current_run.sampling_failures.append("PNG write "+path)
	var snapshot := _snapshot()
	snapshot.frame=capture_count
	current_run.frames.append(snapshot)
	if not snapshot.world_walkable: current_run.sampling_failures.append("Body outside walkable world at "+str(capture_count))
	var origin: Vector2=root.get_canvas_transform().origin
	if origin.distance_to(origin.round())>0.001: current_run.sampling_failures.append("Fractional camera origin at "+str(capture_count))
	var band: Rect2=PixelCamera.play_rect(main.ui.safe_ui_rect(),main.fishing!=null)
	var screen_body: Array=snapshot.body_screen
	if not band.grow(1).encloses(Rect2(screen_body[0],screen_body[1],screen_body[2],screen_body[3])): current_run.sampling_failures.append("Body outside central band at "+str(capture_count))
	if snapshot.has("fishing_bounds_in_band") and not snapshot.fishing_bounds_in_band: current_run.sampling_failures.append("Casting envelope outside central band at "+str(capture_count))
	capture_count+=1
	if main.ui.modal and main.ui.screen_id=="pause" and main._app_interrupted:
		await _recover_external_pause()

func _recover_external_pause() -> void:
	# Preserve the recorded pause. Restore actual native-window focus, then use
	# normal menu input. No lifecycle flag, UI callback or actor position is set.
	if current_run.interruptions.size()>=5:
		_check(false,"Repeated external focus loss prevented this controlled capture")
		return
	var start_ms := Time.get_ticks_msec()
	var position_before: Vector2=main.hero
	var event := {"after_frame":capture_count-1,"reason":"real APPLICATION_FOCUS_OUT checkpoint/pause","position_before":_point(position_before),"simulation_seconds":driver.simulated_seconds,"input_events_before":driver.event_count}
	driver.release_all() # Runtime released actions; synchronize the driver's held set.
	DisplayServer.window_move_to_foreground()
	await driver.settle(8)
	var focused := DisplayServer.window_is_focused()
	var resumed := false
	if focused: resumed=await driver.activate_button("Continuar")
	_check(focused and resumed and not main.ui.modal,"External pause resumed through actual native focus and Continue input")
	_check(main.hero.distance_to(position_before)<0.001,"Focus recovery did not reposition the hero")
	event.merge({"window_focus_restored":focused,"continued_by_keyboard":resumed,"position_after":_point(main.hero),"wall_clock_gap_ms":Time.get_ticks_msec()-start_ms,"input_events_after":driver.event_count,"recording_note":"Pause frame is preserved; simulation does not advance during native focus/menu recovery, so wall-clock gap is not encoded as real-time footage"})
	current_run.interruptions.append(event)

func _step() -> void:
	driver.step()
	capture_accumulator+=driver.dt
	if capture_accumulator+0.0000001>=1.0/30.0:
		capture_accumulator-=1.0/30.0
		await _record_frame()

func _advance(seconds: float) -> void:
	for index in ceili(seconds/driver.dt): await _step()

func _walk(target: Vector2, label: String) -> bool:
	var beginning: Vector2=main.hero
	var tolerance: float=maxf(2.2,112.0*driver.dt*0.6)
	var reached := false
	for index in ceili(12.0/driver.dt):
		var offset: Vector2=target-main.hero
		if maxf(absf(offset.x),absf(offset.y))<=tolerance:
			reached=true
			break
		driver.steer(Vector2(signf(offset.x),0) if absf(offset.x)>absf(offset.y) else Vector2(0,signf(offset.y)))
		await _step()
		if main.ui.modal: break
	driver.release_all()
	current_run.waypoints.append({"label":label,"from":_point(beginning),"target":_point(target),"end":_point(main.hero),"tolerance_per_axis":tolerance,"reached":reached,"frame":capture_count})
	_check(reached,str(current_run.id)+": reached "+label)
	return reached

func _still(label: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var path := OUTPUT+label+".png"
	var image := root.get_texture().get_image()
	_check(image.save_png(path)==OK,"Saved "+label)
	stills.append({"file":label+".png","logical_image_size":_point(image.get_size()),"sha256":FileAccess.get_sha256(path),"state":_snapshot()})

func _pressure(label: String, direction: Vector2, seconds: float = 1.0) -> void:
	var start: Vector2=main.hero
	driver.steer(direction)
	await _advance(seconds)
	var contact: Vector2=main.hero
	await _advance(0.4)
	driver.release_all()
	_check(contact.distance_to(main.hero)<0.05,str(current_run.id)+": sustained pressure blocked at "+label)
	_check(main.world.walkable(main.hero) and not main.world.walkable(main.hero+direction*12),str(current_run.id)+": wall stops body at "+label)
	current_run.pressure_probes.append({"label":label,"from":_point(start),"contact":_point(contact),"end":_point(main.hero),"direction":_point(direction),"seconds":seconds+0.4})
	if int(current_run.simulation_updates_per_second)==60: await _still("movement60_"+label)

func _movement(rate: int) -> void:
	var id := "movement_%d"%rate
	await _fixture(id,"farm",Vector2(252,306),rate)
	_start_run(id,rate)
	await _advance(0.25)
	await _pressure("house_south_wall",Vector2.UP)
	for entry: Array in [[Vector2(166,306),"house_left"],[Vector2(166,226),"house_edge"],[Vector2(252,226),"behind_house"],[Vector2(330,226),"house_right"],[Vector2(330,306),"house_front"],[Vector2(496,306),"workshop_south_approach"],[Vector2(418,306),"workshop_left"],[Vector2(418,226),"workshop_edge"],[Vector2(496,226),"behind_workshop"],[Vector2(580,226),"workshop_right"],[Vector2(580,306),"workshop_front"],[Vector2(674,306),"tree_approach"],[Vector2(674,150),"tree_left"],[Vector2(730,150),"behind_canopy"],[Vector2(770,150),"tree_right"],[Vector2(770,194),"tree_front"],[Vector2(650,194),"tree_leave"],[Vector2(650,352),"arch_approach"],[Vector2(537,352),"arch_north"],[Vector2(537,490),"arch_south"],[Vector2(537,352),"arch_return"],[Vector2(696,352),"shore_south"],[Vector2(696,268),"shore_approach"]]:
		if not await _walk(entry[0],entry[1]): break
		if entry[1] in ["behind_house","behind_canopy","arch_south"]:
			await _advance(0.12)
			if rate==60: await _still("movement60_"+str(entry[1]))
			if entry[1]=="behind_house": _check(float(_snapshot().occlusion_alpha.house)<=0.29,id+": roof reveals hero")
			if entry[1]=="behind_canopy": _check(float(_snapshot().occlusion_alpha.tree)<=0.29,id+": canopy reveals hero")
		if entry[1] in ["behind_house","behind_workshop"]:
			await _pressure("house_north_wall" if entry[1]=="behind_house" else "workshop_north_wall",Vector2.DOWN)
			if not await _walk(entry[0],str(entry[1])+"_leave_wall"): break
		if entry[1]=="workshop_south_approach":
			await _pressure("workshop_south_wall",Vector2.UP)
			if not await _walk(entry[0],"workshop_south_leave_wall"): break
	var pressure_start: Vector2=main.hero
	driver.press_key(KEY_D)
	await _advance(1.5)
	var contact: Vector2=main.hero
	await _advance(0.5)
	driver.release_key(KEY_D)
	_check(contact.distance_to(main.hero)<0.05,id+": continued shore pressure remains blocked")
	_check(main.world.walkable(main.hero) and not main.world.walkable(main.hero+Vector2(20,0)),id+": valid land body with blocked water ahead")
	current_run.shore_pressure={"from":_point(pressure_start),"contact":_point(contact),"end":_point(main.hero),"seconds":2.0,"direction":"right"}
	if rate==60: await _still("movement60_shore_pressure")
	await _advance(0.25)
	_finish_run()

func _finish_run() -> void:
	current_run.captured_frames=capture_count
	current_run.simulated_seconds=driver.simulated_seconds
	current_run.input_events=driver.event_count
	current_run.input_failures=driver.failures.duplicate()
	_check(driver.failures.is_empty(),str(current_run.id)+": input driver reported no delivery/route failures")
	_check(current_run.sampling_failures.is_empty(),str(current_run.id)+": camera/body/cast raster sampling invariants")
	runs.append(current_run)
	print("VISUAL_RUN ",current_run.id," updates=",driver.frame_count," frames=",capture_count," errors=",current_run.sampling_failures.size())

func _touch_use(pressed: bool) -> void:
	if pressed: active_touch=main.touch_controls.get_global_transform_with_canvas()*main.touch_controls.control_rect("use_tool").get_center()
	var event := InputEventScreenTouch.new()
	event.index=77
	event.position=active_touch
	event.pressed=pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	touch_events+=1
	await driver.settle(2)
	if not pressed: active_touch=Vector2.INF

func _fishing() -> void:
	await _fixture("fishing60","lake",Vector2(696,268),60)
	_start_run("fishing_60",60)
	# Direction is established by real movement; it may stop against the bank.
	driver.press_key(KEY_D)
	await _advance(0.1)
	driver.release_key(KEY_D)
	var energy_before: float=game.energy
	await _touch_use(true)
	_check(main.fishing!=null,"Real touch Usar starts fishing")
	var energy_after_cast: float=game.energy
	_check(is_equal_approx(energy_before-energy_after_cast,3.0),"Fishing charged one cast before passive regeneration")
	if main.fishing!=null:
		var session: RefCounted=main.fishing
		await _advance(0.2)
		await _still("fishing_casting")
		await _touch_use(false)
		await _advance(0.4)
		await _still("fishing_waiting")
		for index in 900:
			if main.fishing==null or str(main.fishing.state)=="bite": break
			await _step()
		_check(main.fishing!=null and str(session.state)=="bite","Natural fishing timeline reaches submerged bite")
		if main.fishing!=null:
			await _still("fishing_bite")
			await _touch_use(true)
			await _touch_use(false)
			await _advance(0.25)
		_check(str(session.result_reason)=="caught","Fresh Usar after release catches only at actual bite")
		current_run.fishing_result=session.snapshot()
		current_run.energy={"before_cast":energy_before,"immediately_after_cast":energy_after_cast,"after_catch":game.energy,"note":"Game.tick passively regenerates energy after action_rest0.7s; cast cost measured before simulated time advances"}
		session=null
	else:
		await _touch_use(false)
	await _still("fishing_result")
	_finish_run()

func _window_proof() -> void:
	for pixels: Vector2i in [Vector2i(960,540),Vector2i(1440,810),Vector2i(1920,1080)]:
		root.size=pixels
		await driver.settle(6)
		main._refresh_touch_layout()
		main._process(0.0)
		await driver.settle(4)
		await RenderingServer.frame_post_draw
		var actual := DisplayServer.window_get_size()
		var logical := root.get_texture().get_size()
		var final: Transform2D=root.get_final_transform()
		var ui_screen: Transform2D=main.touch_controls.get_screen_transform()
		var display_mapping: Variant=main.touch_controls.local_to_display_transform()
		# CanvasLayer screen transform may omit presentation stretch. The final
		# viewport transform is the actual integer-scaled presentation transform.
		var factor := final.get_scale()
		var bars := (Vector2(actual)-Vector2(logical)*factor)*0.5
		var path := OUTPUT+"window_%d_logical.png"%pixels.x
		var image := root.get_texture().get_image()
		_check(image.save_png(path)==OK,"Saved logical frame for window "+str(pixels.x))
		_check(logical==Vector2(960,540),"Logical viewport remains960x540 at window "+str(pixels.x))
		_check(absf(factor.x-roundf(factor.x))<0.001 and absf(factor.y-roundf(factor.y))<0.001,"Physical presentation factor is integer at window "+str(pixels.x))
		_check(display_mapping is Transform2D,"Native window exposes real touch/display mapping at "+str(pixels.x))
		windows.append({"requested_window":_point(pixels),"actual_window":_point(actual),"logical_texture":_point(logical),"window_position":_point(DisplayServer.window_get_position()),"content_scale_mode":root.content_scale_mode,"content_scale_stretch":root.content_scale_stretch,"content_scale_factor":root.content_scale_factor,"final_transform":_transform(final),"touch_screen_transform":_transform(ui_screen),"touch_display_transform":_transform(display_mapping) if display_mapping is Transform2D else [],"screen_scale":_point(factor),"letterbox_per_side_calculated":_point(bars),"file":path.get_file(),"sha256":FileAccess.get_sha256(path),"proof_limit":"PNG is original logical render target, not a physical desktop screenshot; actual window and presentation transforms measure integer scaling/bars; safe insets remain an explicit logical fixture"})

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("GPU required. Use --check-only for the pre-capture parse gate.")
		quit(1)
		return
	source_before=_hashes()
	root.size=Vector2i(960,540)
	focus_observer=FocusObserver.new()
	root.add_child(focus_observer)
	# Do not override production stretch mode/factor; inspect their actual result.
	game=root.get_node("Game")
	directory="user://e1_visual_space_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	var preferences := ConfigFile.new()
	preferences.set_value("preferences","touch_controls","on")
	preferences.set_value("preferences","music",0.0)
	preferences.set_value("preferences","sfx",0.0)
	preferences.save(directory+"/preferences.cfg")
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Production title starts new story through Tab/Enter")
	_check(await driver.activate_button("Abrir a porta"),"Production prologue reaches world through Tab/Enter")
	# A focus interruption invalidates that route, not other completed runs.
	# Retry the affected fixture only; preserve earlier raw reports separately.
	var only_60 := "--only-60" in OS.get_cmdline_user_args()
	var rates: Array[int]=[30,60,144]
	if only_60: rates.assign([60])
	for rate: int in rates: await _movement(rate)
	if not only_60:
		await _fishing()
		await _window_proof()
	driver.release_all()
	main.touch_controls.release_all("visual_space_teardown")
	main.cancel_fishing()
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	_check(bool(teardown.released),"Scene/audio released cleanly")
	var source_after := _hashes()
	_check(source_before==source_after,"Runtime/pilot sources remained unchanged during capture")
	var report := {"scope":"Real Main/controller/camera/HUD/touch with explicit isolated replacement scenery and rate/fishing fixtures; no human discovery, NPC routine, full campaign, export or physical mobile claim","capture_fps":30,"update_rates":[30,60,144],"rate_note":"Fixed simulation updates, not measured rendering performance;144Hz samples alternate4/5updates per captured frame","checks":checks,"failures":failures,"fixtures":fixtures,"runs":runs,"stills":stills,"window_proof":windows,"touch_events":touch_events,"focus_notifications":focus_observer.events,"source_before":source_before,"source_after":source_after,"teardown":teardown,"personal_save_accessed":false,"gpu":RenderingServer.get_video_adapter_name(),"captured_at_utc":Time.get_datetime_string_from_system(true)}
	report.update_rates=rates
	report.only_60_retry=only_60
	var output := FileAccess.open(OUTPUT+("retry_60.json" if only_60 else "manifest.json"),FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"  ")+"\n")
	output.close()
	driver=null
	game.save_override=""
	# Only this unique test directory is removed; never the player's save path.
	for name: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+name)
	DirAccess.remove_absolute(directory)
	print("VISUAL_SPACE checks=",checks," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)
