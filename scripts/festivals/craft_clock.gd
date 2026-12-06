extends RefCounted
## Local clock for an activity. It can spend a long frame across adjacent
## animation stages but can never cross a decision that needs fresh input.
signal cue_requested(key: String)

var year := 1
var reduced := false
var previous: Dictionary
var phase: StringName = &"welcome"
var elapsed := 0.0
var duration := 0.0
var revision := 0
var _contact := -1.0
var _sound := ""


func begin(edition: int, old_work: Dictionary = {}, low_motion := false) -> void:
	year = maxi(edition,1)
	reduced = low_motion
	previous = old_work.duplicate(true)
	reset()
	enter(&"welcome")


func enter(next:StringName, seconds:=0.0, low_seconds:=-1.0, contact:=-1.0, cue:="") -> void:
	phase=next
	duration=low_seconds if reduced and low_seconds>=0.0 else seconds
	elapsed=0.0
	_contact=contact
	_sound=cue
	revision+=1


func progress() -> float:
	return clampf(elapsed/duration,0.0,1.0) if duration>0.0 else 0.0


func advance(dt:float) -> void:
	if not is_finite(dt) or dt<=0.0:
		return
	var left:=dt
	for hop in 16:
		if duration<=0.0:
			idle(left)
			return
		var used:=minf(left,maxf(0.0,duration-elapsed))
		elapsed+=used
		left-=used
		if _contact>=0.0 and progress()+0.00000001>=_contact:
			_contact=-1.0
			cue_requested.emit(_sound)
		if elapsed+0.00000001<duration:
			return
		settle()
		if left<=0:
			return


func moving() -> bool:
	return duration>0.0


func reset() -> void:
	pass


func idle(_dt:float) -> void:
	pass


func settle() -> void:
	pass


func choose(_ix:int) -> void:
	pass


func command(_action:String) -> void:
	pass


func result() -> Dictionary:
	return {}


func snapshot() -> Dictionary:
	return {}
