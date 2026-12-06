extends "percurso.gd"
## Advance text notices by the same clock as the actor when recording pictures.
class CameraDriver extends "res://tests/real_input_driver.gd":
	func step()->void:
		super.step()
		main.ui._process(dt)
	func settle(frames:int=4)->void:
		for i in frames:
			await tree.process_frame
			if main.ui.modal:main.ui._process(dt)
var photographer:CameraDriver
func _route_driver(scene:Node)->RefCounted:
	scene.ui.set_process(false)
	photographer=CameraDriver.new(scene)
	return photographer
func _capture(frame:String)->bool:
	# Resolve the destination HUD without advancing the simulation clock.
	if photographer.main.started and not photographer.main.ui.modal:photographer.main._process(0.)
	return await super._capture(frame)
