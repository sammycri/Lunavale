extends SceneTree
## One GPU timing sample and one seven-map cache traversal. No image readbacks,
## no exports, and no access to the player's save. Run with a graphics driver.
const OUTPUT := "res://test-results/benchmark_motion.json"
const MEASURED_FRAMES := 120
var main: Node
var game: Node
var isolated_directory := ""
var report: Dictionary = {}
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("benchmark_motion requires an actual graphics driver")
		quit(1)
		return
	root.size = Vector2i(1440,810)
	root.content_scale_size = Vector2i(960,540)
	game = root.get_node("Game")
	isolated_directory = "user://benchmark_motion_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(isolated_directory)
	game.save_override = isolated_directory + "/state.json"
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	main.camera.position_smoothing_enabled = false
	if main.music: main.music.set_volume(0.0)
	game.minutes = 660
	game.flags["boss8"] = true # Include restored-story residents in cache coverage.
	game.clovis = true
	main.set_region("town", Vector2(800,800),false)
	await _settle(24)
	await _measure_town()
	await _measure_cache()
	report["motion_resources"] = _catalog_snapshot()
	main.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	game.save_override = ""
	for filename in ["state.json","state.json.bak","state.json.tmp"]:
		var path: String = isolated_directory+"/"+filename
		if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(isolated_directory)
	report["isolated_save_removed"] = not DirAccess.dir_exists_absolute(isolated_directory)
	report["failures"] = failures
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://test-results"))
	var file := FileAccess.open(OUTPUT,FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": motion performance/cache sample " + JSON.stringify(report))
	quit(0 if failures.is_empty() else 1)

func _settle(count: int = 8) -> void:
	for frame in range(count):
		main._process(1.0/60.0)
		main.camera.force_update_scroll()
		await process_frame
		await RenderingServer.frame_post_draw

func _summary(values: Array[float]) -> Dictionary:
	values.sort()
	return {"median_ms":values[values.size()/2],"p95_ms":values[mini(int(values.size()*0.95),values.size()-1)],"samples":values.size()}

func _measure_town() -> void:
	var viewport_rid := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport_rid,true)
	await _settle(4)
	var process_samples: Array[float] = []
	var render_cpu_samples: Array[float] = []
	var render_gpu_samples: Array[float] = []
	var moved_frames := 0
	var hero_start: Vector2 = main.hero
	Input.action_press("move_right")
	for frame in range(MEASURED_FRAMES):
		var start := Time.get_ticks_usec()
		main._process(1.0/60.0)
		process_samples.append(float(Time.get_ticks_usec()-start)/1000.0)
		if main.walking: moved_frames += 1
		await process_frame
		await RenderingServer.frame_post_draw
		render_cpu_samples.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport_rid))
		render_gpu_samples.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport_rid))
	Input.action_release("move_right")
	report["town"] = {"scope":"120 rendered town frames with protagonist walking after warmup; native 1440x810 window, logical 960x540; no screenshot readbacks; one device/sample, not a universal FPS or full-system VRAM claim", "renderer":RenderingServer.get_video_adapter_name(),"driver":RenderingServer.get_current_rendering_method(),"cpu":OS.get_processor_name(),"window_size":[root.size.x,root.size.y],"main_process":_summary(process_samples),"render_cpu":_summary(render_cpu_samples),"render_gpu":_summary(render_gpu_samples),"residents":main.available_npcs().size(),"moving_frames":moved_frames,"hero_distance":hero_start.distance_to(main.hero)}
	RenderingServer.viewport_set_measure_render_time(viewport_rid,false)

func _cache_snapshot(region: String) -> Dictionary:
	var native_paths := 0
	var legacy_paths := 0
	for path in main.art.textures:
		if str(path).begins_with("res://assets/art/motion_v3/"): native_paths += 1
		elif str(path).begins_with("res://assets/art/npcs/"): legacy_paths += 1
	return {"region":region,"texture_bytes":Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),"native_motion_paths":native_paths,"legacy_npc_sheets":legacy_paths,"legacy_atlas_frames":main.art.actor_frames.size(),"resident_count":main.available_npcs().size()}

func _catalog_snapshot() -> Dictionary:
	var result: Dictionary = {}
	for actor in ["hero","rony","clovis"]:
		var visual: Dictionary = main.art.motion_catalog.visual(actor)
		var states: Dictionary = {}
		for state in visual.get("states",{}):
			var clips: Dictionary = visual.states[state]
			var frame_count := 0
			for clip: Dictionary in clips.values(): frame_count += clip.get("frames",[]).size()
			states[state] = {"directions":clips.size(),"frames":frame_count}
		result[actor] = states
	return result

func _measure_cache() -> void:
	main.set_region("farm",Vector2(800,510),false)
	await _settle()
	var baseline := _cache_snapshot("farm")
	var visits: Array[Dictionary] = [baseline]
	for region in ["town","forest","lake","marsh","stone","grove"]:
		main.set_region(region,Vector2(800,800),false)
		await _settle()
		visits.append(_cache_snapshot(region))
	main.set_region("farm",Vector2(800,510),false)
	await _settle(12)
	var returned := _cache_snapshot("farm_return")
	var returned_delta := int(returned.texture_bytes)-int(baseline.texture_bytes)
	report["seven_map_cache"] = {"scope":"Actual seven-region traversal and return; engine-reported texture bytes, not dedicated device-wide VRAM. Resident caches preloaded by production set_region/prepare_actors.","visits":visits,"returned":returned,"farm_return_delta_bytes":returned_delta,"returned_to_same_native_path_count":returned.native_motion_paths==baseline.native_motion_paths,"returned_to_same_legacy_sheet_count":returned.legacy_npc_sheets==baseline.legacy_npc_sheets}
	if returned.native_motion_paths != baseline.native_motion_paths: failures.append("Native frame cache accumulated across maps")
	if returned.legacy_npc_sheets != baseline.legacy_npc_sheets: failures.append("Legacy NPC texture cache accumulated across maps")
	if returned_delta > 1024*1024: failures.append("Returning to farm retained over 1 MiB of unrelated textures")
