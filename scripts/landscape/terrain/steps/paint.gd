extends Node2D
## Projected marks live on the painted ground plane below the objects.
## Only the active region owns a bounded trail. Time comes from gameplay.
const Field := preload("res://scripts/landscape/terrain/steps/mask.gdshader")
const Prints := preload("res://assets/art/landscape/terrain/steps/gait.png")
const SIZE:=24
const LIMIT:=96
const SINE:=0.7313537
const BOOT:=0
const PAW:=1
const FROG:=2
const CHILD:=3
const RIPPLE:=4
var pigment:Resource
var ink:=ShaderMaterial.new()
var cursors:Dictionary={}
var positions:=PackedVector2Array()
var directions:=PackedByteArray()
var types:=PackedByteArray()
var times:=PackedFloat64Array()
var first:=0
var head:=0
var count:=0
var revision:=0
var clock:=0.
var span:=0.
var tick:=-1
var wet:=false
var quiet:=false
var date:=-1

func _init()->void:
	name="Traces"
	ink.shader=Field
	material=ink
	positions.resize(LIMIT)
	directions.resize(LIMIT)
	types.resize(LIMIT)
	times.resize(LIMIT)
	texture_filter=TEXTURE_FILTER_NEAREST
	hide()

func drop()->void:
	if not pigment:return
	ink.set_shader_parameter("weather_field",null)
	ink.set_shader_parameter("surface",null)
	pigment=null
	first=0
	count=0
	head=0
	clock=0.
	tick=-1
	date=-1
	cursors.clear()
	hide()

func mount(data:Resource,day:int,rain:bool,flakes:bool,reduced:bool)->void:
	if not data or not data.climate or (reduced and rain):
		drop()
		return
	if data==pigment and wet==rain and date==day and reduced==quiet:return
	drop()
	date=day
	quiet=reduced
	pigment=data
	wet=rain
	span=.40 if rain else 10. if flakes else 24.
	ink.set_shader_parameter("weather_field",data.climate)
	ink.set_shader_parameter("surface",data.field)
	ink.set_shader_parameter("water",data.water)
	ink.set_shader_parameter("wet",rain)
	ink.set_shader_parameter("bleed",data.bleed)
	show()
	queue_redraw()

func impress(pos:Vector2,vec:Vector2,side:int,shape:int)->void:
	if vec.length_squared()<=.001:return
	var facing:=Vector2(vec.x,vec.y/SINE).normalized()
	# Contact lands on the forward toe with the soles alternating just
	# outside the line of travel. Flatten its depth with the camera.
	var stride:=2.3 if shape==PAW else 3.0
	var place:=facing*2.+Vector2(-facing.y,facing.x)*stride*(1. if side else -1.)
	place.y*=SINE
	positions[head]=(pos+place).round()
	directions[head]=posmod(roundi(vec.angle()*4./PI),8)
	types[head]=RIPPLE if wet else shape
	times[head]=clock
	head=(head+1)%LIMIT
	if count==LIMIT:first=head
	else:count+=1
	revision+=1

func resident(id:String,at:Vector2,shape:int,step_length:float)->void:
	var last:Vector4=cursors.get(id,Vector4(at.x,at.y,0,0))
	var diff:=at-Vector2(last.x,last.y)
	if not cursors.has(id) or diff.length_squared()>21.*21.:
		cursors[id]=Vector4(at.x,at.y,0.,0.)
		return
	if diff.is_zero_approx():return
	var traveled:=last.z+diff.length()
	var side:=int(last.w)
	if traveled>=step_length:
		side=1-side
		impress(at,diff,side,shape)
		traveled=fmod(traveled,step_length)
	cursors[id]=Vector4(at.x,at.y,traveled,side)

func remember(scene:Node,delta:float,prior:float)->void:
	if not pigment or scene.ui.modal:return
	clock+=clampf(delta,0.,.25)
	var last:=revision
	if scene.walking and scene.dash_visual_timer<=0.:
		var before:=posmod(floori((prior+.38)*2.),2)
		var after:=posmod(floori((float(scene.gait_phase)+.38)*2.),2)
		if before!=after:impress(scene.hero,scene.facing,after,BOOT)
	var pet:Vector2=scene.lume_feet()
	if pet.is_finite():resident("lume",pet,PAW,12.)
	else:cursors.erase("lume")
	var here:String=scene.world.region
	var visible_area:Rect2=(get_global_transform_with_canvas().affine_inverse()*get_viewport_rect()).grow(32)
	for id:String in scene.npc_states:
		var state:Dictionary=scene.npc_states[id]
		if state.get("area","")!=here or not visible_area.has_point(state.pos):
			cursors.erase(id)
			continue
		var kind:=FROG if id=="rony" else CHILD if id=="teo" else BOOT
		resident(id,state.pos,kind,19.)
	while count>0 and clock-times[first]>=span:
		first=(first+1)%LIMIT
		count-=1
		revision+=1
	var refresh:=floori(clock*(24. if wet else 6.))
	if last!=revision or (count>0 and refresh!=tick):
		tick=refresh
		queue_redraw()

func _draw()->void:
	if not pigment:return
	for j in count:
		var i:=(first+j)%LIMIT
		var age:=(clock-times[i])/span
		var opacity:=1.-smoothstep(.43 if wet else .50,1.,age)
		var slot:=clampi(int(8*age),0,7) if wet else int(directions[i])
		var dim:=Vector2(SIZE,SIZE)
		var dst:=Rect2(positions[i]-dim/2.,dim)
		var src:=Rect2(Vector2(slot,types[i])*SIZE,dim)
		draw_texture_rect_region(Prints,dst,src,Color(1.,1.,1.,opacity))
