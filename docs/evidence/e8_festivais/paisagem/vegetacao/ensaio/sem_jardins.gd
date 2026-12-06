extends "res://scripts/landscape/settlement/world.gd"

const LampFixtures:=preload("res://scripts/landscape/light/lamps.gd")
var lighting_generation:=0

func configure(next_region:String,next_floor:int=1,is_endless:bool=false)->void:
	super(next_region,next_floor,is_endless)
	LampFixtures.install(self)
	lighting_generation+=1
