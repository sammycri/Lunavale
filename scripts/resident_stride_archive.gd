extends Resource
## Prepared by tools/build_resident_strides.gd. The unchanged atlas dimensions
## and rectangle origins keep the GPU sampling identical at non-native scales.
## Each direction contains individual binary poses for lazy decoding.
const FORMAT := 1
const FILE_NAME := "stride.res"
const HEADINGS := ["down", "down_right", "right", "up_right", "up", "up_left", "left", "down_left"]
const MAX_PIXEL_BYTES := 16 * 1024 * 1024
const MAX_METADATA_BYTES := 1024 * 1024

@export var format_version := FORMAT
@export var info: Dictionary = {}
@export var directions: Dictionary = {}
@export var pixels: PackedByteArray

var image: Image
var texture: ImageTexture


func matches_actor(id: String) -> bool:
	if format_version != FORMAT or info.get("actor") != id or pixels.is_empty():
		return false
	if not info.has_all(["atlas_size", "stride_pixels", "native_height", "start_phase"]):
		return false
	var bounds: Array = info.atlas_size
	if bounds.size() != 2 or int(bounds[0]) < 1 or int(bounds[1]) < 1 \
			or int(bounds[0]) > 4096 or int(bounds[1]) > 4096 \
			or (int(bounds[0]) * int(bounds[1]) * 4) > MAX_PIXEL_BYTES:
		return false
	if directions.size() != HEADINGS.size() or not directions.has_all(HEADINGS):
		return false
	for row: Dictionary in directions.values():
		if not row.has_all(["idle", "size", "records"]) or int(row.size) <= 0 or int(row.size) > MAX_METADATA_BYTES:
			return false
	return true


func prepare_image() -> bool:
	if image != null:
		return true
	var bounds: Array = info.atlas_size
	var expected: int = int(bounds[0]) * int(bounds[1]) * 4
	if expected <= 0 or expected > MAX_PIXEL_BYTES:
		return false
	var data := pixels.decompress(expected, FileAccess.COMPRESSION_ZSTD)
	if data.size() != expected:
		return false
	image = Image.create_from_data(int(bounds[0]), int(bounds[1]), false, Image.FORMAT_RGBA8, data)
	return image != null and not image.is_empty()


func prepare_texture() -> bool:
	if not prepare_image():
		return false
	if texture == null:
		texture = ImageTexture.create_from_image(image)
	return texture != null


func idle(heading: String) -> Dictionary:
	return directions.get(heading, {}).get("idle", {})


func read(heading: String) -> Dictionary:
	if not directions.has(heading):
		return {}
	var row: Dictionary = directions[heading]
	var packed: PackedByteArray = row.records
	var data := packed.decompress(int(row.size), FileAccess.COMPRESSION_ZSTD)
	if data.size() != int(row.size):
		return {}
	var clip: Variant = bytes_to_var(data)
	if not clip is Dictionary or not clip.has_all(["lead", "walk", "stop", "start", "start_stop"]):
		return {}
	clip["idle"] = row.idle
	return clip


## Expands the record only on its first actual use. The clip belongs to the
## local controller. The shared archive contains no mutable gameplay state.
static func pose(records: Array, index: int) -> Dictionary:
	if records[index] is PackedByteArray:
		records[index] = bytes_to_var(records[index])
	return records[index]
