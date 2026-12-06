extends "res://scripts/landscape/rooms/light/campaign.gd"
const WithRooms := preload("res://scripts/landscape/rooms/world.gd")
const HouseholdArt:=preload("res://scripts/landscape/rooms/furniture.gd")

func _interior_arrival(preferred:Vector2)->Vector2:
	if preferred.is_finite() and HouseholdArt.changed_footing(world.interior_data,preferred):
		var next:Vector2=world.nearest_walkable(preferred)
		if next.is_finite():return next
	return super._interior_arrival(preferred)

func _fitting_obscures(object:Dictionary,body:Rect2)->bool:
	return HouseholdArt.obscure(object,body)

func create_world()->ValeWorld:
	if expanded_exteriors:
		ValleyFlora.prepare()
		BranchWind.prepare()
		return WithRooms.new()
	return super.create_world()

func _draw_rony_page()->void:
	if world.interior_data.get("furnished",false):
		HouseholdArt.page(self,RonyShelter.LOG_PAGE)
	else:
		super._draw_rony_page()

func draw_interior_prop(object:Dictionary)->void:
	if object.get("player_decor",false) and HouseholdArt.draw(self,object):
		_draw_installed_light(object)
		return
	if object.get("asset")==FieldExhibits.MARKER and object.has("furniture"):
		HouseholdArt.exhibit(self,object,Game.reward_receipts)
		return
	super.draw_interior_prop(object)
