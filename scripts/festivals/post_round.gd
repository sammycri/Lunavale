extends RefCounted
## Public sorting only. This model knows nothing about the protagonist's private letter,
## any campaign save, or the real clock. Advance its clock only while the table is active.

signal cue_requested(cue: String)

const MARKS: Array[String] = ["roof", "leaf", "boat"]
const LOCATIONS: Array[String] = ["Praça", "Viveiro", "Lago"]
const SHAPES: Array[String] = ["telha", "folha", "barco"]
const TOTAL := 6
# x = sender's circular mark, y = receiver's square stamp, z = returned.
const LOCAL: Array[Vector3i] = [
	Vector3i(1,0,0), Vector3i(0,2,0), Vector3i(2,1,0),
	Vector3i(0,1,0), Vector3i(1,2,0), Vector3i(2,0,0),
]
const WITH_RETURNS: Array[Vector3i] = [
	Vector3i(2,0,0), Vector3i(1,0,1), Vector3i(0,1,0),
	Vector3i(0,2,1), Vector3i(1,2,0), Vector3i(2,1,1),
]
const EXAMPLE := Vector3i(0,2,0)
const LENGTHS := {&"example":2.15,&"sent":0.52,&"refused":0.64,&"press":0.55}
const LOW_MOTION := {&"example":1.9,&"sent":0.22,&"refused":0.32,&"press":0.30}
const IMPACT := {&"example":0.67,&"sent":0.74,&"refused":0.40,&"press":0.54}

var year := 1
var reduced_effects := false
var phase: StringName = &"welcome"
var elapsed := 0.0
var index := 0
var errors := 0
var clean := 0
var choice := 0
var stamp := 0
var cards: Array[Vector3i] = []
var _impact_fired := false


func begin(edition: int, reduced: bool = false) -> void:
	year = maxi(edition, 1)
	reduced_effects = reduced
	cards.clear()
	if year == 1:
		cards.assign(LOCAL)
	else:
		# Rotate in pairs so the first envelope always demonstrates the normal rule.
		var rotate := ((year - 2) % 3) * 2
		var place := ((year - 2) / 3) % 3
		for i in TOTAL:
			var c := WITH_RETURNS[(i + rotate) % TOTAL]
			cards.append(Vector3i((c.x+place)%3, (c.y+place)%3, c.z))
	index = 0
	clean = 0
	errors = 0
	stamp = 0
	choice = 0
	_enter(&"welcome")


func card() -> Vector3i:
	if phase in [&"welcome", &"example"] or cards.is_empty():
		return EXAMPLE
	return cards[mini(index, TOTAL-1)]


static func destination(letter: Vector3i) -> int:
	return letter.x if letter.z else letter.y


func start() -> bool:
	if phase != &"welcome" and phase != &"example":
		return false
	_enter(&"sort")
	cue_requested.emit("post_paper")
	return true


func show_example() -> bool:
	if phase != &"welcome":
		return false
	choice = destination(EXAMPLE)
	_enter(&"example")
	cue_requested.emit("post_paper")
	return true


func send(bag: int) -> bool:
	if phase != &"sort" or bag < 0 or bag >= MARKS.size():
		return false
	choice = bag
	if bag == destination(card()):
		_enter(&"sent")
	else:
		errors += 1
		_enter(&"refused")
	cue_requested.emit("post_paper")
	return true


func impress(mark: int) -> bool:
	if phase != &"sign" or mark < 0 or mark >= MARKS.size():
		return false
	stamp = mark
	_enter(&"press")
	return true


func redo_print() -> bool:
	if phase != &"review":
		return false
	_enter(&"sign")
	return true


func animated() -> bool:
	return LENGTHS.has(phase)


func progress() -> float:
	if not animated():
		return 0.0
	var durations: Dictionary = LOW_MOTION if reduced_effects else LENGTHS
	return clampf(elapsed / float(durations[phase]), 0.0, 1.0)


func advance(delta: float) -> void:
	if not animated() or not is_finite(delta) or delta <= 0.0:
		return
	elapsed += delta
	var t := progress()
	if not _impact_fired and t >= float(IMPACT[phase]):
		_impact_fired = true
		match phase:
			&"example", &"sent":
				cue_requested.emit("post_slide")
			&"refused":
				cue_requested.emit("post_return")
			&"press":
				cue_requested.emit("post_stamp")
	if t < 1.0:
		return
	match phase:
		&"example": _enter(&"welcome")
		&"refused": _enter(&"sort")
		&"press": _enter(&"review")
		&"sent":
			if errors == 0:
				clean += 1
			index += 1
			errors = 0
			_enter(&"sign" if index == TOTAL else &"sort")


func result() -> Dictionary:
	if phase != &"review":
		return {}
	return {
		"score":roundi(100.0 * clean / TOTAL),
		"distinction":clean == TOTAL,
		"work":{"stamp":MARKS[stamp], "clean":clean, "returned":year > 1},
	}


func _enter(next: StringName) -> void:
	phase = next
	elapsed = 0.0
	_impact_fired = false
