extends "res://scripts/main.gd"
const HERE="res://assets/art/action_v5/pickaxe_north/cycle_pilot02/"
const Profile=preload("res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const COPPER="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"
var fixture: Dictionary={}
var errors: Array[String]=[]
var display_phase:=0.0
var display_elapsed:=0.0
var zoom_texture: Texture2D
var show_guides:=false
var show_sheet:=false
var cells: Array=[]

func _ready() -> void:
	art=ArtLibrary.new();texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false);set_process_input(false);set_process_unhandled_input(false)
	fixture=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json"))
	SemanticMotionScript._manifest=fixture.duplicate(true);SemanticMotionScript._loaded=true
	cells=JSON.parse_string(FileAccess.get_file_as_string(HERE+"body_cells.json")).rows
	for path: String in SemanticMotionScript.paths("hero"):art.textures[path]=source_texture(path)
	art.textures[COPPER]=source_texture(COPPER)

func _process(_delta: float) -> void:pass

func source_texture(path: String) -> Texture2D:
	var image:=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
	return ImageTexture.create_from_image(image)

func install(at: Vector2) -> void:
	active_mining_stroke=Stroke.capture(Profile.profile(),Work.capture(at,Vector2.UP,"N03_cycle02_authoring_only","pickaxe",0))

func inspected(phase: float,at: Vector2) -> Dictionary:
	install(at)
	var value:=semantic_action_pose("hero",at,Vector2.UP,"pickaxe",phase,47,0,true)
	if value.is_empty():return {"valid":false,"reason_code":"Main binding refused"}
	return SemanticRendererScript.prepare(value.sample,value.equipment,at,47)

func label(value: String,at: Vector2,size: int=14) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e4d3a2"))

func field(phase: float,at: Vector2,context: bool) -> void:
	install(at)
	if context:
		var resource_at:=at+Vector2(0,-5.25)
		draw_texture_rect_region(art.motion_texture(COPPER),Rect2((resource_at-Vector2(20,33)*47/56).round(),Vector2(34,34)),Rect2(0,0,40,40))
	if not draw_semantic_action("hero",at,Vector2.UP,"pickaxe",phase,47,Color.WHITE,0,true):errors.append("Main draw failed phase"+str(phase))
	if show_guides:
		var pose:=inspected(phase,at)
		if pose.valid:draw_circle(pose.working_edge,.8,Color("c6dfef"))

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	if show_sheet:
		label("N03 / 47fontes corporais pelo Main+MiningPose / 1×47px / insumo, não aceite",Vector2(20,25),17)
		for i: int in range(cells.size()):
			var x:=52.25+118*(i%8);var y:=113.25+80*floori(i/8.0)
			field(float(cells[i].pose_phase),Vector2(x,y),false)
			label(str(cells[i].id)+" "+("%.4f"%float(cells[i].pose_phase)),Vector2(x-35,y+17),11)
		return
	label("N03 / ciclo corporal47fontes / Main+MiningPose+Renderer reais / 47px",Vector2(20,28),20)
	label("Bancada de autoria: relógio compartilhado Stroke.visual_time; ainda sem input/World nesta prova.",Vector2(20,55))
	label("Fase visual "+("%.5f"%display_phase)+" | elapsed "+("%.4f"%display_elapsed)+"s | ida/retirada do prefixo",Vector2(20,82))
	label("1× / neutro, elevação, esforço, retorno",Vector2(45,160))
	field(display_phase,Vector2(130.25,275.25),false)
	label("1× / mesmo chão + contexto N estático",Vector2(300,160))
	field(display_phase,Vector2(415.25,275.25),true)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(605,120,320,320),false)
		label("4× nearest do mesmo campo Main1×",Vector2(605,470),13)
	label("Ferramenta N integral atrás do corpo; palmas reais próprias. Nenhum buraco no cabelo/costas.",Vector2(20,365))
	label("Os 47intervalos são nativos, sem interpolação de bitmap/socket pelo adaptador.",Vector2(20,392))
	label("Limites: legibilidade do metal no impacto, cabelo/nuca, dobra e cabo no piso permanecem sob revisão.",Vector2(20,420),13)
	label(".42s, mesma rota ativa.20.. .50; cores/equipamento/alcance intactos.0incluídas/US$0.",Vector2(20,448),13)
	label("A ampliação temporal de revisão não certifica input, contato, custo, loot ou fluidez final.",Vector2(20,505),13)
