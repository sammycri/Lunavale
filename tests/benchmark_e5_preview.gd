extends "res://tests/playtest_vertical_slice.gd"
## Measures the current campaign through actual SceneTree frames and an isolated save.

const PREVIEW_SAVE := "user://playtests/e5/campanha-a/state.json"
const FRAME_BUDGET_MS := 1000.0 / 60.0
const FRAMES_PER_VISIT := 120
const MOVEMENT_LEG := 22.0
const WALK_ACTIONS := {
	"move_right": Vector2.RIGHT, "move_left": Vector2.LEFT, "move_down": Vector2.DOWN, "move_up": Vector2.UP,
}
const SCENARIOS := [
	{"area": "farm", "arrival": Vector2(752, 560), "name": "farm_rain"},
	{"area": "town", "arrival": Vector2(820, 673), "name": "town_rain"},
	{"area": "marsh", "arrival": Vector2(742, 492), "name": "marsh_rain"},
	{"area": "forest", "arrival": Vector2(800, 318), "name": "woods_rain"},
	{"area": "grove", "arrival": Vector2(736, 433), "name": "grove_rain"},
	{"area": "mine", "arrival": Vector2.ZERO, "name": "aurora_12", "floor": 12},
	{"area": "mine", "arrival": Vector2.ZERO, "name": "abyss_24", "floor": 24, "endless": true},
]

var campaign: Node
var state: Node
var use_gpu := false


