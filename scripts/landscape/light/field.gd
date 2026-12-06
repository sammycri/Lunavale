extends Node2D
## A compact image of the scene in world space, shared by the two lighting
## passes. The three channels store cast shadows, contact and direct light.
## Drawn only when the sun moves by a pixel or the sources/occluders change.
const Bank:=preload("res://scripts/landscape/light/cutouts.gd")
const BANK_FILE:="res://assets/art/landscape/light/cutouts.res"
const Sapling:=preload("res://scripts/landscape/vegetation/timber.gd")
var bank:Bank
var safe:=false
var originals:=0
var original_paths:PackedStringArray
var costs:=PackedInt64Array()
static var fan:=PackedInt32Array()
static var sweep:=PackedVector2Array()
const SECTORS:=44
const Hearth:=preload("res://scripts/landscape/light/hearth.gd")
const Trees := preload("res://scripts/woodland.gd")
const Caves:=preload("res://scripts/landscape/light/caves.gd")
var mineral:=Vector2(-9999,-9999)
const Lamps := preload("res://scripts/landscape/light/lamps.gd")
const Clearings:=preload("res://scripts/landscape/light/clearings.gd")
var region:=""
var winter:=preload("res://scripts/landscape/light/winter_table.gd").new()
var animated_until:=-1.0
var clock:=0.0
var is_falling:=false
const Pigment := preload("res://scripts/landscape/light/field.gdshader")
var casters:Array[Dictionary]
var footings:Array[Rect2]
var light:Array[Dictionary]
var lamps:Array[Dictionary]
var barriers:Array[Rect2]
var rooms:Dictionary={}
var radial:Texture2D
var penumbra:Texture2D
var direction:=Vector2(.55,.31)
var revision:=0

func _init()->void:
	var shader:=ShaderMaterial.new()
	shader.shader=Pigment
	material=shader
	texture_filter=TEXTURE_FILTER_LINEAR
	radial=gradient([0,.18,.38,.67,.85,1.0],[1,.97,.73,.21,.034,0.])
	penumbra=gradient([0,.28,.64,1.],[1,.88,.24,0.])

static func gradient(loc:Array,alpha:Array)->Texture2D:
	var gradient:=Gradient.new()
	gradient.offsets=PackedFloat32Array(loc)
	var colors:=PackedColorArray()
	for v:float in alpha:colors.append(Color(1,1,1,v))
	gradient.colors=colors
	var texture:=GradientTexture2D.new()
	texture.gradient=gradient
	texture.width=64
	texture.height=64
	texture.fill=GradientTexture2D.FILL_RADIAL
	texture.fill_from=Vector2(.5,.5)
	texture.fill_to=Vector2(1,.5)
	return texture

