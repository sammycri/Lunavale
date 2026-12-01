extends SceneTree
## One uninterrupted production-controller route. Hero assignment is limited to
## the initial exterior fixture; subsequent placement is exclusively movement or
## the game's own automatic portal transition. No mock menus or collision bypass.
const FPS := 30
const STEP := 8
const OUTPUT := "res://test-results/home_walkthrough_frames"
const MOVE_ACTIONS := ["move_left","move_right","move_up","move_down"]
var main: Node
var game: Node
var directory: String
var frames: Array[Dictionary]=[]
var transitions: Array[Dictionary]=[]
var failures: Array[String]=[]
var phase := "exterior"
var movement_steps := 0
var kitchen_frames := 0
var input_vector := Vector2.ZERO
var previous_region := ""
var previous_feet := Vector2.ZERO

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("GPU capture requires a display"); quit(1); return
	Engine.max_fps=FPS
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://home_walkthrough_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	game.add("turnip",2)
	main.music.set_volume(0)
	main.camera.position_smoothing_enabled=false
	# The only fixture placement. No hero position is assigned after this line.
	main.set_region("farm",Vector2(800,495),false)
	previous_region=main.world.region
	previous_feet=main.hero
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	await _hold(18)
	phase="automatic_entry"
	await _walk_to(Vector2(800,430),"farm","farm_house")
	_check(main.world.region=="farm_house","Exterior threshold enters home without interact/E")
	await _hold(15)
	phase="walk_to_storage"
	await _walk_to(_marker("storage"),"farm_house")
	_send_action("interact")
	phase="real_storage_menu"
	await _hold(21)
	_check(main.ui.screen_id=="storage","Interact at chest opens production storage screen")
	_send_action("pause")
	await _hold(3)
	_check(not main.ui.modal,"Cancel returns from chest to walking")
	phase="walk_to_kitchen"
	await _walk_to(_marker("kitchen"),"farm_house")
	_send_action("interact")
	phase="real_kitchen_menu"
	await _hold(60)
	_check(main.ui.screen_id=="kitchen","Interact at stove opens production recipe screen")
	_check(kitchen_frames==60,"Kitchen remains visible for exactly two seconds")
	_send_action("pause")
	await _hold(3)
	phase="walk_to_exit"
	var portal: Dictionary=main.world.portals[0]
	await _walk_to((portal.trigger as Rect2).get_center(),"farm_house","farm")
	_check(main.world.region=="farm","Walking through threshold returns outside without interact/E")
	phase="exterior_return"
	await _walk_to(Vector2(800,512),"farm")
	await _hold(24)
	_release_movement()
	_check(transitions.size()==2,"Exactly entry and exit transitions occurred")
	_check(frames.size()>=FPS*8 and frames.size()<=FPS*12,"Walkthrough duration is between8 and12seconds")
	main.queue_free()
	await process_frame
	await create_timer(0.1).timeout
	game.save_override=""
	# Only our freshly created test slot is removed. Capture artifacts are retained.
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	var report := FileAccess.open("res://test-results/home_walkthrough.json",FileAccess.WRITE)
	report.store_string(JSON.stringify({"fps":FPS,"size":[960,540],"frame_count":frames.size(),"duration_seconds":float(frames.size())/FPS,"movement_steps":movement_steps,"kitchen_frames":kitchen_frames,"transitions":transitions,"frames":frames,"failures":failures,"scope":"Continuous real main scene; input actions, collision, automatic doors and real storage/kitchen UI. Initial farm spawn is the only fixture placement. No gameplay teleport during route.","player_save":"untouched; isolated test slot removed"},"\t"))
	report.close()
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d GPU frames / %.2fs / %d movement steps / %d automatic portals / %d kitchen frames. Isolated save removed."%[frames.size(),float(frames.size())/FPS,movement_steps,transitions.size(),kitchen_frames])
	quit(0 if failures.is_empty() else 1)

