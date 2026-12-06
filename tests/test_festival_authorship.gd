extends SceneTree

## Four authored records make an appearance in several places. This checks
## the relation between stored values and what is actually drawn or played
## at home. The graphical pass uses a subviewport and reads back its pixels.
const Album=preload("res://scripts/festivals/album.gd")
const Catalog=preload("res://scripts/festivals/catalog.gd")
const Course=preload("res://scripts/festivals/boats_course.gd")
const Linen=preload("res://scripts/festivals/linen_picture.gd")
const Boats=preload("res://scripts/festivals/boats_picture.gd")
const Stones=preload("res://scripts/festivals/stones_picture.gd")
const Broth=preload("res://scripts/festivals/broth_picture.gd")
const Art=preload("res://scripts/festivals/illustrations.gd")
const Site=preload("res://scripts/festivals/boats_street.gd")
const Trial=preload("res://tests/fixtures/festival_trial.gd")
const Strand=preload("res://scripts/festivals/canopy.gd")
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var proofs := {}
var errs:PackedStringArray
var mistakes:=0
var checks:=0
var clock:=0.0
var sounds:=PackedStringArray()
var times:=PackedFloat64Array()


func _initialize()->void:
	run.call_deferred()


func expect(cond:bool,msg:String)->void:
	checks+=1
	if cond:return
	if errs.size()<16:
		errs.append(msg)
		printerr(msg)
	mistakes+=1


func run()->void:
	if not Trial.from_args():
		quit(2)
		return
	var graphical:=DisplayServer.get_name()!="headless"
	strands()
	fabric()
	lake()
	servings()
	expect("stones" in Catalog.ids(),"Incluir as cinco festas")
	if "stones" in Catalog.ids():await sounds_at_home()
	if graphical:
		await measure_strands()
		await measure_masks()
		await compare_keepsakes("boats")
		await compare_keepsakes("stones")
		await compare_keepsakes("broth")
	proofs.merge({"checks":checks,"failures":mistakes,"issues":errs,"graphical":graphical,
			"engine":Engine.get_version_info().string})
	if not output.is_empty():
		var f:=FileAccess.open(output.path_join("obras.json"),FileAccess.WRITE)
		if f:f.store_string(JSON.stringify(proofs," ")+"\n")
	print("O que foi feito e o que voltou pra casa · ",checks," verificações · ",mistakes," falhas")
	quit(0 if mistakes==0 else 1)


func fabric()->void:
	var arr:=0
	for dim in [Vector2(336,168),Vector2(224,112),Vector2(96,48),Vector2(68,34)]:
		var rect:=Rect2(Vector2.ZERO,dim)
		var half:=rect
		half.size.x*=.5
		for a in 36:
			@warning_ignore("integer_division")
			var ix:=a/4
			var cut:=Linen.motif_rect(rect,ix,a%4)
			expect(half.encloses(cut),"Folha fora da área "+str(a))
			for b in 36:
				@warning_ignore("integer_division")
				var iy:=b/4
				if ix==iy:continue
				arr+=1
				var other:=Linen.motif_rect(rect,iy,b%4)
				# At the smallest size, rounding odd widths may leave the
				# edges of neighboring rectangles exactly one pixel apart.
				expect(not cut.intersects(other),"Folhas se sobrepõem %s %d/%d" % [dim,a,b])
	# Both pins remain fixed to the line, even in gusts.
	var origin:=Vector2(723,622)
	for g in range(-52,52):
		var fold:=Linen.breeze(origin,68,-9,g*.01)
		expect(fold*Vector2.ZERO==origin,"Pino esquerdo saiu da corda")
		expect((fold*Vector2(68,0)).distance_to(origin+Vector2(68,-9))<.001,"Pino direito saiu da corda")
	proofs.linen={"sizes":4,"pairs":arr,"gusts":104}


func lake()->void:
	for lateral in range(-100,101):
		var wake:=[lateral,-lateral,100-lateral if lateral>0 else lateral+100,0]
		for i in 4:
			var p:float=Course.GATES[i]
			var expected:=float(wake[i])*.01
			var actual:=Course.remembered(wake,p)
			expect(absf(expected-actual)<.0001,"Rastro não cruza o ponto "+str(i))
			var box:=Rect2(0,0,1152,384)
			var at:=Course.channel_point(box,p,actual)
			expect(absf(at.y-192-120*expected)<.01,"Ponto do álbum não coincide com canal")
	var last:=Site.boat_position(0)
	var top:=0.0
	for i in range(1,1201):
		var p:=Site.boat_position(float(i)/60)
		top=maxf(p.distance_to(last),top)
		expect(p.x>=1299 and p.y>=593 and p.y<643,"Barco subiu no píer")
		last=p
	expect(last==Site.boat_position(0) and top<1,"Ligação do ciclo sobre o lago")
	proofs.boats={"marker_positions":804,"float_frames":1200,"largest_step":top}


