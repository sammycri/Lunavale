extends RefCounted
const Picture = preload("res://scripts/festivals/linen_picture.gd")


static func _design(work: Dictionary) -> String:
	var src: Array = work.get("motifs",[])
	if src.size()!=2:return "Folhas de Verdelume"
	var a: String=Picture.NAMES[clampi(int(src[0]),0,3)]
	var b: String=Picture.NAMES[clampi(int(src[1]),0,3)]
	if a==b:
		return "Duas folhas de "+a
	return a.capitalize()+" e "+b


static func notes(work:Dictionary, piece:bool, back:bool, small:bool) -> Dictionary:
	if piece:
		return {"season":"Pregador de Inês", "tip":"Madeira de poda",
				"voice":"Ganhei uma folha a mais no varal." if small else
				"Inês talhou uma folha em cada pregador. Quando prendo o pano, parece que tem uma brotando na beirada."}
	var title := "Linho de Verdelume"
	var voice := "Fiz uma dobra no meio e apertei as duas folhas. Fiquei com medo de abrir antes de a cor pegar."
	if small:voice="Será que a cor já pegou do outro lado?"
	var cells:Array=work.get("cells",[])
	if back and cells.size()==2:
		var x:=int(cells[0])%3
		var y:=int(cells[1])%3
		if x==2 and y==2:
			title="Asas na costura"
			voice="Na dobra, as marcas se encontraram. Sol disse que pareciam duas mariposas pousadas na linha."
			if small:voice="Na dobra pousaram duas mariposas."
		elif x==0 and y==0:
			title="Duas margens"
			voice="A tinta ficou nas beiradas. Sol passou o dedo pelo meio do pano, como quem segue o curso de um rio."
			if small:voice="Sol viu um rio entre as duas margens."
		elif x==y:
			title="Folhas em fila"
			voice="A segunda folha ficou bem debaixo da primeira. Quando bate o vento, parece que uma corre atrás da outra."
			if small:voice="Ao vento, uma folha segue a outra."
		elif abs(x-y)==2:
			title="Folhas ao vento"
			voice="Uma folha agarrou a costura. A outra quase fugiu pela franja. Sol foi buscar mais um pregador."
			if small:voice="Uma ficou na dobra. A outra quase fugiu."
		else:
			title="Par de folhas"
			voice="Eu até sabia onde a folha ia aparecer. Ainda assim, foi uma surpresa ver a primeira nervura nascer do outro lado."
			if small:voice="A primeira nervura apareceu na outra metade."
	return {"season":title, "tip":_design(work), "voice":voice}


static func paint(canvas:CanvasItem, size:Vector2, work:Dictionary, back:bool, progress:float, mounted:bool) -> void:
	var p:=smoothstep(0.0,1.0,progress)
	var open:=p if back else 1.0-p
	var amount:=sin(open*PI*.5)
	var half := floorf(minf((size.x-10)*.5,size.y-12))
	if half < 1:return
	var anchor:Vector2=((size-Vector2(half*(1+amount),half))*.5).round()
	var rect:=Rect2(anchor,Vector2(half*2,half))
	var shadow := Rect2(rect.position+Vector2(2,3),Vector2(half*(1+amount),half))
	canvas.draw_rect(shadow,Color(.37,.22,.15,.22))
	Picture.draw_cloth(canvas,rect,work,open)
	if mounted:
		var n:=clampf(half*.26,9,27)
		var pin:=Vector2(n,n*.92).round()
		var tex:=Picture.Art.texture("linen_piece")
		if tex:canvas.draw_texture_rect(tex,Rect2(anchor+Vector2(6,-6),pin),false)
