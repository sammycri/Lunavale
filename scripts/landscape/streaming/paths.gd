extends RefCounted
## Broad-phase index for placement queries against the authored roads.
## The final distance test uses the same line projection as distance_to_path.
const RANGE := 10.
const CELL := 128.
var buckets:Dictionary
var start:=PackedVector2Array()
var finish:=PackedVector2Array()
var half_width:=PackedFloat64Array()

func bake(paths:Array)->void:
	buckets.clear()
	start.clear()
	finish.clear()
	half_width.clear()
	for path:Dictionary in paths:
		var points:PackedVector2Array=path.points
		var r:=float(path.width)*0.5
		for n:int in range(1,points.size()):
			var a:=points[n-1]
			var b:=points[n]
			var id:=start.size()
			start.append(a)
			finish.append(b)
			half_width.append(r)
			var rect:=Rect2(a,b-a).abs().grow(r+RANGE+1)
			var lo:=Vector2i((rect.position/CELL).floor())
			var hi:=Vector2i((rect.end/CELL).floor())
			for x:int in range(lo.x,hi.x+1):
				for y:int in range(lo.y,hi.y+1):
					var key:=Vector2i(x,y)
					if not buckets.has(key):buckets[key]=[]
					buckets[key].append(id)

func near_road(p:Vector2)->bool:
	var key:=Vector2i((p/CELL).floor())
	if not buckets.has(key):return false
	for id:int in buckets[key]:
		var q:=Geometry2D.get_closest_point_to_segment(p,start[id],finish[id])
		if p.distance_to(q)-half_width[id]<RANGE:return true
	return false
