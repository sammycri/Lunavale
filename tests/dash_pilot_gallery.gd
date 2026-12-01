extends "res://scripts/main.gd"
## Art-only bench. Uses the production body renderer; no gameplay input claim.
const Motion := preload("res://scripts/actor_motion_catalog.gd")
var review_seconds := 0.0
var strip := false
var zoom_texture: Texture2D
var candidate: Dictionary = {}

func _ready() -> void:
	art=ArtLibrary.new()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)

func _process(_delta: float) -> void: pass

func install(value: Dictionary) -> void:
	candidate=value.duplicate(true)
	# Explicit isolated authoring override. The production catalog on disk is
	# untouched until independent review, and run retains its original frames.
	Motion.visual("hero").states.dash.right=candidate.clip.duplicate(true)

func label(value: String, at: Vector2, size: int = 16) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e4d3a2"))

func baseline(at: Vector2) -> void:
	draw_line(at-Vector2(36,0),at+Vector2(36,0),Color("60715b"),1)
	draw_line(at-Vector2(0,3),at+Vector2(0,3),Color("c1aa72"),1)

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("1c3028"))
	label("Lunavale / piloto de dash E / escala de jogo 47",Vector2(24,30),20)
	label("Fixture de arte, fases controladas; não valida o controlador ou desempenho.",Vector2(24,56),15)
	if strip:
		for column: int in range(9):
			var at:=Vector2(80+column*100,180)
			baseline(at)
			var phase:=float(column-1)/7.0 if column>0 else 0.0
			draw_character("hero",at,Vector2.RIGHT,"dash" if column>0 else "idle",phase)
			label("%.2f"%phase if column>0 else "idle",at+Vector2(-18,25),14)
		label("Fontes intactas, um canvas/pivô/escala; cruz é a origem do personagem.",Vector2(24,260),16)
		return
	var within:=fposmod(review_seconds,1.5)
	var active:=within>=0.6 and within<0.6+DASH_DURATION+0.06
	var phase:=clampf((within-0.6)/(DASH_DURATION+0.06),0,1)
	var at:=Vector2(250,350)
	baseline(at)
	draw_character("hero",at,Vector2.RIGHT,"dash" if active else "idle",phase)
	label("piloto E",at+Vector2(-32,30))
	var run_at:=Vector2(410,350)
	baseline(run_at)
	draw_character("hero",run_at,Vector2.RIGHT,"run" if active else "idle",phase)
	label("corrida atual",run_at+Vector2(-45,30))
	label("%.3f s / %s / fase %.3f"%[review_seconds,"dash" if active else "idle",phase],Vector2(24,95),16)
	label("Idle → dash finito de 0,30 s → idle",Vector2(24,130),16)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(600,190,288,300),false)
		label("3× nearest dos pixels já renderizados em 1×",Vector2(550,515),14)

