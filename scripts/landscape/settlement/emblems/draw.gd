extends RefCounted
const Atlas:=preload("res://assets/art/landscape/settlement/emblems/enamel.png")
const Motif:=preload("motifs.gd")
const Marks:=preload("res://scripts/world_waymark.gd")
const TILE:=Vector2(14,12)
const INK:=Color("fff0cf")
static func meaning(mark:Dictionary)->String:
	var s:=str(mark.get("label",""))
	if Marks.ARROWS.has(s.left(1)):s=s.substr(1).strip_edges()
	if Marks.ARROWS.has(s.right(1)):s=s.left(-1).strip_edges()
	return s
static func draw(canvas:CanvasItem,at:Vector2,mark:Dictionary)->bool:
	if mark.has("arrows"):return false
	var s:=meaning(mark)
	if not Motif.SIGNS.has(s):return false
	var pos:=at
	var dir:=mark.get("direction",Vector2.ZERO) as Vector2
	if dir:
		var bias:=-1. if dir.x<-.1 else 1.
		Marks._draw_arrow(canvas,at+Vector2(bias*7,0),dir,INK,1.)
		pos.x-=bias*5.
	var ref:=Rect2(Motif.SIGNS[s],TILE)
	canvas.draw_texture_rect_region(Atlas,Rect2((pos-TILE*.5).round(),TILE),ref)
	return true
