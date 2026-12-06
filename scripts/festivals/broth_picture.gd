extends RefCounted
## All filled dishes are assembled from the hollow ceramic, its fitted
## liquid surface and the chosen garnish. The mouth remains aligned when
## an ingredient is changed or a serving is shown at another scale.
const Art=preload("res://scripts/festivals/illustrations.gd")
const VESSEL := ["broth_vessel_0","broth_vessel_1","broth_vessel_2"]
const FINISH := ["broth_topping_0","broth_topping_1","broth_topping_2"]
const SIZES := [Vector2(85,74),Vector2(94,73),Vector2(82,73)]
const MOUTH := [Rect2(6,4,52,33),Rect2(5,5,83,42),Rect2(13,6,56,31)]


static func vessel_rect(vessel:int,center:Vector2,scale_factor:float) -> Rect2:
	var size:Vector2=(SIZES[clampi(vessel,0,2)]*scale_factor).round()
	return Rect2((center-size*.5).round(),size)


static func surface(vessel:int,center:Vector2,scale_factor:float,level:float) -> Rect2:
	# The full surface recedes vertically inside the vessel. Its visible
	# part is the intersection with the oval mouth above, a lens shape.
	var item:=clampi(vessel,0,2)
	var box:=vessel_rect(item,center,scale_factor)
	var sc:Vector2=box.size/SIZES[item]
	var hole:Rect2=MOUTH[item]
	var p := clampf(level*.25,0,1)
	var size := (hole.size*sc*Vector2(sqrt(2*p-p*p),p)).round()
	var base := box.position+(hole.position+Vector2(hole.size.x*.5,hole.size.y))*sc
	return Rect2((base-Vector2(.5*size.x,size.y)).round(),size)


static func _garnish(canvas:CanvasItem, index:int, bowl:Rect2, scale_factor:float, tint:Color) -> void:
	if index<0 or index>=3:return
	var tex:=Art.texture(FINISH[index])
	if not tex:return
	var width:=roundf(minf(bowl.size.x*.65,24.0*scale_factor))
	var height:=roundf(minf(width*tex.get_height()/float(tex.get_width()),maxf(1.0,bowl.size.y+1)))
	var size:=Vector2(width,height)
	canvas.draw_texture_rect(tex,Rect2((bowl.get_center()-size*.5-Vector2(0,1)).round(),size),false,tint)


static func draw_serving(canvas: CanvasItem, center:Vector2, work:Dictionary,
		scale_factor:=1.0, tint:=Color.WHITE) -> void:
	var i:=clampi(int(work.get("vessel",0)),0,2)
	var box:=vessel_rect(i,center,scale_factor)
	var pot:=Art.texture(VESSEL[i])
	if not pot or not box.has_area():return
	canvas.draw_texture_rect(pot,box,false,tint)
	var top:=surface(i,center,scale_factor,float(work.get("level",0)))
	var soup:=Art.texture("broth_pool")
	if not soup or not top.has_area():return
	_pour(canvas,soup,top,float(work.level)*.25,tint)
	_garnish(canvas,int(work.get("topping",-1)),top,scale_factor,tint)


static var _lenses:Dictionary


static func _pour(canvas:CanvasItem,soup:AtlasTexture,top:Rect2, fill:float, color:Color) -> void:
	# At low servings the near side of the cup hides the bottom of the
	# liquid ellipse. Drawing the visible area as the lens between this
	# ellipse and the rim keeps the meniscus in contact with both walls.
	# Cache at 1/42 increments, finer than a pixel of the largest mouth.
	if top.size.y<1 or top.size.x<1:return
	var bucket:=clampi(roundi(42.0*fill),1,42)
	if not _lenses.has(bucket):
		var p:=float(bucket)/42
		var sinmax:=sqrt(2*p-p*p)
		var arc:=acos(1.0-p)
		var unit:=PackedVector2Array()
		var uv:=PackedVector2Array()
		for side in 2:
			for i:int in range(10):
				var angle:=lerpf(-arc,arc,float(i)*.1)
				var y:=(1-cos(angle))*.5/p
				var x:=.5+sin(angle)*.5/sinmax
				var pt:=Vector2(x,y)
				if side==1:pt=Vector2.ONE-pt
				unit.append(pt)
				uv.append((soup.region.position+(.92*pt+Vector2(.04,.04))*soup.region.size)/soup.atlas.get_size())
		_lenses[bucket]=[unit,uv]
	var transform:=Transform2D(Vector2(top.size.x,0),Vector2(0,top.size.y),top.position)
	canvas.draw_colored_polygon(transform*(_lenses[bucket][0] as PackedVector2Array),color,_lenses[bucket][1],soup.atlas)


static func draw_keepsake(canvas: CanvasItem, rect:Rect2, work:Dictionary, mounted:=false) -> void:
	# The keepsake is Joana's own cup. The souvenir holds the last serving
	# with its remembered level and topping, even if a different dish was
	# used at the communal table. The album also shows the original dish.
	if not rect.has_area():return
	var cap:=Vector2(96,90) if mounted else SIZES[0] as Vector2
	var scale:=minf(rect.size.x/cap.x,rect.size.y/cap.y)
	var p:=rect.get_center()
	if mounted:
		var mat:=Art.texture("broth_mat")
		var size:Vector2=(Vector2(93,38)*scale).round()
		if mat:
			canvas.draw_texture_rect(mat,Rect2((p-size*.5+Vector2(0,25)*scale).round(),size),false)
		p.y-=6.0*scale
	var cup:={"vessel":0,"level":work.get("level",0),"topping":work.get("topping",-1)}
	draw_serving(canvas,p,cup,scale)


static func steam(canvas:CanvasItem, base:Vector2, time:float, scale_factor:=1.0, tint:=Color.WHITE) -> void:
	for i in 3:
		var phase:=fposmod(time*.57+i*.38,1.0)
		var col:=Color(.95,.92,.84,.51*(sin(phase*PI)))*tint
		var root:=Vector2(-6+6*i,0)
		var last:=root
		for j in 5:
			var u:=float(j)*.06+phase*.75
			var point:=root+Vector2(2.5*sin(8*u-.8*i+2*time)+2*u,-25*u)
			if j>0:canvas.draw_line((base+last*scale_factor).round(),(base+point*scale_factor).round(),col,maxf(scale_factor,1.0))
			last=point
