extends "res://scripts/festivals/campaign.gd"

const ValleyScene:=preload("res://scripts/landscape/world.gd")
const ValleyFlora:=preload("res://scripts/landscape/vegetation/flora.gd")
const BranchWind:=preload("res://scripts/landscape/vegetation/wind.gd")
const WoodCut:=preload("res://scripts/landscape/vegetation/timber.gd")
var _plant_weather:="clear"
var _plant_reduced:=false


func create_world()->ValeWorld:
	if expanded_exteriors:
		ValleyFlora.prepare()
		BranchWind.prepare()
		return ValleyScene.new()
	return super.create_world()


func _prepare_seasonal_scenery(ordered:Array)->void:
	super._prepare_seasonal_scenery(ordered)
	if world is not ValleyScene or not world.garden.region:return
	_plant_weather=Game.weather_kind()
	_plant_reduced=bool(preferences.values.reduced_effects)
	var view:=get_global_transform_with_canvas().affine_inverse()*get_viewport_rect()
	world.garden.append_visible(ordered,view,world.woodland_falls)


func update_occlusion(delta:float)->void:
	if world is ValleyScene and world.garden.sync():
		world.lighting_generation+=1
	super.update_occlusion(delta)


func _canopy_covers_body(tree:Dictionary,body:Rect2,weather:String)->bool:
	if not tree.has("plant_kind"):return super._canopy_covers_body(tree,body,weather)
	if hero.y>=float(tree.sort_y) or not (tree.canopy_bounds as Rect2).intersects(body):return false
	var spec:Dictionary=tree.native_visual
	var box:Rect2=tree.leaf_rect
	if tree.has("woodland_id"):
		var state:Dictionary=Game.woodland_trees.get(tree.woodland_id,{})
		if int(state.get("hp", Woodland.HIT_POINTS))==0:return false
		var progress:=Woodland.growth(int(state.get("planted",0)),Game.day)
		if progress<1.0:
			if progress<.63:return false
			spec=WoodCut.young(progress)
			box=Rect2((tree.pos-spec.pivot).round(),spec.size)
	var phase:=BranchWind.phase(tree.wind_phase,box.size,elapsed,weather,preferences.values.reduced_effects)
	return BranchWind.overlaps(ValleyFlora.matte(spec.path),box,phase,body)


func _canopy_mask(path:String)->BitMap:
	if path.begins_with("res://assets/art/landscape/vegetation/"):return ValleyFlora.matte(path)
	return super._canopy_mask(path)


func draw_farm_collectible(marker:Dictionary)->void:
	if not expanded_exteriors:
		super.draw_farm_collectible(marker)
	elif marker.get("kind")=="woodland" and Game.woodland_branches_ready(marker.tree):
		var item:=ValleyFlora.model("wood")
		var size:Vector2=(item.size*.67).round()
		draw_texture_rect_region(ValleyFlora.sprays.sheet,Rect2((marker.pos-size*.5).round(),size),item.spot)


func draw_field_resource(resource:Dictionary)->void:
	if not expanded_exteriors or resource.kind not in ValleyFlora.ITEMS:
		super.draw_field_resource(resource)
		return
	var item:=ValleyFlora.model(resource.kind)
	var p:Vector2=resource.pos
	var rect:=Rect2((p-item.size*.5).round(),item.size)
	draw_set_transform(p.round()+Vector2(0,8),0,Vector2(1,.27))
	draw_circle(Vector2.ZERO,10,Color(.08,.13,.14,.21))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(ValleyFlora.sprays.sheet,rect,item.spot)


func _plant_tint(plant:Dictionary)->Color:
	return Color(plant.get("canopy_tint",Color.WHITE),float(plant.get("occlusion_alpha",1.0)))


func _rustle(plant:Dictionary,step:int)->int:
	if _plant_reduced:return 0
	var at:Vector2=plant.pos
	if walking and at.distance_squared_to(hero)<19*19:
		plant["disturbed_at"]=elapsed
		plant["rustle_side"]=-1 if hero.x>at.x else 1
	if plant.has("disturbed_at"):
		var dt:=elapsed-float(plant.disturbed_at)
		if dt>.42:
			plant.erase("disturbed_at")
		else:
			step+=roundi(21*float(plant.rustle_side)*maxf(0.0,1-dt/.42)*cos(dt*11.93))
	return clampi(step,BranchWind.MINIMUM,BranchWind.MAXIMUM)


func draw_visual_prop(plant:Dictionary)->void:
	if not plant.has("plant_kind"):
		super.draw_visual_prop(plant)
		return
	var spec:Dictionary=plant.native_visual
	var box:Rect2=plant.leaf_rect
	var phase:=BranchWind.phase(plant.wind_phase,box.size,elapsed,_plant_weather,_plant_reduced)
	var tint:=_plant_tint(plant)
	if not spec.tree:
		phase=_rustle(plant,phase)
		if box.size.y>=36 and hero.y<float(plant.sort_y) and box.grow(5).has_point(hero-Vector2(0,12)):
			tint.a=.52
		BranchWind.small(self,ValleyFlora.sprays.sheet,spec.spot,box,phase,tint)
		return
	BranchWind.draw(self,art.motion_texture(spec.path),box,phase,tint)


func draw_woodland_tree(tree:Dictionary)->void:
	if not tree.has("plant_kind"):
		super.draw_woodland_tree(tree)
		return
	var id:String=tree.woodland_id
	var state:Dictionary=Game.woodland_trees.get(id,{})
	if state.is_empty():
		draw_visual_prop(tree)
		return
	var hit:Dictionary=world.woodland_falls.get(id,{})
	var age:=elapsed-float(hit.get("start",-100.0))
	var spec:Dictionary=tree.native_visual
	var foot:Vector2=tree.pos
	var tint:=_plant_tint(tree)
	if int(state.hp)==0:
		var base:=ValleyFlora.model("stump")
		draw_texture_rect_region(ValleyFlora.sprays.sheet,Rect2((foot-base.pivot).round(),base.size),base.spot)
		if age<Woodland.FALL_SECONDS+Woodland.BREAK_SECONDS:
			WoodCut.fall(self,spec,art.motion_texture(spec.path),foot,age,float(hit.side),tint,Game.season_index(),_plant_reduced)
		return
	var progress:=Woodland.growth(int(state.planted),Game.day)
	if progress<1.0:
		var young:=WoodCut.young(progress)
		var shape:=Rect2((foot-young.pivot).round(),young.size)
		var step:=BranchWind.phase(tree.wind_phase,shape.size,elapsed,_plant_weather,_plant_reduced)
		BranchWind.draw(self,art.motion_texture(young.path),shape,step,tint)
		return
	draw_visual_prop(tree)
	WoodCut.mark(self,spec,foot,int(state.hp),tint)
	if age<.22 and not _plant_reduced:Woodland.draw_chips(self,foot+spec.cut,age,float(hit.side))

