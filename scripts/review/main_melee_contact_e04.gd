extends "res://scripts/review/main_melee_contact_e03.gd"
## Presentation-only successor: native cancellation immediately suppresses hit FX.

func draw_melee_feedback(at: Vector2) -> void:
	if melee_profile.is_empty():
		# Old presentation is kept only for explicitly unsupported pilot scopes.
		if sword_active and attack_timer<0.23 and attack_timer>0.08:
			var center:=sword_facing.angle()
			var sweep:=1.0-attack_timer/0.34
			draw_arc(at,48,center-0.9+sweep,center+0.2+sweep,16,Color(0.97,0.9,0.65,attack_timer*2),3)
		return
	if not sword_active: return # Cancelled/map/title/death actions cannot emit old hit FX.
	var action_elapsed: float=Actions.duration("sword")-attack_timer
	if sword_active and action_elapsed>=0.12 and action_elapsed<0.175:
		var opacity: float=(0.175-action_elapsed)/0.055
		draw_line(at+MeleeContact.A,at+MeleeContact.B,Color(0.97,0.9,0.65,opacity*0.35),6.0)
	for record: Dictionary in melee_records:
		var age: float=elapsed-float(record.created_elapsed)
		if bool(record.admitted) and record.sequence==melee_sequence and age>=0 and age<0.08:
			var point: Vector2=record.point_before_knockback
			draw_circle(point,2.0,Color(1.0,0.94,0.75,(1.0-age/0.08)*0.9))
