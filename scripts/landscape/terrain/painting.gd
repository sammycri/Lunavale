extends Node2D
## Single backing plane below the world's depth-sorted objects. Collision
## and fishing stay with the world geometry and its water query.
const Pigments=preload("pigments.gd")
const Paint=preload("pigments.gdshader")
const PAINTINGS="res://assets/art/landscape/terrain/%s.res"
var lamp_registered:=false
const AWAY:=Vector3(-5000.,0.,-12.)
var last_foot:=AWAY
var colors:Pigments
var painter:=ShaderMaterial.new()
var _host:Node
var _day:int=-1
var _time:float=-1.
var _minute:float=-1.
var _weather:String=""
var _reduced:=false

func _init() -> void:
	z_index=-1
	name="PaintedTerrain"
	painter.shader=Paint
	material=painter
	hide()

static func path(region:String) -> String:
	return PAINTINGS % region

func mount(region:String, size:Vector2i, season:int) -> bool:
	var file:=path(region)
	if not ResourceLoader.exists(file):
		return false
	var data:=load(file) as Pigments
	if data==null or not data.supports(region,size):
		push_error("Incompatible ground painting: "+region)
		return false
	last_foot=AWAY
	painter.set_shader_parameter("foot",AWAY)
	painter.set_shader_parameter("foot_prior",AWAY)
	lamp_registered=false
	painter.set_shader_parameter("lamp_glow",0.)
	painter.set_shader_parameter("lamp_at",Vector2(-2048.,0.))
	colors=data
	painter.set_shader_parameter("field",data.field)
	painter.set_shader_parameter("paints",data.paints)
	painter.set_shader_parameter("bleed",data.bleed)
	painter.set_shader_parameter("season",clampi(season,0,3))
	painter.set_shader_parameter("has_water",data.water)
	painter.set_shader_parameter("marsh",region=="marsh")
	painter.set_shader_parameter("waves",load(path("ripples")) if data.water else null)
	painter.set_shader_parameter("climate",data.climate)
	painter.set_shader_parameter("traces",data.traces)
	painter.set_shader_parameter("notebook",load(path("seasons")) if data.traces else null)
	painter.set_shader_parameter("seasonal_marks",data.traces!=null)
	_day=-1
	_time=-1.
	_minute=-1.
	_weather=""
	var holder:=get_parent().get_parent() if get_parent() else null
	_host=holder if holder and holder.has_method("set_region") else null
	set_process(_host!=null)
	if _host: _process(0)
	show()
	queue_redraw()
	return true

func clear() -> void:
	hide()
	set_process(false)
	_host=null
	painter.set_shader_parameter("waves",null)
	painter.set_shader_parameter("climate",null)
	painter.set_shader_parameter("traces",null)
	painter.set_shader_parameter("notebook",null)
	painter.set_shader_parameter("field",null)
	painter.set_shader_parameter("paints",null)
	colors=null

func _draw() -> void:
	if colors:
		draw_rect(Rect2(Vector2.ZERO,Vector2(colors.size)).grow(4096),Color.WHITE)

func _process(_delta:float) -> void:
	if _host and colors:
		var sky:=_weather
		if Game.day!=_day:
			_day=Game.day
			sky=Game.weather_kind()
			painter.set_shader_parameter("season",Game.season_index())
		elif not colors.water and sky!="rain":
			return
		var quiet:bool=_host.preferences.values.reduced_effects
		if colors.region=="marsh":
			var at:Vector2=_host.hero
			if at.distance_squared_to(Vector2(last_foot.x,last_foot.y))>169.:
				painter.set_shader_parameter("foot_prior",last_foot)
				last_foot=Vector3(at.x,at.y,float(_host.elapsed))
				painter.set_shader_parameter("foot",last_foot)
		tick(float(_host.elapsed),Game.minutes,sky,quiet)

func tick(elapsed:float, minute:float, weather:String,reduced:bool) -> void:
	if _time!=elapsed and (colors.water or weather=="rain"):
		painter.set_shader_parameter("seconds",elapsed)
		_time=elapsed
	if colors.water and floori(_minute*4.)!=floori(minute*4.):
		var light:=smoothstep(290.,470.,minute)*(1.-smoothstep(1050.,1220.,minute))
		var warm:=smoothstep(980.,1080.,minute)*(1.-smoothstep(1110.,1210.,minute))
		painter.set_shader_parameter("daylight",light)
		painter.set_shader_parameter("sundown",warm)
		_minute=minute
	if _weather!=weather or _reduced!=reduced:
		painter.set_shader_parameter("motion",.19 if reduced else 1.)
		painter.set_shader_parameter("snowfall",1. if weather=="snow" else 0.)
		painter.set_shader_parameter("rain",1. if weather=="rain" else 0.)
		painter.set_shader_parameter("wind",1. if weather=="wind" else 0.)
		_weather=weather
		_reduced=reduced
