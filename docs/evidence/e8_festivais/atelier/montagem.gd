extends "res://scripts/release_campaign.gd"
const WorldPreview = preload("res://scripts/festivals/world.gd")
func create_world() -> ValeWorld:
	return WorldPreview.new()
