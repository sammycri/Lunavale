class_name InteriorRenderer
extends RefCounted
## Walls and wood floor are native tile geometry. Every furnishing is an original
## raster sprite sampled through a non-destructive atlas region at nearest filter.
const Catalog := preload("res://scripts/interior_catalog.gd")
var textures: Dictionary={}

func texture(asset: String) -> Texture2D:
	if textures.has(asset): return textures[asset]
	var definition := Catalog.asset_definition(asset)
	if definition.is_empty(): return null
	var path: String=definition.get("source","")
	if path.is_empty() or not ResourceLoader.exists(path): return null
	var source: Texture2D=load(path)
	var region: Array=definition.rect
	var atlas := AtlasTexture.new()
	atlas.atlas=source
	atlas.region=Rect2(region[0],region[1],region[2],region[3])
	atlas.filter_clip=true
	textures[asset]=atlas
	return atlas

func draw_floor(owner: CanvasItem, data: Dictionary) -> void:
	owner.draw_rect(Rect2(Vector2.ZERO,data.bounds),data.void_color)
	var outline: PackedVector2Array=data.outline
	# Exterior shadow gives the cutaway room a physical edge without pretending
	# the empty space around the house is walkable.
	for room: Rect2 in data.rooms:
		owner.draw_rect(Rect2(room.position+Vector2(-18,8),room.size+Vector2(36,24)),Color("101f20"))
	for index: int in range(outline.size()):
		var start := outline[index]
		var end := outline[(index+1)%outline.size()]
		if is_equal_approx(start.y,end.y) and end.x>start.x: _north_wall(owner,data,start,end)
	for room: Rect2 in data.rooms: _floor_boards(owner,room,data.floor_palette)
	for index: int in range(outline.size()):
		var start := outline[index]
		var end := outline[(index+1)%outline.size()]
		if is_equal_approx(start.x,end.x):
			var left_side := end.y<start.y
			var wall := Rect2(start.x-12 if left_side else start.x,minf(start.y,end.y),12,absf(end.y-start.y))
			owner.draw_rect(wall,data.wood_color)
			owner.draw_rect(Rect2(wall.position+Vector2(2,0),Vector2(3,wall.size.y)),Color("b49a71"))
		elif end.x<start.x:
			_draw_front_edge(owner,data,end,start)
	for portal: Dictionary in data.portals:
		var trigger: Rect2=portal.trigger
		var at := Vector2(trigger.position.x,trigger.end.y)
		owner.draw_rect(Rect2(at,Vector2(trigger.size.x,12)),data.wood_color)
		owner.draw_rect(Rect2(at+Vector2(0,2),Vector2(trigger.size.x,3)),Color("cfb38a"))
		for x: float in [at.x-7,at.x+trigger.size.x]:
			owner.draw_rect(Rect2(x,at.y-10,7,22),Color("6e563d"))
			owner.draw_rect(Rect2(x+1,at.y-9,2,18),Color("b99b72"))

func _north_wall(owner: CanvasItem, data: Dictionary, start: Vector2, end: Vector2) -> void:
	var height: float=data.wall_height
	var area := Rect2(start-Vector2(0,height),Vector2(end.x-start.x,height))
	owner.draw_rect(area,data.wall_color)
	owner.draw_rect(Rect2(area.position,Vector2(area.size.x,8)),data.wood_color)
	owner.draw_rect(Rect2(start-Vector2(0,15),Vector2(area.size.x,15)),data.wall_shade)
	owner.draw_rect(Rect2(start-Vector2(0,7),Vector2(area.size.x,7)),data.wood_color)
	owner.draw_rect(Rect2(start-Vector2(0,7),Vector2(area.size.x,2)),Color("c7b18a"))
	for x: int in range(int(start.x),int(end.x),64):
		var width: float=minf(4,end.x-x)
		owner.draw_rect(Rect2(x,area.position.y,width,height-7),Color("78876f") if data.region=="marsh_house" else Color("a49d7e"))
	# Small pixel joints in plaster, not random noise over every free surface.
	for x: int in range(int(start.x)+26,int(end.x)-4,96):
		owner.draw_rect(Rect2(x,start.y-35,3,2),Color(data.wall_shade,0.4))

func _floor_boards(owner: CanvasItem, room: Rect2, palette: Array) -> void:
	var row_height := 16
	var board_width := 64
	for y: int in range(int(room.position.y),int(room.end.y),row_height):
		var row: int=y/row_height
		var first: int=int(floor((room.position.x-float((row%2)*32))/board_width))*board_width+(row%2)*32
		for x: int in range(first,int(room.end.x),board_width):
			var cell := Rect2(x,y,board_width,row_height).intersection(room)
			if not cell.has_area(): continue
			var variation: int=posmod((x/32)*7+row*3,palette.size())
			var color: Color=palette[variation]
			owner.draw_rect(cell,color)
			owner.draw_rect(Rect2(cell.position,Vector2(cell.size.x,1)),Color("c5a16c") if color.r>0.6 else Color("b29a72"))
			owner.draw_rect(Rect2(cell.position+Vector2(0,cell.size.y-1),Vector2(cell.size.x,1)),color.darkened(0.14))
			owner.draw_rect(Rect2(cell.position,Vector2(1,cell.size.y)),color.darkened(0.20))
			if cell.size.x>40:
				owner.draw_line(cell.position+Vector2(10,6),cell.position+Vector2(34,6),color.darkened(0.06),1,false)
				if posmod(x/32+row,7)==0: owner.draw_rect(Rect2(cell.position+Vector2(35,9),Vector2(4,1)),color.darkened(0.14))

func _draw_front_edge(owner: CanvasItem, data: Dictionary, start: Vector2, end: Vector2) -> void:
	var segments: Array[Vector2]=[Vector2(start.x,end.x)]
	for portal: Dictionary in data.portals:
		var trigger: Rect2=portal.trigger
		if not is_equal_approx(trigger.end.y,start.y): continue
		var cut := Vector2(trigger.position.x-7,trigger.end.x+7)
		var replacement: Array[Vector2]=[]
		for span: Vector2 in segments:
			if cut.y<=span.x or cut.x>=span.y: replacement.append(span)
			else:
				if cut.x>span.x: replacement.append(Vector2(span.x,cut.x))
				if cut.y<span.y: replacement.append(Vector2(cut.y,span.y))
		segments=replacement
	for span: Vector2 in segments:
		owner.draw_rect(Rect2(span.x,start.y,span.y-span.x,12),data.wood_color)
		owner.draw_rect(Rect2(span.x,start.y,span.y-span.x,3),Color("b19a72"))

func draw_prop(owner: CanvasItem, prop: Dictionary, _art: Variant = null) -> void:
	var sprite := texture(str(prop.asset))
	if sprite==null: return # Required asset QA fails; never substitute fake furniture.
	var tint: Color=prop.get("tint",Color.WHITE)
	tint.a*=float(prop.get("occlusion_alpha",1.0))
	var size: Vector2=prop.size
	owner.draw_texture_rect(sprite,Rect2(prop.pos-Vector2(size.x*0.5,size.y),size),false,tint)

func draw(owner: CanvasItem, data: Dictionary, _art: Variant = null) -> void:
	draw_floor(owner,data)
