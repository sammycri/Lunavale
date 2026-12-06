extends "res://scripts/festivals/world.gd"
## Study subclass. The base world's physics, actions, route and water
## contracts stay active. The single canvas behind its objects owns color.
const Painting=preload("res://scripts/landscape/terrain/painting.gd")
const Ridge=preload("quarry.gd")
const Markers=preload("res://assets/art/landscape/terrain/markers.res")
const Lamps=preload("res://scripts/landscape/light/lamps.gd")
var _painted:Painting
var _ridge_active:=false

func configure(next_region:String,next_floor:int=1,is_endless:bool=false) -> void:
	_ridge_active=false
	if _painted:_painted.clear()
	super.configure(next_region,next_floor,is_endless)
	if region=="stone" and (has_painted_terrain() or (navigation_only and ResourceLoader.exists(Painting.path(region)))):
		Ridge.append_bases(obstacles)
		_ridge_active=true

func nearest_walkable(preferred:Vector2)->Vector2:
	if _ridge_active and not walkable(preferred):
		return super.nearest_walkable(Ridge.recover(preferred))
	return super.nearest_walkable(preferred)

func has_painted_terrain()->bool:
	return _painted!=null and _painted.visible

func set_water_light(night:float)->void:
	if not has_painted_terrain() or not _painted.colors.water:
		return
	if not _painted.lamp_registered:
		_painted.lamp_registered=true
		var place:=Vector2.INF
		var best:=INF
		for item:Dictionary in props:
			if str(item.get("lantern",""))!=region:continue
			for deck:Rect2 in decks:
				var d:=deck.get_center().distance_squared_to(item.pos)
				if d>=best:continue
				best=d
				place=Vector2(Lamps.wick(item).x,item.pos.y)
		if place.is_finite():_painted.painter.set_shader_parameter("lamp_at",place)
	_painted.painter.set_shader_parameter("lamp_glow",night)

func draw_furnishing(canvas:CanvasItem,kind:String,at:Vector2)->void:
	if has_painted_terrain() and region=="stone" and kind in [Quarry.LEDGE_ID,Quarry.ECHO_STONE_ID]:
		if kind==Quarry.LEDGE_ID and at.y<150.0 and at.x>1000:return
		var piece:=Rect2(0,5,30,47)
		if kind==Quarry.LEDGE_ID:
			piece=Rect2(36,23,72,29) if int(at.x)%7<3 else Rect2(116,27,72,25)
		var feet:=at+Vector2(0.0,2.0)
		canvas.draw_texture_rect_region(Markers,Rect2(feet-piece.size*Vector2(.5,1.),piece.size),piece)
		return
	super.draw_furnishing(canvas,kind,at)

func _install_raster_terrain(expansion:bool, season:int) -> bool:
	if not expansion or not ResourceLoader.exists(Painting.path(region)):
		return super._install_raster_terrain(expansion,season)
	if _painted==null:
		_painted=Painting.new()
		add_child(_painted)
	if not _painted.mount(region,Vector2i(bounds),season):
		return super._install_raster_terrain(expansion,season)
	var shore:PackedVector2Array=water_polygon
	return set_visual_terrain(func(_canvas:Node2D) -> void:pass,
		func(p:Vector2) -> bool:
			return not shore.is_empty() and Geometry2D.is_point_in_polygon(p,shore)
	)

func _draw_playfield_margin() -> void:
	if _painted==null or not _painted.visible:
		super._draw_playfield_margin()

func _draw_regional_details(canvas:Node2D) -> void:
	if not _painted or not _painted.visible:
		super._draw_regional_details(canvas)
		return
	match region:
		"farm","marsh":
			pass
		"stone":
			if Game.flag(Echoes.SIGNAL):
				for at:Vector2 in Quarry.ECHO_STONES:
					canvas.draw_circle(at+Vector2(0,5),5.0,Color("99768f"))
			OtavioStation.draw_yard(canvas)
		"town":
			School.draw_marks(canvas)
		"grove":
			if Game.flag(Leaves.SIGNAL):
				Leaves.draw_restored_entrance(canvas)
		"forest":
			SolShelter.draw_stakes(canvas)
		"lake":
			canvas.draw_texture_rect_region(Markers,Rect2(Lakeshore.NET_YARD+Vector2(-6,2),Vector2(80,30)),Rect2(192,20,80,30))
			if Game.flag(Waters.SIGNAL):
				Waters.draw_restored_shore(canvas)
			if Game.completed_sides.get(BoatWorkshop.REQUEST_ID, false):
				BoatWorkshop.draw_mooring(canvas)
		_:
			super._draw_regional_details(canvas)
