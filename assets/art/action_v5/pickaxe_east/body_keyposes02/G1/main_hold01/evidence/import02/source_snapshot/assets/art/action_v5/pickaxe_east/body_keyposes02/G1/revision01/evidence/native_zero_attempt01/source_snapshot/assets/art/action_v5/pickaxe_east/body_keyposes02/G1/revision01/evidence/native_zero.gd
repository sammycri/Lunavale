extends SceneTree
const HERE="res://assets/art/action_v5/pickaxe_east/body_keyposes02/G1/revision01/"
const Profile=preload("res://assets/art/action_v5/pickaxe_east/body_keyposes02/trajectory_proposal02/profile.gd")
const Semantic=preload("res://scripts/semantic_motion.gd")
const Pose=preload("res://scripts/mining_pose.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const PHASE:=.451
func _initialize() -> void:
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Profile.FIXTURE))
	var clip: Dictionary=fixture.actors.hero.families.pickaxe.directions.right.duplicate(true)
	var profile:=Profile.profile()
	clip.rigid_trajectory=profile.revision
	var sample:=Semantic.decode_sample("hero","pickaxe","right",PHASE,clip)
	var view:=Semantic.decode_equipment(fixture.equipment.pickaxe.starter.low_split)
	var intent:=Work.capture(Vector2.ZERO,Vector2.RIGHT,"G1_static_native_observer_only","pickaxe",0,1)
	var stroke:=Stroke.capture(profile,intent)
	var bound:=Pose.bind(sample,view,stroke,PHASE,Vector2.ZERO)
	if not bound.valid:push_error("Native ZERO observer refused: "+str(bound.reason_code));quit(1);return
	var rigid:=Stroke.sample(stroke,PHASE*stroke.duration)
	var primary: Vector2=bound.sample.tool.origin
	var secondary: Vector2=primary+(view.grip_secondary-view.grip_primary).rotated(bound.sample.tool.rotation)
	var result:={"scope":"Only actual native bind at originZERO for fixed G1 authoring metadata. Old C1 sockets remain in diagnostic input and are NOT G1 artwork or renderer acceptance.",
		"phase":PHASE,"origin":[0.0,0.0],"feet":[0.0,0.0],"profile_revision":stroke.revision,"valid":true,
		"native_primary_origin_fixed":[float(primary.x),float(primary.y)],"native_geometric_secondary_not_palm":[float(secondary.x),float(secondary.y)],
		"rotation":bound.sample.tool.rotation,"working_tip":[float(bound.working_tip.x),float(bound.working_tip.y)],
		"stroke_primary_world":[float(rigid.origin.x),float(rigid.origin.y)],"source_C1_sockets_unchanged_diagnostic_only":true,
		"runtime_changed":false,"new_artwork":false,"Renderer_called":false,"Godot_headless_only":true,"included":0,"usd":0}
	var file:=FileAccess.open(HERE+"evidence/native_zero_result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"\t",true,true));file.close()
	print("PASS: G1 native ZERO measured; no artwork/Renderer/cycle claims")
	quit(0)
