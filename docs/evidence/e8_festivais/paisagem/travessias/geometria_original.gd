extends "res://scripts/landscape/world.gd"
## Configuration without the movement query optimizations.
func use_legacy_ground()->bool:
	return true

func within_resource_path(p:Vector2)->bool:
	return distance_to_path(p)<10

func touches_water(p:Vector2)->bool:
	for offset:Vector2 in [Vector2.ZERO,Vector2(-BODY_HALF.x,-BODY_HALF.y),Vector2(BODY_HALF.x,-BODY_HALF.y),Vector2(-BODY_HALF.x,BODY_HALF.y),BODY_HALF]:
		if water_at(p+offset):return true
	return false
