extends SceneTree
## South withdrawal source only. There is no fishing session in this gallery.
const Source = preload("res://scripts/review/rod_south_exit_source01.gd")
const FREEZE := "res://docs/evidence/e1_rod_s_exit_20261102/source_freeze01.json"
const SHEET_SIZE := Vector2i(960, 690)

var reader: RefCounted
var output := ""
var capture := false
var checks := 0
var failures: Array[String] = []
var images: Array[Dictionary] = []
var focus_lost := false
var before: Dictionary = {}

class Gallery extends Node2D:
	var reader: RefCounted
	var time := 0.0
	var chronology := false
	var drawn := 0

	func _draw() -> void:
		drawn = 0
		draw_rect(Rect2(0, 0, 960, 690), Color("263b36"))
		draw_string(ThemeDB.fallback_font, Vector2(18, 28), "Vara sul | recolhimento | fonte", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
		for i: int in range(Source.IDS.size()):
			var id: String = Source.IDS[i]
			var path: Dictionary = reader.paths[id]
			if chronology:
				for j: int in range(path.times_ms.size()):
					var feet := Vector2(200 + 110 * j, 100 + 69 * i)
					_draw_key(id, float(path.times_ms[j]) / 1000.0, feet)
			else:
				var feet := Vector2(160 + 320 * (i % 3), 170 + 213 * floori(float(i) / 3.0))
				_draw_key(id, time, feet)

	func _draw_key(id: String, sample_time: float, feet: Vector2) -> void:
		var pose: Dictionary = reader.prepare_path(id, sample_time, feet, 47.0)
		if reader.draw_pose(self, pose):
			drawn += 1
		draw_string(ThemeDB.fallback_font, feet + Vector2(-38, 14), "%s %s %.0fms" % [id, pose.get("pose_id", "?"), sample_time * 1000.0], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)

func hashes() -> Dictionary:
	var result: Dictionary = {}
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if freeze is Dictionary and freeze.get("pins") is Dictionary:
		for path: String in freeze.pins:
			result[path] = FileAccess.get_sha256(path)
	return result

func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture":
			capture = true
		elif arg.begins_with("--evidence-root="):
			output = arg.trim_prefix("--evidence-root=")
	if output.is_empty():
		push_error("Fresh --evidence-root required")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(output)
	before = hashes()
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	check(freeze is Dictionary and freeze.get("pins") == before and not before.is_empty(), "Source cohort exact before run")
	reader = Source.new()
	check(reader.valid, "South withdrawal source configured: " + reader.error)
	if not reader.valid:
		finish()
		return
	check(reader.loads == 1 and reader.texture_loads == 23 and reader.textures.size() == 49, "One load, 26 shared, 22 new layers and one literal idle")
	check(reader.paths.size() == 9 and reader.poses.size() == 9, "Nine source paths and eight active poses plus idle")
	check(reader.select_path(-1) == "" and reader.select_path(8) == "" and reader.select_path(6, true) == "", "Unsupported entries refused")
	check(reader.key_for_elapsed("catchK7", -0.01) == -1 and reader.key_for_elapsed("catchK7", INF) == -1, "Invalid times refused")
	var held: Dictionary = reader.textures.duplicate()
	for i: int in range(Source.IDS.size()):
		check_path(Source.IDS[i], mini(i, 7), i == 8)
	check(reader.textures == held, "Preparation preserves strong resource identities")
	if capture and failures.is_empty():
		await capture_source()
	finish()

func check_path(id: String, entry: int, caught: bool) -> void:
	var path: Dictionary = reader.paths[id]
	var duration: float = float(path.duration_ms) / 1000.0
	check(reader.select_path(entry, caught) == id, id + " native terminal binding")
	for key: int in range(path.times_ms.size()):
		var time := float(path.times_ms[key]) / 1000.0
		check(reader.key_for_elapsed(id, time) == key, id + " exact key boundary")
		if key > 0:
			check(reader.key_for_elapsed(id, time - 0.000001) == key - 1, id + " previous key until boundary")
		for feet: Vector2 in [Vector2.ZERO, Vector2(123.125, 291.375), Vector2(-18.5, 39.75)]:
			for height: float in [47.0, 56.0]:
				var pose: Dictionary = reader.prepare_path(id, time, feet, height)
				check(pose.get("valid", false), id + " finite draw at each key")
				if not pose.get("valid", false):
					continue
				check(pose.exit_frame == key and pose.pose_id == path.pose_ids[key], id + " prepared index")
				if key == 0:
					var cast_time: float = float(Source.SouthCast.START_MS[entry]) / 1000.0
					var cast: Dictionary = reader.cast.prepare(cast_time, feet, height)
					check(pose.commands == cast.commands, id + " exact accepted entry commands")
				elif key == path.times_ms.size() - 1:
					var idle: Dictionary = pose.commands[0]
					var factor := height / 56.0
					check(pose.commands.size() == 1 and idle.path == Source.SOUTH_IDLE, id + " literal S idle, no tool")
					check(idle.destination == Rect2((feet - Vector2(32, 60) * factor).round(), (Vector2(64, 64) * factor).round()), id + " native idle registration")
					check(reader.prepare_path(id, duration + 9.0, feet, height).commands == pose.commands, id + " no replay after idle")
				else:
					check(pose.commands.size() == 5 and pose.primary_error <= 2.0 and (not pose.secondary_active or pose.secondary_error <= 2.0), id + " rigid registered tool and hands")
					check((pose.commands[0].kind == "equipment") == (pose.pose_id == "N"), id + " authored stow depth")
	for rate: int in [30, 60, 144]:
		var visited: Dictionary = {}
		for tick: int in range(ceili(duration * rate) + 1):
			visited[reader.key_for_elapsed(id, float(tick) / rate)] = true
		check(visited.size() == path.times_ms.size(), id + " visits every key at " + str(rate))

func focus_out() -> void:
	focus_lost = true

func save_frame(gallery: Gallery, name: String, count: int) -> void:
	gallery.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(not focus_lost and DisplayServer.window_is_focused(), "Focused native readback")
	check(gallery.drawn == count, "Every sampled source pose drawn")
	if focus_lost:
		return
	var path := output + "/" + name + ".png"
	check(root.get_texture().get_image().save_png(path) == OK, "Native readback saved")
	images.append({"path": path, "sha256": FileAccess.get_sha256(path)})

func capture_source() -> void:
	root.size = SHEET_SIZE
	root.content_scale_size = SHEET_SIZE
	root.title = "Lunavale - recolhimento sul - fonte DEBUG"
	root.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var stable := 0
	for tick: int in range(120):
		if tick % 30 == 0:
			DisplayServer.window_move_to_foreground()
			root.grab_focus()
		await process_frame
		stable = stable + 1 if DisplayServer.window_is_focused() else 0
		if stable >= 8:
			break
	check(stable >= 8, "Stable focused source window")
	if stable < 8:
		return
	root.focus_exited.connect(focus_out)
	var gallery := Gallery.new()
	gallery.reader = reader
	gallery.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(gallery)
	gallery.chronology = true
	var total := 0
	for id: String in Source.IDS:
		total += reader.paths[id].times_ms.size()
	await save_frame(gallery, "all_paths_native47", total)
	gallery.chronology = false
	for tick: int in range(19):
		if focus_lost:
			break
		gallery.time = float(tick) / 60.0
		await save_frame(gallery, "source_playback_%02d" % tick, Source.IDS.size())
	root.focus_exited.disconnect(focus_out)

func finish() -> void:
	var after := hashes()
	check(before == after, "Source bytes unchanged")
	var report := {
		"schema": "lv_rod_s_exit_source_native01",
		"passed": failures.is_empty(),
		"checks": checks,
		"failures": failures,
		"focus_lost": focus_lost,
		"capture": capture,
		"images": images,
		"before": before,
		"after": after,
		"normal_publication": false,
	}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print(JSON.stringify({"checks": checks, "failures": failures.size(), "PNG": images.size()}))
	quit(0 if failures.is_empty() else 1)

