extends SceneTree
## Independent geometric oracles: closed boundary, translation and witness.
const Contact = preload("res://scripts/review/melee_contact_e03.gd")
var failures: Array[String] = []
var checks := 0
var output := ""
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)
func _initialize() -> void: run.call_deferred()
func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root="): output = arg.trim_prefix("--evidence-root=")
		else: quit(2); return
	if not output.begins_with("res://test-results/") or ".." in output or DirAccess.dir_exists_absolute(output): quit(2); return
	DirAccess.make_dir_recursive_absolute(output)
	var profile := Contact.capture("right", 0)
	check(Contact.valid_profile(profile), "Authored E starter profile")
	check(Contact.capture("left", 0).is_empty() and Contact.capture("right", 1).is_empty(), "Unapproved family refuses")
	var forged := profile.duplicate(); forged.revision = 4
	check(not Contact.valid_profile(forged), "Captured profile revision cannot be rewritten")
	var contexts := [{"feet": Vector2(12,0), "hit": true}, {"feet": Vector2(24,0), "hit": true}, {"feet": Vector2(36,0), "hit": true}, {"feet": Vector2(46.0-1.0/64.0,0), "hit": true}, {"feet": Vector2(46,0), "hit": true}, {"feet": Vector2(46.0+1.0/64.0,0), "hit": false}, {"feet": Vector2(60,0), "hit": false}, {"feet": Vector2(-24,0), "hit": false}, {"feet": Vector2(-45,0), "hit": false}, {"feet": Vector2(80,0), "hit": false}, {"feet": Vector2(24,30), "hit": false}, {"feet": Vector2(24,-40), "hit": false}]
	for origin: Vector2 in [Vector2.ZERO, Vector2(669.8662109375,640), Vector2(-1024.25,815.375)]:
		for context: Dictionary in contexts:
			var result := Contact.evaluate(profile, origin, "slime", origin + Vector2(context.feet))
			check(result.valid and result.hit == context.hit, "Declared combat boundary " + str([origin,context.feet]))
			if result.hit:
				check(Contact.closed_contains(result.body,result.impact_point), "Hit witness is inside actual logical body")
				var nearest := Contact.closest_on_segment(result.impact_point,result.axis_a,result.axis_b)
				check(nearest.distance_squared_to(result.impact_point) <= 9.0001, "Witness lies in closed capsule (rounding observation only)")
	check(not Contact.evaluate(profile,Vector2.INF,"slime",Vector2.ZERO).valid, "Nonfinite origin rejected")
	check(not Contact.evaluate(profile,Vector2.ZERO,"slime",Vector2.INF).valid, "Nonfinite enemy rejected")
	check(not Contact.evaluate(profile,Vector2.ZERO,"guardian",Vector2.ZERO).valid, "Other body absent, no generic fallback")
	# Analytic horizontal/vertical/degenerate controls independent of the E blade.
	for record: Dictionary in [{"a":Vector2(0,0),"b":Vector2(10,0),"r":Rect2(4,-1,2,2),"d":0.0}, {"a":Vector2(0,0),"b":Vector2(10,0),"r":Rect2(4,3,2,2),"d":9.0}, {"a":Vector2(0,0),"b":Vector2(0,10),"r":Rect2(3,4,2,2),"d":9.0}, {"a":Vector2.ZERO,"b":Vector2.ZERO,"r":Rect2(3,4,2,2),"d":25.0}, {"a":Vector2(0,0),"b":Vector2(10,10),"r":Rect2(4,4,2,2),"d":0.0}, {"a":Vector2(-4,0),"b":Vector2(0,0),"r":Rect2(0,0,2,2),"d":0.0}]:
		var result := Contact.segment_rectangle(record.a, record.b, record.r)
		check(is_equal_approx(result.distance_squared,record.d), "Analytic segment-to-box distance " + str(record))
	var report := {"schema":"lv_melee_E_geometry01", "checks":checks, "failures":failures, "scope":"Pure E/starter/slime candidate math, no Main, source optical approval or publication", "Main_executed":false}
	var file := FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"));file.close()
	print("MELEE GEOMETRY | checks=",checks," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)
