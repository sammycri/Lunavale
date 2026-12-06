extends "res://scripts/festivals/craft_surface.gd"
const Picture = preload("res://scripts/festivals/linen_picture.gd")
const Round = preload("res://scripts/festivals/linen_round.gd")
const PAPER := Rect2(248,64,336,168)
const END := Rect2(152,55,336,168)
const GREEN := Color("#53683a")
var round_: Round:
	get: return clock as Round

func tray_center(index:int) -> Vector2:
	return Vector2(62+94*(index%2),100+87*(index/2))

func tray(index:int) -> Rect2:
	return Rect2(tray_center(index)-Vector2(45,33),Vector2(90,77))

func sheet() -> Rect2:
	# Magnify the actual fabric, including the pointer mapping, while a
	# compact touch user chooses one of the nine stitch positions.
	if fitted().size.x < 550 and clock.phase==&"position":
		return Rect2(64,0,512,256)
	return PAPER

func grid_box(ix:int) -> Rect2:
	var s:=sheet()
	var span:=Picture.STEP*s.size/PAPER.size
	return Rect2(Picture.cell_center(s,ix)-span*.5,span)

func hit(ix:int) -> Rect2:
	if clock.phase==&"matrix":
		return tray(ix)
	if clock.phase==&"position":
		return grid_box(ix)
	return Rect2()

func cell_at(p:Vector2) -> int:
	for ix in 9:
		if grid_box(ix).has_point(p):return ix
	return -1

func wants_ambient() -> bool:
	return clock.phase==&"review"

func tray_row(hidden:float) -> void:
	var alpha := Color(1,1,1,1-hidden)
	var paper:=Art.texture("linen_cloth")
	for i in round_.count_leaves():
		var r:=tray(i)
		var at:=tray_center(i)
		draw_rect(Rect2(r.position+Vector2(2,3),r.size),Color(0.15,.07,.015,.27*alpha.a))
		draw_texture_rect_region(paper,r,Rect2(23,11,90,77),alpha)
		draw_rect(r.grow(-3),Color(.35,.26,.13,.3*alpha.a),false,1)
		if dragging!=i:object("linen_leaf_%d"%i,at-Vector2(0,4),alpha)
		text_at(Picture.NAMES[i],Rect2(at.x-42,at.y+18,84,20),13,Color(INK,alpha.a))
		if (clock.phase==&"matrix" and selected==i) or (clock.phase==&"position" and round_.leaf==i):
			select_corners(r.grow(-1))
	if round_.year<2:
		object("linen_dyes",tray_center(3)+Vector2(0,4),alpha,.84)

func _markers(r:Rect2,cell:int) -> void:
	for i in 9:
		var b:=Picture.impression_rect(r,i)
		if i in round_.cells:
			continue
		draw_circle(b.get_center(),1.7,Color(GREEN,.50))
		for d:Vector2 in [Vector2(-1,-1),Vector2(1,1)]:
			var n:=b.get_center()+Vector2(20,19)*d
			draw_line(n,n-Vector2(4,0)*d,Color(GREEN,.38))
			draw_line(n,n-Vector2(0,4)*d,Color(GREEN,.38))
	if cell>=0:
		if cell not in round_.cells and dragging<0:
			paint("linen_leaf_%d"%round_.leaf,Picture.motif_rect(r,cell,round_.leaf),Color(1,1,1,.56))
		select_corners(Picture.impression_rect(r,cell).grow(-1),Color("#ffccb8") if cell in round_.cells else GOLD)

func _roller(p:float,work:Dictionary) -> void:
	# Roll over the exact two occupied rows, with a short turn at the far edge.
	var c:Array=work.get("cells",[1,7])
	if c.size()!=2:return
	var a:=Picture.cell_center(PAPER,c[0]).y
	var b:=Picture.cell_center(PAPER,c[1]).y
	var x:=lerpf(257.0,407.0,smoothstep(0,.4,p)-smoothstep(.53,.97,p))
	var y:=lerpf(a,b,smoothstep(.37,.57,p))
	var reach:=smoothstep(0,.2,p)-smoothstep(.86,1,p)
	var lift:=0.0 if clock.reduced else 26*sin(PI*reach)
	var hand:=Vector2(614,150).lerp(Vector2(458-(x-257),y),reach)
	var angle:=(1-reach)*1.47
	shadow(hand+Vector2(2,8),Vector2(17,6))
	pose(hand-Vector2(0,lift),angle)
	object("linen_press",Vector2.ZERO)
	pose()

