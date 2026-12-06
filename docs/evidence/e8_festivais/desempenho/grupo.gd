extends SceneTree
## E8 pilot stress test. Six simultaneous destinations near the proposed post.
## Executes the normal resident simulator against a fixed clock, excluding art.
const POINTS := {
	"celia": Vector2(96, 576), "baltazar": Vector2(112, 544),
	"teo": Vector2(160, 572), "dora": Vector2(192, 547),
	"nilo": Vector2(256, 576), "amelia": Vector2(296, 560),
}
const MAX_STEPS := 150 * 60
var game: Node
var scene: Node
var residents: RefCounted
var states := {}
var from := {}
var to := {}
var failures: Array[String] = []
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")

func _initialize() -> void: run.call_deferred()

func leg(label: String, goals: Dictionary) -> Dictionary:
	var hash_stream := HashingContext.new()
	hash_stream.start(HashingContext.HASH_SHA256)
	var arrivals := {}
	var peak := 0
	var samples := []
	for i in MAX_STEPS:
		scene.record(i,label)
		var start := Time.get_ticks_usec()
		for id: String in states:
			var s: Dictionary = states[id]
			var delta: float = residents.elapsed_for_step(s, 1.0/60, "town")
			if delta>0:
				residents.step(s,goals[id],delta,"town",Vector2(800,550))
		var elapsed := Time.get_ticks_usec()-start
		peak=maxi(peak,elapsed)
		samples.append(elapsed)
		for id: String in states:
			var s: Dictionary=states[id]
			hash_stream.update(var_to_bytes([id,s.area,s.pos,s.route,s.routine_key,s.moving,s.facing,s.activity]))
			if s.area==goals[id].area and s.pos.distance_to(goals[id].target)<0.1 and not arrivals.has(id):
				arrivals[id]=i
		if arrivals.size()==goals.size():break
	for id: String in goals:
		if not arrivals.has(id):
			failures.append("%s %s em %s %s esperado %s" % [label,id,states[id].area,states[id].pos,goals[id]])
	samples.sort()
	return {"frames":samples.size(),"sha256":hash_stream.finish().hex_encode(),"arrivals":arrivals,
		"peak_us":peak, "p99_us":samples[ceili(samples.size()*0.99)-1]}

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		quit(2);return
	game=root.get_node("Game")
	scene=load("res://docs/evidence/e8_festivais/desempenho/sonda.gd").new()
	scene.save_directory="user://e8_grupo"
	root.add_child(scene)
	scene.set_process(false)
	game.new_game()
	game.day=4
	game.minutes=555
	scene.started=true
	scene.ui.close()
	scene.set_region("town",Vector2(800,550),false)
	scene._process(1.0/60)
	residents=scene._village_routines
	assert(not residents.geometry.is_empty())
	var starts := {}
	for id: String in POINTS:
		var goal: Dictionary=scene._resident_goal(scene._person(id),true)
		from[id]=goal
		to[id]={"area":"town","key":"probe:post","target":POINTS[id],"label":"Chegando à triagem"}
		states[id]=residents.restore(id,goal,{},4)
		starts[id]={"area":goal.area,"pos":[goal.target.x,goal.target.y]}
	var data={"starts":starts,"arrive":leg("arrive",to),"return":leg("return",from),
		"paths":scene.observations(),"failures":failures}
	var f:=FileAccess.open(output.path_join("grupo.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(data,"",true,true))
	f.close()
	print("Grupo ",data.arrive," ",data.return)
	for msg: String in failures:push_error(msg)
	var result: Dictionary=await load("res://tests/scene_shutdown.gd").shutdown(self,scene)
	quit(0 if failures.is_empty() and result.released else 1)
