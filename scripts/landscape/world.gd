extends "res://scripts/landscape/settlement/world.gd"

const RoadSegments:=preload("res://scripts/landscape/streaming/paths.gd")
const LightLamps := preload("res://scripts/landscape/light/lamps.gd")
const Garden := preload("res://scripts/landscape/vegetation/garden.gd")
var _raster_exists:Dictionary
var garden:=Garden.new()
var roads:=RoadSegments.new()
var _spawning_resources:=false
var lighting_generation:=0


func configure(next_region:String,next_floor:int=1,is_endless:bool=false)->void:
	garden.clear()
	super.configure(next_region,next_floor,is_endless)
	for marker: Dictionary in interactions:
		if marker.get("kind") in ["orchard","woodland"]:
			marker["scene_landmark"]=true
	LightLamps.install(self)
	lighting_generation+=1


func _spawn_wildlife()->void:
	# The plan has all regional road adjustments by this stage.
	roads.bake(layout.paths)
	_spawning_resources=true
	super._spawn_wildlife()
	_spawning_resources=false


func within_resource_path(at:Vector2)->bool:
	if _spawning_resources:return roads.near_road(at)
	return super.within_resource_path(at)


func touches_water(p:Vector2)->bool:
	if water_polygon.is_empty() and aurora_pool.is_empty() and (not visual_terrain_water.is_valid() or has_painted_terrain()):
		return false
	return super.touches_water(p)


func use_legacy_ground()->bool:
	if not _has_raster_terrain() or not _uses_expansion_terrain():return true
	if not _raster_exists.has(region):_raster_exists[region]=ResourceLoader.exists(Painting.path(region))
	return not _raster_exists[region]


func use_original_understory()->bool:
	return garden.region.is_empty()


func _install_woodlands()->void:
	garden.install(self)
	super._install_woodlands()


func _place_planted_woodland(cell:Vector2i,solid:bool)->void:
	super._place_planted_woodland(cell,solid)
	garden.planted(self,cell)


func animate_woodland_hit(tree:Dictionary,receipt:String,toward:Vector2,now:float)->void:
	super.animate_woodland_hit(tree,receipt,toward,now)
	if not receipt.is_empty():lighting_generation+=1


func plant_woodland_at(cell:Vector2i)->Dictionary:
	var result:=super.plant_woodland_at(cell)
	if result.success:lighting_generation+=1
	return result
