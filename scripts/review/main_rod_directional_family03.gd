extends "res://scripts/review/main_rod_directional_family01.gd"
## Private release overlay including the three rear-facing views.

const RearBridges = preload("res://scripts/review/rod_rear_release_bridge_router01.gd")

func _ready() -> void:
	super._ready()
	if not rod_review_enabled or rod_family == null or not rod_family.valid:
		return
	var overlay := RearBridges.new()
	if not overlay.configure(rod_family):
		_rod_error("rear_release_bridge:" + overlay.error)
		rod_family = null
		return
	rod_family = overlay

