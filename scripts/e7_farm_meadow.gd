extends RefCounted
## Timber runs on the expanded farm. The baked grass belongs to the terrain loader.

const Grid := preload("res://scripts/world_grid.gd")
const FENCE_ROWS := {
	833.0: {"origin":448, "width":320, "posts":[6, 59, 126, 189, 249, 313]},
	503.0: {"origin":1024, "width":256, "posts":[6, 65, 125, 189, 249]},
}

static var _fence_sprites: Dictionary = {}

static func place_fence(world: Node2D, at: Vector2) -> bool:
	var run: Dictionary = FENCE_ROWS.get(at.y, {})
	if run.is_empty() or at.x <= run.origin or at.x >= run.origin + run.width:
		return false
	if int(at.x) != int(run.origin) + Grid.SIZE:
		return true
	var key := "farm_fence_%d" % int(at.y)
	if world.art != null:
		if not _fence_sprites.has(key):
			_fence_sprites[key] = _fence_bitmap(run)
		world.art.textures[key] = _fence_sprites[key]
	var size := Vector2(run.width, 36)
	var center := Vector2(float(run.origin) + size.x * 0.5, at.y)
	var foot := Rect2(Vector2(run.origin + 5, at.y - 12), Vector2(run.width - 10, 7))
	world.props.append({"asset":key, "pos":center, "size":size, "sort_y":foot.end.y,
		"ground":false, "footprints":[foot]})
	world.obstacles.append(foot)
	return true

static func _fence_bitmap(run: Dictionary) -> ImageTexture:
	var bitmap := Image.create_empty(int(run.width), 36, false, Image.FORMAT_RGBA8)
	var posts: Array = run.posts
	var outline := Color("382c26")
	var oak := Color("926e4b")
	var top := Color("c6a16c")
	var grain := Color("6f4e36")
	var shadow := Color("40513869")
	for index: int in posts.size() - 1:
		var left: int = posts[index]
		var right: int = posts[index + 1]
		for x: int in range(left, right + 1):
			var taper := 1 if absf(float(x - left) / float(right - left) - 0.5) < 0.23 else 0
			bitmap.set_pixel(x, 30 + index % 2, shadow)
			for level: int in [12, 22]:
				var y := level + (index % 2) + taper
				bitmap.fill_rect(Rect2i(x, y, 1, 5), oak)
				bitmap.set_pixel(x, y, outline)
				bitmap.set_pixel(x, y + 1, top if (x + index) % 17 > 2 else oak)
				bitmap.set_pixel(x, y + 4, outline)
				if (x * 17 + y * 3) % 31 < 4:
					bitmap.set_pixel(x, y + 3, grain)
	for index: int in posts.size():
		var x: int = posts[index]
		var y := 4 + index % 3
		bitmap.fill_rect(Rect2i(x - 5, 28, 11, 4), shadow)
		bitmap.fill_rect(Rect2i(x - 4, 29, 8, 2), Color("485039"))
		bitmap.fill_rect(Rect2i(x - 3, y + 1, 7, 29 - y), outline)
		bitmap.fill_rect(Rect2i(x - 2, y, 4, 2), outline)
		bitmap.fill_rect(Rect2i(x - 2, y + 2, 5, 26 - y), oak)
		bitmap.fill_rect(Rect2i(x - 2, y + 2, 1, 23 - y), top)
		bitmap.fill_rect(Rect2i(x + 2, y + 5, 1, 23 - y), grain)
		bitmap.fill_rect(Rect2i(x, y + 7, 1, 5 + index % 2), grain)
		for rivet: int in [15, 25]:
			bitmap.set_pixel(x, rivet + index % 2, outline)
			bitmap.set_pixel(x, rivet + 1 + index % 2, Color("b39f83"))
		bitmap.set_pixel(x - 3, 27, Color("7e8453"))
	return ImageTexture.create_from_image(bitmap)