func register(world:Node,now:float)->void:
	var begin:=Time.get_ticks_usec()
	original_paths.clear()
	if fan.is_empty():
		for i in SECTORS:
			sweep.append(Vector2.from_angle(TAU*(i+.5)/SECTORS))
			fan.append_array(PackedInt32Array([0,i+1,(i+1)%SECTORS+1]))
	clock=now
	animated_until=-1
	originals=0
	if bank==null:bank=load(BANK_FILE)
	var game:Node=world.get_tree().root.get_node("Game")
	region=world.region
	var loaded:=Time.get_ticks_usec()
	lamps.clear()
	rooms.clear()
	mineral=Vector2(-9999,-9999)
	light.clear()
	casters.clear()
	footings.clear()
	barriers.clear()
	for raw:Dictionary in world.props:
		if raw.get("ground",false):continue
		if not raw.has("native_visual"):continue
		# Trunks throw long shadows, whereas most of a building's drawn
		# height depicts roof depth. Keep its projected height shallower.
		var rect:=Lamps.rect(raw)
		if rect.size.y<20:continue
		if raw.has("settlement"):rect=raw.settlement.rect
		var source:=str(raw.native_visual.path)
		var texture:Texture2D
		var uv:=Rect2()
		var joint:=Vector2.ZERO
		var tower:bool=raw.has("lantern") or not raw.has("settlement") and (raw.native_visual.has("trunk_native") or "tree" in str(raw.get("visual_id","")))
		var p:Vector2=raw.pos
		var fell:Dictionary={}
		if raw.has("woodland_id"):
			var id:String=raw.woodland_id
			var state:Dictionary=game.woodland_trees.get(id,{})
			if state.get("hp",1)<=0:
				footings.append(Rect2(p-Vector2(11,4),Vector2(22,9)))
				fell=world.woodland_falls.get(id,{})
				var until:float=fell.get("start",-100.)+Trees.FALL_SECONDS+Trees.BREAK_SECONDS
				if now>=until:continue
				joint=raw.native_visual.get("cut",Vector2.ZERO)
				animated_until=maxf(animated_until,until)
			elif Trees.growth(state.get("planted",0),game.day)<1.:
				var shape:=Sapling.young(Trees.growth(state.get("planted",0),game.day))
				rect=Rect2((p-Vector2(shape.pivot)).round(),shape.size)
				source=shape.path
		if bank.outlines.has(source):
			texture=bank.shapes
			uv=bank.outlines[source]
		else:
			texture=world.art.motion_texture(source)
			originals+=1
			if not original_paths.has(source):original_paths.append(source)
		if not texture:continue
		var outer:Rect2
		for r:Rect2 in raw.get("footprints",[]):
			outer = outer.merge(r) if outer.has_area() else r
			if not raw.has("lantern"):
				barriers.append(r)
		if outer.has_area():
			var w:=maxf(outer.size.x,.18*rect.size.x)
			var size:=Vector2(w+18,clampf(w*.60,14.,34.))
			footings.append(Rect2(Vector2(outer.get_center().x,outer.end.y-2)-size*.5,size))
		casters.append({"rect":rect,"pivot":p,"texture":texture,"stretch":1.0 if tower else .65,
			"density":.83 if tower else .78,"fell":fell,"src":source,"uv":uv,"joint":joint})
	var registered:=Time.get_ticks_usec()
	for raw:Dictionary in world.props:
		if raw.has("lantern"):
			var wick:=Lamps.wick(raw)
			var origin:=Vector2(wick.x,raw.pos.y+2.0)
			var radius:Vector2=raw.native_visual.reach
			local_light(origin,radius,.94,true)
			wharf(origin,raw.lantern)
			local_light(wick,Vector2(23,23),1.0,false)
			local_light(wick.lerp(origin,.45),Vector2(32,56),.34,false)
		elif raw.has("settlement"):
			building(raw)
	winter.mount(self,world,game)
	costs=PackedInt64Array([loaded-begin,registered-loaded,Time.get_ticks_usec()-registered])

func wharf(origin:Vector2,place:String)->void:
	var bend:=.32 if place=="marsh" else 0.
	var dock:=Vector2(1182,643) if place=="lake" else Vector2(1131,684)
	if place not in ["lake","marsh"] or dock.distance_to(origin)>13.:return
	# The water renderer handles glints. Restore reflected color under
	# those moving pixels, where a cool sky would otherwise turn them gray.
	var a:=origin+Vector2(27.*bend,27.)
	var b:=origin+Vector2(178.*bend,178.)
	var points:=PackedVector2Array([a-Vector2(16,0),a+Vector2(16,0),b+Vector2(41,0),b-Vector2(41,0)])
	var uv:=PackedVector2Array([Vector2(0,.4),Vector2(1,.4),Vector2(1,1),Vector2(0,1)])
	light.append({"points":points,"uv":uv,"indices":PackedInt32Array([0,1,2,0,2,3]),
		"power":.73,"rect":Rect2(a,b-a),"reflection":true})

