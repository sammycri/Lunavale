extends SceneTree
## Diagnostic only: same438 fixed origins, current world subtraction vs local
## reconstruction. Collider/working tip remain the original world sample.
const HERE="res://assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry_main_hold01/"
const Semantic=preload("res://scripts/semantic_motion.gd")
const Visual=preload("res://scripts/mining_visual.gd")
const Pose=preload("res://scripts/mining_pose.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const Profile=preload("res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd")
var textures: Dictionary={}
var out:=""

func _initialize() -> void:_run.call_deferred()
func vector(value: Vector2) -> Array:return [float(value.x),float(value.y)]
func rect(value: Rect2) -> Array:return [float(value.position.x),float(value.position.y),float(value.size.x),float(value.size.y)]
func transform(value: Transform2D) -> Array:return [vector(value.x),vector(value.y),vector(value.origin)]

func _resolve(path: String) -> Texture2D:
	if not textures.has(path):
		if not ResourceLoader.exists(path,"Texture2D"):return null
		var value: Variant=load(path)
		if not value is Texture2D:return null
		textures[path]=value
	return textures[path]

func commands(values: Array) -> Array:
	var output: Array=[]
	for value: Dictionary in values:
		var command: Dictionary={"kind":value.kind,"path":value.path,"source":rect(value.source),"destination":rect(value.destination),"depth":value.depth}
		if value.kind=="equipment":
			command.origin=vector(value.origin);command.rotation=float(value.rotation);command.factor=float(value.factor)
			command.transform=transform(Transform2D(value.rotation,Vector2.ONE*value.factor,0.0,value.origin))
		output.append(command)
	return output

func equivalent(a: Array,b: Array) -> bool:
	if a.size()!=b.size():return false
	for index: int in range(a.size()):
		var left: Dictionary=a[index].duplicate()
		var right: Dictionary=b[index].duplicate()
		if left.get("kind")=="equipment" and right.get("kind")=="equipment":
			if Transform2D(left.rotation,Vector2.ONE*left.factor,0.0,left.origin)!=Transform2D(right.rotation,Vector2.ONE*right.factor,0.0,right.origin):return false
			left.erase("rotation");right.erase("rotation")
		if left!=right:return false
	return true

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="):out=argument.trim_prefix("--evidence-root=").trim_suffix("/")+"/"
	if out.is_empty() or FileAccess.file_exists(out+"result.json"):push_error("Fresh explicit diagnostic output is required");quit(1);return
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"))
	var clip: Dictionary=fixture.actors.hero.families.pickaxe.directions.up
	var raw: Dictionary=fixture.equipment.pickaxe.starter.north_short
	var sources: Dictionary={"valid":true,"enabled":true,"actor":"hero","family":"pickaxe","direction":"up","tier":0,"clip":clip,"views":{"north_short":raw}}
	var gear:=Semantic.decode_equipment(raw)
	var authored:=Semantic.decode_sample("hero","pickaxe","up",.2,clip)
	# EXACT algorithm/order/deduplication from frozen endpoint01; no pose changes.
	var origins: Dictionary={}
	var factor:=47.0/56.0
	var relative: Array[Vector2]=[(Vector2(authored.registration_offset)-Vector2(authored.pivot))*factor,
		Vector2(authored.registration_offset)*factor+(Vector2(authored.tool.origin)-Vector2(authored.pivot))*factor]
	for base: Vector2 in [Vector2.ZERO,Vector2(200,200),Vector2(-52,-18),Vector2(1000,900)]:
		for ix: int in range(8):
			for iy: int in range(8):origins[base+Vector2(ix,iy)/8.0]="eighth_grid"
		for epsilon: float in [-.0009765625,-.00001,0.0,.00001,.0009765625]:origins[base+Vector2(.5+epsilon,.5+epsilon)]="world_half_neighbour"
		for offset: Vector2 in relative:
			var threshold:=Vector2(fposmod(.5-offset.x,1.0),fposmod(.5-offset.y,1.0))
			for ex: float in [-.0009765625,-.00001,0.0,.00001,.0009765625]:
				for ey: float in [-.0009765625,-.00001,0.0,.00001,.0009765625]:origins[base+threshold+Vector2(ex,ey)]="body_or_tool_round_threshold"
	var rows: Array[Dictionary]=[]
	var current_refusals:=0
	var current_differences:=0
	var local_differences:=0
	var new_local_divergences:=0
	var improved_cases:=0
	var input_mutations:=0
	var world_tip_changed:=0
	var preparation_failures:=0
	for feet: Vector2 in origins:
		var stroke:=Stroke.capture(Profile.profile(),Work.capture(feet,Vector2.UP,"endpoint_probe_only","pickaxe",0,1))
		var original_stroke:=stroke.duplicate(true)
		var world_sample:=Stroke.sample(stroke,.2*float(stroke.duration))
		var world_before:=world_sample.duplicate(true)
		var current:=Pose.bind(authored,gear,stroke,.2,feet)
		if not current.valid:preparation_failures+=1;continue
		var clone:=stroke.duplicate(true)
		clone.origin=Vector2.ZERO
		var local_sample:=Stroke.sample(clone,.2*float(clone.duration))
		var proposed_body: Dictionary=current.sample.duplicate(true)
		proposed_body.tool.origin=Vector2(authored.pivot)-Vector2(authored.registration_offset)+Vector2(local_sample.origin)/Stroke.SCALE
		# Rotation and working tip remain the SAME original world result.
		proposed_body.tool.rotation=world_sample.rotation
		var diagnostic_working_tip: Vector2=world_sample.tip
		var draw_authored:=Renderer.prepare(authored,gear,feet)
		var draw_current:=Renderer.prepare(current.sample,gear,feet)
		var draw_local:=Renderer.prepare(proposed_body,gear,feet)
		var old_equal: bool=draw_authored.valid and draw_current.valid and equivalent(draw_authored.commands,draw_current.commands)
		var local_equal: bool=draw_authored.valid and draw_local.valid and equivalent(draw_authored.commands,draw_local.commands)
		if not old_equal:current_differences+=1
		if not local_equal:local_differences+=1
		if old_equal and not local_equal:new_local_divergences+=1
		if not old_equal and local_equal:improved_cases+=1
		var configured:=Visual.new().configure(sources,stroke,feet,_resolve)
		if not configured.valid:current_refusals+=1
		if original_stroke!=stroke or world_before!=world_sample:input_mutations+=1
		if current.working_tip!=diagnostic_working_tip:world_tip_changed+=1
		rows.append({"case_index":rows.size(),"origin":vector(feet),"origin_kind":origins[feet],"current_configure":configured,
			"current_same_effective_commands":old_equal,"local_same_effective_commands":local_equal,
			"current_guard_predicate_agrees":configured.valid==old_equal,
			"authored_tool_origin_native":vector(authored.tool.origin),"current_tool_origin_native":vector(current.sample.tool.origin),"local_tool_origin_native":vector(proposed_body.tool.origin),
			"current_native_delta_from_author":vector(Vector2(current.sample.tool.origin)-Vector2(authored.tool.origin)),"local_native_delta_from_author":vector(Vector2(proposed_body.tool.origin)-Vector2(authored.tool.origin)),
			"working_tip_original_world":vector(world_sample.tip),"working_tip_retained_diagnostic":vector(diagnostic_working_tip),
			"world_primary_sample":vector(world_sample.origin),"local_primary_zero_origin_sample":vector(local_sample.origin),
			"authored_commands":commands(draw_authored.get("commands",[])),"current_commands":commands(draw_current.get("commands",[])),"local_commands":commands(draw_local.get("commands",[])),
			"authored_valid":draw_authored.valid,"current_valid":draw_current.valid,"local_valid":draw_local.valid,
			"measured_primary_native":vector(authored.sockets.primary_hand),"measured_secondary_native":vector(authored.sockets.secondary_hand),"registration":vector(authored.registration_offset)})
	var result: Dictionary={"scope":"DIAGNOSTIC ONLY: same fixed D438 origins. Independent zero-origin Stroke sample reconstructs tool origin; original world working tip/collider remain untouched. No runtime/pose/source/socket edits or Main/GPU/animation/contact approval.",
		"cases":rows.size(),"expected_origins":origins.size(),"current_configure_refusals":current_refusals,"current_command_divergences":current_differences,
		"local_command_divergences":local_differences,"improved_cases":improved_cases,"new_local_divergences":new_local_divergences,"input_mutations":input_mutations,"world_tip_changed":world_tip_changed,"preparation_failures":preparation_failures,"rows":rows}
	DirAccess.make_dir_recursive_absolute(out)
	var file:=FileAccess.open(out+"result.json",FileAccess.WRITE);file.store_string(JSON.stringify(result,"\t",true,true));file.close()
	print("DIAGNOSTIC: %d cases, current%d divergences, local%d, improved%d, new%d; no runtime changes"%[rows.size(),current_differences,local_differences,improved_cases,new_local_divergences])
	quit(0 if rows.size()==438 and preparation_failures==0 and input_mutations==0 and world_tip_changed==0 else 1)
