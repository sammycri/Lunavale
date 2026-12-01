extends SceneTree
## Full source CPU with a focused native GPU capture for the revised North view. No Main or combat.
const Source = preload("res://scripts/review/sword_own_arc6_source03.gd")
const FREEZE = "res://docs/evidence/e1_sword_remaining6_20261111/source_freeze03.json"
const SIZE := Vector2i(952, 464)
const PANEL := Vector2i(96, 100)
const FEET := Vector2(48, 73)
const PANEL_X := 84
const PANEL_Y := 42
const ROW_STEP := 104

var output := ""
var capture := false
var checks := 0
var failures: Array[String] = []
var pins: Dictionary = {}
var images: Array[Dictionary] = []
var cases: Array[Dictionary] = []
var armed := false
var lost := false
var source: RefCounted

class Board extends Node2D:
	var reader: RefCounted
	var direction := ""
	var poses: Array[Dictionary] = []
	var rendered := 0

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE)), Color("1c2e2a"))
		draw_string(ThemeDB.fallback_font, Vector2(8, 18), "Lunavale / own sword source / " + direction, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("eddfbe"))
		for key: int in range(9):
			var x := PANEL_X + key * PANEL.x
			draw_string(ThemeDB.fallback_font, Vector2(x + 12, 35), "%dms" % Source.START_MS[key], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("eddfbe"))
		for tier: int in range(4):
			var y := PANEL_Y + tier * ROW_STEP
			draw_string(ThemeDB.fallback_font, Vector2(8, y + 34), Source.TIERS[tier], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("eddfbe"))
		rendered = 0
		for pose: Dictionary in poses:
			if reader.draw_pose(self, pose):
				rendered += 1

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures.append(label)
		push_error(label)

func panel_at(tier: int, key: int) -> Vector2i:
	return Vector2i(PANEL_X + key * PANEL.x, PANEL_Y + tier * ROW_STEP)

func _focus_lost() -> void:
	if not armed:
		return
	lost = true
	check(false, "Gallery lost window focus")
	finish()

func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture" and not capture:
			capture = true
		elif arg.begins_with("--evidence-root=") and output.is_empty():
			output = arg.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if not output.begins_with("res://test-results/") or ".." in output or output.contains(char(92)) or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if capture and DisplayServer.get_name() == "headless":
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or freeze.get("schema") != "lv_sword_arc6_source_freeze03" or not freeze.get("pins") is Dictionary:
		check(false, "Source freeze schema")
		finish()
		return
	pins = freeze.pins
	verify_pins("before")
	if not failures.is_empty():
		finish()
		return
	source = Source.new()
	check(source.valid, "Native source loader " + source.error)
	if not source.valid:
		finish()
		return
	audit()
	if capture and failures.is_empty():
		await render_gpu()
	verify_pins("after")
	finish()

func verify_pins(phase: String) -> void:
	for path: String in pins:
		check(FileAccess.get_sha256(path) == pins[path], "%s source pin %s" % [phase, path])

func without_material_path(pose: Dictionary) -> Dictionary:
	var value: Dictionary = pose.duplicate(true)
	for command: Dictionary in value.commands:
		if command.kind == "equipment":
			command.erase("path")
	return value

func audit() -> void:
	check(source.loads == 1 and source.textures.size() == Source.TEXTURE_COUNT, "Finite native texture cache")
	var texture_ids: Dictionary = {}
	for path: String in source.textures:
		texture_ids[path] = source.texture(path).get_instance_id()
	for direction: String in Source.DIRECTIONS:
		for feet: Vector2 in [FEET, Vector2(215.125,330.375), Vector2(100.75,462.125)]:
			for key: int in range(9):
				var starter: Dictionary = source.prepare_key(direction, key, feet, 0)
				check(starter.valid, "Valid starter source %s K%d" % [direction,key])
				if not starter.valid:
					continue
				for tier: int in range(4):
					var pose: Dictionary = source.prepare_key(direction, key, feet, tier)
					var label := "%s K%d tier%d at %s" % [direction,key,tier,feet]
					check(pose.valid, "Valid source " + label)
					if not pose.valid:
						continue
					check(without_material_path(pose) == without_material_path(starter), "Materials share source body/rig/clock " + label)
					var expected_commands := 1 if key in [0,8] else (8 if direction == "up" else 7)
					check(pose.commands.size() == expected_commands, "Exact layered or literal idle order " + label)
					check(pose.primary_error <= 2.0 and pose.contact_error <= 1.5, "Rigid grip and working-edge projection " + label)
					cases.append({"direction": direction, "key": key, "tier": tier, "feet": [feet.x, feet.y]})
		for index: int in range(9):
			var ms: int = Source.START_MS[index]
			var at: Dictionary = source.prepare(direction, float(ms)/1000.0, FEET, 3)
			check(at.valid and at.get("frame") == index, "Exact native key boundary %s K%d" % [direction,index])
			if index > 0:
				var before: Dictionary = source.prepare(direction, float(ms)/1000.0-0.000001, FEET, 3)
				check(before.valid and before.get("frame") == index-1, "Key predecessor %s K%d" % [direction,index])
	for invalid: Variant in [-1, 4, 0.5, true]:
		check(not source.prepare_key("left", 0, FEET, invalid).valid, "Reject invalid material")
	for invalid: Variant in [-1, 9, 0.5, true]:
		check(not source.prepare_key("left", invalid, FEET, 0).valid, "Reject invalid key")
	check(not source.prepare_key("right", 0, FEET, 0).valid, "Reject E outside scope")
	check(not source.prepare_key("down", 0, FEET, 0).valid, "Reject S outside scope")
	check(not source.prepare_key("up", 4, Vector2.INF, 0).valid, "Reject nonfinite feet")
	check(not source.prepare_key("up", 4, FEET, 0, 0.0).valid, "Reject invalid density")
	check(not source.prepare("up", NAN, FEET, 0).valid, "Reject nonfinite elapsed")
	for path: String in texture_ids:
		check(source.texture(path).get_instance_id() == texture_ids[path], "Strong resource identity " + path)
	check(source.loads == 1 and source.textures.size() == texture_ids.size(), "No per-pose texture loads")