func servings()->void:
	var total:=0
	for vessel in 3:
		for sc in [.43,.75,1.0,1.43,2.25]:
			var pt:=Vector2(51,87)
			var full:=Broth.surface(vessel,pt,sc,4)
			var last_y:=INF
			for i in 41:
				var hit:=Broth.surface(vessel,pt,sc,i*.10)
				total+=1
				expect(hit.position.y<=last_y,"O caldo baixou durante o serviço")
				last_y=hit.position.y
				expect(full.grow(.51).encloses(hit),"O caldo passou da borda")
				expect(absf(full.end.y-hit.end.y)<.51,"A borda mais perto mudou")
			for level in range(1,5):
				expect(Broth.surface(vessel,pt,sc,level).size.y!=Broth.surface(vessel,pt,sc,level-1).size.y,
						"Medida indistinta na escala "+str(sc))
	proofs.broth={"vessels":3,"scales":5,"levels":total}


func _tone(name:String)->void:
	sounds.append(name)
	times.append(clock)


func melodies()->Array:
	var result:Array=[]
	for rest in 4:
		for n in 27:
			@warning_ignore("integer_division")
			var seq:=[1+n%3,1+(n/3)%3,1+n/9]
			seq.insert(rest,0)
			result.append(seq)
	return result


func sounds_at_home()->void:
	Album.Bindings.apply({})
	var trials:=0
	var worst:=0.0
	var total:=0
	var seqs:=melodies()
	for reduced in [false,true]:
		var panel:=Album.new()
		root.add_child(panel)
		panel.size=Album.PREFERRED
		var data:={"has_keepsake":true,"piece":true,"piece_day":33,"work":{"echo":3,"notes":seqs[0]},"award_day":33}
		expect(panel.begin({"stones":data},{"reduced_effects":reduced}),"Não abriu o álbum")
		panel.set_process(false)
		panel.cue_requested.connect(_tone)
		for hz in [30,60,120]:
			var dt:=1.0/float(hz)
			for composition:Array in seqs:
				# Only the fixture is mutated between cases. The page and the
				# sound scheduler below are the real read-only album.
				panel._editions["stones"][0].work.notes=composition
				panel._prepare()
				trials+=1
				sounds.clear()
				times.clear()
				clock=0
				panel._command("turn")
				panel.set_suspended(true)
				panel.advance_time(3.1)
				expect(sounds.is_empty() and panel.stage.song_time==0,"Avançou sem foco")
				panel.set_suspended(false)
				while clock<3.1:
					clock+=dt
					panel.advance_time(dt)
				var planned:=PackedStringArray()
				var starts:=PackedFloat64Array()
				for k in 4:
					if composition[k]>0:
						planned.append("stones_"+str(composition[k]))
						starts.append(Stones.BEAT*k+Stones.STRIKE)
				planned.append("stones_bell")
				starts.append(Stones.BEAT*4+Stones.STRIKE)
				expect(sounds==planned,"A estante mudou a música · %s" % [composition])
				for i in mini(starts.size(),times.size()):
					var delta:=times[i]-starts[i]
					worst=maxf(delta,worst)
					total+=1
					expect(delta>=-.0000001 and delta<dt+.000001,"Contato fora do tempo")
		panel.free()
		await process_frame
	proofs.stones={"sequences":108,"playbacks":trials,"cues":total,"largest_delay":worst}

class DisplaySheet extends Node2D:
	var dim:Vector2i
	var works:Array
	var id:String
	var count:=6

	func rect(index:int)->Rect2:
		@warning_ignore("integer_division")
		return Rect2(Vector2(index%count,index/count)*Vector2(dim),dim)

	func _draw()->void:
		for i in works.size():
			var r:=rect(i)
			if id=="linen":Linen.draw_cloth(self,r,works[i])
			if id=="boats":Boats.draw_keepsake(self,r,works[i])
			if id=="stones":Stones.draw_keepsake(self,r,works[i])
			if id=="broth":Broth.draw_serving(self,r.get_center(),works[i])


func draw_works(kind:String, size:Vector2i, works:Array)->Array[Image]:
	var v:=SubViewport.new()
	v.disable_3d=true
	v.transparent_bg=true
	v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var sheet:=DisplaySheet.new()
	sheet.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	sheet.works=works
	sheet.id=kind
	sheet.dim=size
	v.size=Vector2i(sheet.count,ceili(float(works.size())/sheet.count))*size
	root.add_child(v)
	v.add_child(sheet)
	await process_frame
	await RenderingServer.frame_post_draw
	var source:=v.get_texture().get_image()
	if not output.is_empty():source.save_png(output.path_join("%s-%d.png" % [kind,size.x]))
	var pics:Array[Image]=[]
	for i in works.size():
		pics.append(source.get_region(Rect2i(sheet.rect(i))))
	v.free()
	return pics


