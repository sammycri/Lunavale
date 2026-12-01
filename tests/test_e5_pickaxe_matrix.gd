extends "res://tests/playtest_vertical_slice.gd"
## Repeats real mining inputs at the full quarry perimeter with isolated saves.

const Driver := preload("res://tests/real_input_driver.gd")
const Grid := preload("res://scripts/world_grid.gd")
const Family := preload("res://scripts/mining_frame_family.gd")
const Observer := preload("res://scripts/mining_frame_contact.gd")
const Renderer := preload("res://scripts/semantic_renderer.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const RECTANGLES := {
	Vector2i(2, 1): "res://assets/art/tile_resources_v1/large_family01/stone_2x1/take01/variant_pending01.json",
	Vector2i(1, 2): "res://assets/art/tile_resources_v1/large_family01/stone_1x2/take02/variant_pending02.json",
}
const SHAPES := [Vector2i.ONE, Vector2i(2, 1), Vector2i(1, 2), Vector2i(2, 2)]
const MATERIALS := ["inicial", "cobre", "ferro", "lunar"]
const CARDINALS := ["up", "down", "left", "right"]
const HP := 20
const FRAME_COUNT := 42
const CAPTURE_SIZE := Vector2i(228, 228)
const EXPECTED_CASES := 160
const EXPECTED_LIMIT_CASES := 64
const RUNTIME_SOURCES := [
	"res://scripts/main.gd", "res://scripts/vertical_slice_main.gd", "res://scripts/mining_frame_family.gd",
	"res://scripts/mining_frame_contact.gd", "res://scripts/semantic_renderer.gd",
	"res://scripts/vertical_slice_pickaxe_side.gd", "res://scripts/vertical_slice_pickaxe_north.gd",
	"res://scripts/vertical_slice_pickaxe_south.gd",
	"res://assets/art/e5_pickaxe/north/corpo.png", "res://assets/art/e5_pickaxe/north/mangas.png",
	"res://assets/art/action_v6/mining_publication.json",
]

var rows: Array[Dictionary] = []
var failures: Array[String] = []
var output := ""
var mode := ""
var route := ""
var approaches := ""
var probe_cases := PackedStringArray()
var capture := false
var rectangle_observer := Observer.new()
var checks := 0
var sources_at_start: Dictionary = {}


func _start() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E5_TEST_APPDATA").replace("\\", "/").simplify_path()
	var userdata := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	mode = OS.get_environment("LUNAVALE_E5_PICKAXE_MODE")
	if mode.is_empty():
		mode = "baseline"
	route = OS.get_environment("LUNAVALE_E5_PICKAXE_ROUTE")
	if route.is_empty():
		route = "expansion"
	approaches = OS.get_environment("LUNAVALE_E5_PICKAXE_APPROACHES")
	if approaches.is_empty():
		approaches = "perimeter"
	probe_cases = OS.get_environment("LUNAVALE_E5_PICKAXE_PROBE").split(",", false)
	capture = OS.get_environment("LUNAVALE_E5_PICKAXE_CAPTURE") == "1"
	output = sandbox.path_join("pickaxe-matrix-" + mode)
	if approaches == "diagonal-limit":
		output += "-diagonal-limit"
	if not probe_cases.is_empty():
		output += "-probe"
	if sandbox.is_empty() or not userdata.begins_with(sandbox + "/") \
			or OS.get_cmdline_user_args() != PackedStringArray(["--e3-preview", "--e5-playtest=campanha-a"]) \
			or mode not in ["baseline", "candidate", "release"] or route not in ["expansion", "normal"] \
			or approaches not in ["perimeter", "diagonal-limit"] \
			or (not probe_cases.is_empty() and mode != "candidate") \
			or (capture and DisplayServer.get_name() == "headless") \
			or DirAccess.dir_exists_absolute(output) or DirAccess.make_dir_recursive_absolute(output) != OK:
		push_error("Use um perfil Godot inédito com modo baseline, candidate ou release. Captura requer renderização gráfica.")
		quit(2)
		return
	print("PICKAXE MATRIX OUTPUT: " + output)
	sources_at_start = _source_hashes()
	var game := root.get_node("Game")
	var scene := _open_scene(game)
	if scene == null:
		quit(2)
		return
	scene.set_process(false)
	if scene.music != null:
		scene.music.set_volume(0)
	var driver := Driver.new(scene)
	if await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"):
		_stock_fixture_tools(1 << 3)
		if mode == "baseline":
			scene.cardinal_tools_enabled = false
		var cardinal: bool = scene.uses_cardinal_tool_visuals("pickaxe")
		if _check(cardinal == (mode != "baseline"), "Modo cardinal difere da seleção pedida."):
			await _matrix(scene, game, driver)
	else:
		failures.append("A campanha não abriu através do título e prólogo.")
	driver.release_all()
	failures.append_array(driver.failures)
	var teardown := await Shutdown.shutdown(self, scene)
	_check(teardown.released, "A cena reteve recursos no encerramento.")
	await _finish(driver)


