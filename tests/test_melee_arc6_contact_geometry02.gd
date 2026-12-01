extends SceneTree
## Pure six-view geometry. No Main, rendering, reward, or hit authorization.
const Profiles = preload("res://scripts/review/melee_contact_arc6_profiles01.gd")
const FREEZE := "res://docs/evidence/e1_sword_arc6_contact_20261111/source_freeze02.json"
const DATA := "res://docs/evidence/e1_sword_arc6_contact_20261111/candidate_profiles01.json"
var output := ""
var checks := 0
var failures: Array[String] = []
var witness_cases := 0
var miss_cases := 0
var tier_evaluations := 0

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
		push_error(message)

func point(values: Array) -> Vector2:
	return Vector2(float(values[0]),float(values[1]))

func run() -> void:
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
	var freeze: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	for path: String in freeze.pins:
		check(FileAccess.get_sha256(path) == freeze.pins[path], "Pinned input " + path)
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	check(fixture.schema == "lv_sword_arc6_candidate_profile_data01" and fixture.cases.size() == 576, "Finite independent oracle cases")
	for row: Dictionary in fixture.cases:
		var origin := point(row.origin)
		var feet := origin + point(row.offset)
		var expected: Dictionary = fixture.profiles[row.direction]
		var rect_values: Array = fixture.bodies[row.kind]
		var expected_body := Rect2(feet + Vector2(rect_values[0],rect_values[1]),Vector2(rect_values[2],rect_values[3]))
		var label := "%s %s %s %s" % [row.direction, row.kind, row.origin, row.label]
		var previous: Dictionary = {}
		for tier: int in range(4):
			var profile := Profiles.capture(row.direction,tier)
			check(profile.id == expected.id and profile.revision == 1 and profile.view == row.direction and profile.tier == tier, "Explicit captured identity " + label)
			var shape := Profiles.local_shape(profile)
			check(shape.a == point(expected.a) and shape.b == point(expected.b) and shape.radius == float(expected.radius_native) * (47.0 / 56.0), "Exact authored local shape " + label)
			var result := Profiles.evaluate(profile,origin,row.kind,feet)
			check(result.valid and result.hit == row.hit and result.body == expected_body, "Independent shape/body oracle " + label)
			var dist: float = float(result.distance_squared)
			check(absf(dist - float(row.dist2)) <= maxf(0.00000001,dist*0.000000000001), "Independent scalar squared distance " + label)
			check(result.axis_a == origin + point(expected.a) and result.axis_b == origin + point(expected.b), "World F32 axes " + label)
			if tier > 0:
				check(result == previous, "Tier changes only capture identity " + label)
			previous = result
			if result.hit:
				witness_cases += 1
				check(Profiles.Backend.closed_contains(result.body,result.impact_point) and result.impact_point == result.body_point,"Actual pre-push body witness " + label)
			else:
				miss_cases += 1
				check(not result.impact_point.is_finite(),"No witness on miss " + label)
			tier_evaluations += 1
	for wrong: Variant in ["right","down","",true]:
		check(Profiles.capture(wrong,0).is_empty(),"No implicit other direction")
	for invalid: Variant in [-1,4,1.0,true,"0"]:
		check(Profiles.capture("up",invalid).is_empty(),"No implicit tier")
	var good := Profiles.capture("up",0)
	var bad := good.duplicate()
	bad.revision = 2
	check(not Profiles.evaluate(bad,Vector2.ZERO,"slime",Vector2.ZERO).valid,"Wrong revision is unsupported")
	bad = good.duplicate()
	bad.id = "family.W.impact01"
	check(not Profiles.evaluate(bad,Vector2.ZERO,"slime",Vector2.ZERO).valid,"Wrong view/profile pairing is unsupported")
	check(not Profiles.evaluate(good,Vector2.INF,"slime",Vector2.ZERO).valid,"Nonfinite hero rejected")
	check(not Profiles.evaluate(good,Vector2.ZERO,"slime",Vector2.INF).valid,"Nonfinite victim rejected")
	check(not Profiles.evaluate(good,Vector2.ZERO,"unknown",Vector2.ZERO).valid,"Unknown species has no generic body")
	check(tier_evaluations == 2304 and witness_cases > 0 and miss_cases > 0,"All oracle cases and both outcomes")
	for path: String in freeze.pins:
		check(FileAccess.get_sha256(path) == freeze.pins[path], "Pinned input stable " + path)
	var report := FileAccess.open(output+"/report01.json", FileAccess.WRITE)
	report.store_string(JSON.stringify({
		"schema": "lv_sword_arc6_candidate_geometry_native02", "checks": checks, "failures": failures,
		"pure_rows": fixture.cases.size(), "tier_evaluations": tier_evaluations,
		"hit_witnesses": witness_cases, "misses_without_witness": miss_cases,
		"normal_publication": false, "controller_approval": false,
	}, "\t"))
	report.close()
	print("Sword contact arc6: %d checks, %d failures, %d evaluated material cases." % [checks,failures.size(),tier_evaluations])
	quit(0 if failures.is_empty() else 1)

