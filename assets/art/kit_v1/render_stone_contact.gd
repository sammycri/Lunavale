extends SceneTree
## BL012 native-stone physical pilot. Production Main/input/camera; explicit
## isolated replacement map and one initial spawn. No artwork gesture approval.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Geometry := preload("res://scripts/resource_geometry.gd")
const Approach := preload("res://tests/work_contact_approach.gd")
const Kit := preload("res://scripts/production_kit_catalog.gd")
const Terrain := preload("res://assets/art/pilot_v1/pilot_terrain.gd")
const META := "res://assets/art/kit_v1/geometry/stone_03.json"
const OUT := "res://assets/art/kit_v1/evidence/stone_contact/"
const CENTER := Vector2(650,350)
const SPAWN := Vector2(600,400)
const DIRECTIONS := [Vector2.RIGHT,Vector2(0.7071067811865476,0.7071067811865476),Vector2.DOWN,Vector2(-0.7071067811865476,0.7071067811865476),Vector2.LEFT,Vector2(-0.7071067811865476,-0.7071067811865476),Vector2.UP,Vector2(0.7071067811865476,-0.7071067811865476)]
const NAMES := ["E","SE","S","SW","W","NW","N","NE"]
var game: Node
var main: Node
var driver: RefCounted
var directory := ""
var ore: Dictionary={"id":"pilot:stone03","kind":"stone","pos":CENTER,"hp":9}
var checks:=0
var failures: Array[String]=[]
var frames: Array[Dictionary]=[]
var stills: Array[Dictionary]=[]
var waypoints: Array[Dictionary]=[]
var approaches: Array[Dictionary]=[]
var interruptions: Array[Dictionary]=[]
var frame_index:=0
var before: Dictionary={}

func _initialize() -> void: _run.call_deferred()

func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://project.godot","res://scripts/main.gd","res://scripts/world.gd","res://scripts/resource_geometry.gd","res://scripts/work_intent.gd","res://scripts/visual_space.gd","res://scripts/pixel_camera.gd","res://scripts/production_kit_catalog.gd",Kit.PATH,META,"res://assets/art/kit_v1/sources/stone_authored_03.png","res://assets/art/kit_v1/render_stone_contact.gd","res://tests/work_contact_approach.gd","res://tests/real_input_driver.gd"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func _snapshot() -> Dictionary:
	var preview: Dictionary=main.mining_preview()
	return {"frame":frame_index,"seconds":driver.simulated_seconds,"hero":[main.hero.x,main.hero.y],"heading":[main.facing.x,main.facing.y],"walkable":main.world.walkable(main.hero),"canvas_origin":str(root.get_canvas_transform().origin),"modal":main.ui.modal,"focused":DisplayServer.window_is_focused(),"resource_hp":ore.hp,"removed":game.removed.has(ore.id),"tool_timer":main.tool_action_timer,"preview_id":preview.get("resource_id",""),"active_target_id":main.active_mining_contact.get("resource_id",""),"energy":game.energy}

func _recover_focus() -> void:
	if not (main.ui.modal and main.ui.screen_id=="pause" and main._app_interrupted): return
	var position: Vector2=main.hero
	var start:=Time.get_ticks_msec()
	driver.release_all()
	DisplayServer.window_move_to_foreground()
	await driver.settle(8)
	var resumed:=false
	if DisplayServer.window_is_focused(): resumed=await driver.activate_button("Continuar")
	_check(resumed and not main.ui.modal,"Real focus pause resumes through menu input")
	_check(main.hero.distance_to(position)<0.001,"Focus recovery cannot reposition the actor")
	interruptions.append({"after_frame":frame_index-1,"gap_ms":Time.get_ticks_msec()-start,"position_before":str(position),"position_after":str(main.hero),"resumed":resumed})

func _step() -> void:
	driver.step()
	if driver.frame_count%2!=0: return
	await process_frame
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png(OUT+"frames/%05d.png"%frame_index)==OK,"Capture frame "+str(frame_index))
	var state:=_snapshot()
	frames.append(state)
	_check(bool(state.walkable),"Body remains on valid ground at frame "+str(frame_index))
	frame_index+=1
	await _recover_focus()

func _advance(seconds: float) -> void:
	for index in ceili(seconds*60): await _step()

