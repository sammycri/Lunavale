extends SceneTree
## Root executes headless metadata and/or focused GPU. Author never executes.
## New output directory required. No input/save, semantic manifest installation,
## artwork changes, production edits, retiming or normalization in this probe.
var Probe: Script
const PROFILE := "res://assets/art/action_v6/hoe_family02/full_review01/profile_prepared01.json"
const PROFILE_SHA := "4e8ddcd64ec49b10564d6ef625e535fecafa67fbe61d18cafe39169760df6ae9"
const FREEZE := "res://docs/evidence/e1_canvas_sampling_20261030/north_order_probe_source01/source_freeze05.json"
const Y_CASES := [
	["counterexample_prevULP", 115.178558349609375],
	["counterexample_exact", 115.1785659790039],
	["counterexample_nextULP", 115.1785736083984375],
	["counterexample449_prevULP", 449.17852783203125],
	["counterexample449_exact", 449.1785583496094],
	["counterexample449_nextULP", 449.1785888671875],
	["world688_prevULP", 688.43743896484375],
	["world688_exact", 688.4375],
	["world688_nextULP", 688.43756103515625],
	["world290_prevULP", 290.374969482421875],
	["world290_exact", 290.375],
	["world290_nextULP", 290.375030517578125],
	["counterexample561_prevULP", 561.178466796875],
	["counterexample561_exact", 561.1785278320312],
	["counterexample561_nextULP", 561.1785888671875],
	["counterexample1023_prevULP", 1023.178466796875],
	["counterexample1023_exact", 1023.1785278320312],
	["counterexample1023_nextULP", 1023.1785888671875]
]
var checks := 0
var failures: Array[String] = []
var capture := false
var output_root := ""
var focus_lost := false

func _initialize() -> void: _run.call_deferred()

func _check(value: bool, label: String) -> void:
	checks += 1
	if not value: failures.append(label)

func _read(path: String) -> Dictionary:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return raw if raw is Dictionary else {}

func _json(value: Variant) -> Variant:
	if value is Vector2 or value is Vector2i: return [value.x, value.y]
	if value is Rect2: return {"position": _json(value.position), "size": _json(value.size)}
	if value is Transform2D: return {"x": _json(value.x), "y": _json(value.y), "origin": _json(value.origin)}
	if value is Dictionary:
		var result: Dictionary = {}
		for key: Variant in value: result[str(key)] = _json(value[key])
		return result
	if value is Array:
		var result: Array = []
		for item: Variant in value: result.append(_json(item))
		return result
	return value

func _hashes(freeze: Dictionary) -> Dictionary:
	var result: Dictionary = {FREEZE: FileAccess.get_sha256(FREEZE)}
	for row: Dictionary in freeze.get("sources", []): result[str(row.path)] = FileAccess.get_sha256(str(row.path))
	return result

func _rgba_hash(image: Image) -> String:
	var canonical: Image = image.duplicate()
	canonical.convert(Image.FORMAT_RGBA8)
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(canonical.get_data())
	return context.finish().hex_encode()

func _difference(a: Image, b: Image) -> Dictionary:
	var aa: Image = a.duplicate()
	var bb: Image = b.duplicate()
	aa.convert(Image.FORMAT_RGBA8)
	bb.convert(Image.FORMAT_RGBA8)
	var left: PackedByteArray = aa.get_data()
	var right: PackedByteArray = bb.get_data()
	var changed := 0
	var minimum := Vector2i(a.get_width(), a.get_height())
	var maximum := Vector2i(-1, -1)
	for index: int in range(0, left.size(), 4):
		if left[index] != right[index] or left[index + 1] != right[index + 1] or left[index + 2] != right[index + 2] or left[index + 3] != right[index + 3]:
			changed += 1
			var pixel: int = floori(float(index) / 4.0)
			var point := Vector2i(pixel % a.get_width(), floori(float(pixel) / float(a.get_width())))
			minimum = Vector2i(mini(minimum.x, point.x), mini(minimum.y, point.y))
			maximum = Vector2i(maxi(maximum.x, point.x), maxi(maximum.y, point.y))
	return {"equal_RGBA8": changed == 0, "changed_pixels": changed, "bbox_inclusive": [] if changed == 0 else [minimum.x, minimum.y, maximum.x, maximum.y], "normal_RGBA8_sha256": _rgba_hash(a), "semantic_RGBA8_sha256": _rgba_hash(b), "scope": "Observed GPU readback comparison; no predicted one-pixel difference is assumed"}

