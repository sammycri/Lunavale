extends RefCounted
## Equipment associated with a specific guardian or task. Phase, trajectory
## and landmark positions come directly from the campaign.
const Hardware:=preload("fixtures.gd")
const Blue:=preload("res://scripts/aurora_blue_chamber.gd")
const Arena:=preload("res://scripts/aurora_guardian_arena.gd")
const TYPES:={4:"mill",8:"regulator",12:"taproot"}
const CARDINAL:=[Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]
const BEARING:=["e","se","s","sw","w","nw","n","ne"]
const DIM:=Color(.77,.74,.72,.68)
const LOCK:=Color(.93,.47,.25)
const READY:=Color(1.,.86,.41)
const FLOW:=Color(.53,1.,.95)

static func arena(canvas:CanvasItem,gear:Hardware,gate:Dictionary)->void:
	var key:String=TYPES.get(int(gate.floor),"mill")
	for pos:Vector2i in gate.cells:
		var center:=Vector2(pos)*32.+Vector2(16,16)
		for d:Vector2i in CARDINAL:
			if gate.cells.has(pos+d):continue
			var at:=center+Vector2(d)*13.
			var label:=key+("_v" if d.x else "_h")
			var rect:Rect2=gear.frames[label]
			gear.draw(canvas,label,at+Vector2(0,rect.size.y*.5),DIM)
	var p:Vector2=gate.spawn
	gear.draw(canvas,key,p+Vector2(0,39),Color(.82,.78,.76,.84))
	for sig:Dictionary in gate.get("trail",[]):
		var direction:Vector2=sig.forward
		var cross:=direction.orthogonal()*7.
		gear.draw(canvas,key+"_h",sig.at+cross,Color(.89,.85,.71),.25)
		gear.draw(canvas,key+"_h",sig.at-cross,Color(.89,.85,.71),.25)

static func guides(canvas:CanvasItem,gear:Hardware,marks:Array,kind:Color)->void:
	for guide:Dictionary in marks:
		var direction:Vector2=guide.forward
		var label:String="insignia_"+BEARING[posmod(roundi(direction.angle()/(PI*.25)),8)]
		var trim:Rect2=gear.frames[label]
		var base:Vector2=guide.at
		gear.draw(canvas,label,base+Vector2(0,trim.size.y*.5),kind)

static func cradle(canvas:CanvasItem,gear:Hardware,at:Vector2,unlocked:bool,phase:int,lift:float)->void:
	var foot:=at+Vector2(0,6)
	gear.contact(canvas,foot,55)
	gear.draw(canvas,"shaft",foot)
	if not unlocked:
		gear.draw(canvas,"shutter",at)
		return
	if phase < Blue.Phase.SENT or lift < 1.:
		var sled:=at-Vector2(0,roundf(lift*42.))
		for dx:int in [-13,13]:
			canvas.draw_line(at+Vector2(dx,-47),sled+Vector2(dx,-6),Color("b09c74"),1.)
		gear.draw(canvas,"sled",sled)
		if lift<.78:
			canvas.call("draw_actor","clovis",sled-Vector2(0,4),Vector2.DOWN,0.,false,36.,
				Color(.88,.94,.99,1.-smoothstep(.34,.78,lift)))
	else:
		gear.glow(canvas,at+Vector2(0,-35),Vector2(32,36),Color(FLOW,.32))

static func crank(canvas:CanvasItem,gear:Hardware,at:Vector2,unlocked:bool,phase:int)->void:
	var sent:=phase==Blue.Phase.SENT
	var ready:=unlocked and phase==Blue.Phase.IDENTIFIED
	var c:=FLOW if sent else (READY if ready else LOCK)
	gear.contact(canvas,at,30)
	gear.draw(canvas,"set_lever" if sent else "lever",at)
	var lens:=at+Vector2(3 if sent else -3,-12)
	canvas.draw_rect(Rect2(lens-Vector2.ONE,Vector2(3,4)),c)
	gear.glow(canvas,lens,Vector2(17,22),Color(c,.44))

static func conduits(canvas:CanvasItem,gear:Hardware,layout:Dictionary,mask:int)->void:
	guides(canvas,gear,layout.trail,Color(.68,.91,.91))
	var paths:Array[PackedVector2Array]=[]
	var state:Array[bool]=[]
	for i in layout.stations.size():
		paths.append(layout.stations[i].wire)
		state.append(bool(mask&(1<<i)))
	paths.append(PackedVector2Array([layout.root,layout.stations[0].wire[0]]))
	state.append(mask!=0)
	for pass_id in 2:
		for i in paths.size():
			if state[i]!=bool(pass_id):continue
			var wire:=paths[i]
			for j in range(1,wire.size()):
				var v:=wire[j]-wire[j-1]
				var label:="taproot_v" if absf(v.y)>absf(v.x) else "taproot_h"
				var size:=Vector2(maxf(6.,absf(v.x)),maxf(6.,absf(v.y)))
				var rect:=Rect2((wire[j]+wire[j-1]-size)*.5,size)
				var hue:=Color(.61,.59,.54) if not state[i] else Color(1.,1.3,1.17)
				canvas.draw_texture_rect_region(gear.texture,rect,gear.frames[label],hue)

static func socket(canvas:CanvasItem,gear:Hardware,at:Vector2,index:int,active:bool,unlocked:bool)->void:
	gear.draw(canvas,"splice",at+Vector2(0,12),Color.WHITE if unlocked else Color(.78,.74,.72))
	var c:=FLOW if active else READY if unlocked else Color("e8bb87")
	if active:gear.glow(canvas,at,Vector2(29,21),Color(c,.31))
	canvas.draw_string(ThemeDB.fallback_font,at+Vector2(-13,4),str(index+1),HORIZONTAL_ALIGNMENT_CENTER,26,12,c)

