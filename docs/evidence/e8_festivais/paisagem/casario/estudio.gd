extends "res://scripts/landscape/light/campaign.gd"
var save_directory:="user://e8_paisagem"
func _ready()->void:
	DirAccess.make_dir_recursive_absolute(save_directory)
	Game.save_override=save_directory.path_join("study.json")
	expanded_exteriors=true
	super._ready()
