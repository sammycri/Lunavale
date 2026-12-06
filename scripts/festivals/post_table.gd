extends Control
## One illustrated tabletop. Every hit location shares the exact mapping used
## to paint the art. The public postcard also renders in the player's home.
const Art = preload("res://scripts/festivals/illustrations.gd")
const PostRound = preload("res://scripts/festivals/post_round.gd")
const PAGE := Vector2(640, 256)
const PAPER := Vector2(320, 201)
const CARD := Rect2(224, 144, 192, 108)
const PRINT_AT := Vector2(0.839, 0.265)
const BAGS: Array[String] = ["post_bag_0", "post_bag_1", "post_bag_2"]
const FRONTS: Array[String] = ["post_front_0", "post_front_1", "post_front_2"]
const EMBLEMS: Array[String] = ["post_mark_0", "post_mark_1", "post_mark_2"]
const INK := Color("#43251c")
const SHADOW := Color(0.15, 0.052, 0.025, 0.25)
const GOLD := Color("#ffcf66")
const TAG_INK: Array[Color] = [Color("#894333"),Color("#596143"),Color("#315667")]

var round_data: PostRound
var previous_mark := ""
var selected := -1
var reading := false
var dragging := false
var pointer := PAPER
var from := PAPER
var wet := false
var large_text := false
var _age := 0.0
var _reveal := 1.0
var _scale := 1.0
var _origin := Vector2.ZERO
var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	_font = get_theme_default_font()
	resized.connect(queue_redraw)


func configure(model: PostRound, old_stamp: String, weather: String, large: bool) -> void:
	round_data = model
	previous_mark = old_stamp
	wet = weather == "rain"
	large_text = large
	_reveal = 1.0
	_age = 0.0
	reading = false
	dragging = false
	from = PAPER
	pointer = PAPER
	queue_redraw()


func animate(delta: float) -> void:
	var step := int(_age * 20.0)
	_age += maxf(delta, 0.0)
	var changing := _reveal < 1.0
	_reveal = minf(_reveal + delta * 3.0, 1.0)
	if changing or round_data.animated() or (wet and not round_data.reduced_effects and step != int(_age * 20.0)):
		queue_redraw()


func enter_sign() -> void:
	_reveal = 1.0 if round_data.reduced_effects else 0.0
	queue_redraw()


static func bag_x(i: int) -> float:
	return 152.0 + 168.0 * i


static func opening(i: int) -> Vector2:
	return Vector2(bag_x(i), 71)


static func rack(i: int) -> Vector2:
	return Vector2(bag_x(i)-19, 110)


func fitted() -> Rect2:
	var s := minf(size.x/PAGE.x, size.y/PAGE.y)
	return Rect2(((size - PAGE*s)*0.5).round(), PAGE*s)


func page_at(viewpoint: Vector2) -> Vector2:
	var local := get_global_transform_with_canvas().affine_inverse() * viewpoint
	var surface := fitted()
	return (local - surface.position) / maxf(surface.size.x/PAGE.x, 0.001)


func screen_at(point: Vector2) -> Vector2:
	var surface := fitted()
	return get_global_transform_with_canvas() * (surface.position + point * surface.size.x/PAGE.x)


func target(point: Vector2) -> int:
	if round_data == null:
		return -1
	if round_data.phase in [&"sort", &"sign"]:
		var signing := round_data.phase == &"sign"
		for i: int in 3:
			if object_rect(i).has_point(point):
				return i
		if not signing and Rect2(PAPER-Vector2(76,40),Vector2(152,83)).has_point(point):
			return 3
	return -1


func object_rect(ix: int) -> Rect2:
	if round_data.phase == &"sign":
		return Rect2(bag_x(ix)-69,38,138,104)
	return Rect2(bag_x(ix)-69,34,138,125)


func _pose(at := Vector2.ZERO, angle := 0.0, zoom := Vector2.ONE) -> void:
	draw_set_transform(_origin + at*_scale, angle, zoom*_scale)


