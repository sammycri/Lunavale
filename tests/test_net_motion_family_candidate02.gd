extends SceneTree
## Isolated pre-activation support check. No normal Main, publication or save changes.
const Motion = preload("res://scripts/net_motion_family.gd")
const Baseline = preload("res://scripts/review/net_vertical_family_source01.gd")
const BaselineOpening = preload("res://scripts/review/net_vertical_family_opening01.gd")
const Backend = preload("res://scripts/body_action_family.gd")
const PROFILE = "res://assets/art/net_actions_v1/family01.json"
const SHA = "01dac48df53a0127b18707809fb0e157f9e525133fcf4777e287354381fb369c"
const FREEZE = "res://docs/evidence/e1_net_normal_support_20261112/support_freeze02.json"
const ORIGINS = [Vector2.ZERO, Vector2(225.25, 330.375), Vector2(1001.0625, 453.3125)]

var output := ""
var capture := false
var checks := 0
var resolver_calls := 0
var issues: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		issues.append(label)
		push_error(label)
	return ok

func _texture(path: String) -> Texture2D:
	resolver_calls += 1
	return ResourceLoader.load(path, "Texture2D") as Texture2D

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty(): output = arg.trim_prefix("--evidence-root=")
		elif arg == "--capture" and not capture: capture = true
		else: quit(2); return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	var frozen: Variant = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not frozen is Dictionary or not frozen.get("pins") is Dictionary:
		quit(2)
		return
	for path: String in frozen.pins: _check(FileAccess.get_sha256(path) == frozen.pins[path], "Pin before " + path)
	if not issues.is_empty(): _finish(); return
	var selection := Motion.load_selected(_texture)
	_check(not selection.selected and selection.success and selection.family == null and resolver_calls == 0,
		"Publication absent; normal loader stays unselected without requesting textures")
	var invalid := Motion.load_profile(PROFILE, "0".repeat(64), _texture)
	_check(invalid.selected and not invalid.success and invalid.reason == "net_profile_pin" and resolver_calls == 0,
		"Wrong profile pin cannot request any texture")
	var result := Motion.load_profile(PROFILE, SHA, _texture)
	if not _check(result.selected and result.success and result.family != null, "Complete signed profile loads: " + str(result.reason)):
		_finish()
		return
	var family: RefCounted = result.family
	var baseline := Baseline.new()
	if not _check(baseline.valid, "Eight-view private baseline available"): _finish(); return
	_check(resolver_calls == 88 and family.source_count() == 88, "One strong cache load of 88 sources")
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	_verify_backend(family, baseline, raw.source_authority)
	_compare_keys(family, baseline)
	_compare_opening(family)
	_check(resolver_calls == 88, "No load while selecting poses or insect values")
	_refusals(raw)
	for path: String in frozen.pins: _check(FileAccess.get_sha256(path) == frozen.pins[path], "Pin after " + path)
	_check(not FileAccess.file_exists(Motion.PUBLICATION), "Normal pointer still absent")
	_finish()

func _verify_backend(family: RefCounted, baseline: RefCounted, authority: Dictionary) -> void:
	for path: String in authority:
		var item: Dictionary = authority[path]
		var size := Backend.vector(item.size)
		var imported := Backend.imported_texture_result(path, item.sha256, size)
		_check(imported.success and imported.texture == family.texture(path),
			"Imported-resource branch returns the same texture and dimensions " + path)
		if capture:
			var live_image: Image = family.texture(path).get_image()
			var prior_image: Image = baseline._texture(path).get_image()
			if not _check(live_image != null and prior_image != null, "Imported and private GPU readbacks exist " + path):
				continue
			live_image.convert(Image.FORMAT_RGBA8)
			prior_image.convert(Image.FORMAT_RGBA8)
			_check(_visible_rgba_exact(live_image, prior_image), "Exact imported alpha and visible RGBA " + path)

static func _visible_rgba_exact(live: Image, prior: Image) -> bool:
	if live.get_size() != prior.get_size(): return false
	var actual := live.get_data()
	var expected := prior.get_data()
	if actual.size() != expected.size() or actual.size() % 4 != 0: return false
	for offset: int in range(0, actual.size(), 4):
		var alpha: int = expected[offset + 3]
		if actual[offset + 3] != alpha: return false
		if alpha > 0 and (actual[offset] != expected[offset]
			or actual[offset + 1] != expected[offset + 1] or actual[offset + 2] != expected[offset + 2]):
			return false
	return true

