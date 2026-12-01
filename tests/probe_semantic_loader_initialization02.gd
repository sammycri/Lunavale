extends SceneTree
const Motion=preload("res://scripts/semantic_motion.gd")
func _initialize() -> void:_run.call_deferred()
func _snapshot() -> Dictionary:return {"loaded":Motion._loaded,"manifest":Motion._manifest.duplicate(true)}
func _run() -> void:
	var observations: Dictionary={"before":_snapshot(),"file_exists":FileAccess.file_exists(Motion.MANIFEST_PATH),"file_sha256":FileAccess.get_sha256(Motion.MANIFEST_PATH),"disk":JSON.parse_string(FileAccess.get_file_as_string(Motion.MANIFEST_PATH))}
	Motion.reload();observations["after_reload"]=_snapshot()
	observations["public_lookup_result"]=Motion.has_clip("hero","hoe","right")
	observations["after_public_lookup"]=_snapshot()
	Motion.reload();observations["after_second_reload"]=_snapshot()
	var script_resource: Script=load("res://scripts/semantic_motion.gd")
	var methods: Array=[]
	for method: Dictionary in script_resource.get_method_list():
		if str(method.name)=="reload":methods.append(method)
	observations["native_reload_methods"]=methods
	var script_methods: Array=[]
	for method: Dictionary in script_resource.get_script_method_list():
		if str(method.name)=="reload":script_methods.append(method)
	observations["script_reload_methods"]=script_methods
	print(JSON.stringify(observations,"\t",true,true))
	quit(0)
