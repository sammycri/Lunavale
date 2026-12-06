extends Control
## The player's imprint is painted from exactly the same work as in the game.
## Printed tickets are kept readable in display pixels when the art shrinks.
const Art := preload("res://scripts/festivals/illustrations.gd")
const Post := preload("res://scripts/festivals/post_table.gd")
const Linen := preload("res://scripts/festivals/linen_picture.gd")
const Boats := preload("res://scripts/festivals/boats_picture.gd")
const CoursePrint := preload("res://scripts/festivals/album_boats.gd")
const Stones := preload("res://scripts/festivals/stones_picture.gd")
const Broth := preload("res://scripts/festivals/broth_picture.gd")
const BROWN := Color("#45271f")
const EDGE := Color("#1d5551")
const CARD := Color("#f5e5bf")
const SHADE := Color(0.12,0.05,0.02,0.48)
const FIRST := Rect2(35,16,278,215)
const SECOND := Rect2(327,16,278,215)
const FULL := Rect2(61,14,518,220)

var event: Dictionary
var prints: Array[Dictionary]
var focus_index := -1
var large := false
var mounted := false
var closed := false
var _unit := 1.0
var _origin := Vector2.ZERO
var _delay := 0.0
var motion := false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST
	resized.connect(_resize)
	_resize()


func _resize() -> void:
	_unit = minf(size.x / 640.0, size.y / 256.0)
	_origin = ((size - Vector2(640,256)*_unit)*0.5).floor()
	queue_redraw()


func _rect(r: Rect2) -> Rect2:
	return Rect2((_origin+r.position*_unit).round(),(r.size*_unit).round())


func show_cards(cards: Array[Dictionary], entering: bool = false) -> void:
	prints = cards
	if motion and entering:
		_delay = 0.17
	queue_redraw()


func advance(dt: float) -> void:
	if _delay > 0:
		_delay = maxf(0.0,_delay-dt)
		queue_redraw()


func pick(point: Vector2) -> int:
	var p := get_global_transform_with_canvas().affine_inverse()*point
	for i in prints.size():
		if _rect(_area(i)).has_point(p):
			return i
	return -1


func _area(i: int) -> Rect2:
	return FULL if prints.size()==1 else FIRST if i==0 else SECOND


func _frame(pic: Texture2D, r: Rect2) -> Rect2:
	var scale_by := minf(r.size.x/pic.get_width(), r.size.y/pic.get_height())
	var fit := (pic.get_size()*scale_by).floor()
	return Rect2((r.get_center()-fit*0.5).round(),fit)


func _draw() -> void:
	if _unit<=0.0 or event.is_empty():
		return
	var table := Art.texture(str(event.id)+"_desk")
	if table:
		var tint := Color("#c1b7ae") if closed else Color.WHITE
		draw_texture_rect(table, _rect(Rect2(0,0,640,256)),false,tint)
	for index in prints.size():
		_show_print(prints[index],index)


