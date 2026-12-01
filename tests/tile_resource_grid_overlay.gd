extends Node2D
## Diagnostic only. A separate clean capture proves the normal appearance.
var cell:=Vector2i.ZERO
var pose: Dictionary={}
func _draw() -> void:
	var start:=Vector2(cell-Vector2i(3,3))*32.0
	for index: int in range(8):
		draw_line(start+Vector2(index*32,0),start+Vector2(index*32,224),Color(0.8,0.87,0.75,0.22),1)
		draw_line(start+Vector2(0,index*32),start+Vector2(224,index*32),Color(0.8,0.87,0.75,0.22),1)
	var reserved:=Rect2(Vector2(cell)*32.0,Vector2(32,32))
	draw_rect(reserved,Color("e0ca85"),false,1)
	var center:=reserved.get_center()
	draw_line(center-Vector2(3,0),center+Vector2(3,0),Color("f59a76"),1)
	draw_line(center-Vector2(0,3),center+Vector2(0,3),Color("f59a76"),1)
	if pose.get("valid",false):
		var support: PackedVector2Array=pose.support
		draw_colored_polygon(support,Color(0.3,0.8,0.9,0.18))
		var closed:=support.duplicate();closed.append(support[0])
		draw_polyline(closed,Color("76d3e3"),1)
