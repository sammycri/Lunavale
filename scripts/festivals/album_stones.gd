extends RefCounted
const Picture=preload("res://scripts/festivals/stones_picture.gd")
const BEAT := Picture.BEAT
const STRIKE:=Picture.STRIKE
const MUSIC:=4*BEAT
const RIDE:=MUSIC+.6
const NAMES:=["pausa","funda","clara","fendida"]


static func notes(work:Dictionary, piece:bool, back:bool, small:bool) -> Dictionary:
	if piece:
		return {"season":"Sino de Rui","tip":"Bronze da oficina",
			"voice":"O sino sempre chega por último." if small else
			"Rui me pediu pra esperar a pedra parar de vibrar antes de tocar o sino. Às vezes isso demora um bocado."}
	var tip:="Eco · %d de 4 tempos" % int(work.get("echo",0))
	if not back:
		return {"season":"Lasca de canto","tip":tip,"voice":"A pedra rachada ainda canta." if small else
			"A pedra saiu rachada da oficina. Mara escutou o som antes de decidir se ela prestava. Foi a primeira que guardou."}
	var array:Array=work.get("notes",[])
	var rest:=-1
	var line:=PackedStringArray()
	for i in 4:
		var note:=Picture.chip(work,i)
		if note==0:rest=i
		line.append(NAMES[note])
	var voice:="Mara levantou o malho e esperou. Dava pra ouvir a pedra anterior até o toque seguinte."
	if small:voice="Mara esperou até o toque seguinte."
	if rest==0:
		voice="Pus a pausa no começo. Vi quatro pessoas prenderem a respiração antes de a primeira pedra soar."
		if small:voice="Prendi a respiração antes do toque."
	elif rest==3:
		voice="Deixei o último tempo vazio. Fiquei ouvindo a laje até o som sumir no caminho da pensão."
		if small:voice="Ouvi o último toque até ele sumir."
	return {"season":"Minha resposta","tip":" · ".join(line).capitalize(),"voice":voice}


static func paint(canvas:CanvasItem, size:Vector2, work:Dictionary, back:bool, seconds:float, mounted:bool, reduced:=false) -> void:
	var area:=Rect2(Vector2(4,3),size-Vector2(8,6))
	if not area.has_area():return
	if not back:
		Picture.draw_keepsake(canvas,area,work,mounted)
		return
	var w:=minf(area.size.x,area.size.y*3.2)
	var thick:=roundf(w*.31)
	var board:=Rect2((size-Vector2(w,thick))*.5,Vector2(w,thick))
	var dx:=w/(4.8 if mounted else 4.2)
	var base:=board.position+Vector2(dx*.62,thick*.52)
	var pulse:=seconds/BEAT
	var slot:=mini(floori(pulse),4)
	var is_on:=seconds>=0 and seconds<=MUSIC+.45 and (mounted or slot<4)
	var t:=fposmod(seconds,BEAT)
	for i in 4:
		var pt:=base+Vector2(dx*i,0)
		var sz:=Vector2(dx*.93,dx*.48).round()
		var below:=Rect2((pt-sz*.5+Vector2(0,dx*.19)).round(),sz)
		if is_on and slot==i:
			canvas.draw_rect(below.grow(2),Color("8f6637"),false,2.0)
		canvas.draw_texture_rect(Picture.Art.texture("stones_pad"),below,false)
		var index:=Picture.chip(work,i)
		var slab:=Picture.Art.texture(Picture.SLABS[index])
		if not slab:continue
		var k:=minf(dx*.79/slab.get_width(),dx*.53/slab.get_height())
		var dim:=(k*slab.get_size()).round()
		var rock_at:=pt
		if not reduced and is_on and slot==i and index!=0:
			rock_at.y+=roundf(2*(1-smoothstep(.0,.08,absf(t-STRIKE))))
		canvas.draw_texture_rect(slab,Rect2((rock_at-dim*.5).round(),dim),false)
	if mounted:
		var bell:=Picture.Art.texture("stones_piece")
		var p:=base+Vector2(dx*3.85,0)
		var sz:=Vector2(dx*.53,dx*.74)
		if slot==4 and is_on:
			if not reduced:p.x+=roundf(1.5*sin(t*24))
			canvas.draw_rect(Rect2(p-sz*.56,sz*1.12),Color("8f6637"),false,2)
		canvas.draw_texture_rect(bell,Rect2((p-sz*.5).round(),sz.round()),false)
	if is_on and slot<4 and not reduced:
		var p:=base+Vector2(slot*dx,0)
		var peak:=dx*.49
		if t<STRIKE:
			var fall:=t/STRIKE
			p.y-=peak*(1-fall*fall)
		else:
			var lift:=clampf((t-STRIKE)/.23,0,1)
			p.y-=peak*(1.0-(1-lift)*(1-lift))
			if slot<3:p.x+=dx*smoothstep(.23,BEAT,t)
			elif t>.29:return
		if Picture.chip(work,slot)==0:
			p.y=base.y-peak
		var m:=Picture.Art.texture("stones_mallet")
		var sz:=Vector2(dx*.59,dx*.45)
		canvas.draw_texture_rect(m,Rect2((p-dx*.09*Vector2.ONE).round(),sz.round()),false)
