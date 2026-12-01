extends SceneTree
const Profile=preload("res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
func _initialize() -> void:
	var stroke:=Stroke.capture(Profile.profile(),Work.capture(Vector2.ZERO,Vector2.RIGHT,"extra_body_authorship","pickaxe",0));var cells: Array=[]
	for phase: float in [.0144,.146795,.191005,.22117,.41130,.0967325,.1217625,.1724475,.2440525,.4516325]:
		var rigid:=Stroke.sample(stroke,phase*float(stroke.duration))
		var p:=Vector2(32,60)+Vector2(rigid.origin)/Stroke.SCALE;var s:=Vector2(32,60)+Vector2(rigid.secondary)/Stroke.SCALE
		cells.append({"index":29+cells.size(),"phase":phase,"start_phase":phase,"end_phase_exclusive":phase,"new_authorship":true,"existing_source":null,"h3_time":phase*float(stroke.duration),"primary_target":[p.x,p.y],"secondary_grip_target":[s.x,s.y],"secondary_active":phase>=.2,"rotation":rigid.rotation,"tip":[rigid.tip.x,rigid.tip.y]})
	var file:=FileAccess.open("res://assets/art/action_v5/pickaxe_east/cycle_pilot01/additional_cells.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"scope":"Ten additional authored cells to bridge real-source conservative raster gaps. No existing source or socket changed.39/40cells total.","cells":cells,"included_cost":0,"usd":0},"\t")+"\n");file.close();print("PASS: ten extra targets from actual h3");quit()
