extends SceneTree
## Paired rendering in one scene with identical time/weather/positions.
func _initialize()->void:enter.call_deferred()
func enter()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not profile or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):quit(2);return
	var script:=load("res://docs/evidence/e8_festivais/paisagem/luz/luz_caldos_quadro.gd") as Script
	if not script or not script.can_instantiate():quit(2);return
	root.add_child(script.new())
