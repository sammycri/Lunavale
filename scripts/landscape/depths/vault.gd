extends Node2D
## A stationary mural below a layer of responsive, depth-sorted machinery.
## Progress and restoration are read directly from the live puzzle plan.
const Plaques:=preload("plaques.gd")
const Relics:=preload("relics.gd")
const Palette:=preload("chamber.gd")
const Shade:=preload("vault.gdshader")
const Cistern:=preload("cistern.gd")
const Garden:=preload("arboretum.gd")
const Bells:=preload("belfry.gd")
const PERIOD:=.42
var age:=0.
var phase:=Vector4.ZERO
var recovered:=0.
var stage:Palette
var index:=-1
var shader:=ShaderMaterial.new()
var pieces:Array[Dictionary]
var player:Node
var plan:Dictionary={}
var quiet:=false
var assist:=false
var _clock:=-1.
var _wall_tick:=-1

func _init()->void:
	name="Vault"
	z_index=-1
	material=shader
	shader.shader=Shade
	hide()

func setup(data:Dictionary, location:String, extent:Vector2)->bool:
	clear()
	if not ResourceLoader.exists(Palette.path(location)):return false
	var art:=load(Palette.path(location)) as Palette
	if not art or not art.fits(location,extent):
		push_error("Invalid chamber data for %s"%location)
		return false
	stage=art
	index=Palette.PLACES.find(location)
	plan=data
	var positions:Dictionary
	if index==0:positions=Cistern.supports()
	elif index==1:positions=Garden.supports()
	else:positions=Bells.supports()
	for key:String in positions:
		var foot:Vector2=positions[key]
		pieces.append({"asset":"mechanism","vault_piece":key,"pos":foot,"sort_y":foot.y})
	var app:=get_parent().get_parent()
	player=app if app and app.has_method("set_region") else null
	shader.set_shader_parameter("mural",stage.mural)
	shader.set_shader_parameter("paints",stage.paints)
	shader.set_shader_parameter("place",index)
	if player:tick(player.elapsed,player.preferences.values.reduced_effects)
	else:tick(0.,false)
	set_process(player!=null)
	show()
	queue_redraw()
	return true

func clear()->void:
	hide()
	set_process(false)
	stage=null
	player=null
	pieces.clear()
	plan={}
	_clock=-1.
	age=0.
	_wall_tick=-1
	shader.set_shader_parameter("mural",null)
	shader.set_shader_parameter("paints",null)

func _draw()->void:
	if stage:draw_rect(Rect2(Vector2.ZERO,stage.mural.get_size()).grow(4096),Color.WHITE)

func _process(_delta:float)->void:
	if player:tick(player.elapsed,player.preferences.values.reduced_effects)

func targets()->Vector4:
	if index==0:return Cistern.targets(plan)
	if index==1:return Garden.targets(plan)
	return Bells.targets(plan)

func tick(now:float,reduced:bool)->void:
	if player and assist!=bool(player.preferences.values.get("high_contrast",false)):
		assist=not assist
		get_parent().queue_redraw()
	var first:=_clock<0.
	var goal:=targets()
	var restore:=float(bool(plan.restored))
	var changing:=phase!=goal or recovered!=restore
	var dt:=now-_clock
	var amount:=1. if reduced or first or dt<0. else dt/PERIOD
	if changing or first:
		for i in 4:phase[i]=move_toward(phase[i],goal[i],amount)
		recovered=move_toward(recovered,restore,amount)
		shader.set_shader_parameter("low",phase.x)
		shader.set_shader_parameter("aperture",phase.w)
		shader.set_shader_parameter("restored",recovered)
	if first or quiet!=reduced: shader.set_shader_parameter("motion",0. if reduced else 1.)
	quiet=reduced
	_clock=now
	var beat:=0 if quiet else int(now*30.)
	var flows:=_wall_tick!=beat
	if flows:
		age=beat/30.
		shader.set_shader_parameter("seconds",age)
		_wall_tick=beat
	if changing or (flows and ((index==0 and phase.y>0.) or (index==1 and phase.x>0.))):
		get_parent().queue_redraw()

func lay_floor(canvas:Node2D)->void:
	if not stage:return
	if index==0:Cistern.paving(canvas,stage,phase,recovered,age)
	elif index==1:Garden.paving(canvas,stage,phase,recovered,age)
	else:Bells.paving(canvas,stage,phase,recovered,age)
	if assist:Plaques.labels(canvas,plan)

func offering(canvas:CanvasItem,obj:Dictionary)->void:
	if obj.asset in [Cistern.W.ALTAR_ID,Garden.L.ALTAR_ID,Bells.E.ALTAR_ID]:
		Relics.overlay(canvas,stage,obj.pos,age,recovered)

func object(canvas:CanvasItem,obj:Dictionary)->bool:
	if not stage:return false
	if index==0:return Cistern.object(canvas,stage,obj,phase)
	if index==1:return Garden.object(canvas,stage,obj,phase)
	return Bells.object(canvas,stage,obj,phase,plan)
