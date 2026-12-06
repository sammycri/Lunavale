extends "campanha.gd"
var slots:Array[Dictionary]
func _draw()->void:
	if not art:return
	for slot in slots:
		var h:=47. if slot.id=="hero" else 52. if slot.id in ["rony","clovis"] else 48.
		draw_character(slot.id,slot.feet,slot.look,"idle",0.,h)
