extends "res://tests/test_point25_consumer01.gd"
## Read-only diagnostic of the retained first fixture failure.
func fixture(view: String,tier: int=0) -> Dictionary:
	var result: Dictionary=super.fixture(view,tier)
	if not result.is_empty():return result
	var diagnostic: Dictionary={"region":main.world.region,"configuration_error":main.world.configuration_error,"resource_count":main.world.resources.size(),"samples":[]}
	for resource: Dictionary in main.world.resources:
		if diagnostic.samples.size()>=4:break
		var cell: Vector2i=main.WorldGridScript.footprint(resource).position
		var origin: Vector2=Vector2(cell)*32+Vector2(6,16)-Vector2.RIGHT*25
		main.hero=origin;main.facing=Vector2.RIGHT;main.pointer_work_point=Vector2.INF
		diagnostic.samples.append({"resource":resource,"origin":origin,"walkable":main.world.walkable(origin),"plan":main.point25_preview(),"preview":main.mining_preview(),"occupancy":main.WorldGridScript.resource_at(main.world.resources,cell,game.removed),"LOS":main.world.has_line_of_sight(origin,main.WorldGridScript.center(cell),str(resource.id))})
	var file:=FileAccess.open(output+"/fixture_diagnostic01.json",FileAccess.WRITE);file.store_string(JSON.stringify(diagnostic,"\t",true,true));file.close()
	return result
