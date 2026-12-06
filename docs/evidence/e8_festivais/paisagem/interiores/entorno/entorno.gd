extends "res://scripts/release_campaign.gd"
## Camera plate. The soil and greenery visible through the cutaway belong
## to this place. Mutable trees, resource nodes, buildings and actors stay
## out of the plate. The playable area still uses its real-time painting.
func permits_lighting()->bool:return false
func _draw()->void:
	if not world or not started:return
	var details:Array=[]
	_prepare_seasonal_scenery(details)
	for prop:Dictionary in world.props:
		if prop.has("yard_key"):details.append(prop)
	details.sort_custom(func(a,b):return a.pos.y<b.pos.y)
	for p:Dictionary in details:
		if p.has("woodland_id") or not p.has("plant_kind") and not p.has("yard_key"):continue
		if p.has("native_visual"):draw_visual_prop(p)
		elif p.has("furnishing"):world.draw_furnishing(self,p.furnishing,p.pos)
