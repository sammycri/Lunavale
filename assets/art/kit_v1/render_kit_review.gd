extends SceneTree
## Isolated art-review board. No campaign save, progression or runtime mutations.
const OUTPUT := "res://assets/art/kit_v1/evidence/"
var board: ReviewBoard

class ReviewBoard extends Node2D:
	const Existing := preload("res://scripts/visual_prop_catalog.gd")
	const Motion := preload("res://scripts/actor_motion_catalog.gd")
	const SCALE := 47.0/56.0
	var source_path := "res://assets/art/kit_v1/sources/tree_mature_01.png"
	var tree: Texture2D
	var stone: Texture2D
	var house: Texture2D
	var hero: Texture2D
	var sample: Dictionary
	var entry: Dictionary
	func _ready() -> void:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		tree=load(source_path)
		stone=load("res://assets/art/kit_v1/sources/stone_authored_03.png")
		entry=Existing.definition("house")
		house=load(entry.path)
		sample=Motion.sample("hero","idle","down",0.0)
		hero=load(sample.path)
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540),Color("182b2c"))
		draw_rect(Rect2(24,84,600,392),Color("6a6b41"))
		var hp:=Vector2(215,355)
		var pivot:=Vector2(entry.pivot_native[0],entry.pivot_native[1])
		draw_texture_rect(house,Rect2((hp-pivot*SCALE).round(),(house.get_size()*SCALE).round()),false)
		var tp:=Vector2(478,355)
		draw_texture_rect(tree,Rect2((tp-Vector2(88,181)*SCALE).round(),(tree.get_size()*SCALE).round()),false)
		_draw_hero(Vector2(333,355))
		_draw_hero(Vector2(526,355))
		draw_texture_rect(stone,Rect2((Vector2(389,355)-Vector2(20,37)*SCALE).round(),(stone.get_size()*SCALE).round()),false)
		draw_line(Vector2(80,355),Vector2(580,355),Color(0.9,0.85,0.6,0.25))
		draw_texture(tree,Vector2(680,120))
		draw_texture(stone,Vector2(680,402))
		var font:=ThemeDB.fallback_font
		draw_string(font,Vector2(28,34),"BL-012.01 · Árvore e pedra candidatas",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("efdbac"))
		draw_string(font,Vector2(28,60),"Comparação de material, silhueta e densidade · nenhuma aceitação de família implícita",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("b5c780"))
		draw_string(font,Vector2(42,108),"Perfil de produção 47/56 · herói 47 px",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("efdbac"))
		draw_string(font,Vector2(655,105),"Fonte 192×192 nativa 1:1",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("efdbac"))
		draw_string(font,Vector2(654,344),"Copa única:177px de altura visível",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("b5c780"))
		draw_string(font,Vector2(654,370),"Pivô/base provisórios; fonte preservada",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("b5c780"))
		draw_string(font,Vector2(736,424),"Pedra autoral 40×40",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("b5c780"))
		draw_string(font,Vector2(28,507),"Bancada isolada · casa existente por referência · sem simulação de campanha",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("efdbac"))
	func _draw_hero(feet:Vector2) -> void:
		var rect:Rect2=sample.rect
		var pivot:Vector2=sample.pivot-sample.registration_offset
		draw_texture_rect_region(hero,Rect2((feet-pivot*SCALE).round(),(rect.size*SCALE).round()),rect)

func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
	board=ReviewBoard.new()
	var args:=OS.get_cmdline_user_args()
	var stem:="tree_original"
	if args.size()>0:
		board.source_path=args[0]
		stem=board.source_path.get_file().get_basename()
	if not ResourceLoader.exists(board.source_path):
		push_error("Review source missing: "+board.source_path)
		board.free()
		quit(1)
		return
	root.add_child(board)
	await process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	var output:=OUTPUT+stem+"_1x.png"
	root.get_texture().get_image().save_png(output)
	print("KIT REVIEW "+output)
	board.queue_free()
	await process_frame
	await create_timer(0.1).timeout
	quit()
