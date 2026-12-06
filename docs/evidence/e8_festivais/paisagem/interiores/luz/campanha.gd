extends "res://scripts/landscape/rooms/campaign.gd"
const Housing:=preload("res://scripts/landscape/rooms/world.gd")
var enabled:=true
func create_world()->ValeWorld:
	ValleyFlora.prepare()
	BranchWind.prepare()
	return Housing.new()

func permits_lighting()->bool:
	return enabled and super()

func _ready()->void:
	Game.save_override="user://house.json"
	expanded_exteriors=true
	super()

