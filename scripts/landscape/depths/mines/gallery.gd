extends RefCounted
## Read the freshly generated north walls as uninterrupted runs. Fill a
## handful of them with structurally mounted lamps and scraps of the
## workings. Nothing occupies a mining cell or participates in simulation.
const Edges:=preload("shoulders.gd")
const F:=preload("fixtures.gd")
var lights:Array[Vector4]
var ribs:=Edges.new()
var beams:Array[Dictionary]
var shapes:Array[Dictionary]
var forbidden:Array[Vector2]
var ascending:Dictionary
var narrow:Dictionary
var strata:String
var epoch:int
var cyan:=false
var rotating:=false

static func north(data:Dictionary)->Array[Rect2i]:
	var runs:Array[Rect2i]
	var tiles:Array=data.tiles
	for y:int in int(data.height):
		var start:=-1
		var high:=false
		for x:int in range(int(data.width)+1):
			var wall:=x<int(data.width) and int(tiles[y][x])==1 and (not y or int(tiles[y-1][x])!=1)
			var tall:=wall and (y<2 or int(tiles[y-2][x])!=1)
			if start>=0 and (not wall or tall!=high):
				runs.append(Rect2i(start*32,y*32-50 if high else y*32-27,(x-start)*32,50 if high else 27))
				start=-1
			if wall and start<0:
				start=x
				high=tall
	runs.sort_custom(func(a:Rect2i,b:Rect2i)->bool:
		if a.size.x!=b.size.x:return a.size.x>b.size.x
		if a.position.y!=b.position.y:return a.position.y<b.position.y
		return a.position.x<b.position.x)
	return runs

func set_lamp(pos:Vector2,cold:bool,strength:=1.0)->void:
	lights.append(Vector4(pos.x,pos.y,0. if cold else strength,strength if cold else 0.))

func available(at:Vector2,gap:float)->bool:
	for p in forbidden:
		if absf(p.y-at.y)<48. and absf(p.x-at.x)<gap+15.:return false
	for v:Dictionary in shapes:
		var p:Vector2=v.foot
		if absf(p.y-at.y)<43. and absf(p.x-at.x)<gap+v.gap:return false
	return true

func mark(label:String,at:Vector2,gap:float,scale:=1.)->bool:
	if not available(at,gap):return false
	shapes.append({"id":label,"foot":at,"scale":scale,"gap":gap})
	return true

static func seed_unit(slot:int,seed_hint:int)->float:
	# No shared random state consumed by visual choices.
	var x:=(int(slot)*48271+(seed_hint&65535)*123457+17)&0x7fffffff
	x^=(x>>16)
	x=(x*2654435761)&0x7fffffff
	return float(x&65535)/65535.

func design(data:Dictionary,marks:Array,id:String,stamp:int)->void:
	lights.clear()
	shapes.clear()
	beams.clear()
	forbidden.clear()
	ascending.clear()
	narrow.clear()
	strata=id
	epoch=stamp
	cyan=strata in ["bedrock","cistern","rootvault"]
	rotating=false
	for marker:Dictionary in marks:
		if marker.get("id","") in ["ascend","descend","core","abyss_end"]:
			var p:Vector2=marker.pos
			var upper:=str(marker.id)=="ascend"
			var scale:=.96
			if upper:
				var tile:=Vector2i(floori(p.x/32),floori(p.y/32))
				if tile.y>=2 and int(data.tiles[tile.y-2][tile.x])==1:scale=.73
				for side:int in [-1,1]:
					if Edges.open(data.tiles,tile.x+side,tile.y-1):
						narrow[p]=true
						break
			forbidden.append(p-Vector2(0.,14. if upper else 4.))
			ascending[p]=scale
			set_lamp(p,upper and cyan,1.10 if upper else .75)
	var walls:=north(data)
	ribs.cast(data,id,stamp)
	var main:=false
	var accent:=false
	var spare:=false
	for k in walls.size():
		var r:Rect2i=walls[k]
		if r.size.y<35:continue
		var unit:=seed_unit(k+43,stamp)
		var foot:=Vector2(r.position.x+r.size.x*(.35+.3*unit),r.end.y)
		if not main and r.size.x>=127 and mark("work_"+id,foot,55.):
			set_lamp(foot+Vector2(26,-8),cyan,.83)
			main=true
			continue
		if not accent and r.size.x>=88 and mark(id,foot-Vector2(0,3),25.):
			accent=true
			rotating=id in ["masonry","cistern","rootvault"]
			if cyan:set_lamp(foot-Vector2(0,10),true,.49)
			continue
		if not spare and r.size.x>=80:
			var extra:=spare_for(id,stamp)
			if mark(extra,foot,25.):
				spare=true
				if extra=="bench":set_lamp(foot,false,.79)
	var hung:=0
	for k in walls.size():
		var rail:Rect2i=walls[k]
		if rail.size.x<64 or hung>=6:continue
		# Individual lanterns near, but not on, the entries. Avoid
		# illuminating every pocket of a procedural map identically.
		var u:=seed_unit(k,stamp)
		var pos:=Vector2(rail.position.x+floorf(rail.size.x*(.20+.56*u)),rail.end.y-4)
		var bright:=false
		for l in lights:
			if pos.distance_squared_to(Vector2(l.x,l.y))<180.*180.:
				bright=true
				break
		if bright:continue
		var cold:=cyan and ((k+int(u*4.))%3)!=0
		if mark("aqua" if cold else "fire",pos,15.,1.13 if rail.size.y==50 else .88):
			set_lamp(pos-Vector2(0,12),cold)
			hung+=1
	var fragments:=0
	for k in walls.size():
		var r:=walls[k]
		var t:=seed_unit(k+73,stamp)
		if r.size.x>=126 and id!="rootvault" and (t>.22 or id=="masonry"):
			fit_frame(r)
		if fragments<13:
			var foot:=Vector2(r.end.x-9.,r.end.y+4.)
			if t<.55:foot.x=r.position.x+11.
			if mark("crumb_"+id,foot,9.,.64+.45*t):fragments+=1

