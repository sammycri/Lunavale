extends SceneTree
## Fixed real D sources across raster thresholds. No Main clock/world effects.
const HERE="res://assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry_main_hold02_native_rig/"
const ORIGINAL_FIXTURE="res://assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry_main_hold01/fixture.json"
const ADAPTER_SOURCE="res://assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry_main_hold01/diagnostic_local_vector32_adapter03/fixture_normalized_N.json"
const Semantic=preload("res://scripts/semantic_motion.gd")
const Visual=preload("res://scripts/mining_visual.gd")
const Pose=preload("res://scripts/mining_pose.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const Profile=preload("res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd")
var textures: Dictionary={}
var paths: Array[String]=[]
var before: Dictionary={}
var rows: Array[Dictionary]=[]
var out:=HERE+"evidence/endpoint_probe01/"

func _initialize() -> void:_run.call_deferred()
func _resolve(path: String) -> Texture2D:
	if not textures.has(path):
		if not ResourceLoader.exists(path,"Texture2D"):return null
		var value: Variant=load(path)
		if not value is Texture2D:return null
		textures[path]=value
	return textures[path]

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in paths:result[path]=FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "MISSING"
	return result

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="):out=argument.trim_prefix("--evidence-root=").trim_suffix("/")+"/"
	if FileAccess.file_exists(out+"result.json"):push_error("Preserve endpoint probe; select a fresh evidence-root");quit(1);return
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"))
	var clip: Dictionary=fixture.actors.hero.families.pickaxe.directions.up
	var raw: Dictionary=fixture.equipment.pickaxe.starter.north_short
	var sources: Dictionary={"valid":true,"enabled":true,"actor":"hero","family":"pickaxe","direction":"up","tier":0,"clip":clip,"views":{"north_short":raw}}
	paths.assign([HERE+"endpoint_probe.gd",HERE+"fixture.json",HERE+"prepare_fixture.py",ORIGINAL_FIXTURE,ADAPTER_SOURCE,Profile.DATA,"res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd","res://scripts/mining_visual.gd","res://scripts/mining_pose.gd","res://scripts/mining_stroke.gd","res://scripts/work_intent.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/resource_geometry.gd","res://project.godot",str(raw.path)])
	for layer: Dictionary in clip.frames[0].layers:paths.append(str(layer.path))
	before=_hashes()
	var equipment:=Semantic.decode_equipment(raw)
	var authored:=Semantic.decode_sample("hero","pickaxe","up",.2,clip)
	var original_fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ORIGINAL_FIXTURE))
	var origin_reference:=Semantic.decode_sample("hero","pickaxe","up",.2,original_fixture.actors.hero.families.pickaxe.directions.up)
	var origins: Dictionary={}
	var factor:=47.0/56.0
	# Raster thresholds are probe origins, never a registration/pose correction.
	var relative: Array[Vector2]=[(Vector2(origin_reference.registration_offset)-Vector2(origin_reference.pivot))*factor,
		Vector2(origin_reference.registration_offset)*factor+(Vector2(origin_reference.tool.origin)-Vector2(origin_reference.pivot))*factor]
	for base: Vector2 in [Vector2.ZERO,Vector2(200,200),Vector2(-52,-18),Vector2(1000,900)]:
		for ix: int in range(8):
			for iy: int in range(8):
				var feet:=base+Vector2(ix,iy)/8.0
				origins[feet]="eighth_grid"
		for epsilon: float in [-.0009765625,-.00001,0.0,.00001,.0009765625]:
			origins[base+Vector2(.5+epsilon,.5+epsilon)]="world_half_neighbour"
		for offset: Vector2 in relative:
			var threshold:=Vector2(fposmod(.5-offset.x,1.0),fposmod(.5-offset.y,1.0))
			for ex: float in [-.0009765625,-.00001,0.0,.00001,.0009765625]:
				for ey: float in [-.0009765625,-.00001,0.0,.00001,.0009765625]:
					origins[base+threshold+Vector2(ex,ey)]="body_or_tool_round_threshold"
	var refusals:=0
	for feet: Vector2 in origins:
		var stroke:=Stroke.capture(Profile.profile(),Work.capture(feet,Vector2.UP,"endpoint_probe_only","pickaxe",0,1))
		var configured:=Visual.new()
		var accepted:=configured.configure(sources,stroke,feet,_resolve)
		var bound:=Pose.bind(authored,equipment,stroke,.2,feet)
		var a:=Renderer.prepare(authored,equipment,feet)
		var b:=Renderer.prepare(bound.sample,equipment,feet) if bound.valid else {}
		var resolved:=configured.resolve(.2,feet,47,"up",0) if accepted.valid else {}
		var valid: bool=accepted.valid and resolved.get("valid",false) and resolved.get("source_mode")=="canonical_stroke"
		if valid:valid=resolved.sample.tool.origin==authored.tool.origin
		if not valid:refusals+=1
		rows.append({"case_index":rows.size(),"origin":[float(feet.x),float(feet.y)],"origin_kind":origins[feet],"valid":valid,"reason_code":accepted.reason_code,"real_helper_configured":accepted.valid,"real_helper_resolved":resolved.get("valid",false),
			"authored_draw_valid":a.valid,"bound_draw_valid":b.get("valid",false),"authored_commands":a.get("commands",[]),"bound_commands":b.get("commands",[]),
			"primary_measured":authored.sockets.primary_hand,"secondary_measured":authored.sockets.secondary_hand,
			"authored_origin_fixed":[float(authored.tool.origin.x),float(authored.tool.origin.y)],"resolved_native_origin":[float(resolved.sample.tool.origin.x),float(resolved.sample.tool.origin.y)] if resolved.get("valid",false) else null,"registration":authored.registration_offset,"source_mode":resolved.get("source_mode","")})
	var after:=_hashes()
	DirAccess.make_dir_recursive_absolute(out)
	var result:=FileAccess.open(out+"result.json",FileAccess.WRITE)
	result.store_string(JSON.stringify({"scope":"Actual MiningVisual configure+resolve at fixed normalized D endpoint .2 on original438 origins; not simulated bind. Normalization1ULP/15 changed old destinations explicitly retained. No Main clock, input, physical contact, animation or publication acceptance.","cases":rows.size(),"refusals":refusals,"rows":rows,"sources_before":before,"sources_after":after,"sources_stable":before==after,"normalization":fixture.diagnostic_normalization},"\t",true,true));result.close()
	print(("PASS" if refusals==0 and before==after else "RETAIN")+": %d/%d D endpoint origins; registration(0,2) fixed"%[rows.size()-refusals,rows.size()])
	quit(0 if rows.size()==438 and refusals==0 and before==after else 1)
