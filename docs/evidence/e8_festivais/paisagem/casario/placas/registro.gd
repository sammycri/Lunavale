extends "res://scripts/landscape/rooms/world.gd"
var labels:Dictionary={}
var new_art:=false
var plate_tint:=Color.TRANSPARENT
func draw_painted_sign(canvas:CanvasItem,at:Vector2,mark:Dictionary)->Vector2:
	var c:Vector2=super(canvas,at,mark)
	var arrows:Array=[]
	var arrow:=mark.get("direction",Vector2.ZERO) as Vector2
	for a:Vector2 in mark.get("arrows",[]):arrows.append([a.x,a.y])
	var key:=region+"_"+str(mark.label)+"_"+str(at)
	labels[key]={"site":region,"label":mark.label,"icon":mark.get("icon",""),"post":[at.x,at.y],"center":[c.x,c.y],"arrow":[arrow.x,arrow.y],"arrows":arrows,"mounted":mark.get("mounted",false)}
	return c
func draw_local_symbol(canvas:CanvasItem,center:Vector2,mark:Dictionary)->bool:
	if plate_tint.a:
		canvas.draw_rect(Rect2(center-Vector2(12,5),Vector2(24,11)),plate_tint)
		return true
	if not new_art or not use_painted_signs():return false
	return super(canvas,center,mark)

func begin_sign_depth(order:Array)->void:
	if not new_art:return
	super(order)
