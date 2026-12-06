extends "res://scripts/festivals/craft_clock.gd"
const PEOPLE:=["Ema","Davi","Joana"]
const VESSELS:=["Caneca","Tigela","Pote"]
const TOPPINGS:=["Alho dourado","Cebolinha","Pão em cubinhos"]
const MENU:=[
	[Vector3i(1,2,1),Vector3i(2,4,2),Vector3i(0,3,0)],
	[Vector3i(2,3,0),Vector3i(1,1,1),Vector3i(0,2,2)]]
var client:=0
var vessel:=-1
var level:=0
var topping:=-1
var exact:=0
var delivered:Array[Dictionary]
var rejected:=""
var last_measure:=0
var knows:=false

func order() -> Vector3i:
	return MENU[posmod(year-1,2)][client]

func recipe() -> Dictionary:
	var want:=order()
	return {"vessel":want.x,"level":want.y,"topping":want.z}

func actual() -> Dictionary:
	return {"vessel":vessel,"level":level,"topping":topping}

func discrepancy() -> Array[String]:
	var want:=order()
	var bad:Array[String]=[]
	if vessel!=want.x:bad.append("recipiente")
	if level!=want.y:bad.append("medida")
	if topping!=want.z:bad.append("cobertura")
	return bad

func reset() -> void:
	client=0
	exact=0
	delivered.clear()
	knows=not previous.is_empty()
	clear_portion()

func clear_portion() -> void:
	vessel=-1
	level=0
	topping=-1
	last_measure=0
	rejected=""

func adjust(delta:int) -> void:
	if level+delta>4 or level+delta<0:
		rejected="full" if level==4 else "empty"
		revision+=1
		return
	rejected=""
	last_measure=delta
	enter(&"pouring" if delta>0 else &"returning",.53,.18,.59,"broth_pour" if delta>0 else "broth_return")

func choose(ix:int) -> void:
	if ix<0 or ix>2:return
	match phase:
		&"vessel":
			vessel=ix
			enter(&"placing",.34,.12,.88,"broth_bowl")
		&"measure":
			if ix<2:adjust(1 if ix==0 else -1)
		&"topping":
			topping=ix
			enter(&"sprinkle",.53,.17,.66,"broth_topping")

func serve() -> void:
	if vessel<0 or topping<0 or level<=0:return
	enter(&"serving",.80,.28,.74,"broth_seat" if year==1 and client==2 else "broth_serve")

func command(action:String) -> void:
	match action:
		"start":
			if phase in [&"welcome",&"demo",&"review"]:
				reset()
				enter(&"vessel")
		"demo":
			if phase==&"welcome":enter(&"demo",3.7,2.8,.37,"broth_pour")
		"vessel":
			if phase in [&"measure",&"topping",&"check"]:
				clear_portion()
				enter(&"vessel")
		"top":
			if phase in [&"measure",&"check"]:
				if level>0:
					topping=-1
					enter(&"topping")
				else:
					rejected="empty"
					revision+=1
		"adjust":
			if phase in [&"topping",&"check",&"different"]:
				topping=-1
				rejected=""
				enter(&"measure")
		"serve":
			if phase==&"check":
				if discrepancy().is_empty():serve()
				else:enter(&"different")
		"anyway":
			if phase==&"different":serve()
		"next":
			if phase==&"received":
				if client==2:enter(&"review")
				else:
					client+=1
					clear_portion()
					enter(&"vessel")

func settle() -> void:
	match phase:
		&"demo":enter(&"welcome")
		&"placing":enter(&"measure")
		&"pouring",&"returning":
			level+=last_measure
			enter(&"measure")
		&"sprinkle":enter(&"check")
		&"serving":
			if discrepancy().is_empty():exact+=1
			delivered.append(actual())
			enter(&"received")

func result() -> Dictionary:
	if phase!=&"review" or delivered.size()!=3:return {}
	var work:=delivered.back().duplicate() as Dictionary
	work["exact"]=exact
	return {"score":roundi(100.0*exact/3.0),"distinction":exact==3,"work":work}

func snapshot() -> Dictionary:
	return {"client":client,"order":recipe(),"actual":actual(),"exact":exact,"served":delivered.size(),"rejected":rejected,"known":knows}
