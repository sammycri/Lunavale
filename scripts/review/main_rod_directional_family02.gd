extends "res://scripts/review/main_rod_directional_family01.gd"
## Private successor that adds authored preparation poses at 230ms.

const Bridges = preload("res://scripts/review/rod_release_bridge_router01.gd")

func _ready() -> void:
	super._ready()
	if not rod_review_enabled or rod_family == null or not rod_family.valid:
		return
	var overlay := Bridges.new()
	if not overlay.configure(rod_family):
		_rod_error("release_bridge:" + overlay.error)
		rod_family = null
		return
	rod_family = overlay

