extends "res://scripts/main.gd"
## A single contact anatomy draft. Installs only an in-memory authoring fixture;
## no gameplay, production manifest or animation acceptance is claimed.
const FIXTURE := "res://assets/art/action_v5/hoe_east/skeleton_02/contact07/fixture.json"
var zoom_texture: Texture2D
var drawn := false
var pose: Dictionary={}

func _ready() -> void:
	SemanticMotionScript._manifest=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	SemanticMotionScript._loaded=true
	art=ArtLibrary.new()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process_input(false)
	set_process_unhandled_input(false)
	set_process(false)
	var sample:=SemanticMotionScript.sample("hero","hoe","right",0.5)
	var equipment:=SemanticMotionScript.equipment("hoe",0,"east")
	pose=SemanticRendererScript.prepare(sample,equipment,Vector2(225,310))
	for path: String in SemanticMotionScript.paths("hero"): art.motion_texture(path)

func _text(value: String, at: Vector2, size: int=16) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e6dfc6"))

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("1c3028"))
	_text("Enxada E / contato07 / rascunho anatômico",Vector2(25,35),23)
	_text("Somente quadro autoral · corpo / ferramenta / mãos separados · sem publicação",Vector2(25,64),16)
	var at:=Vector2(225,310)
	draw_rect(Rect2(at+Vector2(13,-6),Vector2(25,13)),Color("765a3b"))
	var q:=at+Vector2(25,0)
	draw_line(q-Vector2(4,0),q+Vector2(4,0),Color("d8bd76"),1)
	draw_line(q-Vector2(0,4),q+Vector2(0,4),Color("d8bd76"),1)
	draw_line(at-Vector2(10,0),at+Vector2(10,0),Color("52685e"),1)
	drawn=draw_semantic_action("hero",at,Vector2.RIGHT,"hoe",0.5,47,Color.WHITE,0,true)
	_text("1× real /47px",Vector2(170,180),18)
	_text("4× dos mesmos pixels lógicos",Vector2(520,105),18)
	if zoom_texture!=null: draw_texture_rect(zoom_texture,Rect2(514,112,384,400),false)
	if pose.get("valid",false):
		_text("Q fixo25 · aresta %.3fpx · mãos %.3f/%.3fpx"%[pose.contact_error,pose.primary_error,pose.secondary_error],Vector2(25,500),16)
	else: _text("Composição inválida: "+str(pose.get("reason_code","")),Vector2(25,500),16)
