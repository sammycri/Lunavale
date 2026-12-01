extends "res://tests/test_net_motion_family_candidate02.gd"
## Profile and import checks for the corrected net, separate from the forest runs.

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty(): output = arg.trim_prefix("--evidence-root=")
		elif arg == "--capture" and not capture: capture = true
		else: quit(2); return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output) != OK: quit(2); return
	var path := OS.get_environment("LUNAVALE_NET_REVIEW_PROFILE")
	var digest := OS.get_environment("LUNAVALE_NET_REVIEW_SHA256")
	var initial_main := FileAccess.get_sha256("res://scripts/main.gd")
	if not _check(not FileAccess.file_exists(Motion.PUBLICATION), "Net stays unpublished"):
		_finish()
		return
	var loaded := Motion.load_profile(path, digest, _texture)
	if not _check(loaded.success and loaded.family != null, "Signed eight-view candidate loads: " + str(loaded.reason)):
		_finish()
		return
	var family: NetMotionFamily = loaded.family
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var baseline := Baseline.new()
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	_check(resolver_calls == 88 and family.source_count() == 88 and baseline.valid, "Complete family and reference available")
	_verify_imports(family, raw.source_authority)
	for view: String in Motion.DIRECTIONS:
		_verify_timeline(family, baseline, view, raw.directions[view], old.directions[view])
	_compare_opening(family)
	_check(resolver_calls == 88, "Drawing and contact do not request textures again")
	_verify_rejected_timelines(raw)
	_check(FileAccess.get_sha256(path) == digest and FileAccess.get_sha256("res://scripts/main.gd") == initial_main
		and not FileAccess.file_exists(Motion.PUBLICATION), "Candidate, normal Main and publication state unchanged")
	_finish()

func _verify_imports(family: NetMotionFamily, authority: Dictionary) -> void:
	for path: String in authority:
		var source: Dictionary = authority[path]
		var imported := Backend.imported_texture_result(path, source.sha256, Backend.vector(source.size))
		_check(imported.success and imported.texture == family.texture(path), "Imported texture with signed dimensions: " + path)
		if capture and imported.success:
			var original := Image.new()
			var decoded := original.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
			var readback: Image = imported.texture.get_image()
			if not _check(decoded == OK and readback != null, "Native source and imported readback available: " + path): continue
			original.convert(Image.FORMAT_RGBA8)
			readback.convert(Image.FORMAT_RGBA8)
			_check(_visible_rgba_exact(readback, original), "Imported alpha and visible RGB exact: " + path)

func _verify_timeline(family: NetMotionFamily, baseline: RefCounted, view: String, clip: Dictionary, old: Dictionary) -> void:
	var unchanged := clip == old
	for rate: int in [30, 60, 144]:
		var seen: Dictionary = {}
		var frame := 0
		for tick: int in range(ceili(.32 * rate) + 1):
			var at := float(tick) / rate
			while frame + 1 < clip.rows.size() and float(clip.rows[frame + 1].start_ms) / 1000.0 <= at:
				frame += 1
			var pose := family.prepare(view, at, ORIGINS[1])
			_check(pose.get("valid", false) and pose.get("frame", -1) == frame, "Frame %s/%dHz/%d" % [view, rate, tick])
			if unchanged:
				_check(pose == baseline.prepare(view, at, ORIGINS[1]), "Untouched view %s/%dHz/%d" % [view, rate, tick])
			seen[frame] = true
		if clip.has("key_starts_ms"):
			for required: int in range(2, 7):
				_check(seen.has(required), "Raised top and descent frame %d visible in %s at %dHz" % [required, view, rate])

func _verify_rejected_timelines(raw: Dictionary) -> void:
	for change: Array in [[2, 16], [2, 32.5], [6, 159], [10, 311]]:
		var modified := raw.duplicate(true)
		var clip: Dictionary = modified.directions.down
		var starts: Array = clip.get("key_starts_ms", Motion.STARTS).duplicate()
		starts[change[0]] = change[1]
		clip.key_starts_ms = starts
		clip.rows[change[0]].start_ms = change[1]
		var invalid := Motion.new()
		_check(not invalid.configure(modified, _texture) and invalid.source_count() == 0,
			"Reject non-increasing, fractional or fixed-key change: " + str(change))
