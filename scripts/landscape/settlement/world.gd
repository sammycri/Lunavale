extends "res://scripts/landscape/terrain/world.gd"
const Settlement := preload("res://scripts/landscape/settlement/facades.gd")


const Signs := preload("res://scripts/landscape/settlement/signs.gd")

func add_visual_prop(id: String, entry: Dictionary, pivot: Vector2, solid: bool = true) -> Dictionary:
	if id in ["aurora_entrance","abyss_entrance"]:
		var replacement:=Settlement.entry("aurora" if id=="aurora_entrance" else "abyss")
		var passage:Array=entry.passage_native.duplicate()
		passage[0] += replacement.pivot_native[0]-entry.pivot_native[0]
		passage[1] += replacement.pivot_native[1]-entry.pivot_native[1]
		# Depth belongs to the far side of the vestibule. The hero can
		# stand on its stair in front of a still-locked portal.
		replacement.sort_offset_native=entry.sort_offset_native
		replacement.passage_native=passage
		replacement.footprints_native=entry.footprints_native
		entry=replacement
	var result:=super.add_visual_prop(id,entry,pivot,solid)
	if result.success and entry.has("building_art"):
		props[-1]["settlement"] = Settlement.profile(props[-1])
	return result

func use_painted_signs()->bool:
	return Signs.REGIONS.has(region)

func draw_painted_sign(canvas:CanvasItem, at:Vector2, mark:Dictionary)->Vector2:
	return Signs.plate(canvas,at,region,mark)

func draw_painted_gate(canvas:Node2D,prop:Dictionary,is_open:bool)->void:
	Signs.gate(canvas,prop,is_open)

const Yards := preload("res://scripts/landscape/settlement/yards.gd")
var yards := Yards.new()

## Apply new architecture AFTER sampling the world's stable resource IDs.
## Daily collectibles still go through the original series of random draws.
func build_outdoors() -> void:
	super.build_outdoors()
	for i in range(props.size()-1,-1,-1):
		var item:Dictionary=props[i]
		var id:String=str(item.get("visual_id",""))
		if item.get("asset")=="fence" and region in ["town","lake"]:
			for shape:Rect2 in item.get("footprints",[]):
				obstacles.erase(shape)
			props.remove_at(i)
			continue
		if Settlement.IDENTITIES.has(id):
			var key:String=Settlement.IDENTITIES[id]
			if id=="farm_house":
				key=["house","house_breakfast","house_studio"][Game.house_level]
			_refit(item,key)
	yards.install(self)
	_fit_forage()

func _refit(old:Dictionary,key:String)->void:
	var source:=Settlement.entry(key)
	var pivot:Vector2=old.pos
	var opening:Dictionary={}
	if key=="tides":
		old["door_sill"]=RegionalBuildings.MARSH_SILL
	if old.has("door_sill"):
		opening=Facades.with_door(str(old.visual_id),region,source,old.door_sill)
		pivot=opening.pivot
		source=opening.entry
	var result:=add_visual_prop(old.visual_id,source,pivot,not old.footprints.is_empty())
	if not result.success:
		push_error("Não foi possível montar a fachada "+key)
		return
	for shape:Rect2 in old.footprints:
		obstacles.erase(shape)
	var replacement:Dictionary=props.pop_back()
	old.merge(replacement,true)
	if not opening.is_empty():
		old["tile_reservation"]=opening.reservation
		if _facade_doors.has(old.visual_id) or key=="tides":
			_facade_doors[old.visual_id]=opening
		for portal:Dictionary in portals:
			if (portal.trigger as Rect2).has_point(old.door_sill):
				portal.trigger=opening.threshold
				break

func _fit_forage()->void:
	var occupancy:Dictionary={}
	for resource:Dictionary in resources:
		var cells:=Grid.footprint(resource)
		for row in cells.size.y:
			for col in cells.size.x:
				occupancy[cells.position+Vector2i(col,row)]=true
	for resource:Dictionary in resources:
		var cell:Vector2i=Grid.cell_at(resource.pos)
		if Grid.footprint(resource).size!=Vector2i.ONE:
			continue
		var solid:=ResourceGeometry.supports(str(resource.kind))
		var tile:=Grid.rect(cell)
		var free:=_ground_walkable(resource.pos)
		if free and solid:
			for base:Rect2 in obstacles:
				if tile.intersects(base):
					free=false
					break
		if free:continue
		var dest:=_nearby_site(cell,occupancy)
		if dest==cell:continue
		occupancy.erase(cell)
		occupancy[dest]=true
		var pos:Vector2=resource.pos
		resource.tile_origin=dest
		resource.pos=Grid.rect(dest).get_center()
		if forage_icons.has(pos):
			forage_icons[resource.pos]=forage_icons[pos]
			forage_icons.erase(pos)

