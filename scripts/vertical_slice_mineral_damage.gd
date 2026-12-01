extends RefCounted
## Pixel-aligned damage variants cut from the registered mineral's own artwork.

const BREAK_SECONDS := 0.38
const HIT_SECONDS := 0.16
const PRIMARY := [Vector2(0.62,0.10),Vector2(0.51,0.26),Vector2(0.56,0.37),
	Vector2(0.43,0.53),Vector2(0.49,0.67),Vector2(0.42,0.89)]
const BRANCH := [Vector2(0.56,0.37),Vector2(0.70,0.46),Vector2(0.75,0.39),Vector2(0.87,0.53)]
const SECONDARY := [Vector2(0.43,0.53),Vector2(0.29,0.55),Vector2(0.24,0.67)]
const FRAGMENTS := [Vector2(-1.0,-0.20),Vector2(1.0,0.29),Vector2(0.44,-1.0)]

var _variants: Dictionary = {}

static func stage(hp: int, maximum: int) -> int:
	if hp >= maximum:
		return 0
	return 2 if hp * 2 < maximum else 1

func draw(owner: CanvasItem, texture: Texture2D, pose: Dictionary, stage_index: int, age: float, broken: bool) -> void:
	var bounds: Rect2 = pose.draw_rect
	if not broken and stage_index == 0 and age >= HIT_SECONDS:
		owner.draw_texture_rect(texture,bounds,false)
		return
	var variants := _for_source(texture,pose)
	if variants.is_empty():
		if not broken:
			owner.draw_texture_rect(texture,bounds,false)
		return
	if broken:
		var phase := clampf(age / BREAK_SECONDS,0.0,1.0)
		var shade := Color(1,1,1,1.0 - smoothstep(0.48,1.0,phase))
		for index: int in FRAGMENTS.size():
			var scatter: Vector2 = FRAGMENTS[index] * (3.0 + 13.0 * phase)
			var jump := Vector2(0,-sin(phase * PI) * (4.0 + index * 2.0))
			var position := (bounds.position + scatter + jump).round()
			owner.draw_texture_rect(variants.fragments[index],Rect2(position,bounds.size),false,shade)
		return
	var recoil := roundf(sin(age / HIT_SECONDS * TAU) * (1.0 - age / HIT_SECONDS) * 2.0) if age < HIT_SECONDS else 0.0
	var chipped: Texture2D = texture if stage_index == 0 else variants.chipped[stage_index - 1]
	owner.draw_texture_rect(chipped,Rect2(bounds.position + Vector2(recoil,0),bounds.size),false)

func _for_source(texture: Texture2D, pose: Dictionary) -> Dictionary:
	var source: String = pose.source
	if _variants.has(source):
		return _variants[source]
	var image := texture.get_image()
	if image == null or image.is_empty():
		return {}
	if image.is_compressed() and image.decompress() != OK:
		return {}
	image.convert(Image.FORMAT_RGBA8)
	var area := Rect2(pose.alpha_bounds_native)
	var first := image.duplicate() as Image
	_etch(first,image,area,PRIMARY)
	var second := first.duplicate() as Image
	_etch(second,image,area,BRANCH)
	_etch(second,image,area,SECONDARY)
	var chunks: Array[Image] = []
	for _part: int in FRAGMENTS.size():
		chunks.append(Image.create_empty(image.get_width(),image.get_height(),false,Image.FORMAT_RGBA8))
	for y: int in range(int(area.position.y),int(area.end.y)):
		var ny := (float(y) - area.position.y) / (area.size.y - 1.0)
		var split := _split_at(ny)
		for x: int in range(int(area.position.x),int(area.end.x)):
			var pixel := second.get_pixel(x,y)
			if pixel.a == 0.0:
				continue
			var nx := (float(x) - area.position.x) / (area.size.x - 1.0)
			var part := 0 if nx < split else 1
			if nx > split and ny < 0.36:
				part = 2
			chunks[part].set_pixel(x,y,pixel)
	var fragments: Array[Texture2D] = []
	for chunk: Image in chunks:
		fragments.append(ImageTexture.create_from_image(chunk))
	var result := {"chipped":[ImageTexture.create_from_image(first),ImageTexture.create_from_image(second)],
		"fragments":fragments}
	_variants[source] = result
	return result

static func _etch(target: Image, original: Image, area: Rect2, path: Array) -> void:
	for i: int in range(1,path.size()):
		var start := area.position + Vector2(path[i-1]) * (area.size - Vector2.ONE)
		var finish := area.position + Vector2(path[i]) * (area.size - Vector2.ONE)
		var steps := maxi(1,ceili(start.distance_to(finish) * 2.0))
		for step: int in range(steps + 1):
			var point := Vector2i(start.lerp(finish,float(step)/steps).round())
			var rim := point + Vector2i.RIGHT
			var pixel := original.get_pixelv(point)
			if pixel.a < 0.90 or original.get_pixelv(rim).a < 0.90:
				continue
			var rim_pixel := target.get_pixelv(rim)
			if rim_pixel.is_equal_approx(original.get_pixelv(rim)):
				target.set_pixelv(rim,rim_pixel.lightened(0.16))
			target.set_pixelv(point,pixel.lerp(Color("282c2a"),0.78))

static func _split_at(y: float) -> float:
	for index: int in range(1,PRIMARY.size()):
		var from: Vector2 = PRIMARY[index-1]
		var to: Vector2 = PRIMARY[index]
		if y <= to.y:
			return lerpf(from.x,to.x,clampf(inverse_lerp(from.y,to.y,y),0.0,1.0))
	return PRIMARY[-1].x
