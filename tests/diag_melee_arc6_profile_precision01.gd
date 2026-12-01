extends SceneTree
## Read the precise source and JSON float representation after the retained N mismatch.
const Profiles = preload("res://scripts/review/melee_contact_arc6_profiles01.gd")
const DATA = "res://docs/evidence/e1_sword_arc6_contact_20261111/candidate_profiles01.json"

func _initialize() -> void:
	var output := ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty():
			output = arg.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if not output.begins_with("res://test-results/") or ".." in output or output.contains(char(92)) or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	var rows: Array[Dictionary] = []
	for direction: String in fixture.profiles:
		var expected: Dictionary = fixture.profiles[direction]
		var actual := Profiles.local_shape(Profiles.capture(direction,0))
		var radius: float = actual.radius
		var json_radius: float = expected.radius
		var expression: float = float(expected.radius_native) * (47.0 / 56.0)
		var a := Vector2(expected.a[0],expected.a[1])
		var b := Vector2(expected.b[0],expected.b[1])
		rows.append({
			"direction": direction, "a_exact": actual.a == a, "b_exact": actual.b == b,
			"actual_f64_le": PackedFloat64Array([radius]).to_byte_array().hex_encode(),
			"json_f64_le": PackedFloat64Array([json_radius]).to_byte_array().hex_encode(),
			"derived_from_input_f64_le": PackedFloat64Array([expression]).to_byte_array().hex_encode(),
			"delta": radius-json_radius, "exact": radius == json_radius,
		})
	var file := FileAccess.open(output+"/precision01.json",FileAccess.WRITE)
	if file == null:
		quit(2)
		return
	file.store_string(JSON.stringify({"schema":"lv_sword_arc6_shape_precision01","rows":rows},"\t",true,true))
	file.close()
	quit()

