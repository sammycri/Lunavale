extends RefCounted
## Four existing activities. The original receipts and seasonal flags remain
## the only source of truth. Gesture records below belong to one scene visit.
const Fair = preload("res://scripts/e3_return_fair.gd")
const Seasons = preload("res://scripts/e3_seasonal_festivals.gd")
const Paint = preload("res://scripts/festivals/paint.gd")
const Art = preload("res://scripts/festivals/illustrations.gd")
const IDS := [Fair.ID, Seasons.LIGHTS, Seasons.VIGIL, Seasons.ROOTS]
const TABLES := ["old_market","old_lighter","old_desk","old_greenhouse"]
const MARKS := ["old_stand","old_lamp","old_rushes","old_soil"]
const FRUIT := ["old_turnips","old_carrots","old_berries"]
const BUGS := ["old_firefly","old_beetle","old_dragonfly"]
const TREES := ["old_jade","old_russet","old_silver"]
const SIGNS := ["old_sign_fair","old_sign_lights","old_sign_vigil","old_sign_roots"]
const ROADS := [
	[Vector2(211,532)],
	[Vector2(183,556),Vector2(810,600)],
	[Vector2(190,535),Vector2(818,570)],
	[Vector2(211,532)],
]
const FAIR:=0
const LIGHTS:=1
const VIGIL:=2
const ROOTS:=3
const TRANSPORT := 0.41
const FEET := -1
const ROAD := -2
const PENNANT := -3
var _event: Dictionary
var _kind := -1
var _items: Array[Dictionary] = []
var _day := -1
var _held := -1
var _mask := 0
var _enrolled := false
var _clock := 0.0
var _reduced := false
var _carrying := -1
var _action := ""
var _start := -10.0
var _origin := Vector2.ZERO
var _players: Array[Vector2] = []
static var _light: GradientTexture2D

func gesture(scene: Node, name: String, index: int) -> void:
	var event: Dictionary=scene._local_festival()
	if _day!=Game.day or event.get("id")!=_event.get("id"):_layout(event,Game.day)
	_action=name
	_carrying=index
	_start=scene.elapsed
	var pose:Dictionary=scene.held_hand_pose(scene.hero,scene.motion_snapshot())
	_origin=pose.position

func elapsed_action(scene: Node) -> float:
	return float(scene.elapsed)-_start if not _reduced else 100.0

func _transport(scene: Node) -> float:
	return smoothstep(0,TRANSPORT,elapsed_action(scene))

static func _arc(a: Vector2,b: Vector2,t: float,amount: float) -> Vector2:
	return a.lerp(b,t)-Vector2(0,roundf(4*t*(1-t)*amount))

static func glow(canvas: CanvasItem, at: Vector2, extent: Vector2, alpha: float) -> void:
	if not _light:
		var grad:=Gradient.new()
		grad.offsets=PackedFloat32Array([0,.34,.68,1])
		grad.colors=PackedColorArray([Color("fff59b"),Color("ffd66a92"),Color("ffaa6329"),Color("ffb76800")])
		_light=GradientTexture2D.new()
		_light.gradient=grad
		_light.fill=GradientTexture2D.FILL_RADIAL
		_light.fill_from=Vector2(.5,.5)
		_light.fill_to=Vector2(1,.5)
		_light.width=64
		_light.height=64
	canvas.draw_texture_rect(_light,Rect2((at-extent*.5).round(),extent),false,Color(1,1,1,alpha))

func _part(pos: Vector2, slot: int, key: String, width: int) -> void:
	var size:=Art.natural_rect(key,pos).size
	if width>0 and size.x>0: size=(size*float(width)/size.x).round()
	_items.append({"tradition":slot,"pos":pos,"native_visual":true,"key":key,
		"rect":Rect2((pos-Vector2(floorf(size.x*.5),size.y)).round(),size)})

