extends Control
## Intimate stills in the letter sequence. Only the current still is loaded.
## Steam is drawn at the coffee surface, transformed with the same crop as the image.
const ShelfArt := preload("res://scripts/festivals/illustrations.gd")
const Hand := preload("res://scripts/festivals/letter_ink.gd")
const CUP_TEXTURE = "res://assets/art/festivals/post_cups.png"
const RECEIVED = "res://assets/art/opening/message.png"
const JOURNEY = "res://assets/art/opening/valley_title.png"
var _image:Texture2D
var _folio:Texture2D
var _wax:Texture2D
var _mode:String
var _words:Label
var _hand:=Hand.new()
var _scripted:=false
var _dry:=true
var _write_time:=1.0
var _large:=false
var _quiet:=false
var _clock:=0.0
var _frame:=0
var _point:=Vector2(.5,.5)

func configure(mode:String, inscription:String, quiet:bool, large:bool)->void:
	_mode=mode
	_quiet=quiet
	_large=large
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents=true
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	match mode:
		"message":
			_image=load(RECEIVED)
			_point=Vector2(.36,.57)
		"bus":
			_image=load(JOURNEY)
			_point=Vector2(.54,.48)
		"cups":
			_image=load(CUP_TEXTURE)
			_point=Vector2(.50,.50)
		"draft","sealed","kept":
			_image=ShelfArt.texture("post_desk")
			_folio=ShelfArt.texture("memory_spread")
			_wax=ShelfArt.texture("post_seal")
			_point=Vector2(.5,.55)
			if not inscription.is_empty():
				_words=Label.new()
				_words.name="Inscription"
				_words.text=inscription
				_words.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
				_words.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
				_words.autowrap_mode=TextServer.AUTOWRAP_OFF
				_words.add_theme_color_override("font_color",Color("3d2b30"))
				_words.add_theme_constant_override("line_spacing",0)
				_words.mouse_filter=Control.MOUSE_FILTER_IGNORE
				_scripted=not _large and _hand.write(inscription)
				_write_time=clampf(inscription.length()*.055,0.45,1.4)
				if _scripted:
					_words.modulate.a=0.0
					_dry=_mode!="draft" or _quiet
				add_child(_words)
	resized.connect(_arrange)
	_arrange()

func _ready()->void:
	set_process((_mode=="cups" and not _quiet) or not _dry)

func _arrange()->void:
	if _words:
		var rect:=paper_rect()
		var font:=_words.get_theme_font("font")
		var points:=22 if _large else 19
		while points>15 and font.get_string_size(_words.text,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x>rect.size.x-24:
			points-=1
		_words.add_theme_font_size_override("font_size",points)
		_words.position=rect.position+Vector2(12,1)
		_words.size=(rect.size-Vector2(24,2)).max(Vector2.ZERO)
	queue_redraw()

func paper_rect()->Rect2:
	var max_height:=maxf(size.y-10,0)
	var sheet:=Vector2(minf(maxf(size.x-36,0),414),
		minf(max_height,98)).floor()
	# Lower the letter toward the edge of the writing surface on tall screens.
	var x:=floorf((size.x-sheet.x)/2)
	var y:=floorf((size.y-sheet.y)*.69)
	return Rect2(Vector2(x,y),sheet)

func _process(delta:float)->void:
	_clock=fposmod(_clock+delta,240.0)
	if not _dry and _clock>=_write_time:
		_dry=true
		set_process(false)
		queue_redraw()
	var now:=int(_clock*18)
	if now!=_frame:
		_frame=now
		queue_redraw()

func _draw()->void:
	if _image==null or size.x<1 or size.y<1:
		return
	var source:=_image.get_size()
	var zoom:=maxf(size.x/source.x,size.y/source.y)
	var crop_size:=size/zoom
	var offset:Vector2=(source*_point-crop_size*.5).clamp(Vector2.ZERO,source-crop_size)
	draw_texture_rect_region(_image,Rect2(Vector2.ZERO,size),Rect2(offset,crop_size))
	if _mode=="cups" and not _quiet:
		# The painted coffee surfaces sit at these positions in the original.
		for cup: Vector2 in [Vector2(.418,.412),Vector2(.592,.337)]:
			var lo:=0.3 if cup.x>.5 else 0.0
			vapor((source*cup-offset)*zoom,maxf(0.7,zoom),lo)
	if _folio:
		draw_paper()
	draw_rect(Rect2(0,size.y-2,size.x,2),Color(.20,.10,.06,.42))

func draw_paper()->void:
	var page:=paper_rect()
	if not page.has_area():
		return
	draw_rect(Rect2(page.position+Vector2(3,4),page.size),Color(.14,.08,.04,.46))
	draw_texture_rect_region(_folio,page,Rect2(43,29,250,101))
	if _scripted:
		_hand.ink_on(self,page,1.0 if _dry else _clock/_write_time)
	draw_rect(page,Color("a68062"),false,1)
	var corner:=page.position+Vector2(page.size.x-1,1)
	draw_colored_polygon(PackedVector2Array([corner-Vector2(12,0),corner,corner+Vector2(0,12)]),Color("d4b491"))
	if _mode=="sealed" and _wax:
		var dims:=Vector2(26,25)
		draw_texture_rect(_wax,Rect2(page.end-dims-Vector2(5,2),dims),false)
	elif _mode=="kept":
		var x:=page.position.x+10
		draw_line(Vector2(x,page.position.y+2),Vector2(x,page.end.y-2),Color("c6a886"),1)
	elif not _words:
		for i in 3:
			var y:=floorf(page.position.y+page.size.y*(.41+i*.13))
			draw_line(Vector2(page.position.x+23,y),Vector2(page.end.x-23,y),Color(.53,.31,.21,.18),1)
		# A pencil at rest on the otherwise blank page.
		var end:=Vector2(page.end.x-13,page.end.y-7)
		var start:=end-Vector2(58,18)
		draw_line(start+Vector2(1,1),end+Vector2(1,1),Color("7b5b50"),4)
		draw_line(start,end,Color("bb7748"),4)
		draw_line(start+Vector2(3,0),end,Color("eed19a"),1)
		draw_line(start-Vector2(5,1),start,Color("d5ab7e"),3)
		draw_line(start-Vector2(7,2),start-Vector2(5,1),Color("433532"),2)

func vapor(at:Vector2,zoom:float,phase:float)->void:
	for trail in 2:
		var time:=_frame/18.0
		var t:=fposmod(time/3.9+.5*trail+phase,1.0)
		var pulse:=sin(PI*t)
		var low:=at-Vector2((trail-.5)*11.0,5.0+31*t)*zoom
		var prev:=low
		for j in range(1,9):
			var height:=j/8.0
			var drift:=sin(time*1.25+height*3.9+float(trail)+phase)*5.8*height
			var next:Vector2=(low+Vector2(drift,-height*(14+29*t))*zoom).round()
			if not next.is_equal_approx(prev):
				draw_line(prev,next,Color(1.0,.92,.77,.29*pulse*(1-height*.83)),
					maxf(1.0,roundf((2.8-height)*zoom)),false)
			prev=next