func building(raw:Dictionary)->void:
	var house:Dictionary=raw.settlement
	if Caves.PORTAL.has(house.art):
		var entry:Rect2=house.rect
		var p:=entry.position+entry.size*Vector2(.5,.87)
		if house.art=="abyss":mineral=p
		for source in Caves.sources(house):local_light(source,Vector2(29,32),.94,false)
		local_light(p,Vector2(90,83),.82,false)
	if str(house.art)=="well":
		var p:=Lamps.peg(raw)
		local_light(p+Vector2(0,11),Vector2(32,34),.91,false)
		local_light(Vector2(p.x,house.rect.end.y-10),Vector2(91,70),.80,true)
	var y:float=raw.pos.y+3
	for base:Rect2 in raw.get("footprints",[]):y=maxf(y,base.end.y+2)
	var art:=str(house.art)
	rooms[art]={"windows":1.,"fires":1.}
	for key:String in ["windows","fires"]:
		for window:Rect2 in house.get(key,[]):
			var first:=light.size()
			var center:=window.get_center()
			var below:=Vector2(center.x,y+6)
			var w:=window.size.x
			local_light(center,window.size*.95+Vector2(10,10),.93,false)
			local_light(below,Vector2(w+37,w+51),minf(.83,w*.02+.26),true)
			var midway:=center.lerp(below,.55)
			local_light(midway,Vector2(w+13,maxf(8,absf(center.y-y)*.74)),.30,false)
			for i in range(first,light.size()):
				light[i].merge({"room":art,"type":key})

func local_light(source:Vector2,radius:Vector2,power:float,occlude:bool)->void:
	var rect:=Rect2(source-radius,radius*2)
	var blockers:Array[Rect2]
	if occlude:
		for b:Rect2 in barriers:
			if rect.intersects(b) and not b.grow(1).has_point(source):blockers.append(b)
	var data:Dictionary={"center":source,"reach":radius,"rect":rect,"power":power}
	if not blockers.is_empty():
		# Each ray terminates at the first opaque footprint. We cache a fan
		# of explicit triangles, avoiding per-frame collision queries.
		var points:=PackedVector2Array()
		points.resize(SECTORS+1)
		var uv:=PackedVector2Array()
		uv.resize(SECTORS+1)
		points[0]=source
		uv[0]=Vector2(.5,.5)
		for i in SECTORS:
			var delta:Vector2=sweep[i]*radius
			# Half-step samples avoid zero on either axis. One reciprocal
			# serves the entire ray, regardless of the number of blockers.
			var inv:=Vector2.ONE/delta
			var cut:=1.0
			for b in blockers:
				var near:Vector2=(b.position-source)*inv
				var far:Vector2=(b.end-source)*inv
				var lo:=near.min(far)
				var hi:=near.max(far)
				var enter:=maxf(lo.x,lo.y)
				if enter>=0. and enter<cut and enter<=minf(hi.x,hi.y):cut=enter
			points[i+1]=source+delta*cut
			uv[i+1]=Vector2(.5,.5)+sweep[i]*(.5*cut)
		data.merge({"points":points,"uv":uv,"indices":fan})
	light.append(data)
	if occlude:
		data["blockers"]=blockers
		lamps.append(data)

static func blocked_distance(rect:Rect2,start:Vector2,delta:Vector2)->float:
	var enter:=0.0
	var leave:=1.0
	for axis in 2:
		if absf(delta[axis])<.0001:
			if start[axis]<rect.position[axis] or start[axis]>rect.end[axis]:return 1.0
		else:
			var a:float=(rect.position[axis]-start[axis])/delta[axis]
			var b:float=(rect.end[axis]-start[axis])/delta[axis]
			enter=maxf(enter,minf(a,b))
			leave=minf(leave,maxf(a,b))
			if enter>leave:return 1.0
	return enter

