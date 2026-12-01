extends "res://scripts/main.gd"
var guides:=false
var zoom_texture: Texture2D
var pose: Dictionary={}
var equipment_view: Dictionary={}
var errors: Array[String]=[]

func _ready() -> void:
	art=ArtLibrary.new()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false);set_process_input(false);set_process_unhandled_input(false)
	var kit:=ProductionKitScript.mineral_profiles_result()
	if not kit.success or not ResourceGeometry.configure_profiles(kit.definitions).valid:errors.append("native mineral profile unavailable")

func _process(_delta: float) -> void:pass

func install(value: Dictionary) -> void:
	SemanticMotionScript._manifest=value.duplicate(true);SemanticMotionScript._loaded=true
	pose=SemanticMotionScript.sample("hero","pickaxe","right",.5)
	equipment_view=SemanticMotionScript.equipment("pickaxe",0,"east")
	for path: String in SemanticMotionScript.paths("hero"):art.motion_texture(path)
	var stone:=ResourceGeometry.render_profile("stone")
	if not stone.is_empty():art.motion_texture(str(stone.source))

func label(value: String,at: Vector2,size: int=15) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e4d3a2"))

func floor_mark(at: Vector2) -> void:
	draw_line(at-Vector2(34,0),at+Vector2(40,0),Color("526e55"),1)
	draw_line(at-Vector2(0,2),at+Vector2(0,2),Color("c6b680"),1)
	if guides:
		var q:=at+Vector2(25,0);var m:=at+Vector2(25,-12)
		draw_line(q,m,Color("c0a466"),1)
		draw_circle(q,1,Color("e8be59"));draw_circle(m,1,Color("a9d9eb"))

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	label("Lunavale / picareta E / vista própria e contato estático",Vector2(22,30),20)
	label("47px reais: ponta M=(25,-12), duas mãos, cabo rígido e mesma densidade47/56.",Vector2(22,57))
	label("Referência corporal",Vector2(56,215));label("Composição sem minério",Vector2(207,215));label("Com pedra aprovada",Vector2(392,215))
	var reference_at:=Vector2(100.25,350.25)
	var empty:=pose.duplicate(true);empty.tool.visible=false
	SemanticRendererScript.draw(self,empty,equipment_view,reference_at,47,Color.WHITE,Callable(art,"motion_texture"))
	floor_mark(reference_at)
	var at:=Vector2(275.25,350.25)
	if not draw_semantic_action("hero",at,Vector2.RIGHT,"pickaxe",.5,47,Color.WHITE,0,true):errors.append("Main static draw failed")
	floor_mark(at)
	var context_at:=Vector2(460.25,350.25)
	var prepared:=SemanticRendererScript.prepare(pose,equipment_view,context_at,47)
	if prepared.valid:
		var commands:=SemanticRendererScript.resolve_commands(prepared.commands,Callable(art,"motion_texture"))
		var stone_at:=context_at+Vector2(25,6)
		var partition:=SemanticRendererScript.world_partition(commands,context_at.y,stone_at.y-2*47.0/56)
		SemanticRendererScript.draw_commands(self,partition.behind,Color.WHITE)
		draw_mineral({"kind":"stone","pos":stone_at})
		SemanticRendererScript.draw_commands(self,partition.foreground,Color.WHITE)
	else:errors.append(str(prepared.reason_code))
	floor_mark(context_at)
	label("Corpo e mãos: pose11 E existente, pixels intactos. Não é ainda o ciclo heavy_strike.",Vector2(22,413),14)
	label("Q amarelo = chão; M azul = face elevada12px. Pedra é fixture estática declarada.",Vector2(22,442),14)
	label("Nenhuma geração, teste de input ou publicação de família/tier neste gate.",Vector2(22,471),14)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(610,130,320,312),false)
		label("4× nearest do mesmo recorte1×",Vector2(610,475),14)
