extends RefCounted
## Small pieces of turned earth join on cultivated sides of the 32 px grid.
const Grid := preload("res://scripts/world_grid.gd")
const Supplies := preload("res://scripts/farm_supplies.gd")
const SIDES := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const DRY := [Color("504235"),Color("694a35"),Color("81573b"),Color("916543"),Color("a37851"),Color("bb9162")]
const WET := [Color("38332f"),Color("493c32"),Color("594737"),Color("69523e"),Color("795e49"),Color("988369")]
const EDGE := [2,2,1,1,2,3,2,1,1,2,2,1,2,2,1,2]
const RIDGE := [0,0,0,-1,-1,-1,0,0,1,1,1,0,0,0,-1,0]
const CLODS := [Vector2i(5,7),Vector2i(20,11),Vector2i(12,21),Vector2i(26,25),Vector2i(4,29)]
static var _tiles: Dictionary = {}

static func texture(cell: Vector2i, plots: Dictionary, watered: bool) -> Texture2D:
	var joins := 0
	for i in SIDES.size():
		if plots.has(Supplies.key(cell+SIDES[i])):
			joins |= 1 << i
	var variant := posmod(cell.x*7 + cell.y*3,4)
	var key := joins + (variant << 4) + (64 if watered else 0)
	if not _tiles.has(key):
		_tiles[key] = ImageTexture.create_from_image(_paint(joins,variant,watered))
	return _tiles[key]

static func _paint(joins: int, variant: int, watered: bool) -> Image:
	var size := Grid.SIZE
	var image := Image.create_empty(size,size,false,Image.FORMAT_RGBA8)
	var colors := WET if watered else DRY
	var north := (joins & 1) != 0
	var east := (joins & 2) != 0
	var south := (joins & 4) != 0
	var west := (joins & 8) != 0
	for y in range(size):
		var left: int = 0 if west else EDGE[(y/2+variant*3)%16]
		var right: int = size-1 if east else size-1-EDGE[(y/2+variant+5)%16]
		for x in range(size):
			var top: int = 0 if north else EDGE[(x/2+variant+3)%16]
			var bottom: int = size-1 if south else size-1-EDGE[(x/2+variant*2+8)%16]
			if x < left or x > right or y < top or y > bottom:
				continue
			var horizontal := mini(size if west else x-left,size if east else right-x)
			var vertical := mini(size if north else y-top,size if south else bottom-y)
			if horizontal+vertical < 3:
				continue
			var curve: int = RIDGE[(x/2+variant*2)%16]
			var band := posmod(y+curve,8)
			var tone := 3
			match band:
				0,1: tone = 2
				2: tone = 1
				3: tone = 4
			if horizontal+vertical == 3 or horizontal == 0 or vertical == 0:
				tone = 1 if (y == top or x == left) else 0
			image.set_pixel(x,y,colors[tone])
	for clod: Vector2i in CLODS:
		var x := 3 + posmod(clod.x+variant*7,25)
		var y := 3 + posmod(clod.y+variant*3,25)
		image.set_pixel(x,y,colors[4])
		image.set_pixel(x+1,y,colors[5])
		image.set_pixel(x+2,y,colors[3])
		image.set_pixel(x+1,y+1,colors[1])
	if watered:
		for at: Vector2i in [Vector2i(9+variant,13),Vector2i(19-variant,21)]:
			image.fill_rect(Rect2i(at,Vector2i(3,1)),Color("7d7770"))
	return image

