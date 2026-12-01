extends SceneTree
## Independent raster-only cancellation probe. Root runs engine; no collision changes.
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const FREEZE="res://docs/evidence/e1_melee_contact_contract_20261030/pilot01/source_freeze04.json"
const PATHS=["res://scripts/review/main_melee_contact_e03.gd","res://scripts/review/main_melee_contact_e04.gd"]
var game: Node
var main: Node
var driver: RefCounted
var old_pack: Dictionary={}
var old_override: String=""
var private_dir: String=""
var output: String=""
var capture: bool=false
var local_baselines: bool=false
var checks: int=0
var failures: Array[String]=[]
var images: Dictionary={}
var focus_lost: bool=false
var focus_armed: bool=false
var before: Dictionary={}

func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> bool:
	checks+=1
	if not ok:failures.append(label)
	return ok
func xy(v: Vector2) -> Array:return[v.x,v.y]
func hashes() -> Dictionary:
	var result: Dictionary={}
	var freeze: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if freeze is Dictionary and freeze.get("pins") is Dictionary:
		for path: String in freeze.pins:result[path]=FileAccess.get_sha256(path)
	for path: String in[FREEZE,"res://tests/probe_melee_fx_cancel_03_04.gd"]:result[path]=FileAccess.get_sha256(path)
	return result
func snapshot(point: Vector2) -> Dictionary:
	var transform: Transform2D=main.get_global_transform_with_canvas()
	var event: Dictionary=main.melee_records.back() if not main.melee_records.is_empty() else {}
	return {"world_region":main.world.region,"hero":xy(main.hero),"camera":xy(main.camera.position),"canvas_x":xy(transform.x),"canvas_y":xy(transform.y),"canvas_origin":xy(transform.origin),"point_world":xy(point),"point_screen":xy(driver.world_to_screen(point)),"elapsed":main.elapsed,"attack_timer":main.attack_timer,"active":main.sword_active,"pending":main.sword_pending,"sequence":main.melee_sequence,"profile":main.melee_profile.duplicate(true),"records":main.melee_records.duplicate(true),"FX_age":main.elapsed-float(event.get("created_elapsed",main.elapsed)),"energy":game.energy,"hp":game.hp,"world_seed":game.world_seed,"rng_state":str(game.rng.state),"pack":game.pack().duplicate(true),"interrupted":main._app_interrupted}
func capture_frame(label: String,point: Vector2) -> Dictionary:
	var state: Dictionary=snapshot(point)
	var result: Dictionary={"label":label,"state":state,"png":"","roi_png":""}
	if not capture:return result
	main.queue_redraw()
	await process_frame;await process_frame;await RenderingServer.frame_post_draw
	check(not focus_lost and DisplayServer.window_is_focused() and not main._app_interrupted,"Focused raster readback "+label)
	check(snapshot(point)==state,"No Main clock/HP/energy/actor/camera/world/records changes during readback "+label)
	var image: Image=root.get_texture().get_image()
	var screen: Vector2=driver.world_to_screen(point)
	var roi:=Rect2i(floori(screen.x)-6,floori(screen.y)-6,12,12)
	if not check(Rect2i(Vector2i.ZERO,image.get_size()).encloses(roi),"Actual point ROI is visible without camera/actor fitting "+label):return result
	var path: String=output+"/"+label+".png"
	check(image.save_png(path)==OK,"Save original "+label)
	var crop: Image=image.get_region(roi)
	var crop_path: String=output+"/"+label+"_ROI.png"
	check(crop.save_png(crop_path)==OK,"Save literal target crop "+label)
	result.png=path;result.roi_png=crop_path;result["roi"]=[roi.position.x,roi.position.y,roi.size.x,roi.size.y]
	result["png_sha256"]=FileAccess.get_sha256(path);result["roi_sha256"]=FileAccess.get_sha256(crop_path)
	images[label]=crop
	return result
