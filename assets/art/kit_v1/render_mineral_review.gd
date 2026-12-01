extends SceneTree
## Static native-material board. The lower row is a declared synthetic tint,
## not a runtime night cycle, campaign, contact or visual-animation approval.
const OUT := "res://assets/art/kit_v1/evidence/mineral_variants_1x.png"
var board: ReviewBoard

class ReviewBoard extends Node2D:
	const Space := preload("res://scripts/visual_space.gd")
	const Props := preload("res://scripts/visual_prop_catalog.gd")
	const Motion := preload("res://scripts/actor_motion_catalog.gd")
	const Terrain := preload("res://assets/art/pilot_v1/pilot_terrain.gd")
	const Catalog := preload("res://assets/art/pilot_v1/pilot_catalog.gd")
	const IDS := ["stone","copper","iron","crystal"]
	const LABELS := ["Pedra","Cobre","Ferro","Cristal"]
	const X := [345,505,665,825]
	const SHADE := Color(0.48,0.54,0.66,1)
	var textures: Dictionary={}
	var definitions: Dictionary={}
	var hero: Texture2D
	var sample: Dictionary
	var house: Texture2D
	var house_entry: Dictionary
	var grass: Texture2D
	var grass_rect: Rect2
	func _ready() -> void:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for id: String in IDS:
			var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/kit_v1/geometry/"+id+"_01.json"))
			definitions[id]=data
			textures[id]=load(data.path)
		sample=Motion.sample("hero","idle","down",0)
		hero=load(sample.path)
		house_entry=Props.definition("house")
		house=load(house_entry.path)
		grass=Catalog.texture("path_tiles")
		grass_rect=Terrain.tile_rects("path_tiles")[15]
	func _ground(rect: Rect2, tint: Color) -> void:
		draw_rect(rect,Terrain.GRASS_BASE*tint)
		var step:=32.0*Space.WORLD_SCALE
		for row: int in ceili(rect.size.y/step):
			for column: int in ceili(rect.size.x/step):
				var at:=rect.position+Vector2(column,row)*step
				var size:=Vector2(minf(step,rect.end.x-at.x),minf(step,rect.end.y-at.y))
				var source:=Rect2(grass_rect.position,grass_rect.size*size/step)
				draw_texture_rect_region(grass,Rect2(at,size),source,Color(tint.r,tint.g,tint.b,0.2))
	func _actor(feet: Vector2, tint: Color) -> void:
		var pivot: Vector2=sample.pivot-sample.registration_offset
		draw_texture_rect_region(hero,Rect2((feet-pivot*Space.WORLD_SCALE).round(),(Vector2(sample.rect.size)*Space.WORLD_SCALE).round()),sample.rect,tint)
	func _mineral(id: String, feet: Vector2, tint: Color) -> void:
		var data: Dictionary=definitions[id]
		var pivot:=Vector2(data.pivot_native[0],data.pivot_native[1])
		var size:=Vector2(data.native_canvas[0],data.native_canvas[1])
		draw_texture_rect(textures[id],Rect2((feet-pivot*Space.WORLD_SCALE).round(),(size*Space.WORLD_SCALE).round()),false,tint)
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540),Color("182b2c"))
		var font:=ThemeDB.fallback_font
		draw_string(font,Vector2(24,32),"BL-012 · Família mineral nativa",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("efdbac"))
		draw_string(font,Vector2(24,60),"Mesmo corpo, alpha, pivô e face · veios desenhados no material, sem tint do mundo",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("b5c780"))
		_ground(Rect2(20,100,240,320),Color.WHITE)
		_ground(Rect2(280,100,660,140),Color.WHITE)
		_ground(Rect2(280,285,660,125),SHADE)
		var hp:=Vector2(140,315)
		var pivot:=Vector2(house_entry.pivot_native[0],house_entry.pivot_native[1])
		draw_texture_rect(house,Rect2((hp-pivot*Space.WORLD_SCALE).round(),(house.get_size()*Space.WORLD_SCALE).round()),false)
		_actor(Vector2(130,375),Color.WHITE)
		for index: int in IDS.size():
			var id: String=IDS[index]
			draw_string(font,Vector2(X[index]-46,125),LABELS[index],HORIZONTAL_ALIGNMENT_CENTER,100,16,Color("efdbac"))
			_actor(Vector2(X[index]-25,218),Color.WHITE)
			_mineral(id,Vector2(X[index]+25,218),Color.WHITE)
			_actor(Vector2(X[index]-25,388),SHADE)
			_mineral(id,Vector2(X[index]+25,388),SHADE)
			draw_texture(textures[id],Vector2(X[index]-20,443))
		draw_string(font,Vector2(282,266),"Teste de sombra sintética 0,48/0,54/0,66 · não é iluminação noturna implementada",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("b5c780"))
		draw_string(font,Vector2(282,433),"Fontes nativas 40×40, sem reescala",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("b5c780"))
		draw_string(font,Vector2(24,506),"Linhas com herói usam47/56 e raster inteiro · PNG lógico960×540 · revisão artística pendente",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("efdbac"))

func _initialize() -> void: _run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless": push_error("Graphical renderer required"); quit(1); return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	for id: String in ReviewBoard.IDS:
		var metadata:="res://assets/art/kit_v1/geometry/"+id+"_01.json"
		if not FileAccess.file_exists(metadata): push_error("Missing material metadata "+metadata); quit(1); return
	board=ReviewBoard.new()
	root.add_child(board)
	await process_frame
	await RenderingServer.frame_post_draw
	var success:=root.get_texture().get_image().save_png(OUT)==OK
	board.queue_free()
	await process_frame
	print(("PASS" if success else "FAIL")+": material comparison captured; independent artistic review required")
	quit(0 if success else 1)
