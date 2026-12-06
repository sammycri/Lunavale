extends "mapas.gd"
## Paired, same-process timing from an empty actor set (except the hero).
## Compare name-based prep + first texture request with native preparation.
const LEGACY:="res://assets/art/enemies/enemies_animated_v2.png"
const SLIME:="res://assets/art/e2_route/aurora_slime.png"
const ORDER:=[false,true,true,false]
func old()->void:
	var ids:Array=[]
	for person:Dictionary in scene.available_npcs():
		if scene.prepare_base_resident_art(str(person.id)):
			ids.append(str(person.id))
	for foe:Dictionary in scene.enemies:
		var id: String = "crystal_crab" if foe.kind=="machine" else str(foe.kind)
		if id not in ids:ids.append(id)
	scene.art.prepare_actors(ids)

func capture(tag:String)->void:
	var paths:PackedStringArray
	for foe:Dictionary in scene.enemies:
		var sample:Dictionary=scene.enemy_draw_sample(foe,foe.kind,36.)
		if sample.path!=SLIME and sample.path not in paths:paths.append(sample.path)
	var data:Array=[]
	for i in 16:
		var current:bool=ORDER[i%4]
		scene.art.prepare_actors([])
		var cache:=ResourceLoader.has_cached(LEGACY)
		var start:=Time.get_ticks_usec()
		if current:scene._prepare_region_actors()
		else:old()
		var loaded:=Time.get_ticks_usec()-start
		for path:String in paths:
			if not scene.art.motion_texture(path):errors.append("Failed to acquire "+path)
		var done:=Time.get_ticks_usec()-start
		var pixels:=0
		if scene.art.textures.has(LEGACY):
			var size:Vector2=scene.art.textures[LEGACY].get_size()
			pixels=int(size.x*size.y)
		if current and pixels:errors.append("Legacy survived")
		data.append({"native":current,"load_ms":loaded*.001,"ready_ms":done*.001,"legacy_pixels":pixels,"cached_before":cache})
	report[tag]=data
	print(tag)
	await process_frame