func _start() -> void:
	var profile := OS.get_environment("LUNAVALE_E5_PERF_PROFILE").replace("\\", "/").trim_suffix("/")
	var output_path := OS.get_environment("LUNAVALE_E5_PERF_JSON")
	var user_dir := OS.get_user_data_dir().replace("\\", "/")
	if profile.is_empty() or output_path.is_empty() or not user_dir.begins_with(profile + "/") \
			or FileAccess.file_exists(PREVIEW_SAVE) or FileAccess.file_exists(PREVIEW_SAVE + ".bak") \
			or OS.get_cmdline_user_args() != PackedStringArray(["--e3-preview", "--e5-playtest=campanha-a"]):
		_abort("Expected a fresh isolated E5 performance profile and campanha-a preview.")
		return

	var launch_start := Time.get_ticks_usec()
	_open_preview()
	campaign = root.get_node_or_null("Lunavale")
	if campaign == null:
		_abort("The performance preview could not open.")
		return
	state = root.get_node("Game")
	if state.save_override != PREVIEW_SAVE:
		_abort("The E5 preview selected an unexpected save.")
		return

	var output := {
		"godot": Engine.get_version_info().string,
		"display": DisplayServer.get_name(),
		"renderer": RenderingServer.get_current_rendering_method(),
		"render_driver": RenderingServer.get_current_rendering_driver_name(),
		"gpu_adapter": RenderingServer.get_video_adapter_name(),
		"window_pixels": [root.size.x, root.size.y],
		"viewport_pixels": [root.get_visible_rect().size.x, root.get_visible_rect().size.y],
		"render_scale": root.scaling_3d_scale,
		"preview_ready_ms": _elapsed_ms(launch_start),
		"visits": [],
		"save_samples": [],
	}
	var instrumentation: GDScript = load("res://tests/benchmark_e5_instrumentation.gd")
	if instrumentation == null or not instrumentation.can_instantiate():
		_abort("Could not load navigation instrumentation after the autoloads became available.")
		return
	var measured_art: RefCounted = instrumentation.ProfiledArt.new()
	measured_art.textures = campaign.art.textures
	measured_art.actor_frames = campaign.art.actor_frames
	measured_art.motion_catalog = campaign.art.motion_catalog
	measured_art.enemy_catalog = campaign.art.enemy_catalog
	campaign.art = measured_art
	campaign.world.art = measured_art
	var village: RefCounted = instrumentation.ProfiledRoutines.new()
	village.expanded_simulation = campaign._village_routines.expanded_simulation
	campaign._village_routines = village
	var region_router: RefCounted = instrumentation.ProfiledRouter.new()
	campaign.npc_routine = region_router
	Engine.max_fps = 120
	use_gpu = DisplayServer.get_name() != "headless" and not String(output.gpu_adapter).is_empty()
	if use_gpu:
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)

	var startup_save := Time.get_ticks_usec()
	campaign.new_game()
	output.new_story_and_initial_save_ms = _elapsed_ms(startup_save)
	campaign.ui.close()
	if not FileAccess.file_exists(PREVIEW_SAVE):
		_abort("The real new-game path did not create its isolated save.")
		return

	# Use the game's rain/light setup and released world layout with ordinary render and NPC updates.
	for day_index in range(3):
		state.sleep_day()
	if state.day != 4 or not state.is_raining():
		_abort("Could not advance the isolated fixture to a rainy day.")
		return
	state.quest_index = state.Content.QUESTS.size()
	state.set_flag("home")
	campaign.set_region("stone", Vector2(1184, 312), false)
	var expedition: Dictionary = state.prepare_abyss_expedition()
	if not expedition.valid:
		_abort("Could not prepare the isolated Abismo expedition: " + str(expedition.reason_code))
		return

	if OS.get_environment("LUNAVALE_E5_PERF_TERRAIN") == "1":
		output.terrain_stages = await _sample_terrain_stages()
		if output.terrain_stages.size() != 12:
			_abort("The terrain probe did not complete twelve samples.")
			return
		_write_output(output, output_path)
		return

	var soak_seconds := OS.get_environment("LUNAVALE_E5_PERF_SOAK_SECONDS").to_int()
	var collection_start := Time.get_ticks_usec()
	var pass_index := 0
	while pass_index < 3 or (soak_seconds > 0 and _elapsed_ms(collection_start) < soak_seconds * 1000):
		if soak_seconds > 0:
			# Match the same morning schedule across cycles and let it advance within each visit.
			state.minutes = 420.0
		for scenario: Dictionary in SCENARIOS:
			await process_frame
			var router_calls: int = region_router.setup_calls
			region_router.setup_ms = 0.0
			var entry_start := Time.get_ticks_usec()
			campaign.set_region(scenario.area, scenario.arrival, false, scenario.get("floor", 1), scenario.get("endless", false))
			var sync_ms := _elapsed_ms(entry_start)
			if campaign.world.region != scenario.area or campaign.ui.modal \
					or not campaign.world.configuration_error.is_empty() or not campaign.hero.is_finite():
				_abort("The preview did not enter an active scenario: " + scenario.name)
				return

			await process_frame
			var first_frame_ms := _elapsed_ms(entry_start)
			await process_frame
			var second_frame_ms := _elapsed_ms(entry_start)
			var frame_sample: Dictionary = await _sample_frames(soak_seconds > 0)
			if campaign.ui.modal or campaign.world.region != scenario.area \
					or campaign.world.floor_index != scenario.get("floor", 1) \
					or campaign.world.endless != scenario.get("endless", false):
				_abort("The preview left the expected active scenario while measuring " + scenario.name)
				return
			if soak_seconds > 0 and frame_sample.motion_distance_px < MOVEMENT_LEG:
				_abort("The movement input did not travel a full leg in " + scenario.name)
				return
			frame_sample.merge({
				"scenario": scenario.name, "pass": pass_index + 1,
				"entry_sync_ms": sync_ms, "entry_through_first_frame_ms": first_frame_ms,
				"entry_through_second_frame_ms": second_frame_ms,
				"region_router_setup_ms": region_router.setup_ms,
				"region_router_setup_calls": region_router.setup_calls - router_calls,
				"actor_library_texture_count": campaign.art.textures.size(),
				"resident_states": campaign.npc_states.size(), "active_enemies": campaign.enemies.size(),
				"day": state.day, "minutes": state.minutes, "rain": state.is_raining(),
				"entry_engine_ms": entry_start / 1000.0, "visit_end_engine_ms": Time.get_ticks_usec() / 1000.0,
			})
			output.visits.append(frame_sample)

			if scenario.area == "mine" or scenario.name == "town_rain":
				var save_start := Time.get_ticks_usec()
				if not state.save_game():
					_abort("Isolated save failed: " + str(state.last_save_result.reason_code))
					return
				var save_ms := _elapsed_ms(save_start)
				var save_file := FileAccess.open(PREVIEW_SAVE, FileAccess.READ)
				if save_file == null:
					_abort("Calibrated save could not be reopened.")
					return
				var save_bytes := save_file.get_length()
				save_file.close()
				output.save_samples.append({"scenario": scenario.name, "pass": pass_index + 1, "ms": save_ms, "bytes": save_bytes})
		pass_index += 1
		if soak_seconds > 0 and pass_index % 10 == 0:
			print("E5 soak progress: ", pass_index, " complete cycles across ", SCENARIOS.size(), " areas.")

	output.collection_ms = _elapsed_ms(collection_start)
	output.complete_cycles = pass_index
	output.requested_soak_seconds = soak_seconds

	var final_region: String = state.region
	var load_start := Time.get_ticks_usec()
	if not state.load_game() or state.region != final_region:
		_abort("Round-trip isolated save did not restore the last region.")
		return
	output.final_save_read_and_install_ms = _elapsed_ms(load_start)
	output.first_background_navigation_setup_ms = village.setup_ms
	output.actor_preparation = measured_art.setup
	output.background_navigation_areas = village.geometry.size()
	_write_output(output, output_path)


