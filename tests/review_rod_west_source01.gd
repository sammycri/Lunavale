extends SceneTree
## Native source check for the authored west rod. No Main or FishingSession.
const Source = preload("res://scripts/review/rod_directional_source01.gd")
const PROFILE := "res://assets/art/action_v6/rod_directional01/west01/fixture01.json"
const SHA := "c25f257146f785b69a85e507fbcabcbd7d0fbc31ed80a61d37813065597ac9f6"
const FREEZE := "res://docs/evidence/e1_rod_west_source_20261111/source_freeze01.json"
const SIZE := Vector2i(960, 690)

var reader: RefCounted
var output := ""
var capture := false
var focused_out := false
var checks := 0
var failures: Array[String] = []
var images: Array[Dictionary] = []
var before: Dictionary = {}

class Sheet extends Node2D:
	var reader: RefCounted
	var exits := false
	var count := 0

	func _draw() -> void:
		count = 0
		draw_rect(Rect2(0, 0, 960, 690), Color("263b36"))
		draw_string(ThemeDB.fallback_font, Vector2(18, 29), "Vara oeste | fonte", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
		if not exits:
			for key: int in range(8):
				var feet := Vector2(120 + 240 * (key % 4), 230 + 280 * floori(float(key) / 4.0))
				var time := float(Source.START_MS[key]) / 1000.0
				_show(reader.prepare(time, feet), feet, "%dms" % Source.START_MS[key])
			return
		for i: int in range(Source.ExitClock.IDS.size()):
			var id: String = Source.ExitClock.IDS[i]
			var path: Dictionary = reader.paths[id]
			for key: int in range(path.times_ms.size()):
				var feet := Vector2(160 + 116 * key, 100 + 69 * i)
				var time := float(path.times_ms[key]) / 1000.0
				_show(reader.prepare_path(id, time, feet), feet, "%s %dms" % [id, path.times_ms[key]])

	func _show(pose: Dictionary, feet: Vector2, label: String) -> void:
		if reader.draw_pose(self, pose):
			count += 1
		draw_string(ThemeDB.fallback_font, feet + Vector2(-38, 12), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)

func _initialize() -> void:
	run.call_deferred()

func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures.append(label)
		push_error(label)

func hashes() -> Dictionary:
	var pins: Variant = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	var result: Dictionary = {}
	if pins is Dictionary and pins.get("pins") is Dictionary:
		for path: String in pins.pins:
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
	check(freeze is Dictionary and freeze.get("pins") == before and not before.is_empty(), "Fixed west sources")
	reader = Source.new()
	var valid: bool = reader.configure(PROFILE, SHA, "left")
	check(valid, "West source configured: " + reader.error)
	if not valid:
		finish()
		return
	check(reader.textures.size() == 49 and reader.poses.size() == 17 and reader.paths.size() == 9, "Single strong cache for both stages")
	var textures: Dictionary = reader.textures.duplicate()
	for height: float in [47.0, 56.0]:
		for feet: Vector2 in [Vector2.ZERO, Vector2(123.125, 291.375), Vector2(-18.5, 39.75)]:
			check_full_clock(feet, height)
	check(reader.textures == textures, "Prepared draws keep resource identities")
	if capture and failures.is_empty():
		await capture_source()
	finish()

func check_full_clock(feet: Vector2, height: float) -> void:
	for key: int in range(8):
		var time := float(Source.START_MS[key]) / 1000.0
		var pose: Dictionary = reader.prepare(time, feet, height)
		check_active(pose, "cast " + str(key))
		check(pose.get("frame") == key and pose.get("line_tip") is Vector2 and pose.get("body_rect") is Rect2, "Cast context output")
		if key > 0:
			check(reader.frame_for_elapsed(time - 0.000001) == key - 1, "Cast stable before key boundary")
	var hold: Dictionary = reader.prepare(0.48, feet, height)
	var long_hold: Dictionary = reader.prepare(5.0, feet, height)
	check(hold.get("valid", false) and hold.get("commands") == long_hold.get("commands"), "Long hold does not recast")
	for i: int in range(Source.ExitClock.IDS.size()):
		var id: String = Source.ExitClock.IDS[i]
		var entry := mini(i, 7)
		var path: Dictionary = reader.paths[id]
		check(reader.select_path(entry, i == 8) == id, "Selected " + id)
		for key: int in range(path.times_ms.size()):
			var time := float(path.times_ms[key]) / 1000.0
			var pose: Dictionary = reader.prepare_path(id, time, feet, height)
			check(pose.get("valid", false) and pose.get("exit_frame") == key and pose.get("pose_id") == path.pose_ids[key], id + " exact step")
			if key == 0:
				var cast: Dictionary = reader.prepare(float(Source.START_MS[entry]) / 1000.0, feet, height)
				check(pose.get("commands") == cast.get("commands"), id + " exact cast-entry commands")
			elif key == path.times_ms.size() - 1:
				var commands: Array = pose.get("commands", [])
				check(commands.size() == 1 and commands[0].path == Source.IDLE_ROOT + "left/00.png", id + " literal idle with no gear")
			else:
				check_active(pose, id)

func check_active(pose: Dictionary, label: String) -> void:
	check(pose.get("valid", false), label + " prepared")
	if not pose.get("valid", false):
		return
	check(pose.commands.size() == 5, label + " four body layers and one rod")
	check(pose.primary_error <= 2.0 and (not pose.secondary_active or pose.secondary_error <= 2.0), label + " registered hands")
	check(pose.working_edge.distance_to(pose.line_tip) <= 0.001, label + " rigid line-tip anchor")

func focus_out() -> void:
	focused_out = true

func save_sheet(sheet: Sheet, file: String, expected: int) -> void:
	sheet.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(not focused_out and DisplayServer.window_is_focused() and sheet.count == expected, "Focused complete source sheet")
	var path := output + "/" + file + ".png"
	check(root.get_texture().get_image().save_png(path) == OK, "Source sheet captured")
	images.append({"path": path, "sha256": FileAccess.get_sha256(path)})

func capture_source() -> void:
	root.size = SIZE
	root.content_scale_size = SIZE
	root.title = "Lunavale - vara oeste - fonte DEBUG"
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
	var sheet := Sheet.new()
	sheet.reader = reader
	root.add_child(sheet)
	await save_sheet(sheet, "west_cast", 8)
	sheet.exits = true
	var total := 0
	for id: String in Source.ExitClock.IDS:
		total += reader.paths[id].times_ms.size()
	await save_sheet(sheet, "west_withdrawal", total)
	root.focus_exited.disconnect(focus_out)

func finish() -> void:
	var after := hashes()
	check(before == after, "West source bytes unchanged")
	var report := {
		"schema": "lv_rod_west_source_native01", "passed": failures.is_empty(),
		"checks": checks, "failures": failures, "images": images,
		"before": before, "after": after, "focus_lost": focused_out,
		"capture": capture, "normal_publication": false,
	}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print(JSON.stringify({"checks": checks, "failures": failures.size(), "PNG": images.size()}))
	quit(0 if failures.is_empty() else 1)

