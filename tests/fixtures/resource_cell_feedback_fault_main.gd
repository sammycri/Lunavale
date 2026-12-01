extends "res://scripts/main.gd"
## Test-only fault injection. Load dynamically after the Game autoload exists;
## preloading a Main subclass from a SceneTree entry script compiles too early.
var presentation_fault_fixture:=false

func tile_resource_pose(resource: Dictionary) -> Dictionary:
	var pose: Dictionary=super.tile_resource_pose(resource)
	if presentation_fault_fixture and pose.get("enabled",false) and pose.get("valid",false):
		pose=pose.duplicate(true)
		pose.face_height_world=0.0
	return pose
