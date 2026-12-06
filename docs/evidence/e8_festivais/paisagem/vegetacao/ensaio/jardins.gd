extends "res://scripts/landscape/settlement/world.gd"

const Plan := preload("plantas.gd")
var plants:=Plan.new()


func configure(next_region:String,next_floor:int=1,is_endless:bool=false)->void:
	super(next_region,next_floor,is_endless)
	plants.install(self)


func _draw()->void:
	super()
	plants.shadows(self)
