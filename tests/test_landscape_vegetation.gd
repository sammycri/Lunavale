extends SceneTree

const Flora:=preload("res://scripts/landscape/vegetation/flora.gd")
const Wind:=preload("res://scripts/landscape/vegetation/wind.gd")
const Geo:=preload("res://scripts/visual_prop_geometry.gd")
const Grid:=preload("res://scripts/world_grid.gd")
const Woods:=preload("res://scripts/woodland.gd")
const Shutdown:=preload("res://tests/scene_shutdown.gd")

var scene:Node
var game:Node
var issues:PackedStringArray
var checks:=0
var species:=0
var seasons:=0
var mattes:=0
var samples:=0
var source:=""
var details:Dictionary


func _initialize()->void:
	test.call_deferred()


func check(condition:bool,label:String)->bool:
	checks+=1
	if not condition and issues.size()<64:
		push_error(label)
		issues.append(label)
	return condition


func test()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not profile or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		push_error("Use um perfil isolado.")
		quit(2)
		return
	source="release"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--candidate="):source=arg.trim_prefix("--candidate=")
	if source=="release":
		scene=load("res://scenes/release.tscn").instantiate()
	else:
		scene=load("res://docs/evidence/e8_festivais/paisagem/vegetacao/ensaio/candidata.gd").source(source).new()
	scene.save_directory="user://e8_garden_checks"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.set_region("farm",Vector2(736,550),false)
	if not check("garden" in scene.world,"Esta cena ainda não tem jardins."):
		quit(1)
		return
	_native()
	_maps()
	_orchard()
	_saved_garden()
	if not check((await Shutdown.shutdown(self,scene)).released,"Cena ainda ativa"):
		quit(1)
		return
	var data:={"source":source,"species":species,"mattes":mattes,"seasons":seasons,"checks":checks,
		"trunk_samples":samples,"regions":details,"errors":Array(issues)}
	var target:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if target:
		var f:=FileAccess.open(target.path_join("verificacoes.json"),FileAccess.WRITE)
		f.store_string(JSON.stringify(data,"  ")+"\n")
		f.close()
	print("%d espécies · %d imagens · %d estações locais · %d amostras de tronco · %d verificações · %d erros"%[species,mattes,seasons,samples,checks,issues.size()])
	quit(0 if issues.is_empty() else 1)


func _native()->void:
	var atlas:Image=Flora.sprays.sheet.get_image()
	var files:Dictionary
	var tree_shapes:Dictionary
	for id:String in Flora.species:
		species+=1
		for season:int in 4:
			var leaf:=Flora.model(id,season)
			if not check(not leaf.is_empty(),"Forma ausente %s %s"%[id,season]):continue
			if files.has(leaf.path):continue
			files[leaf.path]=true
			var model_ok:=Geo.validate(leaf)
			check(model_ok.valid,"Geometria %s %s"%[id,model_ok.errors])
			if not check(ResourceLoader.exists(leaf.path),"Arte %s não importada"%leaf.path):continue
			var img:=Image.new()
			img.load_png_from_buffer(FileAccess.get_file_as_bytes(leaf.path))
			if not check(img and not img.is_empty(),"Fonte %s ausente"%leaf.path):continue
			var dimensions:Array=leaf.native_canvas
			check(img.get_size()==Vector2i(dimensions[0],dimensions[1]),"Dimensão de %s"%id)
			if not leaf.tree:
				var cell:=atlas.get_region(Rect2i(leaf.spot))
				check(cell.get_data()==img.get_data(),"Ramalhete fora da página "+str(leaf.path))
			var expected:=BitMap.new()
			expected.create_from_image_alpha(img,.1)
			var matte:=Flora.matte(leaf.path)
			mattes+=1
			check(matte.get_size()==img.get_size() and matte.convert_to_image().get_data()==expected.convert_to_image().get_data(),"Alfa de %s variante %d"%( [id,season] ))
			if leaf.tree and not tree_shapes.has(leaf.name):
				_trunk(id,leaf,matte)
				tree_shapes[leaf.name]=true
			var size:Vector2=leaf.size
			if id in Flora.ITEMS:
				var bbox:=Geo.alpha_bounds(leaf,Vector2.ZERO,Flora.Space.WORLD_SCALE)
				check(bbox.size.x<=32 and bbox.size.y<=32,"Coleta fora do quadro %s"%id)
			check(Wind.phase(.5,size,30.5,"wind",true)==0,"Movimento reduzido %s"%id)


func _trunk(id:String,leaf:Dictionary,matte:BitMap)->void:
	var model:Array=leaf.trunk_native
	var count:=0
	var suspended:=0
	var strong:=Wind.phase(0,1.0*Vector2(leaf.size),1.51,"wind",false)
	var w:=matte.get_size().x
	var h:=matte.get_size().y
	for i:int in range(model.size()-1):
		var p:=Vector2(model[i][0],model[i][1])
		var q:=Vector2(model[i+1][0],model[i+1][1])
		var duration:=ceili(4*p.distance_to(q))
		for frame:int in range(duration+1):
			var at:=p.lerp(q,frame/float(duration))
			for wind_step:int in [0,strong]:
				count+=1
				var dx:=Wind.shift((at.y+.5)/h,w,wind_step)
				if not matte.get_bit(roundi(at.x-dx),roundi(at.y)):suspended+=1
	samples+=count
	check(count>0 and not suspended,"%s teve %d/%d amostras sem apoio no tronco"%[id,suspended,count])
	var cut:Array=leaf.notch_native
	check(matte.get_bit(int(cut[0]),int(cut[1])) and cut[2]>=5,"Entalhe sem casca %s"%id)


