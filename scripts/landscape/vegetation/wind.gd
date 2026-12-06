extends RefCounted
## A single draw per tree. The stationary lower rows anchor the wood.
## The same horizontal deformation is sampled in the visibility test.
const CURVE := [1.0,.93,.58,.04,0.0,0.0,0.0]
const BANDS:=6
const UNIT:=.0025
const MINIMUM:=-16
const MAXIMUM:=36
static var shapes:Array[ArrayMesh]=[]


static func prepare()->void:
	if shapes:return
	for step:int in range(MINIMUM,MAXIMUM+1):
		var offsets:=PackedVector2Array()
		var texcoords:=PackedVector2Array()
		var indices:=PackedInt32Array()
		for i in range(BANDS+1):
			var y:=float(i)/BANDS
			var x:=float(CURVE[i])*UNIT*step
			offsets.append(Vector2(x,y))
			offsets.append(Vector2(x+1.0,y))
			texcoords.append(Vector2(0.0,y))
			texcoords.append(Vector2(1.0,y))
			if i:
				var j:=i*2
				indices.append_array(PackedInt32Array([j-2,j-1,j,j,j-1,j+1]))
		var attrs:=Array()
		attrs.resize(Mesh.ARRAY_MAX)
		attrs[Mesh.ARRAY_VERTEX]=offsets
		attrs[Mesh.ARRAY_TEX_UV]=texcoords
		attrs[Mesh.ARRAY_INDEX]=indices
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,attrs,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES)
		shapes.append(mesh)


static func phase(pos_phase:float,size:Vector2,at:float,weather:String,reduced:bool)->int:
	if reduced:return 0
	var wave:=sin(1.24*at-pos_phase)+.23*cos(2.07*at+pos_phase)
	var bend:float=.0115*wave
	if weather=="wind":bend=.026+.022*wave+.008*sin(at*3.83+pos_phase)
	elif weather=="rain":bend=.009+.017*wave
	elif weather=="snow":bend=.006*wave
	if size.y<55:bend*=1.7
	return clampi(roundi(bend*size.y/(size.x*UNIT)),MINIMUM,MAXIMUM)


static func draw(canvas:CanvasItem,texture:Texture2D,rect:Rect2,state:int,tint:Color)->void:
	if state==0:
		canvas.draw_texture_rect(texture,rect,false,tint)
		return
	if shapes.is_empty():prepare()
	var transform:=Transform2D(Vector2(rect.size.x,0),Vector2(0,rect.size.y),rect.position)
	canvas.draw_mesh(shapes[state-MINIMUM],texture,transform,tint)


static func shift(y:float,width:float,state:int)->float:
	var row:=clampf(y,0.0,1.0)*BANDS
	var r:=mini(BANDS-1,floori(row))
	return lerpf(CURVE[r],CURVE[r+1],row-float(r))*width*UNIT*float(state)


static func overlaps(mask:BitMap,rect:Rect2,state:int,body:Rect2)->bool:
	var bottom:=ceili(minf(rect.end.y,body.end.y)-.5)
	var top:=ceili(maxf(rect.position.y,body.position.y)-.5)
	if bottom<=top:return false
	var pixels:=Vector2(mask.get_size())
	var rx:=pixels.x/rect.size.x
	for iy:int in range(top,bottom):
		var y:float=(float(iy)+.5-rect.position.y)/rect.size.y
		var left:=rect.position.x+shift(y,rect.size.x,state)
		var start:=ceili(maxf(left,body.position.x)-.5)
		var finish:=ceili(minf(left+rect.size.x,body.end.x)-.5)
		if start>=finish:continue
		var sy:=mini(int(y*pixels.y),int(pixels.y)-1)
		for ix:int in range(start,finish):
			var sx:=int((float(ix)+.5-left)*rx)
			if mask.get_bit(sx,sy):return true
	return false




static func small(canvas:CanvasItem,atlas:Texture2D,source:Rect2,rect:Rect2,state:int,tint:Color)->void:
	var amount:=clampf(rect.size.x*UNIT*state,-4.0,6.0)
	if absf(amount)<.4:
		canvas.draw_texture_rect_region(atlas,rect,source,tint)
		return
	var shear:=Transform2D(Vector2.RIGHT,Vector2(-amount/rect.size.y,1),rect.position+Vector2(amount,0))
	canvas.draw_set_transform_matrix(shear)
	canvas.draw_texture_rect_region(atlas,Rect2(Vector2.ZERO,rect.size),source,tint)
	canvas.draw_set_transform(Vector2.ZERO)
