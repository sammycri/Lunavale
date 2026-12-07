extends "res://scripts/release_campaign.gd"
## Recreate the previous mix for the audio comparison with the current scene.

func create_soundscape() -> Node:
	return preload("res://scripts/festivals/sound.gd").new()
