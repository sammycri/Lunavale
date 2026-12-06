extends "res://scripts/landscape/rooms/campaign.gd"
var save_directory:="user://e8_rooms"
func _ready()->void:
	if DirAccess.make_dir_recursive_absolute(save_directory)!=OK:
		get_tree().quit(1)
		return
	Game.save_override=save_directory.path_join("study.json")
	expanded_exteriors=true
	super._ready()
