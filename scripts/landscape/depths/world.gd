extends "res://scripts/landscape/world.gd"

const Sanctuary:=preload("res://scripts/landscape/depths/vault.gd")
var vault:Sanctuary

func configure(next_region:String,next_floor:int=1,is_endless:bool=false)->void:
	if vault:vault.clear()
	super.configure(next_region,next_floor,is_endless)

func _draw_playfield_margin()->void:
	if not vault or not vault.visible:
		super._draw_playfield_margin()

func _install_vault()->bool:
	if navigation_only:
		return set_visual_terrain(func(_canvas:Node2D)->void:pass,func(_point:Vector2)->bool:return false)
	if not vault:
		vault=Sanctuary.new()
		add_child(vault)
	if not vault.setup(interior_data,region,bounds):return false
	return set_visual_terrain(vault.lay_floor,func(_point:Vector2)->bool:return false)

func _install_water_shrine()->void:
	if not _install_vault():super._install_water_shrine()

func _install_leaf_shrine()->void:
	if not _install_vault():super._install_leaf_shrine()

func _install_echo_shrine()->void:
	if not _install_vault():super._install_echo_shrine()