func _draw() -> void:
	if round_data == null or not _font:
		return
	var r := fitted()
	_scale = r.size.x/PAGE.x
	_origin = r.position
	_pose()
	draw_texture(Art.texture("post_desk"),Vector2.ZERO)
	if wet and not round_data.reduced_effects:
		_rain()
	if round_data.phase in [&"sign", &"press", &"review"]:
		_print_surface()
	else:
		_sort_surface()
	draw_set_transform(Vector2.ZERO)


func _rain() -> void:
	# Drops stay in the opening and never pass in front of the beam, canopy,
	# malotes, labels or tabletop. Thirty strokes, updated at 20 Hz.
	var time := floorf(_age*20.0) * 0.05
	for i: int in 33:
		var y := fposmod(time * (100 + 26*(i%4)) + i*197, 71.0)
		var p := Vector2(77 + (i*83)%493 - y*0.07, 18+y).round()
		if (p.x < 87 or p.x > 553) and p.y < 29:
			continue
		var alpha := 0.26 + 0.07*(i%3)
		draw_line(p,p+Vector2(-1,3+i%3),Color(0.81,0.9,0.93,alpha),1)


func _sort_surface() -> void:
	var phase := round_data.phase
	var moving := phase in [&"sent", &"refused", &"example"]
	var demo := phase == &"example"
	var t := round_data.progress()
	var travel := clampf((t-0.39)/0.4,0.0,1.0) if demo else t
	var choice := round_data.choice
	var rejected := phase == &"refused"
	# The left side holds the unsorted mail; on the right, the small postal
	# awaits its impression. At the first visit next year it carries our mark.
	var remaining := PostRound.TOTAL - round_data.index - 1
	var advance_next := (remaining>0 and phase==&"sent" and t>0.56 and not round_data.reduced_effects)
	for n: int in remaining:
		var center := Vector2(130 + n*2, 208 - n*2)
		var take := smoothstep(0.56,1.0,t) if advance_next and n==remaining-1 else 0.0
		center = center.lerp(PAPER,take)
		center.y -= sin(take*PI)*8.0
		var scale_ := lerpf(0.61,1.0,take)
		_paper_shadow(center+Vector2(1,4),scale_)
		_letter(center,scale_,-0.10*(1-take),round_data.cards[PostRound.TOTAL-n-1])
	var little := Rect2(465,177,85,49)
	_paper_shadow(little.get_center()+Vector2(1,3),0.72)
	draw_keepsake(self,little,previous_mark if phase in [&"welcome", &"example"] else "")
	_shadow(Vector2(562,223),Vector2(18,4))
	draw_texture_rect(Art.texture("post_press"),Rect2(550,182,26,40),false)
	for i: int in 3:
		var x := bag_x(i)
		_shadow(Vector2(x+3,134),Vector2(59,7))
		draw_texture(Art.texture(BAGS[i]),Vector2(x-49,53))
		_mark_bag(i)
		var active := (selected == i and phase == &"sort") or (moving and choice == i)
		_label(i, x, 145, active)
	if moving:
		var source := PAPER if demo else from
		var stopped := source != PAPER
		var mouth := opening(choice)
		if round_data.reduced_effects:
			if rejected or travel<0.74:
				_paper_shadow(PAPER+Vector2(1,4),1.0)
				_letter(PAPER,1.0,0.0,round_data.card(),demo and t<0.4)
			else:
				# Brief static inserted state.
				_letter(mouth-Vector2(0,7),0.52,0.0,round_data.card())
				_cover(choice)
			return
		if rejected:
			var pos: Vector2
			var top := mouth - Vector2(0,9)
			if travel <= 0.4:
				pos = source.lerp(top, smoothstep(0,0.4,travel))
			else:
				pos = top.lerp(PAPER,smoothstep(0.4,1.0,travel))
			var z := 1.0 - 0.39 * sin(PI * travel)
			_letter(pos,z,-0.1*sin(TAU*travel),round_data.card())
		else:
			var landing := mouth-Vector2(0,18)
			if travel <= 0.66:
				var f := smoothstep(0,0.66,travel)
				var pos := source.lerp(landing, f)
				pos.y -= sin(PI*f) * (6.0 if stopped else 22.0)
				var z := lerpf(1.0,0.56,f)
				var angle := (source.x-mouth.x) / 1400.0 * sin(PI*f)
				if pos.y > 147.0:
					_paper_shadow(pos+Vector2(3,6),z)
				_letter(pos,z,angle,round_data.card(),demo and t<0.39)
			else:
				var pos := landing + Vector2(0,43)*smoothstep(0.66,1.0,travel)
				_letter(pos,0.56,0.0,round_data.card())
				_cover(choice)
		return
	var paper := PAPER
	var zoom := 1.0
	var angle := 0.0
	if dragging:
		paper = pointer
		angle = 0.0 if round_data.reduced_effects else -0.055
	elif reading:
		zoom = 1.20
	_paper_shadow(paper+Vector2(1,4),zoom)
	_letter(paper,zoom,angle,round_data.card(),reading)


