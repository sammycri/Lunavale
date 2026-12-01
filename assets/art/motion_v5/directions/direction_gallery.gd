extends "res://scripts/main.gd"
## Art fixture: actual production body draw at47px, no controller-input claim.
const Motion=preload("res://scripts/actor_motion_catalog.gd")
var candidate: Dictionary={}
var vector:=Vector2.DOWN
var review_seconds:=0.0
var strip:=false

func _ready() -> void:
	art=ArtLibrary.new()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)

func _process(_delta: float) -> void: pass

func install(value: Dictionary) -> void:
	candidate=value.duplicate(true)
	vector={"down":Vector2.DOWN,"down_right":Vector2(1,1),"right":Vector2.RIGHT,"up_right":Vector2(1,-1),"up":Vector2.UP,"up_left":Vector2(-1,-1),"left":Vector2.LEFT,"down_left":Vector2(-1,1)}[str(candidate.motion_direction)].normalized()
	Motion.visual("hero").states.dash[str(candidate.motion_direction)]=candidate.clip.duplicate(true)

func label(value: String, at: Vector2, size: int = 16) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e4d3a2"))

func baseline(at: Vector2) -> void:
	draw_line(at-Vector2(36,0),at+Vector2(36,0),Color("60715b"),1)
	draw_line(at-Vector2(0,3),at+Vector2(0,3),Color("c1aa72"),1)

func _draw() -> void:
	if candidate.is_empty(): return
	draw_rect(Rect2(0,0,960,540),Color("1c3028"))
	label("Lunavale / dash "+str(candidate.direction)+" / Main.draw_character 47px",Vector2(24,30),20)
	label("Bancada estacionária; fases controladas, sem aceite do controlador ou desempenho.",Vector2(24,56),15)
	if strip:
		for column: int in range(candidate.clip.frames.size()):
			var at:=Vector2(65+column*102,190)
			baseline(at)
			var phase: float=(float(column)+0.5)/float(candidate.clip.frames.size())
			draw_character("hero",at,vector,"dash",phase)
			label("clip "+str(column),at+Vector2(-24,26),14)
		label("Um recorte/pivô para todos os quadros. O último quadro usa a referência neutra exata.",Vector2(24,300),16)
		label("A fonte gerada08 permanece preservada e é analisada separadamente.",Vector2(24,327),16)
		return
	var within:=fposmod(review_seconds,1.0)
	var active:=within>=0.35 and within<0.65
	var phase:=clampf((within-0.35)/0.30,0,1)
	for column: int in range(3):
		var at:=Vector2(210+column*230,315)
		baseline(at)
		var state: String="idle" if column==0 or not active else ("dash" if column==1 else "run")
		draw_character("hero",at,vector,state,phase)
		label(["repouso de referência","candidato finito","corrida atual"][column],at+Vector2(-70,35),16)
	label("%.3f s / %s / fase %.3f"%[review_seconds,"dash" if active else "idle",phase],Vector2(24,100),16)
	label("Idle → ação finita0,30s → idle; fontes e escala nativas.",Vector2(24,130),16)
	label("Revisão de volume, apoio, identidade, fechamento e distinção do gesto.",Vector2(24,470),16)