func measure_masks()->void:
	var works:Array=[{}]
	for i in 9:
		for pattern in 4:works.append({"cells":[i],"motifs":[pattern]})
	var rows:=[]
	for size in [Vector2i(336,168),Vector2i(162,81),Vector2i(68,34)]:
		var images:=await draw_works("linen",size,works)
		var blank:Image=images[0]
		var differences:=0
		var ink:=0
		var fewest:=99999
		for i in range(1,images.size()):
			var out:Image=images[i]
			var box:=Rect2i(Linen.motif_rect(Rect2(Vector2.ZERO,size),works[i].cells[0],works[i].motifs[0]))
			var local:=0
			for x in range(box.position.x,box.end.x):
				for y in range(box.position.y,box.end.y):
					var opposite:int=size.x-1-x
					var a:=out.get_pixel(x,y)
					var b:=out.get_pixel(opposite,y)
					if a==blank.get_pixel(x,y) and b==blank.get_pixel(opposite,y): continue
					ink+=1
					local+=1
					if a!=b:differences+=1
			fewest=mini(fewest,local)
		rows.append({"size":[size.x,size.y],"left_ink":ink,"worst_footprint":fewest,"unmirrored":differences})
		expect(fewest>=12,"Marca muito estreita "+str(fewest))
		expect(differences==0,"Espelho tem pixels diferentes %s · %d de %d" % [size,differences,ink])
	proofs.linen.pixel_checks=rows


func compare_keepsakes(kind:String)->void:
	var works:Array=[]
	var shape:=Vector2i(96,86)
	if kind=="boats":
		shape=Vector2i(85,92)
		for n in 16:works.append({"gates":n})
	if kind=="stones":
		shape=Vector2i(125,65)
		for song in melodies():works.append({"notes":song})
	if kind=="broth":
		for v in 3:
			for n in range(1,5):
				for i in 3:works.append({"vessel":v,"level":n,"topping":i})
	var images:=await draw_works(kind,shape,works)
	var hashes:Dictionary
	for im:Image in images:
		var sha:=HashingContext.new()
		sha.start(HashingContext.HASH_SHA256)
		sha.update(im.get_data())
		hashes[sha.finish().hex_encode()]=true
	expect(hashes.size()==works.size(),"Obras distintas têm a mesma imagem · "+kind)
	proofs[kind]["different_images"]=hashes.size()

func strands()->void:
	var stage:=load("res://scripts/festivals/stage.gd") as GDScript
	var pair:=Strand.new()
	var inventory:Dictionary={}
	var distance:=0.0
	for id:String in Catalog.ids():
		var def:=Catalog.get_event(id)
		pair.attach(def)
		for key:String in ["game","stall"]:
			var support:Rect2=stage.FEET[id+"_"+key]
			var base:=pair.game_base if key=="game" else pair.market_base
			support.position+=def[key+"_pos"]
			expect(support.has_point(base),"Pé de mastro fora da mesa "+str(base))
		pair._art()
		expect(pair._items.size()==Strand.KNOTS[id].size(),"Atar todas as peças")
		expect(pair.lamps.size()==(4 if id=="broth" else 0),"Lugar dos cestos de luz")
		expect(pair.masts.size()==(1 if id=="boats" else 2),"Aproveitar o mastro de Nara")
		for i in pair.pins.size():
			var pin:Vector2=pair.pins[i]
			var nearest:=1e6
			for j in range(1,pair.cable.size()):
				var match_pos:=Geometry2D.get_closest_point_to_segment(pin,pair.cable[j-1],pair.cable[j])
				nearest=minf(nearest,pin.distance_to(match_pos))
			distance=maxf(distance,nearest)
			expect(nearest<=1.0,"Alça fora da corda")
			expect(pair._items[i]!=null,"Desenho ausente")
		inventory[id]=pair.pins.size()
	proofs["strands"]={"loops":inventory,"max_distance":distance}


class PendantView extends Node2D:
	var strand:=Strand.new()
	var lifted:=0.0
	var elapsed:=0.0
	var reduced:=false
	func _draw()->void:
		strand.draw(self,lifted,elapsed,reduced)


func measure_strands()->void:
	var v:=SubViewport.new()
	v.disable_3d=true
	v.transparent_bg=true
	v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var view:=PendantView.new()
	view.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	v.size=Vector2i(384,220)
	root.add_child(v)
	v.add_child(view)
	for id in Catalog.ids():
		view.strand.attach(Catalog.get_event(id))
		view.position=Vector2(v.size/2)-view.strand.bounds.get_center().floor()
		var poses:Array[Image]=[]
		for state:Array in [[0,0,false],[1,0,false],[1,1.9,false],[1,0,true],[1,1.9,true]]:
			view.lifted=state[0]
			view.elapsed=state[1]
			view.reduced=state[2]
			view.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			poses.append(v.get_texture().get_image())
		expect(not poses[0].get_used_rect().has_area(),"Recolher ao encerrar")
		expect(poses[1].get_used_rect().has_area(),"Haste na abertura")
		expect(poses[1].get_data()!=poses[2].get_data(),id+" · movimento ao vento")
		expect(poses[3].get_data()==poses[4].get_data(),id+" · peça quieta com movimento reduzido")
	v.free()

