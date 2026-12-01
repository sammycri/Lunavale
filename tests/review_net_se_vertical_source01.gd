extends SceneTree
## One private source pilot. No Main scene, player Save, target or capture transaction.
const Source = preload("res://scripts/review/net_se_vertical_source01.gd")
const FREEZE = "res://docs/evidence/e1_net_se_vertical_20261111/source_freeze01.json"
const FEET = Vector2(80, 100)
const DIRECTION = "down_right"
const ORIGINS = [FEET, Vector2(120.25, 220.375), Vector2(17.125, 31.875)]

var output := ""
var capture := false
var checks := 0
var failures: Array[String] = []
var records: Array[Dictionary] = []
var focus_lost := false
var focus_armed := false

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)
	return ok

class Pose extends Node2D:
	var source: RefCounted
	var index: int
	var drawn := false
	func _draw() -> void:
		if index == -1:
			draw_texture_rect_region(source.textures[source.idle], Rect2(53, 50, 54, 54), Rect2(0, 0, 64, 64))
			drawn = true
		else:
			drawn = source.draw_pose(self, source.prepare_key(DIRECTION, index, FEET))

func _armed_loss() -> void:
	if focus_armed: focus_lost = true

func _acquire_focus() -> bool:
	root.focus_exited.connect(_armed_loss)
	var stable := 0
	for index: int in range(120):
		if index % 30 == 0:
			DisplayServer.window_move_to_foreground()
			root.grab_focus()
		await process_frame
		stable = stable + 1 if DisplayServer.window_is_focused() else 0
		if stable >= 8:
			focus_armed = true
			return true
	return false

func _raster(source: RefCounted, index: int) -> Image:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(160, 152)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var node := Pose.new()
	node.source = source
	node.index = index
	viewport.add_child(node)
	root.add_child(viewport)
	for tick: int in range(4): await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	viewport.queue_free()
	if not check(node.drawn and image.get_size() == Vector2i(160, 152), "Exact source viewport key " + str(index)): return Image.new()
	if not check(DisplayServer.window_is_focused() and not focus_lost, "Focus maintained key " + str(index)): return Image.new()
	return image

func _save(image: Image, name: String, index: int) -> void:
	var path := output + "/" + name + ".png"
	if check(image.save_png(path) == OK, "Save source PNG " + name):
		records.append({"path": path, "sha256": FileAccess.get_sha256(path), "size": [image.get_width(), image.get_height()],
			"frame": index, "start_ms": Source.STARTS[index] if index >= 0 else -1})

func _clock(source: RefCounted) -> void:
	for index: int in range(Source.STARTS.size()):
		var seconds := float(Source.STARTS[index]) / 1000.0
		check(Source.index_for_elapsed(seconds) == index and Source.index_for_elapsed(seconds + .000001) == index,
			"Exact/+1us key " + str(index))
		if index > 0: check(Source.index_for_elapsed(seconds - .000001) == index - 1, "Before key " + str(index))
	for rate: int in [30, 60, 144]:
		for tick: int in range(ceili(Source.DURATION * rate) + 1):
			var elapsed := float(tick) / rate
			var expected := 0
			for key: int in range(Source.STARTS.size()):
				if elapsed >= float(Source.STARTS[key]) / 1000.0: expected = key
			var pose: Dictionary = source.prepare(DIRECTION, elapsed, FEET)
			check(pose.get("valid", false) and pose.frame == expected, "Native source clock " + str(rate) + "/" + str(tick))
	check(Source.index_for_elapsed(-1) == 0 and Source.index_for_elapsed(10) == 10 and Source.index_for_elapsed(NAN) == -1,
		"Source time bounds")

func _logic(source: RefCounted) -> void:
	_clock(source)
	for index: int in range(Source.STARTS.size()):
		for feet: Vector2 in ORIGINS:
			var pose: Dictionary = source.prepare_key(DIRECTION, index, feet)
			if not check(pose.get("valid", false), "Valid key/origin " + str(index) + "/" + str(feet)): continue
			check(pose.primary_error <= 2.0 and pose.contact_error <= .708, "Rigid authored grip and mouth")
			check(pose.commands.size() == (1 if index in [0, 10] else 10), "Exact bookend or nine body layers and net")
	for direction: String in ["right", "down", "down_left", "left", "up_left", "up", "up_right"]:
		check(not source.prepare_key(direction, 0, FEET).get("valid", false), "Single SE scope " + direction)
	check(not source.prepare(DIRECTION, 0, Vector2.INF).get("valid", false), "Nonfinite actor rejects")
	check(not source.prepare_key(DIRECTION, 3, FEET, 56).get("valid", false), "Native47 density only")
	for origin: Vector2 in ORIGINS:
		var previous := Vector2.INF
		for index: int in [3, 4, 5, 6]:
			var pose: Dictionary = source.prepare_key(DIRECTION, index, origin)
			var position: Vector2 = pose.contact_expected
			check(absf(position.x - (origin.x + 33 * 47.0 / 56.0)) < .00003, "Fixed authored fall column")
			if previous.is_finite(): check(position.y > previous.y, "Aperture descends vertically")
			previous = position
	check(source.png_reads == 11 and source.images.size() == 11 and source.textures.size() == 11, "One strong cache, no frame reload")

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
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary:
		quit(2)
		return
	for path: String in freeze.pins: check(FileAccess.get_sha256(path) == freeze.pins[path], "Pin before " + path)
	var source: RefCounted = Source.new()
	if not check(source.valid, "Frozen private source: " + str(source.error)) or not failures.is_empty():
		_finish()
		return
	_logic(source)
	if capture and failures.is_empty():
		root.title = "Lunavale | rede SE vertical | bancada privada"
		if check(await _acquire_focus(), "Stable focus before source readbacks"):
			var normal := await _raster(source, -1)
			if not normal.is_empty(): _save(normal, "canonical_idle_actual47", -1)
			for index: int in range(Source.STARTS.size()):
				if normal.is_empty() or focus_lost: break
				var image := await _raster(source, index)
				if image.is_empty(): break
				if index in [0, 10]: check(image.get_data() == normal.get_data(), "Native RGBA exact idle bookend")
				_save(image, "se_key%02d_actual47" % index, index)
			check(records.size() == 12 and not focus_lost, "Complete focused 12 readbacks")
		focus_armed = false
	for path: String in freeze.pins: check(FileAccess.get_sha256(path) == freeze.pins[path], "Pin after " + path)
	_finish()

func _finish() -> void:
	var report := {
		"schema": "lv_net_se_vertical_source_native01", "passed": failures.is_empty(), "checks": checks,
		"capture": capture, "focus_lost": focus_lost, "failures": failures, "images": records,
		"scope": "SE private source only. No Main, insect logic, experience or normal publication.",
	}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	if file != null: file.store_string(JSON.stringify(report, "\t", true, true)); file.close()
	print(JSON.stringify({"checks": checks, "failures": failures.size(), "images": records.size()}))
	quit(0 if failures.is_empty() else 1)
