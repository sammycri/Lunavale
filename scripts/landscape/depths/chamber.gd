extends Resource
## One packed study per shrine; leaving the room releases both textures.
## The alpha byte of the mural selects surfaces for the atmosphere shader.
const FILE := "res://assets/art/landscape/depths/%s.res"
const PLACES := ["water_shrine","leaves_shrine","echo_shrine"]
const BLEED := 64
@export var place: String
@export var mural: Texture2D
@export var paints: Texture2D
@export var sprites: Texture2D
@export var cuts: Dictionary

static func path(location: String) -> String:
	return FILE % location

func fits(location: String, extent: Vector2) -> bool:
	return place==location and mural and paints and sprites and extent==Vector2(1024,704) and mural.get_size()==Vector2(860,621) and paints.get_size()==Vector2(256,2) and cuts.has("glow")

func stamp(canvas:CanvasItem,label:String,foot:Vector2,ink:=Color.WHITE)->void:
	var region:Rect2=cuts[label]
	var at:=(foot-region.size*Vector2(.5,1.)).round()
	canvas.draw_texture_rect_region(sprites,Rect2(at,region.size),region,ink)

func rectangle(canvas:CanvasItem,label:String,box:Rect2,ink:=Color.WHITE)->void:
	canvas.draw_texture_rect_region(sprites,box,cuts[label],ink)

func glow(canvas:CanvasItem,center:Vector2,extent:Vector2,ink:Color)->void:
	rectangle(canvas,"glow",Rect2(center-extent*.5,extent),ink)

func contact(canvas:CanvasItem,at:Vector2,radius:float)->void:
	glow(canvas,at+Vector2(4,-2),Vector2(radius*3.2,radius*.85),Color(0.05,0.03,0.09,.50))

func runnel(canvas:CanvasItem,path_points:Array,lit:float,age:float)->void:
	for n:int in path_points.size()-1:
		var a:Vector2=path_points[n]
		var b:Vector2=path_points[n+1]
		var direction:Vector2=(b-a).sign()
		var width:=a.distance_to(b)
		var upright:=bool(direction.y)
		var begin:Vector2=a.min(b)
		var count:=maxi(1,roundi(width/42.))
		for i:int in count:
			var unit:=width/count
			var span:Vector2=Vector2(12,unit+1.) if upright else Vector2(unit+1.,12)
			var axis:=Vector2(-6,i*unit) if upright else Vector2(i*unit,-6)
			var frame:=Rect2((begin+axis).round(),span.ceil())
			rectangle(canvas,"canal_v" if upright else "canal_h",frame)
		if lit>.001:
			var center:=Color(0.30,0.77,0.82,lit)
			canvas.draw_line(a,b,center,3.)
			var t:=fposmod(age*26.,38.)
			while t+6<width:
				canvas.draw_line(a+t*direction,a+(t+6)*direction,Color(.73,.95,.83,.76*lit))
				t+=38.
