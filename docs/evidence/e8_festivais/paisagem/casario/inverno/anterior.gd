extends "res://scripts/release_campaign.gd"

func draw_settlement(texture:Texture2D,object:Dictionary,tint:Color)->void:
	var rect:Rect2=object.settlement.rect
	if Game.weather_kind()=="snow" and (object.has("door_sill") or (rect.size.x>115 and rect.size.y>90)):
		texture=ValleyWeather.frosted(texture,str(object.native_visual.path))
	HouseReveal.draw(self,texture,rect,hero,tint)
