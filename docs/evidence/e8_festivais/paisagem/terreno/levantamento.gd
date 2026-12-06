extends SceneTree
## Capture the traversal geometry directly from the expanded world.
const REGIONS := ["town","farm","forest","grove","lake","marsh","stone"]
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")

func _initialize() -> void:
	run.call_deferred()

func encode(value: Variant) -> Variant:
	match typeof(value):
		TYPE_VECTOR2,TYPE_VECTOR2I:
			return [value.x,value.y]
		TYPE_RECT2,TYPE_RECT2I:
			return [value.position.x,value.position.y,value.size.x,value.size.y]
		TYPE_PACKED_VECTOR2_ARRAY,TYPE_ARRAY:
			var a:=Array()
			for v in value:a.append(encode(v))
			return a
		TYPE_DICTIONARY:
			var d:={}
			for k in value:
				var item:Variant=encode(value[k])
				if item!=null:d[str(k)]=item
			return d
		TYPE_COLOR:
			return value.to_html(false)
		TYPE_NIL,TYPE_STRING,TYPE_BOOL,TYPE_FLOAT,TYPE_INT,TYPE_STRING_NAME:
			return value
		_: return null

func run() -> void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	var path:="res://scripts/landscape/world.gd" if "--completo" in OS.get_cmdline_user_args() else "res://scripts/festivals/world.gd"
	var world:Node2D=load(path).new()
	root.add_child(world)
	world.hide()
	var game:Node=root.get_node("Game")
	game.new_game()
	var report:Dictionary={}
	for region:String in REGIONS:
		world.configure(region)
		var props:Array=[]
		for o:Dictionary in world.props:
			var d:={}
			for key in ["pos","size","asset","visual_id","furnishing","footprints","contact","sort_y","ground","id","native_visual"]:
				if key=="native_visual":d["image"]=o.get("native_visual",{}).get("path","")
				elif o.has(key):d[key]=o[key]
			props.append(d)
		var info:Dictionary={
			"inlays":inlays(world,region), "bounds":world.bounds, "water":world.water_polygon, "layout":world.layout, "decks":world.decks,
			"surfaces":world.surface_meshes, "props":props,"portals":world.portals,"exits":world.exits,
			"interactions":world.interactions,"obstacles":world.obstacles}
		report[region]=encode(info)
	var file:=FileAccess.open(output.path_join("levantamento.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report))
	file.close()
	world.queue_free()
	await process_frame
	quit()

func inlays(world:Node2D,region:String) -> Dictionary:
	match region:
		"town":return world.TownSquare.SIGNPOSTS
		"lake":return world.Lakeshore.SIGNPOSTS
		"marsh":
			var signs:Dictionary=world.Marsh.TRAIL_SIGNS.duplicate()
			signs[world.Marsh.WEST_POST_ID]=world.Marsh.WEST_POST
			return signs
	return {}