func _write_output(output: Dictionary, output_path: String) -> void:
	var file := FileAccess.open(output_path, FileAccess.WRITE)
	if file == null:
		_abort("Could not write performance JSON to " + output_path)
		return
	file.store_string(JSON.stringify(output, "\t"))
	file.close()
	print("E5 performance baseline written to ", output_path)
	quit()


func _sample_terrain_stages() -> Array:
	var terrain: GDScript = load("res://scripts/vertical_slice_terrain.gd")
	var samples: Array = []
	for pass_index in range(3):
		for scenario: Dictionary in SCENARIOS.slice(0, 3):
			campaign.set_region(scenario.area, scenario.arrival, false)
			await process_frame
			await process_frame
			var start := Time.get_ticks_usec()
			var image: Image = terrain.bake(campaign.world, true)
			var bake_ms := _elapsed_ms(start)
			if image == null or image.is_empty():
				return []
			if use_gpu:
				RenderingServer.force_sync()
			start = Time.get_ticks_usec()
			var texture := ImageTexture.create_from_image(image)
			var texture_create_ms := _elapsed_ms(start)
			if use_gpu:
				RenderingServer.force_sync()
			var texture_create_and_sync_ms := _elapsed_ms(start)
			if texture == null or texture.get_size() != Vector2(image.get_size()):
				return []
			samples.append({
				"scenario": scenario.name, "pass": pass_index + 1,
				"image_pixels": [image.get_width(), image.get_height()], "image_mib": image.get_data().size() / 1048576.0,
				"bake_ms": bake_ms, "texture_create_ms": texture_create_ms,
				"texture_create_and_sync_ms": texture_create_and_sync_ms if use_gpu else null,
			})
		var mine_result: Dictionary = await _sample_aurora_terrain(pass_index + 1)
		if mine_result.is_empty():
			return []
		samples.append(mine_result)
	return samples


func _sample_aurora_terrain(pass_index: int) -> Dictionary:
	var mine: GDScript = load("res://scripts/vertical_slice_mine_terrain.gd")
	var entry_start := Time.get_ticks_usec()
	campaign.set_region("mine", Vector2.ZERO, false, 12, false)
	var entry_ms := _elapsed_ms(entry_start)
	var world: Node2D = campaign.world
	if not world.visual_terrain_renderer.is_valid():
		return {}
	var original_draw: Callable = world.visual_terrain_renderer
	var submit_times: Array[float] = []
	world.visual_terrain_renderer = func(owner: Node2D) -> void:
		var start := Time.get_ticks_usec()
		original_draw.call(owner)
		submit_times.append(_elapsed_ms(start))
	world.queue_redraw()
	await process_frame
	await process_frame
	world.visual_terrain_renderer = original_draw
	if submit_times.is_empty():
		return {}
	var path: String = mine.SURFACES[mine.surface_for(world.floor_index)].texture
	if use_gpu:
		RenderingServer.force_sync()
	var atlas_start := Time.get_ticks_usec()
	var atlas := load(path) as Texture2D
	if use_gpu:
		RenderingServer.force_sync()
	var atlas_ms := _elapsed_ms(atlas_start)
	if atlas == null:
		return {}
	return {
		"scenario": "aurora_12", "pass": pass_index, "entry_sync_ms": entry_ms,
		"atlas_pixels": [atlas.get_width(), atlas.get_height()], "warm_atlas_fetch_and_sync_ms": atlas_ms,
		"terrain_draw_submission_ms": _distribution(submit_times),
	}


