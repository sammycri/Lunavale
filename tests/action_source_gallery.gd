extends "res://scripts/main.gd"
const Motion=preload("res://scripts/actor_motion_catalog.gd")
const BASE="res://assets/art/action_v5/hoe_south_north/"
var strip:=true
var review_seconds:=0.0

func _ready() -> void:
	art=ArtLibrary.new();texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false);set_process_input(false);set_process_unhandled_input(false)
	for view: String in ["south","north"]:
		var frames: Array=[]
		var top:=12 if view=="south" else 14
		for index: int in 15:
			frames.append({"path":BASE+view+"/cycle_01/source_frames/%02d.png"%index,"rect":[16,top,64,64],"pivot":[32,72-top],"registration_offset":[0,0],"hand":[32,42],"hand_authored":false})
		Motion.visual("hero").states["source_"+view]={"down" if view=="south" else "up":{"fps":30,"frames":frames}}

func _process(_delta: float) -> void:pass

func label(value: String,at: Vector2,size: int=15) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e4d3a2"))

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("1c3028"))
	label("Lunavale / fontes originais dos ciclos S/N / corpo sem ferramenta / 47px",Vector2(24,28),20)
	label("Recorte transparente comum validado nos30 PNGs. Sem retoque, reescala por quadro ou aprovação.",Vector2(24,53),15)
	for row: int in 2:
		var view: String="south" if row==0 else "north"
		var vector:=Vector2.DOWN if row==0 else Vector2.UP
		var base_y:=150+row*230
		label(view,Vector2(24,base_y-65),16)
		if strip:
			for index: int in 15:
				var at:=Vector2(70+(index%8)*100,base_y+(index/8)*80)
				draw_line(at-Vector2(30,0),at+Vector2(30,0),Color("60715b"),1)
				draw_character("hero",at,vector,"source_"+view,(float(index)+0.5)/15.0)
				label(str(index),at+Vector2(-6,19),13)
		else:
			var within:=fposmod(review_seconds,1.8)
			var active:=within>=0.5 and within<1.1
			var phase:=clampf((within-0.5)/0.6,0,1)
			var at:=Vector2(400,base_y+40)
			draw_line(at-Vector2(60,0),at+Vector2(60,0),Color("60715b"),1)
			draw_character("hero",at,vector,"source_"+view if active else "idle",phase)
			label("%.3fs / fase%.3f"%[review_seconds,phase],Vector2(100,base_y+70))
		draw_character("hero",Vector2(880,base_y),vector,"idle",0)
		label("idle normal",Vector2(835,base_y+25),13)
