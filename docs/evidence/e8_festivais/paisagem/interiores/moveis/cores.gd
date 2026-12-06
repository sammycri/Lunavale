extends RefCounted
## Median-cut palette with 112 colors shared by all pieces of one household.
var histogram:Dictionary
var swatches:Dictionary
var weights:=Vector3(.8,1.32,.58)

static func key(c:Color)->int:
	return (c.r8>>3) + ((c.g8>>3)<<5) + ((c.b8>>3)<<10)

func color_in_group(id:int)->Vector3:
	var row:Vector4=histogram[id]
	return Vector3(row.x,row.y,row.z)/maxf(1.,row.w)

func bin(keys:Array)->Dictionary:
	var minimum:=Vector3.ONE
	var maximum:=Vector3.ZERO
	var total:=0.
	for id:int in keys:
		var c:=color_in_group(id)
		minimum=minimum.min(c)
		maximum=maximum.max(c)
		total+=float(histogram[id].w)
	var spread:=(maximum-minimum)*weights
	return {"ids":keys,"axis":spread.max_axis_index(),"score":pow(total,.39)*spread.length_squared(),"n":total}

func split(b:Dictionary)->Array[Dictionary]:
	var k:Array=b.ids
	var axis:=int(b.axis)
	k.sort_custom(func(a:int,c:int)->bool:
		return color_in_group(a)[axis]<color_in_group(c)[axis])
	var n:=0.
	var ix:=0
	for id:int in k:
		n+=float(histogram[id].w)
		ix+=1
		if n>=float(b.n)*.5:break
	ix=clampi(ix,1,k.size()-1)
	return [bin(k.slice(0,ix)),bin(k.slice(ix))]

func _nearest()->void:
	var bins:Array[Dictionary]=[bin(histogram.keys())]
	while bins.size()<112:
		var ix:=-1
		var variance:=0.
		for i in bins.size():
			var m:=float(bins[i].score)
			if m>variance:
				ix=i
				variance=m
		if ix<0:break
		var extra:=split(bins[ix])
		bins.remove_at(ix)
		bins.append_array(extra)
	var palette:=PackedVector3Array()
	for b:Dictionary in bins:
		var total:=Vector4.ZERO
		for id:int in b.ids:total+=histogram[id] as Vector4
		var v:=Vector3(total.x,total.y,total.z)/maxf(1.,total.w)
		palette.append(v)
	for key_id:int in histogram:
		var c:=color_in_group(key_id)
		var chosen:=Vector3.ZERO
		var diff:=INF
		for p:Vector3 in palette:
			var distance:=((c-p)*weights).length_squared()
			if distance<diff:
				diff=distance
				chosen=p
		swatches[key_id]=Color(chosen.x,chosen.y,chosen.z,1.0)

func simplify(image:Image)->void:
	for y in image.get_height()-1:
		for x in image.get_width()-1:
			var color:=image.get_pixel(x,y)
			if not color.a:continue
			var exposure:=0
			for axis:Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				if image.get_pixel(x+axis.x,y+axis.y).a==0.:exposure+=1
			if exposure>0:
				color=color.lerp(Color("#49302d"),.32 if exposure==1 else .45)
				image.set_pixel(x,y,color)
				color=image.get_pixel(x,y)
			var ix:=key(color)
			var sum:Vector4=histogram.get(ix,Vector4.ZERO)
			histogram[ix]=sum+Vector4(color.r,color.g,color.b,1.)
	_nearest()
	for y in image.get_height():
		for x in image.get_width():
			var color:=image.get_pixel(x,y)
			if color.a:image.set_pixel(x,y,swatches[key(color)])
