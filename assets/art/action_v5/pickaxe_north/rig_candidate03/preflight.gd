extends SceneTree
const OUT="res://assets/art/action_v5/pickaxe_north/rig_candidate03/"
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const Candidate=preload("res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd")
const Original=preload("res://assets/art/action_v5/pickaxe_north/rig_guide02/candidate_profile.gd")
var checks:=0
var failures: Array[String]=[]
func _initialize() -> void:_run.call_deferred()
func check(value: bool,message: String) -> void:
	checks+=1
	if not value:failures.append(message);push_error(message)

func _run() -> void:
	var intent:=Work.capture(Vector2.ZERO,Vector2.UP,"north_candidate03_preflight","pickaxe",0)
	var stroke:=Stroke.capture(Candidate.profile(),intent)
	var old:=Stroke.capture(Original.profile(),intent)
	check(not stroke.is_empty() and not old.is_empty(),"Shared capture accepts new full prefix and original control")
	if stroke.is_empty() or old.is_empty():quit(1);return
	check(float(stroke.duration)==.42 and float(stroke.active_from)==.2 and float(stroke.active_to)==.5,"Family duration and active boundaries unchanged")
	var same_tips:=true
	for i: int in range(stroke.keys.size()):
		if stroke.keys[i].tip!=old.keys[i].tip or stroke.keys[i].phase!=old.keys[i].phase:same_tips=false
	check(same_tips,"Every original tip/time is unchanged; no lower minimum")
	check(Stroke.intervals(stroke,0,.16*.42).is_empty() and Stroke.visibility_probes(stroke,0,.16*.42).is_empty(),"Preparation is inert")
	check(Stroke.intervals(stroke,.5*.42,.42).is_empty() and Stroke.visibility_probes(stroke,.5*.42,.42).is_empty(),"Extraction clock never replays contacts/LOS probes")
	var a:=Stroke.intervals(stroke,0,.42)
	var b:=Stroke.intervals(old,0,.42)
	check(a.size()==2 and a==b,"Only active point-trajectory intervals equal the old control, not a new gameplay acceptance")
	var traces: Array[Dictionary]=[]
	for impact_phase: float in [-1,.2,.35,.39641,.445731,.45,.5]:
		var contact: float=impact_phase*.42 if impact_phase>=0 else -1.0
		var impact: float=contact if contact>=0 else .5*.42
		var trace: Array[Dictionary]=[]
		var previous:=INF
		var previous_elapsed:=-INF
		for step: int in range(421):
			var elapsed: float=.42*step/420.0
			var visual: float=Stroke.visual_time(stroke,elapsed,contact)
			check(visual>=-.000001 and visual<=impact+.000001,"Visual clock stays in reached prefix")
			if elapsed>Stroke.end_time(stroke) and previous_elapsed>=Stroke.end_time(stroke):check(visual<=previous+.000001,"Extraction reverses continuously without an added waypoint")
			var sample:=Stroke.sample(stroke,visual)
			var true_tip:=Vector2(sample.origin)+(Vector2(13,11)-Vector2(14,22)).rotated(float(sample.rotation))*Stroke.SCALE
			check(true_tip.distance_to(sample.tip)<.0001,"Same opaque rigid working anchor follows actual shared sample")
			trace.append({"elapsed":elapsed,"visual_elapsed":visual,"phase":visual/.42,"tip":str(sample.tip),"primary":str(sample.origin),"secondary":str(sample.secondary),"rotation":sample.rotation})
			previous=visual
			previous_elapsed=elapsed
		check(absf(Stroke.visual_time(stroke,.42,contact))<.000001,"Every extraction returns through preparation to key0")
		traces.append({"impact_phase_preset_not_contact":impact_phase,"trace":trace})
	var pose:=Stroke.sample(stroke,.45*.42)
	var primary:=Vector2(32,58)+Vector2(pose.origin)/Stroke.SCALE
	var secondary:=Vector2(32,58)+Vector2(pose.secondary)/Stroke.SCALE
	var sample_file:=FileAccess.open(OUT+"pose_sample.json",FileAccess.WRITE)
	sample_file.store_string(JSON.stringify({"phase":.45,"tip":[pose.tip.x,pose.tip.y],"rotation":pose.rotation,"primary_world":[pose.origin.x,pose.origin.y],"secondary_world":[pose.secondary.x,pose.secondary.y],"primary_native":[primary.x,primary.y],"secondary_native":[secondary.x,secondary.y],"authored_pivot":[32,60],"registration_offset":[0,2],"density":Stroke.SCALE},"\t")+"\n");sample_file.close()
	var file:=FileAccess.open(OUT+"preflight_result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"traces":traces,"scope":"Shared contract/sample/extraction and identical world-tip intervals only. No new World/input/LOS/mining/bodycycle acceptance. Preset impact phases are not actual contacts.","cost_included":0,"usd":0},"\t")+"\n");file.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d newN03prefix/return checks, not gameplay/art acceptance"%checks)
	quit(0 if failures.is_empty() else 1)
