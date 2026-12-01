extends SceneTree
const Camera := preload("res://scripts/pixel_camera.gd")
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: _run.call_deferred()
func _check(condition: bool, label: String) -> void:
	checks+=1
	if not condition: failures.append(label)

func _run() -> void:
	for dimensions: Vector2 in [Vector2(960,540),Vector2(960,720),Vector2(1280,720),
			Vector2(1320,540),Vector2(1920,540),Vector2(961,541)]:
		for insets: Vector4 in [Vector4.ZERO,Vector4(40,24,28,20)]:
			var safe := Rect2(Vector2(insets.x,insets.y),dimensions-Vector2(insets.x+insets.z,insets.y+insets.w))
			for rate: int in [30,60,144]:
				var camera := Camera.new()
				for origin: Vector2 in [Vector2(20,28),Vector2(1580,28),Vector2(20,1068),Vector2(1580,1068),Vector2(800,544)]:
					var sample: Dictionary=camera.update(origin,0,dimensions,safe,Vector2(1600,1088),true)
					_check(sample.valid,"Supported viewport")
					_check(sample.scroll==sample.scroll.round(),"Integer viewport origin, including odd sizes")
					_check(safe.grow(1).encloses(sample.body_screen),"The hero stays inside display cutouts")
					if origin.x < 30.0:
						_check(sample.screen_feet.x < insets.x + 34.0, "West ends near the viewport")
					elif origin.x > 1570.0:
						_check(dimensions.x - sample.screen_feet.x < insets.z + 34.0, "East ends near the viewport")
					if origin.y < 40.0:
						_check(sample.screen_feet.y < insets.y + 56.0, "North allows enough space for the head")
					elif origin.y > 1060.0:
						_check(dimensions.y - sample.screen_feet.y < insets.w + 28.0, "South ends near the viewport")
				for frame in 180:
					var feet := Vector2(400.35,500.25)+Vector2(178,57)*float(frame)/rate
					var sample: Dictionary=camera.update(feet,1.0/rate,dimensions,safe,Vector2(1600,1088))
					_check(sample.scroll==sample.scroll.round(),"Continuous follow never creates fractional viewport origin")
					_check(safe.grow(1).encloses(sample.body_screen),"Moving hero remains visible")
				var stopped: Vector2=sample_position(camera,dimensions,safe)
				for frame in 180: stopped=sample_position(camera,dimensions,safe)
				_check(stopped==sample_position(camera,dimensions,safe),"Camera settles without idle oscillation")
			_test_fishing(dimensions,safe)
			for feet: Vector2 in [Vector2(68,96), Vector2(320,300), Vector2(570,360)]:
				var room := Camera.new().update(feet,0,dimensions,safe,Vector2(640,400),true,Rect2(),true)
				_check(room.scroll.is_equal_approx(((Vector2(640,400) - dimensions) * 0.5).round()),
					"Rooms narrower than the viewport stay centered across motion")
				_check(safe.grow(1).encloses(room.body_screen), "Centered room keeps the player within safe bounds")
	var invalid := Camera.new().update(Vector2.ZERO,0,Vector2(320,180),Rect2(0,0,320,180),Vector2(1600,1088))
	_check(not invalid.valid,"Unsupported tiny logical viewport rejected")
	_test_compact_safe_area()
	var file := FileAccess.open("res://test-results/pixel_camera.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"scope":"Pure framing/grid contract, no GPU or artwork approval"},"\t"))
	for failure in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d camera framing/grid checks"%checks)
	quit(0 if failures.is_empty() else 1)

func sample_position(camera: RefCounted, dimensions: Vector2, safe: Rect2) -> Vector2:
	return camera.update(Vector2(800,544),1.0/60.0,dimensions,safe,Vector2(1600,1088)).scroll

func _test_compact_safe_area() -> void:
	var camera := Camera.new()
	var viewport := Vector2(640,360)
	var safe := Rect2(42,22,560,316)
	var farm := Vector2(1600,1088)
	for feet: Vector2 in [Vector2(20,28),Vector2(1580,1068),Vector2(800,544)]:
		var frame := camera.update(feet,0,viewport,safe,farm,true)
		_check(frame.valid and safe.encloses(frame.get("body_screen",Rect2())),
			"Insets below 320 useful px keep the farm follow active.")
		_check(frame.get("scroll",Vector2.INF) == Vector2(frame.get("scroll",Vector2.INF)).round(),
			"The compact viewport keeps an integer origin near the map boundary.")
	var room := Vector2(520,304)
	var feet := Vector2(278,250)
	var object := Vector2(262,193)
	var frame := camera.update(feet,0,viewport,safe,room,true,Rect2(),true)
	_check(frame.valid and frame.get("scroll") == ((room - viewport) * 0.5).round(),
		"Entering a short room recalculates and centers both axes.")
	_check(frame.valid and safe.has_point(object - frame.get("scroll",Vector2.INF)),
		"An object near the player in the compact room remains visible for touch.")

	var fitted_cast := Rect2(710,442,160,130)
	var oversized_cast := Rect2(708,410,175,180)
	var fishing := camera.update(Vector2(800,544),0,viewport,safe,farm,true,fitted_cast)
	_check(fishing.valid and fishing.play_rect.grow(1).encloses(fishing.focus_screen),
		"A cast that fits still keeps its full presentation in the clear area.")
	var rejected := camera.update(Vector2(800,544),0,viewport,safe,farm,true,oversized_cast)
	_check(not rejected.valid and rejected.get("reason_code") == "focus_exceeds_play_area",
		"A cast larger than the compact clear area remains unavailable.")

func _test_fishing(dimensions: Vector2, safe: Rect2) -> void:
	for heading in 8:
		for distance: float in [96.0,160.0]:
			var aim := Vector2.RIGHT.rotated(heading*PI/4)
			var feet := Vector2(800,544)
			var bobber := feet+aim*distance
			var tip := feet+Vector2(aim.x*37,-59+aim.y*13)
			var focus := Rect2(feet-Vector2(13,47),Vector2(26,47)).merge(Rect2(bobber-Vector2(20,20),Vector2(40,40)))
			for index in 65:
				var t := index/64.0
				focus=focus.expand(tip.lerp(bobber,t)-Vector2(0,sin(t*PI)*52))
			focus=focus.grow(2)
			var frame := Camera.new().update(feet,0,dimensions,safe,Vector2(1600,1088),true,focus)
			_check(frame.valid,"Fishing framing supports nearest/farthest cast in all8views")
			if frame.valid:
				_check(frame.play_rect.grow(1).encloses(frame.focus_screen),"Body, float/ripples and entire casting curve stay in clear central band")
