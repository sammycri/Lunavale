extends "mapas.gd"
## Fingerprint all actors with the real tilemap, hazards and AI enabled.
const Foe:=preload("res://scripts/aurora_foe_attack.gd")
const OLD:="res://assets/art/enemies/enemies_animated_v2.png"

func digest(value:PackedByteArray)->String:
	var h:=HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(value)
	return h.finish().hex_encode()

func capture(tag:String)->void:
	if DisplayServer.get_name()=="headless" or scene.world.region!="mine":
		errors.append("GL mine needed "+tag)
		return
	var exact:="--current" in OS.get_cmdline_user_args()
	var kinds:Dictionary={}
	var content:PackedStringArray
	for actor:Dictionary in scene.enemies:
		var key:=Foe.variant(actor,scene.world.floor_index)
		kinds[key]=kinds.get(key,0)+1
		var frame:Dictionary=scene.enemy_draw_sample(actor,actor.kind,72. if actor.kind=="guardian" else 36.)
		var path:String=frame.get("path","")
		if path not in content:content.append(path)
		if exact and not path.ends_with("aurora_slime.png") and not scene.art.textures.has(path):
			errors.append("Missing preload "+path)
	if exact and scene.art.textures.has(OLD):
		errors.append("Legacy atlas at "+tag)
	var water:Node=scene.world.get("_pool_ripples")
	if is_instance_valid(water):
		water.set_process(false)
		water._clock=0.
	seed(10031)
	scene.elapsed=12.
	game.minutes=600
	resize_to(Vector2i(scene.world.bounds))
	var frames:PackedStringArray
	for wait:int in [1,17,37]:
		for i in wait:
			game.minutes=600
			scene._process(1./60.)
			if is_instance_valid(water):water._process(1./60.)
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		frames.append(digest(root.get_texture().get_image().get_data()))
	report[tag]={"roster":kinds,"sheets":Array(content),"frames":Array(frames)}
