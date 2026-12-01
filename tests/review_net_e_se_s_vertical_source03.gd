extends "res://tests/review_net_se_vertical_source01.gd"
## Compares own E and S to the frozen SE reference. Source only, no controller or capture authority.
const Triptych = preload("res://scripts/review/net_e_se_s_vertical_source03.gd")
const TRIPTYCH_FREEZE = "res://docs/evidence/e1_net_e_s_vertical_20261112/source_freeze03.json"
const DIRS = ["right", "down_right", "down"]
var timing: Array[Dictionary] = []

class ViewPose extends Node2D:
	var source: RefCounted
	var direction: String
	var index: int
	var drawn := false

	func _draw() -> void:
		if index == -1:
			draw_texture_rect_region(source.idle_texture(direction), Rect2(53, 50, 54, 54), Rect2(0, 0, 64, 64))
			drawn = true
		else:
			drawn = source.draw_pose(self, source.prepare_key(direction, index, Vector2(80, 100)))

func _raster_view(source: RefCounted, direction: String, index: int) -> Image:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(160, 152)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var node := ViewPose.new()
	node.source = source
	node.direction = direction
	node.index = index
	viewport.add_child(node)
	root.add_child(viewport)
	for tick: int in range(4): await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	viewport.queue_free()
	if not check(node.drawn and image.get_size() == Vector2i(160, 152), "Native source viewport " + direction + "/" + str(index)):
		return Image.new()
	if not check(DisplayServer.window_is_focused() and not focus_lost, "Focus maintained " + direction + "/" + str(index)):
		return Image.new()
	return image

func _save_view(image: Image, direction: String, index: int) -> void:
	var leaf := direction + ("_normal47" if index == -1 else "_key%02d_actual47" % index)
	var path := output + "/" + leaf + ".png"
	if check(image.save_png(path) == OK, "Save native PNG " + leaf):
		records.append({"path": path, "sha256": FileAccess.get_sha256(path), "size": [160, 152],
			"direction": direction, "frame": index, "start_ms": Triptych.STARTS[index] if index >= 0 else -1})

func _logic_views(source: RefCounted) -> void:
	for direction: String in DIRS:
		for index: int in range(Triptych.STARTS.size()):
			var seconds := float(Triptych.STARTS[index]) / 1000.0
			for origin: Vector2 in ORIGINS:
				var pose: Dictionary = source.prepare(direction, seconds, origin)
				if not check(pose.get("valid", false) and pose.frame == index, "Exact source key/origin " + direction + "/" + str(index)):
					continue
				check(pose.primary_error <= 2.0 and pose.contact_error <= .708, "Rigid grip, aim and contact registration")
				check(pose.commands.size() == (1 if index in [0, 10] else 10), "Exact bookend or nine body layers and net")
			if index > 0:
				var before: Dictionary = source.prepare(direction, seconds - .000001, FEET)
				check(before.valid and before.frame == index - 1, "Previous key one microsecond before boundary")
		for rate: int in [30, 60, 144]:
			var sampled: Array[int] = []
			var descent: Array[Dictionary] = []
			for tick: int in range(ceili(.32 * rate) + 1):
				var seconds := float(tick) / rate
				var pose: Dictionary = source.prepare(direction, seconds, FEET)
				var expected := 0
				for index: int in range(Triptych.STARTS.size()):
					if seconds >= float(Triptych.STARTS[index]) / 1000.0: expected = index
				if not check(pose.valid and pose.frame == expected, "Fixed clock " + direction + "/" + str(rate) + "/" + str(tick)):
					continue
				if not sampled.has(expected):
					sampled.append(expected)
					if expected in [3, 4, 5, 6]:
						var edge: Vector2 = pose.working_edge
						descent.append({"key": expected, "seconds": seconds, "edge": [edge.x, edge.y]})
			check(descent.size() == 4, "Four distinct descent keys at " + str(rate))
			for index: int in range(1, descent.size()):
				var previous: Array = descent[index - 1].edge
				var current: Array = descent[index].edge
				check(absf(current[0] - previous[0]) <= 1.05 and current[1] > previous[1] and current[1] - previous[1] <= 13.0,
					"Opening descends on its aim column")
			timing.append({"direction": direction, "rate": rate, "samples": sampled, "descent": descent})
	for absent: String in ["left", "down_left", "up_left", "up", "up_right"]:
		check(not source.prepare(absent, 0, FEET).get("valid", false), "Unbuilt view is outside source scope")
	check(source.png_reads == 22 and source.images.size() == 22 and source.textures.size() == 22 and source.se_source.png_reads == 11,
		"Two complete sources cached once, unchanged eleven-source SE reference")

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture" and not capture: capture = true
		elif arg.begins_with("--evidence-root=") and output.is_empty(): output = arg.trim_prefix("--evidence-root=")
		else: quit(2); return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if (capture and DisplayServer.get_name() == "headless") or DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(TRIPTYCH_FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary:
		quit(2)
		return
	for path: String in freeze.pins: check(FileAccess.get_sha256(path) == freeze.pins[path], "Pin before " + path)
	var source: RefCounted = Triptych.new()
	if not check(source.valid, "Private E/S and unchanged SE reference: " + str(source.error)) or not failures.is_empty():
		_finish()
		return
	_logic_views(source)
	if capture and failures.is_empty():
		root.title = "Lunavale | rede vertical E / SE / S | fonte privada"
		if check(await _acquire_focus(), "Stable focus before source readbacks"):
			for direction: String in DIRS:
				var normal := await _raster_view(source, direction, -1)
				if normal.is_empty(): break
				_save_view(normal, direction, -1)
				for index: int in range(Triptych.STARTS.size()):
					var image := await _raster_view(source, direction, index)
					if image.is_empty(): break
					if index in [0, 10]: check(image.get_data() == normal.get_data(), "RGBA exact canonical idle " + direction)
					_save_view(image, direction, index)
			check(records.size() == 36 and not focus_lost, "All 36 native captures with continuous focus")
		focus_armed = false
	for path: String in freeze.pins: check(FileAccess.get_sha256(path) == freeze.pins[path], "Pin after " + path)
	_finish()

func _finish() -> void:
	var report := {
		"schema": "lv_net_e_se_s_vertical_source_native03", "passed": failures.is_empty(), "checks": checks,
		"capture": capture, "focus_lost": focus_lost, "failures": failures, "images": records, "timing": timing,
		"scope": "New private E/S source and unchanged SE. No Main, insect transaction, family acceptance or publication.",
	}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	if file == null: quit(2); return
	file.store_string(JSON.stringify(report, "\t", true, true))
	file.close()
	print(JSON.stringify({"checks": checks, "failures": failures.size(), "images": records.size()}))
	quit(0 if failures.is_empty() else 1)
