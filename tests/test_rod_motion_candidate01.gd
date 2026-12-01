extends SceneTree
## Pack/geometry equivalence and the extracted presenter without touching Main.
const Packed = preload("res://scripts/rod_motion_family.gd")
const Presenter = preload("res://scripts/rod_presentation.gd")
const Base = preload("res://scripts/review/rod_family_router01.gd")
const Reference = preload("res://scripts/review/rod_rear_release_bridge_router01.gd")
const PROFILE := "res://assets/art/rod_actions_v1/profile_candidate01.json"
const SHA := "7a351597a74c85d659dab383bb1d6e119d79f7f622d269294e649b2354d736d1"
const MAP := "res://docs/evidence/e1_rod_normal_support_20261111/pack_receipt01.json"
const VIEWPORT := Vector2i(1008, 360)
var checks := 0
var failures: Array[String] = []
var capture := false
var focused_out := false
var output := ""
var images: Array[Dictionary] = []
var pose_counts: Dictionary = {}

class Picture extends Node2D:
	var source: RefCounted
	var poses: Array[Dictionary] = []
	var drawn := 0

	func _draw() -> void:
		drawn = 0
		for pose: Dictionary in poses:
			if source.draw_pose(self, pose, Color.WHITE):
				drawn += 1

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)
	return ok

func texture(path: String) -> Texture2D:
	return ResourceLoader.load(path) as Texture2D

func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture":
			capture = true
		elif arg.begins_with("--evidence-root="):
			output = arg.trim_prefix("--evidence-root=")
	if not output.begins_with("res://test-results/") or ".." in output:
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(output)
	var resolve := Callable(self, "texture")
	var inactive := Packed.load_selected(resolve)
	check(not inactive.selected and inactive.success and inactive.family == null, "Candidate does not activate a normal pointer")
	var loaded := Packed.load_profile(PROFILE, SHA, resolve)
	var base := Base.new()
	var reference := Reference.new()
	if not check(loaded.success and base.configure() and reference.configure(base), "Packed and baseline readers load: " + str(loaded.reason)):
		finish()
		return
	var family: RefCounted = loaded.family
	check(family.texture_count() == 16, "Eight packed atlases and eight original idles")
	var pack: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MAP))
	var ready := true
	if capture:
		ready = await start_capture()
	for view: String in Packed.DIRECTIONS:
		var origin := Vector2(321.125, 145.375)
		var original: RefCounted = reference.cast_for(view)
		var old_exit: RefCounted = reference.exit_for(view)
		var rects: Dictionary = pack.views[view].rects
		var times: Array[float] = [0.0, 0.05, 0.11, 0.19, 0.23, 0.27, 0.35, 0.42, 0.48]
		var pictures_old: Array[Dictionary] = []
		var pictures_new: Array[Dictionary] = []
		var seen: Dictionary = {}
		for time: float in times:
			var old: Dictionary = original.prepare(time, origin)
			var new: Dictionary = family.cast_pose(view, time, origin)
			compare(view, old, new, rects)
			add_pair(old, new, pictures_old, pictures_new, seen)
		for id: String in old_exit.paths:
			var route: Dictionary = old_exit.paths[id]
			for time: Variant in route.times_ms:
				var seconds := float(time) / 1000.0
				var old: Dictionary = old_exit.prepare_path(id, seconds, origin)
				var new: Dictionary = family.withdrawal_pose(view, id, seconds, origin)
				compare(view + " " + id, old, new, rects)
				add_pair(old, new, pictures_old, pictures_new, seen)
		pose_counts[view] = pictures_new.size()
		check_context(family, view, origin)
		if capture and ready and failures.is_empty():
			await compare_pixels(view, original, old_exit, family, pictures_old, pictures_new)
	finish()

func compare(label: String, old: Dictionary, new: Dictionary, regions: Dictionary) -> void:
	if not check(old.get("valid", false) and new.get("valid", false), label + " both poses valid"):
		return
	check(old.get("line_tip", old.get("anchors_world", {}).get("line_tip", Vector2.INF)).is_equal_approx(new.get("line_tip", Vector2.INF)) if new.has("line_tip") else not old.get("tool_visible", true), label + " line tip or idle")
	if not check(old.commands.size() == new.commands.size(), label + " same number of layers"):
		return
	for i: int in range(old.commands.size()):
		var a: Dictionary = old.commands[i]
		var b: Dictionary = new.commands[i]
		var ra: Variant = null if new.pose_id == "idle" else regions.get(a.path)
		var expected: Rect2 = a.source if ra == null else Packed.Value.rectangle(ra)
		check(b.source == expected and b.kind == a.kind and b.depth == a.depth and b.destination == a.destination, label + " literal atlas region and destination")
		if a.kind == "equipment":
			check(b.origin == a.origin and b.factor == a.factor and b.rotation == a.rotation, label + " identical rigid placement")
		if ra == null:
			check(a.path == b.path, label + " literal idle reference")

