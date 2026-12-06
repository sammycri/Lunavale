extends RefCounted
## Restrict the reveal to the player instead of fading the entire building.
## A sample is one 4×4 group of authored pixels in the rendered silhouette.
const Library := preload("res://scripts/landscape/settlement/library.gd")
const CORE := Vector2(16,27)
const FADE := Vector2(52,52)

static func covers(prop: Dictionary, body: Rect2) -> bool:
	var model: Dictionary = prop.settlement
	var bounds: Rect2 = model.rect
	if body.end.y >= float(prop.sort_y) or not bounds.intersects(body):
		return false
	var overlap := body.intersection(bounds)
	var lo := Vector2i(((overlap.position-bounds.position)/4.0).floor())
	var hi := Vector2i(((overlap.end-bounds.position)/4.0).ceil())
	var ink: Array = Library.COVERAGE[model.art]
	var stride := ceili(bounds.size.x/192.0)
	for y in range(lo.y,hi.y):
		for block in range(lo.x/48,(hi.x-1)/48+1):
			var first := maxi(0,lo.x-block*48)
			var last := mini(48,hi.x-block*48)
			var bits := ((1 << (last-first))-1) << first
			if int(ink[y*stride+block]) & bits:
				return true
	return false

static func _steps(size_limit: float, middle: float, inner: float) -> PackedFloat32Array:
	var result := PackedFloat32Array([0.0])
	for rel: float in [-inner-FADE.x,-inner,inner,inner+FADE.x]:
		var value := middle+rel
		if value > 0.0 and value < size_limit:
			result.append(value)
	result.append(size_limit)
	return result

static func draw(canvas: CanvasItem, texture: Texture2D, bounds: Rect2, foot: Vector2, tint: Color, modulation:float=1.0, src:Rect2=Rect2()) -> void:
	if tint.a >= 0.999:
		if src.has_area():canvas.draw_texture_rect_region(texture,bounds,src,Color(tint,tint.a*modulation))
		else:canvas.draw_texture_rect(texture,bounds,false,Color(tint,tint.a*modulation))
		return
	var center := (foot-Vector2(0,23)-bounds.position).round()
	var xs := _steps(bounds.size.x,center.x,CORE.x)
	var ys := _steps(bounds.size.y,center.y,CORE.y)
	var p := PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
	var uv := p.duplicate()
	var colors := PackedColorArray([tint,tint,tint,tint])
	for y in ys.size()-1:
		for x in xs.size()-1:
			p[0] = Vector2(xs[x],ys[y])
			p[1] = Vector2(xs[x+1],ys[y])
			p[2] = Vector2(xs[x+1],ys[y+1])
			p[3] = Vector2(xs[x],ys[y+1])
			for i in 4:
				var distance := ((p[i]-center).abs()-CORE)/FADE
				var fade := clampf(maxf(distance.x,distance.y),0.0,1.0)
				colors[i] = Color(tint,lerpf(tint.a,1.0,fade)*modulation)
				uv[i] = p[i]/bounds.size
				if src.has_area():uv[i]=(src.position+uv[i]*src.size)/texture.get_size()
				p[i] += bounds.position
			canvas.draw_primitive(p,colors,uv,texture)
