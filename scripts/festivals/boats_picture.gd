extends RefCounted
## The model brought back from the cove. The dark strake carries one
## recessed notch per passage; each filled notch has a brass head.
## A purchased pennant slides onto the same masthead.
const Art=preload("res://scripts/festivals/illustrations.gd")
const SIZE:=Vector2(85,92)
const INSET:=Color("271c25")
const BRASS:=Color("fbb454")
const GLINT:=Color("fff0af")


static func fit(rect:Rect2, with_flag:bool) -> Rect2:
	# The pennant extends to the right, slightly beyond the bow.
	var margin:=8.0 if with_flag else 0.0
	var scale:=minf(rect.size.x/(SIZE.x+margin),rect.size.y/SIZE.y)
	var s:Vector2=(SIZE*scale).round()
	return Rect2((rect.get_center()-(s+Vector2(margin*scale,0))*.5).round(),s)


static func passed(gates:int,index:int) -> bool:
	return (gates & (1<<index))!=0


static func count(work: Dictionary) -> int:
	var n:=0
	for i in 4:
		n+=int(passed(int(work.get("gates",0)),i))
	return n


static func peg(box:Rect2,i:int) -> Vector2:
	return (box.position+box.size*Vector2(23+10*i,83)/SIZE).round()


static func draw_keepsake(canvas:CanvasItem,rect:Rect2,work:Dictionary,mounted:=false) -> void:
	draw_model(canvas,rect,work,mounted,Color.WHITE,0.0)


static func draw_model(canvas:CanvasItem,rect:Rect2,work:Dictionary,mounted:bool,tint:Color,sway:float) -> void:
	var model:=Art.texture("boats_keepsake")
	if not model or rect.size.x<=0.0 or rect.size.y<=0.0:return
	var box:=fit(rect,mounted)
	var scale:=box.size.y/SIZE.y
	canvas.draw_texture_rect(model,box,false,tint)
	if work.has("gates"):
		for i in 4:
			var center:=peg(box,i)
			var n:=maxi(1,roundi(3.3*scale))
			var pin:=Rect2(center-Vector2.ONE*floorf(.5*n),Vector2.ONE*n)
			var hit:=passed(int(work.gates),i)
			if n<3:
				canvas.draw_rect(pin,(BRASS if hit else INSET)*tint)
			else:
				var r:=float(n)*.5
				canvas.draw_circle(center+Vector2(0,.5),r+1.1,INSET*tint)
				canvas.draw_circle(center,r,(BRASS if hit else Color("614933"))*tint)
				if hit:canvas.draw_rect(Rect2(center-Vector2(r*.5,r*.65),Vector2(.72*r,1)),GLINT*tint)
	if mounted:
		var flag:=Art.texture("boats_piece")
		if not flag:return
		# The wooden pole in the purchase illustration is replaced by the
		# mast. Clip to the two fabric swatches and fasten to its right.
		var src:=Rect2(9,11,40,46)
		var pinpos:Vector2=(box.position+Vector2(62,6)*scale).round()
		var fsize:Vector2=(Vector2(29,27)*scale).round()
		canvas.draw_set_transform_matrix(Transform2D(Vector2(1,sway),Vector2.DOWN,pinpos))
		canvas.draw_texture_rect_region(flag,Rect2(Vector2.ZERO,fsize),src,tint)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func dry(canvas:CanvasItem, rect:Rect2, work:Dictionary, mounted:bool) -> void:
	if not rect.has_area():return
	var crate:=Art.texture("boats_cradle")
	var limited:=rect
	var d:=clampf(rect.size.y*.16,6,28)
	limited.size.y-=d
	var box:=fit(limited,mounted)
	var feet:=Vector2(roundf(box.size.x*.8),roundf(box.size.y*.25))
	var foot:=Rect2(Vector2(box.get_center().x-feet.x*.5,box.end.y-.38*feet.y).round(),feet)
	if crate:
		canvas.draw_texture_rect(crate,Rect2(foot.position+Vector2(2,3),feet),false,Color(.26,.18,.13,.23))
		canvas.draw_texture_rect(crate,foot,false)
	draw_keepsake(canvas,limited,work,mounted)
