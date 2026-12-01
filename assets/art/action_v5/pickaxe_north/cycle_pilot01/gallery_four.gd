extends "res://scripts/main.gd"
const HERE="res://assets/art/action_v5/pickaxe_north/cycle_pilot01/"
const Profile=preload("res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const COPPER="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"
const IDS=["phase000","phase008","phase020","phase028945"]
const PHASES=[0.0,0.08,0.20,0.28945]
var fixtures: Array[Dictionary]=[]
var guides:=false
var errors: Array[String]=[]
var presentation_index: int=-1
var presentation_zoom: Texture2D

func _ready() -> void:
	art=ArtLibrary.new();texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false);set_process_input(false);set_process_unhandled_input(false)
	for id: String in IDS:
		var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"poses/"+id+"/fixture.json"))
		fixtures.append(fixture)
		SemanticMotionScript._manifest=fixture.duplicate(true);SemanticMotionScript._loaded=true
		for path: String in SemanticMotionScript.paths("hero"):art.textures[path]=source_texture(path)
		for name: String in ["contact_body.png","contact_rear_arms.png"]:
			art.textures[HERE+"poses/"+id+"/"+name]=source_texture(HERE+"poses/"+id+"/"+name)
	art.textures[COPPER]=source_texture(COPPER)

func _process(_delta: float) -> void:pass

func source_texture(path: String) -> Texture2D:
	var image:=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
	return ImageTexture.create_from_image(image)

func install(index: int,at: Vector2) -> void:
	# Only fixtures in memory. Actual Main.semantic_action_pose invokes MiningPose.
	SemanticMotionScript._manifest=fixtures[index].duplicate(true);SemanticMotionScript._loaded=true
	active_mining_stroke=Stroke.capture(Profile.profile(),Work.capture(at,Vector2.UP,"N03_four_static_authoring","pickaxe",0))

func inspected(index: int,at: Vector2) -> Dictionary:
	install(index,at)
	var value:=semantic_action_pose("hero",at,Vector2.UP,"pickaxe",PHASES[index],47,0,true)
	if value.is_empty():return {"valid":false,"reason_code":"Main binding refused static source"}
	return SemanticRendererScript.prepare(value.sample,value.equipment,at,47)

func label(value: String,at: Vector2,size: int=14) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e4d3a2"))

func field(index: int,at: Vector2,context: bool) -> void:
	install(index,at)
	if context:
		var resource_at:=at+Vector2(0,-5.25)
		draw_texture_rect_region(art.motion_texture(COPPER),Rect2((resource_at-Vector2(20,33)*47/56).round(),Vector2(34,34)),Rect2(0,0,40,40))
	# No alternate renderer or bound-pose cache: the shared Main owns the bind.
	if not draw_semantic_action("hero",at,Vector2.UP,"pickaxe",PHASES[index],47,Color.WHITE,0,true):errors.append("Main draw failed "+IDS[index])
	draw_line(at-Vector2(32,0),at+Vector2(35,0),Color("526e55"),1)
	draw_line(at-Vector2(0,2),at+Vector2(0,2),Color("c6b680"),1)
	if guides:
		var value:=inspected(index,at)
		if value.valid:draw_circle(value.working_edge,.8,Color("c6dfef"))

func _draw() -> void:
	if presentation_index>=0:
		draw_presentation();return
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	label("N03 / quatro marcos isolados / Main + bind real / escala47",Vector2(22,30),20)
	label("Primária presa; secundária livre antes de0,20. Corpo atuado, pivô32,60 e registro0,2.",Vector2(22,57))
	label("Isto não é sequência temporal: sem intervalos/ciclo, contato ou matriz de gameplay nova.",Vector2(22,82))
	for i: int in range(4):
		var x:=110.25+220*i
		label("Fase "+str(PHASES[i]),Vector2(x-48,120),16)
		field(i,Vector2(x,205.25),false)
		label("Contexto N estático",Vector2(x-65,250),13)
		field(i,Vector2(x,315.25),true)
	label("Braços/palmas originais isolados64×64; evidência de fonte, sem corpo alternativo.",Vector2(22,365))
	for i: int in range(4):
		var path: String=HERE+"poses/"+IDS[i]+"/contact_rear_arms.png"
		draw_texture_rect_region(art.motion_texture(path),Rect2(78+220*i,385,64,64),Rect2(0,0,64,64))
	label("Fonte neutra e inclinada diferem no padrão de mechas: risco explícito para revisão.",Vector2(22,478),13)
	label("0 incluídas/US$0. Ferramenta integral atrás do corpo; nenhuma janela ou ator movido.",Vector2(22,504),13)

func draw_presentation() -> void:
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	label("N03 / revisão em holds de QUATRO marcos / fase "+str(PHASES[presentation_index]),Vector2(22,30),20)
	label("Sem poses intermediárias, interpolação corporal ou execução de gesto0,42s.",Vector2(22,57))
	label("Apresentação diagnóstica: ida e reverso das mesmas fontes; Main/bind real em cada hold.",Vector2(22,82))
	label("Braços da fonte2×",Vector2(65,202),14)
	var path: String=HERE+"poses/"+IDS[presentation_index]+"/contact_rear_arms.png"
	draw_texture_rect_region(art.motion_texture(path),Rect2(65,230,128,128),Rect2(0,0,64,64))
	label("Main1×",Vector2(320,248),14)
	field(presentation_index,Vector2(355.25,345.25),false)
	label("Contexto1×",Vector2(480,248),14)
	field(presentation_index,Vector2(520.25,345.25),true)
	label("Pés/pivô/reg constantes em todas as fontes.",Vector2(22,409),13)
	label("Secundária é livre antes de0,20; palmas reais.",Vector2(22,433),13)
	label("Contagens não certificam anatomia ou fluidez.",Vector2(22,457),13)
	label("Risco aberto: mudança das mechas do cabelo.",Vector2(22,481),13)
	if presentation_zoom:
		draw_texture_rect(presentation_zoom,Rect2(620,130,320,320),false)
		label("4× nearest do campo Main1× deste hold",Vector2(620,486),13)
