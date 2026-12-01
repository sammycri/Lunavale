extends SceneTree
## Isolated art bench: scripted keyboard input, fixed30fps. No campaign/save claims.
const OUTPUT := "res://test-results/direction_walk_frames/"
const EVIDENCE := "res://assets/art/pilot_v1/evidence/"
var scene: Node2D
var frame_count := 0
var held := 0
var failures: Array[String] = []
var visits: Array[Dictionary] = []

func _initialize() -> void: _run.call_deferred()

func _key(key: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode=key
	event.physical_keycode=key
	event.pressed=pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _frame() -> void:
	scene._process(1.0/30.0)
	await process_frame
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png(OUTPUT+"%05d.png"%frame_count)
	if error!=OK: failures.append("Frame write "+str(frame_count))
	frame_count+=1

func _walk(target: Vector2, label: String) -> void:
	var initial: Vector2=scene.hero
	for step in 400:
		var delta: Vector2=target-scene.hero
		if maxf(absf(delta.x),absf(delta.y))<2.1: break
		var next_key := KEY_D if delta.x>0 else KEY_A
		if absf(delta.y)>absf(delta.x): next_key=KEY_S if delta.y>0 else KEY_W
		if held!=next_key:
			if held!=0: _key(held,false)
			_key(next_key,true)
			held=next_key
		var before: Vector2=scene.hero
		await _frame()
		if scene.hero.distance_to(before)<0.01:
			failures.append("Blocked scripted route: "+label)
			break
	if held!=0: _key(held,false)
	held=0
	var remainder: Vector2=scene.hero-target
	var reached: bool=maxf(absf(remainder.x),absf(remainder.y))<2.1
	if not reached: failures.append("Target not reached: "+label)
	visits.append({"label":label,"from":[initial.x,initial.y],"target":[target.x,target.y],"end":[scene.hero.x,scene.hero.y],"reached":reached,"frame":frame_count})
	for wait_frame in 4: await _frame()
	if label in ["roof_back","canopy_back","arch_front","west_shore"]:
		root.get_texture().get_image().save_png(EVIDENCE+label+"_1x.png")

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("GPU display required")
		quit(1)
		return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	scene=load("res://scenes/art_direction_pilot.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.hero=Vector2(252,306) # Sole initial fixture; subsequent movement uses key events/collision.
	for warmup in 4: await process_frame
	await _walk(Vector2(334,306),"well_approach_east")
	await _walk(Vector2(334,454),"well_approach_south")
	await _walk(Vector2(282,454),"well_interaction")
	_key(KEY_E,true)
	await process_frame
	_key(KEY_E,false)
	for interaction_frame in 46: await _frame()
	if scene.well_state!="observed" or scene.well_inspections!=1: failures.append("Well interaction did not complete once")
	root.get_texture().get_image().save_png(EVIDENCE+"well_interaction_1x.png")
	await _walk(Vector2(334,454),"well_leave")
	await _walk(Vector2(334,306),"well_return_north")
	await _walk(Vector2(252,306),"house_approach")
	for entry: Array in [
		[Vector2(166,306),"house_left"],[Vector2(166,244),"roof_edge"],
		[Vector2(254,244),"roof_back"],[Vector2(330,244),"roof_right"],
		[Vector2(330,306),"house_front"],[Vector2(418,306),"workshop_left"],
		[Vector2(418,244),"workshop_edge"],[Vector2(580,244),"workshop_back"],
		[Vector2(580,306),"workshop_front"],[Vector2(674,306),"tree_approach"],
		[Vector2(674,150),"tree_left"],[Vector2(730,150),"canopy_back"],
		[Vector2(770,150),"tree_right"],[Vector2(770,194),"tree_south"],
		[Vector2(650,194),"trunk_front"],[Vector2(650,352),"arch_approach"],
		[Vector2(538,352),"arch_north"],[Vector2(538,490),"arch_front"],
		[Vector2(538,352),"arch_return"],[Vector2(698,352),"shore_approach"],
		[Vector2(698,268),"west_shore"]]:
		await _walk(entry[0],entry[1])
		if not failures.is_empty(): break
	for hold_frame in 15: await _frame()
	var report := {"scope":"Isolated pilot, scripted real keyboard events, no campaign or human playtest; one initial spawn fixture","fps":30,"frames":frame_count,"seconds":frame_count/30.0,"visits":visits,"failures":failures,"manifest_sha256":FileAccess.get_sha256("res://assets/art/pilot_v1/manifest.json"),"scene_sha256":FileAccess.get_sha256("res://assets/art/pilot_v1/pilot_scene.gd")}
	var file := FileAccess.open(EVIDENCE+"walk.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  ")+"\n")
	scene.queue_free()
	for cleanup in 3: await process_frame
	print("DIRECTION_WALK frames=",frame_count," failures=",failures)
	quit(0 if failures.is_empty() else 1)