func scene() -> void:
	var r:=round_
	var p:=r.progress()
	var ph:=r.phase
	paint("linen_desk",Rect2(Vector2.ZERO,PAGE))
	var hang:=1.0 if ph==&"review" else (smoothstep(0,.75,p) if ph==&"pinning" else 0.0)
	if hang<1 and sheet()==PAPER:tray_row(hang)
	var paper:=Rect2(sheet().position.lerp(END.position,hang).round(),sheet().size)
	var page_mount:=mount
	if hang>0:
		draw_line(Vector2(0,40),Vector2(320,60),Color(INK,hang),3)
		draw_line(Vector2(320,60),Vector2(640,40),Color(INK,hang),3)
		var sway:=0.0 if r.reduced else .018*hang*sin(age*2.15)
		page_mount=mount*Picture.breeze(paper.position,paper.size.x,0,sway)*Transform2D(0,-paper.position)
	var fold:=1.0
	var raw:=ph in [&"matrix",&"position",&"laying",&"ready",&"fold",&"rolling"]
	var work:=r.sample() if ph in [&"welcome",&"demo"] else r.work()
	var roll:=-1.0
	match ph:
		&"demo":
			raw=p<.61
			fold=1-2*smoothstep(.17,.34,p)+2*smoothstep(.62,.89,p)
			if p>.33 and p<.62:roll=(p-.33)/.29
		&"fold":fold=1.0-2.0*smoothstep(0,1,p)
		&"rolling":
			fold=-1.0
			roll=p
		&"closed":fold=-1.0
		&"opening":fold=2.0*smoothstep(0,1,p)-1.0
	if r.reduced:fold=signf(fold)
	shadow(paper.position+Vector2(86+80*maxf(fold,0),165),Vector2(78+83*maxf(fold,0),4))
	Picture.draw_cloth(self,paper,{} if raw else work,maxf(fold,0),Color.WHITE,page_mount)
	pose()
	if raw:
		for i:int in work.cells.size():
			var center:=Picture.cell_center(paper,work.cells[i])
			if ph==&"laying" and not r.carried and not r.reduced and i==work.cells.size()-1:
				center=tray_center(work.motifs[i]).lerp(center,smoothstep(0,1,p))-Vector2(0,38*sin(PI*p))
			object("linen_leaf_%d"%work.motifs[i],center,Color.WHITE,paper.size.x/PAPER.size.x)
	if fold<0:
		var horizontal:=Vector2(sin(fold*PI*.5),.10*sin(fold*PI))
		draw_set_transform_matrix(mount*Transform2D(horizontal,Vector2.DOWN,paper.position+Vector2(168,0)))
		draw_texture_rect_region(Art.texture("linen_cloth"),Rect2(0,0,168,168),Rect2(168,0,168,168),Color.WHITE.darkened(.16*(1+fold)))
		pose()
	if ph==&"position" or dragging>=0:
		_markers(paper,cell_at(pointer) if dragging>=0 else selected)
	if dragging>=0:
		object("linen_leaf_%d"%dragging,pointer)
	if roll>=0:
		_roller(.48 if r.reduced else roll,work)
	elif hang<1:
		pose(Vector2(614,150),1.47)
		object("linen_press",Vector2.ZERO,Color(1,1,1,1-hang))
		pose()
	if hang>=.95:
		for i in 2:
			var pin:=smoothstep(.69+i*.14,.83+i*.14,p) if ph==&"pinning" else 1.0
			if pin>0:
				object("linen_pin",paper.position+Vector2(24+i*288,3-(1-pin)*26),Color(1,1,1,pin))
