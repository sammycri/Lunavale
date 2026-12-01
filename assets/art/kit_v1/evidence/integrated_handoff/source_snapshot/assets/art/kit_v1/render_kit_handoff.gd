extends SceneTree
## BL012.02: normal production startup/catalog plus an explicitly composed test
## map. One spawn; all later movement/actions/menu use the normal input pipeline.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Approach := preload("res://tests/work_contact_approach.gd")
const Geometry := preload("res://scripts/resource_geometry.gd")
const Motion := preload("res://scripts/actor_motion_catalog.gd")
const Kit := preload("res://scripts/production_kit_catalog.gd")
const Terrain := preload("res://assets/art/pilot_v1/pilot_terrain.gd")
const OUT := "res://assets/art/kit_v1/evidence/integrated_handoff/"
const SPAWN := Vector2(600,450)
const PLACEMENTS := [["house",Vector2(252,284)],["workshop",Vector2(496,284)],["forest_tree",Vector2(730,180)],["arch",Vector2(537,444)],["well",Vector2(282,434)]]
const MATERIALS := [["stone",Vector2(640,360),Vector2.RIGHT],["copper",Vector2(700,375),Vector2.DOWN],["iron",Vector2(755,395),Vector2.UP],["crystal",Vector2(805,415),Vector2(0.7071067811865476,-0.7071067811865476)]]
var game: Node
var main: Node
var driver: RefCounted
var directory: String
var before: Dictionary={}
var checks:=0
var failures: Array[String]=[]
var frames: Array[Dictionary]=[]
var waypoints: Array[Dictionary]=[]
var stills: Array[Dictionary]=[]
var interruptions: Array[Dictionary]=[]
var contacts: Array[Dictionary]=[]
var ores: Array[Dictionary]=[]
var frame_index:=0

func _initialize() -> void: _run.call_deferred()
func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	var paths: Array[String]=["res://project.godot","res://scripts/main.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://scripts/resource_geometry.gd","res://scripts/work_intent.gd","res://scripts/visual_space.gd","res://scripts/pixel_camera.gd","res://scripts/visual_prop_catalog.gd","res://scripts/visual_prop_geometry.gd","res://scripts/production_kit_catalog.gd","res://scripts/art_library.gd","res://scripts/actor_motion_catalog.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://tests/real_input_driver.gd","res://tests/work_contact_approach.gd","res://assets/art/kit_v1/render_kit_handoff.gd",Kit.PATH,"res://assets/art/space_v1/manifest.json","res://assets/art/pilot_v1/manifest.json","res://assets/art/pilot_v1/pilot_catalog.gd","res://assets/art/pilot_v1/pilot_terrain.gd"]
	for kind: String in Kit.MINERAL_IDS:
		var loaded:=Kit.mineral_result(kind)
		if loaded.success: paths.append(loaded.path); paths.append(loaded.definition.path)
	for placement: Array in PLACEMENTS: paths.append(str(Kit.definition(placement[0]).path))
	for catalog: String in [Motion.MANIFEST_PATH,Motion.ACTIONS_PATH,Motion.REFINEMENTS_PATH]: paths.append(catalog)
	for state: String in ["idle","walk"]:
		for clip: Dictionary in Motion.visual("hero").states.get(state,{}).values():
			for frame: Dictionary in clip.get("frames",[]): paths.append(str(frame.get("path",clip.get("path",""))))
	for path: String in paths: result[path]=FileAccess.get_sha256(path)
	return result

func _snapshot() -> Dictionary:
	var opacity: Dictionary={}
	for prop: Dictionary in main.world.props: opacity[str(prop.visual_id)]=float(prop.get("occlusion_alpha",1))
	var hp: Dictionary={}
	for ore: Dictionary in ores: hp[str(ore.kind)]=int(ore.hp)
	return {"frame":frame_index,"seconds":driver.simulated_seconds,"hero":[main.hero.x,main.hero.y],"walkable":main.world.walkable(main.hero),"canvas_origin":str(root.get_canvas_transform().origin),"modal":main.ui.modal,"focused":DisplayServer.window_is_focused(),"opacity":opacity,"hp":hp,"action":main.active_work_intent.get("family",""),"target":main.active_mining_contact.get("resource_id","")}

func _recover_focus() -> void:
	if not (main.ui.modal and main.ui.screen_id=="pause" and main._app_interrupted): return
	var position: Vector2=main.hero
	var start:=Time.get_ticks_msec()
	driver.release_all()
	DisplayServer.window_move_to_foreground()
	await driver.settle(8)
	var resumed:=false
	if DisplayServer.window_is_focused(): resumed=await driver.activate_button("Continuar")
	_check(resumed and not main.ui.modal,"Real focus pause resumes by menu input")
	_check(main.hero.distance_to(position)<0.001,"Focus recovery leaves actor position intact")
	interruptions.append({"after_frame":frame_index-1,"gap_ms":Time.get_ticks_msec()-start,"position_before":str(position),"position_after":str(main.hero),"resumed":resumed})