func _open_scene(game: Node) -> Node:
	if route == "expansion":
		_open_preview()
		return root.get_node_or_null("Lunavale")
	var directory := "user://playtests/e5/pickaxe-matrix"
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		return null
	game.save_override = directory.path_join("state.json")
	var scene: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	return scene


func _matrix(scene: Node, game: Node, driver: RefCounted) -> void:
	scene.set_region("stone", Grid.center(Vector2i(28, 18)), false)
	var starter_state: Dictionary = game.pack().duplicate(true)
	var production_observer: Observer = scene._mining_frame_contact
	for size: Vector2i in SHAPES:
		scene._mining_frame_contact = production_observer
		if not _surface(scene, size):
			continue
		if RECTANGLES.has(size):
			scene._mining_frame_contact = rectangle_observer
		var origin := Vector2i(32, 18) if size == Vector2i.ONE else Vector2i(29, 18)
		var bounds := Rect2i(origin, size)
		var resource := {
			"id": "e5_pickaxe_matrix", "tile_origin": origin, "tile_size": size,
			"kind": "copper" if size == Vector2i(2, 2) else "stone", "hp": HP,
			"pos": (Vector2(origin) + Vector2(size) * 0.5) * float(Grid.SIZE),
		}
		scene.world.resources.clear()
		scene.world.resources.append(resource)
		scene.world.refresh_resource_navigation()
		var geometry: Dictionary = scene.tile_resource_pose(resource)
		if not _check(geometry.get("valid", false), "Geometria indisponível para %s." % str(size)):
			continue
		var approach := bounds.grow(1)
		for y: int in range(approach.position.y, approach.end.y):
			for x: int in range(approach.position.x, approach.end.x):
				var outside := Vector2i(x, y)
				if bounds.has_point(outside):
					continue
				var cell := outside.clamp(bounds.position, bounds.end - Vector2i.ONE)
				var step := cell - outside
				if approaches == "diagonal-limit" and (step.x == 0 or step.y == 0):
					continue
				for tier in range(MATERIALS.size()):
					var direction: String = scene.actor_direction(Vector2(step))
					var label := _case_label(size, direction, cell, tier)
					if not probe_cases.is_empty() and label not in probe_cases:
						continue
					if not _check(game.unpack(starter_state.duplicate(true)), "Progresso de bancada inválido."):
						scene._mining_frame_contact = production_observer
						return
					await _cycle(scene, game, driver, resource, geometry, cell, step, tier)
					scene.cancel_tool_action()
	scene._mining_frame_contact = production_observer


func _surface(scene: Node, size: Vector2i) -> bool:
	if not _check(scene.clear_tile_resource_review().valid, "A revisão anterior de superfície ainda está ocupada."):
		return false
	if not RECTANGLES.has(size):
		return true
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(RECTANGLES[size]))
	if not _check(raw is Dictionary and raw.fixture == false, "Fonte nativa de retângulo inválida."):
		return false
	if not _check(scene.configure_tile_resource_review([raw]).valid, "Perfil nativo de retângulo recusado."):
		return false
	# The original artwork excludes shadows from the PNG. The normal runtime
	# contact observer only covers published surfaces, so test these separately.
	var surface := {
		"native_canvas": Vector2(raw.native_canvas[0], raw.native_canvas[1]), "source": raw.path,
		"source_sha256": raw.source_sha256, "variant_id": raw.variant_id,
		"shadow_policy": "authored_source_has_no_shadow_layer", "excluded_native_rects": [],
	}
	return _check(rectangle_observer.configure_surfaces([surface]), "Observador de retângulo recusou a fonte nativa.")


