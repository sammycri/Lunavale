extends "res://scripts/landscape/light/campaign.gd"
var use_kit:=true
var save_directory:="user://lighting_run"
func create_world()->ValeWorld:
	if "--demo" in OS.get_cmdline_user_args():return preload("mundo.gd").new()
	return super.create_world()
func _ready()->void:
	DirAccess.make_dir_recursive_absolute(save_directory)
	Game.save_override=save_directory.path_join("state.json")
	expanded_exteriors=true
	super()
func permits_lighting()->bool:
	return use_kit and super.permits_lighting()
