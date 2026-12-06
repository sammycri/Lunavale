extends Control
## Full native fish or insect on the habitat swatch. No animated shader is
## needed while reading. On a page change a short impression settles to rest.
const Plates:=preload("res://scripts/interface/mochila/pranchas.gd")
var habitat:String
var specimen:Texture2D
var backdrop:Texture2D
var night:=false
var tween:Tween
var drift:=0.0:
	set(v):
		drift=v
		queue_redraw()

func _ready()->void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	clip_contents=true
	resized.connect(queue_redraw)

func display(region:String,art:Texture2D,dark:bool,still:bool)->void:
	habitat=region if region in Plates.SITES else "meadow"
	backdrop=Plates.get_art(habitat)
	specimen=art
	night=dark
	if tween:tween.kill()
	drift=0
	if not still:
		drift=3
		tween=create_tween().set_trans(Tween.TRANS_SINE)
		tween.tween_property(self,"drift",0.0,.15)
	queue_redraw()

func _draw()->void:
	if not backdrop:return
	var src:=backdrop.get_size()
	# Preserve both banks and compress the quiet centre continuously.
	var span:=size.floor()
	if span.x<=0 or span.y<=0:return
	var tint:=Color(.5,.57,.8) if night else Color.WHITE
	var border:=120.0
	var w:=floorf(minf(span.x*.34,span.y*border/src.y))
	draw_texture_rect_region(backdrop,Rect2(0,0,w,span.y),Rect2(0,0,border,src.y),tint)
	draw_texture_rect_region(backdrop,Rect2(w,0,span.x-2*w,span.y),Rect2(border,0,src.x-2*border,src.y),tint)
	draw_texture_rect_region(backdrop,Rect2(span.x-w,0,w,span.y),Rect2(src.x-border,0,border,src.y),tint)
	if specimen:
		var actual:=specimen.get_size()
		var fit:=minf((span.y-4)/actual.y,(span.x-6)/actual.x)
		var dim:=actual*maxf(1.0,floorf(fit)) if fit>=0.99 else actual*fit
		var layer:=Rect2(((span-dim)*.5+Vector2(drift,0)).round(),dim.floor())
		draw_texture_rect(specimen,Rect2(layer.position+Vector2(2,4),layer.size),false,Color(0.11,0.08,0.18,.41))
		draw_texture_rect(specimen,layer,false)
	draw_rect(Rect2(Vector2.ZERO,span),Color(0.33,0.20,0.12,.35),false,1)
