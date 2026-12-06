extends "res://scripts/landscape/light/lighting.gd"
## One field allocation across indoor and outdoor transitions. Keep
## a warm reflected fill indoors so distant furniture stays readable.
const RoomMap:=preload("res://scripts/landscape/rooms/light/field.gd")
const Holders:=preload("res://scripts/landscape/rooms/light/holders.gd")
var fixtures:=Holders.new()
var indoors:=false
var clouds:=Vector2.ZERO

func create_field()->Map:
	return RoomMap.new()

func _ready()->void:
	super()
	fixtures.setup(field)
	add_child(fixtures)

func accepts(world:Node)->bool:
	return world.interior_data.has("room_shell") or super(world)

func sync(world:Node,clock:float,condition:String,safe:bool,stamp:int,sec:float)->bool:
	var fresh:bool=world.region!=current_region or version!=stamp
	var result:=super(world,clock,condition,safe,stamp,sec)
	if result and (fresh or indoors):fixtures.update_room(phase,safe,fresh)
	return result

func draw_fire(target:CanvasItem,item:Dictionary)->void:
	if not indoors or not present:return
	var floor_:RoomMap=field
	if floor_.stoves.is_empty() or not floor_.stoves.has(item.get("id","")):return
	RoomMap.Heat.draw(target,item,floor_.stoves[item.id],phase,reduced,glow,floor_.hearth_sheets)

static func precipitation(weather:String)->Vector2:
	return Vector2(float(weather=="rain"),float(weather=="snow"))

func colors(world:Node,day:Dictionary)->void:
	var occupied:bool=world.interior_data.has("room_shell")
	if occupied!=indoors:
		indoors=occupied
		sky.set_shader_parameter("room",indoors)
	if not indoors:return
	var ink:Vector3=day.exposure
	var day_sky:float=day.sun
	var dark:float=day.night
	clouds=precipitation(forecast)
	if was_blending and not reduced:
		clouds=precipitation(last_weather).lerp(clouds,smoothstep(weather_start,weather_start+2.4,phase))
	# Indoors, lamps come on in dark weather too.
	var flame:=clampf(dark+.65*(1.-dark)*(.7*clouds.x+.29*clouds.y),0.,1.)
	var projection:=clampf((.28+.70*day_sky)*(1.-.92*dark),0.,1.)
	var shadow:=clampf(.47+.29*day_sky+.18*dark,0.,1.)
	var warm:=clampf((ink.x-ink.z-.07)*3.4,0.,1.)
	var horizon:=Vector3(.80,.93,1.).lerp(Vector3(1.,.77,.45),warm)
	horizon=horizon.lerp(Vector3(.61,.77,.95),clouds.x)
	fixtures.sky_color(horizon,dark,flame,projection,clouds)
	var shade_day:=Vector3(.97,.97,.96).lerp(ink*.89,.49)
	day.exposure=shade_day.lerp(Vector3(.59,.55,.65),dark)
	day.scatter=Vector3(.024,.021,.022).lerp(Vector3(.048,.055,.097),dark)
	day.desaturate=.01+.14*dark+.08*clouds.x
	day.night=flame
	day.sun=shadow
	day.rays=projection
	(field as RoomMap).lamp_power=flame

