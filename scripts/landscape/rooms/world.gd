extends "res://scripts/landscape/depths/mines/world.gd"
const Furniture := preload("res://scripts/landscape/rooms/furniture.gd")
const Architecture := preload("res://scripts/landscape/rooms/architecture.gd")
const Studio := preload("res://scripts/landscape/rooms/yard/renderer.gd")

func _init()->void:
	super()
	interior_renderer=Studio.new()

func configure(next_region:String,next_floor:int=1,is_endless:bool=false)->void:
	super(next_region,next_floor,is_endless)
	if not interior_data.has("room_shell") and interior_renderer is Studio:
		(interior_renderer as Studio).clear_garden()

func build_interior_plan(id:String,house_level:int)->Dictionary:
	var data:=super.build_interior_plan(id,house_level)
	Architecture.attach(data,house_level)
	Furniture.attach(data,house_level)
	return data
