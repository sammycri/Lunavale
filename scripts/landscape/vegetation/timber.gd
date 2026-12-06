extends RefCounted
const Timber:=preload("res://scripts/woodland.gd")
const Flora:=preload("res://scripts/landscape/vegetation/flora.gd")
const TIP := Vector2(4,2)
const RING := Color("dca36e")
const BARK := Color("654038")


static func young(progress:float)->Dictionary:
	var key:="sprout" if progress<.29 else ("sapling" if progress<.63 else "youth")
	return Flora.model(key)


static func mark(canvas:CanvasItem,spec:Dictionary,foot:Vector2,hp:int,tint:Color)->void:
	if hp==Timber.HIT_POINTS:return
	var pivot:Vector2=(foot+spec.cut).round()
	var gap:=clampf(float(spec.cut_width),5,18)
	var length:=roundf(gap*(.5 if hp==2 else .85))
	var start:=pivot-Vector2(roundf(gap*.45),0)
	canvas.draw_line(start+Vector2(1,-1),start+Vector2(length,1),Color("4b3632")*tint,3.0)
	canvas.draw_line(start,start+Vector2(length-1,1),Color("f1ba76")*tint,1.5)


static func fall(canvas:CanvasItem,spec:Dictionary,image:Texture2D,foot:Vector2,age:float,side:float,tint:Color,season:int,reduced:bool)->void:
	var prep:=clampf(age/Timber.FALL_SECONDS,0.0,1.0)
	var crack:=clampf((age-Timber.FALL_SECONDS)/Timber.BREAK_SECONDS,0.0,1.0)
	var angle:=side*(1.42*prep*prep-.024*sin(prep*PI*2.0))
	var pivot:Vector2=foot+spec.cut
	pivot+=Vector2(side*crack*8, -sin(crack*PI)*2.0)
	if reduced:
		angle=side*.18*prep
		tint.a*=1-smoothstep(.5,1.0,prep)
	else:
		tint.a*=1-smoothstep(.04,.8,crack)
	var cut:Vector2=spec.pivot+spec.cut
	var size:=Vector2(float(spec.size.x),cut.y)
	var native:=Vector2(image.get_width(),int(spec.notch_native[1]))
	canvas.draw_set_transform(pivot,angle)
	canvas.draw_texture_rect_region(image,Rect2(-cut,size),Rect2(Vector2.ZERO,native),tint)
	canvas.draw_set_transform(Vector2.ZERO)
	if reduced or crack<=0:return
	_splinters(canvas,pivot,side,crack)
	_leaves(canvas,pivot,side,cut.y,crack,season)


static func _splinters(canvas:CanvasItem,center:Vector2,side:float,t:float)->void:
	var alpha:=1-smoothstep(.6,1.0,t)
	for n:int in 8:
		var drift:=float(n*5+6)
		var at:=center+Vector2(side*(n*6+drift*t),-drift*.5*sin(PI*t)+n%3*4+t*10)
		canvas.draw_set_transform(at.round(),side*(.07+(n%3)*.33+t*.31))
		var size:=Vector2(4+n%4,2+n%2)
		canvas.draw_rect(Rect2(Vector2.ZERO,size),Color(BARK,alpha))
		canvas.draw_rect(Rect2(Vector2.ONE,Vector2(size.x-1,1)),Color(RING,alpha))
	canvas.draw_set_transform(Vector2.ZERO)


static func _leaves(canvas:CanvasItem,at:Vector2,side:float,height:float,t:float,season:int)->void:
	var bright:Color=[Color("bdcb64"),Color("9ab85a"),Color("edbf51"),Color("e7e5eb")][season]
	var dark:Color=[Color("436246"),Color("38694a"),Color("a76437"),Color("7a8daa")][season]
	var alpha:=1-smoothstep(.56,1.0,t)
	for n:int in 17:
		var k:=float(n*7%17)/16.0
		var x:=height*(.48+.50*k)+(k-.25)*t*32
		var y:=float(n%5)*4-14-sin(t*PI)*(9+24*k)+t*12
		var pt:=(at+Vector2(side*x,y)).round()
		canvas.draw_rect(Rect2(pt,TIP),Color(dark,alpha))
		canvas.draw_rect(Rect2(pt+Vector2((n%3),-1),Vector2(2,2)),Color(bright,alpha))