func render_gpu() -> void:
	root.size = SIZE
	root.title = "Lunavale - source gallery / revised north DEBUG"
	root.focus_exited.connect(_focus_lost)
	var stable := 0
	for tick: int in range(120):
		if tick % 30 == 0:
			DisplayServer.window_move_to_foreground()
			root.grab_focus()
		await process_frame
		stable = stable + 1 if DisplayServer.window_is_focused() else 0
		if stable >= 8:
			break
	check(stable >= 8, "Stable actual window focus")
	if stable < 8:
		return
	armed = true
	var viewport := SubViewport.new()
	viewport.size = SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var board := Board.new()
	board.reader = source
	board.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	viewport.add_child(board)
	root.add_child(viewport)
	var display := TextureRect.new()
	display.texture = viewport.get_texture()
	display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(display)
	for direction: String in ["up"]:
		board.direction = direction
		board.poses.clear()
		for tier: int in range(4):
			for key: int in range(9):
				board.poses.append(source.prepare_key(direction, key, Vector2(panel_at(tier,key))+FEET, tier))
		board.queue_redraw()
		for frame: int in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		if lost:
			return
		check(board.rendered == 36 and DisplayServer.window_is_focused(), "Full native render " + direction)
		var shot: Image = viewport.get_texture().get_image()
		check(shot != null and not shot.is_empty() and shot.get_size() == SIZE, "Native viewport image " + direction)
		if shot == null or shot.is_empty():
			continue
		var starter: Image = shot.get_region(Rect2i(panel_at(0,4),PANEL))
		for tier: int in range(4):
			var idle: Image = shot.get_region(Rect2i(panel_at(tier,0),PANEL))
			var rest: Image = shot.get_region(Rect2i(panel_at(tier,8),PANEL))
			check(idle.get_data() == rest.get_data(), "Actual rendered rest equals idle %s tier%d" % [direction,tier])
			var contact: Image = shot.get_region(Rect2i(panel_at(tier,4),PANEL))
			if tier > 0:
				check(contact.get_data() != starter.get_data(), "Actual native contact material distinct %s tier%d" % [direction,tier])
		record(shot, direction + "_native47.png", "actual_subviewport")
		var literal: Image = shot.duplicate()
		literal.resize(SIZE.x * 2, SIZE.y * 2, Image.INTERPOLATE_NEAREST)
		record(literal, direction + "_literal2x.png", "nearest_duplicate_of_actual")
	armed = false

func record(img: Image, filename: String, kind: String) -> void:
	var path := output + "/" + filename
	check(img.save_png(path) == OK, "Save scoped PNG " + filename)
	images.append({"path": path, "sha256": FileAccess.get_sha256(path), "kind": kind})

func finish() -> void:
	armed = false
	var report := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	if report == null:
		quit(2)
		return
	report.store_string(JSON.stringify({
		"schema": "lv_sword_arc6_native_source_gallery03",
		"checks": checks, "failures": failures, "mode": "gpu" if capture else "headless",
		"cases": cases, "images": images, "focus_lost": lost,
		"normal_publication": false, "logical_contact_scope": false, "gpu_scope": ["up"],
	}, "\t"))
	report.close()
	print("Sword arc6 source %d checks / %d failures / %d logical poses / %d PNG" % [checks,failures.size(),cases.size(),images.size()])
	quit(0 if failures.is_empty() else 1)

