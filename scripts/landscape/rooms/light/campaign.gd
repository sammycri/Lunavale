extends "res://scripts/landscape/depths/mines/campaign.gd"
const DomesticSky:=preload("res://scripts/landscape/rooms/light/lighting.gd")

func create_lightkit()->NewSky:
	return DomesticSky.new()

func draw_interior_prop(item:Dictionary)->void:
	super(item)
	if lightkit is DomesticSky:(lightkit as DomesticSky).draw_fire(self,item)

func _draw_installed_light(item:Dictionary)->void:
	if item.asset!="copper_lamp" or not item.has("furniture"):return
	if lightkit is DomesticSky and lightkit.present:
		DomesticSky.RoomMap.Copper.shine(self,item,lightkit.night,lightkit.glow,lightkit.reduced)

func wants_new_light()->bool:
	return world.interior_data.has("room_shell") or super()