func _walk(target: Vector2, label: String, tolerance: float = 1.6) -> bool:
	driver._prepare_nav()
	var start: Vector2=main.hero
	var source: Vector2i=driver._grid_near(start)
	var destination: Vector2i=driver._grid_near(target)
	if source.x<0 or destination.x<0:
		_check(false,"Grid anchor unavailable for "+label); return false
	var path: PackedVector2Array=driver.nav.get_point_path(source,destination)
	if path.is_empty(): _check(false,"No collision route for "+label); return false
	path.append(target)
	var reached:=true
	for point: Vector2 in path:
		var count:=0
		while main.hero.distance_to(point)>tolerance:
			count+=1
			if count>160 or main.ui.modal:
				reached=false; break
			driver.steer(point-main.hero)
			await _step()
		if not reached: break
	driver.release_all()
	_check(reached,"Walk to "+label)
	waypoints.append({"label":label,"start":str(start),"target":str(target),"end":str(main.hero),"reached":reached,"planning":"AStar8px plus final point, InputEvent movement only"})
	return reached

func _still(label: String) -> void:
	main.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var path:=OUT+label+".png"
	_check(root.get_texture().get_image().save_png(path)==OK,"Saved "+label)
	stills.append({"file":label+".png","sha256":FileAccess.get_sha256(path),"state":_snapshot()})

func _pressure(direction: Vector2, label: String) -> void:
	driver.steer(direction)
	await _advance(0.6)
	var contact: Vector2=main.hero
	await _advance(0.25)
	driver.release_all()
	_check(contact.distance_to(main.hero)<0.05,"Stone support stops sustained "+label+" pressure")
	_check(main.world.walkable(main.hero) and not main.world.walkable(main.hero+direction*12),"Stone leaves a valid body outside its base at "+label)
	await _still(label)

