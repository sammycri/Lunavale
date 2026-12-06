extends "res://scripts/festivals/craft_clock.gd"

var motifs: Array[int]
var cells: Array[int]
var leaf := 0
var focus_cell := 4
var blocked := false
var carried := false

func reset() -> void:
	motifs.clear()
	cells.clear()
	leaf = 0
	focus_cell = 4
	blocked = false
	carried = false

func count_leaves() -> int:
	return 4 if year>=2 else 3

func sample() -> Dictionary:
	if not previous.is_empty():
		return previous
	return {"motifs":[0,1],"cells":[5,7]}

func work() -> Dictionary:
	return {"motifs":motifs.duplicate(),"cells":cells.duplicate()}

func choose(ix:int) -> void:
	if phase == &"matrix" and ix>=0 and ix<count_leaves():
		leaf = ix
		blocked = false
		carried = false
		enter(&"position")
	elif phase == &"position" and ix>=0 and ix<9:
		focus_cell=ix
		blocked=ix in cells
		if blocked:
			revision+=1
			return
		cells.append(ix)
		motifs.append(leaf)
		enter(&"laying",.12 if carried else .34,.09,.87,"linen_leaf")

func undo() -> void:
	if not cells.is_empty():
		focus_cell=cells.pop_back()
		leaf=motifs.pop_back()
	blocked=false
	enter(&"matrix")

func command(action:String) -> void:
	match action:
		"demo":
			if phase==&"welcome":enter(&"demo",3.2,2.6,.64,"linen_open")
		"start":
			if phase in [&"welcome",&"demo"]:
				reset()
				enter(&"matrix")
		"change":
			if phase==&"position":
				blocked=false
				enter(&"matrix")
		"undo":
			if phase in [&"matrix",&"ready",&"printed",&"review"] and cells.size():undo()
		"print":
			if phase==&"ready":enter(&"fold",.54,.12)
		"open":
			if phase==&"closed":enter(&"opening",.92,.16,.35,"linen_open")
		"hang":
			if phase==&"printed":enter(&"pinning",.86,.18,.8,"linen_pin")

func settle() -> void:
	match phase:
		&"demo":enter(&"welcome")
		&"laying":
			if cells.size()==1:
				focus_cell=4 if cells[0]!=4 else 5
				leaf=(leaf+1)%count_leaves()
				enter(&"matrix")
			else:enter(&"ready")
		&"fold":enter(&"rolling",1.3,.28,.14,"linen_roll")
		&"rolling":enter(&"closed")
		&"opening":enter(&"printed")
		&"pinning":enter(&"review")

func result() -> Dictionary:
	return {"score":100,"distinction":motifs[0]!=motifs[1],"work":work()} if phase==&"review" else {}

func snapshot() -> Dictionary:
	return {"work":work(),"leaf":leaf,"blocked":blocked}
