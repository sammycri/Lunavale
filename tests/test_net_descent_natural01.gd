extends "res://tests/test_net_vertical_family_natural02.gd"
## Reuse the untouched forest and real input routes with a different art profile.
const Motion = preload("res://scripts/net_motion_family.gd")

class SourceAdapter extends RefCounted:
	var valid := true
	var family: NetMotionFamily

	func prepare(view: String, seconds: float, feet: Vector2) -> Dictionary:
		return family.prepare(view, seconds, feet)

	func _texture(path: String) -> Texture2D:
		return family.texture(path)

var profile_path := ""
var profile_sha := ""
var candidate: NetMotionFamily
var directions: Dictionary = {}
var front_top_views: Array[String] = []
var sampled_top: Dictionary = {}
var top_samples: Array[Dictionary] = []

func _run() -> void:
	profile_path = OS.get_environment("LUNAVALE_NET_REVIEW_PROFILE")
	profile_sha = OS.get_environment("LUNAVALE_NET_REVIEW_SHA256")
	var loaded := Motion.load_profile(profile_path, profile_sha, _read_png)
	if not loaded.success or FileAccess.file_exists(Motion.PUBLICATION):
		push_error("Net review must use a signed, inactive profile: " + str(loaded.reason))
		quit(2)
		return
	candidate = loaded.family
	var profile: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(profile_path))
	directions = profile.directions
	for view: String in Motion.DIRECTIONS:
		if directions[view].rows[2].start_ms == 32: front_top_views.append(view)
	# The existing controller routes must still exercise the same logical opening.
	# A candidate with a new opening needs a matching controller and route review.
	var origin := Vector2(120.25, 222.375)
	var no_insects: Array[Dictionary] = []
	for view: String in Motion.DIRECTIONS:
		if candidate.choose(view, origin, no_insects) != Opening.choose(view, origin, no_insects):
			push_error("Net review opening changed in " + view)
			quit(2)
			return
	await super._run()

func _geometry_guards() -> void:
	var source := SourceAdapter.new()
	source.family = candidate
	main.net_review_source = source
	super._geometry_guards()

func _tick() -> bool:
	if not super._tick(): return false
	if active_view in front_top_views and main.net_timer > 0.0 and sampled_top.is_empty():
		var shown: Dictionary = main.net_review_snapshot()
		if shown.valid and shown.frame == 2:
			sampled_top = {"elapsed": shown.elapsed, "edge": shown.pose.working_edge, "key": shown.frame}
	return true

func _gesture(label: String, level: int, expect_capture: bool, photograph: bool, pause: bool = false) -> Dictionary:
	sampled_top.clear()
	var result: Dictionary = await super._gesture(label, level, expect_capture, photograph, pause)
	if active_view in front_top_views:
		check(not sampled_top.is_empty(), label + " shows the raised preparation at native cadence")
		if not sampled_top.is_empty():
			top_samples.append(sampled_top.duplicate())
			var descent: Array = result.get("descent", [])
			if not descent.is_empty():
				_check_descent_step(sampled_top, descent[0])
	return result

func _check_native_descent(samples: Array[Dictionary]) -> void:
	if active_view not in front_top_views:
		super._check_native_descent(samples)
		return
	if not check(samples.size() == 4, "Four distinct descent poses at real native cadence"): return
	for index: int in range(1, samples.size()):
		_check_descent_step(samples[index - 1], samples[index])

func _check_descent_step(before: Dictionary, after: Dictionary) -> void:
	var rows: Array = directions[active_view].rows
	var from := _rim(rows[int(before.key)])
	var to := _rim(rows[int(after.key)])
	var authored := (to - from) * Motion.SCALE
	var observed: Vector2 = after.edge - before.edge
	var rounding := (observed - authored).abs()
	check(after.key == before.key + 1 and absf(float(after.elapsed) - float(before.elapsed) - 1.0 / 30.0) < .00001,
		"Regular descent cadence with no missing intermediate pose")
	check(authored.x == 0.0 and authored.y > 0.0 and authored.y <= 13.0 and observed.y > 0.0,
		"Authored rim descends smoothly on the contact column")
	# Each rendered hand rounds at most half a pixel per axis. A difference
	# between two poses can therefore be a full pixel from the authored step.
	check(rounding.x <= 1.0002 and rounding.y <= 1.0002, "Rendered step agrees within grip raster rounding")

func _rim(row: Dictionary) -> Vector2:
	return Vector2(row.actor_mouth[0], row.actor_mouth[1])

func _finish(status: String) -> void:
	check(FileAccess.get_sha256(profile_path) == profile_sha and not FileAccess.file_exists(Motion.PUBLICATION),
		"Inactive art profile unchanged throughout the native route")
	var receipt := FileAccess.open(output_root + "/profile_receipt.json", FileAccess.WRITE)
	if check(receipt != null, "Profile identity receipt created"):
		receipt.store_string(JSON.stringify({"profile": profile_path, "sha256": profile_sha,
			"raised_top_samples": top_samples}, "\t"))
		receipt.close()
	await super._finish(status)

func _read_png(path: String) -> Texture2D:
	var image := Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
		return null
	return ImageTexture.create_from_image(image)
