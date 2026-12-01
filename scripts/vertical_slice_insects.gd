extends RefCounted
## Pixel silhouettes centred on the same world point that the net tests.
## The three wing profiles form one flight loop per insect category.
const BUTTERFLY := [
	["..kk.....kk..",".kllk.k.kllk.","klphlkkklhplk","klpupkpkpuplk",".kpppkkkpppk.","..kplkbklpk..","..ku..k..uk..","...k.....k...","............."],
	["...kk...kk...","..kllkkkllk..","..klpkpkplk..","...kupkpuk...","...kllkllk...","....kkbkk....",".....kkk.....",".............","............."],
	[".....k.k.....","....klklk....","....kpkpk....","....kukuk....",".....kbk.....",".....kkk.....","......k......",".............","............."],
]
const FIREFLY := [
	["...k...","..kkk..",".kkhkk.","klkbklk","klkaklk",".kaka..","..kkk.."],
	["...k...","..kkk..","..khk..",".kkbkk.",".lkakl.",".kakak.","..kkk.."],
	["...k...","..kkk..","..khk..","..kbk..",".kkakk.","..kak..","..kkk.."],
]
const BUTTERFLY_COLORS := {"k":"3b3546","l":"cdb0d8","p":"a483b8","u":"745883","h":"eed3e7","b":"a08a76"}
const FIREFLY_COLORS := {"k":"494636","l":"bcbf92","h":"a88a55","a":"f2e3a1","b":"aeb665"}
const MARSH_COLORS := {"k":"333e45","l":"93bfbb","h":"698d8e","a":"a6e9e0","b":"5ea69f"}
const WINGBEATS := [0,1,2,1]
var _butterflies := _paint(BUTTERFLY,BUTTERFLY_COLORS)
var _fireflies := _paint(FIREFLY,FIREFLY_COLORS)
var _marsh_fireflies := _paint(FIREFLY,MARSH_COLORS)

func draw(canvas: CanvasItem, position: Vector2, species: Dictionary, time: float, phase: float) -> void:
	var firefly: bool = species.category == "firefly"
	var blue: bool = species.id == "bug_vagalume_azul"
	var speed := 24.0 if firefly else 17.0
	var index: int = WINGBEATS[posmod(floori(time * speed + phase),WINGBEATS.size())]
	var frames := _butterflies
	if firefly: frames = _marsh_fireflies if blue else _fireflies
	var sprite := frames[index]
	var center := position.round()
	if firefly:
		var glow := 0.5 + 0.5 * sin(time * 4.5 + phase)
		var light := Color("9cddd7") if blue else Color("e8d67d")
		canvas.draw_circle(center,5.0,Color(light,0.08 + glow * 0.10))
		canvas.draw_circle(center,8.0,Color(light,0.03 + glow * 0.04))
	canvas.draw_texture(sprite,center - (sprite.get_size() * 0.5).floor())

static func _paint(shapes: Array, palette: Dictionary) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	for rows: Array in shapes:
		var sprite := Image.create_empty(rows[0].length(),rows.size(),false,Image.FORMAT_RGBA8)
		for y: int in rows.size():
			var row: String = rows[y]
			for x: int in row.length():
				if row[x] != ".":
					sprite.set_pixel(x,y,Color(palette[row[x]]))
		frames.append(ImageTexture.create_from_image(sprite))
	return frames
