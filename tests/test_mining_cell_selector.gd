extends SceneTree

const Selector = preload("res://scripts/mining_cell_selector.gd")
const Work = preload("res://scripts/work_intent.gd")
const Grid = preload("res://scripts/world_grid.gd")
const RangeR2 = preload("res://scripts/review/cell_reach_r2.gd")
const FIXTURE := "res://tests/review_main_mining_joint_all_tiers01.gd"
const VIEWS := ["right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right"]

var comparisons := 0
var accepted := 0
var refused := 0
var empty := 0
var failure: Dictionary = {}

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene := load("res://scenes/main.tscn") as PackedScene
	var script := load(FIXTURE) as Script
	var review: Variant = scene.instantiate()
	review.set_script(script)
	root.add_child(review)
	review.set_process(false)
	if not _compare_fixture(review) or not _whole_cell(review) or not _frozen_pointer(review) or not _invalid_intents():
		push_error("Mining cell selector mismatch: " + str(failure))
	review.queue_free()
	await process_frame
	var record := {"passed":failure.is_empty(),"comparisons":comparisons,"accepted":accepted,
		"refused":refused,"empty":empty,"failure":failure,"fixture":FIXTURE,
		"fixture_sha256":FileAccess.get_sha256(FIXTURE),
		"selector_sha256":FileAccess.get_sha256("res://scripts/mining_cell_selector.gd")}
	print(JSON.stringify(record))
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root="):
			var output := arg.trim_prefix("--evidence-root=")
			if not output.begins_with("res://test-results/") or ".." in output:
				quit(2)
				return
			DirAccess.make_dir_recursive_absolute(output)
			var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
			if file == null:
				quit(2)
				return
			file.store_string(JSON.stringify(record, "\t") + "\n")
			file.close()
	quit(0 if failure.is_empty() else 1)

func _compare_fixture(review: Variant) -> bool:
	var region: String = review.world.region
	var phases := [0.0, 0.125, 1.125, 3.0, 5.0, 8.0, 12.9999, 13.0, 13.0001, 16.0,
		18.9999, 19.0, 19.0001, 22.0, 25.0, 28.0, 31.875, 31.9999]
	for tier: int in range(4):
		for view: int in range(VIEWS.size()):
			var heading: Vector2 = Work.DIRECTIONS[view]
			for base: Vector2 in [Vector2(-96.0, -64.0), Vector2(1024.0, 448.0)]:
				for y: float in phases:
					for x: float in phases:
						var origin := base + Vector2(x, y)
						var native := Work.capture(origin, heading, region, "pickaxe", tier)
						review.pointer_work_point = Vector2.INF
						var expected: Dictionary = review.mining_head_cell_snapshot(native)
						if expected.is_empty():
							failure = {"reason":"fixture scope","tier":tier,"view":VIEWS[view],"origin":origin}
							return false
						var pointers: Array[Vector2] = [Vector2.INF, Grid.center(expected.reached),
							Grid.center(Grid.cell_at(origin)), Grid.center(Grid.cell_at(origin) + Vector2i(7, 5))]
						for pointer: Vector2 in pointers:
							review.pointer_work_point = pointer
							var pointed := Work.capture(origin, heading, region, "pickaxe", tier, 0, pointer)
							if not _same(Selector.select_cell(pointed, pointer), review.mining_head_cell_snapshot(pointed),
								{"intent":pointed,"pointer":pointer,"view":VIEWS[view]}):
								return false
	return true

func _whole_cell(review: Variant) -> bool:
	var origin := Vector2(1013.125, 437.75)
	var heading: Vector2 = Work.DIRECTIONS[1]
	var native := Work.capture(origin, heading, review.world.region, "pickaxe", 0)
	var area := Grid.rect(Selector.select_cell(native).reached)
	var pointers: Array[Vector2] = [area.position, area.end - Vector2(0.125, 0.125),
		Vector2(area.end.x, area.get_center().y), Vector2(area.get_center().x, area.end.y)]
	for index: int in range(pointers.size()):
		var point := pointers[index]
		var pointed := Work.capture(origin, heading, review.world.region, "pickaxe", 0, 0, point)
		review.pointer_work_point = point
		var result := Selector.select_cell(pointed, point)
		if result.get("accepted", false) != (index < 2):
			failure = {"reason":"half-open boundary","point":point,"area":area,"result":result}
			return false
		if not _same(result, review.mining_head_cell_snapshot(pointed), {"mode":"half-open boundary","point":point}):
			return false
	return true

func _frozen_pointer(review: Variant) -> bool:
	# North's projection can cross two tiles just inside the start of a row.
	# WorkIntent falls back for this pointer, while the frozen raw point still
	# distinguishes the reached tile from an unrelated distant request.
	var origin := Vector2(48.0, 64.125)
	var near_edge := Vector2(48.0, 16.0)
	var wrong := Vector2(48.0, -48.0)
	var native := Work.capture(origin, Vector2.UP, review.world.region, "pickaxe", 0, 1, near_edge)
	review.hero = origin
	review.active_work_intent = native
	review._r2_binding = RangeR2.capture(native, near_edge)
	review.pointer_work_point = wrong
	var expected: Dictionary = review.mining_head_cell_snapshot(native)
	var valid_fallback: bool = not native.has("pointer_point") and native.cell == Vector2i(1, 1)
	var retained: bool = expected.get("accepted", false) and expected.reached == Vector2i(1, 0)
	var refused_moved: bool = not Selector.select_cell(native, wrong).get("accepted", true)
	if not (valid_fallback and retained and refused_moved):
		failure = {"reason":"raw pointer lifetime","expected":expected,"intent":native}
		return false
	return _same(Selector.select_cell(native, near_edge), expected, {"mode":"frozen raw pointer"})

func _invalid_intents() -> bool:
	var point := Vector2(24.0, 24.0)
	var intent := Work.capture(point, Vector2.RIGHT, "mine", "pickaxe", 0)
	var forged := intent.duplicate()
	forged.cell = Vector2i(7, 7)
	for invalid: Dictionary in [{}, forged, Work.capture(point, Vector2.RIGHT, "mine", "hoe", 0),
		Work.capture(point, Vector2.RIGHT, "mine", "pickaxe", 4)]:
		if not _same(Selector.select_cell(invalid), {}, {"intent":invalid}):
			return false
	for pointer: Vector2 in [Vector2(INF, 1.0), Vector2(NAN, 1.0), Vector2(1.0e12, 0.0)]:
		if not _same(Selector.select_cell(intent, pointer), {}, {"pointer":pointer}):
			return false
	return true

func _same(result: Dictionary, reference: Dictionary, context: Dictionary) -> bool:
	var expected := reference.duplicate()
	if not expected.is_empty():
		expected.schema = Selector.SCHEMA
	if result != expected:
		failure = {"context":context,"expected":expected,"actual":result}
		return false
	comparisons += 1
	if result.is_empty():
		empty += 1
	elif result.accepted:
		accepted += 1
	else:
		refused += 1
	return true
