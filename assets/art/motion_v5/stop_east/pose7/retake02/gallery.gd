extends "res://scripts/main.gd"
const Motion=preload("res://scripts/actor_motion_catalog.gd")
var review_seconds:=0.0
var review_frame:=0
var strip:=false
var zoom_texture: Texture2D
var candidate: Dictionary={}
var rendered_state:="idle"
var rendered_phase:=0.0
var rendered_source:=-1

func _ready() -> void:
	art=ArtLibrary.new()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false);set_process_input(false);set_process_unhandled_input(false)

func _process(_delta: float) -> void: pass

func install(value: Dictionary) -> void:
	candidate=value.duplicate(true)
	Motion.visual("hero").states["settle_pose7"]={"right":candidate.clip.duplicate(true)}
	for frame: Dictionary in candidate.clip.frames:
		var png:=Image.new()
		if png.load_png_from_buffer(FileAccess.get_file_as_bytes(str(frame.path)))!=OK:push_error("Unreadable authoring source");continue
		art.textures[str(frame.path)]=ImageTexture.create_from_image(png)

func label(value: String,at: Vector2,size: int=16) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e4d3a2"))

func baseline(at: Vector2) -> void:
	draw_line(at-Vector2(36,0),at+Vector2(36,0),Color("60715b"),1)
	draw_line(at-Vector2(0,3),at+Vector2(0,3),Color("c1aa72"),1)

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("1c3028"))
	label("Lunavale / parada E / saída da corrida na pose7",Vector2(24,30),20)
	label("Bancada de autoria: 1× real47px; fase fornecida pela bancada, sem controlador.",Vector2(24,56),15)
	if strip:
		for column: int in range(candidate.clip.frames.size()):
			var at:=Vector2(60+column*(840.0/maxi(1,candidate.clip.frames.size()-1)),180)
			baseline(at)
			draw_character("hero",at,Vector2.RIGHT,"settle_pose7",float(candidate.clip.phase_starts[column]))
			label(candidate.selection.labels[column],at+Vector2(-44,25),14)
		label("Intermediários preservados; 7→raw1→raw8→idle; recuperação própria sob revisão. Sem publicação.",Vector2(24,280),16)
		return
	var tick:=posmod(review_frame,54)
	var within:=float(tick)/30.0
	var state:="idle"
	var phase:=0.0
	if tick>=9 and tick<27:
		state="run";phase=fposmod((7.5+float(tick-26)*20.0/30.0)/8.0,1)
	elif tick>=27 and float(tick-27)/30.0<float(candidate.duration_seconds):
		state="settle_pose7";phase=clampf((float(tick-27)/30.0)/float(candidate.duration_seconds),0,1)
	rendered_state=state;rendered_phase=phase
	rendered_source=int(Motion.sample("hero",state,"right",phase).get("frame",-1))
	var at:=Vector2(250.25,350.25)
	baseline(at)
	draw_character("hero",at,Vector2.RIGHT,state,phase)
	label("%.3fs / %s / fase%.3f / quadro%d"%[review_seconds,state,phase,rendered_source],Vector2(24,95),16)
	label("Posição fracionária fixa; entrada run7/registro0,1 e saída idle/registro0,0 originais.",Vector2(24,130),15)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(600,190,288,300),false)
		label("3× nearest dos mesmos pixels lógicos",Vector2(580,515),14)
