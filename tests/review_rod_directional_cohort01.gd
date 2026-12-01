extends SceneTree
## Native source cohort for the six new directional profiles. No Main or sessions.
const Source = preload("res://scripts/review/rod_directional_source01.gd")
const MANIFEST := "res://docs/evidence/e1_rod_diagonal_source_20261111/native_profiles01.json"
const DIMENSIONS := Vector2i(1056, 730)

var output := ""
var capture := false
var checks := 0
var failures: Array[String] = []
var images: Array[Dictionary] = []
var readers: Array[RefCounted] = []
var summaries: Array[Dictionary] = []
var before: Dictionary = {}
var focused_out := false

class Sheet extends Node2D:
	var sources: Array[RefCounted] = []
	var stage := 0
	var time := 0.0
	var drawn := 0

	func _draw() -> void:
		drawn = 0
		draw_rect(Rect2(0, 0, 1056, 730), Color("263b36"))
		draw_string(ThemeDB.fallback_font, Vector2(15, 25), "Vara | fontes direcionais", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
		for i: int in range(sources.size()):
			var reader: RefCounted = sources[i]
			var y := 130 + i * 112
			draw_string(ThemeDB.fallback_font, Vector2(15, y - 22), reader.direction, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
			if stage == 0:
				for key: int in range(8):
					var feet := Vector2(166 + 114 * key, y)
					var seconds := float(Source.START_MS[key]) / 1000.0
					_draw_key(reader, reader.prepare(seconds, feet), feet, "%dms" % Source.START_MS[key])
			elif stage == 1:
				var route: Dictionary = reader.paths.catchK7
				for key: int in range(route.times_ms.size()):
					var feet := Vector2(166 + 114 * key, y)
					var seconds := float(route.times_ms[key]) / 1000.0
					_draw_key(reader, reader.prepare_path("catchK7", seconds, feet), feet, "%dms" % route.times_ms[key])
			else:
				for key: int in range(Source.ExitClock.IDS.size()):
					var id: String = Source.ExitClock.IDS[key]
					var feet := Vector2(150 + 104 * key, y)
					_draw_key(reader, reader.prepare_path(id, time, feet), feet, id)

	func _draw_key(reader: RefCounted, pose: Dictionary, feet: Vector2, label: String) -> void:
		if reader.draw_pose(self, pose):
			drawn += 1
		draw_string(ThemeDB.fallback_font, feet + Vector2(-25, 18), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)

func hashes(pins: Dictionary) -> Dictionary:
	var found: Dictionary = {}
	for path: String in pins:
		found[path] = FileAccess.get_sha256(path)
	return found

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
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	if not raw is Dictionary or raw.get("schema") != "lv_rod_native_directional_cohort01" or not raw.get("pins") is Dictionary or not raw.get("profiles") is Array:
		check(false, "Directional manifest schema")
		finish({})
		return
	before = hashes(raw.pins)
	check(before == raw.pins and not before.is_empty(), "Fixed directional source cohort")
	check(raw.profiles.size() == 6, "Six new directional profiles")
	var seen: Dictionary = {}
	for row: Dictionary in raw.profiles:
		var reader := Source.new()
		var valid := reader.configure(row.profile, row.sha256, row.view)
		check(valid and not seen.has(row.view), row.view + " profile loaded once: " + reader.error)
		if not valid:
			continue
		seen[row.view] = true
		readers.append(reader)
		check(reader.textures.size() == row.textures and reader.poses.size() == 17 and reader.paths.size() == 9, row.view + " finite sources")
		check_profile(reader)
		summaries.append({"view": row.view, "textures": reader.textures.size(), "poses": reader.poses.size(), "paths": reader.paths.size()})
	if capture and failures.is_empty():
		await capture_source()
	finish(raw.pins)

func check_profile(reader: RefCounted) -> void:
	var cache: Dictionary = reader.textures.duplicate()
	var at := Vector2(123.125, 291.375)
	var prefix: String = reader.direction + " "
	var held: Dictionary = reader.prepare(0.48, at)
	var later: Dictionary = reader.prepare(19.0, at)
	check(held.get("valid", false) and held.get("commands") == later.get("commands"), prefix + " hold does not recast")
	for hz: int in [30, 60, 144]:
		var cast_seen: Dictionary = {}
		for tick: int in range(ceili(0.52 * hz) + 1):
			var pose: Dictionary = reader.prepare(float(tick) / hz, at)
			check(pose.get("valid", false), prefix + " scheduled cast at " + str(hz))
			cast_seen[pose.get("frame", -1)] = true
		check(cast_seen.size() == 8 and not cast_seen.has(-1), prefix + " every cast pose at " + str(hz))
		for i: int in range(Source.ExitClock.IDS.size()):
			var id: String = Source.ExitClock.IDS[i]
			var row: Dictionary = reader.paths[id]
			var visited: Dictionary = {}
			for tick: int in range(ceili(float(row.duration_ms) / 1000.0 * hz) + 1):
				var pose: Dictionary = reader.prepare_path(id, float(tick) / hz, at)
				check(pose.get("valid", false), prefix + id + " scheduled withdrawal")
				visited[pose.get("exit_frame", -1)] = true
			check(visited.size() == row.times_ms.size() and not visited.has(-1), prefix + id + " every path pose at " + str(hz))
	for height: float in [47.0, 56.0]:
		for feet: Vector2 in [at, Vector2(-19.75, 36.125)]:
			for i: int in range(Source.ExitClock.IDS.size()):
				var id: String = Source.ExitClock.IDS[i]
				check(reader.select_path(mini(i, 7), i == 8) == id, prefix + id + " terminal route")
				var cast: Dictionary = reader.prepare(float(Source.START_MS[mini(i, 7)]) / 1000.0, feet, height)
				var enter: Dictionary = reader.prepare_path(id, 0.0, feet, height)
				var rest: Dictionary = reader.prepare_path(id, 1.0, feet, height)
				check(cast.get("valid", false) and enter.get("valid", false) and cast.get("commands") == enter.get("commands"), prefix + id + " same rendered entry")
				var commands: Array = rest.get("commands", [])
				var factor := height / 56.0
				var expected := Rect2((feet - Vector2(32, 60) * factor).round(), (Vector2(64, 64) * factor).round())
				check(commands.size() == 1 and commands[0].path == Source.IDLE_ROOT + reader.direction + "/00.png" and commands[0].destination == expected, prefix + id + " exact directional idle")
	check(reader.select_path(-1) == "" and reader.select_path(6, true) == "" and not reader.prepare(INF, at).valid, prefix + " invalid time and entry refused")
	check(cache == reader.textures, prefix + " strong resources preserved")

func focus_out() -> void:
	focused_out = true

func save_frame(sheet: Sheet, name: String, count: int) -> void:
	sheet.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(not focused_out and DisplayServer.window_is_focused(), "Focused native directional readback")
	check(sheet.drawn == count, "Every displayed directional source draw")
	if focused_out:
		return
	var path := output + "/" + name + ".png"
	check(root.get_texture().get_image().save_png(path) == OK, "Native directional readback saved")
	images.append({"path": path, "sha256": FileAccess.get_sha256(path)})

func capture_source() -> void:
	root.size = DIMENSIONS
	root.content_scale_size = DIMENSIONS
	root.title = "Lunavale - vara - seis fontes direcionais DEBUG"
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
	check(stable >= 8, "Stable focused directional gallery")
	if stable < 8:
		return
	root.focus_exited.connect(focus_out)
	var sheet := Sheet.new()
	sheet.sources = readers
	root.add_child(sheet)
	await save_frame(sheet, "cast_six_native47", 48)
	sheet.stage = 1
	await save_frame(sheet, "catch_six_native47", 42)
	sheet.stage = 2
	for tick: int in range(19):
		if focused_out:
			break
		sheet.time = float(tick) / 60.0
		await save_frame(sheet, "withdrawal_six_%02d" % tick, 54)
	root.focus_exited.disconnect(focus_out)

func finish(pins: Dictionary) -> void:
	var after := hashes(pins)
	check(before == after, "Directional source bytes unchanged")
	var report := {
		"schema": "lv_rod_native_directional_cohort_report01", "passed": failures.is_empty(),
		"checks": checks, "failures": failures, "before": before, "after": after,
		"views": summaries, "images": images, "focus_lost": focused_out,
		"capture": capture, "normal_publication": false,
	}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print(JSON.stringify({"checks": checks, "failures": failures.size(), "PNG": images.size()}))
	quit(0 if failures.is_empty() else 1)