func _maps()->void:
	game.new_game()
	for region:String in Flora.maps:
		var wood_ids:Array
		for year_phase:int in range(4):
			game.day=year_phase*14+1
			scene.set_region(region,Vector2(800,544),false)
			var w:Node=scene.world
			seasons+=1
			var palette:Dictionary
			var tall:=0
			var all:Array=w.props.duplicate()
			all.append_array(w.garden.skirts)
			for i:int in all.size():
				var plant:Dictionary=all[i]
				plant["_garden_index"]=i
				if not plant.has("plant_kind"):
					check(not plant.get("visual_id","") in Flora.TREE_TAGS,"Tronco sem espécie em "+region)
					continue
				var leaf:Dictionary=plant.native_visual
				var species_id:=str(plant.plant_kind)
				palette[leaf.path]=true
				check(leaf.path==Flora.model(species_id,year_phase).path,"Estação errada em "+region)
				if not leaf.tree:continue
				tall+=1
				if not plant.has("flora_group"):continue
				if not plant.footprints:continue
				var position:Vector2=plant.pos
				check(Grid.center(Grid.cell_at(position))==position,"Base fora do quadro %s em %s"%[position,region])
				check(plant.footprints.size()==1 and plant.footprints[0]==Woods.foot_rect(position),"Contato fora de raiz em "+region)
				if year_phase==0:check(not w.walkable(position),"Tronco atravessável em "+region)
			var out:Array=w.woodland_sites.keys()
			if year_phase==0:wood_ids=out
			check(wood_ids==out,"Identidade de corte mudou em "+region)
			check(tall>=70 and palette.size()>=10,"Perda de diversidade em "+region)
			if year_phase in [0,3]:_check_culling(w,all,year_phase)
			if not details.has(region):details[region]=[]
			details[region].append({"season":year_phase,"trees":tall,"low":w.garden.skirts.size(),"wood":out.size(),"images":palette.size()})


func _check_culling(w:Node,all:Array,year_phase:int)->void:
	for origin:Vector2 in [Vector2(-12,-12),Vector2(8,7),Vector2(400,196),Vector2(971,538),Vector2(1601,1089)]:
		var view:=Rect2(origin,Vector2(640,360))
		var draw:Array=w.props.duplicate()
		w.garden.append_visible(draw,view,{})
		var chosen:Dictionary
		for item:Dictionary in draw:chosen[item._garden_index]=true
		check(chosen.size()==draw.size(),"Planta repetida no lote "+str(w.region))
		for item:Dictionary in all:
			if not item.has("plant_kind"):continue
			var wanted:=view.intersects(item.canopy_bounds)
			if year_phase==3 and item.plant_kind=="lily_pad":wanted=false
			if not check(chosen.has(item._garden_index)==wanted,"Descarte incorreto %s %s %s"%[w.region,item.plant_kind,origin]):return


func _orchard()->void:
	game.new_game()
	scene.set_region("farm",Vector2(515,437),false)
	var grove:Array=scene.world.garden.orchard
	var seen:Dictionary
	for tree:Dictionary in grove:
		check(tree.plant_kind=="blush_tree","Macieira sem flor na primavera")
		seen[tree.orchard_index]=true
	check(seen.size()==4 and not seen.has(-1),"Pomar sem quatro macieiras distintas")
	game.day=15
	scene.update_occlusion(0.)
	for tree:Dictionary in grove:check(tree.plant_kind=="orchard_apple","Maçã madura invisível")
	check(game.harvest_orchard(1).success,"Colher maçã")
	scene.update_occlusion(0.)
	for tree:Dictionary in grove:
		check(tree.plant_kind==("orchard_empty" if tree.orchard_index==1 else "orchard_apple"),"Maçã reposta indevidamente")
	game.day+=Flora.FARM_PLANTS.APPLE_REGROW_DAYS
	scene.update_occlusion(0.)
	for tree:Dictionary in grove:check(tree.plant_kind=="orchard_apple","Maçã sem retorno")
	game.day=43
	scene.update_occlusion(0.)
	for tree:Dictionary in grove:check(tree.native_visual.name=="bare_hazel","Macieira sem ramo de inverno")


func _saved_garden()->void:
	game.new_game()
	scene.set_region("farm",Vector2(720,571),false)
	var expected:Dictionary
	var w:Node=scene.world
	for tree:Dictionary in w.woodland_sites.values():
		if not tree.has("flora_group"):continue
		var cell:=Grid.cell_at(tree.pos)
		if not Rect2i(1,1,48,32).has_point(cell):continue
		var key:="%d,%d"%[cell.x,cell.y]
		expected[key]=cell
		game.plots[key]=game._empty_plot(true)
	check(expected.size()>5,"Cenário sem campos para salvar")
	if not check(game.save_game() and game.load_game(),"Reler canteiros preparados"):return
	scene.set_region("farm",Vector2(720,571),false)
	for id:String in expected:
		check(game.plots.has(id) and not w.woodland_sites.has("farm:"+id),"Árvore tomou canteiro salvo "+id)
	# Clear small vegetation on cultivated soil without touching the physical tree.
	var bed:Dictionary
	for plant:Dictionary in w.garden.skirts:
		if w.can_cultivate(Grid.cell_at(plant.pos)):
			bed=plant
			break
	if check(not bed.is_empty(),"Escolher uma moita em solo cultivável"):
		var cell:=Grid.cell_at(bed.pos)
		game.plots["%d,%d"%[cell.x,cell.y]]=game._empty_plot(true)
		var items:Array=[]
		w.garden.append_visible(items,bed.leaf_rect,{})
		check(not items.has(bed),"A moita encobriu solo cultivado")
