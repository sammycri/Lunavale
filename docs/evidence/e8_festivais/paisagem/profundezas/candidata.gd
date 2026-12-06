extends "res://scripts/landscape/depths/campaign.gd"
## Internal profile for iterative art studies. Final verification uses the
## distributed scene through the unmodified release bootstrap.
func _ready()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		get_tree().quit(2)
		return
	Game.save_override="user://workbench.json"
	expanded_exteriors=true
	super()

func supports_window_preferences()->bool:return true

