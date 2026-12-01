extends SceneTree
## Synthetic pure rigid geometry only; no PNG, Main, input or art approval.
const Review = preload("res://scripts/review/authored_contact_pose.gd")
const Normal = preload("res://scripts/semantic_renderer.gd")
var checks := 0
var failures: Array[String]=[]
var output_root := ""

func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only one --evidence-root is supported");quit(2);return
	if output_root.is_empty():output_root="res://test-results/authored_contact_pose_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use a NEW bounded test-results directory");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:push_error("Cannot create output directory");quit(2);return
	var before: Dictionary=_hashes()
	var fixture: Dictionary=_fixture()
	var original: Dictionary=fixture.duplicate(true)
	var feet:=Vector2(100.375,200.625)
	var pose: Dictionary=Review.prepare(fixture.sample,fixture.equipment,feet,fixture.contract)
	_check(bool(pose.get("valid",false)),"Explicit authored S contact composes without changing fixed feet")
	if pose.get("valid",false):
		_check(pose.feet==feet and pose.review_only and not pose.publication and not pose.canonical_contact_claim,"Review labels never claim canonical/publication authority")
		_check(not pose.source_validation_performed,"Pure geometry does not pretend to validate pixels or anatomy")
		_check(Vector2(pose.native_working_edge).distance_to(Vector2(32,82))<0.001,"Native edge is derived from rigid tool, not solved toward a target")
		_check(pose.native_contact_error<=0.001 and pose.contact_error<=0.708,"World mismatch is bounded only by declared native arithmetic and rounding")
		_check(pose.body_origin==(feet-Vector2(32,60)*(47.0/56.0)).round() and pose.body_size==Vector2(54,67),"Expanded64x80 canvas retains original pivot and47/56 density")
		_check(pose.primary_error<=2 and pose.secondary_error<=2,"Both grips satisfy the same published raster tolerance")
		_check(pose.commands.size()==2 and pose.commands[1].rotation==PI and pose.commands[1].factor==47.0/56.0,"Equipment keeps exact authored rotation and uniform density")
		var command: Dictionary=pose.commands[0]
		command.path="res://tests/output_alias_probe.png"
		_check(fixture==original,"Returned commands cannot alias/mutate source layer metadata")
	var normal: Dictionary=Normal.prepare(fixture.sample,fixture.equipment,feet)
	_check(not normal.valid and normal.reason_code=="noncanonical_contact","Normal canonical renderer still refuses the different contact; no disguised bypass")
	for location: Vector2 in [Vector2(0.5,0.5),Vector2(-100.25,-200.75),Vector2(999.875,1555.125)]:
		var translated: Dictionary=Review.prepare(fixture.sample,fixture.equipment,location,fixture.contract)
		_check(translated.get("valid",false) and translated.get("feet")==location,"Fixed positive/negative feet remain caller supplied:"+str(location))
	var raw_contract: Dictionary=fixture.contract.duplicate(true)
	for key: String in ["canvas","pivot","registration_offset","contact_native"]:
		var value: Vector2=raw_contract[key];raw_contract[key]=[value.x,value.y]
	_check(Review.prepare(fixture.sample,fixture.equipment,feet,raw_contract).valid,"Explicit JSON coordinate pairs decode without implicit retarget")
	for edit: Dictionary in [{"contact_native":Vector2(32,90)},{"height":48},{"publication":true},{"publication":1},{"schema":1},{"feet_policy":"snap"},{"equipment_policy":"stretch"},{"registration_offset":Vector2(0,1)},{"target_world":Vector2(976,365)},{"direction":"right"}]:
		var contract: Dictionary=fixture.contract.duplicate(true);contract.merge(edit,true)
		_check(not Review.prepare(fixture.sample,fixture.equipment,feet,contract).valid,"Reject malformed/retargeting contract:"+str(edit))
	var forged: Dictionary=fixture.duplicate(true)
	forged.sample.contact_native=Vector2(32,90);forged.contract.contact_native=Vector2(32,90)
	_check(not Review.prepare(forged.sample,forged.equipment,feet,forged.contract).valid,"Matching forged declared points cannot replace real rigid edge")
	var detached: Dictionary=fixture.duplicate(true)
	detached.sample.sockets.secondary_hand+=Vector2(12,0)
	_check(not Review.prepare(detached.sample,detached.equipment,feet,detached.contract).valid,"Detached secondary palm remains invalid")
	var hidden: Dictionary=fixture.duplicate(true);hidden.sample.tool.visible=false
	_check(not Review.prepare(hidden.sample,hidden.equipment,feet,hidden.contract).valid,"Contact still cannot hide the tool to avoid grip/edge review")
	var one_hand: Dictionary=fixture.duplicate(true);one_hand.sample.sockets.secondary_active=false
	_check(not Review.prepare(one_hand.sample,one_hand.equipment,feet,one_hand.contract).valid,"Two-hand contact still cannot disable the secondary grip")
	var wrong: Dictionary=fixture.duplicate(true);wrong.sample.tool.rotation="PI"
	_check(not Review.prepare(wrong.sample,wrong.equipment,feet,wrong.contract).valid,"Wrong rotation type is refused without composing")
	var swapped: Dictionary=fixture.equipment.duplicate(true);swapped.path="res://tests/pure_virtual_tool_second_material.png"
	var alternate: Dictionary=Review.prepare(fixture.sample,swapped,feet,fixture.contract)
	_check(alternate.get("valid",false) and alternate.commands[1].path==swapped.path,"Separate equipment can change source while keeping the same authored rig")
	_check(fixture==original,"Every accepted/refused compose leaves all caller inputs unchanged")
	var after: Dictionary=_hashes();_check(before==after,"Normal/review source bytes unchanged during pure test")
	var report: Dictionary={"schema":"lv_authored_contact_pose_pure_test01","checks":checks,"failures":failures,"passed":failures.is_empty(),"sources_before":before,"sources_after":after,"sample_pose":pose,"scope":"Synthetic rigid S contact-still geometry with virtual resource paths, not real anatomy/source pixels, cycle, optical mineral contact, action authority, Main or publication. No normal canonical renderer change; no source generation."}
	var output:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if output!=null:output.store_string(JSON.stringify(report,"\t",true,true));output.close()
	else:failures.append("Cannot write pure report")
	print("AUTHORED CONTACT PURE | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)

func _check(condition: bool,message: String) -> void:
	checks+=1
	if not condition:failures.append(message)

func _fixture() -> Dictionary:
	var sample: Dictionary={"valid":true,"dataset_id":"pure_authored_contact_S","family":"pickaxe","direction":"down","scale_height":56,"canvas":Vector2(64,80),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"contact_native":Vector2(32,82),"layers":[{"path":"res://tests/pure_virtual_body.png","rect":Rect2(0,0,64,80),"depth":0}],"sockets":{"primary_hand":Vector2(32,62),"secondary_hand":Vector2(32,72),"secondary_active":true},"tool":{"origin":Vector2(32,62),"rotation":PI,"depth":10,"visible":true}}
	var equipment: Dictionary={"valid":true,"dataset_id":"pure_authored_contact_S","scale_height":56,"path":"res://tests/pure_virtual_tool.png","rect":Rect2(0,0,20,40),"grip_primary":Vector2(10,20),"grip_secondary":Vector2(10,10),"working_edge":Vector2(10,0)}
	var contract: Dictionary={"schema":Review.SCHEMA,"review_id":"synthetic_S_contact_only","family":"pickaxe","direction":"down","dataset_id":"pure_authored_contact_S","canvas":Vector2(64,80),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"contact_native":Vector2(32,82),"height":47,"feet_policy":"fixed","equipment_policy":"rigid","publication":false}
	return {"sample":sample,"equipment":equipment,"contract":contract}

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/review/authored_contact_pose.gd","res://tests/test_authored_contact_pose.gd","res://scripts/semantic_renderer.gd","res://scripts/work_intent.gd","res://scripts/main.gd","res://assets/art/action_v6/mining_publication.json"]:result[path]=FileAccess.get_sha256(path)
	return result
