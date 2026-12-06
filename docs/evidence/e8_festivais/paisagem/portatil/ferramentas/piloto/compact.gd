extends Texture2D
## Full logical canvas backed by the compact image. Commands keep
## their pivots, virtual dimensions, sorting and direction. Raw reads
## and irregular clipping use the original approved resource.
var native:=Vector2i.ZERO
var path:=""
var positions:Dictionary={}
var page:Texture2D
var parts:Dictionary={}
var fallback:Texture2D
static var drawn:=0
static var irregular:=0
static var full_reads:=0

func setup(board:Resource,origin:String)->void:
	var data:Dictionary=board.sources[origin]
	native=data.size
	path=origin
	positions=data.crops
	page=board.page
	var image:Image=page.get_image()
	for src:Rect2 in positions:
		var packed:Rect2=positions[src][1]
		if not packed.has_area():continue
		var cell:=image.get_region(Rect2i(packed.grow(1)))
		var holder:=Vector2i(native)
		while holder.x/2>=cell.get_width():holder.x/=2
		while holder.y/2>=cell.get_height():holder.y/=2
		var texture:=Image.create_empty(holder.x,holder.y,false,Image.FORMAT_RGBA8)
		texture.blit_rect(cell,Rect2i(Vector2i.ZERO,cell.get_size()),Vector2i.ZERO)
		parts[src]=ImageTexture.create_from_image(texture)

func _get_width()->int:return native.x
func _get_height()->int:return native.y
func _has_alpha()->bool:return true

func original()->Texture2D:
	if not fallback:
		full_reads+=1
		fallback=load(path)
	return fallback

func _get_rid()->RID:return original().get_rid()
func _draw_rect_region(target:RID,rect:Rect2,src:Rect2,tint:Color,transpose:bool,clip_uv:bool)->void:
	var patch:Array=positions.get(src,[])
	if patch.is_empty() or transpose or rect.size.x<=0. or rect.size.y<=0.:
		irregular+=1
		original().draw_rect_region(target,rect,src,tint,transpose,clip_uv)
		return
	drawn+=1
	var cut:Rect2=patch[0]
	var packed:Rect2=patch[1]
	if cut.has_area():
		var ratio:=rect.size/src.size
		var at:=Rect2(rect.position+cut.position*ratio,cut.size*ratio)
		var small:Texture2D=parts[src]
		small.draw_rect_region(target,rect,Rect2(Vector2.ONE-cut.position,src.size),tint,false,clip_uv)

func _draw_rect(target:RID,rect:Rect2,tile:bool,tint:Color,transpose:bool)->void:
	original().draw_rect(target,rect,tile,tint,transpose)

func _draw(target:RID,at:Vector2,tint:Color,transpose:bool)->void:
	original().draw(target,at,tint,transpose)