func _walk_to(target: Vector2, region: String, transition_target: String = "") -> void:
	if not failures.is_empty(): return
	var waypoints := _route(target)
	if waypoints.is_empty(): _check(false,"No collision-safe route to "+str(target)); return
	var cursor := 0
	for step: int in range(FPS*5):
		if main.world.region!=region:
			_check(main.world.region==transition_target,"Unexpected map transition while walking")
			_release_movement()
			return
		while cursor<waypoints.size() and main.hero.distance_to(waypoints[cursor])<=2.2: cursor+=1
		if cursor>=waypoints.size():
			_release_movement()
			return
		_press_direction(main.hero.direction_to(waypoints[cursor]))
		await _frame()
	_release_movement()
	_check(false,"Walking timed out in "+phase)

func _route(target: Vector2) -> PackedVector2Array:
	# Most authored service routes have direct clearance. The fallback follows the
	# very same body-sized collision query used by the controller.
	if main.world.has_line_of_sight(main.hero,target): return PackedVector2Array([target])
	var grid := AStarGrid2D.new()
	grid.region=Rect2i(Vector2i.ZERO,Vector2i(main.world.bounds/STEP))
	grid.cell_size=Vector2(STEP,STEP)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for y: int in range(grid.region.size.y):
		for x: int in range(grid.region.size.x):
			grid.set_point_solid(Vector2i(x,y),not main.world.walkable(Vector2(x,y)*STEP))
	var start := Vector2i(roundi(main.hero.x/STEP),roundi(main.hero.y/STEP))
	var end := Vector2i(roundi(target.x/STEP),roundi(target.y/STEP))
	var path := grid.get_point_path(start,end)
	if path.is_empty(): return path
	var simplified := PackedVector2Array()
	var previous: Vector2=main.hero
	var cursor := 1
	while cursor<path.size():
		var furthest := cursor
		while furthest+1<path.size() and main.world.has_line_of_sight(previous,path[furthest+1]): furthest+=1
		simplified.append(path[furthest])
		previous=path[furthest]
		cursor=furthest+1
	if main.world.has_line_of_sight(previous,target): simplified.append(target)
	return simplified

func _marker(id: String) -> Vector2:
	for marker: Dictionary in main.world.interactions:
		if marker.id==id: return marker.pos
	_check(false,"Missing production service marker "+id)
	return main.hero

func _press_direction(direction: Vector2) -> void:
	_release_movement()
	input_vector=direction
	if direction.x<0: Input.action_press("move_left",absf(direction.x))
	if direction.x>0: Input.action_press("move_right",absf(direction.x))
	if direction.y<0: Input.action_press("move_up",absf(direction.y))
	if direction.y>0: Input.action_press("move_down",absf(direction.y))

func _release_movement() -> void:
	for action: String in MOVE_ACTIONS: Input.action_release(action)
	input_vector=Vector2.ZERO

func _send_action(action: String) -> void:
	var event := InputEventAction.new()
	event.action=action
	event.pressed=true
	Input.parse_input_event(event)
	event=InputEventAction.new()
	event.action=action
	event.pressed=false
	Input.parse_input_event(event)

func _hold(count: int) -> void:
	_release_movement()
	for frame: int in range(count): await _frame()

func _frame() -> void:
	if not failures.is_empty(): return
	main._process(1.0/FPS)
	main.camera.force_update_scroll()
	var region: String=main.world.region
	var feet: Vector2=main.hero
	_check(main.world.walkable(feet),"Frame%d: feet remain supported and outside furniture bases"%frames.size())
	if region==previous_region:
		var traveled := feet.distance_to(previous_feet)
		_check(traveled<=float(main.WALK_SPEED)/FPS+0.2,"Frame%d: position changed only through walking"%frames.size())
		if traveled>0.01: movement_steps+=1
	else: transitions.append({"frame":frames.size(),"from":previous_region,"to":region,"phase":phase})
	await process_frame
	await RenderingServer.frame_post_draw
	if phase=="real_kitchen_menu" and main.ui.screen_id=="kitchen": kitchen_frames+=1
	var error:=root.get_texture().get_image().save_png(OUTPUT+"/frame_%04d.png"%frames.size())
	_check(error==OK,"Could not write walkthrough frame")
	frames.append({"frame":frames.size(),"phase":phase,"region":region,"feet":[feet.x,feet.y],"input":[input_vector.x,input_vector.y],"screen":main.ui.screen_id,"motion":main.motion_snapshot().state})
	previous_region=region
	previous_feet=feet

func _check(condition: bool, message: String) -> void:
	if not condition and message not in failures: failures.append(message)
