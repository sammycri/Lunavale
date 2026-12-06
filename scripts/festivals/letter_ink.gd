extends RefCounted
## Authored handwriting, baked once so mobile devices draw it in a single call.
const Sheet = preload("res://scripts/festivals/letter_sheet.gd")
var _paint:Texture2D
var _source:Rect2
var width:float

func write(message:String)->bool:
	if not Sheet.WORDS.has(message):
		return false
	_source=Sheet.WORDS[message]
	_paint=load(Sheet.ATLAS)
	width=_source.size.x/Sheet.SCALE
	return _paint!=null

func ink_on(target:Control,area:Rect2,progress:float)->void:
	if not _paint or progress<=0.0:
		return
	var scale:=clampf((area.size.x-36)/width,1.0,2.75)
	var full:=Vector2(scale*width,18*minf(2.75,scale+.5))
	var start:Vector2=(area.get_center()-full*.5).round()
	var reveal:=Vector2(minf(progress,1.0),1)
	target.draw_texture_rect_region(_paint,Rect2(start,(full*reveal).round()),Rect2(_source.position,_source.size*reveal))
