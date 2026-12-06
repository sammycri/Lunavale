extends "res://scripts/release_campaign.gd"
func create_world()->ValeWorld:
	ValleyFlora.prepare()
	BranchWind.prepare()
	return preload("registro.gd").new()
