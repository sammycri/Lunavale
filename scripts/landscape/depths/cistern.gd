extends RefCounted
## Pump, drain and buoyancy are independent. The ford remains usable
## with the outlet open even after the tide returns (the original puzzle).
const W:=preload("res://scripts/e4_water_shrine.gd")
const Art:=preload("chamber.gd")
const SHELTER:=Vector2(0.,-10.)

static func targets(plan:Dictionary)->Vector4:
	var state:=int(plan.state)
	return Vector4(float(bool(state&W.LOW)),float(bool(state&W.RETURN)),float(bool(state)),float(W.crossing_ready(state)))

static func supports()->Dictionary:
	return {"regua":W.METER+SHELTER,"roda":W.LEVEL+SHELTER,"comporta":W.GATE+SHELTER}

static func paving(on:CanvasItem,art:Art,p:Vector4,_rescued:float,t:float)->void:
	# Connected outflow terminates at the southeast spout on the wall.
	var slot:=W.GATE+SHELTER
	art.runnel(on,[slot,Vector2(slot.x,422),Vector2(610,422),Vector2(610,462)],p.y,t)
	art.stamp(on,"bocal",Vector2(610,471))
	if p.y>0.:
		for x in 5:
			var start:=Vector2(608+x,466)
			var reach:=p.y*(22.+6.*p.x)
			var end:=Vector2(608+x+(x-2)*.54,470.+reach)
			on.draw_line(start,end,Color(.38,.83,.84,.58*p.y),1.5)
			var drop:=fposmod(t*2.7+x*.39,1.)
			on.draw_line(start.lerp(end,drop),start.lerp(end,minf(1.,drop+.18)),Color(.88,1.,.84,.81*p.y))
		var pool:=Vector2(610,470.+p.y*(22.+6.*p.x))
		art.glow(on,pool,Vector2(26,8),Color(.90,.98,.87,.53*p.y))
	var visible:=p.z
	if visible>0.:
		var sill:=W.FORD.end.y+3+(1.-visible)*18.
		var ink:=Color(.70,.80,.93,visible).lerp(Color(1.,1.,1.,visible),p.x)
		art.stamp(on,"vau",Vector2(W.FORD.get_center().x,sill),ink)
	var float_at:=W.FLOAT.get_center()+Vector2(0,21+roundf(21.*(1.-p.w)))
	var soaked:=Color(.48,.70,.82,.33)
	art.stamp(on,"flutuante",float_at,soaked.lerp(Color.WHITE,p.w))
	# Rope tethers meet the copper eyes and the edge at both heights.
	for s:float in [-1.,1.]:
		var start:=W.FLOAT.get_center()+Vector2(s*69.,-5)
		var end:=float_at+Vector2(s*59.,-15.)
		on.draw_line(start,end,Color("604737"),2.)
		on.draw_line(start-Vector2.RIGHT,end-Vector2.RIGHT,Color("caad76"),1.)


static func object(on:CanvasItem,art:Art,obj:Dictionary,p:Vector4)->bool:
	if not obj.has("vault_piece"):return false
	var key:String=obj.vault_piece
	var phase:=p.y if key=="comporta" else p.x
	art.contact(on,obj.pos,23.)
	art.stamp(on,key+str(roundi(phase*8.)),obj.pos)
	return true
