extends Node2D
## Small persistent buffer + two layers. Color affects the world only. HUD,
## title and prologue remain on their original canvas layers. Lighting coordinates
## are in world pixels so moving the camera never drags a shadow across a wall.
const Residents=preload("res://scripts/landscape/light/residents.gd")
var residents:=Residents.new()
var sun:=1.
const Reveal:=preload("res://scripts/landscape/settlement/reveal.gd")
const Hearth:=preload("res://scripts/landscape/light/hearth.gd")
const Lamps:=preload("res://scripts/landscape/light/lamps.gd")
const Hours:=preload("res://scripts/landscape/light/daylight.gd")
const Map:=preload("res://scripts/landscape/light/field.gd")
const Grade:=preload("res://scripts/landscape/light/sky.gdshader")
const Silhouette:=preload("res://scripts/landscape/light/shade.gdshader")
const REGIONS:=["farm","town","lake","marsh","forest","grove","stone"]
var version:=-1
var sample_pitch:=3. if OS.has_feature("mobile") or OS.has_feature("web") else 2.
var current_region:=""
var size:Vector2
var field:Map
var view:SubViewport
var ground:Sprite2D
var sky:=ShaderMaterial.new()
var shade:=ShaderMaterial.new()
var night:=0.0
var wind:=0.0
var hour:=-1.0
var forecast:=""
var reduced:=false
var glow:Texture2D
var phase:=0.0
var emitters:Dictionary={}
var present:=false
var last_weather:=""
var weather_start:=-100.0
var was_blending:=false
var setup_us:=0

func create_field()->Map:
	return Map.new()

func accepts(world:Node)->bool:
	return world.region in REGIONS and world.interior_data.is_empty()

func colors(_world:Node,_sample:Dictionary)->void:
	pass

func _ready()->void:
	z_as_relative=false
	z_index=4
	sky.shader=Grade
	material=sky
	residents.prepare(sky)
	glow=Map.gradient([0,.10,.33,.70,1],[1.,.87,.34,.055,0])
	view=SubViewport.new()
	view.name="ValleyLighting"
	view.disable_3d=true
	view.transparent_bg=true
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	view.world_2d=World2D.new()
	view.size=Vector2i(1,1)
	add_child(view)
	view.canvas_transform=Transform2D.IDENTITY.scaled(Vector2(.5,.5))
	field=create_field()
	view.add_child(field)
	ground=Sprite2D.new()
	ground.name="SunAndFootprints"
	ground.texture=view.get_texture()
	ground.centered=false
	ground.scale=Vector2(2,2)
	shade.shader=Silhouette
	ground.material=shade
	ground.z_as_relative=false
	ground.z_index=-2
	add_child(ground)
	for target:ShaderMaterial in [sky,shade]:
		target.set_shader_parameter("footprint",view.get_texture())
	suspend()

func suspend()->void:
	present=false
	hide()

