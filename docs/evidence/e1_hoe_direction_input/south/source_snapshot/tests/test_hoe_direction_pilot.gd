extends SceneTree
## S/N adaptation of the independently reviewed E input harness. New S/N
## output is a technical pilot, pending independent artistic review. The production
## animation manifest is never changed; mineral startup follows the normal path.
const Motion=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const ActorMotion=preload("res://scripts/actor_motion_catalog.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
var fixture_path:=""
var output_path:=""
var view:="south"
var motion_direction:="down"
var vector:=Vector2.DOWN
var game: Node
var main: Node
var driver: RefCounted
var directory: String
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var runs: Array[Dictionary]=[]
var current_run: Dictionary={}
var capture:=false
var capture_accumulator:=0.0
var frame_index:=0
var before: Dictionary={}
var body_scale_errors: Array[String]=[]

func _initialize() -> void: _run.call_deferred()
func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [fixture_path,Motion.MANIFEST_PATH,"res://scripts/main.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://scripts/art_library.gd","res://scripts/action_definitions.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/actor_motion_catalog.gd",ActorMotion.MANIFEST_PATH,ActorMotion.ACTIONS_PATH,ActorMotion.REFINEMENTS_PATH,"res://project.godot","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://tests/test_hoe_direction_pilot.gd"]: result[path]=FileAccess.get_sha256(path)
	for path: String in Motion.paths("hero"): result[path]=FileAccess.get_sha256(path)
	var idle:=ActorMotion.sample("hero","idle",motion_direction,0)
	if not idle.is_empty(): result[str(idle.path)]=FileAccess.get_sha256(str(idle.path))
	return result

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--view="): view=argument.trim_prefix("--view=")
	if view not in ["south","north"]: push_error("Known S/N view required");quit(1);return
	motion_direction="up" if view=="north" else "down"
	vector=Vector2.UP if view=="north" else Vector2.DOWN
	fixture_path="res://assets/art/action_v5/hoe_south_north/"+view+"/cycle_01/fixture.json"
	output_path="res://docs/evidence/e1_hoe_direction_input/"+view+"/"
	capture="--capture" in OS.get_cmdline_user_args()
	if capture and DisplayServer.get_name()=="headless": push_error("Capture needs graphical backend"); quit(1); return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	Motion.reload()
	_check(not Motion.has_clip("hero","hoe",motion_direction),"Production has no directional clip before candidate injection")
	Motion._manifest=JSON.parse_string(FileAccess.get_file_as_string(fixture_path))
	Motion._loaded=true
	before=_hashes()
	_check(Motion.has_clip("hero","hoe",motion_direction),"Directional candidate exists only in test memory")
	for tier: int in [1,2,3]:
		_check(Motion.equipment("hoe",tier,view).is_empty(),"Unproduced equipment tier remains explicitly absent: %d"%tier)
		var pose:=Renderer.prepare(Motion.sample("hero","hoe",motion_direction,0.5),Motion.equipment("hoe",tier,view),Vector2(600,600))
		_check(not pose.valid and pose.reason_code=="unavailable_pose","Missing tier cannot silently recover starter artwork")
	for rate: int in [30,60,144]:
		await _start_rate(rate)
		if not failures.is_empty(): break
		await _normal()
		await _frozen_intent()
		await _pause_resume()
		await _cancel_to_title()
		await _finish_rate()
		if not failures.is_empty(): break
	var after:=_hashes()
	_check(before==after,"Candidate/runtime/production manifest remain frozen through the round")
	_check(body_scale_errors.is_empty(),"Every sampled active pose preserves rigid scale and valid composition")
	Motion.reload()
	_check(not Motion.has_clip("hero","hoe",motion_direction),"Candidate does not remain published after test-memory restore")
	var report: Dictionary={"checks":checks,"failures":failures,"capture":capture,"runs":runs,"observations":observations,"body_scale_errors":body_scale_errors,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"personal_save_accessed":false,"scope":"S/N starter candidate, derived input harness; independent review pending installed only in SemanticMotion test memory. Real Main with normal mineral startup, title/prologue and keyboard InputEvents, original farm/canter area; one actual new-game spawn per rate and all subsequent displacement through normal movement. Clock fixture08:00. Thirty/sixty/144 simulation updates, graphical capture30fps when requested. Successful/contact, slot/tier-change adversary, pause/resume and normal pause-to-title cancellation. Tier3 is an explicit state adversary after tier0 capture, never a claim of tier3 gesture artwork; tiers1-3 remain absent. No publication or S/N approval is performed by this script."}
	DirAccess.make_dir_recursive_absolute(output_path)
	var file:=FileAccess.open(output_path+("gpu_result.json" if capture else "logic_result.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	print("%s: %d directional hoe Main/input checks; %d runs; %d failures; capture=%s"%["PASS" if failures.is_empty() else "FAIL",checks,runs.size(),failures.size(),str(capture)])
	quit(0 if failures.is_empty() else 1)

func _start_rate(rate: int) -> void:
	directory="user://hoe_direction_input_%d_%d_%d"%[OS.get_process_id(),rate,Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	main.semantic_motion_preview=true
	_check(not main.mineral_profile_fixture,"Mineral startup follows the production path")
	root.add_child(main)
	main.set_process(false)
	driver=Driver.new(main,1.0/rate)
	if capture:
		DisplayServer.window_move_to_foreground()
		await driver.settle(8)
	_check(await driver.activate_button("Nova história"),"Rate%d starts from title through input"%rate)
	_check(await driver.activate_button("Abrir a porta"),"Rate%d leaves prologue through input"%rate)
	main.music.set_volume(0)
	game.minutes=480.0 # Explicit daytime visibility fixture, not elapsed progression.
	current_run={"rate":rate,"capture_fps":30,"frames":[],"contacts":[],"cases":[],"interruptions":[],"actual_spawn":str(main.hero),"position_policy":"No actor assignment; new-game arrival and keyboard movement only","clock_fixture":"08:00 after prologue"}
	capture_accumulator=0
	frame_index=0
	if capture: DirAccess.make_dir_recursive_absolute(output_path+str(rate)+"/frames")
	_check(main.started and not main.ui.modal,"Rate%d reaches real farm gameplay"%rate)

func _finish_rate() -> void:
	for error: String in driver.failures: _check(false,"Input driver: "+error)
	_check(main.semantic_render_errors.is_empty(),"Selected candidate never fails drawing or falls back silently")
	current_run.events=driver.event_count
	current_run.updates=driver.frame_count
	current_run.simulated_seconds=driver.simulated_seconds
	current_run.trace=driver.trace
	driver.release_all()
	driver.main=null
	driver.tree=null
	driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	_check(teardown.released,"Rate scene/audio releases")
	current_run.teardown=teardown
	runs.append(current_run)
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)

func _recover_focus() -> void:
	if not capture or not (main.ui.modal and main.ui.screen_id=="pause" and main._app_interrupted): return
	var position: Vector2=main.hero
	var timer: float=main.tool_action_timer
	var start:=Time.get_ticks_msec()
	driver.release_all()
	DisplayServer.window_move_to_foreground()
	await driver.settle(8)
	var resumed:=false
	if DisplayServer.window_is_focused(): resumed=await driver.activate_button("Continuar")
	_check(resumed and not main.ui.modal,"External focus pause resumes through normal menu input")
	_check(main.hero==position and main.tool_action_timer==timer,"Focus recovery neither snaps actor nor advances tool clock")
	current_run.interruptions.append({"frame":frame_index,"position":str(position),"timer":timer,"gap_ms":Time.get_ticks_msec()-start,"resumed":resumed})

func _pose() -> Dictionary:
	if main.tool_action_timer<=0: return {}
	var motion: Dictionary=main.motion_snapshot()
	var sample:=Motion.sample("hero",str(motion.equipment_kind),str(motion.direction),float(motion.phase))
	var equipment:=Motion.equipment(str(motion.equipment_kind),int(motion.equipment_tier),view)
	var pose:=Renderer.prepare(sample,equipment,main.hero)
	if not pose.valid:
		body_scale_errors.append(str(current_run.rate)+":"+str(sample.get("frame",-1))+":"+str(pose.reason_code))
		return pose
	if not is_equal_approx(float(pose.scale),47.0/56.0): body_scale_errors.append("nonuniform body/tool scale")
	pose.sample_frame=sample.frame
	pose.contact_frame=sample.contact_frame
	pose.phase=motion.phase
	pose.tier=motion.equipment_tier
	pose.family=motion.equipment_kind
	return pose

func _step() -> void:
	await _recover_focus()
	driver.step()
	_pose()
	if not capture: return
	capture_accumulator+=driver.dt
	if capture_accumulator+0.000001<1.0/30.0: return
	# With the epsilon comparison a value a few ulps below the period is due.
	# fmod would keep that almost-full value and emit an extra frame next tick.
	capture_accumulator=maxf(0.0,capture_accumulator-1.0/30.0)
	await _record_frame()

func _advance(seconds: float) -> void:
	for index: int in ceili(seconds/driver.dt): await _step()
	await driver.settle(2)

func _record_frame() -> void:
	if not current_run.frames.is_empty():
		var interval: float=driver.simulated_seconds-float(current_run.frames.back().time)
		var minimum_steps:=floori((1.0/30.0)/driver.dt+0.000001)
		_check(interval+0.000001>=minimum_steps*driver.dt,"Capture clock never emits an extra frame before the30fps sampling interval")
	await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	var path:=output_path+str(current_run.rate)+"/frames/%05d.png"%frame_index
	_check(image.save_png(path)==OK,"Capture E input frame")
	var pose:=_pose()
	current_run.frames.append({"frame":frame_index,"time":driver.simulated_seconds,"hero":str(main.hero),"facing":str(main.facing),"timer":main.tool_action_timer,"motion":main.motion_snapshot(),"pose":pose,"canvas_origin":str(root.get_canvas_transform().origin),"screen":main.ui.screen_id,"modal":main.ui.modal,"focused":DisplayServer.window_is_focused(),"walkable":main.world.walkable(main.hero)})
	frame_index+=1
	await _recover_focus()

func _approach(point: Vector2) -> void:
	if view=="north":point.y+=32 # Keep all four work points inside the real canter.
	_check(await driver.walk_to(point),"Actor walks to canter without assignment: "+str(point))
	driver.steer(vector)
	await _step()
	driver.release_all()
	await _advance(0.10)
	_check(main.facing.is_equal_approx(vector),"Normal movement establishes authored facing")
	_check(main.world.walkable(main.hero),"Work origin remains body-valid")

func _begin(label: String) -> Dictionary:
	await driver.tap_key(KEY_1)
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary=main.active_work_intent.duplicate(true)
	_check(main.tool_action_timer>0 and intent.get("family","")=="hoe","Normal Use input begins candidate hoe gesture: "+label)
	if intent.is_empty(): return {}
	_check(intent.heading==vector and intent.tier==0,"Candidate stays direction/starter at capture")
	_check(intent.work_point.is_equal_approx(main.hero+vector*25),"Work target is canonical Q25")
	_check(main.is_farm_cell(intent.cell),"Captured Q belongs to a real farm canter")
	_check(not game.plot_status(intent.cell).tilled,"No early soil effect at windup start")
	current_run.cases.append({"label":label,"origin":str(intent.origin),"q":str(intent.work_point),"cell":str(intent.cell),"tier":intent.tier})
	return intent

func _contact(intent: Dictionary, label: String) -> void:
	var elapsed:=0.0
	while main.tool_action_timer>0 and not game.plot_status(intent.cell).tilled and elapsed<0.5:
		await _step()
		elapsed+=driver.dt
	_check(game.plot_status(intent.cell).tilled,"Real contact tills captured soil cell: "+label)
	_check(main.hero==intent.origin,"Contact never moves actor to fit artwork")
	var pose:=_pose()
	_check(pose.get("valid",false),"Actual controller phase composes a valid candidate pose")
	if not pose.get("valid",false): return
	_check(pose.sample_frame==pose.contact_frame,"First actual soil effect selects the authored contact frame")
	_check(float(pose.contact_error)<=2.0 and Vector2(pose.contact_expected).distance_to(intent.work_point)<0.001,"Working edge reaches the same Q25 within2logical pixels")
	_check(float(pose.primary_error)<=2.0 and float(pose.secondary_error)<=2.0,"Both hands remain attached using actual rounded raster placement")
	var depths: Array[int]=[]
	for command: Dictionary in pose.commands: depths.append(int(command.depth))
	if view=="north":
		_check(pose.commands.filter(func(command: Dictionary):return command.kind=="equipment").all(func(command: Dictionary):return command.depth<0) and pose.commands.any(func(command: Dictionary):return command.kind=="body" and command.depth==0),"North tool segments stay behind the body without assuming one draw command per view")
	else:
		_check(depths==[-10,0,10,20],"South contact keeps tail/body/working portion/front palms")
	_check(not main.contact_marks.is_empty() and Vector2(main.contact_marks.back().position).is_equal_approx(intent.work_point),"Soil feedback uses the captured Q rather than tile center")
	var pixels: Dictionary={}
	if capture:
		await process_frame
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		var screen_q: Vector2=root.get_canvas_transform()*Vector2(intent.work_point)
		pixels=_steel_pixels(image,screen_q)
		_check(int(pixels.matches)>0,"Rendered steel blade occupies pixels within2px of actual soil Q")
		image.save_png(output_path+str(current_run.rate)+"/contact_"+label+".png")
	current_run.contacts.append({"label":label,"intent":intent,"pose":pose,"rendered_steel":pixels,"tool_timer":main.tool_action_timer,"energy":game.energy})
	observations.append({"kind":"real_contact","rate":current_run.rate,"label":label,"frame":pose.sample_frame,"contact_error":pose.contact_error,"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"origin":str(main.hero),"q":str(intent.work_point)})

func _steel_pixels(image: Image, screen_q: Vector2) -> Dictionary:
	var source:=Image.new()
	var equipment:=Motion.equipment("hoe",0,view)
	source.load_png_from_buffer(FileAccess.get_file_as_bytes(str(equipment.path)))
	var palette: Dictionary={}
	for y: int in source.get_height():
		for x: int in source.get_width():
			var color:=source.get_pixel(x,y)
			if color.a>0.95 and color.r>0.2 and color.b>0.2 and color.b>=color.r*0.9: palette[color.to_html(false)]=true
	var found: Array[Dictionary]=[]
	var center:=Vector2i(screen_q.round())
	for y: int in range(center.y-2,center.y+3):
		for x: int in range(center.x-2,center.x+3):
			if Vector2(x,y).distance_to(screen_q)>2.0: continue
			if palette.has(image.get_pixel(x,y).to_html(false)): found.append({"point":[x,y],"rgb":image.get_pixel(x,y).to_html(false)})
	return {"screen_q":str(screen_q),"matches":found.size(),"pixels":found,"scope":"Exact steel-palette matches in actual logical capture within2px radius of Q; not an anatomy approval by pixel count"}

func _normal() -> void:
	await _approach(Vector2(624,656))
	var intent: Dictionary=await _begin("normal")
	if intent.is_empty(): return
	await _contact(intent,"normal")
	await _advance(0.25)
	_check(main.tool_action_timer==0 and main.active_work_intent.is_empty(),"Normal recovery clears captured pose/intent")
	_check(is_equal_approx(game.energy,97.0),"One successful soil contact charges once")

func _frozen_intent() -> void:
	await _approach(Vector2(624,624))
	var intent: Dictionary=await _begin("frozen")
	if intent.is_empty(): return
	await _advance(0.08)
	await driver.tap_key(KEY_4)
	game.equipment=3 # Explicit post-capture adversary, no earned upgrade/art claim.
	driver.steer(-vector)
	await _contact(intent,"frozen")
	_check(main.active_work_intent==intent and main.action_equipment_tier==0,"Slot/tier/movement cannot rewrite captured direction/starter intent")
	var pose:=_pose()
	_check(pose.get("tier",-1)==0 and pose.get("family","")=="hoe","Controller still draws original starter hoe after slot/tier change")
	driver.release_all()
	await _advance(0.25)
	game.equipment=0

func _pause_resume() -> void:
	await _approach(Vector2(624,592))
	var intent: Dictionary=await _begin("pause")
	if intent.is_empty(): return
	await _advance(0.08)
	await driver.tap_key(KEY_ESCAPE)
	var timer: float=main.tool_action_timer
	var phase: float=main.motion_snapshot().phase
	await _advance(0.3)
	_check(main.ui.modal and main.tool_action_timer==timer and main.motion_snapshot().phase==phase,"Pause freezes candidate body/tool clock together")
	_check(not game.plot_status(intent.cell).tilled,"Paused windup cannot commit soil effect")
	_check(await driver.activate_button("Continuar"),"Pause resumes through real menu input")
	await _contact(intent,"pause")
	await _advance(0.25)

func _cancel_to_title() -> void:
	await _approach(Vector2(560,592))
	var intent: Dictionary=await _begin("cancel")
	if intent.is_empty(): return
	await _advance(0.08)
	var energy: float=game.energy
	await driver.tap_key(KEY_ESCAPE)
	_check(await driver.activate_button("Menu principal"),"Cancellation travels through normal pause-to-title input")
	await _advance(0.5)
	_check(not main.started and main.tool_action_timer==0 and main.active_work_intent.is_empty(),"Title cancels pending candidate action")
	_check(not game.plot_status(intent.cell).tilled and game.energy==energy,"Cancelled windup cannot apply or charge later")