func _step() -> void:
	driver.step()
	if driver.frame_count%2!=0: return
	await process_frame
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png(OUT+"frames/%05d.png"%frame_index)==OK,"Capture frame "+str(frame_index))
	var sample:=_snapshot()
	frames.append(sample)
	_check(sample.walkable,"Valid body at frame "+str(frame_index))
	_check(root.get_canvas_transform().origin.distance_to(root.get_canvas_transform().origin.round())<0.001,"Integer camera at frame "+str(frame_index))
	frame_index+=1
	await _recover_focus()

func _advance(seconds: float) -> void:
	for index: int in ceili(seconds*60): await _step()

func _walk(target: Vector2, label: String) -> bool:
	driver._prepare_nav()
	var start: Vector2=main.hero
	var origins:=Approach.anchors(main.world,start,float(driver.GRID))
	var destinations:=Approach.anchors(main.world,target,float(driver.GRID))
	if origins.is_empty() or destinations.is_empty(): _check(false,"Connected grid anchors for "+label); return false
	var path: PackedVector2Array=driver.nav.get_point_path(Vector2i(origins[0]/driver.GRID),Vector2i(destinations[0]/driver.GRID))
	if path.is_empty(): _check(false,"Collision route for "+label); return false
	path.append(target)
	var reached:=true
	for point: Vector2 in path:
		var count:=0
		while main.hero.distance_to(point)>1.6:
			count+=1
			if count>160 or main.ui.modal: reached=false; break
			driver.steer(point-main.hero)
			await _step()
		if not reached: break
	driver.release_all()
	_check(reached,"Walk to "+label)
	waypoints.append({"label":label,"start":str(start),"target":str(target),"end":str(main.hero),"reached":reached,"planning":"Physically connected grid anchors, normal movement InputEvents"})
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
	await _advance(0.8)
	var contact: Vector2=main.hero
	await _advance(0.25)
	driver.release_all()
	_check(contact.distance_to(main.hero)<0.05,"Support stops sustained pressure: "+label)
	_check(main.world.walkable(main.hero) and not main.world.walkable(main.hero+direction*12),"Body remains outside support: "+label)
	await _still(label)

