extends "res://scripts/festivals/craft_clock.gd"
## The memory test and the visitor's own song have distinct lifetimes.
## Replaying the prompt does not erase a partially entered response.
const BEAT:=.58
const ATTACK:=.09
const NAMES:=["Pausa","Laje funda","Laje clara","Laje fendida"]
const SIGNS:=["Pausa","Funda","Clara","Fendida"]
const KEYS:=[1,2,3,0]
var prompt:Array[int]
var response:Array[int]
var composition:Array[int]
var familiar:=false
var guide:=false
var beat:=-1
var note:=-1
var next:StringName
var listening:StringName
var last:=0
var picked:=-1
var matched:=0
var comparison:=0

func reset() -> void:
	prompt.clear()
	response.clear()
	composition.clear()
	guide=false
	beat=-1
	note=-1
	picked=-1
	matched=0
	comparison=0
	last=0
	listening=&""
	familiar=false
	var src:Variant=previous.get("notes",[])
	if year>1 and src is Array and src.size()==4:
		for v:Variant in src:
			if not (v is int or v is float) or not float(v) in [0.0,1.0,2.0,3.0]:break
			prompt.append(int(v))
		familiar=prompt.size()==4 and prompt.count(0)==1
	if not familiar:
		prompt.assign([1,0,2,1] if year%2==1 else [3,3,0,2])

func playing() -> Array[int]:
	return composition if listening==&"mine" else prompt

func strike(ph:StringName,n:int,t:float) -> void:
	note=n
	enter(ph,t,t,ATTACK/t if n else -1.0,"stones_%d"%n if n else "")

func play(src:StringName,destination:StringName) -> void:
	listening=src
	next=destination
	beat=0
	enter(&"lift",.42,.26)

func compose() -> void:
	composition.assign([-1,-1,-1,-1])
	picked=-1
	enter(&"rest")

func command(action:String) -> void:
	match action:
		"practice":
			if phase==&"welcome":enter(&"practice")
		"start":
			if phase in [&"welcome",&"practice",&"compare"]:
				response.clear()
				composition.clear()
				play(&"prompt",&"answer")
		"listen":
			if phase==&"answer":play(&"prompt",&"answer")
		"guide":
			if phase==&"answer":
				guide=not guide
				revision+=1
		"undo":
			if phase==&"answer" and not response.is_empty():
				response.pop_back()
				revision+=1
		"compose":
			if phase in [&"compare",&"compose",&"select",&"review"]:compose()
		"confirm":
			if phase==&"select" and not -1 in composition:play(&"mine",&"review")
		"edit":
			if phase==&"review":enter(&"select")
		"mine":
			if phase==&"review":play(&"mine",&"review")
		"slot":
			if phase==&"compose":enter(&"select")

func choose(ix:int) -> void:
	if ix<0 or ix>3:return
	var n:int=KEYS[ix]
	match phase:
		&"rest":
			composition[ix]=0
			picked=composition.find(-1)
			enter(&"compose")
		&"select":
			if composition[ix]==0:
				enter(&"move_rest")
			else:
				picked=ix
				enter(&"compose")
		&"move_rest":
			var old:=composition.find(0)
			composition[old]=composition[ix]
			composition[ix]=0
			picked=old
			enter(&"select")
		&"compose":
			if n==0 or picked<0:return
			composition[picked]=n
			last=ix
			next=&"select"
			beat=picked
			strike(&"tap",n,.31)
		&"answer":
			last=ix
			beat=response.size()
			response.append(n)
			next=&"compare" if response.size()==4 else &"answer"
			strike(&"tap",n,.31)
		&"practice":
			last=ix
			beat=-1
			next=&"practice"
			strike(&"tap",n,.31)

func compare() -> void:
	matched=0
	comparison=0
	for i in 4:
		if response[i]==prompt[i]:
			matched+=1
			comparison|=1<<i

func settle() -> void:
	match phase:
		&"lift":strike(&"listening",playing()[0],BEAT)
		&"listening":
			beat+=1
			if beat<4:strike(&"listening",playing()[beat],BEAT)
			else:
				beat=-1
				note=-1
				enter(next)
		&"tap":
			beat=-1
			note=-1
			if next==&"compare":compare()
			if next==&"select" and -1 in composition:
				picked=composition.find(-1)
				enter(&"compose")
			else:enter(next)

func result() -> Dictionary:
	if phase!=&"review":return {}
	return {"work":{"notes":composition.duplicate(),"echo":matched},"score":25*matched,"distinction":matched==4}

func snapshot() -> Dictionary:
	return {"prompt":prompt.duplicate(),"response":response.duplicate(),"notes":composition.duplicate(),
		"beat":beat,"note":note,"matched":matched,"comparison":comparison,"slot":picked,"guide":guide,"familiar":familiar}
