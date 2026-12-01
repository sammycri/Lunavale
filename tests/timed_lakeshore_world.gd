extends "res://scripts/world_expansion.gd"
## Times the actual CPU recording of the authored exterior draw commands.
var draw_times := PackedFloat64Array()

func _draw() -> void:
	var begin := Time.get_ticks_usec()
	super._draw()
	if region == "lake":
		draw_times.append((Time.get_ticks_usec() - begin) / 1000.0)