static func spare_for(tag:String,n:int)->String:
	match tag:
		"masonry":return "bench"
		"bedrock":return "glass"
		"fault":return "coil"
		"cistern":return "valve"
		"rootvault":return "roots"
	return "coil" if n%3==1 else "bench"

func fit_frame(rect:Rect2i)->void:
	for p:Vector2 in forbidden:
		if Rect2(rect).grow(6.).has_point(p):return
	var pipes:=strata in ["cistern","bedrock"] or (strata=="masonry" and rect.size.x%3==1)
	var title:="tubes" if pipes else "span"
	if not pipes:
		var scale:=.52 if rect.size.y<34 else .95
		var l:=mark("post",Vector2(rect.position.x+14,rect.end.y),13.,scale)
		var r:=mark("post_r",Vector2(rect.end.x-14,rect.end.y),13.,scale)
		if not (l or r):return
	var y:=int(rect.position.y)+4
	if pipes:y+=7
	elif rect.size.y<=27:return
	beams.append({"id":title,"left":Vector2(rect.position.x+8,y),"w":float(rect.size.x-16)})

func render(canvas:CanvasItem,fixture:F,beat:float,motion:bool)->void:
	ribs.render(canvas,fixture)
	for p:Dictionary in beams:
		fixture.span(canvas,p.id,p.left,p.w,Color(.81,.79,.78))
	for raw:Dictionary in shapes:
		var key:String=raw.id
		var foot:Vector2=raw.foot
		if key=="masonry" and motion:
			var frame:=posmod(int(beat*8.)+int(foot.x)%8,8)
			if frame:key="fan"+str(frame)
		var tint:=Color(.85,.82,.83)
		if key.begins_with("crumb_"):tint=Color(.71,.71,.73)
		if key in ["fire","aqua"]:tint=Color.WHITE
		if key in ["fire","aqua"]:
			var pool:=Color(.43,.94,.95,.21) if key=="aqua" else Color(1.,.68,.22,.21)
			fixture.glow(canvas,foot+Vector2(4,-9),Vector2(105,86),pool)
		fixture.draw(canvas,key,foot,tint,raw.scale)
		if key in ["fire","aqua"]:
			var color:=Color(.66,1.,.88,.31) if key=="aqua" else Color(1.,.79,.43,.38)
			fixture.glow(canvas,foot+Vector2(4,-9),Vector2(36,36),color)
		if key=="cistern":
			var pt:=foot-Vector2(0,5.)
			var p:=fposmod(beat*.68+foot.x*.023,1.)
			var drop:=pt+Vector2(0,p*p*10.)
			canvas.draw_line(drop,drop+Vector2(0,2),Color(.66,.92,.89,.86))
		if key=="rootvault" and motion:
			var life:=fposmod(beat*.35+foot.x*.1,1.)
			var pt:=foot+Vector2(13.+cos(life*PI)*4.,-8.-life*22.)
			canvas.draw_rect(Rect2(pt.round(),Vector2(2,2)),Color(.80,.88,1.,sin(PI*life)*.68))
