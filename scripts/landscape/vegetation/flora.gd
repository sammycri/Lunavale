extends RefCounted
## One native description for geometry, the seasonal image and its packed silhouette.
const DATA := "res://assets/art/landscape/vegetation/flora.json"
const ARRANGEMENT := "res://assets/art/landscape/vegetation/gardens.json"
const MASK_DATA := "res://assets/art/landscape/vegetation/leaf_masks.res"
const SPRAY_DATA := "res://assets/art/landscape/vegetation/sprays.res"
static var sprays:Resource
const Space := preload("res://scripts/visual_space.gd")
const FARM_PLANTS := preload("res://scripts/e3_farmstead.gd")
const TREE_TAGS := ["forest_tree","ornamental_tree","apple_tree","farm_orchard_apple","whispering_fig"]
const LOW_TAGS := ["shrub","forest_understory"]
const ITEMS := ["wood","flower","fiber","herb"]
static var species:Dictionary={}
static var maps:Dictionary={}
static var plants:Array[Dictionary]=[]
static var masks:Dictionary={}
static var masks_by_path:Dictionary={}


static func prepare() -> void:
	if not species.is_empty():return
	sprays=load(SPRAY_DATA)
	species=JSON.parse_string(FileAccess.get_file_as_string(DATA))
	var all_sites:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ARRANGEMENT))
	for region:String in all_sites:
		var loc:Dictionary={}
		var plan:Dictionary=all_sites[region]
		for record:Array in plan.get("kept",[]):
			loc[Vector2i(int(record[1]),int(record[2]))]=str(record[0])
		plan["kept"]=loc
		maps[region]=plan
	for season:int in 4:
		var table:Dictionary={}
		for id:String in species:
			var base:Dictionary=species[id]
			var baked:Dictionary=species[base.winter] if season==3 else base
			var spec:=baked.duplicate()
			if season==1:spec.path=base.get("summer",base.path)
			if season==2:spec.path=base.get("autumn",base.path)
			var full:=Vector2(baked.native_canvas[0],baked.native_canvas[1])
			var drawn:=(full*Space.WORLD_SCALE).round()
			var ratio:=drawn/full
			var p:=Vector2(baked.pivot_native[0],baked.pivot_native[1])*Space.WORLD_SCALE
			spec["tree"]=base.has("trunk_native")
			spec["pivot"]=p
			spec["size"]=drawn
			if not spec.tree: spec["spot"]=sprays.spots[spec.path]
			if baked.has("notch_native"):
				var cut:Array=baked.notch_native
				spec["cut"]=Vector2(cut[0],cut[1])*ratio-p
				spec["cut_width"]=roundf(cut[2]*ratio.x)
			table[id]=spec
		plants.append(table)


static func model(id:String,season:int=0)->Dictionary:
	return plants[clampi(season,0,3)].get(id,{})


static func matte(path:String)->BitMap:
	if masks.is_empty():
		var coverage:Resource=load(MASK_DATA)
		masks=coverage.by_species
		for season:Dictionary in plants:
			for obj:Dictionary in season.values():
				masks_by_path[obj.path]=masks[obj.name]
	return masks_by_path.get(path)

