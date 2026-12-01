extends SceneTree
## Pure rigid-compositor geometry. Synthetic source paths are intentional; this
## test neither draws/approves a generated character nor certifies animation.
const Renderer := preload("res://scripts/semantic_renderer.gd")
var checks:=0
var failures: Array[String]=[]

func _initialize() -> void:
	_run()

func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message)

func _fixture() -> Dictionary:
	# Independently authored E guide, matching the handoff's125degree rotation.
	var hand:=Vector2(57.966135,41.030273)
	var sample: Dictionary={"valid":true,"dataset_id":"synthetic-east-guide","family":"hoe","direction":"right","scale_height":56.0,"canvas":Vector2(96,112),"pivot":Vector2(48,72),"contact_native":Vector2(77.787234,72),"layers":[{"path":"res://synthetic/body.png","rect":Rect2(0,0,96,112),"depth":0},{"path":"res://synthetic/front_hand.png","rect":Rect2(0,0,96,112),"depth":20}],"sockets":{"primary_hand":hand,"secondary_hand":Vector2(67.795959,47.913190),"secondary_active":true},"tool":{"origin":hand,"rotation":deg_to_rad(125),"depth":10,"visible":true}}
	var equipment: Dictionary={"valid":true,"dataset_id":"synthetic-east-guide","path":"res://synthetic/hoe.png","rect":Rect2(40,64,40,64),"grip_primary":Vector2(14,42),"grip_secondary":Vector2(14,30),"working_edge":Vector2(28,8),"scale_height":56.0}
	return {"sample":sample,"equipment":equipment}

