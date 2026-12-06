extends RefCounted
const Picture = preload("res://scripts/festivals/broth_picture.gd")
const GARNISH:=["alho dourado","cebolinha","pão tostado"]
const LABELS:=["Caneca de Joana","Tigela azul","Pote de barro"]
const SERVE:=1.05


static func notes(work:Dictionary, piece:bool, back:bool, small:bool) -> Dictionary:
	if piece:
		return {"season":"Trançado de Ema","tip":"Descanso de junco","voice":
			"A mesa já tem lugar marcado." if small else
			"Ema trançou o descanso pra caneca não marcar a madeira. Deixei na mesa. Marca o lugar de quem vai chegar."}
	var vessel:=clampi(int(work.get("vessel",0)),0,2)
	var n:=clampi(int(work.get("level",1)),1,4)
	var first:=clampi(int(work.get("topping",0)),0,2)
	var tip:="%d %s · %s" % [n,"concha" if n==1 else "conchas",GARNISH[first]]
	if not back:
		return {"season":"Caneca de Joana","tip":"Alça trançada",
			"voice":"Joana esquentou as duas mãos." if small else
			"Joana se sentou e envolveu a louça com as duas mãos. Pela primeira vez naquela noite, deixou a panela com a gente."}
	var text := ["Ela pescou as fatias de alho antes que amolecessem. Cedeu o lugar ao lado pra eu provar também.",
		"Joana soprou a cebolinha pra longe da borda. A colher ficou esquecida no descanso, verde até o cabo.",
		"Joana afundou cada pãozinho com a colher. Guardou o último pra quando a conversa acabasse."]
	var short_text:=["O alho ainda estava crocante.","A cebolinha fugiu da colher.","O pão cresceu dentro do caldo."]
	return {"season":LABELS[vessel],"tip":tip,"voice":short_text[first] if small else text[first]}


static func paint(canvas:CanvasItem,size:Vector2,work:Dictionary,back:bool,progress:float,mounted:bool) -> void:
	var area:=Rect2(Vector2(3,3),size-Vector2(6,6))
	if not area.has_area():return
	if not back:
		Picture.draw_keepsake(canvas,area,work,mounted)
		return
	# This is the actual dish served at the table, complete with the
	# amount and finishing touch recorded for Joana.
	var item:=clampi(int(work.get("vessel",0)),0,2)
	var sc:=minf(area.size.x/115.,area.size.y/94.)
	var center:=(area.get_center()+Vector2(0,6*sc)).round()
	var sample:=work.duplicate()
	var u:=smoothstep(.0,.73,progress)
	sample["level"]=float(work.get("level",1))*u
	if progress<.86:sample["topping"]=-1
	Picture.draw_serving(canvas,center,sample,sc)
	var surface:=Picture.surface(item,center,sc,float(sample.level))
	if progress>=.06 and progress<.70:
		var q:=surface.get_center()-Vector2(0,18)*sc
		var col:=Color("f5ac42")
		canvas.draw_line(q.round(),surface.get_center().round(),col,3*sc)
		var d:=minf(sc*35,q.y-area.position.y+4)
		if d>6:canvas.draw_texture_rect(Picture.Art.texture("broth_ladle"),Rect2((q-Vector2(.24*d,.86*d)).round(),Vector2(d,d).round()),false)
	if progress>.65:
		Picture.steam(canvas,surface.get_center(),progress*1.32,sc*.55)