func _letter(at: Vector2, zoom: float, angle: float, c: Vector3i, emphasize := false) -> void:
	_pose(at.round(),angle,Vector2.ONE*zoom)
	draw_texture(Art.texture("post_letter"),Vector2(-60,-32))
	draw_texture_rect(Art.texture(EMBLEMS[c.x]),Rect2(-38,-13,23,23),false)
	draw_texture_rect(Art.texture(EMBLEMS[c.y]),Rect2(15,-13,24,24),false)
	if c.z:
		# The return mark points back from the square to the circle.
		draw_texture_rect(Art.texture("post_return"),Rect2(-12,12,23,16),false)
	if emphasize:
		if c.z:
			draw_arc(Vector2(-27,-1),21,0,TAU,40,Color("#b04325"),2)
		else:
			draw_rect(Rect2(6,-24,43,46),Color("#b04325"),false,2)
	_pose()


func _mark_bag(i: int) -> void:
	draw_texture_rect(Art.texture(EMBLEMS[i]),Rect2(bag_x(i)-11,95,22,22),false)


func _cover(i: int) -> void:
	draw_texture(Art.texture(FRONTS[i]),Vector2(bag_x(i)-49,53))
	_mark_bag(i)


func _paper_shadow(pos: Vector2, zoom: float) -> void:
	draw_rect(Rect2((pos-Vector2(59,29)*zoom).round(),Vector2(118,58)*zoom),SHADOW)


func _shadow(at: Vector2, span: Vector2) -> void:
	_pose(at,0.0,Vector2(1.0,span.y/span.x))
	draw_circle(Vector2.ZERO,span.x,SHADOW)
	_pose()


func _label(i: int, x: float, y: float, active: bool, opacity := 1.0) -> void:
	var w := 40.0 if large_text else 35.0
	var rect := Rect2(x-w,y-10,2*w,21)
	draw_rect(Rect2(rect.position+Vector2(2,2),rect.size),Color(SHADOW,SHADOW.a*opacity))
	# A folded paper name slip. Reuse the actual stock of the envelope.
	draw_rect(rect,Color(INK,opacity))
	draw_texture_rect_region(Art.texture("post_letter"),rect.grow(-1),Rect2(21,23,22,17),
			Color(Color("#ffe08c") if active else Color.WHITE,opacity))
	draw_line(rect.position+Vector2(3,2),rect.position+Vector2(2*w-3,2),Color(Color("#fff1cb"),opacity),1)
	for side: float in [-1.0,1.0]:
		draw_line(Vector2(x+side*(w-4),y-6),Vector2(x+side*(w-4),y+6),Color(INK,opacity*0.21),1)
	if active and opacity>0.95:
		# Two inked chevrons retain the selection in greyscale.
		for side: float in [-1.0,1.0]:
			var a := Vector2(x+(w+7)*side,y)
			draw_colored_polygon(PackedVector2Array([a+Vector2(5*side,-5),a-Vector2(2*side,0),a+Vector2(5*side,5)]),INK)
			draw_colored_polygon(PackedVector2Array([a+Vector2(4*side,-3),a,a+Vector2(4*side,3)]),GOLD)
	var fs := 17 if large_text else 14
	draw_string(_font,Vector2(x-w,y+5),PostRound.LOCATIONS[i],HORIZONTAL_ALIGNMENT_CENTER,2*w,fs,Color(INK,opacity))


