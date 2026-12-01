extends "res://scripts/main.gd"
const Motion=preload("res://scripts/actor_motion_catalog.gd")
var review_seconds:=0.0
var strip:=false
var zoom_texture: Texture2D
var candidate: Dictionary={}

func _ready() -> void:
	art=ArtLibrary.new()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false); set_process_input(false); set_process_unhandled_input(false)

func _process(_delta: float) -> void: pass

func install(value: Dictionary) -> void:
	candidate=value.duplicate(true)
	Motion.visual("hero").states["settle"]={"right":candidate.clip.duplicate(true)}

func label(value: String,at: Vector2,size: int=16) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e4d3a2"))

func baseline(at: Vector2) -> void:
	draw_line(at-Vector2(36,0),at+Vector2(36,0),Color("60715b"),1)
	draw_line(at-Vector2(0,3),at+Vector2(0,3),Color("c1aa72"),1)

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("1c3028"))
	label("Lunavale / piloto de parada E / escala de jogo47",Vector2(24,30),20)
	label("Bancada estacionária: corrida → assentamento → idle. Não valida o controlador.",Vector2(24,56),15)
	if strip:
		for column: int in range(candidate.clip.frames.size()):
			var at:=Vector2(80+column*100,180)
			baseline(at)
			var phase: float=float(candidate.clip.get("phase_starts",[])[column]) if candidate.clip.has("phase_starts") else (float(column)+0.5)/candidate.clip.frames.size()
			draw_character("hero",at,Vector2.RIGHT,"settle",phase)
			label(str(column),at+Vector2(-5,25),14)
		label("Referências e seleção estão na candidata; todas as fontes permanecem preservadas.",Vector2(24,260),16)
		return
	var within:=fposmod(review_seconds,1.8)
	var state:="idle"
	var phase:=0.0
	if within>=0.3 and within<0.95:
		state="run"; phase=fposmod((within-0.3)/0.65*1.82,1)
	elif within>=0.95 and within<0.95+float(candidate.get("duration_seconds",0.24)):
		state="settle"; phase=clampf((within-0.95)/float(candidate.get("duration_seconds",0.24)),0,1)
	var at:=Vector2(250,350)
	baseline(at)
	draw_character("hero",at,Vector2.RIGHT,state,phase)
	label("%.3fs / %s / fase%.3f"%[review_seconds,state,phase],Vector2(24,95),16)
	label("Entrada/saída usam os catálogos normais; somente settle está em memória.",Vector2(24,130),15)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(600,190,288,300),false)
		label("3× nearest dos pixels de jogo",Vector2(590,515),14)