func _compare_keys(family: RefCounted, baseline: RefCounted) -> void:
	for view: String in Motion.DIRECTIONS:
		for frame: int in range(Motion.STARTS.size()):
			var seconds := float(Motion.STARTS[frame]) / 1000.0
			for origin: Vector2 in ORIGINS:
				var prepared: Dictionary = family.prepare(view, seconds, origin)
				var prior: Dictionary = baseline.prepare(view, seconds, origin)
				_check(prepared.get("valid", false) and prepared.frame == frame and prepared == prior,
					"Exact prepared texture commands, grip and aperture " + view + "/" + str(frame) + "/" + str(origin))
		for rate: int in [30, 60, 144]:
			for tick: int in range(ceili(.32 * rate) + 1):
				var seconds := float(tick) / rate
				_check(family.prepare(view, seconds, ORIGINS[1]) == baseline.prepare(view, seconds, ORIGINS[1]),
					"Exact fixed-step source sequence " + view + "/" + str(rate) + "/" + str(tick))
	_check(not family.prepare("", 0, ORIGINS[0]).get("valid", false), "Unknown view rejected")
	_check(not family.prepare("up", NAN, ORIGINS[0]).get("valid", false), "Invalid time rejected")
	_check(not family.prepare("up", 0, Vector2.INF).get("valid", false), "Invalid feet rejected")

func _compare_opening(family: RefCounted) -> void:
	for view: String in Motion.DIRECTIONS:
		_check(family.opening_center(view) == BaselineOpening.center_offset(view), "Same signed opening centre " + view)
		for origin: Vector2 in ORIGINS:
			var center: Vector2 = origin + family.opening_center(view)
			var trials: Array[Array] = [
				[],
				[{"id": "far", "position": origin + Vector2(80, -60), "LOS": true, "removed": false}],
				[{"id": "blocked", "position": center, "LOS": false, "removed": false},
				 {"id": "removed", "position": center, "LOS": true, "removed": true},
				 {"id": "first", "position": center, "LOS": true, "removed": false},
				 {"id": "tie", "position": center, "LOS": true, "removed": false}],
				[{"id": "shifted", "position": center + Vector2(7.25, 1.25), "LOS": true, "removed": false}],
				[{"id": "dup", "position": center, "LOS": true, "removed": false},
				 {"id": "dup", "position": center, "LOS": true, "removed": false}],
			]
			for trial: Array in trials:
				var candidates: Array[Dictionary] = []
				candidates.assign(trial)
				var before := candidates.duplicate(true)
				var seen: Dictionary = family.choose(view, origin, candidates)
				_check(seen == BaselineOpening.choose(view, origin, candidates) and candidates == before,
					"Exact current-insect selection and transaction inputs " + view + "/" + str(origin))
			if view == "up":
				var axis: Array[Dictionary] = [{"id": "axis", "position": Vector2(origin.x, center.y), "LOS": true, "removed": false}]
				var north: Dictionary = family.choose(view, origin, axis)
				_check(north.get("found", false) and north.opening_distance_squared > 0 and north.opening_distance_squared <= 9,
					"Central N remains in physical insect overlap")

func _refusals(raw: Dictionary) -> void:
	var motion := Motion.new()
	var partial := raw.duplicate(true)
	partial.directions.erase("up")
	_check(not motion.configure(partial, _texture) and motion.source_count() == 0,
		"Partial seven-view profile cannot select")
	var wrong := raw.duplicate(true)
	wrong.directions.up.opening.center = [42, 17]
	_check(not motion.configure(wrong, _texture) and motion.source_count() == 0,
		"Opening off its rendered rim fails closed without a partial cache")
	_check(not motion.prepare("right", 0.0, Vector2.ZERO).get("valid", false), "Rejected support cannot return a pose")

func _finish() -> void:
	var report := {
		"schema": "lv_net_normal_support_candidate02", "passed": issues.is_empty(), "checks": checks,
		"failures": issues, "GPU_texture_readbacks": capture, "normal_pointer_installed": FileAccess.file_exists(Motion.PUBLICATION),
		"scope": "Inactive support only. No Main, pointer, source publication, normal regressions or actual PCK export.",
	}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	if file == null: quit(2); return
	file.store_string(JSON.stringify(report, "\t", true, true))
	file.close()
	print(JSON.stringify({"checks": checks, "failures": issues.size()}))
	quit(0 if issues.is_empty() else 1)