func _layout(event: Dictionary,day: int) -> void:
	_items.clear()
	_action=""
	_start=-10.0
	_day=day
	_event=event
	_kind=IDS.find(event.get("id",""))
	if _kind<0:return
	for pos:Vector2 in ROADS[_kind]:
		_part(pos,ROAD,SIGNS[_kind],40)
	var stations:Array=[]
	var site_pos:=Vector2.ZERO
	if _kind==FAIR:
		site_pos=Fair.BOARD
		for item:Dictionary in Fair.GOODS:stations.append(item.at)
		_part(site_pos+Vector2(-73,1),PENNANT,"old_banner",0)
	else:
		var site:Dictionary=Seasons.SITES[event.id]
		site_pos=site.board
		stations=site.stations
	match _kind:
		FAIR:site_pos+=Vector2(2,-12)
		ROOTS:site_pos+=Vector2(-22,-11)
		LIGHTS:site_pos+=Vector2(-8,-12)
		VIGIL:site_pos+=Vector2(4,-9)
	_part(site_pos,FEET,TABLES[_kind],89 if _kind==ROOTS else 0)
	for i in stations.size():
		var at: Vector2=stations[i]
		match _kind:
			FAIR:
				at+=Vector2(-11 if i==2 else 0,-12)
			ROOTS:
				at+=Vector2(-8 if i==1 else 0,-10)
			VIGIL:
				at.y=676
				at.x+=-10 if i==0 else 11
			LIGHTS:
				at.y=643
				if i==1:at.x=1176
		_part(at,i,MARKS[_kind],54 if _kind==ROOTS else 0)

func pointer(event:Dictionary, hit:Dictionary, point:Vector2)->bool:
	if hit.is_empty() or not point.is_finite():return false
	if _day!=Game.day or event.get("id")!=_event.get("id"):_layout(event,Game.day)
	var probe:=Rect2(point-Vector2(3,3),Vector2(7,7))
	for part in _items:
		if part.tradition!=hit.index:continue
		if Art.touches(part.key,part.rect,probe):return true
		if hit.index>=0:
			return Rect2(Vector2(hit.pos)-Vector2(11,9),Vector2(22,16)).intersects(probe)
	return false

func prepare(scene: Node, event: Dictionary, ordered: Array) -> void:
	if event.is_empty():
		if _kind>=0:_layout(event,Game.day)
		return
	if _day != Game.day or event.id != _event.get("id"):
		_layout(event,Game.day)
	if _kind<0:return
	_reduced=scene.preferences.values.reduced_effects
	_clock=0.0 if _reduced else floorf(float(scene.elapsed)*12.0)/12.0
	_mask=Fair.displayed(Game) if _kind==FAIR else Seasons.progress(Game,event.id)
	_held=Fair.carried(Game) if _kind==FAIR else -1
	_enrolled=_held>=0 if _kind==FAIR else Seasons.enrolled(Game,event.id)
	var view:Rect2=(scene.get_global_transform_with_canvas().affine_inverse()*scene.get_viewport_rect()).grow(32)
	_players.clear()
	_players.append(scene.hero)
	for npc:Dictionary in scene.available_npcs():
		var pos:Vector2=scene.npc_position(npc)
		if view.has_point(pos): _players.append(pos)
	for part in _items:
		var r:Rect2=part.rect
		if not view.intersects(r):continue
		ordered.append(part)
		Paint.shade(scene,part.pos,Vector2(r.size.x*.46,5))
		if _kind==VIGIL and int(part.tradition)>=0:
			var index:=int(part.tradition)
			var foot:Vector2=Seasons.SITES[Seasons.VIGIL].stations[index]
			# The wooden survey plaque lies on the boards at the unchanged
			# foot contact, across from the reeds where its insect appears.
			scene.draw_rect(Rect2(foot-Vector2(11,7),Vector2(22,15)),Color("483633"))
			scene.draw_rect(Rect2(foot-Vector2(10,7),Vector2(20,12)),Color("e3c78e"))
			Paint.fit(scene,BUGS[index],foot+Vector2(0,4),Vector2(15,10))
	if _kind==LIGHTS and view.intersects(Seasons.LIGHTS_SHORE.grow(192)) and _enrolled:
		_reflection(scene)

func _reflection(scene: Node) -> void:
	var on:=elapsed_action(scene) if _action=="light" else 2.0
	var dim:=smoothstep(.35,.78,on)
	if dim<=0:return
	# Staggered bands stay within the original valid casting water. A warm
	# patch crosses the exact line used by the borrowed rod at the pier tip.
	glow(scene, Vector2(1328,672),Vector2(98,66),.44*dim)
	for i in range(26):
		var x:=1310.0+float(i*17%35)+roundf(4*sin(_clock*1.7+i*.61))
		var y:=641.0+float(i*11%56)
		var a:=dim*(.55+.19*sin(_clock*1.9+i*.9))
		var col:=Color("ffd78a") if i%3 else Color("fff1b9")
		scene.draw_rect(Rect2(x,y,6+(i*7%12), 2 if i%4 else 1),Color(col,a))
	for pos: Vector2 in Seasons.SITES[Seasons.LIGHTS].stations:
		glow(scene,pos+Vector2(8,1),Vector2(69,28),.49*dim)