func _show_print(card: Dictionary, index: int) -> void:
	var space := _rect(_area(index))
	var offset := roundf(12*_unit*pow(_delay/0.17, 2))
	space.position.y += offset
	var fs := clampi(roundi(17*_unit),12,17) + (2 if large else 0)
	var font := ThemeDB.fallback_font
	var caption := str(card.get("caption",""))
	while fs>11 and font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>space.size.x-12:
		fs -= 1
	var line_h := ceilf(font.get_height(fs))+4
	var reserve := line_h+6 if not caption.is_empty() else 0.0
	var pct := float(card.get("scale",1.0))
	var room := Rect2(space.position,Vector2(space.size.x,(space.size.y-reserve)*pct))
	room.position.y += space.size.y-reserve-room.size.y
	var owned := bool(card.get("owned", false))
	var invite:bool=card.kind=="invitation"
	var key := "post_letter" if invite and event.id=="post" else str(event.id)+"_"+str(card.kind)
	if key=="linen_keepsake":
		key="linen_cloth"
	var tex := Art.texture(key)
	var chosen := focus_index == index
	if prints.size()==2 and key=="boats_keepsake":
		# The routes can differ even when the two boats have the same
		# brass pegs. Show the complete tracing on each proof.
		draw_set_transform(room.position)
		CoursePrint.paint(self,room.size,card.work,true,1.0,mounted)
		draw_set_transform(Vector2.ZERO)
	elif prints.size()==2 and key=="broth_keepsake":
		# Compare what Joana actually received in each round. Once chosen,
		# her own cup carries the remembered serving home.
		var form:Vector2=Broth.SIZES[int(card.work.vessel)]
		Broth.draw_serving(self,room.get_center(),card.work,minf(room.size.x/form.x,room.size.y/form.y))
	elif tex and room.size.y>0:
		var spot := _frame(tex,room)
		draw_texture_rect(tex,Rect2(spot.position+Vector2(2,3),spot.size),false,SHADE)
		if invite:
			_invitation(spot,tex)
		elif card.kind=="keepsake" and event.id=="post":
			Post.draw_keepsake(self,spot,str(card.work.stamp))
		elif key=="linen_cloth":
			Linen.draw_cloth(self,spot,card.work)
		elif key=="boats_keepsake":
			Boats.draw_keepsake(self,spot,card.work,mounted)
		elif key=="stones_keepsake":
			Stones.draw_keepsake(self,spot,card.work,mounted)
		elif key=="broth_keepsake":
			Broth.draw_keepsake(self,spot,card.work,mounted)
		else:
			var tint := Color("#c0afa0") if owned else Color.WHITE
			draw_texture_rect(tex,spot,false,tint)
	if not caption.is_empty():
		var text_w := ceili(font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x)
		var tag := Rect2(Vector2(space.get_center().x-(text_w+14)*.5, space.end.y-line_h).round(),Vector2(text_w+14,line_h))
		var base := EDGE if chosen else CARD
		draw_rect(Rect2(tag.position+Vector2(1,2),tag.size), SHADE)
		draw_rect(tag,base)
		draw_rect(tag.grow(-1),BROWN,false,1)
		draw_string(font,tag.position+Vector2(7,2+font.get_ascent(fs)),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,CARD if chosen else BROWN)


func _invitation(spot: Rect2, paper: Texture2D) -> void:
	# A dated postmark and a tiny printed version of the stand provide a
	# landmark to recognise when the invitation is folded and put away.
	draw_texture_rect(paper,spot,false)
	var centers:Dictionary={"post":.27,"linen":.29,"boats":.25,"stones":.30,"broth":.28}
	var at: Vector2=(spot.position+Vector2(float(centers[event.id]),.51)*spot.size).round()
	var ink:=Color("#73382c")
	var number:=str(event.day)
	var scale:=spot.size.y/64.0
	var fs:=maxi(14,roundi(18*scale))
	var font:=ThemeDB.fallback_font
	var baseline:=at+Vector2(-font.get_string_size(number,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x*.5,fs*.5)
	draw_string(font,baseline.round(),number,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,ink)
	fs=maxi(9,roundi(6*scale))
	baseline=at+Vector2(-font.get_string_size("DIA",HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x*.5,-8*scale)
	draw_string(font,baseline.round(),"DIA",HORIZONTAL_ALIGNMENT_LEFT,-1,fs,ink)
	var texture:=Art.texture(str(event.id)+"_open")
	if texture:
		var room:Rect2={
			"post":Rect2(.59,.25,.28,.5), "linen":Rect2(.545,.21,.28,.55),
			"boats":Rect2(.54,.295,.285,.49), "stones":Rect2(.55,.20,.30,.59),
			"broth":Rect2(.54,.2,.29,.59),
		}[event.id]
		var patch:=Rect2(spot.position+room.position*spot.size,room.size*spot.size)
		draw_texture_rect(texture,_frame(texture,patch),false)
