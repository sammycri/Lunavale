extends RefCounted
## Player and NPCs use the same threshold. Depth/passage checks live in the
## world. The animation consumes confirmed approach and departure only.
const Art:=preload("res://scripts/landscape/settlement/threshold/library.gd")
const REACH:=54.0
const RELEASE:=59.0
const ENTER:=.178
const LEAVE:=.23
const GRACE:=.11
var zone:=""
var generation:=-1
var gates:Dictionary
var slots:Dictionary
var requested:Dictionary
var last_foot:=Vector2.INF
var surface:Texture2D

func _prepare(scene:Node,epoch:int)->void:
	var previous:=zone
	zone=scene.world.region
	generation=epoch
	gates.clear()
	slots.clear()
	last_foot=Vector2.INF
	for prop:Dictionary in scene.world.props:
		if not prop.has("door_sill") or not prop.has("settlement"):continue
		var name_:String=prop.settlement.art
		if not Art.VIEWS.has(name_):continue
		var place:Vector2=prop.door_sill
		var limit:=clampf(float(Art.VIEWS[name_][0][2])*.5+3,16.,32.)
		var slot:={"pivot":place,"angle":0.,"hold":0.,"approached":false,"portal":{},"name":name_,"limit":limit}
		slots[name_]=slot
		_attach(scene,slot)
		if not previous.is_empty() and previous!=zone and slot.portal.get("target","")==previous and place.distance_to(scene.hero)<RELEASE:
			slot.angle=1.
			slot.hold=GRACE

func _attach(scene:Node,slot:Dictionary)->void:
	for gate:Dictionary in scene.world.portals:
		if not (gate.trigger as Rect2).has_point(slot.pivot):continue
		slot.portal=gate
		gates[gate.target]=slot
		break

func _citizens(states:Dictionary)->void:
	requested.clear()
	for id:String in states:
		var walker:Dictionary=states[id]
		if not walker.get("moving",false):continue
		var gate:Dictionary=walker.get("crossing",{})
		if not gate.has("trigger"):continue
		var room:String=walker.get("area","")
		var dest:String=gate.get("target","")
		var key:=room if dest==zone else dest if room==zone else ""
		if not gates.has(key):continue
		var path:PackedVector2Array=walker.get("route",PackedVector2Array())
		if path.is_empty() or path.size()>2:continue
		var target:=path[path.size()-1]
		if not (gate.trigger as Rect2).has_point(target):continue
		if target.distance_squared_to(walker.pos)<33.*33.:
			requested[gates[key].name]=true

func tick(scene:Node, dt:float, reduced:bool)->void:
	var stamp:Variant=scene.world.get("lighting_generation")
	if stamp==null:return
	var revision:=int(stamp)
	if scene.world.region!=zone or revision!=generation:
		_prepare(scene,revision)
	if slots.is_empty():return
	var foot:Vector2=scene.hero
	var motion:=foot-last_foot if last_foot.is_finite() else Vector2.ZERO
	if motion.length_squared()>1600:motion=Vector2.ZERO
	last_foot=foot
	_citizens(scene.npc_states)
	for scope:String in slots:
		var slot:Dictionary=slots[scope]
		var offset:Vector2=foot-slot.pivot
		var aligned:=absf(offset.x)<=float(slot.limit)
		var approaching:=aligned and offset.y<=REACH and offset.y>=0 and motion.y < -0.01
		if approaching:slot.approached=true
		if motion.y>.01 or not aligned:slot.approached=false
		var waiting:=bool(slot.approached) and aligned and float(slot.angle)>0 and offset.y<=39. and offset.y>=-1. and absf(motion.y)<=.02
		# When approaching east or west, only react in the threshold lane.
		var side:=absf(offset.x)<float(slot.limit)+19 and motion.x*offset.x<0 and absf(offset.y)<7.
		var demand:=approaching or waiting or side or requested.has(scope)
		if not demand and float(slot.angle)<=0:continue
		if slot.portal.is_empty():_attach(scene,slot)
		if slot.portal.is_empty() or not scene.dungeon_gate_reason(slot.portal).is_empty():
			slot.angle=0.
			slot.hold=0.
			continue
		slot.hold=GRACE if demand else maxf(0.,float(slot.hold)-dt)
		var open:=float(slot.hold)>0
		var goal:=1. if open else 0.
		slot.angle=goal if reduced else move_toward(slot.angle,goal,dt/(ENTER if open else LEAVE))

func draw(owner:CanvasItem,prop:Dictionary)->void:
	if not prop.has("door_sill") or not prop.has("settlement") or slots.is_empty():return
	var name_:String=prop.settlement.art
	if not slots.has(name_):return
	var frac:=float(slots[name_].angle)
	if frac<.05:return
	if not surface:surface=load(Art.PATH) as Texture2D
	var profile:Array=Art.VIEWS[name_]
	var slice:Array=profile[0]
	var leaves:Array=profile[1]
	var idx:=clampi(roundi(frac*leaves.size())-1,0,leaves.size()-1)
	var sample:Array=leaves[idx]
	var dims:=Vector2(slice[2],slice[3])
	var dst:=Rect2(prop.settlement.rect.position+Vector2(slice[0],slice[1]),dims)
	var uv:=Rect2(Vector2(sample[0],sample[1]),dims)
	owner.draw_texture_rect_region(surface,dst,uv,Color(Color.WHITE,prop.get("occlusion_alpha",1.)))
