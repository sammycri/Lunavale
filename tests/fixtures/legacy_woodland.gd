extends "res://scripts/release_campaign.gd"
## The original squirrel paths have no trunk metadata.
## Exercise this compatibility path separately from the botanical update.
func create_world()->ValeWorld:
	return preload("res://scripts/festivals/world.gd").new()