func _strike(direction: Vector2, label: String) -> void:
	# Native mouse position can override injected event positions on Windows.
	# Face with genuine movement keys, then use Space; no facing assignment or
	# actor repositioning. This extra physical step is part of the filmed route.
	driver.steer(direction)
	await _step()
	driver.release_all()
	var geometry:=Geometry.contact_candidate(ore,main.hero,direction)
	_check(bool(geometry.allowed),"Actual walked origin reaches face for "+label+": "+str(geometry.get("reason_code","")))
	if not geometry.allowed: return
	var hp_before:=int(ore.hp)
	var origin: Vector2=main.hero
	await _still("preview_"+label)
	await driver.tap_key(KEY_SPACE)
	_check(main.tool_action_timer>0 and main.active_mining_contact.get("resource_id","")==ore.id,"Keyboard input captures the declared face for "+label)
	_check(int(ore.hp)==hp_before,"Windup cannot damage early for "+label)
	await _advance(0.19)
	await _still("windup_"+label)
	await _advance(0.05)
	_check(int(ore.hp)==hp_before-1,"Contact applies one damage for "+label)
	_check(main.hero.distance_to(origin)<0.001,"Strike does not move the actor for "+label)
	await _still("contact_"+label)
	approaches.append({"heading":label,"origin":str(origin),"heading_vector":str(direction),"ground_work_point":str(geometry.ground_work_point),"head_center":str(geometry.head_center),"impact_point":str(geometry.impact_point),"hp_before":hp_before,"hp_after":ore.hp,"geometry_revision":geometry.revision})
	await _advance(0.25)

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("Graphical renderer required"); quit(1); return
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(META))
	var configured:=Geometry.configure_profiles({"stone":raw},true)
	_check(bool(configured.valid),"Install explicit native-stone authoring profile before creating Main")
	if not configured.valid: quit(1); return
	before=_hashes()
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://stone_contact_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	DirAccess.make_dir_recursive_absolute(OUT+"frames")
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Title starts isolated session")
	_check(await driver.activate_button("Abrir a porta"),"Prologue closes through input")
	main.set_region("farm",SPAWN,false)
	for key: String in ["props","obstacles","resources","bugs","portals","exits","interactions","decks","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array()
	main.world.bounds=Vector2(960,540)
	main.enemies.clear()
	for placement: Array in [["house",Vector2(252,284)],["workshop",Vector2(496,284)],["forest_tree",Vector2(730,180)],["arch",Vector2(537,444)],["well",Vector2(282,434)]]:
		var result: Dictionary=main.world.add_visual_prop(placement[0],Kit.definition(placement[0]),placement[1],true)
		_check(bool(result.success),"Place native kit prop "+placement[0])
	_check(main.world.set_visual_terrain(Terrain.draw,Terrain.wet),"Shared visible terrain/water adapter")
	main.world.resources.assign([ore])
	main.world.refresh_resource_navigation()
	main.hero=SPAWN # one initial fixture spawn; never assigned during the route
	game.player_pos=SPAWN
	main.music.set_volume(0)
	main.touch_controls.configure({"mode":"off"})
	main._refresh_touch_layout()
	DisplayServer.window_move_to_foreground()
	await driver.tap_key(KEY_4)
	await _advance(0.2)
	await _walk(CENTER+Vector2(0,32),"south approach")
	await _pressure(Vector2.UP,"base_south")
	await _walk(CENTER+Vector2(-45,22),"west contour")
	await _walk(CENTER+Vector2(-45,-45),"rear contour")
	await _walk(CENTER+Vector2(0,-40),"behind stone")
	await _still("behind_stone")
	await _pressure(Vector2.DOWN,"base_north")
	await _walk(CENTER+Vector2(45,-40),"east rear contour")
	await _walk(CENTER+Vector2(45,24),"east front contour")
	var choices:=Approach.candidates(main.world,ore)
	var face_center:=Vector2.ZERO
	var face:=Geometry.surface(ore)
	for point: Vector2 in face: face_center+=point/float(face.size())
	for index: int in DIRECTIONS.size():
		var direction: Vector2=DIRECTIONS[index]
		var selected: Dictionary={}
		var best: float=INF
		for candidate: Dictionary in choices:
			if Vector2(candidate.heading).distance_squared_to(direction)>0.0001: continue
			# Maximise distance from support and choose a broad interior face point;
			# a walked residual must still pass production geometry, never be snapped.
			var value: float=Vector2(candidate.geometry.head_center).distance_squared_to(face_center)
			if value<best: best=value; selected=candidate
		_check(not selected.is_empty(),"Authored face has a valid "+NAMES[index]+" approach")
		if selected.is_empty(): continue
		if not await _walk(Vector2(selected.feet)-direction*(112.0/60.0),"face "+NAMES[index]): continue
		await _strike(direction,NAMES[index])
	if int(ore.hp)==1:
		await _strike(DIRECTIONS.back(),"final_depletion")
	_check(game.removed.has(ore.id),"Final strike depletes the same persistent resource")
	if game.removed.has(ore.id): await _walk(CENTER,"opened support")
	await _still("depleted_passage")
	driver.release_all()
	_check(driver.failures.is_empty(),"Input driver completed without errors")
	var after:=_hashes()
	_check(before==after,"All frozen runtime, source, metadata and harness hashes stayed stable")
	var shutdown: Dictionary=await Shutdown.shutdown(self,main)
	_check(bool(shutdown.released),"Scene and audio released")
	main=null
	var report: Dictionary={"checks":checks,"failures":failures,"scope":"Main native stone collision/sort/face preview and contact through keyboard; explicit replacement map. Legacy pickaxe artwork remains unapproved. No campaign/human-discovery/performance/mobile-device claim.","fixture":{"spawn":str(SPAWN),"resource_position":str(CENTER),"resource_id":ore.id,"starting_hp":9,"durability_note":"Explicit nine-hit stone fixture preserves one object through eight directional contacts and final depletion; no HP refill, actor reposition or earned progression","geometry_mode":"stone03 native; explicit legacy profiles for other unplaced mineral kinds","position_policy":"One initial fixture spawn, every subsequent step uses normal movement input","aim":"Physical movement-key step sets production facing; Space starts the action. No mouse coordinate/facing injection."},"simulation_hz":60,"capture_fps":30,"captured_frames":frame_index,"frames":frames,"waypoints":waypoints,"approaches":approaches,"stills":stills,"interruptions":interruptions,"input_events":driver.event_count,"sources_before":before,"sources_after":after,"teardown":shutdown,"personal_save_accessed":false}
	var output:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")); output.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print(("PASS" if failures.is_empty() else "FAIL")+": stone physical pilot %d checks, %d frames; independent visual review pending"%[checks,frame_index])
	quit(0 if failures.is_empty() else 1)
