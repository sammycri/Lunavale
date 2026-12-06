extends "res://docs/evidence/e8_festivais/base/lugares.gd"

const OUTSIDE := ["farm","town","lake","forest","stone","grove","marsh"]
const TREE_IDS := ["forest_tree","ornamental_tree","apple_tree","farm_orchard_apple","whispering_fig"]
var tree_paths:Dictionary
var missing:PackedStringArray


func run() -> void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or not output:
		quit(2)
		return
	var mode:="release"
	for arg:String in OS.get_cmdline_user_args():
		if arg.begins_with("--candidate="):mode=arg.trim_prefix("--candidate=")
	var script:Script=preload("ensaio/candidata.gd").source(mode)
	scene=script.new()
	scene.save_directory="user://plant_survey"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	game.pet=true
	scene.started=true
	scene.ui.close()
	var rooms:Dictionary={}
	var exterior:Dictionary={}
	var mine:Dictionary={}
	var ids:Array=scene.world.NAMES.keys()
	for region:String in ids:
		if region=="mine":continue
		scene.set_region(region,Vector2(800,544),false)
		var w:Node=scene.world
		if w.region!=region:
			missing.append(region)
			continue
		var region_data:=_objects(w)
		if region in OUTSIDE:
			_map(w,region_data)
			exterior[region]=region_data
		else:
			rooms[region]=region_data
		await process_frame
	if "--homes" in OS.get_cmdline_user_args():
		for upgrade:int in [1,2]:
			game.house_level=upgrade
			scene.set_region("farm",Vector2(800,550),false)
			var home:=_objects(scene.world)
			_map(scene.world,home)
			exterior["farm"+str(upgrade)]=home
		game.house_level=0
	for level in range(1,13):
		scene.set_region("mine",Vector2.ZERO,false,level,false)
		var w:Node=scene.world
		mine[str(w.floor_index)]=_objects(w)
	game.set_flag("home")
	game.quest_index=GameContent.QUESTS.size()
	scene.set_region("stone",Vector2(1000,460),false)
	var abyss:Dictionary={}
	if game.prepare_abyss_expedition().valid:
		for floor_num:int in range(1,13):
			scene.set_region("mine",Vector2.ZERO,false,floor_num,true)
			if scene.world.is_abyss_expedition():
				var data:=_objects(scene.world)
				data["biome"]=scene.world.data.biome
				abyss[str(scene.world.floor_index)]=data
	if not abyss:missing.append("abyss")
	var survey:={"mode":mode,"abyss":abyss,"exterior":exterior,"rooms":rooms,"aurora":mine,"trees":tree_paths,"missing":missing}
	var file:=FileAccess.open(output.path_join("inventario.json"),FileAccess.WRITE)
	if not file:quit(1);return
	file.store_string(JSON.stringify(survey))
	file.close()
	print(exterior.size()," regiões, ",rooms.size()," interiores, ",mine.keys()," andares. Fora da amostra ",missing)
	scene.queue_free()
	await process_frame
	quit()


func _tally(out:Dictionary,key:String) -> void:
	out[key]=int(out.get(key,0))+1


func _objects(w:Node) -> Dictionary:
	var area:Dictionary={"bounds":export_value(w.bounds),"objects":{},"trees":[],"flora":[],
		"resources":{},"placed":[],"props":[],"actions":[],"portals":export_value(w.portals)}
	var props:Array=w.props.duplicate()
	if "garden" in w:props.append_array(w.garden.skirts)
	area["exits"]=export_value(w.exits)
	for obj:Dictionary in props:
		var key:=str(obj.get("visual_id",obj.get("asset","?")))
		var path:=str(obj.get("native_visual",{}).get("path",""))
		_tally(area.objects,key)
		var rect:=Rect2()
		if obj.has("native_visual"):rect=Geometry.alpha_bounds(obj.native_visual,obj.pos,Space.WORLD_SCALE)
		elif obj.has("size"):rect=Rect2(obj.pos-Vector2(obj.size.x*.5,obj.size.y),obj.size)
		var data:={"id":key,"pos":export_value(obj.pos),"rect":export_value(rect),"solid":export_value(obj.get("footprints",[]))}
		if key in TREE_IDS:
			tree_paths[path]=obj.native_visual
			data["wood"]=str(obj.get("woodland_id",""))
			data["art"]=path
			area.trees.append(data)
		else:
			if key in ["forest_understory","shrub","crop","brush","lia_host_plant_stand","lume_reed_bed"]:
				data["art"]=path
				area.flora.append(data)
			else:area.props.append(data)
	for obj:Dictionary in w.resources:
		_tally(area.resources,str(obj.kind))
		area.placed.append(export_value(obj))
	for action:Dictionary in w.interactions:area.actions.append(export_value(action))
	return area


func _map(w:Node,region_data:Dictionary)->void:
	var grid:Array=[]
	var soil:Array=[]
	var spacing:=8
	for y in range(spacing/2,int(w.bounds.y),spacing):
		var row:=""
		for x in range(spacing/2,int(w.bounds.x),spacing):
			var pt:=Vector2(x,y)
			if w.water_at(pt):row+="~"
			elif not w.walkable(pt):row+="#"
			elif w.distance_to_path(pt)<28:row+="+"
			else:row+="."
		grid.append(row)
	region_data["spacing"]=spacing
	region_data["grid"]=grid
	if w.region=="farm":
		for y in range(int(w.bounds.y/32)):
			var row:=""
			for x in range(int(w.bounds.x/32)):
				row += "." if w.can_cultivate(Vector2i(x,y)) else "#"
			soil.append(row)
		region_data["soil"]=soil



