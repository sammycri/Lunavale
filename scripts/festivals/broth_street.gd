extends "res://scripts/festivals/paint.gd"
const Picture=preload("res://scripts/festivals/broth_picture.gd")
const BENCH:=Vector2(794,676)
const CONTACT:=Vector2(818,684)
const CUP:=Vector2(809,649)
const BASE:=Rect2(769,670,49,6)


static func floor_broth(canvas:Node2D,event:Dictionary) -> void:
	var stove:Vector2=event.game_pos
	fit(canvas,"broth_hearth",stove+Vector2(-3,10),Vector2(131,43),Color(.80,.83,.87))
	sprite(canvas,"broth_logs",stove+Vector2(-55,-8))
	sprite(canvas,"broth_reeds",BENCH+Vector2(50,8))
	shade(canvas,BENCH+Vector2(0,2),Vector2(30,4))
	shade(canvas,stove,Vector2(54,9))
	shade(canvas,event.stall_pos,Vector2(30,6))


static func bench(canvas:CanvasItem,tint:Color, recording:Dictionary) -> void:
	sprite(canvas,"broth_bench",BENCH,tint)
	if recording.has("work"):
		var work:Dictionary=recording.work
		Picture.draw_serving(canvas,CUP+Vector2(0,6),
			{"vessel":0,"level":work.get("level",1),"topping":work.get("topping",0)},.17,tint)


static func decor(canvas:CanvasItem,role:String,at:Vector2,tint:Color,phase:String,
		roof:float,elapsed:float,reduced:bool) -> void:
	if role=="stall":
		if phase=="setup":fit(canvas,"broth_towel",at+Vector2(-13,-15),Vector2(13,12),tint)
		if phase=="open":fit(canvas,"broth_cups",at+Vector2(26,-1),Vector2(17,16),tint)
		return
	if roof>.9 and not reduced:
		Picture.steam(canvas,at+SOUP,elapsed,.89,tint)
		var phase2:=fposmod(elapsed,.93)
		if phase2<.45:
			var bubble:=at+SOUP+Vector2(sin(elapsed)*4,-phase2*2).round()
			canvas.draw_rect(Rect2(bubble,Vector2(2,1)),Color(1,.89,.58,.47)*tint)
		var p:=at+FIRE
		for i in 3:
			var h:=2+roundi(1.5+1.5*sin(6*elapsed+.9*i))
			canvas.draw_rect(Rect2(p+Vector2(2*i-2,-h),Vector2(1,h)),Color(.99,.66,.21,.59)*tint)

const POLE:=Vector2(739,663)
const POLE_BASE:=Rect2(743,658,7,5)
const HOOK:=POLE+Vector2(-8,-59)
const LAMP:=HOOK+Vector2(0,16)
const FIRE:=Vector2(-23,-14)
const SOUP:=Vector2(-23,-54)


static func stove(canvas:CanvasItem,at:Vector2,tint:Color,roof:float) -> void:
	if roof<=0:
		sprite(canvas,"broth_sleep",at,tint)
		return
	var wake:=smoothstep(.00,.18,roof)
	if wake<1:sprite(canvas,"broth_sleep",at,tint)
	var awake:=Color(tint,tint.a*wake)
	sprite(canvas,"broth_open",at,awake)
	# Lift the lid above the rim, then hang it at the end of the board.
	# The connector travels with the lid and settles against the wood.
	var p:=smoothstep(.09,1.0,roof)
	var from:=at+Vector2(-23,-57)
	var to:=at+Vector2(50,-21)
	var pos:=(from.lerp(to,p)-Vector2(0,29*sin(p*PI))).round()
	var size:=Vector2(36,21).lerp(Vector2(29,14),p).round()
	var lid:=Art.texture("broth_lid")
	canvas.draw_set_transform(pos, -smoothstep(.23,1.0,p)*1.45)
	canvas.draw_texture_rect(lid,Rect2((-.5*size).round(),size),false,awake)
	canvas.draw_set_transform(Vector2.ZERO)


static func lantern(canvas:CanvasItem,tint:Color,phase:String,elapsed:float,reduced:bool) -> void:
	sprite(canvas,"broth_hook",POLE,tint)
	if phase=="absent" or phase=="closed": return
	var turn:=0.0 if reduced else .08*sin(elapsed*1.53)+.025*cos(elapsed*2.15)
	var lamp:=Art.texture("broth_lamp")
	if not lamp:return
	canvas.draw_set_transform(HOOK,turn)
	canvas.draw_texture_rect(lamp,Rect2(-7,0,14,23),false,tint)
	canvas.draw_set_transform(Vector2.ZERO)

