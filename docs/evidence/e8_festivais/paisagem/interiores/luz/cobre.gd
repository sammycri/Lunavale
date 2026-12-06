extends "res://docs/evidence/e8_festivais/paisagem/interiores/luz/capturar.gd"
func run()->void:
	if not start():quit(2);return
	await resize_to(Vector2(1080,738))
	game.home_decor={"farm_house":{}}
	select("farm_house",1)
	await shoot("vazio",1230)
	game.home_decor["farm_house"]={"kitchen_corner":"copper_lamp"}
	select("farm_house",1)
	await process_frame
	await RenderingServer.frame_post_draw
	var lighting:Node=scene.lightkit
	var active:bool=lighting.present and lighting.version==scene.world.lighting_generation
	if not active:errors.append("Stale generation before first redraw")
	var lamp:Rect2
	for piece:Dictionary in scene.world.props:
		if piece.get("asset")=="copper_lamp" and piece.has("furniture"):lamp=piece.furniture.rect
	if not lamp.has_area():errors.append("Fitting was lost")
	if lighting.field.wick_decor.size()!=1:errors.append("No light on first redraw")
	report["chama"]={"x":lamp.position.x,"y":lamp.position.y,"w":lamp.size.x,"h":lamp.size.y}
	await shoot("amanhecer",442)
	await shoot("cobre",1230)
	scene.preferences.values.reduced_effects=true
	await shoot("baixo_movimento",1230)
	scene.preferences.values.reduced_effects=false
	game.home_decor["farm_house"]={}
	select("farm_house",1)
	await shoot("guardado",1230)
	if not lighting.field.wick_decor.is_empty():errors.append("Unplaced lamp still emits")
	await finish()
