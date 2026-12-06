extends RefCounted
## When the neighbours put two tables out they dress the whole gap between
## them. Poles fit inside the supports of the tables, leaving all the routes
## under the string open. Load the art the first time it comes into view.
const Art = preload("res://scripts/festivals/illustrations.gd")
# Pins relative to each base. Coordinates of the tables belong to Catalog.
const POLES:Dictionary = {
	"post": [Vector2(-49,-11),Vector2(19,-10),160,155,17],
	"linen": [Vector2(-47,-9),Vector2(22,-9),148,115,18],
	"boats": [Vector2(25,-6),Vector2(-22,-8),109,124,17],
	"stones": [Vector2(-44,-11),Vector2(24,-9),123,119,19],
	"broth": [Vector2(31,-11),Vector2(-20,-9),134,148,16],
}
# The distance between loops deliberately varies. Leaf bunches keep their
# stems together while the long pieces of sailcloth catch the wind.
const KNOTS:Dictionary = {
	"post":[[.10,"tail"],[.23,"bird"],[.39,"envelope"],[.48,"tail"],[.64,"bird"],[.78,"envelope"],[.91,"bird"]],
	"linen":[[.07,"violet"],[.13,"bough"],[.26,"flower"],[.34,"violet"],[.45,"bough"],[.5,"flower"],[.62,"violet"],[.76,"bough"],[.83,"flower"],[.93,"violet"]],
	"boats":[[.08,"tide"],[.18,"blue"],[.30,"mizzen"],[.42,"tide"],[.54,"mizzen"],[.65,"blue"],[.77,"tide"],[.87,"mizzen"]],
	"stones":[[.11,"maple"],[.23,"pennon"],[.35,"maple"],[.49,"gong"],[.63,"maple"],[.77,"pennon"],[.90,"maple"]],
	"broth":[[.12,"light"],[.23,"wheat"],[.34,"teal"],[.44,"wheat"],[.56,"light"],[.69,"wheat"],[.85,"teal"]],
}
const CORD:=Color("#c39c6b")
const EDGE:=Color("#664030")
const PIVOTS:Dictionary={"envelope":.21,"bird":.51}
var id: String
var game_base: Vector2
var market_base: Vector2
var base: Vector2
var bounds: Rect2
var pins:=PackedVector2Array()
var cable:=PackedVector2Array()
var masts:Array[Rect2]
var lamps:=PackedVector2Array()
var _ends:=PackedVector2Array()
var _bow:=0.0
var _items:Array[Texture2D]
var _origins:=PackedVector2Array()
var _weights:=PackedFloat32Array()
var _pole:Texture2D


func attach(def: Dictionary) -> void:
	id=def.id
	var coords:Array=POLES[id]
	game_base=def.game_pos+coords[0]
	market_base=def.stall_pos+coords[1]
	masts.clear()
	_ends.clear()
	pins.clear()
	cable.clear()
	_pole=null
	_items.clear()
	_origins.clear()
	_weights.clear()
	lamps.clear()
	var descending:=game_base.x>market_base.x
	for i in 2:
		var first:bool=(i==1 if descending else i==0)
		var foot:=game_base if first else market_base
		var h:float=coords[2 if first else 3]
		var tip:=foot-Vector2(0,h)
		if not(first and id=="boats"):
			masts.append(Rect2(tip-Vector2(4,0),Vector2(9,h)))
		else:
			# The far end is knotted around the boat's own mast.
			tip=def.game_pos+Vector2(23,-111)
		_ends.append(tip+Vector2(0,10))
	_bow=coords[4]
	for i in 17:
		cable.append(_along(i/16.0))
	for knot:Array in KNOTS[id]:
		var p:=_along(knot[0])
		pins.append(p)
		if knot[1]=="light" or knot[1]=="teal":
			lamps.append(p+Vector2(0,11))
	bounds=Rect2(_ends[0],Vector2.ZERO).expand(_ends[1]).expand(game_base).expand(market_base).grow(12)
	base=Vector2(bounds.get_center().x,bounds.end.y)


func _along(t:float) -> Vector2:
	return (_ends[0].lerp(_ends[1],t)+Vector2(0,t*(1-t)*4*_bow)).round()


func _art() -> void:
	if _pole:return
	_pole=Art.texture("strand_"+id)
	for knot:Array in KNOTS[id]:
		var key:String=knot[1]
		var tex:=Art.texture("strand_"+key)
		_items.append(tex)
		var pivot:float=PIVOTS.get(key,.5)
		_origins.append(Vector2(-roundf(tex.get_width()*pivot),-1))
		_weights.append(.22 if key in ["gong","light","teal"] else .68 if key in ["bough","flower","violet"] else 1.0)


func draw(canvas:CanvasItem, lifted:float, elapsed:float, reduced:bool, windy:bool=false) -> void:
	if lifted<.10:return
	_art()
	var fade:=smoothstep(.12,.8,lifted)
	var white:=Color(1,1,1,fade)
	for r in masts:
		canvas.draw_texture_rect(_pole,r,false,white)
	var billow:=smoothstep(.56,1.0,lifted) if id=="boats" else fade
	if billow<.01:return
	white.a=billow
	canvas.draw_polyline(cable,EDGE*white,2.0)
	canvas.draw_polyline(cable,CORD*white,-1.0)
	var gust:=0.0 if reduced else .5 if windy else .21
	var time:=floorf(elapsed*16)/16.0
	for i in pins.size():
		var wave:=0.0
		if gust>0:
			wave=gust*_weights[i]*(.7*sin(time*2.3-pins[i].x*.026)+.3*sin(time*4.1-pins[i].x*.05))
		var angle:=0.0
		if id=="boats":
			var u:float=KNOTS[id][i][0]
			# Both corners hung from the rope must follow its local slope.
			angle=(_ends[1].y-_ends[0].y+(1-2*u)*4*_bow)/(_ends[1].x-_ends[0].x)
		var basis:=Transform2D(Vector2(1,angle),Vector2(wave,1),pins[i])
		canvas.draw_set_transform_matrix(basis)
		canvas.draw_texture(_items[i],_origins[i],white)
	canvas.draw_set_transform(Vector2.ZERO)
