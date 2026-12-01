extends "res://scripts/main.gd"
## One S/N contact anatomy probe through Main's actual renderer. The manifest
## exists only in memory; no gameplay, animation cycle or release is claimed.
var probe_direction := "south"
var fixture_path := ""
var zoom_texture: Texture2D
var pose: Dictionary = {}
var drawn := false
var feet := Vector2(225,310)

func _ready() -> void:
	probe_direction="north" if OS.get_cmdline_user_args().has("--north") else "south"
	fixture_path="res://assets/art/action_v5/hoe_south_north/%s/contact_probe_01/fixture.json"%probe_direction
	SemanticMotionScript._manifest=JSON.parse_string(FileAccess.get_file_as_string(fixture_path))
	SemanticMotionScript._loaded=true
	art=ArtLibrary.new()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process_input(false)
	set_process_unhandled_input(false)
	set_process(false)
	var direction: String="up" if probe_direction=="north" else "down"
	pose=SemanticRendererScript.prepare(SemanticMotionScript.sample("hero","hoe",direction,0.5),SemanticMotionScript.equipment("hoe",0,probe_direction),feet)
	for path: String in SemanticMotionScript.paths("hero"): art.motion_texture(path)

func _label(value: String, at: Vector2, size: int=16) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e6dfc6"))

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("1c3028"))
	_label("Enxada %s / sonda de contato / fonte intacta"%probe_direction,Vector2(25,35),23)
	_label("Corpo e ferramenta separados; mãos extraídas sem mover pixels. Fixture apenas em memória.",Vector2(25,64))
	var direction:=Vector2.UP if probe_direction=="north" else Vector2.DOWN
	var q:=feet+direction*25
	draw_rect(Rect2(q-Vector2(13,6),Vector2(26,12)),Color("765a3b"))
	draw_line(q-Vector2(4,0),q+Vector2(4,0),Color("d8bd76"),1)
	draw_line(q-Vector2(0,4),q+Vector2(0,4),Color("d8bd76"),1)
	draw_line(feet-Vector2(10,0),feet+Vector2(10,0),Color("52685e"),1)
	drawn=draw_semantic_action("hero",feet,direction,"hoe",0.5,47,Color.WHITE,0,true)
	_label("1× real / 47 px",Vector2(160,180),18)
	_label("4× dos mesmos pixels lógicos",Vector2(520,105),18)
	if zoom_texture!=null: draw_texture_rect(zoom_texture,Rect2(514,112,384,400),false)
	if pose.get("valid",false):
		_label("Q fixo25 · aresta %.3fpx · mãos %.3f / %.3fpx"%[pose.contact_error,pose.primary_error,pose.secondary_error],Vector2(25,500))
	else: _label("Composição inválida: "+str(pose.get("reason_code","")),Vector2(25,500))
