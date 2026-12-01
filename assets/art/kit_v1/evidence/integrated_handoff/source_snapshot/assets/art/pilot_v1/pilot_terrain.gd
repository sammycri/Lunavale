class_name DirectionPilotTerrain
extends RefCounted
## Authored corner fields, rendered with original PixelLab Wang rectangles.
## No texture fabrication, random prop scattering, or per-object scale correction.
const Catalog := preload("res://assets/art/pilot_v1/pilot_catalog.gd")
const STEP := 32.0 * Catalog.WORLD_SCALE
const GRASS_BASE := Color("6a6b41") # Most common original grass pixel:931/1024; no source edit.
const GRASS_GROUPS := [Vector3(130,178,110),Vector3(820,182,118),Vector3(624,466,105)]
const WATER_COLORS := [Color("27494b"),Color("3c5550"),Color("426e69"),Color("588e85"),Color("76a79b")]
# Authored uneven shore: no isolated vertex that creates a cross-shaped bulge.
const POND_ROWS := {8:Vector2i(29,32),9:Vector2i(27,33),10:Vector2i(27,33),11:Vector2i(27,32),12:Vector2i(28,31)}
const PATHS := [
	[Vector2(252,282),Vector2(252,352),22.0],
	[Vector2(496,282),Vector2(496,352),22.0],
	[Vector2(252,352),Vector2(537,352),25.0],
	[Vector2(282,352),Vector2(282,486),22.0],
	[Vector2(537,352),Vector2(537,490),23.0],
	[Vector2(537,352),Vector2(704,306),18.0]]
static var _rects: Dictionary = {}
static var _water_masks: Dictionary = {}
static var _water_edges := PackedVector2Array()

static func tile_rects(id: String) -> Dictionary:
	if _rects.has(id): return _rects[id]
	var data := Catalog.definition(id)
	var path := str(data.get("metadata", ""))
	if path.is_empty() or not FileAccess.file_exists(path): return {}
	var metadata: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var rectangles: Dictionary = {}
	for tile: Dictionary in metadata.tileset_data.tiles:
		var mask := 0
		for index in 4:
			if tile.corners[["NW","NE","SW","SE"][index]]=="upper": mask|=1<<index
		var box: Dictionary = tile.bounding_box
		rectangles[mask]=Rect2(box.x,box.y,box.width,box.height)
	_rects[id]=rectangles
	return rectangles

static func path_grass(vertex: Vector2) -> bool:
	for segment: Array in PATHS:
		var near := Geometry2D.get_closest_point_to_segment(vertex,segment[0],segment[1])
		if vertex.distance_to(near)<float(segment[2]): return false
	return true

static func pond_grass(vertex: Vector2) -> bool:
	var row := roundi(vertex.y)
	if not POND_ROWS.has(row): return true
	var span: Vector2i=POND_ROWS[row]
	return vertex.x<span.x or vertex.x>span.y

static func mask_at(cell: Vector2i, pond: bool = false) -> int:
	var mask := 0
	var offsets := [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]
	for index in 4:
		var vertex := Vector2(cell+offsets[index])
		var grass := pond_grass(vertex) if pond else path_grass(vertex*STEP)
		if grass: mask|=1<<index
	return mask

static func wet(world_point: Vector2) -> bool:
	if Catalog.texture("water_tiles")==null: return false
	# Exact atlas rectangles and observed water colors are sampled once, never per move.
	# Majority3x3 fills tiny ripple gaps with at most1native pixel shoreline tolerance.
	if _water_masks.is_empty(): _build_water_masks()
	var cell_point := world_point/STEP
	var cell := Vector2i(floori(cell_point.x),floori(cell_point.y))
	var local := cell_point-Vector2(cell)
	var mask := mask_at(cell,true)
	if not _water_masks.has(mask): return false
	var pixel := Vector2i(clampi(floori(local.x*32),0,31),clampi(floori(local.y*32),0,31))
	return _water_masks[mask][pixel.y*32+pixel.x]!=0

static func _build_water_masks() -> void:
	var image := Catalog.texture("water_tiles").get_image()
	for mask: int in tile_rects("water_tiles"):
		var rect: Rect2=tile_rects("water_tiles")[mask]
		var raw := PackedByteArray()
		raw.resize(32*32)
		for y in 32:
			for x in 32:
				var color := image.get_pixel(int(rect.position.x)+x,int(rect.position.y)+y)
				raw[y*32+x]=1 if color in WATER_COLORS else 0
		var filtered := PackedByteArray()
		filtered.resize(32*32)
		for y in 32:
			for x in 32:
				var count := 0
				for dy in range(-1,2):
					for dx in range(-1,2): count+=raw[clampi(y+dy,0,31)*32+clampi(x+dx,0,31)]
				filtered[y*32+x]=1 if count>=5 else 0
		_water_masks[mask]=filtered

static func draw_contacts(canvas: CanvasItem) -> void:
	if _water_masks.is_empty(): _build_water_masks()
	if _water_edges.is_empty():
		var native := Catalog.WORLD_SCALE
		for row in 21:
			for column in 36:
				var cell := Vector2i(column,row)
				var mask := mask_at(cell,true)
				if mask==15: continue
				for y in 32:
					for x in 32:
						if _water_masks[mask][y*32+x]==0: continue
						var point := Vector2(cell)*STEP+Vector2(x+0.5,y+0.5)*native
						for side: Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
							if not wet(point+side*native):
								_water_edges.append(point)
								break
	for point in _water_edges: canvas.draw_rect(Rect2(point-Vector2.ONE*0.4,Vector2.ONE*0.8),Color(0.3,0.9,0.8,0.85))

static func draw(canvas: CanvasItem) -> void:
	# Art-direction composition: reduce the repeated texture, keep earth opaque.
	# Alpha is presentation only; the PNG and palette remain preserved on disk.
	canvas.draw_rect(Rect2(0,0,960,540),GRASS_BASE)
	for id: String in ["path_tiles","water_tiles"]:
		var texture := Catalog.texture(id)
		var rectangles := tile_rects(id)
		if texture==null or rectangles.size()!=16: continue
		for row in 21:
			for column in 36:
				var cell := Vector2i(column,row)
				var mask := mask_at(cell,id=="water_tiles")
				if id=="water_tiles" and mask==15: continue
				var opacity := 1.0
				if id=="water_tiles" and mask==0:
					canvas.draw_rect(Rect2(Vector2(cell)*STEP,Vector2.ONE*STEP),Color("3c5550"))
					opacity=0.4
				if id=="path_tiles" and mask==15:
					opacity=0.20
					var center := (Vector2(cell)+Vector2.ONE*0.5)*STEP
					for group: Vector3 in GRASS_GROUPS:
						opacity=maxf(opacity,0.20+0.15*clampf(1.0-center.distance_to(Vector2(group.x,group.y))/group.z,0.0,1.0))
				canvas.draw_texture_rect_region(texture,Rect2(Vector2(cell)*STEP,Vector2.ONE*STEP),rectangles[mask],Color(1,1,1,opacity))
