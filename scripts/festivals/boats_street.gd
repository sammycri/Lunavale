extends "res://scripts/festivals/paint.gd"
## The shore version of the workshop. A test boat is belayed to the slip.
## Every cycle unreels across the water, rests, then winds back to the
## trestle along a different arc. A finished hull waits on the rail.
const Picture=preload("res://scripts/festivals/boats_picture.gd")
const RAIL := Vector2(1254,584)
const PAINTER := Vector2(1220,568)
const CHEST := Vector2(1216,562)
const CONTACT := Vector2(1202,561)
const RAIL_FOOT:=Rect2(1209,576,14,8)
const START:=Vector2(1300,594)
const TURN:=Vector2(1428,618)
const CYCLE:=20.0


static func floor_boats(canvas:Node2D, event:Dictionary) -> void:
	sprite(canvas,"boats_shingle",RAIL+Vector2(-16,4),Color(.78,.88,.95,.91))
	fit(canvas,"boats_rush",RAIL+Vector2(76,-16),Vector2(52,33))
	fit(canvas,"boats_rush",Vector2(1178,603),Vector2(29,24))
	fit(canvas,"boats_shingle",event.game_pos+Vector2(21,12),Vector2(64,12),Color(.78,.84,.89,.77))
	shade(canvas,event.game_pos+Vector2(3,0),Vector2(57,7))
	shade(canvas,event.stall_pos+Vector2(2,0),Vector2(34,6))
	shade(canvas,RAIL+Vector2(0,-1),Vector2(55,4),.58)


static func decor(canvas: CanvasItem, role:String, at:Vector2, tint:Color, phase:String,
		roof:float, elapsed:float, reduced:bool) -> void:
	if role=="stall":
		if phase=="setup":
			fit(canvas,"boats_piece",at+Vector2(-21,-30),Vector2(12,17),tint)
		return
	if role!="game":return
	sprite(canvas,"boats_cleat",at+Vector2(-55,0),tint)
	if roof<.98:return
	var flutter:=0.0 if reduced else (.09*sin(3.4*elapsed)+.04*sin(7.3*elapsed))
	# The masthead flag is rigid at the hoist and flexible on its free edge.
	var top:=at+Vector2(24,-104)
	var flag:=Art.texture("boats_flag")
	if flag:
		canvas.draw_set_transform_matrix(Transform2D(Vector2(1,flutter),Vector2.DOWN,top))
		canvas.draw_texture_rect(flag,Rect2(0,0,18,8),false,tint)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


static func boat_position(elapsed:float) -> Vector2:
	var t:=fposmod(elapsed,CYCLE)/CYCLE
	var p:=smoothstep(.05,.52,t)-smoothstep(.62,.96,t)
	return START.lerp(TURN,p)+Vector2(0,(15 if t<.58 else 3)*sin(p*PI))


static func _floats(canvas:CanvasItem, t:float, tint:Color) -> void:
	for i:int in 2:
		for j:int in 2:
			var p:=Vector2(1355+i*72,598+i*3+j*43)
			var rise:=roundf(.65*sin(t*2.14-1.2*i-.6*j))
			canvas.draw_line(p+Vector2(-5,1),p+Vector2(3,1),Color(.75,.90,.91,.53)*tint,1)
			fit(canvas,"boats_buoy_0" if j==0 else "boats_buoy_1",p+Vector2(0,rise),Vector2(9,14),tint)


static func _foam(canvas:CanvasItem,t:float,tint:Color) -> void:
	var gleam:=Color(.78,.94,.94,.64)*tint
	var p:=boat_position(t)
	for row:int in 3:
		var old:=boat_position(t-.5-.36*row)
		var diff:=old-p
		if diff.length_squared()<9:continue
		var side:=diff.normalized().orthogonal()*(2.0+float(row)*.9)
		for offset:Vector2 in [side,-side]:
			canvas.draw_line((old+offset).round(),(old+offset+diff.normalized()*(4-row)).round(),gleam)
		gleam.a*=.7


static func _reflections(canvas:CanvasItem,at:Vector2,t:float,col:Color) -> void:
	for y:int in 5:
		var jitter:=roundf(1.5*sin(t*1.75+y))
		var width:=maxi(2,12-2*y)
		var p:=at.round()+Vector2(3+jitter-.5*width,2+y*2).round()
		var hue:=Color("e88e6d") if y==1 else Color("f5dba4")
		hue.a=.48-.057*y
		canvas.draw_rect(Rect2(p,Vector2(width,1)),hue*col)


static func draw_course(canvas:CanvasItem, roof:float, elapsed:float, reduced:bool, record:Dictionary) -> void:
	sprite(canvas,"boats_rail",RAIL)
	if record.get("has_keepsake",false):
		Picture.draw_keepsake(canvas,Rect2(CHEST-Vector2(13,24),Vector2(25,25)),record.get("work",{}))
	if roof<=.0:return
	var tint:=Color.WHITE
	tint.a=smoothstep(.06,.85,roof)
	var time:=CYCLE*.36 if reduced else elapsed
	var p:=boat_position(time)
	_floats(canvas,time,tint)
	# Show the retrieving thread particularly clearly during the return.
	var line:=Color("f6e7c3")*tint
	var ratio:=fposmod(time,CYCLE)/CYCLE
	line.a*=.05+.30*smoothstep(.54,.66,ratio)*(1-smoothstep(.95,1,ratio))
	var start:=RAIL+Vector2(49,0)
	var middle:=start.lerp(p,.49)+Vector2(0,3)
	canvas.draw_line(start,middle,line)
	canvas.draw_line(middle,p,line)
	if not reduced:_foam(canvas,time,tint)
	_reflections(canvas,p,time,tint)
	var bob:=roundf(.62*sin(time*2.2))
	fit(canvas,"boats_keepsake",p+Vector2(0,bob),Vector2(23,24),tint)
