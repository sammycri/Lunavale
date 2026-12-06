extends "res://scripts/landscape/light/field.gd"
## Sunlight takes the shape of the actual glass, with each opening
## projected onto its own floor. The single target is shared with the
## exterior and only repainted when the direction measurably changes.

const Heat:=preload("res://scripts/landscape/rooms/light/heat.gd")
var stoves:Dictionary={}
var hearth_sheets:Dictionary={}
var house:Dictionary
var windows:Array[Dictionary]=[]
var hangers:Array[Dictionary]=[]
const Glass:="res://assets/art/landscape/light/rooms/glass.res"
const Decor:=preload("res://scripts/e4_home_decor.gd")
var panes:Bank
var glass:Texture2D
const Copper:=preload("res://scripts/landscape/rooms/light/copper.gd")
var wick_decor:PackedVector2Array
var base_decor:PackedVector2Array
var use_atlas:=true
var with_atlas:=false
var lamp_power:=0.
var shell:=Rect2()
var repainted:=0
var power_drawn:=-1.
const Family={
	"bento_workshop":1,"davi_workshop":1,"forge_shop":1,"nilo_shop":1,
	"dora_kitchen":1,"rui_depot":1,"joana_post":1,"otavio_station":1,
	"lake_boat_workshop":2,"lake_tavern":2,"iara_shop":2,"lake_sisters_home":2,"lake_house":2,"marsh_house":2,"fisher_house":2,
	"amelia_archive":3,"amelia_home":3,"clovis_workshop":3,"community_school":3,
	"quarry_boarding_house":3,"sora_observatory":3,"mara_workshop":3,"lunavale_post":3,
}
const Scale:=.80
const Wicks=[Vector2(11.5,24),Vector2(11.5,25),Vector2(11.5,25),Vector2(12.,25.)]
static func closest(at:Vector2,floors:Array,on_wall:=true)->Rect2:
	var best:=INF
	var chosen:=Rect2()
	for r:Rect2 in floors:
		var dx:=at.x-clampf(at.x,r.position.x,r.end.x)
		var d:=Vector2(dx,r.position.y-at.y).length_squared()
		if not on_wall and r.has_point(at):return r
		if dx>0.:d+=1000000.
		if on_wall and r.position.y<at.y:d+=2000000.
		if d<best:
			chosen=r
			best=d
	return chosen

func register(world:Node,now:float)->void:
	super(world,now)
	stoves.clear()
	hearth_sheets.clear()
	wick_decor.clear()
	base_decor.clear()
	windows.clear()
	hangers.clear()
	power_drawn=-1.
	glass=null
	house=world.interior_data.get("room_shell",{})
	if house.is_empty():return
	casters.clear()
	barriers.clear()
	footings.clear()
	light.clear()
	lamps.clear()
	var floors:Array=world.interior_data.rooms
	var outline:PackedVector2Array=world.interior_data.outline
	for i in outline.size():
		var a:=outline[i]
		var b:=outline[(i+1)%outline.size()]
		barriers.append(Rect2(a,b-a).abs().grow(1.5))
	shell=house.rect
	if not panes:panes=load(Glass)
	with_atlas=use_atlas and panes!=null
	for i in house.windows.size():
		var key:=str(house.key)+"#"+str(i)
		var r:Rect2=house.windows[i]
		var original:=Rect2(r.position-shell.position,r.size)
		if with_atlas and panes.planes.get(key,Rect2())!=original:
			with_atlas=false
	if with_atlas:glass=panes.glass
	elif not house.windows_path.is_empty():glass=load(house.windows_path)
	for i in house.windows.size():
		var key:=str(house.key)+"#"+str(i)
		var rect:Rect2=house.windows[i]
		var floor_:=closest(rect.get_center(),floors)
		var clip:=Rect2(panes.masks[key]) if with_atlas else Rect2(rect.position-shell.position,rect.size)
		windows.append({"rect":rect,"floor":floor_,"uv":clip})
	for p:Dictionary in world.props:
		if not p.has("asset") or not p.has("pos") or not p.has("size"):continue
		if p.asset=="window" or p.get("ground",false) or p.get("layer","")=="wall":continue
		if str(p.asset).contains("rug") or str(p.asset).contains("mat_"):continue
		var pivot:Vector2=p.pos
		var r:=Rect2(pivot-Vector2(.5,1)*Vector2(p.size),Vector2(p.size))
		var tex:Texture2D
		if p.has("furniture"):
			var frame:Dictionary=p.furniture
			r=frame.rect
			var id:=str(p.get("id",""))
			if Heat.Sources.has(id):stoves[id]=Heat.install(id,r)
			var part:=AtlasTexture.new()
			part.atlas=load(frame.path) as Texture2D
			part.region=frame.source
			tex=part
		elif p.get("player_decor",false):
			var item:=str(p.asset)
			var size:=Vector2(30,38) if item=="copper_lamp" else Vector2(52,32)
			r=Rect2(pivot-Vector2(size.x*.5,size.y-3.),size)
			tex=Decor.Art.texture(item)
		else:
			tex=world.interior_renderer.texture(p.asset)
		if p.get("player_decor",false) and p.asset=="copper_lamp":
			wick_decor.append(Copper.wick(r) if p.has("furniture") else pivot)
			base_decor.append(pivot)
		var wp:Vector2=r.size
		var floor_:=closest(pivot,floors,false)
		if pivot.y<floor_.position.y+2.:continue
		var foot:=Vector2(pivot.x,r.end.y-3.)
		for bounds:Rect2 in p.get("footprints",[]):barriers.append(bounds)
		var size:=Vector2(wp.x*1.12,clampf(wp.y*.25,8,24))
		footings.append(Rect2(foot-size*.5,size))
		if tex:
			casters.append({"texture":tex,"rect":r,"pivot":foot,"stretch":.57,
				"density":.84,"fell":{},"uv":Rect2(),"src":str(p.asset),"joint":Vector2.ZERO})
	for id:String in stoves:
		var hot:Dictionary=stoves[id]
		var box:Rect2=hot.uv
		rooms[id]={"fires":1.}
		local_light(box.get_center()+Vector2(0,7.),Vector2(121.,106.),1.,true)
		light.back().merge({"room":id,"type":"fires"})
		hearth_sheets[Hearth.EMBERS]=world.art.motion_texture(Hearth.EMBERS)
		if hot.vent!=Vector2.ZERO:
			hearth_sheets[Hearth.AIR]=world.art.motion_texture(Hearth.AIR)
	for i in wick_decor.size():
		local_light(base_decor[i],Vector2(99,78),.93,true)
		if wick_decor[i]!=base_decor[i]:
			local_light(wick_decor[i],Vector2(47,42),.68,false)
	for p:Vector2 in house.lamps:
		var type:int=Family.get(region,0)
		var anchor:=p.round()-Vector2(12,5)*Scale
		var wick:Vector2=anchor+Wicks[type]*Scale
		var floor_:=closest(p,floors)
		var foot:=Vector2(p.x,floor_.position.y+14.)
		hangers.append({"at":anchor,"wick":wick,"support":p,"type":type,"base":foot})
		# Soft light on the wall joins a pool below the crook.
		local_light(wick,Vector2(56,52),.79,false)
		local_light(foot,Vector2(139,162),.93,true)
		local_light(foot.lerp(wick,.46),Vector2(64,66),.50,false)
		# Secondary warmth reflected from the nearby floor and timber.
		local_light(foot+Vector2(0,34),Vector2(245,222),.22,false)

