extends RefCounted
const E:=preload("res://scripts/e4_echo_shrine.gd")
const Art:=preload("chamber.gd")
const SILL:=Vector2(512.,328.)

static func targets(plan:Dictionary)->Vector4:
	var progress:=int(plan.progress)
	return Vector4(float(progress>=1),float(progress>=2),float(progress>=3),float(progress>=3))

static func supports()->Dictionary:
	return {"paper":E.INSCRIPTION-Vector2(0,9),"arch":SILL}

static func paving(on:CanvasItem,art:Art,p:Vector4,_rescued:float,_t:float)->void:
	art.stamp(on,"stairs",E.DOOR.get_center()+Vector2(0,37))
	for k in 3:
		var c:Vector2=E.CONTROLS[k]-Vector2(0,31)
		var socket:=Vector2(491+k*21,329)
		var line:=PackedVector2Array([c,Vector2(c.x,380),Vector2(socket.x,367),socket])
		var response:=p[int(E.ECHO_COUNTS[k])-1]
		on.draw_polyline(line,Color("443446"),6.)
		on.draw_polyline(line,Color("ae8264"),4.)
		on.draw_polyline(line,Color("574962").lerp(Color("ffdcad"),response),2.)
		on.draw_circle(socket,5.,Color("3f3045"))
		on.draw_circle(socket,3.5,Color("a08066"))
		on.draw_circle(socket,2.3,Color("3b3246").lerp(Color("ffedc8"),response))
		if response>0.:art.glow(on,socket,Vector2(17,17),Color(.99,.86,.55,.32*response))

static func object(on:CanvasItem,art:Art,obj:Dictionary,p:Vector4,plan:Dictionary)->bool:
	var key:String=obj.get("vault_piece","")
	var at:Vector2=obj.pos
	if key=="arch":
		# Retract the gate behind the same lintel. Clips progressively
		# from its foot as the leaves slide into the stone housing.
		if p.w<1.:
			var box:Rect2=art.cuts.gate
			var travel:=roundf(p.w*box.size.y)
			var extent:=box.size-Vector2(0,travel)
			on.draw_texture_rect_region(art.sprites,Rect2(at-box.size*Vector2(.5,1.),extent),Rect2(box.position+Vector2(0,travel),extent))
		art.stamp(on,"frame",at)
		return true
	if key=="paper":
		art.contact(on,at,17.)
		art.stamp(on,"page",at)
		return true
	if obj.asset!=E.RESONATOR_ID:return false
	var ix:=E.READER_IDS.find(str(obj.id))
	var reading:=ix>=0
	if not reading:ix=E.CONTROL_IDS.find(str(obj.id))
	if ix<0:return false
	var active:=float(bool(int(plan.read)&(1<<ix))) if reading else p[int(E.ECHO_COUNTS[ix])-1]
	art.contact(on,at,27.)
	var id:=("p" if reading else "s")+str(ix+1)
	art.stamp(on,id+"0",at)
	if active>0.:
		art.stamp(on,id+"1",at,Color(1,1,1,active))
		if not reading:
			art.glow(on,at-Vector2(0,67),Vector2(60,54),Color(1.,.76,.92,.34*active))
	return true