func _cycle(scene: Node, game: Node, driver: RefCounted, resource: Dictionary, geometry: Dictionary,
		cell: Vector2i, step: Vector2i, tier: int) -> void:
	var direction: String = scene.actor_direction(Vector2(step))
	var expected_view := "up" if step.y < 0 else "down" if step.y > 0 else direction
	var shape: Vector2i = geometry.tile_size
	var label := _case_label(shape, direction, cell, tier)
	var row := {"case": label, "shape": "%dx%d" % [shape.x, shape.y], "input_view": direction,
		"material": MATERIALS[tier], "tier": tier, "cell": str(cell), "footprint": str(Grid.footprint(resource)),
		"surface": geometry.source, "surface_sha256": geometry.source_sha256, "surface_review": geometry.review_status,
		"function": false, "visible_contact": false, "visual_view": "", "expected_view": expected_view, "poses": [],
	}
	rows.append(row)
	var center := Grid.center(cell - step)
	var heading := Vector2(step).normalized()
	var distance_multiplier := 14.5 if approaches == "diagonal-limit" else 8.0
	var start := center - (Vector2(step) if approaches == "diagonal-limit" else heading) * distance_multiplier
	if not _check(scene.world.walkable(start) and scene.world.walkable(center)
			and scene.world.has_mining_line_of_sight(center, Grid.center(cell), resource.id), label + ": acesso de bancada inválido"):
		return
	# Only initial stance and inventory are fixtures. The final approach,
	# aiming, strike, recovery and next movement go through the normal input path.
	game.equipment = 0
	game.equipment_levels["pickaxe"] = tier
	game.energy = 100.0
	game.action_rest = 30.0
	resource.hp = HP
	scene.hero = start
	game.player_pos = start
	scene.motion_transition.clear()
	scene.contact_marks.clear()
	scene.update_camera(0.0, true)
	scene.pointer_work_point = Vector2.INF
	await driver.tap_key(KEY_4)
	driver.steer(heading)
	for _tick: int in range(1 if approaches == "diagonal-limit" else 4):
		driver.step()
	driver.release_all()
	if not _check(Grid.cell_at(scene.hero) == cell - step and scene.motion_snapshot().direction == direction,
			label + ": entrada não chegou à postura esperada"):
		return
	var feet: Vector2 = scene.hero
	row.feet = [feet.x, feet.y]
	var sequence: int = scene.work_sequence
	await driver.mouse_click_world(Grid.center(cell))
	var target: Dictionary = scene.active_mining_contact
	var motion: Dictionary = scene.motion_snapshot()
	if not _check(target.get("resource_id", "") == resource.id and target.get("cell") == cell
			and target.get("footprint") == Grid.footprint(resource) and motion.get("equipment_kind") == "pickaxe"
			and scene.action_equipment_tier == tier and scene.actor_direction(scene.tool_action_facing) == direction
			and scene.work_sequence == sequence + 1, label + ": célula, direção lógica, material ou token mudou"):
		return
	var visual_view: String = motion.direction
	row.visual_view = visual_view
	var clock: float = scene.tool_timeline_contact()
	row.contact_seconds = clock
	var duration: float = scene.tool_timeline_duration()
	row.duration_seconds = duration
	var expected_time: float = Family.timing(direction).contact_seconds
	var result := _optical_contact(scene, motion, geometry, cell, scene._mining_frame_contact, clock)
	row.visible_contact = result.get("witness", false)
	row.contact_kind = result.get("kind", "")
	row.contact_reason = result.get("reason_code", "")
	row.point = str(result.get("point", Vector2.INF))
	row.native_feedback = not RECTANGLES.has(geometry.tile_size)
	var beat := ceili(expected_time / driver.dt - 0.0001)
	var expected_hp: int = HP - game.mining_force()
	var damage_time := -1
	var functional := _check(is_equal_approx(clock, expected_time), label + ": relógio do golpe mudou")
	var uninterrupted := true
	var drawable := true
	var unique_pose_keys: Dictionary = {}
	var first_recovery := -1
	var directory := output.path_join(label)
	if capture and not _check(DirAccess.make_dir_recursive_absolute(directory) == OK, label + ": pasta de quadros indisponível"):
		return
	for tick in range(FRAME_COUNT):
		motion = scene.motion_snapshot()
		var active: bool = scene.tool_action_timer > 0.0
		var fixed: bool = scene.hero == feet
		if active:
			if motion.direction != visual_view:
				functional = _check(false, label + ": vista mudou durante o ciclo")
			var authored: Dictionary = scene.semantic_action_pose("hero", feet, motion.vector, "pickaxe", motion.phase, 47.0, tier)
			var prepared: Dictionary = authored.get("prepared", {})
			var key: int = prepared.get("start_ms", -1)
			if capture and drawable and (key < 0 or not _drawable(scene, prepared)):
				drawable = _check(false, "%s: pose gráfica inválida no quadro %d" % [label, tick])
			if key >= 0 and not unique_pose_keys.has(key):
				unique_pose_keys[key] = true
				row.poses.append({"at_tick": tick, "source_key_ms": key,
					"body": _body_layers(prepared.get("commands", []))})
		elif first_recovery < 0:
			first_recovery = tick
		var points: int = game.get_resource_hp(resource.id, HP)
		if points != HP and damage_time < 0:
			damage_time = tick
		var hp_at_tick := expected_hp if tick >= beat else HP
		if uninterrupted and (not fixed or points != hp_at_tick):
			uninterrupted = _check(false, "%s: posição ou HP divergente no quadro %d (%d, esperado %d)" % [label, tick, points, hp_at_tick])
		if capture and not await _capture(scene, directory, tick):
			functional = _check(false, label + ": falha de captura gráfica")
		driver.step()
	row.effects_tick = damage_time
	row.recovered_tick = first_recovery
	var final: Dictionary = scene.motion_snapshot()
	functional = _check(first_recovery == ceili(duration / driver.dt - 0.0001) and final.equipment_kind.is_empty()
		and unique_pose_keys.size() >= 4 and scene.pending_tool_action.is_empty() and scene.active_mining_family == null
		and is_equal_approx(game.energy, 96.0) and not game.removed.has(resource.id),
		label + ": pose de recuperação, quadros, custo ou estado final divergente (%d, %d)" % [first_recovery, unique_pose_keys.size()]) and functional and uninterrupted and drawable
	driver.steer(-heading)
	driver.step()
	driver.release_all()
	functional = _check(scene.hero.distance_to(feet) > 0.1 and scene.motion_snapshot().direction == scene.actor_direction(-heading),
		label + ": próxima caminhada não recuperou a entrada direcional") and functional
	row["function"] = functional