func diff(a: Image,b: Image) -> int:
	if a.get_size()!=b.get_size():return -1
	var count:=0
	for y: int in range(a.get_height()):
		for x: int in range(a.get_width()):
			if a.get_pixel(x,y)!=b.get_pixel(x,y):count+=1
	return count
func focus_title() -> bool:
	if not capture:return true
	root.grab_focus()
	var stable:=0
	for tick: int in range(120):
		await process_frame
		stable=stable+1 if DisplayServer.window_is_focused() else 0
		if stable>=8:focus_armed=true;return true
	return check(false,"Stable title focus before first gameplay input")
func trial(path: String,label: String) -> Dictionary:
	game.save_override=private_dir+"/"+label+".json"
	if not check(not game.has_save(),"Fresh owned save before Main load "+label):return {}
	var script: Script=load(path) as Script
	if not check(script!=null and script.can_instantiate(),"Late-loaded Main after Game "+label):return {}
	main=script.new();main.sword_review_enabled=true;root.add_child(main);main.set_process(false)
	driver=Driver.new(main,1.0/60.0)
	if main.music!=null:main.music.set_volume(0)
	if not await focus_title():return {}
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		check(false,"Real fresh-story/prologue UI "+label);return {}
	check(main.started and not main.ui.modal and game.equipment==0,"Native starter session "+label)
	main.set_region("farm",Vector2(640,640),false)
	# Initial declared fixture only, identical to the pilot; FOREST is never cleared.
	for field: String in["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:main.world.get(field).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.world.refresh_resource_navigation()
	driver.steer(Vector2.RIGHT)
	for tick: int in range(16):driver.step()
	driver.release_all();driver.step();await driver.settle(2)
	await driver.tap_key(KEY_5)
	var origin: Vector2=main.hero
	var enemy: Dictionary={"id":"qa:melee_fx","kind":"slime","pos":origin+Vector2(24,0),"hp":1000.0,"max_hp":1000.0,"cooldown":10.0,"windup":0.0,"hurt":0.0,"path":PackedVector2Array(),"moving":false,"anim_time":0.0}
	main.enemies.assign([enemy]);game.energy=100;game.action_rest=30
	await driver.tap_key(KEY_SPACE)
	if not check(main.sword_active and main.sword_pending and main.attack_timer==0.34 and game.energy==95,"Real E starter input/cost/clock "+label):return {}
	for tick: int in range(12):
		check(main.hero==origin,"No actor fitting during native windup "+label)
		driver.step()
		if not main.sword_pending:break
	if not check(main.melee_records.size()==1 and main.melee_records[0].admitted and enemy.hp==1000-main.action_damage,"One native hit before cancellation "+label):return {}
	var point: Vector2=main.melee_records[0].point_before_knockback
	var contact_elapsed: float=main.elapsed
	var event: Dictionary=main.melee_records[0].duplicate(true)
	var pre: Dictionary=await capture_frame(label+"_before_map",point)
	main.set_region("forest",Vector2(640,640),false)
	check(not main.sword_active and not main.sword_pending and main.attack_timer==0 and main.world.region=="forest","Real region transition cancels sword "+label)
	check(main.elapsed==contact_elapsed and game.energy==95 and enemy.hp==1000-main.action_damage,"No driver.step, timer retime, refund or delayed HP "+label)
	var post: Dictionary=await capture_frame(label+"_after_map",point)
	var baseline: Dictionary={}
	if local_baselines:
		# Optional raster-only control. Every gameplay field remains frozen; only
		# the diagnostic/history array is temporarily empty, then restored exactly.
		var saved: Array[Dictionary]=main.melee_records.duplicate(true)
		var state_before: Dictionary=snapshot(point)
		main.melee_records.clear()
		baseline=await capture_frame(label+"_after_map_no_records_RASTER_ONLY",point)
		main.melee_records.assign(saved)
		check(snapshot(point)==state_before,"Exact records/gameplay/camera restore after raster-only baseline "+label)
	var result: Dictionary={"class":path,"label":label,"event_before_knockback":event,"before_map":pre,"after_map":post,"raster_only_baseline":baseline,"baseline_is_not_gameplay_evidence":true,"no_forest_clearing_or_point_fitting":true,"first_hit_clock_frozen_before_and_after_map":main.elapsed==contact_elapsed}
	return result
func release_trial() -> void:
	focus_armed=false
	if driver!=null:driver.release_all();driver.main=null;driver.tree=null;driver=null
	if is_instance_valid(main):
		var teardown: Dictionary=await Shutdown.shutdown(self,main);check(teardown.released,"Main/audio/scene released");main=null
	check(game.unpack(old_pack),"Restore original autoload pack between trials")
func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg=="--local-baselines" and not local_baselines:local_baselines=true
		elif arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):quit(2);return
	DirAccess.make_dir_recursive_absolute(output)
	before=hashes()
	var freeze: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	for p: String in freeze.pins:check(before[p]==str(freeze.pins[p]),"Current frozen input "+p)
	game=root.get_node_or_null("Game")
	if not check(game!=null and game.save_override.is_empty(),"Exclusive Game/save owner before Main"):quit(2);return
	old_pack=game.pack().duplicate(true);old_override=game.save_override
	private_dir="user://independent_melee_fx_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir)==OK,"Owned private namespace"):quit(2);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	root.focus_exited.connect(func():
		if focus_armed:focus_lost=true)
	var trials: Array[Dictionary]=[]
	for i: int in range(2):
		var result: Dictionary=await trial(PATHS[i],"main03" if i==0 else "main04")
		trials.append(result)
		await release_trial()
		if not failures.is_empty():break
	var comparison: Dictionary={}
	if capture and trials.size()==2 and not trials[0].is_empty() and not trials[1].is_empty():
		comparison={"before_map_different_pixels":diff(images.main03_before_map,images.main04_before_map),"after_map_different_pixels":diff(images.main03_after_map,images.main04_after_map),"cross_class_background_assumed_equal":false}
		if local_baselines:
			comparison["main03_versus_own_no_records_pixels"]=diff(images.main03_after_map,images.main03_after_map_no_records_RASTER_ONLY)
			comparison["main04_versus_own_no_records_pixels"]=diff(images.main04_after_map,images.main04_after_map_no_records_RASTER_ONLY)
			check(comparison.main03_versus_own_no_records_pixels>0,"03 phantom hit FX is visible against SAME frozen scene baseline")
			check(comparison.main04_versus_own_no_records_pixels==0,"04 cancelled feedback equals SAME frozen scene baseline")
		else:comparison["limitation"]="Four originals only; if backgrounds differ, use separate --local-baselines run, never attribute all cross-class delta to hit FX."
	game.save_override=old_override
	for name: String in DirAccess.get_files_at(private_dir):check(DirAccess.remove_absolute(private_dir+"/"+name)==OK,"Remove owned private progress")
	check(DirAccess.remove_absolute(private_dir)==OK,"Remove owned namespace")
	var after: Dictionary=hashes();check(after==before,"Probe/frozen production/source inputs unchanged")
	var pack_restored: bool=game.pack()==old_pack
	var owner_restored: bool=game.save_override==old_override
	check(pack_restored and owner_restored,"Final autoload pack/save owner restored")
	var report: Dictionary={"schema":"lv_independent_melee_fx_cancel_03_04","checks":checks,"failures":failures,"capture":capture,"local_baselines":local_baselines,"trials":trials,"pixel_comparison":comparison,"sources_before":before,"sources_after":after,"focus_lost":focus_lost,"pack_restored":pack_restored,"save_override_restored":owner_restored,"personal_save_accessed":false,"scope":"Only native E/starter hit then immediate forest cancellation and frozen raster feedback. Baseline with emptied/restored records is raster-only, never collision/HP/reward authority.","normal_publication":false}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("MELEE FX03/04 PROBE | checks=",checks," failures=",failures.size()," comparison=",JSON.stringify(comparison))
	quit(0 if failures.is_empty() else 1)
