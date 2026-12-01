extends SceneTree
# Prepared only. GPU window and actual temporal/input protocol require
# coordination after denseMain preflight. This file deliberately cannot certify
# a sparse or independent-clock gallery as a gameplay cycle.
func _initialize() -> void:
	print("N03 cycle02: use preflight.gd first; temporal input capture awaits coordination")
	quit(1)
