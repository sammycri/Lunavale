extends "res://scripts/festivals/paint.gd"
const TINT := Color(.92,.94,.96,.90)


static func floor_post(canvas: Node2D, event: Dictionary, letter: Vector2) -> void:
	var stand: Vector2 = event.game_pos
	var market: Vector2 = event.stall_pos
	# A row of paving off the west street steps into the sorting court. The
	# writing place takes the quieter, planted edge across the lane.
	sprite(canvas, "post_cobbles", stand+Vector2(1,38), TINT)
	fit(canvas,"post_cobbles", market+Vector2(-5,23),Vector2(86,58),TINT)
	sprite(canvas,"post_steps",letter+Vector2(-5,-17),TINT)
	sprite(canvas,"post_border", stand+Vector2(-46,-12))
	fit(canvas,"post_border",letter+Vector2(55,7),Vector2(61,24))
	shade(canvas,stand+Vector2(2,-2),Vector2(65,9))
	shade(canvas,market+Vector2(-4,-1),Vector2(37,7))
	shade(canvas,letter+Vector2(2,-3),Vector2(49,8))


static func _span(from: Vector2, to: Vector2, u: float) -> Vector2:
	return (from.lerp(to,u)+Vector2(0,7.0*u*(1.0-u)*4.0)).round()


static func _garland(canvas: CanvasItem, event: Dictionary, time: float, gust: float, tint: Color) -> void:
	var a: Vector2 = event.game_pos + Vector2(55,-91)
	var b: Vector2 = event.stall_pos + Vector2(-33,-69)
	var last := a
	for i: int in range(1,7):
		var p := _span(a,b,float(i)/6)
		canvas.draw_line(last,p,Color("6a432f")*tint,2)
		canvas.draw_line(last-Vector2.DOWN,p-Vector2.DOWN,Color("f5ddab")*tint,1)
		last = p
	for i: int in 3:
		var u := .22 + .29 * i
		var wave := 2.8*sin(time*2.1-float(i)*.74) + sin(time*.75-.4*i)
		cloth(canvas,"post_pennant",_span(a,b,u),Vector2(10,14),wave*gust,tint)


static func _petal(canvas: CanvasItem, at: Vector2, time: float, tint: Color) -> void:
	# A petal loosens from the bouquet at the left post in a passing gust.
	var u := fposmod(time,8.8)/2.5
	if u > 1.0: return
	var p := at+Vector2(-53,-55)+Vector2(18*u+3.0*sin(8*u),54.0*u*u).round()
	var col := Color("f9bc96")*tint
	col.a *= minf(1.0,(1.0-u)*7.0)
	canvas.draw_rect(Rect2(p,Vector2(2,1)),col)
	canvas.draw_rect(Rect2(p+Vector2.ONE,Vector2.ONE),col)


static func decor(canvas: CanvasItem, event: Dictionary, role: String, at: Vector2,
		tint: Color, phase: String, roof: float, elapsed: float, reduced: bool, public_record: Dictionary) -> void:
	var gust := 0.0 if reduced else (1.65 if Game.weather_kind()=="wind" else 1.0)
	if phase == "setup":
		if role == "game":
			sprite(canvas,"post_stock",at+Vector2(-30,-37),tint)
		elif role == "stall":
			sprite(canvas,"post_basket",at+Vector2(10,-34),tint)
	if roof < .80:
		return
	var trim := tint
	trim.a *= smoothstep(.80,1.0,roof)
	if role=="game":
		_garland(canvas,event,elapsed,gust,trim)
		if public_record.get("participated",false):
			fit(canvas,"post_keepsake",at+Vector2(-34,-34),Vector2(21,12),trim)
		if not reduced:
			_petal(canvas,at,elapsed,trim)
			if Game.is_raining():
				drip(canvas,at+Vector2(-62,-75),74,elapsed,trim)
				drip(canvas,at+Vector2(64,-74),74,elapsed+.37,trim)
	elif role=="stall":
		fit(canvas,"post_stock",at+Vector2(29,-2),Vector2(22,18),trim)
		if not reduced and Game.is_raining():
			drip(canvas,at+Vector2(32,-57),52,elapsed+.23,trim)
	elif role=="letter":
		fit(canvas,"post_basket",at+Vector2(-42,1),Vector2(20,15),trim)
