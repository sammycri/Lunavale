extends RefCounted
## Operate the same viewport controls as a visitor. Inspection is limited to
## phase, focus, labels and the state exposed by the view for instrumentation.
## No game result is installed or fabricated.
var driver: RefCounted
var observe: Callable
var panel
var expected:= {}
var last_work:= {}
var serial:=0
var take:=0
var phases:=PackedStringArray()


func _init(traveller: RefCounted, observer: Callable) -> void:
	driver=traveller
	observe=observer


func play(id:String, round_index:int) -> bool:
	serial+=1
	take=round_index
	panel=driver.main.ui.panel.get_child(0)
	if not panel.has_method("snapshot"):return driver.fail("No active game")
	panel.activity.set_process(false)
	expected.clear()
	last_work={}
	phases.clear()
	if not _on("welcome"):return driver.fail("Game did not start at presentation")
	if take in [0,3]:await _capture("abertura")
	var ok:=false
	match id:
		"linen":ok=await _linen()
		"boats":ok=await _boats()
		"stones":ok=await _stones()
		"broth":ok=await _broth()
	if not ok:return false
	if not _on("review"):return driver.fail("No preview after the game")
	if id=="boats":
		var s:Dictionary=panel.snapshot()
		last_work={"course":s.course,"gates":s.gates,"grounded":s.grounded,"wake":s.wake}
	elif id=="stones":
		var s:Dictionary=panel.snapshot()
		last_work={"notes":s.notes,"echo":s.matched}
	elif id=="broth":
		var s:Dictionary=panel.snapshot()
		last_work=s.actual.duplicate()
		last_work["exact"]=s.exact
	else:
		last_work=panel.snapshot().work.duplicate(true)
	if not expected.is_empty() and last_work!=expected:
		return driver.fail("Player choices changed before review %s %s"%[str(expected),str(last_work)])
	if take in [0,3]:await _capture("trabalho")
	driver.mark("round",{"take":take,"serial":serial,"work":last_work,"phases":phases})
	return await _button("Guardar")


func _capture(what:String) -> void:
	if observe.is_valid():
		await observe.call("rodada-%d-%s"%[serial,what])


func _on(phase:String) -> bool:
	var here:=str(panel.snapshot().phase)
	if phases.is_empty() or phases[-1]!=here:phases.append(here)
	return here==phase


func tick() -> void:
	driver.step()
	panel.activity.advance_time(driver.dt)


func _until(phase:String, seconds:=4.0) -> bool:
	for i in ceili(seconds/driver.dt):
		if _on(phase):return true
		tick()
		if i%24==0:await driver.settle(1)
	return driver.fail("Stuck awaiting %s, got %s"%[phase,str(panel.snapshot())])


func _button(label:String) -> bool:
	return await driver.activate_button(label)


func _choose(ix:int) -> bool:
	for attempt in 15:
		if panel.snapshot().navigation==ix:
			await driver.tap_key(KEY_E)
			return true
		await driver.tap_key(KEY_TAB)
	return driver.fail("Cannot select object %d"%ix)


func _linen() -> bool:
	if take==0:
		if not await _button("Ver a dobra"):return false
		if not _on("demo"):return driver.fail("No reveal demonstration")
		for i in 40:tick()
		await _capture("dobra")
	if not await _button("Escolher folhas"):return false
	var motifs:Array= [[0,0],[1,2],[2,1],[3,1]][take]
	var cells:Array= [[0,8],[4,7],[6,3],[8,1]][take]
	expected={"motifs":motifs,"cells":cells}
	for i in 2:
		if not await _until("matrix") or not await _choose(motifs[i]):return false
		if not _on("position"):return driver.fail("Leaf has no destination")
		if i==1 and take==0:
			if not await _choose(cells[0]):return false
			if not _on("position") or not panel.snapshot().blocked:return driver.fail("Two leaves landed in the same cell")
		if not await _choose(cells[i]):return false
	if not await _until("ready") or not await _button("Passar o rolo"):return false
	if take==0:
		if not await _until("rolling"):return false
		for i in 15:tick()
		await _capture("rolo")
	if not await _until("closed") or not await _button("Abrir o pano"):return false
	if not await _until("printed") or not await _button("Pendurar"):return false
	return await _until("review")


