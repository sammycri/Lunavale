extends SceneTree

const Bridge = preload("res://tests/mining_south_bridge_layer01.gd")
const LAYER_PATH := "res://tests/mining_south_bridge_layer01.gd"
const LAYER_SHA := "33d9c9108a0c2987508b5e142c1c8181bf6c61877fecb3e52e88b055352d7786"
const FOCAL_PATH := "res://tests/review_main_mining_south_bridge01.gd"
const FOCAL_SHA := "63f353b30d358e1cc534a5338518a949d11b7e05c373c57ed346490cab4ab388"
var checks := 0
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(okay: bool,label: String) -> bool:
	checks += 1
	if not okay:
		failures.append(label)
	return okay

func _run() -> void:
	var directory := ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="):
			directory = argument.trim_prefix("--evidence-root=")
	if not directory.begins_with("res://test-results/") or directory.contains("..") or DirAccess.dir_exists_absolute(directory):
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(directory)
	var saved := root.get_node_or_null("Game")
	if saved == null or not _check(saved.save_override.is_empty(),"No competing private save"):
		quit(2)
		return
	var backup: Dictionary = saved.pack().duplicate(true)
	var old_override: String = saved.save_override
	saved.save_override = "user://south_bridge_layer_%d_%d/state.json" % [OS.get_process_id(),Time.get_ticks_usec()]
	var report := {}
	if _check(FileAccess.get_sha256(LAYER_PATH)==LAYER_SHA and FileAccess.get_sha256(FOCAL_PATH)==FOCAL_SHA,"Signed focal and plug-in sources"):
		var scene := load("res://scenes/main.tscn") as PackedScene
		var original := load(FOCAL_PATH) as Script
		if _check(scene != null and scene.can_instantiate() and original != null and original.can_instantiate(),"Original joint controller resolves"):
			var focal := scene.instantiate()
			focal.set_script(original)
			root.add_child(focal)
			focal.set_process(false)
			var bridge := Bridge.new(focal.s8_material_source)
			if _check(bridge.ready and focal.bridge_ready,"Both signed texture shelves resolve the intermediate art"):
				report = _compare(focal,bridge)
			focal.free()
	var restored: bool = saved.unpack(backup)
	saved.save_override = old_override
	_check(restored and saved.save_override==old_override,"Original progress restored")
	var output := FileAccess.open(directory+"/report01.json",FileAccess.WRITE)
	if output == null:
		quit(2)
		return
	output.store_string(JSON.stringify({"schema":"lv_south_bridge_layer_equivalence01","passed":failures.is_empty(),
		"checks":checks,"failures":failures,"normal_publication":false,"restored":restored,
		"layer_sha256":LAYER_SHA,"focal_sha256":FOCAL_SHA,"matrix":report},"\t"))
	output.close()
	quit(0 if failures.is_empty() else 1)

func _compare(focal: Node,bridge: RefCounted) -> Dictionary:
	var stances := [Vector2.ZERO,Vector2(120.25,230.375),Vector2(-12.5,-63.25),
		Vector2(972.6426,338.1387),Vector2(972.6426,341.872),Vector2(972.6426,346.9981)]
	var inside := [.164,5.0/30.0,.175,11.0/60.0,.1899]
	var outside := [0.0,.150,.1639,.190,.230,.475,INF]
	var inside_count := 0
	var outside_count := 0
	for tier: int in range(4):
		for stance: Vector2 in stances:
			var expected: Dictionary = focal._s_bridge_prepare(stance,tier)
			_check(expected.get("valid",false),"Original signed pose valid for material and stance")
			for age: float in inside:
				var composed: Dictionary = bridge.pose_for_elapsed(stance,tier,age)
				_check(composed == expected,"Plug-in is byte-for-byte equivalent to focal draw commands and body rig")
				inside_count += 1
			for age: float in outside:
				var composed: Dictionary = bridge.pose_for_elapsed(stance,tier,age)
				_check(composed.is_empty(),"Existing poses including native K2 fall through outside 164–190 ms")
				outside_count += 1
	for tier: int in [-1,4]:
		_check(bridge.pose_for_elapsed(Vector2.ZERO,tier,.166).is_empty(),"No out-of-domain material")
	return {"exact_poses":inside_count,"fallback_poses":outside_count,"materials":4,"stances":stances.size()}
