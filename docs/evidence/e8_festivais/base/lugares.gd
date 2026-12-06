extends SceneTree
## Surveys the walkable floor and landmarks of the release scene. This
## prepares regions directly and is separate from the InputEvent routes.
const Shutdown := preload("res://tests/scene_shutdown.gd")
const REGIONS := ["farm","town","lake","forest","stone","grove","marsh","farm_house"]
const GRID := 8
const Geometry := preload("res://scripts/visual_prop_geometry.gd")
const Space := preload("res://scripts/visual_space.gd")
var game: Node
var scene: Node
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")

func _initialize() -> void:
	run.call_deferred()

func export_value(value: Variant) -> Variant:
	match typeof(value):
		TYPE_VECTOR2,TYPE_VECTOR2I:
			if not Vector2(value).is_finite(): return null
			return [snapped(value.x,0.001),snapped(value.y,0.001)]
		TYPE_RECT2,TYPE_RECT2I:
			return export_value(value.position) + export_value(value.size)
		TYPE_ARRAY,TYPE_PACKED_VECTOR2_ARRAY,TYPE_PACKED_STRING_ARRAY,TYPE_PACKED_INT32_ARRAY:
			var list := []
			for item: Variant in value:
				list.append(export_value(item))
			return list
		TYPE_DICTIONARY:
			var row := {}
			for key: Variant in value:
				row[str(key)] = export_value(value[key])
			return row
		TYPE_OBJECT,TYPE_CALLABLE,TYPE_SIGNAL,TYPE_COLOR:
			return null
		TYPE_FLOAT:
			return value if is_finite(value) else null
	return value

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		push_error("É necessário um perfil isolado e uma saída para a planta.")
		quit(2)
		return
	scene = load("res://scenes/release.tscn").instantiate()
	scene.save_directory = "user://e8_lugares"
	root.add_child(scene)
	scene.set_process(false)
	game = root.get_node("Game")
	game.new_game()
	scene.started = true
	scene.ui.close()
	var success := true
	for region: String in REGIONS:
		var world: Node = scene.world
		scene.set_region(region,Vector2(790,500),false)
		if world.region != region:
			success = false
			continue
		var tiles := []
		for y: int in range(0, int(world.bounds.y), GRID):
			var line := ""
			for x: int in range(0,int(world.bounds.x), GRID):
				var point := Vector2(x+GRID/2,y+GRID/2)
				if world.walkable(point):
					line += "."
				elif world.water_at(point):
					line += "~"
				else:
					line += "#"
			tiles.append(line)
		var props := []
		for prop: Dictionary in world.props:
			var object := prop.duplicate()
			if prop.has("native_visual"):
				object.visual_rect = Geometry.alpha_bounds(prop.native_visual, prop.pos, Space.WORLD_SCALE)
			elif prop.has("size"):
				object.visual_rect = Rect2(prop.pos-Vector2(prop.size.x/2,prop.size.y),prop.size)
			object.erase("native_visual")
			props.append(object)
		var fields := {"region":region, "extent":world.bounds,"step":GRID,"points":tiles,"props":props,
			"portals":world.portals,"obstacles":world.obstacles,"resources":world.resources,"exits":world.exits,
			"interactions":world.interactions,"layout":world.layout,"decks":world.decks,
			"surfaces": world.surface_meshes,"woodland_sites":world.woodland_sites}
		var target := FileAccess.open(output.path_join(region+".json"),FileAccess.WRITE)
		if target == null:
			success = false
			continue
		target.store_string(JSON.stringify(export_value(fields))+"\n")
		target.close()
		print("%s · %d marcos e %d volumes sólidos" % [region,props.size(),world.obstacles.size()])
	var teardown := await Shutdown.shutdown(self,scene)
	quit(0 if teardown.released and success else 1)
