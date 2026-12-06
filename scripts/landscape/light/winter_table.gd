extends RefCounted
## The string between the cook and the market is high above the ground.
## Use the warm glass positions that the actual canopy supplies. The lower
## projection follows the same interpolation between its two support feet.
const Calendar:=preload("res://scripts/festivals/catalog.gd")
const Stove:=preload("res://scripts/festivals/broth_street.gd")
var day:=-1
var calendar:Node
var opening:=-1.
var closing:=-1.
var gain:=0.
var sources:=PackedVector2Array()

func stale()->bool:
	return calendar!=null and day!=int(calendar.day)

func mount(field:Node2D,world:Node,game:Node)->void:
	sources.clear()
	gain=0.
	opening=-1.
	calendar=game if world.region=="marsh" else null
	day=int(game.day)
	if not calendar or Calendar.event_on(day).get("id")!="broth":return
	var stage:RefCounted=world.get("festival_stage")
	if not stage or stage.event.get("id")!="broth":return
	var game_foot:Vector2=stage.canopy.game_base
	var stall_foot:Vector2=stage.canopy.market_base
	var start:int=field.light.size()
	opening=float(stage.event.opens)
	closing=float(stage.event.closes)
	for glass:Vector2 in stage.canopy.lamps:
		sources.append(glass)
		var x:float=inverse_lerp(stall_foot.x,game_foot.x,glass.x)
		var foot:=Vector2(glass.x,lerpf(stall_foot.y,game_foot.y,x))
		# Small lens, soft reflection on the tables under the cord. The
		# space behind the bowls stays the color of winter.
		field.local_light(glass,Vector2(16,17),.98,false)
		field.local_light(foot,Vector2(73,78),.32,true)
		field.local_light(glass.lerp(foot,.67),Vector2(49,66),.21,false)
	var oven:Vector2=stage.event.game_pos+Stove.FIRE
	sources.append(oven)
	field.local_light(oven,Vector2(28,27),.93,false)
	field.local_light(oven+Vector2(2,15),Vector2(98,89),.52,true)
	sources.append(Stove.LAMP)
	field.local_light(Stove.LAMP,Vector2(23,25),.97,false)
	field.local_light(Stove.POLE,Vector2(116,103),.69,true)
	field.local_light(Stove.LAMP.lerp(Stove.POLE,.54),Vector2(51,56),.36,false)
	for n in range(start,field.light.size()):
		field.light[n]["winter"]=true

func update(clock_minutes:float)->bool:
	if opening<0:return false
	var now:=smoothstep(opening,opening+.9,clock_minutes)*(1.-smoothstep(closing-.9,closing,clock_minutes))
	if is_equal_approx(gain,now):return false
	gain=now
	return true