func _print_surface() -> void:
	var phase := round_data.phase
	var pressing := phase == &"press"
	var mark := round_data.stamp
	var reveal := smoothstep(0,1,_reveal)
	var card_rect := CARD
	var little := Rect2(465,177,85,49)
	if reveal<1:
		card_rect = Rect2(little.position.lerp(CARD.position,reveal),little.size.lerp(CARD.size,reveal))
	for i: int in 3:
		var x := bag_x(i)
		if reveal<1.0:
			var old := Color(1,1,1,1-reveal)
			var dy := -roundf(reveal*12)
			draw_texture(Art.texture(BAGS[i]),Vector2(x-49,53+dy),old)
			draw_texture_rect(Art.texture(EMBLEMS[i]),Rect2(x-11,95+dy,22,22),false,old)
			_label(i,x,145+dy,false,1-reveal)
		var entering := Color(1,1,1,reveal)
		_shadow(Vector2(x,113),Vector2(45,4))
		var pad := Rect2(x-1,75,40,40)
		draw_texture_rect_region(Art.texture("post_letter"),pad,Rect2(62,4,49,53),entering)
		draw_texture_rect(Art.texture(EMBLEMS[i]),Rect2(x+8,83,22,22),false,entering)
		_label(i,x,128,(selected==i and phase==&"sign") or (phase!=&"sign" and i==mark),reveal)
		if not pressing or i != mark:
			draw_texture(Art.texture("post_press"),rack(i)-Vector2(18,50),entering)
	var t := round_data.progress()
	var printed := phase == &"review" or (pressing and t>=0.54)
	draw_rect(Rect2(card_rect.position+Vector2(4,4),card_rect.size-Vector2(3,4)),SHADOW)
	draw_keepsake(self,card_rect,PostRound.MARKS[mark] if printed else "")
	if not pressing:
		return
	var base := rack(mark)
	var contact := card_rect.position + card_rect.size * PRINT_AT
	var top := contact - Vector2(0,23)
	if round_data.reduced_effects:
		base = contact if t < 0.70 else rack(mark)
	elif t <= 0.38:
		base = base.lerp(top,smoothstep(0,0.38,t))
		base.y -= 18.0*sin(PI*t/0.38)
	elif t <= 0.60:
		base = top.lerp(contact,pow(clampf((t-0.38)/0.16,0,1),2))
	else:
		var k := smoothstep(0.60,1.0,t)
		base = contact.lerp(base,k)
		base.y -= sin(PI*k)*25
	draw_texture(Art.texture("post_press"),base.round()-Vector2(18,50))


static func draw_keepsake(canvas: CanvasItem, rect: Rect2, stamp_id: String) -> void:
	canvas.draw_texture_rect(Art.texture("post_keepsake"),rect,false)
	var mark := PostRound.MARKS.find(stamp_id)
	if mark<0:
		return
	var at := (rect.position+rect.size*PRINT_AT).round()
	var unit := minf(rect.size.x/192.0,rect.size.y/108.0)
	canvas.draw_circle(at,19*unit,Color("#eed49c"))
	canvas.draw_arc(at,18*unit,0,TAU,32,INK,maxf(1,1.5*unit))
	canvas.draw_arc(at,15.5*unit,-2.8,2.5,24,TAG_INK[mark],maxf(1,unit))
	var span := Vector2.ONE * roundf(22*unit)
	canvas.draw_texture_rect(Art.texture(EMBLEMS[mark]),Rect2((at-0.5*span).round(),span),false)