func _boats() -> bool:
	if take==0:
		if not await _button("Ver manobra"):return false
		for i in 54:tick()
		await _capture("manobra")
		if not await _button("Voltar ao cais"):return false
	if not await _button("Largar barco") or not await _until("afloat"):return false
	var ran_ashore:=false
	var time:=0
	if take==0:
		await driver.tap_key(KEY_DOWN)
		await driver.tap_key(KEY_DOWN)
	for i in 1500:
		var s:Dictionary=panel.snapshot()
		if s.phase=="grounded":
			if not ran_ashore:
				if take==0:await _capture("areia")
				ran_ashore=true
			if not await _button("Soltar o casco") or not await _until("afloat"):return false
		elif s.phase=="review":break
		elif s.phase=="afloat":
			var correct:=take>=2 or (take==0 and ran_ashore)
			if correct and time%30==0:
				var desired:=clampi(roundi(((float(s.target)-float(s.lateral))*.8-.26*float(s.wind)-.35*float(s.speed))/.33),-2,2)
				if desired!=s.trim:await driver.tap_key(KEY_DOWN if desired>int(s.trim) else KEY_UP)
			time+=1
		tick()
		if i%45==0:await driver.settle(1)
	if take==0 and not ran_ashore:return driver.fail("Grounding was not exercised")
	var goal:Dictionary=panel.snapshot()
	if take>=2 and (goal.gates!=15 or goal.grounded!=0):return driver.fail("Steering missed marker")
	if goal.course!=(1 if take==3 else 0):return driver.fail("Wrong course")
	return _on("review")


func _stones() -> bool:
	if take==0:
		if not await _button("Testar lajes") or not await _choose(1):return false
		if not await _until("practice"):return false
	if not await _button("Escutar Mara") or not await _until("listening"):return false
	for i in 17:tick()
	if take in [0,3]:await _capture("escuta")
	var prompt:Array=panel.snapshot().prompt
	for j in prompt.size():
		if not await _until("answer"):return false
		var wanted:int=posmod(int(prompt[j])-1,4)
		if j==2 and take==0:wanted=(wanted+1)%4
		if not await _choose(wanted):return false
	if not await _until("compare"):return false
	var echo:int=3 if take==0 else 4
	if panel.snapshot().matched!=echo:return driver.fail("Unexpected number of matching notes")
	if take==0:await _capture("comparacao-eco")
	if not await _button("Minha cantoria"):return false
	var notes:Array=[[2,0,2,1],[1,2,3,0],[1,3,0,2],[0,3,1,1]][take]
	expected={"notes":notes,"echo":echo}
	if not _on("rest") or not await _choose(notes.find(0)):return false
	for note:int in notes:
		if not note:continue
		if not await _until("compose") or not await _choose(note-1):return false
	if not await _until("select"):return false
	if take==0:await _capture("frase")
	return await _button("Mara responde") and await _until("review")


func _broth() -> bool:
	if take==0:
		if not await _button("Ver a concha"):return false
		for i in 52:tick()
		await _capture("concha")
	if not await _button("Abrir a cozinha"):return false
	var exact:=0
	for client in 3:
		if not _on("vessel"):return false
		var order:Dictionary=panel.snapshot().order
		var vessel:=int(order.vessel)
		var level:=int(order.level)
		var topping:=int(order.topping)
		var altered:=client==2 and take<2
		if altered:
			if take==0:
				vessel=(vessel+1)%3
				topping=(topping+1)%3
				level=4 if level!=4 else 1
			else:
				topping=(topping+2)%3
		else:exact+=1
		if not await _choose(vessel) or not await _until("measure"):return false
		if take==0 and client==0:
			if not await _button("Cobertura") or panel.snapshot().rejected!="empty":
				return driver.fail("An empty vessel reached the topping step")
			if not await _choose(0) or not await _until("measure"):return false
			if not await _choose(1) or not await _until("measure"):return false
			if int(panel.snapshot().actual.level)!=0:return driver.fail("Returned measure not reclaimed")
		for i in level:
			if not await _choose(0) or not await _until("measure"):return false
		if not await _button("Cobertura") or not await _choose(topping) or not await _until("check"):return false
		if not await _button("Servir"):return false
		if altered:
			if not _on("different"):return driver.fail("No warning for a different serving")
			if take==0:await _capture("pedido-trocado")
			if not await _button("Servir assim"):return false
		if not await _until("received"):return false
		if client==2:
			expected={"exact":exact,"level":level,"vessel":vessel,"topping":topping}
			if take in [0,3]:await _capture("joana-sentada")
		if not await _button("Ver a mesa" if client==2 else "Próximo pedido"):return false
	return _on("review")
