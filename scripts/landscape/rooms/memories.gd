extends RefCounted
## Local keepsakes that appear as individual stories advance.
const FIXTURES := preload("res://assets/art/landscape/rooms/wall_fixtures.png")
const SCHOOL := Rect2(491, 161, 39, 31)
const SKETCH := Rect2(326, 161, 53, 36)
const GAUGE := Rect2(391, 160, 61, 43)

static func draw(owner: CanvasItem, data: Dictionary) -> void:
	match data.region:
		"community_school":
			if data.get("notes_recorded", false):
				_mount(owner, SCHOOL, 0)
		"davi_workshop":
			if data.get("sketch_recorded", false):
				_mount(owner, SKETCH, 1)
		"clovis_workshop":
			_mount(owner, GAUGE, 2)
			if data.get("awakened", false):
				var points := PackedVector2Array([
					Vector2(8,22), Vector2(19,22), Vector2(24,18),
					Vector2(27,25), Vector2(32,21), Vector2(39,21),
					Vector2(41,19), Vector2(44,22), Vector2(51,22)])
				for i in points.size():
					points[i]+=GAUGE.position
				owner.draw_polyline(points,Color("58c3a840"),3)
				owner.draw_polyline(points,Color("a9ffd8"),1)
				owner.draw_circle(GAUGE.position+Vector2(50,35),2,Color("9de6bf"))

static func _mount(owner: CanvasItem, dst: Rect2, row: int) -> void:
	var src:=Rect2(Vector2(0,row*48),dst.size)
	owner.draw_texture_rect_region(FIXTURES,Rect2(dst.position+Vector2(1,2),dst.size),src,Color(0,0,0,.39))
	owner.draw_texture_rect_region(FIXTURES,dst,src)
