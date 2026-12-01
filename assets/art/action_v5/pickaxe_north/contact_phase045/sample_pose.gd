extends SceneTree
const OUT="res://assets/art/action_v5/pickaxe_north/contact_phase045/pose_sample.json"
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const Profile=preload("res://assets/art/action_v5/pickaxe_north/rig_guide02/candidate_profile.gd")
func _initialize() -> void:
	var stroke:=Stroke.capture(Profile.profile(),Work.capture(Vector2.ZERO,Vector2.UP,"N_static_pose_authoring","pickaxe",0))
	assert(not stroke.is_empty())
	var sample:=Stroke.sample(stroke,.45*.42)
	var p:=Vector2(32,58)+Vector2(sample.origin)/Stroke.SCALE
	var s:=Vector2(32,58)+Vector2(sample.secondary)/Stroke.SCALE
	var output:=FileAccess.open(OUT,FileAccess.WRITE)
	output.store_string(JSON.stringify({"phase":.45,"elapsed":.45*.42,"duration":.42,"tip":[sample.tip.x,sample.tip.y],"rotation":sample.rotation,
		"primary_world":[sample.origin.x,sample.origin.y],"secondary_world":[sample.secondary.x,sample.secondary.y],
		"primary_native":[p.x,p.y],"secondary_native":[s.x,s.y],"authored_pivot":[32,60],"registration_offset":[0,2],"density":Stroke.SCALE,
		"sources":{"stroke":FileAccess.get_sha256("res://scripts/mining_stroke.gd"),"profile":FileAccess.get_sha256("res://assets/art/action_v5/pickaxe_north/rig_guide02/candidate_profile.gd"),"path":FileAccess.get_sha256("res://assets/art/action_v5/pickaxe_north/rig_guide02/trajectory.json")}},"\t")+"\n")
	output.close();print("N phase.45 anchors captured from frozen shared Stroke");quit()
