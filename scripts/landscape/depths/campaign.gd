extends "res://scripts/landscape/streaming/campaign.gd"
const DeepWorld:=preload("res://scripts/landscape/depths/world.gd")

func create_world()->ValeWorld:
	if expanded_exteriors:
		ValleyFlora.prepare()
		BranchWind.prepare()
		return DeepWorld.new()
	return super.create_world()

func _prepare_seasonal_scenery(ordered:Array)->void:
	super(ordered)
	if world is DeepWorld:
		var vault:DeepWorld.Sanctuary=world.vault
		if vault and vault.visible:ordered.append_array(vault.pieces)

func draw_interior_prop(object:Dictionary)->void:
	if world is DeepWorld:
		var vault:DeepWorld.Sanctuary=world.vault
		if vault and vault.visible and vault.object(self,object):return
	super(object)
	if world is DeepWorld and world.vault and world.vault.visible:
		world.vault.offering(self,object)
