extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_north/cycle_pilot01/"
const Profile=preload("res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")

func _initialize() -> void:
	var stroke:=Stroke.capture(Profile.profile(),Work.capture(Vector2.ZERO,Vector2.UP,"N03_four_art_anchors_no_target","pickaxe",0))
	var poses: Array=[]
	for phase: float in [0.0,0.08,0.20,0.28945]:
		var sampled:=Stroke.sample(stroke,phase*.42)
		var p: Vector2=Vector2(32,58)+Vector2(sampled.primary)/Stroke.SCALE
		var s: Vector2=Vector2(32,58)+Vector2(sampled.secondary)/Stroke.SCALE
		poses.append({"phase":phase,"tip":[sampled.tip.x,sampled.tip.y],"rotation":sampled.rotation,"primary_native":[p.x,p.y],"secondary_shaft_native":[s.x,s.y]})
	var file:=FileAccess.open(HERE+"four_art_anchors.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"scope":"Actual shared Stroke samples at four authorized source-authoring phases only. No MiningPose/Main, body, World/input, GPU or gesture certification.","trajectory":FileAccess.get_sha256("res://assets/art/action_v5/pickaxe_north/rig_candidate03/trajectory.json"),"stroke_source":FileAccess.get_sha256("res://scripts/mining_stroke.gd"),"poses":poses},"\t")+"\n")
	file.close();print("Sampled four authorized source-art anchors only");quit()
