extends SceneTree
## Pure synthetic review composition; virtual PNG authority, not source/art approval.
const Review = preload("res://scripts/review/authored_cycle_pose.gd")
const Base = preload("res://scripts/semantic_renderer.gd")
var checks:=0
var failures: Array[String]=[]
var output_root:=""

func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only one --evidence-root is supported");quit(2);return
	if output_root.is_empty():output_root="res://test-results/authored_cycle_pose_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use a NEW bounded test-results directory");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:push_error("Cannot create evidence directory");quit(2);return
	var before:=_hashes()
	var observations: Array[Dictionary]=[]
	for key: int in range(5):
		var fixture:=_fixture(key)
		var original: Dictionary=fixture.duplicate(true)
		for feet: Vector2 in [Vector2(100.375,200.625),Vector2(-100.25,-200.75),Vector2(976.642578125,345.604248046875)]:
			var pose: Dictionary=Review.prepare(fixture.sample,fixture.equipment,feet,fixture.contract,fixture.authority)
			_check(pose.get("valid",false),"Compose fixed native key%d at %s"%[key,str(feet)])
			if not pose.get("valid",false):continue
			_check(pose.feet==feet and pose.body_origin==(feet-Vector2(32,60)*(47.0/56.0)).round() and pose.body_size==Vector2(54,81),"Fixed feet, pivot and64x96 raster retained")
			_check(pose.review_only and not pose.publication and not pose.canonical_contact_claim and not pose.source_validation_performed,"Review bounds are not art/source/canonical authority")
			_check(pose.scale==47.0/56.0 and pose.contact_checked==(key==2),"Uniform factor; only K2 is the contact edge oracle")
			_check((pose.native_contact_error==null and pose.contact_expected==null) if key!=2 else (pose.native_contact_error<=0.001 and pose.contact_error<=0.708),"Noncontact keys carry no false contact check")
			var equipment_count:=0
			for command: Dictionary in pose.commands:
				if command.kind=="equipment":
					equipment_count+=1
					_check(command.rotation==fixture.sample.tool.rotation and command.factor==47.0/56.0,"Equipment segments share one authored rigid transform")
			_check(equipment_count==(2 if fixture.sample.tool.visible else 0),"Explicit terminal visibility changes commands, not body registration")
			if fixture.sample.tool.visible:_check(pose.primary_error<=2 and pose.secondary_error<=2,"Visible two-hand poses obey actual raster grip tolerance")
			var partition: Dictionary=Base.world_partition(pose.commands,feet.y,feet.y+40)
			_check(partition.behind.size()+partition.foreground.size()==pose.commands.size(),"Normal world partition preserves every emitted command")
			observations.append(pose.duplicate(true))
			pose.commands[0].path="res://tests/no_alias.png"
		_check(fixture==original,"Accepted preparation does not alias caller dictionaries")
	var contact:=_fixture(2)
	_check(not Base.prepare(contact.sample,contact.equipment,Vector2(100,200)).valid,"Canonical normal renderer remains unchanged and refuses noncanonical contact")
	for entry: Array in [[0.0,0],[0.149999,0],[0.150,1],[0.189999,1],[0.190,2],[0.229999,2],[0.230,3],[0.399999,3],[0.400,4],[0.475,4],[-0.001,-1],[0.476,-1],[NAN,-1]]:
		_check(Review.key_for_elapsed(float(entry[0]))==int(entry[1]),"Five-key fixed schedule:"+str(entry[0]))
	var json_contract: Dictionary=contact.contract.duplicate(true)
	for key: String in ["canvas","pivot","registration_offset","contact_native"]:
		var point: Vector2=json_contract[key];json_contract[key]=[point.x,point.y]
	json_contract=JSON.parse_string(JSON.stringify(json_contract))
	_check(Review.prepare(contact.sample,contact.equipment,Vector2(100,200),json_contract,contact.authority).valid,"JSON contract numeric roundtrip preserves explicit native geometry/timing")
	for patch: Dictionary in [{"schema":1},{"schema":"lv_authored_contact_still_review1"},{"family":"hoe"},{"direction":"right"},{"publication":true},{"publication":1},{"dataset_id":"foreign"},{"canvas":[64,80]},{"pivot":[32,61]},{"registration_offset":[0,1]},{"height":56},{"contact_frame":1},{"contact_ms":140},{"duration_ms":500},{"key_starts_ms":[0,150,191,230,400]},{"key_starts_ms":[0,150,190,230,400.5]},{"contact_native":[32,85]},{"target_world":[960,384]}]:
		var changed: Dictionary=contact.duplicate(true);changed.contract.merge(patch,true)
		_refuse(changed,"Contract refuses retiming/retarget/schema:"+str(patch))
	for patch: Dictionary in [{"key_index":5},{"key_index":-1},{"key_index":"2"},{"dataset_id":"foreign"},{"scale_height":57},{"canvas":Vector2(64,80)},{"pivot":Vector2(32,59)},{"registration_offset":Vector2(0,-1)},{"contact_native":Vector2(32,85)},{"scale":1.2},{"target_cell":Vector2i(29,11)}]:
		var changed: Dictionary=contact.duplicate(true);changed.sample.merge(patch,true)
		_refuse(changed,"Sample cannot silently vary rig registration/scale:"+str(patch))
	for key: String in ["primary_hand","secondary_hand"]:
		var changed: Dictionary=contact.duplicate(true);changed.sample.sockets[key]+=Vector2(12,0)
		_refuse(changed,"Visible detached palm:"+key)
	var no_second: Dictionary=contact.duplicate(true);no_second.sample.sockets.secondary_active=false
	_refuse(no_second,"Contact may not disable its visible second grip")
	var hidden: Dictionary=contact.duplicate(true);hidden.sample.tool.visible=false
	_refuse(hidden,"Contact may not hide metal to bypass contact/grips")
	var wrong_flag: Dictionary=contact.duplicate(true);wrong_flag.sample.tool.visible=1
	_refuse(wrong_flag,"Visibility is an authored boolean, not truthy coercion")
	var wrong_secondary: Dictionary=contact.duplicate(true);wrong_secondary.sample.sockets.secondary_active=0
	_refuse(wrong_secondary,"Secondary activation is an explicit boolean")
	var deviated: Dictionary=contact.duplicate(true);deviated.sample.tool.rotation+=0.2
	_refuse(deviated,"Contact tool must retain the true native edge")
	var forged: Dictionary=contact.duplicate(true);forged.sample.contact_native+=Vector2(1,0);forged.contract.contact_native=forged.sample.contact_native
	_refuse(forged,"Matching declarations cannot replace the fixed manual03 contact")
	var one_hand:=_fixture(1);one_hand.sample.sockets.secondary_active=false;one_hand.sample.sockets.secondary_hand=Vector2(1,1)
	_check(Review.prepare(one_hand.sample,one_hand.equipment,Vector2(100,200),one_hand.contract,one_hand.authority).valid,"Noncontact one-hand pose is explicit, with primary still attached")
	one_hand.sample.sockets.primary_hand+=Vector2(12,0)
	_refuse(one_hand,"Disabling secondary never relaxes visible primary grip")
	var noncontact:=_fixture(1)
	_check(Review.prepare(noncontact.sample,noncontact.equipment,Vector2.ZERO,noncontact.contract,noncontact.authority).valid,"Lift pose does not falsely aim at K2 contact")
	for mode: String in ["missing","size","digest","outside","layer_canvas","segments_gap","segments_overlap","depth","tool_scale","body_scale","equipment_scale"]:
		var changed: Dictionary=contact.duplicate(true)
		match mode:
			"missing":changed.authority.erase(changed.equipment.path)
			"size":changed.authority[changed.equipment.path].size=[39,56]
			"digest":changed.authority[changed.equipment.path].sha256=1
			"outside":changed.sample.layers[0].rect.position=Vector2(65,0)
			"layer_canvas":changed.sample.layers[0].rect.size=Vector2(63,96)
			"segments_gap":changed.equipment.segments[1].rect.size.y=22
			"segments_overlap":changed.equipment.segments[1].rect.position.y=32
			"depth":changed.sample.tool.depth=0
			"tool_scale":changed.sample.tool.scale=1.1
			"body_scale":changed.sample.layers[0].scale=1.1
			"equipment_scale":changed.equipment.factor=1.1
		_refuse(changed,"Authority/bounds/segments/order cannot silently deform:"+mode)
	var absent_hidden:=_fixture(4);absent_hidden.authority.erase(absent_hidden.equipment.path)
	_refuse(absent_hidden,"Hidden key still requires its declared equipment source authority")
	var after:=_hashes();_check(before==after,"Normal renderer/Main/STILL/work intent and input sources remain literal")
	var report: Dictionary={"schema":"authored_native_cycle_pure_test01","is_gate":false,"passed":failures.is_empty(),"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,"observations":observations,"scope":"Synthetic rigid five-key S review composition with virtual source authority. No PNG bytes, palms/anatomy, optical contact, Main action, full cycle art or publication acceptance. Normal renderer is not modified."}
	var output:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if output!=null:output.store_string(JSON.stringify(report,"\t",true,true));output.close()
	else:failures.append("Cannot write report")
	print("AUTHORED CYCLE PURE | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)

func _fixture(key: int) -> Dictionary:
	var origin:=Vector2(32,40)
	var rotation:=0.0
	var secondary:=Vector2(32,32)
	if key==2:origin=Vector2(28,61);rotation=2.5213431676069717;secondary=Vector2(33,67)
	var sample: Dictionary={"valid":true,"dataset_id":"synthetic_S_cycle_review","family":"pickaxe","direction":"down","scale_height":56,"canvas":Vector2(64,96),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"contact_native":Review.CONTACT,"key_index":key,"layers":[{"path":"res://tests/virtual_cycle_body.png","rect":Rect2(0,0,64,96),"depth":0},{"path":"res://tests/virtual_cycle_hands.png","rect":Rect2(0,0,64,96),"depth":20}],"sockets":{"primary_hand":origin,"secondary_hand":secondary,"secondary_active":key not in [0,4]},"tool":{"origin":origin,"rotation":rotation,"depth":10,"visible":key not in [0,4]}}
	var equipment: Dictionary={"valid":true,"dataset_id":sample.dataset_id,"scale_height":56,"path":"res://tests/virtual_cycle_tool.png","rect":Rect2(0,0,40,56),"grip_primary":Vector2(14,32),"grip_secondary":Vector2(14,24),"working_edge":Vector2(24,9),"segments":[{"rect":Rect2(0,0,40,33),"depth_offset":0},{"rect":Rect2(0,33,40,23),"depth_offset":-20}]}
	var contract: Dictionary={"schema":Review.SCHEMA,"review_id":"synthetic_only","family":"pickaxe","direction":"down","dataset_id":sample.dataset_id,"canvas":sample.canvas,"pivot":sample.pivot,"registration_offset":Vector2.ZERO,"contact_native":Review.CONTACT,"contact_frame":2,"key_starts_ms":[0,150,190,230,400],"duration_ms":475,"contact_ms":190,"height":47,"feet_policy":"fixed","equipment_policy":"rigid","publication":false}
	var authority: Dictionary={}
	for path: String in ["res://tests/virtual_cycle_body.png","res://tests/virtual_cycle_hands.png","res://tests/virtual_cycle_tool.png"]:authority[path]={"sha256":"a".repeat(64),"size":[128,96] if "tool" not in path else [40,56]}
	return {"sample":sample,"equipment":equipment,"contract":contract,"authority":authority}

func _refuse(fixture: Dictionary,label: String) -> void:
	var original: Dictionary=fixture.duplicate(true)
	_check(not Review.prepare(fixture.sample,fixture.equipment,Vector2(100,200),fixture.contract,fixture.authority).valid,label)
	_check(fixture==original,"Refused input remains immutable:"+label)

func _check(condition: bool,message: String) -> void:
	checks+=1
	if not condition:failures.append(message)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/review/authored_cycle_pose.gd","res://tests/test_authored_cycle_pose.gd","res://scripts/review/authored_contact_pose.gd","res://scripts/semantic_renderer.gd","res://scripts/work_intent.gd","res://scripts/main.gd","res://assets/art/action_v6/mining_publication.json"]:result[path]=FileAccess.get_sha256(path)
	return result