func _run() -> void:
	# Load Main only after autoload names are registered by SceneTree.
	Probe = load("res://tests/probe_north_order_main05.gd")
	if Probe == null: quit(2); return
	for argument: String in OS.get_cmdline_user_args():
		if argument == "--capture" and not capture: capture = true
		elif argument.begins_with("--evidence-root=") and output_root.is_empty(): output_root = argument.trim_prefix("--evidence-root=")
		else: push_error("Only --capture and one --evidence-root are accepted"); quit(2); return
	if capture and DisplayServer.get_name() == "headless": push_error("Capture requires GPU"); quit(2); return
	if output_root.is_empty(): output_root = "res://test-results/north_order_probe_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use a new bounded test-results directory"); quit(2); return
	var freeze: Dictionary = _read(FREEZE)
	var before: Dictionary = _hashes(freeze)
	_check(not freeze.is_empty(), "Source freeze available")
	for row: Dictionary in freeze.get("sources", []): _check(before.get(str(row.path), "") == str(row.sha256), "Frozen source: " + str(row.path))
	_check(FileAccess.get_sha256(PROFILE) == PROFILE_SHA, "Original prepared01 exact; no normalized variant")
	if not failures.is_empty(): push_error("Frozen input validation failed"); quit(1); return
	if DirAccess.make_dir_recursive_absolute(output_root) != OK: quit(2); return
	root.size = Vector2i(480, 320)
	root.content_scale_size = Vector2i(480, 320)
	var probe = Probe.new()
	probe.configure_profile(_read(PROFILE))
	root.add_child(probe)
	await process_frame
	_check(not probe.probe_normal_meta.is_empty(), "Actual ArtLibrary normal idle sample present")
	_check(probe.probe_normal_meta.get("pivot") == Vector2(32, 60) and probe.probe_normal_meta.get("registration_offset") == Vector2(0, 2), "Actual current normal Up pivot/registration recorded, not replaced")
	_check(probe.probe_sample.get("pivot") == Vector2(32, 58) and probe.probe_sample.get("registration_offset") == Vector2.ZERO, "Actual prepared01 Up pivot/registration retained")
	_check(probe.probe_sample.get("frame") == 14 and not probe.probe_sample.tool.visible, "Endpoint1 selects real final north frame14, hidden tool")
	var equivalent_reverted: Dictionary = probe.probe_equivalent_sample.duplicate(true)
	equivalent_reverted.pivot = probe.probe_sample.pivot
	equivalent_reverted.registration_offset = probe.probe_sample.registration_offset
	_check(equivalent_reverted == probe.probe_sample, "Equivalent diagnostic clone changes ONLY pivot/registration; sockets/contact/tool/layers literal")
	if capture:
		root.focus_exited.connect(func(): focus_lost = true)
		root.grab_focus()
	var rows: Array[Dictionary] = []
	for item: Array in Y_CASES:
		var feet := Vector2(225.25, float(item[1]))
		var camera_translation := Vector2(0, 200 - floorf(feet.y))
		_check(camera_translation == camera_translation.round(), "Integer camera after WORLD math: " + str(item[0]))
		var row: Dictionary = {"case": str(item[0]), "requested_world_y_double": float(item[1]), "feet_world_F32": feet, "camera_translation": camera_translation, "images": {}}
		var originals: Dictionary = {}
		for mode: String in ["normal", "original_semantic", "equivalent_metadata_candidate"]:
			var count_before: int = probe.probe_draw_count
			probe.configure_case(str(item[0]), feet, camera_translation, mode)
			if capture:
				await process_frame
				await RenderingServer.frame_post_draw
				_check(probe.probe_draw_count > count_before and probe.probe_draw_ok, "Actual delegated draw: " + str(item[0]) + ":" + mode)
				_check(DisplayServer.window_is_focused() and not focus_lost, "Focus stayed valid: " + str(item[0]) + ":" + mode)
				var image: Image = root.get_texture().get_image()
				_check(image.get_size() == Vector2i(480, 320), "Original viewport size")
				var path: String = output_root + "/" + str(item[0]) + "_" + mode + ".png"
				_check(image.save_png(path) == OK, "Save separate original viewport: " + path)
				originals[mode] = image
				row.images[mode] = {"path": path, "PNG_sha256": FileAccess.get_sha256(path), "RGBA8_sha256": _rgba_hash(image), "original_image_format": image.get_format()}
			row[mode] = probe.probe_metadata()
		var normal_rect: Rect2 = row.normal.normal_destination_diagnostic_only
		var semantic_pose: Dictionary = row.original_semantic.semantic_prepared
		var equivalent_pose: Dictionary = row.equivalent_metadata_candidate.equivalent_prepared
		_check(semantic_pose.get("valid", false), "Unchanged Renderer prepares north endpoint")
		_check(equivalent_pose.get("valid", false), "Unchanged Renderer prepares equivalent diagnostic clone")
		row.normal_body_rect_world_diagnostic = normal_rect
		row.semantic_body_rects_world_from_Renderer = semantic_pose.get("commands", [])
		row.equivalent_body_rects_world_from_Renderer = equivalent_pose.get("commands", [])
		if capture:
			row.observed_RGBA_differences = {
				"normal_vs_original_semantic": _difference(originals.normal, originals.original_semantic),
				"normal_vs_equivalent_metadata_candidate": _difference(originals.normal, originals.equivalent_metadata_candidate),
				"original_semantic_vs_equivalent_metadata_candidate": _difference(originals.original_semantic, originals.equivalent_metadata_candidate)
			}
		rows.append(row)
	probe.queue_free()
	await process_frame
	var after: Dictionary = _hashes(freeze)
	_check(before == after, "All input/source/normal hashes unchanged")
	var report: Dictionary = {"schema": "lv_north_world_order_gpu_probe_source03", "capture": capture, "checks": checks, "failures": failures, "cases": rows, "focus_lost": focus_lost, "sources_before": before, "sources_after": after, "source_freeze": FREEZE, "profile": PROFILE, "profile_sha256": PROFILE_SHA, "normal_manifest_installed_or_mutated": false, "semantic_memory_manifest_installed": false, "equivalent_metadata_clone_installed": false, "personal_save_accessed": false, "input_or_simulation_advanced": false, "ready_override_without_Main_setup": true, "scope": "Isolated Main normal draw versus direct Renderer original north endpoint and equivalent_metadata_candidate at identical WORLD Vector2 feet/camera. Candidate clone changes ONLY pivot32,60/registration0,2 and remains diagnostic in memory. Separate unmodified PNG originals, identical per-case background/labels/layout. Rect equation is diagnostic only; actual normal rendering calls Main.draw_character. No fix acceptance, art normalization, gameplay/playtest, publication or fullfamily approval."}
	var file := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if file == null: quit(2); return
	file.store_string(JSON.stringify(_json(report), "\t", true, true)); file.close()
	print("NORTH ORDER PROBE | checks=" + str(checks) + " | failures=" + str(failures.size()))
	quit(0 if failures.is_empty() else 1)
