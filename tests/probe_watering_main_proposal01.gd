extends SceneTree
## Compile an inactive text proposal only after project autoload registration.
const PROPOSAL="res://docs/evidence/e1_watering_publication_20261030/Main_preparation01/main_watering_normal01.gd.txt"
const EXPECTED="03559686c64ca0191fedaccbc89e5da47d71b1e6230300579e468422aec2d86e"
func _initialize() -> void:_run.call_deferred()
func _run() -> void:
	var output: String=""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or DirAccess.dir_exists_absolute(output):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
	if FileAccess.get_sha256(PROPOSAL)!=EXPECTED or root.get_node_or_null("Game")==null:quit(2);return
	var before: String=FileAccess.get_sha256("res://scripts/main.gd")
	var script: GDScript=GDScript.new()
	script.source_code=FileAccess.get_file_as_string(PROPOSAL)
	var result: Error=script.reload()
	var after: String=FileAccess.get_sha256("res://scripts/main.gd")
	var report: Dictionary={"schema":"lv_inactive_MainWater_proposal_compile01","proposal_sha256":EXPECTED,"reload_error":result,"compiled":result==OK,"Game_autoload_registered":true,"Main_instantiated":false,"normal_Main_before":before,"normal_Main_after":after,"production_edited":false,"normal_pointer_installed":FileAccess.file_exists("res://assets/art/rigid_actions_v1/watering/publication.json"),"scope":"Compilation only; no Main lifecycle/action/renderer/normal publication acceptance"}
	var file: FileAccess=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(report,"\t"));file.close()
	print("INACTIVE WATER MAIN COMPILE | success="+str(result==OK)+" | normal_unchanged="+str(before==after))
	quit(0 if result==OK and before==after else 1)
