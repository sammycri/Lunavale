extends SceneTree
## Isolated BL012 tree handoff. Main/controller/camera/occlusion are production;
## the replacement world and sole spawn are declared fixtures, not campaign.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Kit := preload("res://scripts/production_kit_catalog.gd")
const Terrain := preload("res://assets/art/pilot_v1/pilot_terrain.gd")
const OUT := "res://assets/art/kit_v1/evidence/tree_contact/"
var game: Node
var main: Node
var driver: RefCounted
var directory := ""
var checks := 0
var failures: Array[String]=[]
var frames: Array[Dictionary]=[]
var stills: Array[Dictionary]=[]
var waypoints: Array[Dictionary]=[]
var interruptions: Array[Dictionary]=[]
var frame_index:=0
var step_index:=0
var before: Dictionary={}

func _initialize() -> void: _run.call_deferred()
func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://project.godot","res://scripts/main.gd","res://scripts/world.gd","res://scripts/visual_space.gd","res://scripts/pixel_camera.gd","res://scripts/visual_prop_geometry.gd","res://scripts/production_kit_catalog.gd",Kit.PATH,"res://assets/art/kit_v1/sources/tree_mature_01_olive.png","res://assets/art/kit_v1/render_tree_contact.gd","res://tests/real_input_driver.gd"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func _snapshot() -> Dictionary:
	var opacity:=1.0
	for prop: Dictionary in main.world.props:
		if prop.visual_id=="forest_tree": opacity=float(prop.occlusion_alpha)
	return {"frame":frame_index,"seconds":driver.simulated_seconds,"hero":[main.hero.x,main.hero.y],"walkable":main.world.walkable(main.hero),"tree_opacity":opacity,"canvas_origin":str(root.get_canvas_transform().origin),"modal":main.ui.modal,"focused":DisplayServer.window_is_focused()}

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
	interruptions.append({"after_frame":frame_index-1,"gap_ms":Time.get_ticks_msec()-start,"position_before":str(position),"position_after":str(main.hero),"resumed":resumed,"note":"Pause is preserved; wall-clock recovery gap is omitted from fixed-rate simulation film"})

func _step() -> void:
	driver.step()
	step_index+=1
	if step_index%2!=0: return
	await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	_check(image.save_png(OUT+"frames/%05d.png"%frame_index)==OK,"Capture frame "+str(frame_index))
	frames.append(_snapshot())
	frame_index+=1
	await _recover_focus()

func _advance(seconds: float) -> void:
	for index in ceili(seconds*60): await _step()

func _walk(target: Vector2, label: String) -> void:
	var start: Vector2=main.hero
	var reached:=false
	for index in 600:
		var offset: Vector2=target-main.hero
		if maxf(absf(offset.x),absf(offset.y))<2.0: reached=true; break
		driver.steer(Vector2(signf(offset.x),0) if absf(offset.x)>absf(offset.y) else Vector2(0,signf(offset.y)))
		await _step()
		if main.ui.modal: break
	driver.release_all()
	_check(reached,"Reached "+label)
	waypoints.append({"label":label,"start":str(start),"target":str(target),"end":str(main.hero),"reached":reached})