func _mine(ore: Dictionary, direction: Vector2) -> void:
	var choices:=Approach.candidates(main.world,ore)
	var face:=Geometry.surface(ore)
	var center:=Vector2.ZERO
	for point: Vector2 in face: center+=point/float(face.size())
	var selected: Dictionary={}
	var best:=INF
	for candidate: Dictionary in choices:
		if Vector2(candidate.heading).distance_squared_to(direction)>0.0001: continue
		var distance: float=Vector2(candidate.geometry.head_center).distance_squared_to(center)
		if distance<best: selected=candidate; best=distance
	_check(not selected.is_empty(),"Actual material face approachable: "+str(ore.kind))
	if selected.is_empty(): return
	if not await _walk(Vector2(selected.feet)-direction*float(main.WALK_SPEED)*driver.dt,str(ore.kind)+" face"): return
	driver.steer(direction)
	await _step()
	driver.release_all()
	var geometry:=Geometry.contact_candidate(ore,main.hero,direction)
	_check(geometry.allowed,"Walked body reaches actual face: "+str(ore.kind))
	if not geometry.allowed: return
	await _still(str(ore.kind)+"_preview")
	var previous: int=game.count(str(ore.kind))
	for hit: int in 2:
		var origin: Vector2=main.hero
		var hp_before:=int(ore.hp)
		await driver.tap_key(KEY_SPACE)
		_check(main.active_mining_contact.get("resource_id","")==ore.id,"Input captures material ID: "+str(ore.kind))
		await _advance(0.23)
		_check(int(ore.hp)==hp_before-1,"One contact damage: "+str(ore.kind))
		_check(main.hero.distance_to(origin)<0.001,"Contact never repositions actor: "+str(ore.kind))
		if hit==0: await _still(str(ore.kind)+"_contact")
		contacts.append({"kind":ore.kind,"resource_id":ore.id,"origin":str(origin),"hp_before":hp_before,"hp_after":ore.hp,"source":Geometry.profile(str(ore.kind)).source,"revision":Geometry.revision(str(ore.kind)),"head_center":str(geometry.head_center)})
		await _advance(0.3)
	_check(game.removed.has(ore.id),"Resource depleted: "+str(ore.kind))
	_check(game.count(str(ore.kind))==previous+(2 if ore.kind=="stone" else 1),"Canonical reward: "+str(ore.kind))
	await _walk(Vector2(ore.pos),str(ore.kind)+" opened support")

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("Graphical renderer required"); quit(1); return
	Kit.reload()
	_check(Kit.mineral_profiles_result().success,"Final catalog passes strict production review/hash gate")
	before=_hashes()
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://kit_handoff_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	DirAccess.make_dir_recursive_absolute(OUT+"frames")
	main=load("res://scenes/main.tscn").instantiate()
	_check(not main.mineral_profile_fixture,"Normal Main startup, no mineral profile fixture flag")
	root.add_child(main)
	main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Title starts isolated session by keyboard")
	_check(await driver.activate_button("Abrir a porta"),"Prologue closes by keyboard")
	for kind: String in Kit.MINERAL_IDS:
		var profile:=Geometry.profile(kind)
		_check(profile.get("art_approved",false) and profile.get("source","")==Kit.mineral_result(kind).definition.path,"Main installed approved native profile: "+kind)
	main.set_region("farm",SPAWN,false)
	for key: String in ["props","obstacles","resources","bugs","portals","exits","interactions","decks","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array()
	main.world.bounds=Vector2(960,540)
	main.enemies.clear()
	for placement: Array in PLACEMENTS:
		var result: Dictionary=main.world.add_visual_prop(placement[0],Kit.definition(placement[0]),placement[1],true)
		_check(result.success,"Final catalog prop: "+placement[0])
	_check(main.world.set_visual_terrain(Terrain.draw,Terrain.wet),"Visible terrain and water use the same adapter")
	for material: Array in MATERIALS:
		var ore: Dictionary={"id":"kit:"+str(material[0]),"kind":material[0],"pos":material[1],"hp":2}
		ores.append(ore)
	main.world.resources.assign(ores)
	main.world.refresh_resource_navigation()
	main.hero=SPAWN # sole initial spawn after the explicit replacement map
	game.player_pos=SPAWN
	game.minutes=480.0 # explicit daytime presentation fixture, no campaign claim
	main.music.set_volume(0)
	main.touch_controls.configure({"mode":"off"})
	main._refresh_touch_layout()
	DisplayServer.window_move_to_foreground()
	await driver.tap_key(KEY_7)
	await _advance(0.2)
	await _still("composition_start")
	await _walk(Vector2(537,490),"arch front")
	await _walk(Vector2(537,394),"through arch without interaction")
	await _still("through_arch")
	await _walk(Vector2(282,470),"well front")
	await _pressure(Vector2.UP,"well_support")
	await _walk(Vector2(350,380),"house east corridor")
	await _walk(Vector2(350,210),"house rear route")
	await _walk(Vector2(252,210),"behind house roof")
	_check(float(_snapshot().opacity.get("house",1))<=0.281,"Hero is revealed behind the roof")
	await _still("behind_house")
	await _walk(Vector2(350,210),"return to rear corridor")
	await _walk(Vector2(630,214),"tree west approach")
	await _walk(Vector2(730,214),"tree front")
	await _pressure(Vector2.UP,"tree_support")
	await _walk(Vector2(675,214),"tree west contour")
	await _walk(Vector2(675,130),"tree rear route")
	await _walk(Vector2(730,130),"behind mature crown")
	_check(float(_snapshot().opacity.get("forest_tree",1))<=0.281,"Hero is revealed behind the mature crown")
	await _still("behind_tree")
	await _walk(Vector2(790,166),"tree east contour")
	await _walk(Vector2(790,188),"dry shore contour")
	await driver.tap_key(KEY_4)
	for index: int in MATERIALS.size(): await _mine(ores[index],MATERIALS[index][2])
	await _still("materials_depleted")
	var pause_position: Vector2=main.hero
	await driver.tap_key(KEY_ESCAPE)
	await _advance(0.25)
	_check(main.ui.modal and main.hero.distance_to(pause_position)<0.001,"Pause menu keeps position")
	await _still("pause")
	_check(await driver.activate_button("Continuar"),"Continue through normal pause menu")
	await _advance(0.2)
	await _still("final_composition")
	driver.release_all()
	_check(driver.failures.is_empty(),"Normal input driver completed")
	var after:=_hashes()
	_check(before==after,"Final kit, catalog, geometry and runtime sources stayed stable")
	var shutdown: Dictionary=await Shutdown.shutdown(self,main)
	_check(shutdown.released,"Scene/audio teardown clean")
	main=null
	var report: Dictionary={"scope":"Approved final kit through normal Main startup, native catalogs, shared ground/water and real keyboard intents. Explicit composed fixture map; no reconstruction of seven maps, campaign, human discovery, night lighting, legacy tool animation, dash, hardware input or mobile certification.","checks":checks,"failures":failures,"fixture":{"spawn":str(SPAWN),"bounds":[960,540],"position_policy":"One initial spawn; all subsequent movement/actions/menu through real viewport keyboard events","resources":"Four declared material IDs, actual reviewed source/profile per kind, initialHP2 each; no HP refill or geometry cloning","clock":"08:00 explicit presentation fixture","input":"Keyboard simulation via normal InputEvent pipeline; native window foreground"},"simulation_hz":60,"capture_fps":30,"captured_frames":frame_index,"frames":frames,"waypoints":waypoints,"contacts":contacts,"stills":stills,"interruptions":interruptions,"input_events":driver.event_count,"sources_before":before,"sources_after":after,"teardown":shutdown,"personal_save_accessed":false}
	var output:=FileAccess.open(OUT+"result.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")); output.close()
	game.save_override=""
	for name: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+name)
	DirAccess.remove_absolute(directory)
	print(("PASS" if failures.is_empty() else "FAIL")+": integrated kit %d checks, %d frames; independent review pending"%[checks,frame_index])
	quit(0 if failures.is_empty() else 1)