func draw(scene: Node,part: Dictionary) -> void:
	var at:Vector2=part.pos
	var key:String=part.key
	var idx:int=part.tradition
	var bounds:Rect2=part.rect
	var tint:=Color.WHITE
	for p:Vector2 in _players:
		if p.y<at.y and Art.touches(key,bounds,Rect2(p+Vector2(-9,-42),Vector2(18,35))):
			tint.a=.43
			break
	var obs: Dictionary=scene._festival_observation
	var primed: bool=idx>=0 and int(obs.get("index",-1))==idx and not obs.is_empty()
	var done:=idx>=0 and (_mask&(1<<idx))!=0
	var lit:=0.0
	if _kind==LIGHTS:
		lit=1 if _enrolled else 0
		if _action=="light":
			lit*=smoothstep(.14*maxi(idx,0),.14*maxi(idx,0)+.16,elapsed_action(scene))
	if idx==ROAD:
		Paint.fit(scene,key,at,bounds.size,tint)
		if scene.hero.distance_to(at)<136:
			Fair._label(scene,ThemeDB.fallback_font,Vector2(at.x-95,bounds.position.y-5),str(_event.name),190,13,scene.hero)
		return
	if idx==PENNANT:
		Paint.sprite(scene,key,at,tint)
		return
	if _kind==LIGHTS:
		_lamp(scene,at,bounds,key,tint,lit,idx)
	else:
		Paint.fit(scene,key,at,bounds.size,tint)
	if idx==FEET:
		match _kind:
			FAIR:
				for i in range(3):
					if not (_mask & (1<<i)) and _held!=i:
						Paint.fit(scene,FRUIT[i],stock(i),Vector2(26,21),tint)
			ROOTS:
				if not _enrolled:
					for i in range(3):Paint.fit(scene,TREES[i],at+Vector2((i-1)*12+8,-34),Vector2(16,20),tint)
		if scene.hero.distance_to(at)<100:
			Fair._label(scene,ThemeDB.fallback_font,Vector2(at.x-95,bounds.position.y-6),str(_event.name),190,13,scene.hero)
		return
	match _kind:
		FAIR:
			if done:
				var p:=at-Vector2(0,18)
				var f:=_transport(scene) if _action=="place" and _carrying==idx else 1.0
				Paint.fit(scene,FRUIT[idx],_arc(_origin+Vector2(0,16),p,f,10),Vector2(30,25),tint)
			# The crop is repeated as an embroidered motif, recognisable from either side.
			Paint.fit(scene,FRUIT[idx],at+Vector2(0,-7),Vector2(14,11),tint)
			if scene.hero.distance_to(at)<58:
				var lift:=48 if done else 30
				Fair._label(scene,ThemeDB.fallback_font,at-Vector2(45,lift),Fair.GOODS[idx].name,90,12,scene.hero)
		VIGIL: _insect(scene,at,idx,done,primed,float(obs.get("elapsed",0)),tint)
		ROOTS:
			if done:
				var f:=_transport(scene) if _action=="plant" and _carrying==idx else 1.0
				var p:=_arc(_origin,at-Vector2(0,12),f,16)
				draw_plant(scene,TREES[idx],p,30,f,tint)
				if f<1:Paint.fit(scene,"old_spade",p+Vector2(9,3-8*f),Vector2(17,16),tint)
			elif _enrolled:
				Paint.fit(scene,"old_spade",at+Vector2(18,-12),Vector2(17,16),tint)

static func draw_plant(canvas: CanvasItem,key: String,at:Vector2,height:int,buried:float,tint:Color) -> void:
	# The root plug goes below the soil. The leaf and stem keep their size.
	var tex:=Art.texture(key)
	if not tex:return
	var size:=tex.get_size()
	var width:=roundf(size.x*height/size.y)
	var h:=roundf(height*(1.0-.28*buried))
	canvas.draw_texture_rect_region(tex,Rect2(roundf(at.x-width*.5),roundf(at.y-h),width,h),
		Rect2(0,0,size.x,size.y*h/height),tint)

