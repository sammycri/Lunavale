extends "res://scripts/main.gd"
var fixture_path:=""
var view:="south"
var vector:=Vector2.DOWN
var motion_direction:="down"
var review_seconds:=0.0
var strip:=false
var zoom_texture: Texture2D
var invalid_draws:=0
var observations: Array[Dictionary]=[]
var feet:=Vector2(250,350)

func _ready() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--view="):view=argument.trim_prefix("--view=")
	if view not in ["south","north"]:push_error("Known S/N view required");get_tree().quit(1);return
	vector=Vector2.UP if view=="north" else Vector2.DOWN
	motion_direction="up" if view=="north" else "down"
	fixture_path="res://assets/art/action_v5/hoe_south_north/"+view+"/cycle_01/fixture.json"
	SemanticMotionScript._manifest=JSON.parse_string(FileAccess.get_file_as_string(fixture_path));SemanticMotionScript._loaded=true
	art=ArtLibrary.new();texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false);set_process_input(false);set_process_unhandled_input(false)
	for path: String in SemanticMotionScript.paths("hero"):
		if art.motion_texture(path)==null:push_error("Missing imported fixture source: "+path);get_tree().quit(1);return

func _process(_delta: float) -> void:pass
func label(value: String,at: Vector2,size: int=16) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e4d3a2"))

func composed(at: Vector2,phase: float) -> void:
	var sample:=SemanticMotionScript.sample("hero","hoe",motion_direction,phase)
	var equipment:=SemanticMotionScript.equipment("hoe",0,view)
	var pose:=SemanticRendererScript.prepare(sample,equipment,at)
	var drawn:=draw_semantic_action("hero",at,vector,"hoe",phase,47,Color.WHITE,0,true)
	if not drawn or not pose.get("valid",false):invalid_draws+=1
	if pose.get("valid",false):observations.append({"phase":phase,"frame":sample.frame,"contact_frame":sample.contact_frame,"edge_error":pose.contact_error,"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"visible":sample.tool.visible,"drawn":drawn})

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("1c3028"))
	label("Lunavale / enxada "+view+" / ciclo candidato / Main47px",Vector2(24,30),22)
	label("Corpo intacto, ferramenta rígida e duas mãos; fixture em memória, sem aprovação de jogo.",Vector2(24,58),15)
	if strip:
		var clip: Dictionary=SemanticMotionScript._manifest.actors.hero.families.hoe.directions[motion_direction]
		for index: int in 15:
			var at:=Vector2(70+(index%8)*100,170+(index/8)*190)
			var q:=at+vector*25
			draw_rect(Rect2(q-Vector2(10,4),Vector2(20,8)),Color("765a3b"))
			draw_line(at-Vector2(30,0),at+Vector2(30,0),Color("60715b"),1)
			composed(at,float(clip.frames[index].start_phase))
			label(str(index),at+Vector2(-4,55),14)
		return
	var within:=fposmod(review_seconds,1.8)
	var duration:=Actions.duration("hoe")
	var active:=within>=0.55 and within<0.55+duration
	var phase:=clampf((within-0.55)/duration,0,1)
	var q:=feet+vector*25
	draw_rect(Rect2(q-Vector2(13,6),Vector2(26,12)),Color("765a3b"))
	draw_line(q-Vector2(5,0),q+Vector2(5,0),Color("d8bd76"),1)
	draw_line(q-Vector2(0,5),q+Vector2(0,5),Color("d8bd76"),1)
	draw_line(feet-Vector2(30,0),feet+Vector2(30,0),Color("60715b"),1)
	if active:composed(feet,phase)
	else:draw_character("hero",feet,vector,"idle",0)
	label("%.3fs / %s / fase%.3f"%[review_seconds,"ação" if active else "idle",phase],Vector2(24,100))
	label("Q25 fixo; 1× real e 4× dos mesmos pixels",Vector2(24,130),15)
	if zoom_texture:draw_texture_rect(zoom_texture,Rect2(534,122,384,400),false)
