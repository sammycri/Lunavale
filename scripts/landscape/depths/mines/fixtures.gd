extends Resource
const PATH:="res://assets/art/landscape/depths/mines/%s.res"
const LAYERS:=["slate","masonry","bedrock","fault","cistern","rootvault"]
@export var texture:Texture2D
@export var frames:Dictionary

static func field(id:String)->String:return PATH%id

func draw(canvas:CanvasItem,id:String,foot:Vector2,tint:=Color.WHITE,scale:=1.)->void:
	var cut:Rect2=frames[id]
	var size:Vector2=(cut.size*scale).round()
	canvas.draw_texture_rect_region(texture,Rect2((foot-size*Vector2(.5,1.)).round(),size),cut,tint)

func span(canvas:CanvasItem,id:String,left:Vector2,width:float,color:Color)->void:
	var cut:Rect2=frames[id]
	var n:=maxi(1,roundi(width/88.))
	for i in n:
		var at:=left+Vector2(roundf(width*i/n),0)
		canvas.draw_texture_rect_region(texture,Rect2(at,Vector2(ceilf(width/n),cut.size.y)),cut,color)

func glow(canvas:CanvasItem,center:Vector2,size:Vector2,tint:Color)->void:
	canvas.draw_texture_rect_region(texture,Rect2((center-size*.5).round(),size),frames.glow,tint)

func contact(canvas:CanvasItem,foot:Vector2,w:float)->void:
	glow(canvas,foot+Vector2(1,-1),Vector2(w*1.8,w*.43),Color(.08,.04,.08,.42))