func _still(label: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var path:=OUT+label+".png"
	_check(root.get_texture().get_image().save_png(path)==OK,"Saved "+label)
	stills.append({"file":label+".png","sha256":FileAccess.get_sha256(path),"state":_snapshot()})

func _pressure(direction: Vector2, label: String) -> void:
	driver.steer(direction)
	await _advance(1.0)
	var contact: Vector2=main.hero
	await _advance(0.3)
	driver.release_all()
	_check(contact.distance_to(main.hero)<0.05,"Trunk stops sustained "+label+" pressure")
	_check(main.world.walkable(main.hero) and not main.world.walkable(main.hero+direction*12),"Trunk contact leaves a valid body at "+label)
	await _still(label)

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("Graphical renderer required"); quit(1); return
	before=_hashes()
	root.size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://tree_contact_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	DirAccess.make_dir_recursive_absolute(OUT+"frames")
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Title starts the isolated session")
	_check(await driver.activate_button("Abrir a porta"),"Prologue enters the world through input")
	main.set_region("farm",Vector2(650,214),false)
	main.world.props.clear(); main.world.obstacles.clear(); main.world.resources.clear()
	main.world.bugs.clear(); main.world.portals.clear(); main.world.exits.clear(); main.world.interactions.clear(); main.world.decks.clear()
	main.world.bounds=Vector2(960,540)
	main.enemies.clear()
	for placement: Array in [["house",Vector2(252,284)],["workshop",Vector2(496,284)],["forest_tree",Vector2(730,180)],["arch",Vector2(537,444)],["well",Vector2(282,434)]]:
		var placed: Dictionary=main.world.add_visual_prop(placement[0],Kit.definition(placement[0]),placement[1],true)
		_check(placed.success,"Place "+placement[0]+" with shared native metadata: "+str(placed))
	if not failures.is_empty():
		driver.release_all()
		await Shutdown.shutdown(self,main)
		quit(1)
		return # Never film a physically incomplete candidate as an art handoff.
	_check(main.world.set_visual_terrain(Terrain.draw,Terrain.wet),"Shared ground/water installed")
	main.hero=Vector2(650,214) # sole explicit spawn after replacing the world
	main.touch_controls.configure({"mode":"on","safe_insets":Vector4(40,24,28,20)})
	main._refresh_touch_layout()
	await driver.tap_key(KEY_6)
	await _walk(Vector2(730,214),"front approach")
	await _pressure(Vector2.UP,"trunk_south")
	await _walk(Vector2(675,214),"west contour")
	await _walk(Vector2(675,130),"clear rear route")
	await _walk(Vector2(730,130),"behind canopy")
	_check(float(_snapshot().tree_opacity)<=0.281,"Hero behind canopy is immediately revealed")
	await _still("behind_canopy")
	await _pressure(Vector2.DOWN,"trunk_north")
	await _walk(Vector2(790,166),"east contour")
	await _walk(Vector2(790,188),"dry east contour")
	await _walk(Vector2(730,188),"dry front contour")
	await _walk(Vector2(730,214),"return to front")
	await driver.tap_key(KEY_CTRL)
	await _advance(0.5)
	await _still("dash_recovery")
	driver.release_all()
	_check(driver.failures.is_empty(),"Input driver remained valid")
	_check(frames.all(func(value: Dictionary): return bool(value.walkable)),"Every sampled frame leaves the body on valid ground")
	var after:=_hashes()
	_check(before==after,"Captured runtime/catalog/art hashes remained stable")
	var shutdown: Dictionary=await Shutdown.shutdown(self,main)
	_check(bool(shutdown.released),"Scene/audio released")
	main=null
	var report: Dictionary={"checks":checks,"failures":failures,"scope":"Main/controller/native props/camera/occlusion, isolated replacement world; no NPC/story/performance/human-discovery approval","fixture":{"spawn":[650,214],"position_policy":"One explicit spawn after world replacement; no repositioning during route","map":"Only this instance replaced with five kit props and Terrain010,960x540","safe_insets":[40,24,28,20],"safe_area_note":"Synthetic logical inset, not device notch"},"simulation_hz":60,"capture_fps":30,"captured_frames":frame_index,"frames":frames,"waypoints":waypoints,"stills":stills,"interruptions":interruptions,"input_events":driver.event_count,"sources_before":before,"sources_after":after,"teardown":shutdown,"personal_save_accessed":false}
	var file:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")); file.close()
	game.save_override=""
	for name: String in ["state.json","state.json.bak","state.json.tmp","preferences.cfg"]:
		if FileAccess.file_exists(directory+"/"+name): DirAccess.remove_absolute(directory+"/"+name)
	DirAccess.remove_absolute(directory)
	print(("PASS" if failures.is_empty() else "FAIL")+": tree handoff %d checks, %d frames; independent visual review pending"%[checks,frame_index])
	quit(0 if failures.is_empty() else 1)
