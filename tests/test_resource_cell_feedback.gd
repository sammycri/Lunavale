extends SceneTree
## Pure synthetic resolved geometry. No PNG, Main or artistic approval.
const Feedback = preload("res://scripts/resource_cell_feedback.gd")
var checks:=0
var failures: Array[String]=[]

func _initialize() -> void:
	var one: Dictionary=_pose(Vector2i.ONE)
	one.impact_point=Vector2(816.125,677.05)
	var original: Dictionary=one.duplicate(true)
	var small: Dictionary=Feedback.at_cell(one,Vector2i(25,21))
	_check(small.valid and small.point==one.impact_point and small.policy=="authored_1x1","Small approved anchor remains byte-equivalent as Vector2")
	_check(one==original,"Presentation does not mutate supplied geometry")
	var horizontal: Dictionary=_pose(Vector2i(2,1))
	horizontal.face=PackedVector2Array([Vector2(806,675),Vector2(858,675),Vector2(858,685),Vector2(806,685)])
	horizontal.anchor_rounding_offset=Vector2(0.5,0.1)
	_check_point(horizontal,Vector2i(25,21),Vector2(816.5,676.1),"Left occupied cell carries raster offset")
	_check_point(horizontal,Vector2i(26,21),Vector2(848.5,676.1),"Right cell has its own presentation, not center of whole object")
	var vertical: Dictionary=_pose(Vector2i(1,2))
	vertical.face=PackedVector2Array([Vector2(806,677),Vector2(826,677),Vector2(826,717),Vector2(806,717)])
	_check_point(vertical,Vector2i(25,21),Vector2(816,677),"Northern cell clips to the actual front of the upper face")
	_check_point(vertical,Vector2i(25,22),Vector2(816,708),"Southern cell projects inside the face")
	var large: Dictionary=_pose(Vector2i(2,2))
	large.face=PackedVector2Array([Vector2(806,677),Vector2(858,677),Vector2(858,707),Vector2(806,707)])
	large.anchor_rounding_offset=Vector2(0.5,0.5)
	var points: Array[Vector2]=[]
	for local: Vector2i in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]:
		var cell:=Vector2i(25,21)+local
		var result: Dictionary=Feedback.at_cell(large,cell)
		var expected:=Vector2(816.5+32*local.x,677 if local.y==0 else 707)
		_check(result.valid and Vector2(result.point).distance_to(expected)<0.0001,"Each of four cells selects its own part of one face")
		_check(not points.has(result.point),"Four occupied cells do not collapse to one fixed spark")
		points.append(result.point)
		_check(result.cell==cell,"Output preserves the frozen cell")
		_check(not result.has("allowed") and not result.has("damage") and not result.has("heading"),"Feedback never returns gameplay authorization or an adjusted trajectory")
	# Signed-world translation carries face and rounding without changing policy.
	var shifted: Dictionary=large.duplicate(true)
	var delta:=Vector2(-1600,-1344)
	shifted.footprint=Rect2i(-25,-21,2,2)
	for i: int in range(shifted.face.size()): shifted.face[i]+=delta
	_check_point(shifted,Vector2i(-25,-21),Vector2(816.5,677)+delta,"Negative map coordinates retain the identical local result")
	for outside: Vector2i in [Vector2i(24,21),Vector2i(27,21),Vector2i(25,20),Vector2i(25,23)]:
		_check(not Feedback.at_cell(large,outside).valid,"Cannot silently redirect an unoccupied cell")
	for edit: Dictionary in [{"valid":false},{"footprint":Rect2i(25,21,3,1)},
		{"face":PackedVector2Array()},{"face":PackedVector2Array([Vector2.ZERO,Vector2.ONE,Vector2(2,2)])},
		{"face":PackedVector2Array([Vector2.INF,Vector2.RIGHT,Vector2.DOWN])},
		{"face_height_world":0},{"face_height_world":NAN},{"anchor_rounding_offset":Vector2.INF}]:
		var invalid: Dictionary=large.duplicate(true)
		invalid.merge(edit,true)
		_check(not Feedback.at_cell(invalid,Vector2i(25,21)).valid,"Malformed geometry fails explicitly: "+str(edit.keys()))
	print(("PASS" if failures.is_empty() else "FAIL")+": %d cell-feedback checks; %d failures"%[checks,failures.size()])
	for failure: String in failures: printerr(failure)
	quit(0 if failures.is_empty() else 1)

func _pose(size: Vector2i) -> Dictionary:
	return {"valid":true,"footprint":Rect2i(Vector2i(25,21),size),
		"face":PackedVector2Array([Vector2(806,675),Vector2(858,675),Vector2(858,717),Vector2(806,717)]),
		"impact_point":Vector2(816,677.05),"face_height_world":12.0,"anchor_rounding_offset":Vector2.ZERO}

func _check_point(pose: Dictionary,cell: Vector2i,expected: Vector2,message: String) -> void:
	var before: Dictionary=pose.duplicate(true)
	var result: Dictionary=Feedback.at_cell(pose,cell)
	_check(result.valid and Vector2(result.get("point",Vector2.INF)).distance_to(expected)<0.0002,message)
	_check(pose==before,"Pure presentation keeps footprint/geometry intact")

func _check(ok: bool,message: String) -> void:
	checks+=1
	if not ok: failures.append(message)
