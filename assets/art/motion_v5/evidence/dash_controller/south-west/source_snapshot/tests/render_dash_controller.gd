extends SceneTree
## E art pilot in the real controller. The candidate is injected only in memory.
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Motion=preload("res://scripts/actor_motion_catalog.gd")
const Props=preload("res://scripts/visual_prop_catalog.gd")
const CANDIDATE="res://assets/art/motion_v5/dash_east/candidate_controller.json"
const OUT="res://assets/art/motion_v5/evidence/dash_controller/"
var main: Node
var game: Node
var driver: RefCounted
var checks:=0
var failures: Array[String]=[]
var runs: Array[Dictionary]=[]
var current: Dictionary={}
var accumulator:=0.0
var frame_index:=0
var before: Dictionary={}
var candidate_source: String=CANDIDATE
var output_directory: String=OUT
var review_direction:="right"
var vector:=Vector2.RIGHT

func _initialize() -> void: _run.call_deferred()
func _check(value: bool,message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [candidate_source,"res://scripts/main.gd","res://scripts/world.gd","res://scripts/actor_motion_catalog.gd","res://scripts/art_library.gd","res://scripts/pixel_camera.gd","res://scripts/production_kit_catalog.gd",Motion.MANIFEST_PATH,Motion.REFINEMENTS_PATH,"res://tests/render_dash_controller.gd","res://tests/real_input_driver.gd"]:
		result[path]=FileAccess.get_sha256(path)
	for frame: Dictionary in Motion.visual("hero").states.dash[review_direction].frames:
		result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	result["res://scripts/actor_transitions.gd"]=FileAccess.get_sha256("res://scripts/actor_transitions.gd")
	result[str(Props.definition("well").path)]=FileAccess.get_sha256(str(Props.definition("well").path))
	return result

func _ground(canvas: CanvasItem) -> void:
	canvas.draw_rect(Rect2(0,0,1280,960),Color("48513d"))
	for y: int in range(0,960,32):
		for x: int in range(0,1280,32):
			if (x/32+y/32)%2==0: canvas.draw_rect(Rect2(x,y,32,32),Color("4b5540"))

func _step() -> void:
	driver.step()
	var motion: Dictionary=main.motion_snapshot()
	var sample:=Motion.sample("hero",str(motion.state),str(motion.direction),float(motion.phase))
	current.samples.append({"time":driver.simulated_seconds,"position":[main.hero.x,main.hero.y],"state":motion.state,"phase":motion.phase,"source_frame":sample.get("frame",-1),"dash_remaining":main.dash_timer,"modal":main.ui.modal,"damage_flash":main.damage_flash_timer})
	_check(main.world.walkable(main.hero),"Dash body stays on the walkable calibration surface")
	_check(main.damage_flash_timer==0,"Dodge without an actual hit has no damage flash")
	accumulator+=driver.dt
	if accumulator+0.0000001<1.0/30.0: return
	accumulator=maxf(0,accumulator-1.0/30.0)
	await process_frame
	await RenderingServer.frame_post_draw
	current.frames.append({"frame":frame_index,"time":driver.simulated_seconds,"position":str(main.hero),"state":motion.state,"phase":motion.phase,"source_frame":sample.get("frame",-1),"focused":DisplayServer.window_is_focused()})
	root.get_texture().get_image().save_png(output_directory+"frames/%05d.png"%frame_index)
	frame_index+=1
	_check(not main._app_interrupted,"Capture focus remains uninterrupted; a failed take must be preserved")

func _advance(seconds: float) -> void:
	for index: int in ceili(seconds/driver.dt): await _step()

func _rate(rate: int) -> void:
	var directory: String="user://dash_art_controller_%d_%d"%[OS.get_process_id(),rate]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver=Driver.new(main,1.0/rate)
	DisplayServer.window_move_to_foreground()
	await driver.settle(8)
	_check(await driver.activate_button("Nova história"),"New story uses title input")
	_check(await driver.activate_button("Abrir a porta"),"Prologue closes by normal input")
	main.music.set_volume(0)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array()
	main.world.bounds=Vector2(1280,960)
	main.enemies.clear(); main.npc_states.clear()
	main.world.set_visual_terrain(_ground,func(_point: Vector2): return false)
	var origin:=Vector2(550,350) if review_direction=="right" else Vector2(640,480)
	if review_direction=="up": origin=Vector2(550,650)
	if review_direction=="down": origin=Vector2(550,350)
	_check(main.world.add_visual_prop("well",Props.definition("well"),origin+vector*350,true).success,"Reviewed well supplies the physical obstacle")
	# One explicit fixture spawn per rate. No later assignment or target fitting.
	main.hero=origin; game.player_pos=main.hero
	main.tool=6; main.update_camera(0,true); main._process(0)
	current={"rate":rate,"samples":[],"frames":[],"bursts":[]}
	accumulator=0
	driver.steer(vector); await _step(); driver.release_all()
	await _advance(0.3)
	for burst: int in range(4):
		var start: Vector2=main.hero
		var energy: float=game.energy
		driver.press_key(KEY_CTRL)
		_check(main.dash_timer>0 and main.motion_snapshot().state=="dash" and main.motion_snapshot().direction==review_direction,"Ctrl immediately starts the committed directional dash")
		driver.release_key(KEY_CTRL)
		if burst==1:
			await _advance(0.075)
			await driver.tap_key(KEY_ESCAPE)
			_check(main.ui.modal and main.ui.screen_id=="pause","Pause interrupts an active dash through input")
			var paused: Vector2=main.hero
			var timer: float=main.dash_timer
			await _advance(0.3)
			_check(main.hero==paused and main.dash_timer==timer,"Pause freezes physical and visual progression")
			_check(await driver.activate_button("Continuar"),"Normal menu resumes the remaining dash")
		await _advance(0.4)
		var distance: float=start.distance_to(main.hero)
		current.bursts.append({"index":burst,"start":str(start),"finish":str(main.hero),"distance":distance,"energy_spent":energy-game.energy})
		_check(main.dash_timer<=0 and main.dash_visual_timer<=0,"Finite dash returns to idle")
		_check(absf(energy-game.energy-9)<0.001,"Each dash charges once")
		if burst<3: _check(absf(distance-main.DASH_SPEED*main.DASH_DURATION)<0.05,"Unblocked committed dash preserves full displacement")
		else: _check(distance<main.DASH_SPEED*main.DASH_DURATION-5,"Well base stops the final burst")
		await _advance(0.35)
	for failure: String in driver.failures: _check(false,"Input: "+failure)
	current.input_events=driver.event_count
	driver.release_all(); driver.main=null; driver.tree=null; driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	_check(teardown.released,"Scene and audio release")
	main=null; current.teardown=teardown; runs.append(current)
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("GPU required"); quit(1); return
	root.size=Vector2i(960,540); root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--candidate="): candidate_source=argument.trim_prefix("--candidate=")
		if argument.begins_with("--output="): output_directory=argument.trim_prefix("--output=")
		if argument.begins_with("--direction="): review_direction=argument.trim_prefix("--direction=")
	var vectors: Dictionary={"right":Vector2.RIGHT,"down_right":Vector2(1,1),"down":Vector2.DOWN,"down_left":Vector2(-1,1),"left":Vector2.LEFT,"up_left":Vector2(-1,-1),"up":Vector2.UP,"up_right":Vector2(1,-1)}
	if not vectors.has(review_direction): push_error("Known direction required"); quit(1); return
	vector=Vector2(vectors[review_direction]).normalized()
	var candidate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(candidate_source))
	Motion.visual("hero").states.dash[review_direction]=candidate.clip.duplicate(true)
	before=_hashes()
	DirAccess.make_dir_recursive_absolute(output_directory+"frames")
	for rate: int in [30,60,144]: await _rate(rate)
	var after:=_hashes()
	_check(before==after,"All watched source bytes stay stable")
	Motion.reload()
	var report: Dictionary={"checks":checks,"failures":failures,"runs":runs,"fps":30,"frames":frame_index,"direction":review_direction,"candidate":candidate,"sources_before":before,"sources_after":after,"personal_save_accessed":false,"scope":"Directional candidate injected only in test memory; Main normal native mineral startup, title/prologue and real synthetic keyboard InputEvents. One fixture spawn per rate, dry32px calibration map and well. Continuous captures of dash, pause/resume and base collision at30/60/144 simulation updates; no art approval, performance/mobile/human-input certification or production publication."}
	var output:=FileAccess.open(output_directory+"result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")+"\n"); output.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d %s dash controller checks, %d frames; independent visual review required"%[checks,review_direction,frame_index])
	quit(0 if failures.is_empty() else 1)
