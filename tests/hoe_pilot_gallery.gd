extends "res://scripts/main.gd"
## Authoring gallery calling the production semantic renderer. Explicit phase
## fixtures, not a gameplay/input traversal and not an independent acceptance.
var review_seconds:=0.0
var strip:=false
var failed_draws: Dictionary={}
var zoom_texture: Texture2D

func _ready() -> void:
	art=ArtLibrary.new()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	semantic_motion_preview=true
	set_process_input(false)
	set_process_unhandled_input(false)
	set_process(false)
	for path: String in SemanticMotionScript.paths("hero"): art.motion_texture(path)

func _process(_dt: float) -> void: pass

func _text(text: String, at: Vector2, font_size: int=16) -> void:
	draw_string(ThemeDB.fallback_font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("e6dfc6"))

func _ground(at: Vector2, factor: float) -> void:
	draw_rect(Rect2(at+Vector2(13,-6)*factor,Vector2(25,13)*factor),Color("765a3b"))
	var q:=at+Vector2(25,0)*factor
	draw_line(q-Vector2(3,0)*factor,q+Vector2(3,0)*factor,Color("c4ab61"),1)
	draw_line(q-Vector2(0,3)*factor,q+Vector2(0,3)*factor,Color("c4ab61"),1)
	draw_line(at-Vector2(8,0)*factor,at+Vector2(8,0)*factor,Color("446550"),1)

func _gesture(at: Vector2, phase: float, factor: float) -> void:
	_ground(at,factor)
	if not draw_semantic_action("hero",at,Vector2.RIGHT,"hoe",phase,47*factor,Color.WHITE,0,true):
		failed_draws[str(phase)]=true
		draw_rect(Rect2(at-Vector2(8,47)*factor,Vector2(16,47)*factor),Color.MAGENTA,false,1)

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("18332b"))
	_text("ENXADA E / AUTORIA EM REVISÃO",Vector2(26,34),22)
	_text("Renderer real · fixture de fase · Q fixo25px · starter · nenhuma aprovação implícita",Vector2(26,60),14)
	if strip:
		var sample:=SemanticMotionScript.sample("hero","hoe","right",0.5)
		if sample.is_empty(): _text("Sem clipe autoral; captura inválida",Vector2(26,100)); return
		var frames: Array=SemanticMotionScript._clip("hero","hoe","right").frames
		_text("Quadros nativos1×; ampliar o PNG por nearest para inspeção",Vector2(26,92),14)
		for index: int in frames.size():
			var x:=90.0+(index%5)*180
			var y:=205.0+floori(index/5.0)*145
			_gesture(Vector2(x,y),float(frames[index].start_phase),1)
			_text("%02d · %.3f"%[index,float(frames[index].start_phase)],Vector2(x-34,y+27),14)
		return
	_text("1× /47px",Vector2(190,150),18)
	_text("4× / pixels do render1×",Vector2(530,96),18)
	var time:=fposmod(review_seconds,1.2)
	var active:=time>=0.35 and time<0.77
	var phase:=Actions.body_phase("hoe",time-0.35) if active else 0.0
	var at:=Vector2(225,310)
	if active: _gesture(at,phase,1.0)
	else:
		_ground(at,1.0)
		draw_character("hero",at,Vector2.RIGHT,"idle",0,47)
	if zoom_texture!=null:
		draw_texture_rect(zoom_texture,Rect2(514,112,384,400),false)
	_text("%.3fs · %s · phase %.3f"%[review_seconds,"gesto" if active else "repouso",phase],Vector2(26,504),16)
