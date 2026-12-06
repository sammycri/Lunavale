extends "res://tests/test_festival_album.gd"

## All pages acquired and displayed under simulated controls. This complements
## test_festival_album's meticulous tests of a single postcard and the journey
## which reads the resident's actual gift in a saved game.
const Trial = preload("res://tests/fixtures/festival_trial.gd")
const Catalog = preload("res://scripts/festivals/catalog.gd")
const Works := {
	"post":[FIRST,LATER],
	"stones":[{"echo":3,"notes":[1,0,3,2]},{"echo":4,"notes":[2,3,2,0]}],
	"broth":[{"vessel":1,"level":3,"topping":2,"exact":2},{"vessel":2,"level":2,"topping":1,"exact":3}],
	"boats":[{"course":0,"gates":9,"grounded":4,"wake":[-43,-4,36,71]},
			{"course":1,"gates":15,"grounded":0,"wake":[29,-46,56,-40]}],
	"linen":[{"motifs":[0,1],"cells":[2,3]},{"motifs":[2,3],"cells":[1,8]}],
}
const sizes := [Vector2(720,400),Vector2(565,296),Vector2(494,251),Vector2(392,208)]
var records:Dictionary
var shelf:Dictionary


func run() -> void:
	if not Trial.from_args():
		quit(2)
		return
	Book.Bindings.apply({})
	root.content_scale_size=Vector2i.ZERO
	root.size=Vector2i(834,488)
	root.content_scale_factor=1
	if DisplayServer.get_name()=="headless":photos=""
	host=Control.new()
	root.add_child(host)
	host.position=Vector2(16,9)
	for id:String in Catalog.ids():
		if not Works.has(id):
			expect(false,"Falta exemplo para "+id)
			continue
		var day:=Catalog.date_in_year(Catalog.get_event(id))
		records[id]=[{"day":day+56,"year":2,"work":Works[id][1]}, {"day":day,"year":1,"work":Works[id][0]}]
		shelf[id]={"has_keepsake":true,"work":Works[id][1],"award_day":day+56,"piece":true,"piece_day":day}
	var old:=JSON.stringify([shelf,records])
	var wrapped:=false
	for dim:Vector2 in sizes:
		for large:bool in [false,true]:
			var opts={"large_story_text":large,"high_contrast":large,"reduced_effects":large,"history":records}
			await new_book(dim,opts,shelf)
			var order:=0
			for id:String in shelf.keys():
				var prefix:=id+"-%d-%s" % [dim.x,"ampliado" if large else "padrão"]
				var shoot:bool=(dim==sizes[0] and not large) or (dim==sizes[-1] and large)
				if shelf.size()>1:
					var tab:Vector2=panel.get_global_transform_with_canvas()*panel._object_area(order).get_center()
					touch(tab,true)
					touch(tab,false)
				order+=1
				expect(panel.snapshot().leaf==id and panel.snapshot().work==Works[id][1],"Obra do segundo ano "+id)
				await _inspect(prefix+"-obra",shoot)
				var mark:Vector2=panel.stage.get_global_transform_with_canvas()*(panel.stage.size*.5)
				touch(mark,true)
				touch(mark,false)
				expect(panel.snapshot().back,"Gesto próprio "+id)
				if not large:
					panel._advance(.09)
					expect(panel.snapshot().motion<1,"Gesto em andamento "+id)
					if shoot:await show_book(prefix+"-movimento")
					panel._advance(5)
				expect(panel.snapshot().motion==1,"Gesto completo "+id)
				await _inspect(prefix+"-gesto",shoot)
				await _button("year")
				expect(panel.snapshot().work==Works[id][0] and not panel.snapshot().back,"Obra do primeiro ano "+id)
				await _inspect(prefix+"-primeiro",shoot)
				await _button("turn")
				panel._advance(5)
				await _inspect(prefix+"-primeiro-gesto",shoot)
				await _button("toggle")
				expect(panel.snapshot().piece,"Peça da loja "+id)
				await _inspect(prefix+"-oficina",shoot)
			press("ui_cancel")
			expect(panel.snapshot().closed,"Sair pelo controle")
			wrapped=wrapped or order>=1
	expect(wrapped,"Feita a visita")
	# The public work can be inspected where it was made.
	for id:String in shelf.keys():
		var display:Dictionary=shelf[id].duplicate()
		display.piece=false
		await new_book(sizes[0],{"history":records,"public_site":true,"pick":id},{id:display})
		expect(panel.snapshot().caption.kicker==Book.Words.PUBLIC[id],"Placa pública "+id)
		expect(not panel.snapshot().piece,"Peça particular em casa "+id)
	expect(old==JSON.stringify([shelf,records]),"Dados do jogo intactos")
	host.free()
	await process_frame
	print("Recordações · %s · %d verificações · %d falhas" % [str(Catalog.ids()),checks,errors.size()])
	if not photos.is_empty():
		var f:=FileAccess.open(photos.path_join("pages.json"),FileAccess.WRITE)
		if f:f.store_string(JSON.stringify({"checks":checks,"failures":errors,"frames":frames}," ")+"\n")
	quit(0 if errors.is_empty() else 1)


func _inspect(where:String,shoot:bool) -> void:
	await process_frame
	check_fit(where)
	for s:String in ["title","voice","season","tip"]:
		expect(not str(panel.snapshot().caption[s]).is_empty(),where+" · "+s)
	if shoot:await show_book(where)


func _button(id:String) -> void:
	var list:Array=panel._choices()
	await process_frame
	for i in range(list.size()):
		if id==list[i][0]:
			var btn:Button=panel._buttons[i]
			# Activate the actual labelled region with a completed touch.
			var pt:=btn.get_global_transform_with_canvas()*(btn.size*.5)
			touch(pt,true)
			touch(pt,false)
			await process_frame
			return
	expect(false,"Botão ausente · "+id)
