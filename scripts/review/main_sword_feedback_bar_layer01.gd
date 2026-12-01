extends "res://scripts/review/main_sword_feedback_probe02.gd"
## Private same-canvas bar pass after the complete world depth sort.

var foreground_bars: Array[Dictionary] = []

func _draw() -> void:
	foreground_bars.clear()
	super._draw()
	draw_set_transform(Vector2.ZERO)
	for bar: Dictionary in foreground_bars:
		var rect: Rect2 = bar.rect
		draw_rect(rect,Color("223d3e"))
		draw_rect(Rect2(rect.position,Vector2(rect.size.x*float(bar.fraction),rect.size.y)),Color("e39c81"))

func draw_combat_feedback_bar(enemy: Dictionary, frame: String, p: Vector2, time: float, boss: bool) -> void:
	if not _combat_feedback_frame:
		super.draw_combat_feedback_bar(enemy,frame,p,time,boss)
		return
	var preferred := Rect2(p-Vector2(18,81 if boss else 45),Vector2(36,4))
	var target: Rect2 = _feedback_enemy_bounds(frame,p,time,bool(enemy.get("moving",false)),72 if boss else 36)
	var rect: Rect2 = _combat_feedback.place_bar(str(enemy.id),preferred,target,p)
	if rect.has_area():
		var fraction: float = maxf(0,float(enemy.hp)/float(enemy.max_hp))
		foreground_bars.append({"id":str(enemy.id),"rect":rect,"fraction":fraction})
