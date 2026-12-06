extends RefCounted
## A public festival is signposted from dawn until the gathering closes.
## The pin describes the location and has no effect on transport permissions.
const Catalog = preload("catalog.gd")
const Art = preload("illustrations.gd")
const SEALS := {
	"post":"strand_bird", "linen":"strand_violet", "boats":"strand_mizzen",
	"stones":"strand_gong", "broth":"strand_teal", "return_fair":"old_berries",
	"light_night":"old_lamp", "marsh_vigil":"old_firefly", "root_celebration":"old_jade",
}


static func today(day:int,minute:float) -> Dictionary:
	if day<=0 or not is_finite(minute):return {}
	@warning_ignore("integer_division")
	var season:=((day-1)/Catalog.SEASON_DAYS)%4
	var date:=(day-1)%Catalog.SEASON_DAYS+1
	for e in Catalog.for_season(season,date,minute):
		if e.day!=date or minute>=e.closes:continue
		return {"id":str(e.id),"region":str(e.region),"name":str(e.name),"location":str(e.location),
			"state":"Em preparo" if minute<e.opens else "Em festa","hours":str(e.hours),
			"icon":Art.texture(SEALS[e.id])}
	return {}
