extends "res://scripts/main.gd"
const HERE="res://assets/art/action_v5/pickaxe_north/rig_candidate03/"
const COPPER="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"
var pose: Dictionary={}
var equipment_view: Dictionary={}
var zoom_texture: Texture2D
var guides:=false
var errors: Array[String]=[]

func _ready() -> void:
	art=ArtLibrary.new()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false);set_process_input(false);set_process_unhandled_input(false)

func _process(_delta: float) -> void:pass

func _source_texture(path: String) -> Texture2D:
	var image:=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
	return ImageTexture.create_from_image(image)

func install(value: Dictionary) -> void:
	# Candidate exists only in this process; normal manifest never changes.
	SemanticMotionScript._manifest=value.duplicate(true);SemanticMotionScript._loaded=true
	pose=SemanticMotionScript.sample("hero","pickaxe","up",.45)
	equipment_view=SemanticMotionScript.equipment("pickaxe",0,"north")
	for path: String in SemanticMotionScript.paths("hero"):art.textures[path]=_source_texture(path)
	for path: String in [HERE+"source_idle.png",HERE+"contact_body.png",COPPER]:art.textures[path]=_source_texture(path)

func label(value: String,at: Vector2,size: int=14) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e4d3a2"))

func floor_mark(at: Vector2) -> void:
	draw_line(at-Vector2(31,0),at+Vector2(35,0),Color("526e55"),1)
	draw_line(at-Vector2(0,2),at+Vector2(0,2),Color("c6b680"),1)
	if guides:
		draw_circle(at+Vector2(0,-22.833332),.8,Color("c6dfef"))
		draw_circle(at+Vector2(0,-10.833332),.8,Color("e0b95f"))

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	label("Picareta N03 / UMA pose fase0,45 / ferramenta original",Vector2(22,30),20)
	label("Tronco, cabelo e botas iguais à N.45. Apenas braços/palmas traseiros revistos.",Vector2(22,57))
	label("Giro novo−1,667°. Registro0,2 explícito; pivô32,60. Não é ciclo aprovado.",Vector2(22,84))
	var original_at:=Vector2(85.25,320.25)
	draw_texture_rect_region(art.motion_texture(HERE+"source_idle.png"),Rect2((original_at-(Vector2(32,60)-Vector2(0,2))*47/56).round(),Vector2(54,54)),Rect2(0,0,64,64))
	floor_mark(original_at);label("Idle N fonte",Vector2(35,233))
	var body_at:=Vector2(215.25,320.25)
	var disarmed:=pose.duplicate(true);disarmed.tool.visible=false
	if not SemanticRendererScript.draw(self,disarmed,equipment_view,body_at,47,Color.WHITE,Callable(art,"motion_texture")):errors.append("Disarmed source layers failed")
	floor_mark(body_at);label("Corpo + braços",Vector2(160,233))
	var at:=Vector2(345.25,320.25)
	if not draw_semantic_action("hero",at,Vector2.UP,"pickaxe",.45,47,Color.WHITE,0,true):errors.append("Main N static draw failed")
	floor_mark(at);label("Main + renderer",Vector2(286,233))
	var context:=Vector2(495.25,320.25)
	# Resource support is north: resource first, then complete actor layers.
	var ore_at:=context+Vector2(0,-5.25)
	draw_texture_rect_region(art.motion_texture(COPPER),Rect2((ore_at-Vector2(20,33)*47/56).round(),Vector2(34,34)),Rect2(0,0,40,40))
	if not draw_semantic_action("hero",context,Vector2.UP,"pickaxe",.45,47,Color.WHITE,0,true):errors.append("Main N context draw failed")
	floor_mark(context);label("Fila minério N",Vector2(435,233))
	label("Ferramenta inteira−30 → braços/palmas−20 → core0.",Vector2(22,390),13)
	label("Palmas reais ocultas pelo torso. Sem janela nas costas.",Vector2(22,414),13)
	label("Ponta(0;−22,8333); raio10,8333. Fila estática, sem acerto.",Vector2(22,438),13)
	label("Novo giro exige revisão própria; matrizN02 não o certifica.",Vector2(22,462),13)
	label("0 incluídas/US$0. Sem ciclo, normal publicado ou ator movido.",Vector2(22,486),13)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(620,135,320,320),false)
		label("4× nearest do mesmo campo1×",Vector2(620,483),13)