func _case_label(shape: Vector2i, direction: String, cell: Vector2i, tier: int) -> String:
	return "%dx%d_%s_%d_%d_%s" % [shape.x, shape.y, direction, cell.x, cell.y, MATERIALS[tier]]


func _drawable(scene: Node, pose: Dictionary) -> bool:
	var family: Variant = scene.active_mining_family
	if family == null or not pose.has("commands"):
		return false
	# Match Main's drawing resolver. Supplemental CPU-only sources must not make
	# a missing imported atlas look as if it rendered in the real scene.
	var drawn := Renderer.resolve_commands(pose.commands, scene._frame_texture_for.bind(family))
	return not drawn.is_empty()


func _optical_contact(scene: Node, motion: Dictionary, geometry: Dictionary, cell: Vector2i,
		observer: Observer, clock: float) -> Dictionary:
	var family: Variant = scene.active_mining_family
	if family == null:
		return {"reason_code": "mining_family_missing"}
	var phase: float = family.visual_phase_for_elapsed(clock)
	var authored: Dictionary = scene.semantic_action_pose("hero", scene.hero, motion.vector, "pickaxe", phase, 47.0, motion.equipment_tier)
	var pose: Dictionary = authored.get("prepared", {}).duplicate()
	var head: Dictionary = pose.get("contact_head", family.contact_head())
	var bounds := Grid.rect(cell)
	var authored_bounds: Rect2 = pose.get("contact_bounds", Rect2())
	if authored_bounds.has_area():
		bounds = bounds.intersection(authored_bounds)
	if not bounds.has_area():
		return {"reason_code": "contact_bounds_outside_target_cell"}
	pose.contact_bounds = bounds
	return observer.evaluate(pose, head, geometry, scene.hero.y, scene._frame_texture_for.bind(family))


