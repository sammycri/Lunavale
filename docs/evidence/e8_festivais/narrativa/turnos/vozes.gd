extends SceneTree
## Every linen layout, stone tune and soup serving. Five representative
## physical paths on the lake, across all outcomes of the four gates and bars.
const Cast=preload("res://scripts/festivals/roles/guests.gd")
const Seasons=preload("res://scripts/festivals/catalog.gd")
const TOPICS={"linen":"flora","boats":"iara","stones":"mara","broth":"joana"}
const SHAPES=[[-82,74,-51,33],[20,35,50,91],[-44,-26,11,79],[0,1,8,-19],[-14,3,18,32]]
var current:=""
var table:Dictionary={}
var seen:Dictionary={}
var faults:Array[String]=[]
var total:=0
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")

func _initialize()->void:
	run.call_deferred()

func run()->void:
	if output.is_empty():
		push_error("Informe pasta de saída.")
		quit(2)
		return
	for id:String in TOPICS:
		current=id
		table[id]={"works":0,"utterances":{},"response":{},"next_morning":{},"year2":{}}
		seen={}
		for person:String in Cast.cast_members(id):
			table[id].utterances[person]={}
			scenario(person)
		call(id)
		for label:String in ["response","next_morning","year2"]:
			var distinct:int=table[id][label].size()
			if distinct<2:failure(id+" • "+label)
			table[id][label]=table[id][label].keys()
		for person:String in table[id].utterances:
			var distinct:int=table[id].utterances[person].size()
			if distinct<3:failure(id+" • poucas falas de "+person)
			table[id].utterances[person]=table[id].utterances[person].keys()
	var path:=output.path_join("vozes.json")
	var f:=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify({"works":total,"chapters":table,"errors":faults,"lake_path_samples":SHAPES},"  ")+"\n")
	f.close()
	print(total," obras • ",faults.size()," falhas")
	quit(int(not faults.is_empty()))

func failure(label:String)->void:
	if not label in faults:
		push_error(label)
		faults.append(label)

func say(person:String,context:Dictionary)->String:
	var role:=Cast.dialogue(current,person,context)
	for key:String in ["line","ask","aside","cue","other"]:
		var s:String=role.get(key,"")
		if s.strip_edges().is_empty():failure("Trecho ausente %s • %s"%[person,key])
		if "Clóvis" in s and person!="clovis" and "clovis" not in context.get("on_duty",[]):failure("Clóvis anunciado indevidamente")
		if "(null)" in s:failure("Substituição ausente • "+person)
	if role.line not in seen:seen[role.line]=person
	if seen[role.line]!=person:failure("Abertura igual para "+str(seen[role.line])+" e "+person)
	table[current].utterances[person][role.line]=true
	return role.line

func scenario(person:String)->void:
	var alone:=say(person,{})
	var setup:=say(person,{"setup":true})
	if setup==alone:failure("Montagem invisível • "+person)
	say(person,{"year":2})
	say(person,{"year":2,"piece":true})
	say(person,{"on_duty":Cast.cast_members(current)})
	if current=="broth":say(person,{"meal_pending":true})

func visit(work:Dictionary)->void:
	total+=1
	table[current].works+=1
	var response:=Cast.result(current,work,false)
	var morning:=Cast.echo(TOPICS[current],work)
	if response.is_empty() or morning.is_empty():failure("Falta resposta • "+current)
	table[current].response[response]=true
	table[current].next_morning[morning]=true
	var first:=Cast.dialogue(current,Seasons.get_event(current).host,{"year":2})
	for person:String in Cast.cast_members(current):
		var after:=say(person,{"year":2,"had_previous":true,"previous_work":work})
		if person==Seasons.get_event(current).host:
			if after==first.line:failure("Retorno anual igual à estreia • "+person)
			table[current].year2[after]=true
		say(person,{"year":2,"participated":true,"current_work":work})

func linen()->void:
	for a:int in 4:
		for b:int in 4:
			for i:int in 9:
				for j:int in 9:
					if i!=j:visit({"cells":[i,j],"motifs":[a,b]})

func boats()->void:
	for gates:int in 16:
		for grounded:int in 32:
			for wake:Array in SHAPES:
				for course:int in 2:
					visit({"gates":gates,"grounded":grounded,"wake":wake,"course":course})

func stones()->void:
	for first:int in range(1,4):
		for second:int in range(1,4):
			for third:int in range(1,4):
				for place:int in 4:
					var notes:=[first,second,third]
					notes.insert(place,0)
					for hits:int in 5:
						visit({"notes":notes,"echo":hits})

func broth()->void:
	for vessel:int in 3:
		for amount:int in range(1,5):
			for topping:int in 3:
				for exact:int in 4:
					visit({"vessel":vessel,"level":amount,"topping":topping,"exact":exact})
