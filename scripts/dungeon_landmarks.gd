class_name DungeonLandmarks
extends RefCounted
## Functional wayfinding blockout. Final regional art belongs to BL-010/012.
## The tunnel, sill and closed chain share the world's physical entry anchors.

const Waymark := preload("res://scripts/world_waymark.gd")

static func draw_entry(owner: Node2D, at: Vector2, endless: bool, unlocked: bool) -> void:
	var rock:=Color("68716a") if not endless else Color("536e78")
	var light:=Color("91998a") if not endless else Color("91bac4")
	var dark:=Color("3c4846")
	owner.draw_set_transform(at.round())
	owner.draw_rect(Rect2(-80,-4,160,16),Color(0.1,0.16,0.14,0.22))
	owner.draw_colored_polygon(PackedVector2Array([Vector2(-84,0),Vector2(-84,-42),Vector2(-72,-42),Vector2(-72,-80),Vector2(-52,-80),Vector2(-52,-108),Vector2(-24,-108),Vector2(-24,-120),Vector2(28,-120),Vector2(28,-112),Vector2(56,-112),Vector2(56,-88),Vector2(76,-88),Vector2(76,-52),Vector2(84,-52),Vector2(84,0)]),dark)
	owner.draw_colored_polygon(PackedVector2Array([Vector2(-76,-8),Vector2(-76,-42),Vector2(-64,-42),Vector2(-64,-76),Vector2(-44,-76),Vector2(-44,-100),Vector2(-20,-100),Vector2(-20,-112),Vector2(24,-112),Vector2(24,-104),Vector2(48,-104),Vector2(48,-80),Vector2(68,-80),Vector2(68,-48),Vector2(76,-48),Vector2(76,-8)]),rock)
	for rect: Rect2 in [Rect2(-44,-96,32,12),Rect2(4,-108,20,16),Rect2(36,-76,28,12),Rect2(-68,-52,20,12),Rect2(44,-32,24,12)]: owner.draw_rect(rect,light)
	for rect: Rect2 in [Rect2(-44,-68,32,8),Rect2(20,-96,16,8),Rect2(-76,-24,20,8),Rect2(52,-52,12,8)]: owner.draw_rect(rect,dark)
	# Darkness recedes above a visible timber-framed mouth, not a free-standing arch.
	owner.draw_rect(Rect2(-28,-64,56,64),Color("142322"))
	owner.draw_rect(Rect2(-20,-56,40,48),Color("0c191b"))
	owner.draw_rect(Rect2(-36,-72,72,12),Color("513c2b"))
	owner.draw_rect(Rect2(-36,-68,72,5),Color("bc9257"))
	for x: int in [-36,28]:
		owner.draw_rect(Rect2(x,-64,8,64),Color("785534"))
		owner.draw_rect(Rect2(x+2,-62,2,60),Color("b48a50"))
		for y: int in [-54,-20]: owner.draw_rect(Rect2(x+2,y,3,3),Color("c4bea0"))
	for step: int in range(4):
		var y:=float(-4+step*4)
		owner.draw_rect(Rect2(-24,y,48,4),Color("665b4a").lightened(float(step)*0.08))
		owner.draw_rect(Rect2(-24,y,48,1),Color("b4a680"))
	# Rails lead into the dark mouth and connect the sign to the intended threshold.
	for x: int in [-14,12]: owner.draw_rect(Rect2(x,-32,2,54),Color("a5aaa0"))
	for y: int in range(-28,24,12): owner.draw_rect(Rect2(-20,y,40,3),Color("664d35"))
	for x: int in [-49,43]:
		owner.draw_rect(Rect2(x,-50,6,12),Color("d4a45c") if not endless else Color("8ed6df"))
		owner.draw_rect(Rect2(x+1,-48,4,6),Color("ffdc8c") if not endless else Color("c3f0e9"))
	if not unlocked:
		owner.draw_line(Vector2(-27,-20),Vector2(27,-20),Color("c3c4ab"),3)
		owner.draw_rect(Rect2(-5,-24,10,12),Color("ba9558"))
		owner.draw_rect(Rect2(-2,-23,4,5),Color("3f493e"))
	owner.draw_rect(Rect2(-87,-150,174,24),Color("20352f"))
	owner.draw_rect(Rect2(-86,-149,172,22),Color("665137"),false,1)
	Waymark.draw_inscription(owner, Rect2(at + Vector2(-87, -150), Vector2(174, 24)),
		Vector2(-84, -133), "ABISMO DAS MEMÓRIAS" if endless else "MINA DA AURORA", 168, 12, Color("f3dba2"))
	owner.draw_set_transform(Vector2.ZERO)

static func draw_mine_approach(owner: Node2D) -> void:
	# Follow the last paved branch from the fork to the timber threshold.
	var center := PackedVector2Array([
		Vector2(1184,288), Vector2(1184,300), Vector2(1184,312), Vector2(1184,324),
		Vector2(1184,336), Vector2(1183,348), Vector2(1180,360), Vector2(1174,372),
		Vector2(1164,382), Vector2(1151,389), Vector2(1139,395), Vector2(1127,400),
	])
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in range(center.size()):
		var previous: Vector2 = center[maxi(0,i-1)]
		var following: Vector2 = center[mini(center.size()-1,i+1)]
		var tangent: Vector2 = previous.direction_to(following)
		var across := Vector2(tangent.y,-tangent.x)
		var tie: Vector2 = center[i]
		left.append((tie-across*13.0).round())
		right.append((tie+across*13.0).round())
		if i > 0:
			owner.draw_line((tie-across*20.0).round(),(tie+across*20.0).round(),Color("664d35"),3.0)
	owner.draw_polyline(left,Color("a5aaa0"),2.0)
	owner.draw_polyline(right,Color("a5aaa0"),2.0)

static func draw_sign(owner: Node2D, at: Vector2, label: String) -> void:
	owner.draw_rect(Rect2(at+Vector2(-3,-16),Vector2(6,40)),Color("5d4833"))
	var board := Rect2(at + Vector2(-83, -30), Vector2(166, 27))
	owner.draw_rect(board,Color("243d32"))
	owner.draw_rect(Rect2(at+Vector2(-82,-29),Vector2(164,25)),Color("a48a57"),false,1)
	Waymark.draw_inscription(owner, board, at + Vector2(-78, -11), label, 156, 12, Color("f2db9f"))
