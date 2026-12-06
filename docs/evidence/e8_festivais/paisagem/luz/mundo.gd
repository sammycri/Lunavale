extends "res://scripts/landscape/settlement/world.gd"
const NewLamps=preload("res://scripts/landscape/light/lamps.gd")
const Plants=preload("res://docs/evidence/e8_festivais/paisagem/vegetacao/ensaio/plantas.gd")
var plan:=Plants.new()
var lighting_generation:=0

func configure(next_region:String,next_floor:int=1,is_endless:bool=false)->void:
	super(next_region,next_floor,is_endless)
	if "--plants" in OS.get_cmdline_user_args():plan.install(self)
	NewLamps.install(self)
	lighting_generation+=1
