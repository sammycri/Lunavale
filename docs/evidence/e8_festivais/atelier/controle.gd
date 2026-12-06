extends "res://scripts/e3_resident_campaign.gd"
## Same resident campaign base and optimization changes; without E8 fixtures or visitors.
var save_directory := "user://festival-profile"
func _ready() -> void:
	var ok:=DirAccess.make_dir_recursive_absolute(save_directory)
	if ok!=OK:
		get_tree().quit(1)
		return
	Game.save_override=save_directory.path_join("state.json")
	expanded_exteriors=true
	super._ready()
