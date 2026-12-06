extends RefCounted
## Predict snow retention from the same 14-day spell the ground uses.
## Replay is independent of frame rate, visits, session and save version.
const SeasonWeather:=preload("res://scripts/vale_weather.gd")
const Cover:=preload("roofs.gd")
const Reveal:=preload("../reveal.gd")
static var _day:=-1
static var _morning:=0.
static var _evening:=0.

static func _close(over:float,weather:String)->float:
	match weather:
		"snow":return minf(1.,over*.82+.83)
		"rain":return maxf(.06,over*.36)
		"wind":return over*.73
	return over*.84

static func amount(day_index:int,minute:float)->float:
	var offset:=posmod(day_index-1,56)-42
	if day_index<=0 or offset<0:return 0.
	if _day!=day_index:
		_day=day_index
		var retained:=.08
		for previous_day:int in range(day_index-offset,day_index):
			retained=_close(retained,SeasonWeather.kind_for_day(previous_day))
		_morning=retained
		_evening=_close(retained,SeasonWeather.kind_for_day(day_index))
	if minute<=0:return _morning
	if minute>=960:return _evening
	return lerpf(_morning,_evening,smoothstep(0.,960.,minute))

static func draw(owner:CanvasItem,prop:Dictionary,hero:Vector2,tint:Color,mass:float)->void:
	if mass<.03:return
	var mark:Dictionary=prop.settlement
	if not Cover.COATS.has(mark.art):return
	var cell:Array=Cover.COATS[mark.art]
	var size:=Vector2(cell[3],cell[4])
	var texture:Texture2D=owner.art.motion_texture(Cover.SHEETS[cell[0]])
	var window:=Rect2(Vector2(cell[1],cell[2]),size)
	var dst:=Rect2(mark.rect.position+Vector2(cell[5],cell[6]),size)
	tint.a*=tint.a
	Reveal.draw(owner,texture,dst,hero,tint,mass,window)
