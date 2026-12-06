extends "res://scripts/release_campaign.gd"

func create_world()->ValeWorld:
	return preload("jardins.gd").new()