func sync(world:Node,clock:float,condition:String,safe:bool,stamp:int,sec:float)->bool:
	if not accepts(world):
		suspend()
		return false
	reduced=safe
	phase=0.0 if safe else sec
	var fresh:bool=current_region!=world.region or version!=stamp or (current_region=="marsh" and field.winter.stale())
	if fresh:
		var begin:=Time.get_ticks_usec()
		version=stamp
		current_region=world.region
		size=world.bounds
		var resolution:=Vector2((size/sample_pitch).ceil())
		view.size=Vector2i(resolution)
		view.canvas_transform=Transform2D.IDENTITY.scaled(resolution/size)
		ground.scale=size/resolution
		sky.set_shader_parameter("dimensions",size)
		field.register(world,sec)
		sky.set_shader_parameter("mineral",field.mineral)
		emitters.clear()
		for raw:Dictionary in world.props:
			var path:=""
			if raw.has("settlement"):
				path=str(raw.settlement.get("windows_path",""))
				if field.bank.masks.has(path):path=""
				if raw.settlement.art=="well":Lamps.fetch(world.art,emitters,"town")
				if not raw.settlement.chimneys.is_empty() and not emitters.has(Hearth.AIR):
					emitters[Hearth.AIR]=world.art.motion_texture(Hearth.AIR)
				if not raw.settlement.fires.is_empty() and not emitters.has(Hearth.EMBERS):
					emitters[Hearth.EMBERS]=world.art.motion_texture(Hearth.EMBERS)
			elif raw.has("lantern"):
				Lamps.fetch(world.art,emitters,raw.lantern)
			if not path.is_empty() and not emitters.has(path):
				emitters[path]=world.art.motion_texture(path)
		queue_redraw()
		setup_us=Time.get_ticks_usec()-begin
	present=true
	show()
	field.safe=safe
	var repaint:=field.advance(sec)
	if forecast!=condition:
		weather_start=sec
		last_weather=forecast if not fresh else condition
		forecast=condition
	var blending:bool=last_weather!=condition and weather_start <= sec and sec<weather_start+2.4
	if fresh or blending or was_blending or absf(hour-clock)>=.14:
		hour=clock
		was_blending=blending
		var day:=Hours.evaluate(clock,condition)
		if blending:
			var previous:=Hours.evaluate(clock,last_weather)
			var weight:=smoothstep(weather_start,weather_start+2.4,sec)
			for key:String in previous: day[key]=lerp(previous[key],day[key],weight)
		else:
			last_weather=condition
		colors(world,day)
		if (fresh or not is_equal_approx(night,day.night)) and world.has_method("set_water_light"):
			world.set_water_light(day.night)
		night=day.night
		sun=day.sun
		wind=day.wind
		if field.house_lights(hour,condition):repaint=true
		for key:String in ["exposure","scatter","desaturate","night","rays"]:
			sky.set_shader_parameter(key,day[key])
		shade.set_shader_parameter("night",night)
		shade.set_shader_parameter("sun",day.sun)
		if fresh or field.direction.distance_squared_to(day.direction)>.000071:
			field.direction=day.direction
			repaint=true
	if repaint:
		field.queue_redraw()
		view.render_target_update_mode=SubViewport.UPDATE_ONCE
	return true

func _draw()->void:
	draw_rect(Rect2(Vector2.ZERO,size).grow(2400),Color.WHITE)

func emission(canvas:CanvasItem,raw:Dictionary,foot:Vector2)->void:
	if not present:return
	if raw.has("settlement"):
		var house:Dictionary=raw.settlement
		if Map.Caves.PORTAL.has(house.art):Map.Caves.lit(canvas,house,glow,float(raw.get("occlusion_alpha",1.)),night,phase,reduced)
		if house.art=="well":
			Lamps.hang(canvas,emitters,Lamps.POST.town,Lamps.peg(raw),.55,float(raw.get("occlusion_alpha",1.)),
				0. if reduced else wind,phase,night,null if reduced else glow)
		var work:Dictionary=field.rooms.get(house.art,{})
		if not house.fires.is_empty() or not house.chimneys.is_empty():
			Hearth.stoke(canvas,raw,house,emitters,phase,wind,work.get("fires",1.),reduced,glow)
		var path:=str(house.get("windows_path",""))
		if path.is_empty() or night<=.001:return
		var tint:=Color(Color("ffcf76"),float(raw.get("occlusion_alpha",1.)))
		var level:float=night*.84*work.get("windows",1.)
		if field.bank.masks.has(path):
			var plane:Rect2=field.bank.planes[path]
			var facade:Rect2=house.rect
			var bounds:=Rect2(facade.position+plane.position*facade.size,plane.size*facade.size)
			Reveal.draw(canvas,field.bank.glass,bounds,foot,tint,level,field.bank.masks[path])
		else:
			var tex:Texture2D=emitters.get(path)
			if tex:Reveal.draw(canvas,tex,house.rect,foot,tint,level)


func luminaire(canvas:CanvasItem,raw:Dictionary)->bool:
	if not present:return false
	var opacity:=float(raw.get("occlusion_alpha",1.))
	var slot:=Lamps.rect(raw)
	var layout:Dictionary=raw.native_visual
	if not emitters.has(layout.post):return false
	canvas.draw_texture_rect(emitters[layout.post],slot,false,Color(Color.WHITE,opacity))
	var anchor:=slot.position+Vector2(layout.hook)*Lamps.Space.WORLD_SCALE
	Lamps.hang(canvas,emitters,layout,anchor,Lamps.Space.WORLD_SCALE,opacity,
		0. if reduced else wind,phase,night,null if reduced else glow)
	return true

