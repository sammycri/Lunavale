extends RefCounted
## Common public projection. Handle only festivals with completed resident content.
const Shifts=preload("res://scripts/festivals/roles/shifts.gd")
const Linen=preload("res://scripts/festivals/roles/linen.gd")
const Boats=preload("res://scripts/festivals/roles/boats.gd")
const Stones=preload("res://scripts/festivals/roles/stones.gd")
const Broth=preload("res://scripts/festivals/roles/broth.gd")
const AUTHORED={"linen":Linen,"boats":Boats,"stones":Stones,"broth":Broth}
const MEMORIES={
	"teo":{"npc":"teo","event":"post","key":"teo_postcard","line":"Levei nosso postal pra casa. Quer saber o que aconteceu?","label":"Ouvir Téo","cue":"draw"},
	"flora":{"npc":"flora","event":"linen","key":"flora_linen","line":"Seu linho ficou bonito no varal. Veio uma coisa junto quando tirei. Quer saber?","label":"Ouvir Flora","cue":"flower"},
	"iara":{"npc":"iara","event":"boats","key":"iara_boat","line":"Passou no píer depois da viagem do nosso barco? Tenho uma história pra te contar.","label":"Ouvir Iara","cue":"listen"},
	"mara":{"npc":"mara","event":"stones","key":"mara_song","line":"A sua cantiga chegou lá na oficina. Quer saber como?","label":"Ouvir Mara","cue":"facet"},
	"joana":{"npc":"joana","event":"broth","key":"joana_broth","line":"Ainda tô pensando no seu caldo. Posso contar uma coisa?","label":"Ficar com Joana","cue":"herbs"},
}

static func invitation(id:String,tomorrow:bool)->String:
	return AUTHORED[id].invitation(tomorrow) if id in AUTHORED else ""

static func introduction(id:String,state:Dictionary)->String:
	return AUTHORED[id].introduction(state) if id in AUTHORED else ""

static func stall(id:String,state:Dictionary)->String:
	return AUTHORED[id].stall(state) if id in AUTHORED else ""

static func result(id:String,work:Dictionary,replayed:bool)->String:
	return AUTHORED[id].result(work,replayed) if id in AUTHORED else ""

static func cast_members(id:String)->Array:
	return Shifts.ACTORS[id].keys() if id in AUTHORED else []

static func goal(event:Dictionary,npc:String,minute:float)->Dictionary:
	return Shifts.goal(event,npc,minute) if event.get("id") in AUTHORED else {}

static func dialogue(id:String,npc:String,state:Dictionary)->Dictionary:
	if id not in AUTHORED:
		return {}
	var book:Dictionary=AUTHORED[id].VOICES
	if npc not in book:
		return {}
	var role:Dictionary=book[npc].duplicate()
	if state.get("setup",false):
		role["line"]=role.setup
	elif state.get("participated",false):
		role["line"]=role.done
	elif state.get("had_previous",false):
		role["line"]=role.annual
	else:
		role["line"]=role.first
	return AUTHORED[id].dialogue(npc,state,role)

static func episode(npc:String)->Dictionary:
	var arc:Dictionary=MEMORIES.get(npc,{})
	var id:String=arc.get("event","")
	return arc if id=="post" or id in AUTHORED else {}

static func echo(npc:String,work:Dictionary)->String:
	var arc:=episode(npc)
	return AUTHORED[arc.event].echo(npc,work) if arc.get("event") in AUTHORED else ""
