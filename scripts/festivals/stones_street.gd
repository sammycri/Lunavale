extends "res://scripts/festivals/paint.gd"
const Picture=preload("res://scripts/festivals/stones_picture.gd")
const PLINTH:=Vector2(926,940)
const CONTACT:=Vector2(926,949)
const BASE:=Rect2(911,929,31,11)


static func floor_stones(canvas:Node2D,event:Dictionary) -> void:
	var base:Vector2=event.game_pos
	sprite(canvas,"stones_paving",base+Vector2(0,21),Color(.87,.86,.84))
	fit(canvas,"stones_paving",PLINTH+Vector2(-3,12),Vector2(76,32),Color(.83,.84,.81))
	fit(canvas,"stones_fern",base+Vector2(-45,-9),Vector2(45,21))
	shade(canvas,PLINTH,Vector2(25,6))
	shade(canvas,base,Vector2(57,6))
	shade(canvas,event.stall_pos,Vector2(36,5))


static func plinth(canvas:CanvasItem, tint:Color, record:Dictionary) -> void:
	sprite(canvas,"stones_pillar",PLINTH,tint)
	if record.has("work"):
		Picture.draw_keepsake(canvas,Rect2(PLINTH-Vector2(16,43),Vector2(32,19)),record.work)


static func decor(canvas:CanvasItem,role:String,at:Vector2,tint:Color,phase:String,
		roof:float,elapsed:float,reduced:bool) -> void:
	if role=="game" and phase=="setup":
		fit(canvas,"stones_wrap",at+Vector2(-27,-32),Vector2(21,15),tint)
	if role=="game" and roof>.94:
		fit(canvas,"stones_lamp",at+Vector2(-51,-21),Vector2(8,15),tint)
	if role=="stall" and not reduced and Game.is_raining():
		drip(canvas,at+Vector2(-34,-34),31,elapsed+.12,tint)

const PINS:=[Vector2(12,7),Vector2(25,10),Vector2(37,13)]
const BELLS:=["stones_hang_0","stones_hang_1","stones_hang_2"]


static func _counter(canvas:CanvasItem, is_open:bool, at:Vector2,tint:Color) -> void:
	# The branch and its pendants have their own pivots. Draw only the
	# body of the counter from the reference still.
	var tex:=Art.texture("stones_market" if is_open else "stones_market_sleep")
	var size:=tex.get_size()
	var h:=44 if is_open else 39
	var pos:=at-Vector2(floorf(size.x*.5),h)
	canvas.draw_texture_rect_region(tex,Rect2(pos,Vector2(size.x,h)),Rect2(0,size.y-h,size.x,h),tint)


static func market(canvas:CanvasItem,at:Vector2,tint:Color,roof:float,elapsed:float,reduced:bool) -> void:
	var origin:=at+Vector2(-31,-81)
	var branch:=Art.texture("stones_branch")
	if branch:canvas.draw_texture(branch,origin,tint)
	if roof>0:
		# Pendulum swings originate at the three knots. A breeze passes
		# from one bell to the next, then the motion dies down.
		var pulse:=fposmod(elapsed,6.8)
		var gust:=exp(-.4*fposmod(pulse+.01,6.8))*smoothstep(.0,.62,pulse)*(1.0-smoothstep(5.7,6.8,pulse))
		for i in 3:
			var tex:=Art.texture(BELLS[i])
			if not tex:continue
			var theta:=0.0
			if not reduced:
				var swing:=.58 if Game.weather_kind()=="wind" else .32
				theta=swing*sin(pulse*5.3-.26*i)*gust+.02*sin(.84*elapsed)
			var lower:=smoothstep(.06+.12*i,.72+.13*i,roof)
			theta+=1.10*(1-lower)
			var col:=tint
			col.a*=smoothstep(.03,.34,lower)
			var pin:Vector2=origin+PINS[i]
			canvas.draw_set_transform(pin,theta)
			canvas.draw_texture(tex,Vector2(-floorf(tex.get_width()*.5),0),col)
			canvas.draw_set_transform(Vector2.ZERO)
	if roof<1.0:_counter(canvas,false,at,tint)
	if roof>0.0:
		var visible:=tint
		visible.a*=smoothstep(.08,.78,roof)
		_counter(canvas,true,at,visible)

