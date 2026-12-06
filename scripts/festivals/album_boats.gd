extends RefCounted
const Picture=preload("res://scripts/festivals/boats_picture.gd")
const Course=preload("res://scripts/festivals/boats_course.gd")
const RIDE:=3.3


static func notes(work:Dictionary, piece:bool, back:bool, small:bool) -> Dictionary:
	if piece:
		return {"season":"Flâmulas de Iara","tip":"Dois recortes de vela",
			"voice":"A de cima pega vento primeiro." if small else
			"Iara fez as pontas de um resto de vela. A de cima pega vento primeiro. A outra parece ir atrás dela."}
	var n:=Picture.count(work)
	var tip:="Passagens · %d de 4" % n
	if not back:
		return {"season":"Casco de bolso","tip":tip,"voice":"Um prego de latão por passagem." if small else
			"Iara fez quatro furos no casco. Onde passei entre as boias, ela bateu um preguinho de latão."}
	var title:="Risco na água"
	var voice:="No lago, o risco que o barco fez sumiu depressa. Anotei no papel onde ele estava a cada par de boias."
	if small: voice="Anotei o rastro antes que sumisse."
	if int(work.get("grounded",0))>0:
		title="Pé na areia"
		voice="Quando o barco prendeu, as duas irmãs arregaçaram as mangas ao mesmo tempo. Trouxe areia no sapato."
		if small:voice="Ainda tenho areia no sapato."
	elif n==4:
		title="Quatro passagens"
		voice="Na última curva, tirei a mão da vela. Nara e Iara se encostaram no píer e deixaram o barquinho chegar sozinho."
		if small:voice="A última curva foi só do vento."
	return {"season":title,"tip":tip,"voice":voice}


static func paint(canvas:CanvasItem, size:Vector2, work:Dictionary, back:bool, progress:float, mounted:bool) -> void:
	if not back:
		Picture.dry(canvas,Rect2(Vector2(4,3),size-Vector2(8,6)),work,mounted)
		return
	# A tracing of the course between the four recorded positions,
	# distinct from the physical boat lying in its cedar cradle.
	var w:=minf(size.x-9,(size.y-6)*3)
	if w<9:return
	var h:=roundf(w/3.0)
	var paper:=Rect2(((size-Vector2(w,h))*.5).floor(),Vector2(w,h))
	canvas.draw_rect(Rect2(paper.position+Vector2(2,2),paper.size).grow(2),Color(.28,.18,.12,.28))
	canvas.draw_rect(paper.grow(2),Color("f8ebbc"))
	var tex:=Picture.Art.texture("boats_channel")
	if tex:canvas.draw_texture_rect(tex,paper,false)
	var p:=smoothstep(0,1,progress)
	_floaters(canvas,paper,work,p)
	var trace:Array=work.get("wake",[])
	var last:=Course.channel_point(paper,0,0)
	for j:int in range(1,42):
		var t:=minf(p,float(j)/41)
		var pt:=Course.channel_point(paper,t,Course.remembered(trace,t))
		if j%4!=0: canvas.draw_line(last.round(),pt.round(),Color(.85,.98,.83,.75),1)
		last=pt
		if t>=p:break
	var side:=clampf(w*.11,15,26)
	Picture.draw_model(canvas,Rect2(last-Vector2(side*.5,side-1),Vector2(side,side)),work,mounted,Color.WHITE,.12*sin(p*28))


static func _floaters(canvas:CanvasItem, paper:Rect2, work:Dictionary, progress:float) -> void:
	var ix:=clampi(int(work.get("course",0)),0,1)
	var pegs:=int(work.get("gates",0))
	for i in 4:
		var u:float=Course.GATES[i]
		var y:float=Course.CENTERS[ix][i]
		var lit:=u<=progress and Picture.passed(pegs,i)
		for pole in [-1,1]:
			var at:=Course.channel_point(paper,u,y+float(pole)*.34).round()
			var b:=Picture.Art.texture("boats_buoy_0" if pole<0 else "boats_buoy_1")
			var tall:=clampf(paper.size.x*.043,5,12)
			var sz:=Vector2(roundf(tall*.57),roundf(tall))
			if lit:
				canvas.draw_line(at-Vector2(3,0),at+Vector2(3,0),Color("fff198"),1.0)
			if b:
				canvas.draw_texture_rect(b,Rect2(at-Vector2(roundf(sz.x*.5),sz.y-1),sz),false)