func _lamp(scene:Node, at:Vector2, bounds:Rect2, key:String, tint:Color, lit:float, idx:int) -> void:
	var heart:=at+Vector2(6,-31) if idx>=0 else at+Vector2(0,-60)
	# Warm light remains on the paper. Apply a cool shutter to its unlit centre only.
	if lit>0:glow(scene,heart,Vector2(71,63),lit*(.57+.04*sin(_clock*3+idx)))
	Paint.fit(scene,key,at,bounds.size,tint)
	var x:=0.32 if idx>=0 else 0.25
	var window:=Rect2(round(bounds.size.x*x),round(bounds.size.y*.15),round(bounds.size.x*(.68 if idx>=0 else .45)),round(bounds.size.y*.47))
	if lit<1:
		scene.draw_texture_rect_region(Art.texture(key),Rect2(bounds.position+window.position,window.size),
			window,Color(.47,.51,.72,(1.0-lit)*tint.a))
	if lit>0:glow(scene,heart,Vector2(33,33),lit*.38)

func _insect(scene: Node,at:Vector2,idx:int,done:bool,primed:bool,elapsed:float,tint:Color) -> void:
	var emblem:=at+Vector2(10,-8)
	Paint.fit(scene,BUGS[idx],emblem,Vector2(11,8),tint*Color(.36,.34,.31))
	var fraction:=1.0 if done else clampf(elapsed/Seasons.OBSERVE_SECONDS,0,1)
	if not done and not primed:return
	var p:=at+Vector2(-7,-16)
	var move:=1.0 if _reduced else smoothstep(.04,1.0,fraction)
	p.y-=move*(22 if idx!=1 else 6)
	if idx==0:
		if not _reduced:p+=Vector2(6*sin(_clock*1.8),2*sin(_clock*2.7))
		glow(scene,p,Vector2(32,32),.62+.24*sin(_clock*3))
	if idx==1:
		p.x+=move*7.0
		if not _reduced:p.x+=2.0*sin(_clock*1.6)
	if idx==2 and not _reduced:
		p.x+=roundf(9*sin(_clock*2.4))
		p.y+=roundf(4*cos(_clock*2.4))
	var sz:=Vector2(24,19) if idx==2 else Vector2(18,13)
	Paint.fit(scene,BUGS[idx],p,sz,Color(1,1,1,smoothstep(0,.26,fraction)))
	if primed:
		# Count four small ink dashes on the plaque while standing still.
		for k in range(4):
			scene.draw_rect(Rect2(emblem.x-6+k*4,emblem.y+1,3,2),
				Color("ffe891") if fraction*4>k else Color("4b3d32"))

static func stock(i:int) -> Vector2:
	return Fair.BOARD+Vector2((i-1)*27+6,-41)

func has_object(scene:Node)->bool:
	match _kind:
		FAIR:return _held>=0
		VIGIL:return not scene._festival_observation.is_empty()
		ROOTS:return _enrolled and _mask!=7
		LIGHTS:return _action=="light" and elapsed_action(scene)<.61
	return false

func carry(scene:Node,hand:Vector2)->void:
	match _kind:
		FAIR:
			var t:=_transport(scene) if _action=="pick" and _carrying==_held else 1.0
			var p:=_arc(stock(_held),hand+Vector2(0,16),t,9)
			Paint.fit(scene,FRUIT[_held],p,Vector2(23,20))
		VIGIL:
			Paint.fit(scene,"old_book",hand+Vector2(2,6),Vector2(19,12))
		ROOTS:
			var t:=_transport(scene) if _action=="receive" else 1.0
			for i in range(3):
				if _mask & (1<<i):continue
				var at:=_arc(Vector2(816+(i-1)*12+8,525),hand+Vector2((i-1)*4,6),t,11)
				Paint.fit(scene,TREES[i],at,Vector2(11,17))
		LIGHTS:
			var f:=smoothstep(0,.2,elapsed_action(scene))*(1.0-smoothstep(.29,.59,elapsed_action(scene)))
			Paint.fit(scene,"old_wick",hand+Vector2(0,-4*f),Vector2(10,16))
