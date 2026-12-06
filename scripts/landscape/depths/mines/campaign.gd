extends "res://scripts/landscape/depths/campaign.gd"
const QuarryWorld:=preload("res://scripts/landscape/depths/mines/world.gd")

func create_world()->ValeWorld:
	if expanded_exteriors:
		ValleyFlora.prepare()
		BranchWind.prepare()
		return QuarryWorld.new()
	return super()

func _rock_gallery()->QuarryWorld.Strata:
	if world is QuarryWorld:
		var item:QuarryWorld.Strata=world.gallery
		if item and item.visible:return item
	return null

func draw_dungeon_stair(marker:Dictionary)->void:
	var item:=_rock_gallery()
	if item:item.stairs(self,marker)
	else:super(marker)

func draw_mine_chest(at:Vector2)->void:
	var item:=_rock_gallery()
	if item:item.chest(self,at)
	else:super(at)

func _draw_abyss_last(marker:Dictionary)->void:
	var item:=_rock_gallery()
	if item:item.last(self,marker.pos,_abyss_final_secured())
	else:AbyssVisuals.draw_final_landmark(self,marker.pos,world.data.biome,_abyss_final_secured())

func _draw_mine_hazard()->void:
	var site:Dictionary=world.aurora_hazard
	if site.is_empty():return
	var item:=_rock_gallery()
	if item:
		var sign:String=["fracture","voltage","fiber"][int(site.band)]
		if sign=="voltage" and site.vertical:sign="voltage_v"
		var area:Rect2=item.gear.frames[sign]
		item.gear.draw(self,sign,Vector2(site.position)+Vector2(0,area.size.y*.5),Color(.86,.84,.81))
		# Preserve the precise extent, charge arc and burst as soon as a
		# tell begins. Accessibility users have these shapes at all times.
		if not item.labels and not is_finite(site.started) and elapsed-float(site.burst)>=AuroraHazard.AFTERSHOCK:
			return
	AuroraHazard.draw(self,site,elapsed)

func draw_mineral(resource:Dictionary)->void:
	var item:=_rock_gallery()
	if item and not Game.removed.has(resource.id):
		var stone:=Vector2(resource.pos)
		item.gear.contact(self,stone+Vector2(1,10),29.)
		var scrap:="scrap_silver"
		if resource.kind=="copper":scrap="scrap_copper"
		elif resource.kind=="crystal":scrap="scrap_mint"
		item.gear.draw(self,scrap,stone+Vector2(0,15),Color(.8,.73,.71,.34))
	super(resource)
