extends SceneTree
## Regression from independent F32 review; the fixed world-frame successor must pass.
const Contact=preload("res://scripts/review/melee_contact_e02.gd")
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var output := ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root="): output=arg.trim_prefix("--evidence-root=")
		else: quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or DirAccess.dir_exists_absolute(output): quit(2);return
	DirAccess.make_dir_recursive_absolute(output)
	var origin:=Vector2(100,14.5)
	var feet:=Vector2(124,14.500000953674316)
	var result:=Contact.evaluate(Contact.capture("right",0),origin,"slime",feet)
	var inside: bool=Contact.closed_contains(result.body,result.impact_point)
	var report: Dictionary={"schema":"lv_melee_witness_regression01","checks":2,"failures":[] if inside else ["Accepted impact point is outside the actual public world body by one F32 ULP"],"passed":result.hit and inside,"origin":origin,"enemy_feet":feet,"evaluation":result,"inside_public_body":inside,"scope":"Independent counterexample reproduction. No gameplay/normal or optical approval."}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	if not report.passed: push_error(str(report.failures))
	quit(0 if report.passed else 1)