func _nearby_site(cell:Vector2i,occupied:Dictionary)->Vector2i:
	for radius in range(1,9):
		for delta in range(-radius,radius):
			for offset:Vector2i in [Vector2i(delta,-radius),Vector2i(radius,delta),Vector2i(-delta,radius),Vector2i(-radius,-delta)]:
				var next:=cell+offset
				if occupied.has(next) or not _resource_tile_available(next):continue
				if region=="farm":
					var address:=FarmSupplies.key(next)
					if Game.plots.has(address) or Game.farm_sprinklers.has(address):continue
				return next
	return cell

func draw_furnishing(canvas: CanvasItem,kind:String,at:Vector2)->void:
	if kind.begins_with(Yards.PREFIX):
		yards.draw(canvas,kind,at)
	elif kind=="board" and region=="town":
		var board:=canvas.art.motion_texture(Settlement.Library.ART.bulletin.path) as Texture2D
		if board:canvas.draw_texture_rect(board,Rect2(at-Vector2(29,55),Vector2(59,55)),false)
	elif kind==TownSquare.GARDEN_BED:
		var planted_day:=int(Game.flags.get(TownSquare.GARDEN_PLANTED_DAY,0))
		Yards.garden_bed(canvas,at,TownSquare.garden_stage(Game.day,planted_day,Game.completed_sides.has(TownSquare.GARDEN_REQUEST)))
	elif kind==TownSquare.WELL_BUCKET:
		Yards.item(canvas,"pail",at)
		if Game.reward_receipts.has(TownSquare.WELL_REPAIR_RECEIPT):
			Yards.item(canvas,"hook",at+Vector2(-7,-5),Vector2(7,9))
	elif kind==OtavioStation.RAIL_ID:
		Yards.item(canvas,"rail_a",at+Vector2(-23,0))
		Yards.item(canvas,"rail_c",at+Vector2(22,0))
		Yards.item(canvas,"peg_b",at+Vector2(45,0))
	else:
		super.draw_furnishing(canvas,kind,at)




func _draw_garden(at:Vector2,size:Vector2,_style:int)->void:
	Yards.item(self,"starts",at+size*Vector2(.5,1),size+Vector2(0,8))

func _draw_regional_details(canvas:Node2D)->void:
	super._draw_regional_details(canvas)
	if region=="grove" and has_painted_terrain():
		for bed:Vector2 in GARDEN_BEDS:
			Yards.item(canvas,"starts",bed+Vector2(36,27),Vector2(72,33))


func configure(next_region:String,next_floor:int=1,is_endless:bool=false)->void:
	super.configure(next_region,next_floor,is_endless)
	_fit_tidal_door()

func sync_tidal_cottage_door()->void:
	super.sync_tidal_cottage_door()
	_fit_tidal_door()

func _fit_tidal_door()->void:
	if region!="marsh" or not _facade_doors.has(RegionalBuildings.TIDAL_HOME):
		return
	for portal:Dictionary in portals:
		if portal.target==TidalCottage.AREA:
			portal.trigger=_facade_doors[RegionalBuildings.TIDAL_HOME].threshold
			return

const Enamel:=preload("res://scripts/landscape/settlement/emblems/draw.gd")
var sign_pass:=false
var sign_queue:Array=[]
func draw_local_symbol(canvas:CanvasItem,center:Vector2,mark:Dictionary)->bool:
	if not use_painted_signs():return false
	return Enamel.draw(canvas,center,mark)

func begin_sign_depth(order:Array)->void:
	if not use_painted_signs():return
	sign_queue=order
	sign_pass=true

func end_sign_depth()->void:
	sign_pass=false
	sign_queue=[]

func stage_route(at:Vector2,mark:Dictionary,alpha:float)->bool:
	if not sign_pass:return false
	sign_queue.append({"route_sign":mark,"pos":at,"alpha":alpha})
	return true
func roadside_position(route:Dictionary,original:Vector2)->Vector2:
	if region=="forest" and route.edge=="north":return Vector2(844,203)
	return original

