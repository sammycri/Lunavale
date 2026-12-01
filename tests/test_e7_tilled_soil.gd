extends SceneTree

const Soil := preload("res://scripts/tilled_soil.gd")
const Supplies := preload("res://scripts/farm_supplies.gd")
var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	for joins in range(16):
		for variant in range(4):
			var dry := Soil._paint(joins,variant,false)
			var wet := Soil._paint(joins,variant,true)
			for side in range(4):
				var joined := (joins & (1 << side)) != 0
				for along in range(4,28):
					var point: Vector2i = [Vector2i(along,0),Vector2i(31,along),Vector2i(along,31),Vector2i(0,along)][side]
					_check((dry.get_pixelv(point).a > 0.9) == joined and (wet.get_pixelv(point).a > 0.9) == joined,"Emenda e contorno %d/%d/%s" % [joins,variant,point])
			var dry_light := 0.0
			var wet_light := 0.0
			var highlights := 0
			for y in range(4,28):
				for x in range(4,28):
					var dry_pixel := dry.get_pixel(x,y).get_luminance()
					var wet_pixel := wet.get_pixel(x,y).get_luminance()
					dry_light += dry_pixel
					wet_light += wet_pixel
					if wet_pixel > dry_pixel:
						highlights += 1
			_check(wet_light < dry_light*0.85 and highlights in range(1,9),"Rega escurece o solo e dá brilho a poucos pixels")
	var cell := Vector2i(23,19)
	var plots := {Supplies.key(cell):{"tilled":true}}
	var single := Soil.texture(cell,plots,false)
	plots[Supplies.key(cell+Vector2i.UP)] = {"tilled":true}
	var row := Soil.texture(cell,plots,false)
	plots[Supplies.key(cell+Vector2i.RIGHT)] = {"tilled":true}
	var elbow := Soil.texture(cell,plots,false)
	_check(single != row and row != elbow and Soil.texture(cell,plots,false) == elbow,"Transição isolada, faixa, L e reutilização da textura")
	_check(Soil.texture(cell,plots,true) != elbow,"Rega troca somente o estado visual solicitado")
	for failure: String in failures:
		push_error(failure)
	print("%s: %d verificações de contornos, relevo e umidade." % ["PASS" if failures.is_empty() else "FAIL",checks])
	quit(0 if failures.is_empty() else 1)

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok and failures.size() < 8:
		failures.append(description)

