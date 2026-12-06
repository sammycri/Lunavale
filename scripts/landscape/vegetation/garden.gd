extends RefCounted
const Flora:=preload("res://scripts/landscape/vegetation/flora.gd")
const Trees:=preload("res://scripts/woodland.gd")
const Geometry:=preload("res://scripts/visual_prop_geometry.gd")
const Grid:=preload("res://scripts/world_grid.gd")
const FARM=Flora.FARM_PLANTS
const PROTECTED:=["orchard","bloom"]
const STAND:=192

var region:=""
var season:=-1
var skirts:Array[Dictionary]=[]
var trunks:Array[Dictionary]=[]
var orchard:Array[Dictionary]=[]
var _beds:Dictionary
var _visible:Array[Dictionary]=[]
var _visible_area:=Rect2()
var _plot_count:=-1


func clear()->void:
	region=""
	season=-1
	skirts.clear()
	trunks.clear()
	orchard.clear()
	_beds.clear()
	_visible.clear()
	_visible_area=Rect2()
	_plot_count=-1


func install(w:Node)->void:
	Flora.prepare()
	if not Flora.maps.has(w.region):return
	region=w.region
	season=Game.season_index()
	var layout:Dictionary=Flora.maps[region]
	var established:Dictionary=layout.kept
	var inside:=Rect2(Vector2.ZERO,w.bounds)
	for plant:Dictionary in w.props:
		var tag:=str(plant.get("visual_id",plant.get("asset","")))
		var low:=tag in Flora.LOW_TAGS
		if not low and not tag in Flora.TREE_TAGS:continue
		var id:=str(established.get(Vector2i((plant.pos as Vector2).round()),"laurel" if low else "oak"))
		if low:plant.visual_id="brush"
		if tag==FARM.APPLE_ID:
			orchard.append(plant)
			plant["orchard_index"]=_which_apple(plant.pos)
			id=apple_kind(plant.orchard_index)
		_dress(plant,id)
		trunks.append(plant)
	for family:String in layout:
		if family=="kept":continue
		for slot:Array in layout[family]:
			var id:=str(slot[0])
			var spec:=Flora.model(id,season)
			var tree:=bool(spec.tree)
			var at:=Vector2(slot[1],slot[2])
			var solid:=tree and inside.has_point(at)
			if w.navigation_only and not solid:continue
			if solid and owns_soil(at):continue
			var cuttable:=solid and region in Trees.REGIONS and (region=="farm" or family not in PROTECTED)
			var prop:Dictionary={"visual_id":("forest_tree" if cuttable else "ornamental_tree") if tree else "brush",
				"pos":at,"sort_y":at.y,"footprints":[],"occlusion_alpha":1.0,"flora_group":family}
			if family=="deep":prop["canopy_tint"]=Color("#c9d6d5")
			elif family=="foot":prop["canopy_tint"]=Color("#acc5bb")
			_dress(prop,id)
			if not tree:
				_add_bed(prop)
				continue
			if solid:
				# The root stays put when the leaves or snow change shape.
				var foot:=Trees.foot_rect(at)
				prop.footprints=[foot]
				w.obstacles.append(foot)
			w.props.append(prop)
			trunks.append(prop)
	w.navigation_revision+=1


func planted(w:Node,cell:Vector2i)->void:
	var k:=Trees.id_for(w.region,cell)
	if not w.woodland_sites.has(k):return
	var plant:Dictionary=w.woodland_sites[k]
	_dress(plant,"shelter_oak" if (cell.x*7+cell.y)%3 else "oak")
	trunks.append(plant)


func owns_soil(at:Vector2)->bool:
	if region!="farm":return false
	var cell:=Grid.cell_at(at)
	var key:="%d,%d"%[cell.x,cell.y]
	return Game.plots.has(key) or Game.farm_sprinklers.has(key) or int(Game.woodland_trees.get("farm:"+key,{}).get("planted",0))>0


func _dress(prop:Dictionary,id:String)->void:
	var spec:=Flora.model(id,season)
	prop["native_visual"]=spec
	prop["plant_kind"]=id
	var rect:=Rect2((prop.pos-spec.pivot).round(),spec.size)
	prop["leaf_rect"]=rect
	prop["canopy_bounds"]=rect.grow(maxf(8,.07*rect.size.y))
	var at:Vector2=prop.pos
	prop["wind_phase"]=at.x*.012+at.y*.008


func _add_bed(prop:Dictionary)->void:
	var cell:=lot(prop.pos)
	if not _beds.has(cell):_beds[cell]=[]
	_beds[cell].append(prop)
	skirts.append(prop)


func _which_apple(foot:Vector2)->int:
	# Orchard actions are slightly in front of each trunk's foot.
	var best:=INF
	var chosen:=-1
	for index in range(FARM.ORCHARD_SITES.size()):
		var d:=foot.distance_squared_to(FARM.ORCHARD_SITES[index])
		if d<best:
			best=d
			chosen=index
	return chosen


func apple_kind(site:int)->String:
	if season==0:return "blush_tree"
	if site>=0 and Game.orchard_status(site).success:return "orchard_apple"
	return "orchard_empty"


func sync()->bool:
	if not region:return false
	var change:=season!=Game.season_index()
	if change:
		season=Game.season_index()
		for plant in trunks:_dress(plant,plant.plant_kind)
		for plant in skirts:_dress(plant,plant.plant_kind)
		_visible_area=Rect2()
	for fruit in orchard:
		var id:=apple_kind(fruit.orchard_index)
		if fruit.plant_kind!=id:
			_dress(fruit,id)
			change=true
	return change


static func lot(pt:Vector2)->Vector2i:
	return Vector2i(floori(pt.x/STAND),floori(pt.y/STAND))


func _on_cultivated_land(shape:Rect2)->bool:
	if region!="farm" or _plot_count==0:return false
	var start:=Grid.cell_at(shape.position)
	var finish:=Grid.cell_at(shape.end)
	for y in range(start.y,finish.y+1):
		for x in range(start.x,finish.x+1):
			var key:="%d,%d"%[x,y]
			if Game.plots.has(key) or Game.farm_sprinklers.has(key):return true
	return false


func append_visible(ordered:Array,view:Rect2,falling:Dictionary)->void:
	if not region:return
	var plot_count:=Game.plots.size()+Game.farm_sprinklers.size() if region=="farm" else 0
	if _plot_count!=plot_count or not _visible_area.encloses(view):
		_plot_count=plot_count
		_visible_area=view.grow(42)
		_visible.clear()
		var start:=lot(_visible_area.position-Vector2(90,20))
		var finish:=lot(_visible_area.end+Vector2(90,72))
		for y:int in range(start.y,finish.y+1):
			for x:int in range(start.x,finish.x+1):
				var cells:Array=_beds.get(Vector2i(x,y),[])
				for plant:Dictionary in cells:
					if season==3 and plant.plant_kind=="lily_pad":continue
					if (plant.canopy_bounds as Rect2).intersects(_visible_area) and not _on_cultivated_land(plant.leaf_rect):_visible.append(plant)
	var size:=0
	for i:int in ordered.size():
		var plant:Dictionary=ordered[i]
		if plant.has("plant_kind") and not view.intersects(plant.canopy_bounds):
			if falling.is_empty() or not falling.has(plant.get("woodland_id","")):continue
		ordered[size]=plant
		size+=1
	ordered.resize(size)
	for plant in _visible:
		if view.intersects(plant.canopy_bounds):ordered.append(plant)



