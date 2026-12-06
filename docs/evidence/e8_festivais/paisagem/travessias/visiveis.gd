extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Only for generating an optional render prefetch queue. Captures exact
## filenames of props for each region and season from the main renderer.
const PAINTINGS="res://assets/art/landscape/terrain/%s.res"
const Places:=preload("res://scripts/festivals/catalog.gd")
var scopes:Dictionary
var cost:Dictionary

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	scene=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://textures"
	root.add_child(scene)
	game=root.get_node("Game")
	game.new_game()
	game.pet=true
	scene.started=true
	scene.ui.close()
	for region:String in SITES:
		for season in 4:
			game.day=season*14+1
			game.minutes=705
			scopes[region+str(season)]=await measure(region)
	for id:String in Places.ids():
		var info:=Places.get_event(id)
		game.day=Places.date_in_year(info)
		game.minutes=info.opens+13
		scopes[id]=await measure(info.region)
	var homes=load("res://scripts/landscape/rooms/library.gd")
	var steps=load("res://scripts/landscape/rooms/yard/renderer.gd")
	var first="res://assets/art/landscape/light/rooms/glass.res"
	for home:String in homes.ROOMS:
		var base:=home.trim_suffix("_1").trim_suffix("_2")
		var model:Dictionary=homes.ROOMS[home]
		var level:=0 if base==home else int(home.right(1))
		var layout:Dictionary=scene.world.build_interior_plan(base,level)
		for i in 4:
			var refs:Array[String]=[model.path,steps.garden_path(home,i),steps.BASE]
			if model.windows_path:refs.append(model.windows_path)
			if model.windows_path:refs.append(first)
			for prop:Dictionary in layout.props:
				if prop.has("furniture"):refs.append(prop.furniture.path)
			for path:String in refs:
				if not cost.has(path):
					var tex:=load(path) as Texture2D
					cost[path]=tex.get_width()*tex.get_height()*4
			scopes[home+str(i)]=refs
	var output_file:=FileAccess.open(output.path_join("usos.json"),FileAccess.WRITE)
	output_file.store_string(JSON.stringify({"scopes":scopes,"cost":cost}))
	output_file.close()
	var teardown:=await Shutdown.shutdown(self,scene)
	quit(0 if teardown.released else 1)

func measure(region:String)->Array[String]:
	var need:Array[String]=[]
	scene.set_region(region,SITES[region],false)
	resize_to(Vector2i(scene.world.bounds))
	for i in 5:
		await process_frame
		await RenderingServer.frame_post_draw
	var field:=PAINTINGS % region
	need.append(field)
	var paints:Resource=load(field)
	var bytes:=0
	for part in ["field","climate","traces","paints"]:
		bytes+=int(paints.byte_count(part))
	cost[field]=bytes
	for name_:String in (["seasons","ripples"] if paints.water else ["seasons"]):
		var path:=PAINTINGS % name_
		var atlas:=load(path) as Texture2D
		need.append(path)
		cost[path]=atlas.get_width()*atlas.get_height()*4
	for path:String in scene.art.textures:
		if not (path.begins_with("res://assets/art/landscape/") or path.begins_with("res://assets/art/festivals/") or path.begins_with("res://assets/art/tile_resources_v1/") or path.ends_with("/arch_02_clean.png")):continue
		var t:=scene.art.textures[path] as Texture2D
		if not t:continue
		need.append(path)
		cost[path]=t.get_width()*t.get_height()*4
	return need
