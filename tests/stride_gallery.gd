extends "res://tests/motion_gallery.gd"
## Art-only bench; inherits the production draw_character renderer.
var stride_state := "walk"
var all_directions := false
var film := false

func _draw() -> void:
	draw_rect(Rect2(0,0,1440,1000),Color("14271e"))
	label("LUNAVALE · ciclos e emenda de passada · " + stride_state,Vector2(24,34),24)
	if film:
		for column in range(8):
			var at:=Vector2(95+column*179,240)
			rule(at)
			var state:=stride_state if review_time>=0.5 and review_time<4.0 else "idle"
			var phase:=maxf(0.0,review_time-0.5)*(2.65 if stride_state in ["run","dash"] else 2.333333)
			if state=="dash": phase=fposmod(phase,1.0)
			call("draw_character","hero",at,directions[column],state,phase,112.0)
			call("draw_character","hero",at+Vector2(0,100),directions[column],state,phase,47.0)
			label(captions[column],at+Vector2(-8,135),18)
		label("%.3f s · fonte a 1× e ampliada · idle → ciclos → idle" % review_time,Vector2(24,70),18)
		return
	var rows:=8 if all_directions else 1
	for row in range(rows):
		var direction:=directions[row] if all_directions else Vector2.DOWN
		var y:=155.0+row*116.0
		label(captions[row] if all_directions else "S",Vector2(12,y-42),18)
		for column in range(9):
			var at:=Vector2(106+column*153,y)
			rule(at,95)
			var state: String="idle" if column==0 else stride_state
			var phase:=0.0 if column==0 else (float(column-1)+0.01)/8.0
			call("draw_character","hero",at,direction,state,phase,94.0)
			if row==0: label("idle" if column==0 else str(column-1),at+Vector2(-8,23),15)
