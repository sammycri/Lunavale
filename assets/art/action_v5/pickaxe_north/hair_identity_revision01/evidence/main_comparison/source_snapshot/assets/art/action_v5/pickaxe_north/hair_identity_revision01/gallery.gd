extends "res://assets/art/action_v5/pickaxe_north/cycle_pilot01/gallery_four.gd"
const REV="res://assets/art/action_v5/pickaxe_north/hair_identity_revision01/"
var retained_eight: Dictionary={}
var comparison:=false

func _ready() -> void:
	super._ready()
	retained_eight=fixtures[1].duplicate(true)
	fixtures[1]=JSON.parse_string(FileAccess.get_file_as_string(REV+"fixture.json"))
	SemanticMotionScript._manifest=fixtures[1].duplicate(true);SemanticMotionScript._loaded=true
	for path: String in SemanticMotionScript.paths("hero"):art.textures[path]=source_texture(path)
	art.textures[REV+"contact_body.png"]=source_texture(REV+"contact_body.png")

func install_variant(index: int,at: Vector2) -> float:
	var variant: Dictionary=fixtures[0] if index==0 else (retained_eight if index==1 else fixtures[1])
	SemanticMotionScript._manifest=variant.duplicate(true);SemanticMotionScript._loaded=true
	active_mining_stroke=Stroke.capture(Profile.profile(),Work.capture(at,Vector2.UP,"N_hair_identity_static_comparison","pickaxe",0))
	return 0.0 if index==0 else .08

func variant_field(index: int,at: Vector2,context: bool) -> void:
	var phase:=install_variant(index,at)
	if context:
		var resource_at:=at+Vector2(0,-5.25)
		draw_texture_rect_region(art.motion_texture(COPPER),Rect2((resource_at-Vector2(20,33)*47/56).round(),Vector2(34,34)),Rect2(0,0,40,40))
	if not draw_semantic_action("hero",at,Vector2.UP,"pickaxe",phase,47,Color.WHITE,0,true):errors.append("Hair Main variant failed "+str(index))
	draw_line(at-Vector2(32,0),at+Vector2(35,0),Color("526e55"),1)
	draw_line(at-Vector2(0,2),at+Vector2(0,2),Color("c6b680"),1)

func _draw() -> void:
	if not comparison:
		super._draw()
		draw_rect(Rect2(0,0,960,93),Color("20362b"))
		label("N03 / cabelo.08 piloto / demais três fontes retidas intactas",Vector2(22,30),20)
		label("Mesma bancada/Main/binder. Só cabelo.08 muda; não há aceite de gesto ou ciclo.",Vector2(22,57))
		label("0,16overhead ainda não desenhada. Impacto.20/.28945 permanece gate separado.",Vector2(22,82))
		label("cabelo piloto",Vector2(285,140),12)
		label("retida",Vector2(530,140),12)
		label("retida",Vector2(750,140),12)
		return
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	label("Identidade do cabelo / neutro0 → .08retida → .08piloto",Vector2(22,30),20)
	label("Main/binder real, mesma escala47, pés/pivô/reg. Não é ciclo ou interpolação.",Vector2(22,57))
	label("Na coluna do piloto, apenas cabelo muda; corpo/rig da.08retida são idênticos.",Vector2(22,82))
	var names: Array[String]=["Neutro0 original",".08 retida",".08 cabelo piloto"]
	for i: int in range(3):
		var x:=155.25+310*i
		label(names[i],Vector2(x-75,125),16)
		variant_field(i,Vector2(x,225.25),false)
		label("Contexto N estático",Vector2(x-70,284),13)
		variant_field(i,Vector2(x,380.25),true)
	label("Coroa e mecha curva reconstruídas na forma inclinada; não foi colada a cabeça neutra.",Vector2(22,439),13)
	label("Microcontorno≤1px. Braços, palmas, pescoço, gola, torso e botas preservados.",Vector2(22,465),13)
	label("0 incluídas/US$0. Apenas fonte.08 para revisão; sem alterar outras fases ou ferramenta.",Vector2(22,491),13)
