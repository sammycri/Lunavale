extends SceneTree
## BL011.03 partial controller review for existing idle/walk/run. A distinct
## dash and semantic actions are deliberately outside this capture's verdict.
const Driver:=preload("res://tests/real_input_driver.gd")
const Shutdown:=preload("res://tests/scene_shutdown.gd")
const Catalog:=preload("res://scripts/visual_prop_catalog.gd")
const Motion:=preload("res://scripts/actor_motion_catalog.gd")
const OUT:="res://assets/art/motion_v5/evidence/locomotion_route/"
const DIRECTIONS:=[Vector2.RIGHT,Vector2(0.7071067811865476,0.7071067811865476),Vector2.DOWN,Vector2(-0.7071067811865476,0.7071067811865476),Vector2.LEFT,Vector2(-0.7071067811865476,-0.7071067811865476),Vector2.UP,Vector2(0.7071067811865476,-0.7071067811865476)]
var game: Node
var main: Node
var driver: RefCounted
var directory: String
var checks:=0
var failures: Array[String]=[]
var frames: Array[Dictionary]=[]
var legs: Array[Dictionary]=[]
var interruptions: Array[Dictionary]=[]
var ticks:=0

func _initialize() -> void: _run.call_deferred()

func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://project.godot","res://scripts/main.gd","res://scripts/world.gd","res://scripts/art_library.gd","res://scripts/actor_motion_catalog.gd","res://scripts/pixel_camera.gd","res://scripts/visual_space.gd","res://scripts/resource_geometry.gd","res://scripts/visual_prop_geometry.gd","res://scripts/visual_prop_catalog.gd","res://assets/art/space_v1/manifest.json","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v4/catalog.json","res://tests/real_input_driver.gd","res://tests/render_locomotion_route.gd"]:
		result[path]=FileAccess.get_sha256(path)
	result[str(Catalog.definition("well").path)]=FileAccess.get_sha256(str(Catalog.definition("well").path))
	for state: String in ["idle","walk","run"]:
		for direction: String in Motion.DIRECTIONS:
			for frame: Dictionary in Motion.visual("hero").states[state][direction].frames:
				result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	return result

func _ground(canvas: CanvasItem) -> void:
	# Calibration surface with32px grid, explicitly not production world art.
	canvas.draw_rect(Rect2(0,0,1280,960),Color("48513d"))
	for y: int in range(0,960,32):
		for x: int in range(0,1280,32):
			if (x/32+y/32)%2==0: canvas.draw_rect(Rect2(x,y,32,32),Color("4b5540"))

func _recover_focus() -> void:
	if not (main.ui.modal and main.ui.screen_id=="pause" and main._app_interrupted): return
	var position: Vector2=main.hero
	driver.release_all()
	DisplayServer.window_move_to_foreground()
	await driver.settle(8)
	var resumed: bool=DisplayServer.window_is_focused() and await driver.activate_button("Continuar")
	_check(resumed and main.hero.distance_to(position)<0.001,"External focus pause resumes without repositioning")
	interruptions.append({"frame":frames.size(),"resumed":resumed,"position":str(position),"wall_clock_gap_omitted":true})

func _step() -> void:
	driver.step()
	ticks+=1
	if ticks%2!=0: return
	await process_frame
	await RenderingServer.frame_post_draw
	var index:=frames.size()
	var snapshot: Dictionary=main.motion_snapshot()
	frames.append({"frame":index,"seconds":driver.simulated_seconds,"hero":[main.hero.x,main.hero.y],"state":snapshot.state,"phase":snapshot.phase,"direction":snapshot.direction,"walk_distance":snapshot.walk_distance,"walkable":main.world.walkable(main.hero),"modal":main.ui.modal,"focused":DisplayServer.window_is_focused(),"canvas_origin":str(root.get_canvas_transform().origin)})
	_check(main.world.walkable(main.hero),"Body stays on the walkable surface")
	root.get_texture().get_image().save_png(OUT+"frames/%05d.png"%index)
	await _recover_focus()

