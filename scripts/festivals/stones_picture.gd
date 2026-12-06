extends RefCounted
## Four indentations in the ash frame receive matching chips of the
## three sounding stones. The silent beat leaves an empty recess.
const Art=preload("res://scripts/festivals/illustrations.gd")
const SLABS:=["stones_rest","stones_slab_1","stones_slab_2","stones_slab_3"]
const FRAME:=Vector2(125,65)
const PEARLS:=[Vector2(33,54),Vector2(52,54),Vector2(72,54),Vector2(91,54)]
const BEAT:=.58
const STRIKE:=.09


static func chip(work:Dictionary, ix:int) -> int:
	var notes:Array=work.get("notes",[])
	if ix<0 or ix>=notes.size():return 0
	return clampi(int(notes[ix]),0,3)


static func draw_keepsake(canvas:CanvasItem, rect:Rect2, work:Dictionary, mounted:=false) -> void:
	var size:=Vector2(153,65) if mounted else FRAME
	var sc:=minf(rect.size.x/size.x,rect.size.y/size.y)
	var box:=Rect2((rect.get_center()-size*.5*sc).round(),(FRAME*sc).round())
	var base:=Art.texture("stones_keepsake")
	if not base or not box.has_area():return
	canvas.draw_texture_rect(base,box,false)
	for ix in 4:
		var rock:=chip(work,ix)
		if rock==0:continue
		var pt:Vector2=box.position+PEARLS[ix]*sc
		var d:Vector2=Vector2(12,8) if rock!=2 else Vector2(9,9)
		var s:=(d*sc).round()
		var t:=Art.texture(SLABS[rock])
		if t:canvas.draw_texture_rect(t,Rect2((pt-s*.5).round(),s),false)
	if mounted:
		var bell:=Art.texture("stones_piece")
		if bell:canvas.draw_texture_rect(bell,Rect2((box.position+Vector2(123,25)*sc).round(),(Vector2(28,39)*sc).round()),false)
