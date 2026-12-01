extends "res://tests/export_mining_pose_north_east01.gd"
## Compare the real V4 reader's commands against the authored East compositor.
const FrameFamily = preload("res://scripts/mining_frame_family.gd")
const Intent = preload("res://scripts/work_intent.gd")
const SampleRoot := "res://docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01/pose_export02/samples/"
const ProfileSha := "cdf750d285bce4dae49a0bdcce04e27260a8462a6201e5b94c069fe4b709ce95"
const EastSha := "256eb38efb3eaf4b9a997fa40c28683fe0efe09109b2a983f2d41bd26fc03824"
const RecheckMs := [0,39,40,41,58,59,70,99,100,139,140,179,180,181,249,279,280,399,400,474]
var reader := FrameFamily.new()
var checked := 0
var actual_shifts: Dictionary = {}
var actual_bands: Dictionary = {}
var cuffs := 0
var failure: Array = []

func _export() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].begins_with("--evidence-root=res://test-results/") or ".." in args[0]:
		_refuse("Fresh output required")
		return
	var output := args[0].trim_prefix("--evidence-root=")
	if DirAccess.dir_exists_absolute(output) or DirAccess.make_dir_recursive_absolute(output) != OK:
		_refuse("Output must be new")
		return
	if FileAccess.get_sha256(SampleRoot + "profile_four_static01.json") != ProfileSha \
		or FileAccess.get_sha256(SampleRoot + "east_variants01.json") != EastSha:
		_refuse("Signed reader inputs changed")
		return
	for path: String in Pins:
		if FileAccess.get_sha256(path) != Pins[path]:
			_refuse("Signed reference changed: " + path)
			return
	published = _read(SourceRoot + "mining_lunavale_family02/full_approved01/profile_approved01.json")
	east_fixture = _read(SourceRoot + "mining_east_lane_contact01/contact01/fixture01.json")
	east_audit = _read("res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_tiers01/east_tier_geometry01.json")
	var loaded := reader.configure_family(_read(SampleRoot + "profile_four_static01.json"), load)
	var dynamic := reader.configure_east(_read(SampleRoot + "east_variants01.json"), load)
	if not loaded.valid or not dynamic.valid:
		_refuse("Reader refused signed data: " + str([loaded,dynamic]))
		return
	var boundary: Array[Vector2] = []
	# Sweep both sides of the semantic column and row edges in all bands.
	for band: String in Bands:
		var geometry := _east_model(2,0,band)
		var delta := _east_offsets(band,geometry.gear)
		for x: float in [0.0,2.999,3.0,3.001,31.999]:
			for y: float in [-2.001,-2.0,-.001,0.0,1.999,2.0]:
				var local := Vector2(fposmod(x-float(delta[0]),32.0),fposmod(y-float(delta[1]),32.0))
				boundary.append(local + Vector2(64,-64))
	for tier: int in range(4):
		for feet: Vector2 in Feet + [Vector2(100,12.999),Vector2(100,13),Vector2(100,19),Vector2(100,19.001),Vector2(-100,-13)]:
			if not _compare_pose(tier,feet,range(475)):
				break
		for feet: Vector2 in boundary:
			if not failure.is_empty() or not _compare_pose(tier,feet,RecheckMs):
				break
		if not failure.is_empty():
			break
	var passed := failure.is_empty() and actual_bands.size() == 3 and cuffs > 0
	var result := {"passed":passed,"normal_publication":false,"reader_samples":checked,
		"bands":actual_bands.keys(),"shift_values":actual_shifts.keys(),"cuff_frames":cuffs,"first_mismatch":failure,
		"static_profile_sha256":ProfileSha,"east_variants_sha256":EastSha,
		"reader_sha256":FileAccess.get_sha256("res://scripts/mining_frame_family.gd"),
		"east_reader_sha256":FileAccess.get_sha256("res://scripts/mining_frame_east.gd")}
	_write(output + "/report01.json", result)
	print("EAST FRAME READER | samples=%d cuffs=%d passed=%s" % [checked,cuffs,str(passed)])
	quit(0 if passed else 1)

func _compare_pose(tier: int, feet: Vector2, ages: Array) -> bool:
	var intent := Intent.capture(feet,Vector2.RIGHT,"mine","pickaxe",tier)
	var low := reader.capture_branch(intent,false)
	var high := reader.capture_branch(intent,true)
	if not low.valid or not high.valid or not low.capture.contact_head().is_empty() or high.capture.contact_head().is_empty():
		failure = [tier,feet,"branch_capture"]
		return false
	var row := fposmod(feet.y,32.0)
	var band := "high" if row < 13.0 else "low" if row > 19.0 else "center"
	actual_bands[band] = true
	var models: Array[Dictionary] = []
	for key: int in range(5):
		models.append(_east_model(key,tier,band))
	var offset := _east_offsets(band,models[2].gear)
	var head := Vector2(float(feet.x)+float(offset[0]),float(feet.y)+float(offset[1]))
	for ms: int in ages:
		var age := ms/1000.0
		var key := 0 if ms < 100 else 1 if ms < 140 else 2 if ms < 180 else 3 if ms < 400 else 4
		var model: Dictionary = models[key]
		var baseline := Renderer.prepare(model.sample,model.gear,feet,47.0)
		var expected := Grip.prepare_east_k2(baseline,head) if key == 2 else Ramp.prepare(baseline,head,age,key)
		for capture_family: RefCounted in [low.capture,high.capture]:
			var actual: Dictionary = capture_family.resolve(capture_family.phase_for_elapsed(age),feet,47.0,"right",tier,"mine")
			if not actual.valid or not expected.valid or actual.prepared.commands != expected.commands:
				failure = [tier,feet,ms,actual.get("prepared",{}),expected]
				return false
			# Retraction has no rendered metal; only visible gear owns a point.
			if actual.prepared.working_edge.is_finite() and not Vector2(actual.prepared.working_edge).is_equal_approx(expected.working_edge):
				failure = [tier,feet,ms,"working_edge",actual.prepared.working_edge,expected.working_edge]
				return false
			for cmd: Dictionary in actual.prepared.commands:
				if cmd.path == Ramp.BRIDGE_SOURCE:
					cuffs += 1
			actual_shifts[str(expected.get("east_grip_shift",Vector2.ZERO))] = true
			checked += 1
	return true
