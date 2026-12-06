extends SceneTree
## Independent, read-only presentation and control checks. The campaign
## transaction test exercises real acquisition and reload separately.
const Book = preload("res://scripts/festivals/album.gd")
const FIRST := {"stamp":"leaf","clean":5,"returned":false}
const LATER := {"stamp":"boat","clean":4,"returned":true}
const SHELF := {"post":{"award_day":60,"work":LATER,"piece":true,"piece_day":4,"has_keepsake":true}}
const YEARS := {"post":[{"day":60,"year":2,"work":LATER},{"day":4,"year":1,"work":FIRST}]}
var photos: String = OS.get_environment("LUNAVALE_E8_OUTPUT")
var errors := PackedStringArray()
var checks := 0
var closes := 0
var panel: Control
var host: Control
var frames: Array = []
var timings: Array = []

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, message: String) -> void:
	checks+=1
	if not ok:
		errors.append(message)
		printerr("FALHOU ",message)

func new_book(dim:Vector2,settings:Dictionary={},shelf:Dictionary=SHELF) -> void:
	if is_instance_valid(panel):
		panel.free()
	panel=Book.new()
	host.add_child(panel)
	panel.position=Vector2(11,16)
	panel.size=dim
	var opts:=settings.duplicate(true)
	if shelf==SHELF:
		opts.history=YEARS
	expect(panel.begin(shelf,opts),"Abrir livro com peças")
	panel.set_process(false)
	panel.closed.connect(func(): closes+=1)
	await process_frame

func run() -> void:
	Book.Bindings.apply({})
	root.content_scale_size=Vector2i.ZERO
	root.size=Vector2i(834,488)
	root.content_scale_factor=1
	if DisplayServer.get_name()=="headless":
		photos=""
	host=Control.new()
	root.add_child(host)
	host.position=Vector2(16,9)
	panel=Book.new()
	expect(not panel.begin({}), "Parede sem obra nem compra")
	var old := JSON.stringify([SHELF,YEARS])
	await new_book(Book.PREFERRED)
	expect(panel.snapshot().work.stamp=="boat","Última obra ao abrir")
	expect(panel.snapshot().caption.ticket.ends_with("Ano 2"),"Data da peça mais recente")
	await show_book("folha")
	var mark:Vector2=panel.stage.get_global_transform_with_canvas()*(panel.stage.size*.5)
	touch(mark,true)
	touch(mark+Vector2(900,0),false)
	expect(not panel.snapshot().back,"Soltar fora")
	touch(mark,true)
	touch(mark,false,true)
	expect(not panel.snapshot().back,"Toque cancelado")
	touch(mark,true)
	touch(mark,false,false,1)
	expect(not panel.snapshot().back,"Segundo dedo")
	touch(mark,false)
	expect(panel.snapshot().back and panel.snapshot().motion==0.0,"Tocar a imagem vira o postal")
	press("ui_accept")
	expect(panel.snapshot().back,"Confirmar durante virada não interrompe")
	panel.set_suspended(true)
	panel.advance_time(.6)
	expect(panel.snapshot().motion==0.0,"Suspensão conserva gesto")
	panel.set_suspended(false)
	for i in 14:
		panel.advance_time(1.0/60)
	await show_book("virada")
	for i in 14:
		panel.advance_time(1.0/60)
	expect(panel.snapshot().motion==1,"Reverso concluído")
	expect(panel.snapshot().caption.tip=="Carimbo de barco","Legenda da marca da edição")
	await show_book("verso")
	pad(JOY_BUTTON_DPAD_RIGHT)
	expect(panel.snapshot().navigation==101,"Controle navega à peça de compra")
	pad(JOY_BUTTON_A)
	expect(panel.snapshot().piece,"Compra à vista")
	expect(panel.snapshot().caption.ticket.ends_with("Ano 1"),"Ano de compra independente do postal")
	await show_book("papeis")
	press("ui_accept")
	press("ui_right")
	press("ui_right")
	press("ui_accept")
	expect(panel.snapshot().edition==4 and panel.snapshot().work.stamp=="leaf","Alternância de ano preserva a marca")
	await show_book("primeira")
	press("ui_cancel")
	press("ui_cancel")
	expect(closes==1,"Fecha uma vez")
	expect(JSON.stringify([SHELF,YEARS])==old,"Inspeção mantém o registro imutável")
	await new_book(Vector2(620,346),{},{"post":{"piece":true,"piece_day":4,"has_keepsake":false}})
	expect(panel.snapshot().piece and panel._actions.size()==1,"Peça comprada antes de participar")
	await new_book(Vector2(620,346),{},{"post":{"has_keepsake":true,"work":FIRST,"award_day":4,"piece":false}})
	expect(panel.snapshot().edition==4 and panel._actions.size()==2,"Postal sem peça ou histórico")
	for dim:Vector2 in [Vector2(720,400),Vector2(640,350),Vector2(450,251),Vector2(392,208)]:
		for large:bool in [false,true]:
			await new_book(dim,{"large_story_text":large,"high_contrast":large,"reduced_effects":true})
			for state:String in ["front","reverse","piece"]:
				await process_frame
				check_fit("%s %s %s" % [dim,large,state])
				if dim.x==392 and large:
					await show_book("pequeno-"+state)
				if state=="front":
					press("ui_accept")
					expect(panel.snapshot().back and panel.snapshot().motion==1.0,"Movimento reduzido imediato")
				elif state=="reverse":
					press("ui_right")
					press("ui_accept")
	host.free()
	await process_frame
	print("Álbum · %d verificações · %d falhas" % [checks,errors.size()])
	if not photos.is_empty():
		var f := FileAccess.open(photos.path_join("album.json"),FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify({"checks":checks,"failures":errors,"frames":frames}," ")+"\n")
	quit(0 if errors.is_empty() else 1)

func show_book(id:String) -> void:
	if photos.is_empty(): return
	await process_frame
	await RenderingServer.frame_post_draw
	var rect:Rect2i=Rect2i(panel.get_global_rect())
	var photo:=root.get_texture().get_image().get_region(rect)
	expect(photo.save_png(photos.path_join(id+".png"))==OK,"Foto "+id)
	frames.append({"name":id,"size":[rect.size.x,rect.size.y],"display":panel.snapshot()})

func check_fit(where:String) -> void:
	var area:=Rect2(Vector2.ZERO,panel.size)
	for label:Label in panel._labels.values():
		if label.visible:
			expect(area.encloses(label.get_rect()),"%s · limites de %s" % [where,label.name])
			expect(label.get_visible_line_count()>=label.get_line_count(),"%s · %s mostra %d/%d linhas" %
					[where,label.name,label.get_visible_line_count(),label.get_line_count()])
	for b:Button in panel._buttons:
		if b.visible:
			expect(area.encloses(b.get_rect()),where+" · botão "+b.text)
			expect(b.size.x>=48 and b.size.y>=36,where+" · tamanho para toque")
			var font:=b.get_theme_font("font")
			expect(font.get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,b.get_theme_font_size("font_size")).x<=b.size.x-4,where+" · texto "+b.text)

func press(action:String) -> void:
	var e:=InputEventAction.new()
	e.action=action
	e.pressed=true
	panel.consume(e)

func pad(id:JoyButton) -> void:
	var e:=InputEventJoypadButton.new()
	e.button_index=id
	e.pressed=true
	panel.consume(e)

func touch(pos:Vector2,pressed:bool,cancelled:=false,idx:=0) -> void:
	var e:=InputEventScreenTouch.new()
	e.index=idx
	e.pressed=pressed
	e.position=pos
	e.canceled=cancelled
	panel.consume(e)