func _body_layers(commands: Array) -> Array:
	var body: Array = []
	for layer: Dictionary in commands:
		if layer.kind == "body":
			body.append({"source": layer.path, "rectangle": str(layer.source), "depth": layer.depth})
	return body


func _capture(scene: Node2D, directory: String, tick: int) -> bool:
	scene.queue_redraw()
	await process_frame
	RenderingServer.force_draw(false)
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		return false
	var at := Vector2i((scene.get_global_transform_with_canvas() * scene.hero).round())
	var minimum := (at - CAPTURE_SIZE / 2).clamp(Vector2i.ZERO, image.get_size() - CAPTURE_SIZE)
	var crop := image.get_region(Rect2i(minimum, CAPTURE_SIZE))
	return crop.save_png(directory.path_join("%03d.png" % tick)) == OK


func _check(condition: bool, failure: String) -> bool:
	checks += 1
	if not condition:
		failures.append(failure)
	return condition


func _finish(driver: RefCounted) -> void:
	var mechanical := rows.filter(func(row: Dictionary) -> bool: return row["function"]).size()
	var cardinal := rows.filter(func(row: Dictionary) -> bool: return row.visual_view in CARDINALS and row.visual_view == row.expected_view).size()
	var contact := rows.filter(func(row: Dictionary) -> bool: return row.visible_contact).size()
	var direct_contact := rows.filter(func(row: Dictionary) -> bool: return row.get("contact_kind", "") in ["edge", "overlap"]).size()
	var total := EXPECTED_LIMIT_CASES if approaches == "diagonal-limit" else EXPECTED_CASES
	if not probe_cases.is_empty():
		total = probe_cases.size()
	_check(rows.size() == total and mechanical == total, "Cobertura mecânica incompleta (%d/%d)." % [mechanical, rows.size()])
	var visual_ready := cardinal == total and direct_contact == total
	if mode != "baseline":
		_check(visual_ready, "Contato direto ou vista cardinal incompletos (%d/%d)." % [direct_contact, cardinal])
	var sources_at_end := _source_hashes()
	if mode == "release":
		_check(sources_at_start == sources_at_end, "Os scripts mudaram durante a captura da versão candidata.")
	var report := {
		"mode": mode, "route": route, "approaches": approaches, "diagnostic_cases": probe_cases,
		"checks": checks, "scenarios": rows.size(), "functional_passes": mechanical,
		"cardinal_passes": cardinal, "contact_passes": contact, "direct_contact_passes": direct_contact,
		"visual_witness_complete": visual_ready, "sources_at_start": sources_at_start, "sources_at_end": sources_at_end,
		"artistic_review": "separate_human_raster_review_required", "visual_review_frames": capture,
		"frames_per_case": FRAME_COUNT if capture else 0, "input_events": driver.event_count,
		"update_hz": 60, "failures": failures, "cases": rows,
	}
	var directory_error := DirAccess.make_dir_recursive_absolute(output)
	if directory_error != OK:
		push_error("Não foi possível criar %s (%s)." % [output, error_string(directory_error)])
		quit(2)
		return
	var file := FileAccess.open(output.path_join("matrix.json"), FileAccess.WRITE)
	if file == null:
		push_error("Não foi possível gravar a matriz em %s (%s)." % [output, error_string(FileAccess.get_open_error())])
		quit(2)
		return
	file.store_string(JSON.stringify(report, "\t") + "\n")
	file.close()
	for failure: String in failures.slice(0, 15):
		print("PICKAXE MATRIX FAIL: " + failure)
	print("PICKAXE MATRIX %s | cenário=%s/%s/%s | função=%d/%d | cardinais=%d/%d | contato visível=%d/%d | %s" %
		["PASS" if failures.is_empty() else "FAIL", mode, route, approaches, mechanical, total, cardinal, total, contact, total, output])
	quit(0 if failures.is_empty() else 1)


func _source_hashes() -> Dictionary:
	var hashes: Dictionary = {get_script().resource_path: FileAccess.get_sha256(get_script().resource_path)}
	for path: String in RUNTIME_SOURCES:
		if FileAccess.file_exists(path):
			hashes[path] = FileAccess.get_sha256(path)
	return hashes
