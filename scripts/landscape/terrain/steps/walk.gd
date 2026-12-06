extends RefCounted
const Weather:=preload("res://scripts/vale_weather.gd")
const PrintPlane:=preload("res://scripts/landscape/terrain/steps/paint.gd")
var plane:PrintPlane
var date:=-1
var rain:=false
var flakes:=false
var accepting:=false
var region:=""

func clear()->void:
	if is_instance_valid(plane):
		plane.drop()
	region=""

func follow(scene:Node,prior:float,day:int,winter:bool,dt:float)->void:
	if date!=day:
		date=day
		var sky:String=Weather.kind_for_day(day)
		rain=sky=="rain" and not winter
		flakes=sky=="snow"
		accepting=winter or rain
	if not accepting:
		if region!="":clear()
		return
	var painted:Node2D=scene.world.get("_painted")
	if not painted or not painted.visible or not painted.colors or scene.world.region!=painted.colors.region:
		if region!="":clear()
		return
	if not is_instance_valid(plane):
		plane=PrintPlane.new()
		painted.add_child(plane)
	var here:String=scene.world.region
	var changed:=region!=here
	region=here
	plane.mount(painted.colors,day,rain,flakes,scene.preferences.values.reduced_effects)
	if not changed:plane.remember(scene,dt,prior)
