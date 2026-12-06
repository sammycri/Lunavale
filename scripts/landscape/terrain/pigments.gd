extends Resource
## Four indexed drawing planes for one landscape. Each plane has fixed
## dimensions and format in this revision, compressed in one Zstd stream.
## The encoded buffers leave memory as soon as their textures are mounted.

const AREA:=Vector2i(1600,1088)
const BORDER:=192
const SHEET:=AREA+Vector2i(BORDER*2,BORDER*2)
const PARTS:=["field","paints","climate","traces"]
const REGIONS:=["farm","town","forest","grove","lake","marsh","stone"]
const ZSTD:=FileAccess.COMPRESSION_ZSTD

@export_storage var revision:int=1
@export_storage var region:String=""
@export_storage var size:Vector2i
@export_storage var bleed:int
@export_storage var water:=false
@export_storage var packets:Dictionary={}

# ResourceLoader can read the earlier trial's direct textures. New packs
# are written before decode() and contain just the compressed packets.
var field:Texture2D
var paints:Texture2D
var climate:Texture2D
var traces:Texture2D
var _building: Array[Texture2D] = []

func dimensions(part:String)->Vector2i:
	match part:
		"field": return SHEET
		"paints": return Vector2i(256,4)
		"climate": return SHEET/4
		"traces": return SHEET/8
	return Vector2i.ZERO

func encoding(part:String)->Image.Format:
	match part:
		"paints": return Image.FORMAT_RGBA8
		"climate": return Image.FORMAT_RGBA8 if water else Image.FORMAT_RG8
	return Image.FORMAT_R8

func byte_count(part:String)->int:
	var count:=dimensions(part).x*dimensions(part).y
	match encoding(part):
		Image.FORMAT_RG8: return count*2
		Image.FORMAT_RGBA8: return count*4
	return count

func encode(key:String,images:Dictionary)->bool:
	if key not in REGIONS:
		return false
	region=key
	size=AREA
	bleed=BORDER
	revision=2
	water=key in ["lake","marsh"]
	var blobs:Dictionary={}
	for part:String in PARTS:
		var source:Image=images.get(part)
		if not source or source.get_size()!=dimensions(part) or source.has_mipmaps():
			return false
		source.convert(encoding(part))
		var packed:=source.get_data().compress(ZSTD)
		if packed.is_empty():
			return false
		blobs[part]=packed
	_building.clear()
	packets=blobs
	return true

func is_decoded() -> bool:
	return region in REGIONS and size == AREA and bleed == BORDER and packets.is_empty() \
		and field != null and paints != null and climate != null and traces != null

func _texture_from_packet(part: String) -> Texture2D:
	var data: PackedByteArray = packets.get(part, PackedByteArray())
	if data.is_empty():
		return null
	var length := byte_count(part)
	var pixels := data.decompress(length, ZSTD)
	if pixels.size() != length:
		return null
	var span := dimensions(part)
	var im := Image.create_from_data(span.x, span.y, false, encoding(part), pixels)
	if not im or im.is_empty():
		return null
	return ImageTexture.create_from_image(im)

## The approach scheduler can split the four uploads over several frames.
## Keep all public planes intact until the full set is ready. A scene
## arriving mid-preparation can finish the remaining work via decode().
func prepare_plane() -> bool:
	if packets.is_empty():
		return is_decoded()
	if region not in REGIONS or size != AREA or bleed != BORDER or revision != 2:
		return false
	var texture := _texture_from_packet(PARTS[_building.size()])
	if not texture:
		_building.clear()
		return false
	_building.append(texture)
	if _building.size() == PARTS.size():
		field = _building[0]
		paints = _building[1]
		climate = _building[2]
		traces = _building[3]
		_building.clear()
		packets.clear()
	return true

func decode() -> bool:
	while not packets.is_empty():
		if not prepare_plane():
			return false
	return is_decoded()

func supports(expected_region:String, expected_size:Vector2i)->bool:
	if revision not in [1,2] or expected_region!=region or expected_size!=size:
		return false
	if not decode():
		return false
	for part:String in PARTS:
		var texture:Texture2D=get(part)
		if Vector2i(texture.get_size())!=dimensions(part):
			return false
	return true
