extends SceneTree
## Isolated localVector32 convention + explicit metadata adapter diagnostic.
const HOLD="res://assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry_main_hold01/"
const HERE=HOLD+"diagnostic_local_vector32_adapter03/"
const EAST_FIXTURE="res://assets/art/action_v5/pickaxe_east/body_keyposes02/main_holds01/fixture.json"
const Semantic=preload("res://scripts/semantic_motion.gd")
const Visual=preload("res://scripts/mining_visual.gd")
const Pose=preload("res://scripts/mining_pose.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const North=preload("res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd")
const East=preload("res://assets/art/action_v5/pickaxe_east/body_keyposes02/trajectory_proposal02/profile.gd")
var textures: Dictionary={}
var out:=""
var stage:=""

func _initialize() -> void:_run.call_deferred()
func vector(value: Vector2) -> Array:return [float(value.x),float(value.y)]
func rect(value: Rect2) -> Array:return [float(value.position.x),float(value.position.y),float(value.size.x),float(value.size.y)]
func matrix(value: Transform2D) -> Array:return [vector(value.x),vector(value.y),vector(value.origin)]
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
		var result: Dictionary={"kind":value.kind,"path":value.path,"source":rect(value.source),"destination":rect(value.destination),"depth":value.depth}
		if value.kind=="equipment":
			result.origin=vector(value.origin);result.rotation=float(value.rotation);result.factor=float(value.factor)
			result.transform=matrix(Transform2D(value.rotation,Vector2.ONE*value.factor,0.0,value.origin))
		output.append(result)
	return output

func equivalent(a: Array,b: Array) -> bool:
	if a.size()!=b.size():return false
	for index: int in a.size():
		var left: Dictionary=a[index].duplicate()
		var right: Dictionary=b[index].duplicate()
		if left.get("kind")=="equipment" and right.get("kind")=="equipment":
			if Transform2D(left.rotation,Vector2.ONE*left.factor,0.0,left.origin)!=Transform2D(right.rotation,Vector2.ONE*right.factor,0.0,right.origin):return false
			left.erase("rotation");right.erase("rotation")
		if left!=right:return false
	return true

func north_origins(body: Dictionary) -> Array[Vector2]:
	# Same order/deduplication as endpoint01 and local-origin diagnostic01.
	var unique: Dictionary={}
	var factor:=47.0/56.0
	var relative: Array[Vector2]=[(Vector2(body.registration_offset)-Vector2(body.pivot))*factor,
		Vector2(body.registration_offset)*factor+(Vector2(body.tool.origin)-Vector2(body.pivot))*factor]
	for base: Vector2 in [Vector2.ZERO,Vector2(200,200),Vector2(-52,-18),Vector2(1000,900)]:
		for ix: int in 8:
			for iy: int in 8:unique[base+Vector2(ix,iy)/8.0]=true
		for epsilon: float in [-.0009765625,-.00001,0.0,.00001,.0009765625]:unique[base+Vector2(.5+epsilon,.5+epsilon)]=true
		for offset: Vector2 in relative:
			var threshold:=Vector2(fposmod(.5-offset.x,1.0),fposmod(.5-offset.y,1.0))
			for ex: float in [-.0009765625,-.00001,0.0,.00001,.0009765625]:
				for ey: float in [-.0009765625,-.00001,0.0,.00001,.0009765625]:unique[base+threshold+Vector2(ex,ey)]=true
	var result: Array[Vector2]=[];result.assign(unique.keys());return result

func east_origins(clip: Dictionary) -> Array[Vector2]:
	# Literal403 collection from root's real_e_seam_probe.gd: no deduplication.
	var result: Array[Vector2]=[]
	for base: Vector2 in [Vector2.ZERO,Vector2(200,200),Vector2(-52,-18),Vector2(1000,900)]:
		for ix: int in 8:
			for iy: int in 8:result.append(base+Vector2(ix,iy)/8.0)
	var primary_offset: Vector2=(Vector2(clip.frames[3].tool.origin[0],clip.frames[3].tool.origin[1])-Vector2(32,60))*Stroke.SCALE
	for base: Vector2 in [Vector2.ZERO,Vector2(200,200),Vector2(1000,900)]:
		for dx: float in [-.0001,-.00003,-.00001,0.0,.00001,.00003,.0001]:
			for dy: float in [-.0001,-.00003,-.00001,0.0,.00001,.00003,.0001]:result.append(base+Vector2(.5,.5)-primary_offset+Vector2(dx,dy))
	return result

func local_vector32(body: Dictionary,local_sample: Dictionary) -> Vector2:
	return Vector2(body.pivot)-Vector2(body.registration_offset)+Vector2(local_sample.origin)/Stroke.SCALE

func evaluate(name: String,clip: Dictionary,views: Dictionary,profile: Dictionary,direction: String,heading: Vector2,phase: float,original_clip: Dictionary={}) -> Dictionary:
	var body:=Semantic.decode_sample("hero","pickaxe",direction,phase,clip)
	var gear:=Semantic.decode_equipment(views[body.tool.view_id])
	# N probes keep original438 origins. The adapter NEVER alters probe inputs.
	var old_body: Dictionary=Semantic.decode_sample("hero","pickaxe",direction,phase,original_clip) if not original_clip.is_empty() else body.duplicate(true)
	var origins: Array[Vector2]=north_origins(old_body) if name=="north_D" else east_origins(clip)
	var sources: Dictionary={"valid":true,"enabled":true,"actor":"hero","family":"pickaxe","direction":direction,"tier":0,"clip":clip,"views":views}
	var rows: Array[Dictionary]=[]
	var current_refusals:=0;var current_differences:=0;var local_differences:=0;var new_differences:=0;var improved:=0
	var native_matches:=0;var input_mutations:=0;var tip_changed:=0;var prep_failures:=0
	var adapter_changes_old_draw:=0
	var zero_stroke:=Stroke.capture(profile,Work.capture(Vector2.ZERO,heading,"once_only_normalization_check","pickaxe",0,1))
	var zero_sample:=Stroke.sample(zero_stroke,phase*float(zero_stroke.duration))
	var computed_once:=local_vector32(body,zero_sample)
	for feet: Vector2 in origins:
		var stroke:=Stroke.capture(profile,Work.capture(feet,heading,"local_vector32_adapter_diagnostic","pickaxe",0,1))
		var original:=stroke.duplicate(true)
		var world:=Stroke.sample(stroke,phase*float(stroke.duration))
		var original_world:=world.duplicate(true)
		var current:=Pose.bind(body,gear,stroke,phase,feet)
		if not current.valid:prep_failures+=1;continue
		var clone:=stroke.duplicate(true);clone.origin=Vector2.ZERO
		var local:=Stroke.sample(clone,phase*float(clone.duration))
		var local_origin:=local_vector32(body,local)
		var proposed: Dictionary=current.sample.duplicate(true)
		proposed.tool.origin=local_origin;proposed.tool.rotation=world.rotation
		var physical_tip: Vector2=world.tip
		var authored_draw:=Renderer.prepare(body,gear,feet)
		var current_draw:=Renderer.prepare(current.sample,gear,feet)
		var local_draw:=Renderer.prepare(proposed,gear,feet)
		var original_draw:=Renderer.prepare(old_body,gear,feet)
		var old_same: bool=authored_draw.valid and current_draw.valid and equivalent(authored_draw.commands,current_draw.commands)
		var new_same: bool=authored_draw.valid and local_draw.valid and equivalent(authored_draw.commands,local_draw.commands)
		var adapter_same_as_old: bool=authored_draw.valid and original_draw.valid and equivalent(authored_draw.commands,original_draw.commands)
		if not adapter_same_as_old:adapter_changes_old_draw+=1
		if not old_same:current_differences+=1
		if not new_same:local_differences+=1
		if old_same and not new_same:new_differences+=1
		if not old_same and new_same:improved+=1
		if proposed.tool.origin==body.tool.origin:native_matches+=1
		var configured:=Visual.new().configure(sources,stroke,feet,_resolve)
		if not configured.valid:current_refusals+=1
		if original!=stroke or original_world!=world:input_mutations+=1
		if physical_tip!=current.working_tip:tip_changed+=1
		rows.append({"case_index":rows.size(),"origin":vector(feet),"current_runtime_configure_on_this_fixture":configured,"current_runtime_same_effective_commands":old_same,"localVector32_same_effective_commands":new_same,"adapter_same_as_original_draw":adapter_same_as_old,
			"authored_native_origin":vector(body.tool.origin),"original_pre_adapter_native_origin":vector(old_body.tool.origin),"current_native_origin":vector(current.sample.tool.origin),"localVector32_native_origin":vector(proposed.tool.origin),"once_computed_normalization":vector(computed_once),
			"localVector32_native_delta_from_fixture":vector(Vector2(proposed.tool.origin)-Vector2(body.tool.origin)),"local_tip_zero_origin":vector(local.tip),"working_tip_original_world":vector(world.tip),"working_tip_retained_diagnostic":vector(physical_tip),
			"measured_primary":vector(body.sockets.primary_hand),"measured_secondary":vector(body.sockets.secondary_hand),"registration":vector(body.registration_offset),
			"authored_commands":commands(authored_draw.get("commands",[])),"original_pre_adapter_commands":commands(original_draw.get("commands",[])),"current_commands":commands(current_draw.get("commands",[])),"localVector32_commands":commands(local_draw.get("commands",[])),
			"authored_valid":authored_draw.valid,"current_valid":current_draw.valid,"localVector32_valid":local_draw.valid})
	return {"name":name,"phase":phase,"cases":rows.size(),"expected_origins":origins.size(),"current_runtime_configure_refusals_on_this_fixture":current_refusals,"current_runtime_command_divergences":current_differences,"localVector32_command_divergences":local_differences,
		"improved_cases":improved,"new_localVector32_divergences":new_differences,"exact_native_origin_matches":native_matches,"adapter_changes_original_draw":adapter_changes_old_draw,"computed_once_zero_origin":vector(computed_once),"fixture_equals_once_computed_origin":body.tool.origin==computed_once,"input_mutations":input_mutations,"world_tip_changed":tip_changed,"preparation_failures":prep_failures,"rows":rows}

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="):out=argument.trim_prefix("--evidence-root=").trim_suffix("/")+"/"
		if argument.begins_with("--stage="):stage=argument.trim_prefix("--stage=")
	if out.is_empty() or stage not in ["east","north"] or FileAccess.file_exists(out+"result.json"):push_error("Fresh explicit stage/output is required");quit(1);return
	var results: Array[Dictionary]=[]
	if stage=="east":
		var east: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(EAST_FIXTURE))
		var eclip: Dictionary=east.actors.hero.families.pickaxe.directions.right.duplicate(true)
		eclip.review_status="pending";eclip.authored_inert_preparation=true;eclip.rigid_trajectory=East.profile().revision
		eclip.frames[0].start_phase=0.0;eclip.frames[1].start_phase=.2;eclip.frames[2].start_phase=.4;eclip.frames[3].start_phase=.7
		var bridge: Dictionary=eclip.frames[2].duplicate(true);bridge.start_phase=.3;eclip.frames.insert(2,bridge);eclip.contact_phase=.4;eclip.contact_frame=3
		results.append(evaluate("east_C1",eclip,east.equipment.pickaxe.starter,East.profile(),"right",Vector2.RIGHT,.4))
	else:
		var north: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture_normalized_N.json"))
		var original: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HOLD+"fixture.json"))
		results.append(evaluate("north_D",north.actors.hero.families.pickaxe.directions.up,north.equipment.pickaxe.starter,North.profile(),"up",Vector2.UP,.2,original.actors.hero.families.pickaxe.directions.up))
	var okay:=true
	for result: Dictionary in results:
		if result.cases!=(438 if result.name=="north_D" else 403) or result.preparation_failures!=0 or result.input_mutations!=0 or result.world_tip_changed!=0:okay=false
		print("DIAGNOSTIC %s: %d cases,localVector32%d divergences,nativeexact%d,changedOldDraw%d; no runtime edits"%[result.name,result.cases,result.localVector32_command_divergences,result.exact_native_origin_matches,result.adapter_changes_original_draw])
	DirAccess.make_dir_recursive_absolute(out)
	var file:=FileAccess.open(out+"result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"scope":"Diagnostic localVector32 convention. N adapter normalizes only explicit tool.origin metadata, original representation preserved. Fixed D438 and root C1E403 with feet==captured_origin; world tip/profile, source art and sockets unchanged. No Main/GPU/runtime implementation or cycle/contact/publication approval.","technical_run_valid":okay,"sets":results},"\t",true,true));file.close()
	quit(0 if okay else 1)
