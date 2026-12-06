extends "res://scripts/landscape/streaming/campaign.gd"
var save_directory:="user://percurso"
func _ready()->void:
	DirAccess.make_dir_recursive_absolute(save_directory)
	Game.save_override=save_directory.path_join("estado.json")
	expanded_exteriors=true
	super()