func house_lights(minutes:float,weather:String)->bool:
	if house.is_empty():return super(minutes,weather)
	var changed:=false
	for id:String in stoves:
		var hot:Dictionary=stoves[id]
		hot.heat=Heat.strength(hot.type,minutes,weather)
		if absf(rooms[id].fires-hot.heat)>.03:
			rooms[id].fires=hot.heat
			changed=true
	if absf(power_drawn-lamp_power)<.061:return changed
	power_drawn=lamp_power
	return true

func incident(c:Dictionary)->Vector2:
	if house.is_empty():return super(c)
	var d:=Vector2(direction.x*.76,.33)
	if lamp_power>.02:
		var pos:Vector2=c.pivot
		var best:=INF
		var near:=Vector2.ZERO
		for s in hangers:
			var offset:=pos-Vector2(s.wick)
			if offset.length_squared()<best:
				best=offset.length_squared()
				near=offset
		if best<INF:
			d=d.lerp(near.normalized()*Vector2(.48,.41),lamp_power)
	return d*c.stretch

func projection(win:Dictionary)->Transform2D:
	var r:Rect2=win.rect
	var floor_:Rect2=win.floor
	var slide:=direction.x*1.04
	var h:=clampf(r.size.y*.96+19.,32,105)
	var depth:=23.+absf(slide)*66.
	var head:=Vector2(r.position.x+slide*(depth+h),floor_.position.y+depth+h)
	return Transform2D(Vector2(r.size.x,0),-Vector2(slide*h,h),head)

static func corners(rect:Rect2)->PackedVector2Array:
	return PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)])

func draw_openings()->void:
	if house.is_empty():
		super()
		return
	repainted=0
	if not glass:return
	for slot in windows:
		var t:=projection(slot)
		var r:Rect2=slot.rect
		var plane:=t*corners(Rect2(Vector2.ZERO,Vector2.ONE))
		var floor_:Rect2=slot.floor
		var pieces:=Geometry2D.intersect_polygons(plane,corners(floor_))
		# The window acts as a soft broad source even on a cloudy day.
		var indirect:=Vector2(r.get_center().x,r.end.y+32.)
		var reach:=Vector2(r.size.x*.95+22,90)
		draw_texture_rect(radial,Rect2(indirect-reach,2*reach),false,Color(0,0,0,.22))
		for clipped in pieces:
			if clipped.size()<3:continue
			repainted+=1
			var uv:=PackedVector2Array()
			var inv:=t.affine_inverse()
			for point:Vector2 in clipped:
				uv.append((Vector2(slot.uv.position)+(inv*point)*r.size)/glass.get_size())
			draw_colored_polygon(clipped,Color(0,0,0,.94),uv,glass)