func resident_bearing(p:Vector2,night:float,sun:float)->Vector3:
	var slope:=direction*.87
	var best:=0.
	var source:=Vector2.ZERO
	if night>.03:
		for ray in lamps:
			var delta:=p-Vector2(ray.center)
			var radius:=Vector2(ray.reach)
			var arrival:=1.-(delta/radius).length_squared()
			if arrival<=0.:continue
			arrival=arrival*arrival*float(ray.power)*night
			if arrival<=best:continue
			if ray.has("room"):
				arrival*=rooms[ray.room][ray.type]
				if arrival<=best:continue
			for rect:Rect2 in ray.blockers:
				if blocked_distance(rect,ray.center,delta)<.98:
					arrival*=.22
					break
			if arrival>best:
				best=arrival
				source=delta
		if best>0.:
			slope=slope.lerp((source/69.).limit_length(.76),smoothstep(.0,.51,best))
	var value:=clampf(.066+.20*sun+.26*best,.066,.34)
	return Vector3(slope.x,slope.y,value)

func house_lights(clock_minutes:float,condition:String)->bool:
	var changed:=winter.update(clock_minutes)
	for art:String in rooms:
		var warmth:=Hearth.burning(art,clock_minutes,condition)
		var panes:=Hearth.panes(art,clock_minutes)
		var current:Dictionary=rooms[art]
		if absf(warmth-current.fires)>=.023 or absf(panes-current.windows)>=.023:
			current.windows=panes
			current.fires=warmth
			changed=true
	return changed

func advance(now:float)->bool:
	# Paint once more after the last falling frame, to erase its silhouette.
	var pending:=is_falling
	is_falling=now<animated_until
	var changed:=not is_equal_approx(now,clock)
	clock=now
	return changed and (pending or is_falling)

func draw_openings()->void:
	Clearings.apertures(self,region,direction)

func incident(c:Dictionary)->Vector2:
	return direction*c.stretch

func _draw()->void:
	draw_openings()
	for c in casters:
		var p:Vector2=c.pivot
		var r:Rect2=c.rect
		var d:Vector2=incident(c)
		var basis_x:=Vector2(.95,0)
		var basis_y:=-d
		var density:float=c.density
		if not c.fell.is_empty():
			var age:float=clock-float(c.fell.start)
			var t:=clampf(age/Trees.FALL_SECONDS,0.,1.)
			var turn:float=(.18*t if safe else 1.42*t*t-.024*sin(TAU*t))*float(c.fell.side)
			var fragment:=clampf((age-Trees.FALL_SECONDS)/Trees.BREAK_SECONDS,0.,1.)
			if fragment>=1.:continue
			basis_x=Vector2(.95*cos(turn),sin(turn)*.69)
			basis_y=Vector2(-sin(turn),absf(sin(turn))*.10)-d*cos(turn)
			density*=1.-(smoothstep(.5,1.,t) if safe else smoothstep(.04,.8,fragment))
		var joint:Vector2=c.joint
		var origin:=p+Vector2(.95,0)*joint.x-d*joint.y
		draw_set_transform_matrix(Transform2D(basis_x,basis_y,origin))
		var shape:=Rect2(r.position-p-joint,r.size)
		var tile:Rect2=c.uv
		if tile.has_area():
			draw_texture_rect_region(c.texture,shape,tile,Color(.5,0,0,density))
		else:draw_texture_rect(c.texture,shape,false,Color(1,0,0,density))
	draw_set_transform(Vector2.ZERO)
	for rect in footings:draw_texture_rect(penumbra,rect,false,Color(0,1,0,.93))
	for l in light:
		var strength:=float(l.power)
		if l.has("room"):strength*=float(rooms[l.room][l.type])
		elif l.has("winter"):strength*=winter.gain
		var color:=Color(0,0,1,strength)
		if l.has("indices"):
			# Indirect reflection softens the edge behind timber and stone.
			if not l.has("reflection"):
				draw_texture_rect(radial,l.rect,false,Color(0,0,1,color.a*.22))
				color.a*=.78
			RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),l.indices,l.points,
				PackedColorArray([color]),l.uv,PackedInt32Array(),PackedFloat32Array(),radial.get_rid())
		else:draw_texture_rect(radial,l.rect,false,color)
	revision+=1
