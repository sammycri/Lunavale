extends "res://tests/test_large_stone_2x2_flow.gd"
## Explicit REAL stone2x1/1x2 review. Every input/render/face/PNG/depletion
## assertion is inherited; this file supplies only the actual rectangular set.
var rectangle_size:=Vector2i.ZERO

func _review_size() -> Vector2i: return rectangle_size
func _review_label() -> String:
	return "%dx%d"%[rectangle_size.x,rectangle_size.y] if rectangle_size!=Vector2i.ZERO else "rectangle"
func _accept_profile_size(value: Variant) -> bool:
	if not value is Array or value.size()!=2: return false
	for component: Variant in value:
		if typeof(component) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(component)) or float(component)!=floor(float(component)) or float(component)<1.0 or float(component)>2.0: return false
	var size:=Vector2i(int(value[0]),int(value[1]))
	if size not in [Vector2i(2,1),Vector2i(1,2)]: return false
	rectangle_size=size
	return true

func _review_pairs() -> Array:
	var result: Array=[]
	var size: Vector2i=_review_size()
	for x: int in range(size.x):
		var side: String="middle" if size.x==1 else "left" if x==0 else "right"
		result.append([_review_label()+"_south_"+side,"down",Vector2i(x,0),Vector2i.DOWN])
	for x: int in range(size.x):
		var side: String="middle" if size.x==1 else "left" if x==0 else "right"
		result.append([_review_label()+"_north_"+side,"up",Vector2i(x,size.y-1),Vector2i.UP])
	for y: int in range(size.y):
		var side: String="middle" if size.y==1 else "top" if y==0 else "bottom"
		result.append([_review_label()+"_east_"+side,"right",Vector2i(0,y),Vector2i.RIGHT])
	for y: int in range(size.y):
		var side: String="middle" if size.y==1 else "top" if y==0 else "bottom"
		result.append([_review_label()+"_west_"+side,"left",Vector2i(size.x-1,y),Vector2i.LEFT])
	result.append([_review_label()+"_southeast_corner","down_right",Vector2i.ZERO,Vector2i(1,1)])
	result.append([_review_label()+"_southwest_corner","down_left",Vector2i(size.x-1,0),Vector2i(-1,1)])
	result.append([_review_label()+"_northeast_corner","up_right",Vector2i(0,size.y-1),Vector2i(1,-1)])
	result.append([_review_label()+"_northwest_corner","up_left",size-Vector2i.ONE,Vector2i(-1,-1)])
	return result

func _query_orders() -> Array: return [[0,1],[1,0]]
func _expected_query_count() -> int: return 4
func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	result["res://tests/test_stone_rectangle_flow.gd"]=FileAccess.get_sha256("res://tests/test_stone_rectangle_flow.gd")
	return result
