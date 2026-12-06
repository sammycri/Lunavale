extends SceneTree
## Exercise the shared illustrated layout at its actual text settings, without
## mutating a campaign. The real campaign actions are exercised in registro.gd.
const Calendar = preload("res://scripts/e3_festival_calendar.gd")
const DIMS:=[Vector2(704,448),Vector2(640,360),Vector2(484,264),Vector2(392,208)]
var errors:Array[String]=[]
var count:=0
var context:=""
var answer:Dictionary
var output:=""
func _initialize()->void:call_deferred("_run")
func _ok(cond:bool,msg:String)->void:
	count+=1
	if not cond:errors.append(context+" "+msg)
func _run()->void:
	output=OS.get_environment("LUNAVALE_E8_OUTPUT")
	var temp:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/")
	if not temp or not OS.get_user_data_dir().replace("\\","/").begins_with(temp+"/"):
		quit(2);return
	var script=load("res://scripts/festivals/tradition_board.gd")
	load("res://scripts/control_bindings.gd").apply({})
	for i:int in range(4):
		for large in [false,true]:
			for phase:int in range(5):
				var panel:Control=script.new()
				panel.event=Calendar.EVENTS[i]
				panel.kind=i
				panel.mask=[0,0,1,3,7][phase]
				panel.done=phase==4
				panel.enrolled=phase>=1
				panel.rod=phase>0
				if i==0 and phase==1:panel.held=1
				panel.setup(56+i*14+7+i*2,{},{"large_story_text":large,"reduced_effects":large})
				root.add_child(panel)
				panel.set_process(false)
				for dim:Vector2 in DIMS:
					context="%d/%s/%d %s"%[i,large,phase,dim]
					panel.size=dim
					panel._layout()
					var outer:=Rect2(Vector2.ZERO,dim).grow(.5)
					_ok(outer.encloses(panel._paper),"pintura")
					for label:Label in panel._labels.values():
						if not label.visible:continue
						_ok(outer.encloses(label.get_rect()),"fora "+label.text)
						var width:=label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x
						_ok(width<=label.size.x+.5,"corte "+label.text)
						_ok(not label.get_rect().intersects(panel._paper),"sobre arte "+label.text)
					for btn:Button in panel._buttons:
						_ok(outer.encloses(btn.get_rect()),"botão "+btn.text)
						var width:=btn.get_theme_font("font").get_string_size(btn.text,HORIZONTAL_ALIGNMENT_LEFT,-1,btn.get_theme_font_size("font_size")).x
						_ok(width+4<=btn.size.x,"corte "+btn.text)
						_ok(not btn.get_rect().intersects(panel._paper),"botão sobre arte")
						for tag:Label in [panel._labels.voice,panel._labels.tip]:
							if tag.visible:_ok(not tag.get_rect().intersects(btn.get_rect()),"texto sobre botão")
					if dim==DIMS[-1] and large and phase==0:
						await process_frame
						RenderingServer.force_draw(false)
						var image:=root.get_texture().get_image().get_region(Rect2i(Vector2i.ZERO,Vector2i(dim)))
						panel.advance_time(2.1)
						await process_frame
						RenderingServer.force_draw(false)
						var check:=root.get_texture().get_image().get_region(Rect2i(Vector2i.ZERO,Vector2i(dim)))
						_ok(check.get_data()==image.get_data(),"movimento reduzido")
						image.save_png(output.path_join(str(panel.event.id)+"_compacta.png"))
				panel.free()
		for input in ["controle","mouse","toque","voltar"]:
			context=str(i)+" "+str(input)
			var panel:Control=script.new()
			panel.event=Calendar.EVENTS[i];panel.kind=i
			panel.setup(7,{},{});root.add_child(panel);panel.size=DIMS[-1];panel._layout()
			answer={}
			panel.finished.connect(func(x):answer=x)
			panel.cancelled.connect(func():answer={"back":true})
			var center:Vector2=panel._buttons[0].get_rect().get_center()
			if input=="voltar":
				var esc:=InputEventKey.new();esc.keycode=KEY_ESCAPE;esc.pressed=true
				panel.consume(esc)
				_ok(answer.get("back",false),"cancelar")
			elif input=="controle":
				var event:=InputEventJoypadButton.new();event.button_index=JOY_BUTTON_A;event.pressed=true
				panel.consume(event)
			elif input=="mouse":
				for p:bool in [true,false]:
					var e:=InputEventMouseButton.new();e.position=center;e.button_index=MOUSE_BUTTON_LEFT;e.pressed=p
					panel.consume(e)
			else:
				for p:bool in [true,false]:
					var e:=InputEventScreenTouch.new();e.position=center;e.index=0;e.pressed=p
					panel.consume(e)
			if input!="voltar":_ok(answer.get("slot",-2)==(0 if i==0 else -1),"iniciar")
			panel.free()
	print("Verificações ",count," falhas ",errors.size())
	for error in errors.slice(0,8):print(error)
	FileAccess.open(output.path_join("paineis.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":count,"errors":errors,"states":160,"inputs":16},"\t"))
	quit(0 if not errors else 1)
