extends SceneTree
## Planning observations only. Uses the actual immutable h3 stroke sampler;
## does not certify unavailable body art, render Main or invent a second clock.
const HERE="res://assets/art/action_v5/pickaxe_east/cycle_pilot01/plan/"
const Profile=preload("res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
func _initialize() -> void:
	var sources: Dictionary={}
	for path: String in ["res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd","res://scripts/mining_stroke.gd","res://scripts/mining_pose.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/main.gd","res://assets/art/action_v5/pickaxe_north/cycle_pilot01/rig_adapter_contract.md",HERE+"sample_stroke.gd"]:sources[path]=FileAccess.get_sha256(path)
	var stroke:=Stroke.capture(Profile.profile(),Work.capture(Vector2.ZERO,Vector2.RIGHT,"plan_only","pickaxe",0))
	if stroke.is_empty():print("FAIL: h3 unavailable");quit(1);return
	var rows: Array=[]
	for i: int in range(2001):
		var phase: float=i*.00025
		var actual:=Stroke.sample(stroke,phase*float(stroke.duration))
		var primary:=Vector2(32,60)+Vector2(actual.origin)/Stroke.SCALE
		var secondary:=Vector2(32,60)+Vector2(actual.secondary)/Stroke.SCALE
		rows.append({"phase":phase,"elapsed":phase*float(stroke.duration),"tip":[actual.tip.x,actual.tip.y],"rotation":actual.rotation,"primary":[primary.x,primary.y],"secondary_grip":[secondary.x,secondary.y]})
	var stable:=true
	for path: String in sources:stable=stable and FileAccess.get_sha256(path)==sources[path]
	var output:=FileAccess.open(HERE+"stroke_samples.json",FileAccess.WRITE)
	output.store_string(JSON.stringify({"scope":"Read-only planning samples from actual MiningStroke. No synthetic body/socket/frame is claimed authored or valid.","revision":stroke.revision,"duration":stroke.duration,"scale":Stroke.SCALE,"samples":rows,"sources":sources,"sources_stable":stable,"gpu":false,"generation_cost":0,"usd":0},"\t")+"\n");output.close()
	print("PASS: h3 planning points only,2001samples; body continuity/coverage unproved")
	quit(0 if stable else 1)