func _advance(seconds: float) -> void:
	for step: int in ceili(seconds*60): await _step()

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("GPU required"); quit(1); return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://locomotion_route_%d"%OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Title opens a new isolated story")
	_check(await driver.activate_button("Abrir a porta"),"Prologue closes through normal menu input")
	main.music.set_volume(0)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array()
	main.world.bounds=Vector2(1280,960)
	main.enemies.clear()
	main.npc_states.clear()
	main.world.set_visual_terrain(_ground,func(_point: Vector2): return false)
	var prop: Dictionary=main.world.add_visual_prop("well",Catalog.definition("well"),Vector2(400,350),true)
	_check(prop.success,"Reviewed well base provides the collision fixture")
	# Sole explicit fixture spawn, after replacing geometry. No later assignment.
	main.hero=Vector2(600,350)
	game.player_pos=main.hero
	main.update_camera(0,true)
	main.tool=6
	main._process(0)
	var before:=_hashes()
	DirAccess.make_dir_recursive_absolute(OUT+"frames")
	await _advance(0.5)
	for run: bool in [false,true]:
		for direction: Vector2 in DIRECTIONS:
			var start: Vector2=main.hero
			if run: driver.press_key(KEY_SHIFT)
			driver.steer(direction)
			await _advance(1.0)
			var motion: Dictionary=main.motion_snapshot()
			var distance: float=start.distance_to(main.hero)
			_check(motion.state==("run" if run else "walk"),"Held controls select the intended locomotion state")
			_check(absf(distance-(main.RUN_SPEED if run else main.WALK_SPEED))<0.05,"Movement distance matches its real one-second gait")
			legs.append({"state":motion.state,"direction":motion.direction,"start":str(start),"end":str(main.hero),"distance":distance,"phase":motion.phase,"end_frame":frames.size()-1})
			driver.release_all()
			await _advance(0.2)
			_check(main.motion_snapshot().state=="idle","Released movement returns to neutral idle")
		root.get_texture().get_image().save_png(OUT+("run_end.png" if run else "walk_end.png"))
	var start: Vector2=main.hero
	driver.steer(Vector2.LEFT)
	await _advance(2.4)
	var pressure: Vector2=main.hero
	_check(start.distance_to(pressure)<main.WALK_SPEED*2.4-20,"Well support blocks the route")
	await _advance(0.4)
	_check(main.hero.distance_to(pressure)<0.01 and main.motion_snapshot().state=="idle","Blocked body does not keep walking or advancing its foot cycle")
	driver.release_all()
	root.get_texture().get_image().save_png(OUT+"collision.png")
	driver.steer(Vector2.RIGHT)
	driver.press_key(KEY_SHIFT)
	await _advance(0.3)
	await driver.tap_key(KEY_ESCAPE)
	_check(main.ui.modal and main.ui.screen_id=="pause","Normal pause opens during movement")
	driver.release_all()
	var paused: Vector2=main.hero
	var paused_phase: float=main.motion_snapshot().phase
	await _advance(0.5)
	_check(main.hero==paused and main.motion_snapshot().phase==paused_phase,"Pause freezes body position and animation phase")
	root.get_texture().get_image().save_png(OUT+"pause.png")
	_check(await driver.activate_button("Continuar"),"Normal menu resumes movement review")
	driver.steer(Vector2.RIGHT)
	await _advance(0.5)
	driver.release_all()
	await _advance(0.3)
	var after:=_hashes()
	_check(before==after,"Runtime, art and harness hashes stayed stable")
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	var events: int=driver.event_count
	driver.release_all()
	driver.main=null; driver.tree=null; driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	_check(teardown.released,"Scene and audio are released")
	var report: Dictionary={"scope":"Partial existing idle/walk/run controller evidence through synthetic normal keyboard input; distinct dash and semantic actions remain separate pending gates. Explicit calibration map, no campaign/art-world/performance/mobile-device/human-input certification","checks":checks,"failures":failures,"frames":frames,"legs":legs,"fps":30,"simulation_hz":60,"input_events":events,"fixture":{"spawn":[600,350],"position_policy":"One initial spawn; all subsequent displacement uses real movement input","world":"Dry32px calibration grid, reviewed well at400,350, bounds1280x960; ambient entities/targets removed"},"interruptions":interruptions,"sources_before":before,"sources_after":after,"teardown":teardown,"personal_save_accessed":false}
	var output:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")+"\n")
	output.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d locomotion-route checks, %d frames, %d events; visual review still required"%[checks,frames.size(),events])
	quit(0 if failures.is_empty() else 1)
