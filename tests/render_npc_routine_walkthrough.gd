extends SceneTree
## Continuous town capture. Fixtures only set initial world, time and camera.
## Movement and poses come from production main._process(1/30).
const FPS:=30
const FRAME_COUNT:=360
const OUTPUT:="res://test-results/npc_routine_frames"
const REVIEW_IDS: Array[String]=["celia","nilo","bento"]
var game: Node
var main: Node
var directory: String
var failures: Array[String]=[]
var frames: Array=[]
var summaries: Dictionary={}

func _initialize() -> void: _run.call_deferred()

func _fail(message: String) -> void:
	if not failures.has(message): failures.append(message)

func _vector(value: Vector2) -> Array:
	return [value.x,value.y]

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Use the actual graphics driver; this script captures frame_post_draw.")
		quit(1)
		return
	root.size=Vector2i(1440,810)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://npc_walkthrough_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	game.day=1
	game.minutes=720.0
	main.set_region("town",Vector2(800,800),false)
	main.ui.close()
	main.music.set_volume(0.0)
	main.camera.position_smoothing_enabled=false
	# Hero stays south of lunch paths. Only the camera is offset to frame
	# Célia/Nilo/Bento and the normal HUD without the hero stopping residents.
	main.camera.offset=Vector2(0,-255)
	for action: String in ["move_left","move_right","move_up","move_down","run","use_tool","interact"]: Input.action_release(action)
	main._process(0.0)
	main.camera.force_update_scroll()
	var origin: Vector2=main.hero
	var initial_minutes: float=game.minutes
	var initial_progress: Dictionary={"inventory":game.inventory.duplicate(true),"relations":game.relations.duplicate(true),"social_events":game.social_events.duplicate(true),"money":game.money,"quest_index":game.quest_index,"skills":game.skills.duplicate(true)}
	if not main.world.walkable(origin): _fail("Initial hero feet are not walkable")
	for npc: Dictionary in main.available_npcs():
		var at: Vector2=main.npc_position(npc)
		summaries[npc.id]={"name":npc.name,"start":_vector(at),"distance":0.0,"max_frame_displacement":0.0,"moving_frames":0,"idle_frames":0,"walk_to_idle_transitions":0,"feet_walkable":true,"minimum_hero_distance":origin.distance_to(at),"directions":[],"walk_frames":[],"idle_frames_source":[]}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	for index in range(FRAME_COUNT):
		var previous: Dictionary={}
		for npc: Dictionary in main.available_npcs():
			previous[npc.id]={"pos":main.npc_position(npc),"moving":bool(main.npc_states[npc.id].moving)}
		# Frame zero is initial idle; subsequent frames advance one normal step.
		if index>0: main._process(1.0/FPS)
		main.camera.force_update_scroll()
		if main.hero!=origin: _fail("Hero moved during observation")
		if main.world.region!="town" or game.day!=1: _fail("Region or day changed unexpectedly")
		var captured_npcs: Dictionary={}
		for npc: Dictionary in main.available_npcs():
			var state: Dictionary=main.npc_states[npc.id]
			var at: Vector2=state.pos
			var step: float=at.distance_to(previous[npc.id].pos)
			var safe: bool=main.world.walkable(at)
			var moving: bool=state.moving
			var direction: String=main.actor_direction(state.facing)
			var pose:=_render_pose(npc.id,state,direction)
			var summary: Dictionary=summaries[npc.id]
			summary.distance=float(summary.distance)+step
			summary.max_frame_displacement=maxf(float(summary.max_frame_displacement),step)
			summary.minimum_hero_distance=minf(float(summary.minimum_hero_distance),origin.distance_to(at))
			summary.feet_walkable=bool(summary.feet_walkable) and safe
			if moving: summary.moving_frames=int(summary.moving_frames)+1
			else: summary.idle_frames=int(summary.idle_frames)+1
			if previous[npc.id].moving and not moving: summary.walk_to_idle_transitions=int(summary.walk_to_idle_transitions)+1
			if direction not in summary.directions: summary.directions.append(direction)
			var seen_frames: Array=summary.walk_frames if moving else summary.idle_frames_source
			if pose.source not in seen_frames: seen_frames.append(pose.source)
			if not safe: _fail(npc.id+": nonwalkable feet")
			if step>26.0/FPS+0.001: _fail(npc.id+": movement exceeded 26px/s")
			if not moving and (float(state.time)!=0.0 or float(state.distance)!=0.0): _fail(npc.id+": idle retained walking phase")
			if origin.distance_to(at)<=65: _fail(npc.id+": hero fixture interrupted route")
			captured_npcs[npc.id]={"feet":_vector(at),"step":step,"walkable":safe,"moving":moving,"facing":_vector(state.facing),"direction":direction,"phase":pose.phase,"source":pose.source,"routine":state.routine_key,"activity":state.activity,"remaining_waypoints":state.route.size()}
		frames.append({"frame":index,"simulation_seconds":float(index)/FPS,"game_minutes":game.minutes,"npcs":captured_npcs})
		await process_frame
		await RenderingServer.frame_post_draw
		var screenshot:=root.get_texture().get_image()
		if screenshot.save_png(OUTPUT+"/frame_%04d.png"%index)!=OK: _fail("Unable to save GPU frame%d"%index)
		if index in [0,60,120,180,240,300,359]:
			if screenshot.save_png("res://test-results/npc_routine_%03d.png"%index)!=OK: _fail("Unable to save review sample%d"%index)
	for npc: Dictionary in main.available_npcs(): summaries[npc.id].end=_vector(main.npc_position(npc))
	for id: String in REVIEW_IDS:
		if int(summaries[id].moving_frames)==0: _fail(id+": expected lunch route never moved")
	for id: String in ["celia","nilo"]:
		if int(summaries[id].walk_to_idle_transitions)==0: _fail(id+": did not reach an idle during this capture")
	for key: String in initial_progress:
		if game.get(key)!=initial_progress[key]: _fail("Capture modified progress field "+key)
	var metadata: Dictionary={"scope":"Continuous production town scene, normal HUD, actual main._process(1/30), no NPC position/state/animation overrides. Camera offset is the only presentation fixture.","fps":FPS,"frames":FRAME_COUNT,"video_duration_seconds":float(FRAME_COUNT)/FPS,"simulated_duration_seconds":float(FRAME_COUNT-1)/FPS,"size":[1440,810],"logical_viewport":[960,540],"driver":DisplayServer.get_name(),"initial_fixture":{"day":1,"minutes":initial_minutes,"region":"town","hero":_vector(origin),"camera_offset":_vector(main.camera.offset),"inventory":"new_game defaults","quest_index":initial_progress.quest_index},"final_minutes":game.minutes,"expected_minutes":initial_minutes+(FRAME_COUNT-1)*1.35/FPS,"nominal_npc_speed":26,"npc_summaries":summaries,"frames_observed":frames,"failures":failures,"player_save":"Never read or written; unique isolated slot removed after capture."}
	main.queue_free()
	await process_frame
	await process_frame
	game.save_override=""
	for file: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+file)
	DirAccess.remove_absolute(directory)
	var report:=FileAccess.open("res://test-results/npc_routine_walkthrough.json",FileAccess.WRITE)
	report.store_string(JSON.stringify(metadata,"\t"))
	report.close()
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d continuous NPC GPU frames at%d fps; real routes, speed/feet/idle checked, isolated save removed."%[FRAME_COUNT,FPS])
	quit(0 if failures.is_empty() else 1)

func _render_pose(id: String, state: Dictionary, direction: String) -> Dictionary:
	var phase: float=fposmod(float(state.time),1.0) if state.moving else fposmod(float(state.idle_time)/2.5,1.0)
	var sample: Dictionary=main.art.motion_sample(id,"walk" if state.moving else "idle",direction,phase)
	if not sample.is_empty(): return {"phase":phase,"source":str(sample.path)+":"+str(sample.rect)}
	# Read production's fallback selection for the original villagers.
	var catalog: Script=main.art.actor_catalog(id)
	var cardinal:=direction
	if "_" in cardinal: cardinal="up" if state.facing.y<0 else "down"
	var indices: Array=catalog.frame_indices(id,cardinal)
	var frame: int=indices[mini(int(phase*indices.size()),indices.size()-1)] if state.moving else catalog.idle_index(id,cardinal)
	return {"phase":phase,"source":"legacy:"+id+":"+cardinal+":"+str(frame)}