func add_pair(old: Dictionary, new: Dictionary, first: Array[Dictionary], second: Array[Dictionary], seen: Dictionary) -> void:
	if not new.get("valid", false) or not old.get("valid", false) or seen.has(new.pose_id):
		return
	seen[new.pose_id] = true
	var i := first.size()
	var target := Vector2(56 + (i % 9) * 112, 123 + floori(float(i) / 9.0) * 116)
	# Shift the already matched draws by the same integer offset in both viewports.
	var base := Vector2(321, 145)
	first.append(translated(old, target - base))
	second.append(translated(new, target - base))

func translated(pose: Dictionary, delta: Vector2) -> Dictionary:
	var result := pose.duplicate(true)
	for command: Dictionary in result.commands:
		if command.kind == "equipment":
			command.origin += delta
		else:
			var box: Rect2 = command.destination
			command.destination = Rect2(box.position + delta, box.size)
	return result

func check_context(family: RefCounted, view: String, origin: Vector2) -> void:
	var presenter := Presenter.new(family)
	var target := origin + Vector2(64, 64)
	var aim := origin.direction_to(target)
	check(presenter.capture_cast(view, "native_id", origin, target, aim, 3, "lake"), view + " captures native values")
	var before: Dictionary = presenter.cast_visual("native_id", 0.24, origin, aim, "lake")
	check(before.get("valid", false) and before.float == before.tip, view + " attached float at intermediate preparation")
	check(not presenter.cast_visual("other", 0.24, origin, aim, "lake").valid, view + " wrong session refused")
	var after: Dictionary = presenter.cast_visual("native_id", 0.48, origin, aim, "lake")
	check(after.get("valid", false) and after.float == target, view + " native hold target")
	check(presenter.finish_cast("native_id", 0.24, false, 2.0), view + " capture returns a presentation")
	var exit := presenter.withdrawal_visual(2.0, origin, aim, "lake", false)
	check(exit.get("valid", false) and exit.commands == before.pose.commands, view + " identical terminal entry")
	check(not presenter.maintain_withdrawal(2.01, origin + Vector2.ONE, aim, "lake", false) and not presenter.has_withdrawal(), view + " motion clears withdrawal")
	check(not presenter.dry_visual(view, 0.48, origin, 3).valid, view + " dry has no infinite hold")

func start_capture() -> bool:
	root.size = VIEWPORT
	root.content_scale_size = VIEWPORT
	var stable := 0
	for i: int in range(120):
		if i % 30 == 0:
			DisplayServer.window_move_to_foreground()
			root.grab_focus()
		await process_frame
		stable = stable + 1 if DisplayServer.window_is_focused() else 0
		if stable >= 8:
			break
	if not check(stable >= 8, "Focused native atlas capture"):
		return false
	root.focus_exited.connect(func(): focused_out = true)
	return true

func viewport(source: RefCounted, poses: Array[Dictionary]) -> SubViewport:
	var surface := SubViewport.new()
	surface.size = VIEWPORT
	surface.transparent_bg = true
	surface.disable_3d = true
	surface.world_2d = World2D.new()
	surface.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	surface.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var body := Picture.new()
	body.source = source
	body.poses = poses
	surface.add_child(body)
	root.add_child(surface)
	return surface

func compare_pixels(view: String, cast: RefCounted, exit: RefCounted, packed: RefCounted, old: Array[Dictionary], new: Array[Dictionary]) -> void:
	# The existing exit reader keeps all cast and exit textures strongly.
	var a := viewport(exit if exit != null else cast, old)
	var b := viewport(packed, new)
	await process_frame
	await RenderingServer.frame_post_draw
	var expected := a.get_texture().get_image()
	var actual := b.get_texture().get_image()
	var complete: bool = a.get_child(0).drawn == old.size() and b.get_child(0).drawn == new.size()
	check(not focused_out and DisplayServer.window_is_focused() and complete, view + " both GPU readbacks drawn and focused")
	check(expected.get_data() == actual.get_data(), view + " packed and original raster byte-identical")
	var path := output + "/" + view + "_atlas_equivalence.png"
	check(actual.save_png(path) == OK, view + " readback recorded")
	images.append({"file": path, "sha256": FileAccess.get_sha256(path)})
	a.queue_free()
	b.queue_free()
	await process_frame

func finish() -> void:
	var report := {
		"schema": "lv_rod_packed_candidate_native01", "passed": failures.is_empty(),
		"checks": checks, "failures": failures, "profile_sha256": SHA,
		"unique_poses": pose_counts, "images": images, "focus_lost": focused_out,
		"native_Main_changed": false, "normal_publication": false,
	}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print(JSON.stringify({"checks": checks, "failures": failures.size(), "images": images.size()}))
	quit(0 if failures.is_empty() else 1)

