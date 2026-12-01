extends SceneTree
const Motion=preload("res://scripts/actor_motion_catalog.gd")
func _initialize() -> void:
	Motion.reload()
	var actor:=Motion.visual("hero")
	var sources: Dictionary={}
	for path: String in [Motion.MANIFEST_PATH,Motion.ACTIONS_PATH,Motion.REFINEMENTS_PATH,Motion.PRODUCTION_PATH,"res://scripts/actor_motion_catalog.gd","res://assets/art/motion_v5/stop_south/pose7/pilot01/inspect_runtime_source.gd"]:
		sources[path]=FileAccess.get_sha256(path)
	var file:=FileAccess.open("res://assets/art/motion_v5/stop_south/pose7/pilot01/runtime_source.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"source_frame":actor.states.run.down.frames[7],"endpoint_frame":actor.states.idle.down.frames[0],"sources":sources,"scope":"Resolved motion metadata through the actual overlay API; no input, movement or artwork approval."},"\t")+"\n")
	file.close()
	print("PASS: resolved S/run7 and idle metadata recorded; no animation acceptance")
	quit()
