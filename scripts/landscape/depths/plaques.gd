extends RefCounted
## When contrast assistance is requested, duplicate the mechanical cues
## as outlined text. The interaction and journal text remain unchanged.
const W:=preload("res://scripts/e4_water_shrine.gd")
const L:=preload("res://scripts/e4_leaves_shrine.gd")
const E:=preload("res://scripts/e4_echo_shrine.gd")

static func caption(on:CanvasItem,foot:Vector2,s:String)->void:
	var at:=foot+Vector2(-70,19)
	var font:=ThemeDB.fallback_font
	on.draw_string_outline(font,at,s,HORIZONTAL_ALIGNMENT_CENTER,140,14,6,Color("162029"))
	on.draw_string(font,at,s,HORIZONTAL_ALIGNMENT_CENTER,140,14,Color("fff6cf"))

static func labels(on:CanvasItem,data:Dictionary)->void:
	var state:=int(data.get("state",0))
	match data.region:
		W.AREA:
			caption(on,W.METER,"Nível baixo" if (state&W.LOW) else "Nível alto")
			caption(on,W.GATE,"Retorno aberto" if (state&W.RETURN) else "Sob pressão")
			caption(on,W.FLOAT.get_center()+Vector2(0,27),"Flutuante alto" if W.crossing_ready(state) else "Flutuante baixo")
			caption(on,W.EXIT.get_center(),"Lago Sereno ↓")
		L.AREA:
			for k in range(4):
				var active:=bool(state&(1<<k))
				var yes:Array[String]=["Cisterna aberta","Canteiro oeste","Canteiro leste","Luz aberta"]
				var no:Array[String]=["Cisterna fechada","Dreno oeste","Dreno leste","Luz fechada"]
				caption(on,L.CONTROL_POINTS[k],yes[k] if active else no[k])
			caption(on,L.EXIT.get_center(),"Verdelume ↓")
		E.AREA:
			for k in range(3):
				caption(on,E.READINGS[k],E.GLYPHS[k])
				caption(on,E.CONTROLS[k],E.GLYPHS[k])
			caption(on,Vector2(512,329),"Resposta %d/3"%int(data.progress))
			caption(on,E.EXIT.get_center(),"Pedra Clara ↓")

