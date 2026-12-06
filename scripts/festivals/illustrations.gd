extends RefCounted
## Shared regions from original festival sheets. Load only when a sprite is requested.
## Keeping the regions alive avoids a decode on every draw of a prop. The entire
## lookup, including texture paths, is visible to the release inventory.
const Atlas = preload("res://scripts/festivals/atlas.gd")
static var _regions: Dictionary[String, Texture2D] = {}


static func has(key: String) -> bool:
	return Atlas.SPRITES.has(key)


static func texture(key: String) -> Texture2D:
	if _regions.has(key):
		return _regions[key]
	if not Atlas.SPRITES.has(key):
		return null
	var cut: Array = Atlas.SPRITES[key]
	var sheet: Texture2D = load(Atlas.SHEETS[cut[0]])
	if sheet == null:
		return null
	var piece := AtlasTexture.new()
	piece.atlas = sheet
	piece.region = Rect2(cut[1])
	piece.filter_clip = true
	_regions[key] = piece
	return piece


static func natural_rect(key: String, feet: Vector2) -> Rect2:
	if not Atlas.SPRITES.has(key):
		return Rect2()
	var region: Rect2i = Atlas.SPRITES[key][1]
	return Rect2((feet-Vector2(floorf(region.size.x*.5),region.size.y)).round(),Vector2(region.size))


static func touches(key: String, bounds: Rect2, probe: Rect2) -> bool:
	# COVERAGE stores a conservative 4px pixel mask. Pointer and actor
	# tests can see the gap between two posts without a GPU read-back.
	if not bounds.intersects(probe):
		return false
	if not Atlas.COVERAGE.has(key):
		return true
	var cells: Array = Atlas.COVERAGE[key]
	var source: Rect2i = Atlas.SPRITES[key][1]
	var units := Vector2(source.size)/(4.0*bounds.size)
	var hit := bounds.intersection(probe)
	var start := Vector2i(((hit.position-bounds.position)*units).floor())
	var end := Vector2i(((hit.end-bounds.position)*units).ceil())
	var mask := ((1 << (end.x-start.x))-1) << start.x
	for y in range(start.y,mini(end.y,cells.size())):
		if (int(cells[y]) & mask)!=0:
			return true
	return false
