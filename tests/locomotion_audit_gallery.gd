extends "res://tests/motion_gallery.gd"
## Current hero clips at actual logical scale. No separate large actor draw.
func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("1c3028"))
	label("Lunavale / auditoria de locomoção / 1× lógico",Vector2(20,28),20)
	label("Fases de bancada; o controlador real será revisto após o conjunto ficar pronto.",Vector2(20,52),14)
	var states: Array[String]=["idle","walk","run","dash"]
	for row: int in states.size():
		var requested: String=states[row]
		label(requested,Vector2(12,132+row*110),14)
		for column: int in range(8):
			var at:=Vector2(112+column*114,151+row*110)
			rule(at,68)
			var state:=requested
			var phase:=review_time/2.5
			if requested in ["walk","run"]:
				if review_time<0.6 or review_time>=5.4: state="idle"
				else: phase=(review_time-0.6)*(WALK_SPEED/WALK_CYCLE_DISTANCE if requested=="walk" else RUN_SPEED/RUN_CYCLE_DISTANCE)
			elif requested=="dash":
				var within:=fposmod(review_time,1.5)
				state="dash" if within>=0.6 and within<0.9 else "idle"
				phase=clampf((within-0.6)/0.3,0,1)
			draw_character("hero",at,directions[column],state,phase,47.0)
			if row==0: label(captions[column],Vector2(at.x-8,84),14)
	label("%.3f s · cruz = origem nos pés · entrada/saída do ciclo sem deslocamento do mundo"%review_time,Vector2(20,522),14)