func _sample_frames(walk: bool = false) -> Dictionary:
	var frame_ms: Array[float] = []
	var process_ms: Array[float] = []
	var render_cpu_ms: Array[float] = []
	var render_gpu_ms: Array[float] = []
	var memory_mib: Array[float] = []
	var draws_peak := 0
	var rid := root.get_viewport_rid()
	var start_position: Vector2 = campaign.hero
	var prior_position := start_position
	var direction := _movement_direction(start_position) if walk else Vector2.ZERO
	var walk_action := ""
	var motion_distance := 0.0
	for index in range(FRAMES_PER_VISIT):
		if direction != Vector2.ZERO:
			var travel: float = direction.dot(campaign.hero - start_position)
			var heading := direction if walk_action.is_empty() or travel < 1.0 else WALK_ACTIONS[walk_action] as Vector2
			if travel >= MOVEMENT_LEG:
				heading = -direction
			var next_action: String = WALK_ACTIONS.find_key(heading)
			if next_action != walk_action:
				if not walk_action.is_empty():
					Input.action_release(walk_action)
				walk_action = next_action
				Input.action_press(walk_action)
		var start := Time.get_ticks_usec()
		await process_frame
		frame_ms.append(_elapsed_ms(start))
		var position: Vector2 = campaign.hero
		motion_distance += prior_position.distance_to(position)
		prior_position = position
		process_ms.append(1000.0 * Performance.get_monitor(Performance.TIME_PROCESS))
		memory_mib.append(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)
		if use_gpu:
			var cpu := RenderingServer.viewport_get_measured_render_time_cpu(rid)
			var gpu := RenderingServer.viewport_get_measured_render_time_gpu(rid)
			if cpu > 0:
				render_cpu_ms.append(cpu)
			if gpu > 0:
				render_gpu_ms.append(gpu)
			draws_peak = maxi(draws_peak, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	if not walk_action.is_empty():
		Input.action_release(walk_action)
	return {
		"frame_interval_ms": _distribution(frame_ms),
		"frame_interval_above_budget": frame_ms.filter(func(value: float) -> bool: return value > FRAME_BUDGET_MS).size(),
		"engine_process_ms": _distribution(process_ms),
		"render_cpu_ms": _distribution(render_cpu_ms),
		"render_gpu_ms": _distribution(render_gpu_ms),
		"godot_static_memory_mib": _distribution(memory_mib),
		"object_count": Performance.get_monitor(Performance.OBJECT_COUNT),
		"resource_count": Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
		"draw_calls_peak": draws_peak if use_gpu else null,
		"motion_distance_px": motion_distance,
		"texture_memory_mib": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0 if use_gpu else null,
		"video_memory_mib": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0 if use_gpu else null,
	}


func _movement_direction(origin: Vector2) -> Vector2:
	for direction: Vector2 in WALK_ACTIONS.values():
		var endpoint: Vector2 = campaign.world.move_actor(origin, direction * (MOVEMENT_LEG + 4.0))
		if direction.dot(endpoint - origin) >= MOVEMENT_LEG + 2.0 \
				and campaign.world.boundary_transition(endpoint).is_empty():
			return direction
	return Vector2.ZERO


func _distribution(samples: Array[float]) -> Variant:
	if samples.is_empty():
		return null
	samples.sort()
	var statistics := {"samples": samples.size()}
	for metric: Array in [["min", 0.0], ["p50", 0.5], ["p95", 0.95], ["p99", 0.99], ["max", 1.0]]:
		var rank := clampi(ceili(float(metric[1]) * samples.size()) - 1, 0, samples.size() - 1)
		statistics[metric[0]] = snappedf(samples[rank], 0.001)
	return statistics


func _elapsed_ms(start: int) -> float:
	return (Time.get_ticks_usec() - start) / 1000.0


func _abort(message: String) -> void:
	push_error(message)
	quit(1)

