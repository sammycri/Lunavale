extends RefCounted
const L:=preload("res://scripts/e4_leaves_shrine.gd")
const Art:=preload("chamber.gd")

static func targets(plan:Dictionary)->Vector4:
	var state:=int(plan.state)
	return Vector4(float(bool(state&1)),float(bool(state&2)),float(bool(state&4)),float(bool(state&L.LIGHT)))

static func supports()->Dictionary:
	var pieces:={"paper":L.NOTES_POS-Vector2(0,7)}
	for i in L.CONTROL_POINTS.size():
		pieces["valve"+str(i)]=L.CONTROL_POINTS[i]-Vector2(0,7)
	for n:int in [1,2]:
		var box:Rect2=L.GARDEN_BEDS[n-1]
		pieces["bed"+str(n)]=Vector2(box.get_center().x,box.end.y)
	return pieces

static func paving(on:CanvasItem,art:Art,p:Vector4,_rescued:float,t:float)->void:
	var spill:=Vector2(237,525)
	art.runnel(on,[Vector2(343,472),Vector2(spill.x,472),spill],p.x*(1.-p.y),t)
	art.stamp(on,"dreno",spill+Vector2(0,7))
	spill=Vector2(796,417)
	art.runnel(on,[Vector2(681,472),Vector2(681,417),spill],p.x*(1.-p.z),t)
	art.stamp(on,"dreno",spill+Vector2(0,7))
	# Every channel has visible fittings at both ends. Switching one
	# branch never makes its opposite bed appear watered.
	art.runnel(on,[Vector2(512,593),Vector2(512,541)],p.x,t)
	for i:int in [1,2]:
		var valve:Vector2=L.CONTROL_POINTS[i]
		var bed:Rect2=L.GARDEN_BEDS[i-1]
		var feed:=p.x*p[i]
		var end:=bed.get_center()
		art.runnel(on,[Vector2(512,541),Vector2(valve.x,541),valve-Vector2(0,8)],p.x,t)
		art.runnel(on,[valve-Vector2(0,8),Vector2(valve.x,end.y),end],feed,t)
		# Branches converge into paired channels at the root.
		var offset:=494. if i==1 else 530.
		art.runnel(on,[valve-Vector2(0,11),Vector2(offset,valve.y-11),Vector2(offset,350)],feed,t)
	var length:=roundf(6.+31.*(p.x*p.y*p.z*p.w))
	var top:=L.BRIDGE.position-Vector2(2,5)
	var base:Rect2=art.cuts.root
	on.draw_texture_rect_region(art.sprites,Rect2(top,Vector2(68,length)),Rect2(base.position,Vector2(68,length)))
	var cut:=Vector2(0,74.-length)
	on.draw_texture_rect_region(art.sprites,Rect2(top+cut,Vector2(68,length)),Rect2(base.position+cut,Vector2(68,length)))


static func object(on:CanvasItem,art:Art,obj:Dictionary,p:Vector4)->bool:
	if not obj.has("vault_piece"):return false
	var key:String=obj.vault_piece
	var at:Vector2=obj.pos
	art.contact(on,at,22.)
	match key:
		"paper":art.stamp(on,"page",at)
		"valve3":
			art.stamp(on,"shade",at)
			if p.w>0.:
				art.stamp(on,"sun",at,Color(1.,1.,1.,p.w))
				art.glow(on,at-Vector2(0,36),Vector2(70,67),Color(1.,.96,.68,.60*p.w))
		"bed1","bed2":
			art.stamp(on,"sprout",at)
			var bloom:=p.x*p[int(key.right(1))]
			if bloom>0.:art.stamp(on,"grown",at,Color(1.,1.,1.,bloom))
		_:
			var open:=p[int(key.right(1))]
			art.stamp(on,"tap" if open>=.5 else "tap_off",at)
	return true