func _run() -> void:
	var fixture:=_fixture()
	var original:=fixture.duplicate(true)
	var zero: Dictionary=fixture.sample.duplicate(true)
	zero.registration_offset=Vector2.ZERO
	_check(Renderer.prepare(zero,fixture.equipment,Vector2(100.5,200.25))==Renderer.prepare(fixture.sample,fixture.equipment,Vector2(100.5,200.25)),"Missing registration remains exactly compatible with explicit zero")
	var registered: Dictionary=fixture.sample.duplicate(true)
	registered.registration_offset=Vector2(0,2)
	registered.contact_native-=Vector2(0,2)
	registered.sockets.primary_hand-=Vector2(0,2)
	registered.sockets.secondary_hand-=Vector2(0,2)
	registered.tool.origin-=Vector2(0,2)
	var north_register:=Renderer.prepare(registered,fixture.equipment,Vector2(100.5,200.25))
	var unregistered:=Renderer.prepare(fixture.sample,fixture.equipment,Vector2(100.5,200.25))
	_check(north_register.valid,"A fixed native registration composes with authored sockets")
	if north_register.valid:
		_check(north_register.commands[0].destination==Rect2(60,142,81,94),"Native registration2 aligns every body layer at the expected fractional-origin raster rectangle")
		_check(north_register.commands[2].destination==north_register.commands[0].destination,"Foreground hands share the same registered body canvas")
		_check(north_register.working_edge==unregistered.working_edge,"Compensated native tool anchors preserve the exact world working edge")
		_check(north_register.contact_expected.distance_to(Vector2(125.5,200.25))<0.001,"Registration never moves the canonical work point away from the actor")
		_check(north_register.primary_error<=2 and north_register.secondary_error<=2,"Both hands retain the same rigid grip tolerance after registration")
	var invalid_registration: Dictionary=registered.duplicate(true)
	invalid_registration.registration_offset=Vector2.INF
	_check(Renderer.prepare(invalid_registration,fixture.equipment,Vector2(100,200)).reason_code=="invalid_registration","Nonfinite registration fails before publishing commands")
	var stale_contact: Dictionary=fixture.sample.duplicate(true)
	stale_contact.registration_offset=Vector2(0,2)
	_check(Renderer.prepare(stale_contact,fixture.equipment,Vector2(100,200)).reason_code=="noncanonical_contact","Adding registration without reauthoring native contact cannot silently shift the work point")
	for x in [-33.25,0,100.5,1200.75]:
		for y in [-55.5,0,200.25]:
			var feet:=Vector2(x,y)
			var pose:=Renderer.prepare(fixture.sample,fixture.equipment,feet)
			_check(pose.valid,"Rigid guide must be composable at any finite world origin")
			if not pose.valid: continue
			_check(pose.contact_expected.distance_to(feet+Vector2(25,0))<0.001,"Contact is the canonical work point, never inferred from equipment")
			_check(pose.contact_error<1.0,"Integer raster placement keeps the guide within one logical pixel")
			_check(pose.primary_error<=2.0 and pose.secondary_error<=2.0,"Both authored hands remain within the declared2px budget using the actual rounded body rectangle")
			_check(is_equal_approx(pose.scale,47.0/56.0),"A single uniform density applies to body and tool")
			_check(pose.commands.size()==3 and pose.commands[0].kind=="body" and pose.commands[1].kind=="equipment" and pose.commands[2].depth==20,"Explicit depth keeps the front hand over the equipment")
			_check(pose.commands[1].destination.position==Vector2(-14,-42),"Equipment anchors are local to its source rect, not its atlas origin")
	var cases: Array[Dictionary]=[]
	var changed: Dictionary=fixture.duplicate(true)
	changed.equipment.segments=[{"rect":Rect2(0,43,40,21),"depth_offset":-20},{"rect":Rect2(0,0,40,43),"depth_offset":0}]
	var segmented:=Renderer.prepare(changed.sample,changed.equipment,Vector2(100,200))
	var whole:=Renderer.prepare(fixture.sample,fixture.equipment,Vector2(100,200))
	_check(segmented.valid and segmented.commands.size()==4,"Rigid rear shaft and front working portion compose with both body layers")
	if segmented.valid:
		_check(segmented.commands.map(func(command: Dictionary): return command.depth)==[-10,0,10,20],"Rear shaft is behind the body while the useful part and forearm retain authored depths")
		var rear: Dictionary=segmented.commands[0]
		var front: Dictionary=segmented.commands[2]
		_check(rear.source==Rect2(40,107,40,21) and front.source==Rect2(40,64,40,43),"Segments use exact source regions local to the full atlas view")
		_check(rear.destination==Rect2(-14,1,40,21) and front.destination==Rect2(-14,-42,40,43),"Segment origins retain the full-view grip instead of being recentered")
		_check(rear.origin==front.origin and rear.rotation==front.rotation and rear.factor==front.factor,"All tool parts use the same rigid transform")
		_check(segmented.working_edge==whole.working_edge and segmented.contact_error==whole.contact_error and segmented.primary_error==whole.primary_error,"Depth segmentation cannot change reach, grip or contact geometry")
	var segmented_fixture:=changed.duplicate(true)
	var partition:=Renderer.world_partition(segmented.commands,180,200)
	_check(partition.split and partition.sort_y==200,"Captured mineral plane receives the foreground pass without epsilon offsets")
	_check(partition.behind.map(func(command: Dictionary): return command.depth)==[-10,0],"Rear shaft and body retain the hero's foot plane")
	_check(partition.foreground.map(func(command: Dictionary): return command.depth)==[10,20],"Only front tool and hands pass over the mineral face")
	_check(partition.behind+partition.foreground==segmented.commands,"Partition neither drops nor duplicates pixels or changes rigid commands")
	for target_y: float in [170,180]:
		var normal:=Renderer.world_partition(segmented.commands,180,target_y)
		_check(not normal.split and normal.behind==segmented.commands and normal.foreground.is_empty(),"Actor in front or on the same plane keeps the full authored stack")
	var anticipation: Array=segmented.commands.duplicate(true)
	anticipation[2].depth=-5
	var anticipation_partition:=Renderer.world_partition(anticipation,180,200)
	_check(not anticipation_partition.split and anticipation_partition.foreground.is_empty(),"Anticipation with tool behind body does not lift the hands in front of the ore")
	var no_base: Array=segmented.commands.duplicate(true)
	no_base[1].depth=1
	_check(not Renderer.world_partition(no_base,180,200).split,"An undeclared body anchor cannot invent a world split")
	_check(not Renderer.world_partition(segmented.commands,NAN,200).split,"Nonfinite world planes never produce foreground packets")
	# The synthetic atlas really contains the declared96x112 body and tool
	# region40,64,40,64; an arbitrary1x1texture is not a valid delivery fixture.
	var texture:=ImageTexture.create_from_image(Image.create(128,128,false,Image.FORMAT_RGBA8))
	var resolved:=Renderer.resolve_commands(segmented.commands,func(_path: String): return texture)
	_check(resolved.size()==segmented.commands.size(),"All textures resolve before either world pass can draw")
	_check(resolved.all(func(command: Dictionary): return command.texture==texture),"Each command carries its resolved texture through ordering")
	_check(not segmented.commands[0].has("texture"),"Texture resolution never mutates the pure captured pose")
	var missing:=Renderer.resolve_commands(segmented.commands,func(path: String): return null if path.ends_with("front_hand.png") else texture)
	_check(missing.is_empty(),"A missing foreground layer refuses the entire pose before the body pass")
	var tiny:=ImageTexture.create_from_image(Image.create(1,1,false,Image.FORMAT_RGBA8))
	_check(Renderer.resolve_commands(segmented.commands,func(_path: String):return tiny).is_empty(),"A loaded texture smaller than its authored regions refuses the whole pose")
	var invalid_regions: Array=[Rect2(33,0,96,112),Rect2(-1,0,96,112),Rect2(0,0,0,112),Rect2(0.25,0,96,112),Rect2(NAN,0,96,112),"not-a-region"]
	for region: Variant in invalid_regions:
		var invalid_commands: Array=segmented.commands.duplicate(true)
		invalid_commands[-1].source=region
		_check(Renderer.resolve_commands(invalid_commands,func(_path: String):return texture).is_empty(),"A late invalid source region prevents every earlier command from being published")
		var invalid_resolved: Array=resolved.duplicate(true)
		invalid_resolved[-1].source=region
		var canvas:=Node2D.new()
		_check(not Renderer.draw_commands(canvas,invalid_resolved,Color.WHITE),"Direct drawing rejects every invalid source before any Canvas call")
		canvas.free()
	changed=segmented_fixture.duplicate(true); changed.equipment.segments[0].rect.size.y=22
	cases.append({"value":changed,"reason":"invalid_equipment_segment"})
	changed=segmented_fixture.duplicate(true); changed.equipment.segments[0].rect=Rect2(0,42,40,22)
	cases.append({"value":changed,"reason":"overlapping_equipment_segments"})
	changed=segmented_fixture.duplicate(true); changed.equipment.segments[0].rect=Rect2(0,44,40,20)
	cases.append({"value":changed,"reason":"incomplete_equipment_segments"})
	changed=segmented_fixture.duplicate(true); changed.equipment.segments[0].depth_offset=-10
	cases.append({"value":changed,"reason":"ambiguous_layer_order"})
	changed=segmented_fixture.duplicate(true); changed.equipment.segments=[]
	cases.append({"value":changed,"reason":"invalid_equipment_segments"})
	changed=segmented_fixture.duplicate(true); changed.equipment.segments[0].path="res://another.png"
	cases.append({"value":changed,"reason":"invalid_equipment_segment"})
	changed=fixture.duplicate(true)
	changed.equipment.dataset_id="another-body"
	cases.append({"value":changed,"reason":"dataset_mismatch"})
	changed=fixture.duplicate(true); changed.equipment.scale_height=47
	cases.append({"value":changed,"reason":"density_mismatch"})
	changed=fixture.duplicate(true); changed.sample.contact_native+=Vector2(5,0)
	cases.append({"value":changed,"reason":"noncanonical_contact"})
	changed=fixture.duplicate(true); changed.sample.sockets.primary_hand+=Vector2(8,0)
	cases.append({"value":changed,"reason":"detached_grip"})
	changed=fixture.duplicate(true); changed.sample.sockets.secondary_hand+=Vector2(0,8)
	cases.append({"value":changed,"reason":"detached_grip"})
	changed=fixture.duplicate(true); changed.sample.sockets.primary_hand=Vector2(-8,10)
	cases.append({"value":changed,"reason":"socket_outside_canvas"})
	changed=fixture.duplicate(true); changed.sample.layers[0].rect.size=Vector2(95,112)
	cases.append({"value":changed,"reason":"layer_canvas_mismatch"})
	changed=fixture.duplicate(true); changed.sample.tool.depth=0
	cases.append({"value":changed,"reason":"ambiguous_layer_order"})
	changed=fixture.duplicate(true); changed.equipment.path="res://../legacy.png"
	cases.append({"value":changed,"reason":"invalid_equipment_source"})
	changed=fixture.duplicate(true); changed.sample.tool.rotation=NAN
	cases.append({"value":changed,"reason":"invalid_tool_pose"})
	for entry: Dictionary in cases:
		var result:=Renderer.prepare(entry.value.sample,entry.value.equipment,Vector2(100,200))
		_check(not result.valid and result.reason_code==entry.reason,"Reject malformed composition: "+str(entry.reason)+" got "+str(result))
	_check(not Renderer.prepare(fixture.sample,fixture.equipment,Vector2.INF).valid,"Nonfinite actor origin cannot publish draw commands")
	_check(fixture==original,"Composition never changes captured poses or tool anchors")
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d semantic-compositor geometry checks; no artwork approval."%checks)
	quit(0 if failures.is_empty() else 1)
