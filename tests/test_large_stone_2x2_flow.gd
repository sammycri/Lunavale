extends "res://tests/test_mining_family_flow.gd"
## Opt-in real-art/InputEvents review; default matrix remains literal2x2.
## A rectangle subclass overrides only footprint/matrix/query configuration.
## Existing frame/immutable PNG worker
## utilities are reused; this file owns its larger arenas and independent oracle.
## Never run as a synthetic art fallback or infer generator/save compatibility.
const BIG_ORIGIN:=Vector2i(25,21)
const BIG_SIZE:=Vector2i(2,2)
const PAIRS: Array=[
	["south_left","down",Vector2i(0,0),Vector2i(0,1)],
	["south_right","down",Vector2i(1,0),Vector2i(0,1)],
	["north_left","up",Vector2i(0,1),Vector2i(0,-1)],
	["north_right","up",Vector2i(1,1),Vector2i(0,-1)],
	["east_top","right",Vector2i(0,0),Vector2i(1,0)],
	["east_bottom","right",Vector2i(0,1),Vector2i(1,0)],
	["west_top","left",Vector2i(1,0),Vector2i(-1,0)],
	["west_bottom","left",Vector2i(1,1),Vector2i(-1,0)],
	["southeast_corner","down_right",Vector2i(0,0),Vector2i(1,1)],
	["southwest_corner","down_left",Vector2i(1,0),Vector2i(-1,1)],
	["northeast_corner","up_right",Vector2i(0,1),Vector2i(1,-1)],
	["northwest_corner","up_left",Vector2i(1,1),Vector2i(-1,-1)],
]
var pure_queries: Array[Dictionary]=[]
var mine_depletion: Dictionary={}

func _review_size() -> Vector2i: return BIG_SIZE
func _review_label() -> String: return "2x2"
func _review_pairs() -> Array: return PAIRS
func _expected_query_count() -> int: return 96
func _accept_profile_size(value: Variant) -> bool:
	if not value is Array or value.size()!=2: return false
	for component: Variant in value:
		if typeof(component) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(component)) or float(component)!=2.0: return false
	return true
func _query_orders() -> Array:
	var result: Array=[]
	for a: int in range(4):
		for b: int in range(4):
			for c: int in range(4):
				for d: int in range(4):
					if a==b or a==c or a==d or b==c or b==d or c==d: continue
					result.append([a,b,c,d])
	return result

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	for path: String in ["res://tests/test_large_stone_2x2_flow.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://scripts/resource_cell_feedback.gd"]: result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	output_root="res://test-results/large_stone_%s_%d_%d"%[_review_label(),OS.get_process_id(),Time.get_ticks_usec()]
	var options: Dictionary={}
	for argument: String in OS.get_cmdline_user_args():
		var option: String=argument.get_slice("=",0)
		if options.has(option): push_error("Duplicate explicit review option:"+option);quit(1);return
		options[option]=true
		if argument=="--capture": capture=true
		elif argument.begins_with("--family-profile="): profile_path=argument.trim_prefix("--family-profile=")
		elif argument.begins_with("--tile-resource-profile="): tile_resource_profile_path=argument.trim_prefix("--tile-resource-profile=")
		elif argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		else: push_error("Unsupported explicit stone footprint review argument; starter60 only:"+argument);quit(1);return
	if capture and DisplayServer.get_name()=="headless": push_error("Real stone PNG capture requires a GPU renderer");quit(1);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root): push_error("Use a NEW project test-results directory");quit(1);return
	if not _load_real_profiles(): quit(1);return
	var before: Dictionary=_hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node_or_null("Game")
	if game==null: push_error("Game autoload is unavailable");quit(1);return
	directory="user://large_stone_%s_%d_%d"%[_review_label(),OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	var scene: PackedScene=load("res://scenes/main.tscn")
	if scene==null: game.save_override="";DirAccess.remove_absolute(directory);push_error("Main scene cannot load");quit(1);return
	main=scene.instantiate();root.add_child(main);main.set_process(false)
	if main.ui==null or main.world==null or main.music==null: _check(false,"Main initializes UI/world/audio before Driver");await _finish_large(before);return
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Real isolated title input for"+_review_label()+" review")
	_check(await driver.activate_button("Abrir a porta"),"Real prologue input for"+_review_label()+" review")
	main.music.set_volume(0)
	var family_ready: Dictionary=main.configure_mining_family_review(profile)
	var mineral_ready: Dictionary=main.configure_tile_resource_review([tile_resource_definition])
	_check(family_ready.get("valid",false),"Explicit real complete mining family configures:"+str(family_ready.get("reason_code","")))
	_check(mineral_ready.get("valid",false),"Explicit real stone"+_review_label()+" variant configures:"+str(mineral_ready.get("reason_code","")))
	if family_ready.get("valid",false) and mineral_ready.get("valid",false):
		_pure_pair_contract()
		if capture: DisplayServer.window_move_to_foreground();await driver.settle(8)
		for pair: Array in _review_pairs(): await _large_case(pair)
		await _mine_depletion_case()
	await _finish_large(before)

func _load_real_profiles() -> bool:
	for path: String in [profile_path,tile_resource_profile_path]:
		if not path.begins_with("res://assets/art/") or ".." in path or "\\" in path or not path.ends_with(".json") or not FileAccess.file_exists(path): push_error("Both explicit existing real family/tile profiles are required");return false
	var family_source: Dictionary=Source.read(profile_path)
	if not family_source.get("valid",false): push_error("Real family source refused:"+str(family_source.get("reason_code","")));return false
	profile=family_source.profile;body_regions=family_source.body_regions
	var decoded: Variant=JSON.parse_string(FileAccess.get_file_as_string(tile_resource_profile_path))
	if not decoded is Dictionary: push_error("Real tile profile JSON unavailable");return false
	tile_resource_definition=decoded
	var size: Variant=decoded.get("tile_size")
	if decoded.get("kind")!="stone" or not decoded.get("fixture") is bool or decoded.fixture!=false or not _accept_profile_size(size): push_error("Review needs the explicit nonfixture stone footprint accepted by this matrix");return false
	var path: String=str(decoded.get("path",""))
	if not path.begins_with("res://assets/art/") or ".." in path or "\\" in path or "synthetic" in path.to_lower() or "/.test-fixtures/" in path or "synthetic" in str(decoded.get("variant_id","")).to_lower() or not FileAccess.file_exists(path) or FileAccess.get_sha256(path)!=decoded.get("source_sha256"): push_error("Real source PNG/hash required; synthetic fixtures are refused");return false
	return true

func _center2(origin: Vector2i) -> Vector2: return Vector2(origin)*32.0+Vector2(_review_size())*16.0
func _cells(origin: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i]=[]
	for y: int in range(_review_size().y):
		for x: int in range(_review_size().x): result.append(origin+Vector2i(x,y))
	return result
func _v(value: Array) -> Vector2: return Vector2(float(value[0]),float(value[1]))
func _rect_values(value: Rect2) -> Array: return [value.position.x,value.position.y,value.size.x,value.size.y]
func _points(value: PackedVector2Array) -> Array:
	var result: Array=[]
	for point: Vector2 in value: result.append(_xy(point))
	return result

func _mineral_presentation(resource: Dictionary) -> Dictionary:
	# Same observed Main pose schema as familyflow, once per case. No actor/ID
	# fields are included: every case shares one literal mineral placement.
	var pose: Dictionary=main.tile_resource_pose(resource)
	_check(pose.get("enabled",false) and pose.get("valid",false),"Main resolves the actual"+_review_label()+" mineral presentation before capture")
	if not pose.get("valid",false): return {}
	var result: Dictionary={}
	for name: String in ["draw_rect","reservation_world","alpha_bounds_world"]: result[name]=_rect_values(pose[name])
	result.variant_id=pose.variant_id;result.kind=pose.kind;result.source=pose.source;result.source_sha256=pose.source_sha256
	result.impact_point=_xy(pose.impact_point);result.sort_position=_xy(pose.sort_position)
	return result

func _authored_geometry(origin: Vector2i) -> Dictionary:
	# Independent raster transform from authored JSON. No TileGeometry.resolve,
	# Feedback.at_cell, actor, target fitting or runtime pose supplies this oracle.
	var canvas: Vector2=_v(tile_resource_definition.native_canvas)
	var size: Vector2=(canvas*(47.0/56.0)).round()
	var scale: Vector2=size/canvas
	var native_anchor: Vector2=_v(tile_resource_definition.ground_anchor_native)
	var center: Vector2=_center2(origin)
	var raster_origin: Vector2=(center-native_anchor*scale).round()
	var face:=PackedVector2Array()
	for vertex: Array in tile_resource_definition.face_polygon_native: face.append(raster_origin+_v(vertex)*scale)
	return {"draw_rect":Rect2(raster_origin,size),"reservation":Rect2(Vector2(origin)*32.0,Vector2(_review_size())*32.0),"face":face,"raster_offset":raster_origin+native_anchor*scale-center,"height":float(tile_resource_definition.face_height_world)}

func _on_segment(point: Vector2,a: Vector2,b: Vector2) -> bool:
	var line: Vector2=b-a;var relative: Vector2=point-a
	return absf(relative.cross(line))<=0.000001 and relative.dot(line)>=-0.000001 and relative.dot(line)<=line.length_squared()+0.000001

func _inside_face(point: Vector2,polygon: PackedVector2Array) -> bool:
	var inside:=false
	for index: int in range(polygon.size()):
		var a: Vector2=polygon[index];var b: Vector2=polygon[(index+1)%polygon.size()]
		if _on_segment(point,a,b): return true
		if (a.y>point.y)!=(b.y>point.y) and point.x<(b.x-a.x)*(point.y-a.y)/(b.y-a.y)+a.x: inside=not inside
	return inside

func _mark_oracle(origin: Vector2i,cell: Vector2i) -> Dictionary:
	var geometry: Dictionary=_authored_geometry(origin)
	var projected: Vector2=Vector2(cell)*32.0+Vector2(16,16)+geometry.raster_offset-Vector2(0,float(geometry.height))
	var result: Vector2=projected;var edge: int=-1
	if not _inside_face(projected,geometry.face):
		var best: float=INF
		for index: int in range(geometry.face.size()):
			var a: Vector2=geometry.face[index];var line: Vector2=geometry.face[(index+1)%geometry.face.size()]-a
			var candidate: Vector2=a+line*clampf((projected-a).dot(line)/line.length_squared(),0.0,1.0)
			var distance: float=(candidate-projected).length_squared()
			if distance<best: best=distance;result=candidate;edge=index
	return {"point":result,"projected":projected,"clamped_edge":edge,"geometry":geometry}

func _pure_pair_contract() -> void:
	var area:=Rect2i(BIG_ORIGIN,_review_size())
	var per_direction: Dictionary={}
	for pair: Array in _review_pairs():
		var cell: Vector2i=BIG_ORIGIN+Vector2i(pair[2]);var step: Vector2i=pair[3]
		_check(area.has_point(cell) and not area.has_point(cell-step),"Every declared perimeter pair starts outside and selects an occupied cell:"+str(pair[0]))
		_check(Work.DIRECTIONS[Family.DIRECTIONS.find(pair[1])]==Vector2(step).normalized(),"Literal perimeter step agrees with the eight-way input heading:"+str(pair[0]))
		per_direction[pair[1]]=int(per_direction.get(pair[1],0))+1
	for direction: String in Family.DIRECTIONS:
		var expected: int=1 if "_" in direction else _review_size().x if direction in ["up","down"] else _review_size().y
		_check(int(per_direction.get(direction,0))==expected,"Cardinal pairs cover the entire edge; diagonals select an accessible corner:"+direction)
	_check(_review_pairs().size()==2*(_review_size().x+_review_size().y)+4,"Literal perimeter matrix matches the footprint edge count")

func _clear_entities() -> void:
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.autosave=0

func _approach2(cell: Vector2i,step: Vector2i,walk_staging: bool) -> bool:
	var heading: Vector2=Work.DIRECTIONS[Grid.CELL_STEPS.find(step)]
	if walk_staging:
		var reached: bool=await driver.walk_to(Grid.center(cell-step*2),2.5)
		_check(reached,"Real Driver reaches an exterior staging cell without actor writes")
		if not reached: return false
	driver.steer(heading)
	var touched:=false
	for tick: int in range(180):
		var before: Vector2=main.hero
		driver.step()
		if Vector2(main.hero-before).distance_to(heading*float(main.WALK_SPEED)*float(driver.dt))>0.001: touched=true;break
	driver.release_all();driver.step()
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	await driver.advance(0.6)
	_check(main.hero==feet and main.facing==facing,"Normal released ticks settle camera without actor/camera assignment")
	_check(touched and Work.heading(facing)==heading and Grid.cell_at(feet)+step==cell,"First physical motion difference stops natural approach at the declared whole cell")
	return touched and Grid.cell_at(feet)+step==cell and Work.heading(facing)==heading

func _large_case(pair: Array) -> void:
	var label: String=pair[0];var direction: String=pair[1];var step: Vector2i=pair[3]
	var selected: Vector2i=BIG_ORIGIN+Vector2i(pair[2]);var failed_before: int=failures.size()
	driver.release_all();main.ui.close();game.new_game();game.equipment=0;driver.dt=1.0/60.0
	var spawn: Vector2=Grid.center(selected-step*2)+Vector2(0.47,0.47)
	main.set_region("forest",spawn,false);_clear_entities();game.energy=100;game.action_rest=30
	_check(main.hero==spawn,"Declared initial exterior arena spawn is not relocated:"+label)
	var resource: Dictionary={"id":"study:real_stone"+_review_label()+":"+label,"kind":"stone","tile_origin":BIG_ORIGIN,"tile_size":_review_size(),"pos":_center2(BIG_ORIGIN),"hp":20}
	var neighbor: Dictionary={"id":"study:neighbor"+_review_label()+":"+label,"kind":"stone","tile_origin":BIG_ORIGIN+Vector2i(4,4),"tile_size":_review_size(),"pos":_center2(BIG_ORIGIN+Vector2i(4,4)),"hp":7}
	main.world.resources.assign([neighbor,resource]);main.world.refresh_resource_navigation();driver.nav_key=""
	await driver.tap_key(KEY_4)
	if not await _approach2(selected,step,false): return
	if pure_queries.is_empty(): _pure_permutations(resource)
	var oracle: Dictionary=_mark_oracle(BIG_ORIGIN,selected)
	var mineral_presentation: Dictionary=_mineral_presentation(resource)
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	var folder: String=output_root+"/"+label
	if capture: DirAccess.make_dir_recursive_absolute(folder)
	var state: Dictionary={"case":label,"direction":direction,"tier":"starter","tier_index":0,"rate":60,"condition":"real_stone"+_review_label(),"ore":true,"resource":resource,"feet":feet,"facing":facing,"folder":folder,"case_start":driver.simulated_seconds,"sequence":0,"cycle":-1,"action_tick":-1,"strength":1,"hp_before_cycle":20,"energy_before_cycle":100.0,"branch_counts":{"split":0,"nosplit":0},"tokens":0,"hits":0,"selected":selected,"origin":BIG_ORIGIN,"oracle":oracle,"neighbor":neighbor}
	await _idle(state,"idle_before",0.2)
	for cycle: int in range(2):
		state.cycle=cycle;state.hp_before_cycle=int(resource.hp);state.energy_before_cycle=float(game.energy)
		await driver.tap_key(KEY_SPACE)
		_check(main.active_mining_family!=null and main.tool_action_timer==0.475 and main.tool_timeline_contact()==float(_oracle(direction,0).contact),"Real input captures literal directional475/140|190 clock:"+label)
		_check(main.active_work_intent.get("cell")==selected and main.active_work_intent.get("origin")==feet and main.active_work_intent.get("tier")==0 and main.pending_tool_action.get("strength")==1,"One immutable input captures this cell/origin and starter strength:"+label)
		if main.active_mining_family==null: break
		var frozen: Dictionary=main.active_work_intent.duplicate(true)
		state.capture_snapshot=main.active_mining_family.snapshot();state.action_tick=0
		var initial: Dictionary=await _frame(state,"action")
		var seen: Array[int]=[int(initial.key)];var events:=0
		for tick: int in range(1,100):
			var pending: bool=not main.pending_tool_action.is_empty()
			driver.step();state.action_tick=tick
			var nominal: float=float(tick)/60.0
			if pending and main.pending_tool_action.is_empty():
				events+=1;state.tokens+=1;state.hits+=1
				_check(main.active_mining_contact.get("resource_id")==resource.id and Vector2(main.active_mining_contact.impact_point).distance_to(oracle.point)<0.0002,"Contact marker belongs to this frozen cell's independently projected real face:"+label)
				_check(main.contact_marks.size()==1 and Vector2(main.contact_marks[0].position).distance_to(oracle.point)<0.0002,"The actual visual contact marker exists once at the independently expected point:"+label)
				contacts.append({"case":label,"cycle":cycle,"cell":[selected.x,selected.y],"resource_id":resource.id,"nominal_contact_seconds":_oracle(direction,0).contact,"observed_update_seconds":nominal,"impact_point":_xy(main.active_mining_contact.impact_point),"expected_impact_point":_xy(oracle.point),"hp_before":state.hp_before_cycle,"hp_after":resource.hp,"energy_before":state.energy_before_cycle,"energy_after":game.energy})
			_check(main.hero==feet and main.facing==facing,"Gesture never relocates or retargets actor:"+label)
			if main.tool_action_timer<=0:
				_check(nominal>=0.475 and nominal<0.475+1.0/60.0+0.000000001,"475ms endpoint lies inside its exact sampling quantum:"+label);break
			_check(main.active_work_intent==frozen,"Frozen intent remains byte-equivalent during action:"+label)
			var row: Dictionary=await _frame(state,"action")
			if int(row.key)>=0 and int(row.key) not in seen: seen.append(int(row.key))
		_check(events==1 and seen==[0,1,2,3,4] and main.active_mining_family==null and main.attack_timer==0,"Each captured cycle has five keys, one token and a released action lock:"+label)
		_check(int(resource.hp)==19-cycle and float(game.energy)==96.0-4.0*cycle and neighbor.hp==7,"One shared HP/cost effect; unrelated same-kind neighbor stays intact:"+label)
		_check(game.count("stone")==0 and not game.removed.has(resource.id),"DeclaredHP20 retains visible stone through both artistic contact cycles:"+label)
		await _idle(state,"idle_between" if cycle==0 else "idle_after",0.1 if cycle==0 else 0.2)
	cases.append({"id":label,"direction":direction,"cell":[selected.x,selected.y],"captured_cell":[selected.x,selected.y],"tile_size":[_review_size().x,_review_size().y],"rate":60,"tier":"starter","tier_index":0,"condition":"real_stone"+_review_label(),"mineral_kind":"stone","mineral_presentation":mineral_presentation,"initial_offset_pixels":[0.47,0.47],"spawn":_xy(spawn),"actual_feet":_xy(feet),"arena_region":"forest","cycles":2,"declared_hp":20,"captured_strength":1,"token_events":state.tokens,"hits":state.hits,"frame_directory":folder if capture else "","frame_count":state.sequence,"hp_after":resource.hp,"energy_after":game.energy,"neighbor_hp":neighbor.hp,"branch_counts":state.branch_counts.duplicate(),"expected_impact_point":_xy(oracle.point),"projected_cell_point":_xy(oracle.projected),"clamped_edge":oracle.clamped_edge,"passed":failed_before==failures.size()})

func _frame(state: Dictionary,stage: String) -> Dictionary:
	var row: Dictionary=await super._frame(state,stage)
	var pose: Dictionary=main.tile_resource_pose(state.resource)
	var authored: Dictionary=state.oracle.geometry
	_check(pose.get("valid",false) and pose.get("enabled",false) and pose.get("fixture",true)==false,"Actual Main uses the explicitly real"+_review_label()+" source")
	if pose.get("valid",false):
		_check(pose.draw_rect==authored.draw_rect and pose.reservation_world==authored.reservation and pose.reservation_world.size==Vector2(_review_size())*32.0,"Real draw and exact"+str(_review_size()*32)+" reservation follow the independent native transform")
		for i: int in range(authored.face.size()): _check(Vector2(pose.face[i]).distance_to(authored.face[i])<0.0001,"Every real face vertex shares the literal image raster transform")
		row.mineral={"source":pose.source,"source_sha256":pose.source_sha256,"draw_rect":_rect_values(pose.draw_rect),"reservation":_rect_values(pose.reservation_world),"reservation_world":_rect_values(pose.reservation_world),"alpha_bounds":_rect_values(pose.alpha_bounds_world),"face":_points(pose.face),"sort_position":_xy(pose.sort_position),"raster_offset":_xy(pose.anchor_rounding_offset)}
	var selected: Dictionary=main.mining_target_cell_snapshot()
	_check(selected.get("cell")==state.selected and selected.get("rect")==Rect2(Vector2(state.selected)*32.0+Vector2.ONE,Vector2(30,30)),"Actual selection remains on the intended floor cell")
	row.selection={"cell":[selected.cell.x,selected.cell.y],"rect":_rect_values(selected.rect)} if not selected.is_empty() else {}
	row.expected_impact_point=_xy(state.oracle.point);row.projected_cell_point=_xy(state.oracle.projected);row.clamped_edge=state.oracle.clamped_edge
	row.frozen_intent=_intent_values(main.active_work_intent)
	row.contact_markers=[]
	for mark: Dictionary in main.contact_marks:
		_check(Vector2(mark.position).is_finite() and Vector2(mark.position).distance_to(state.oracle.point)<0.0002,"Every actual contact marker stays finite and inside its independently selected face region")
		row.contact_markers.append({"kind":mark.kind,"position":_xy(mark.position),"life":mark.life})
	for cell: Vector2i in _cells(state.origin):
		var occupant: Dictionary=Grid.resource_at(main.world.resources,cell,game.removed)
		_check(occupant.get("valid",false) and occupant.get("status")=="found" and occupant.resource==state.resource and occupant.resource.hp==state.resource.hp,"All occupied cells address the same existing ID/HP object")
	_check(state.neighbor.hp==7 and not game.removed.has(state.neighbor.id),"Real"+_review_label()+" neighbor remains intact throughout capture")
	row.window_focused=DisplayServer.window_is_focused() if capture else null
	return row

func _intent_values(value: Dictionary) -> Dictionary:
	if value.is_empty(): return {}
	return {"revision":value.revision,"family":value.family,"region":value.region,"origin":_xy(value.origin),"heading":_xy(value.heading),"work_point":_xy(value.work_point),"cell":[value.cell.x,value.cell.y],"tier":value.tier,"sequence":value.sequence}

func _finish_png() -> void:
	var item: Dictionary=png_tasks.front()
	super._finish_png()
	var path: String=item.row.path
	item.row.png_sha256=FileAccess.get_sha256(path)
	_check(not str(item.row.png_sha256).is_empty(),"Hash original full-viewport PNG after its encoder task joins")
	# Read the ORIGINAL encoded PNG, never crop/re-render/replace it. This
	# independent round-trip closes the preencoder -> file/dimension chain.
	var decoded:=Image.new()
	var loaded: bool=decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK
	_check(loaded and decoded.get_size()==Vector2i(960,540),"Original PNG contains the complete960x540 viewport")
	if not loaded: return
	item.row.png_size=[decoded.get_width(),decoded.get_height()]
	decoded.convert(int(item.row.readback_format))
	var context:=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(decoded.get_data())
	item.row.png_decoded_pixel_sha256=context.finish().hex_encode()
	_check(item.row.png_decoded_pixel_sha256==item.row.readback_pixel_sha256,"Whole original PNG pixels match the immutable preencoder readback exactly")

func _pure_permutations(resource: Dictionary) -> void:
	var cells: Array[Vector2i]=_cells(BIG_ORIGIN)
	var before: Dictionary=resource.duplicate(true)
	for order: Array in _query_orders():
		for index: int in order:
			var cell: Vector2i=cells[index];var step:=Vector2i.DOWN if cell.y==BIG_ORIGIN.y else Vector2i.UP
			var intent: Dictionary=Work.capture(Grid.center(cell-step),Vector2(step),"forest","pickaxe",0,1)
			var result: Dictionary=main.mining_preview(intent)
			var expected: Dictionary=_mark_oracle(BIG_ORIGIN,cell)
			_check(result.get("allowed",false) and result.get("resource_id")==resource.id and Vector2(result.impact_point).distance_to(expected.point)<0.0002,"Readonly permutations preserve ID/HP/face region independent of query order")
			pure_queries.append({"permutation":order.duplicate(),"cell":[cell.x,cell.y],"hypothetical_origin":_xy(intent.origin),"expected_impact":_xy(expected.point),"actual_impact":_xy(result.impact_point),"actual_input_or_walk_proof":false})
	_check(resource==before and pure_queries.size()==_expected_query_count(),"Readonly query permutations cannot change shared HP/placement")

func _mine_depletion_case() -> void:
	# Mine navigation only. Study IDs are deliberately NOT ordinal ore: IDs:
	# generatorV1 emits only1x1/copper/iron/crystal, so this is not persistenceV2.
	var failed_before: int=failures.size()
	driver.release_all();main.ui.close();game.new_game();game.equipment=0;driver.dt=1.0/60.0
	main.set_region("mine",Vector2.ZERO,false,1,false);_clear_entities()
	var actual_spawn: Vector2=main.hero
	var chosen:=Vector2i(-1,-1);var neighbor_origin:=Vector2i(-1,-1)
	for y: int in range(3,int(main.world.data.height)-_review_size().y-2):
		for x: int in range(3,int(main.world.data.width)-_review_size().x-2):
			var candidate:=Vector2i(x,y)
			if _open_room(candidate,2) and not Rect2i(candidate-Vector2i.ONE,_review_size()+Vector2i(2,2)).has_point(Grid.cell_at(actual_spawn)): chosen=candidate;break
		if chosen.x>=0: break
	_check(chosen.x>=0,"Real generated mine1 has a declared"+str(_review_size()+Vector2i(4,4))+" open fixture area, without changing terrain/actor")
	if chosen.x<0: mine_depletion={"passed":false,"reason":"no_open_mine_fixture_area"};return
	for y: int in range(2,int(main.world.data.height)-_review_size().y-1):
		for x: int in range(2,int(main.world.data.width)-_review_size().x-1):
			var candidate:=Vector2i(x,y)
			if _open_room(candidate,1) and not Rect2i(chosen-Vector2i(2,2),_review_size()+Vector2i(4,4)).intersects(Rect2i(candidate,_review_size())) and not Rect2i(candidate-Vector2i.ONE,_review_size()+Vector2i(2,2)).has_point(Grid.cell_at(actual_spawn)): neighbor_origin=candidate;break
		if neighbor_origin.x>=0: break
	_check(neighbor_origin.x>=0,"Mine fixture has a separate valid same-kind neighbor placement")
	if neighbor_origin.x<0: mine_depletion={"passed":false,"reason":"no_separate_neighbor_room"};return
	var resource: Dictionary={"id":"study:mine_stone"+_review_label(),"kind":"stone","tile_origin":chosen,"tile_size":_review_size(),"pos":_center2(chosen),"hp":2}
	var neighbor: Dictionary={"id":"study:mine_neighbor"+_review_label(),"kind":"stone","tile_origin":neighbor_origin,"tile_size":_review_size(),"pos":_center2(neighbor_origin),"hp":7}
	main.world.resources.assign([neighbor,resource]);main.world.refresh_resource_navigation();driver.nav_key="";game.energy=100;game.action_rest=30
	var data_digest: String=JSON.stringify(main.world.data,"",true,true).sha256_text()
	for cell: Vector2i in _cells(chosen): _check(main.world.navigation.is_point_solid(cell) and not main.world.walkable(Grid.center(cell)),"Mine AStar and actual collision reserve every footprint cell before damage")
	await driver.tap_key(KEY_4)
	var rows: Array[Dictionary]=[]
	for index: int in range(2):
		var cell: Vector2i=chosen if index==0 else chosen+_review_size()-Vector2i.ONE
		var step:=Vector2i.DOWN if index==0 else Vector2i.UP
		if not await _approach2(cell,step,true): break
		var feet: Vector2=main.hero;var heading: Vector2=main.facing
		var expected: Dictionary=_mark_oracle(chosen,cell)
		var direction: String=main.actor_direction(heading)
		await driver.tap_key(KEY_SPACE)
		var frozen: Dictionary=main.active_work_intent.duplicate(true)
		_check(frozen.get("cell")==cell and frozen.get("origin")==feet,"Mine input freezes a different real occupied cell of the same HP pool")
		var tokens:=0;var energy_cost:=0.0
		var contact_tick: int=12 if step.y>0 else 9
		for tick: int in range(1,30):
			var pending: bool=not main.pending_tool_action.is_empty()
			var before: float=game.energy
			var rest: float=maxf(0,float(game.action_rest)-driver.dt)
			var hunger: float=maxf(0,float(game.hunger)-driver.dt*0.035)
			var precontact: float=minf(100.0,before+driver.dt*(6.0 if hunger>=15 else 2.5)) if rest<=0 else before
			driver.step()
			var cost: float=4.0 if tick==contact_tick else 0.0
			energy_cost+=precontact-float(game.energy)
			_check(absf(float(game.energy)-(precontact-cost))<0.00001 and int(resource.hp)==2-index-(1 if tick>=contact_tick else 0),"Mine independent per-contact HP/cost ledger includes natural regeneration")
			_check(main.hero==feet and main.facing==heading,"Mine tool gesture never moves or redirects the actor")
			if pending and main.pending_tool_action.is_empty():
				tokens+=1
				_check(Vector2(main.active_mining_contact.impact_point).distance_to(expected.point)<0.0002,"Mine presentation uses this frozen occupied cell's real face region")
			if tick<29: _check(main.active_work_intent==frozen,"Mine frozen intent remains unchanged until endpoint")
		_check(tokens==1 and absf(energy_cost-4.0)<0.00001 and main.tool_action_timer==0 and main.attack_timer==0,"Mine input costs once and ends at literal475ms quantum")
		for occupied: Vector2i in _cells(chosen):
			if index==0:
				var owner: Dictionary=Grid.resource_at(main.world.resources,occupied,game.removed)
				_check(owner.status=="found" and owner.resource==resource and owner.resource.hp==1 and main.world.navigation.is_point_solid(occupied),"First-cell hit leaves one sharedHP across the complete reservation")
			else: _check(not main.world.navigation.is_point_solid(occupied) and main.world.walkable(Grid.center(occupied)),"Second-cell depletion releases the entire AStar/collision reservation together")
		_check(neighbor.hp==7 and not game.removed.has(neighbor.id),"Mine same-kind neighbor remains untouched")
		rows.append({"cell":[cell.x,cell.y],"direction":direction,"actual_feet":_xy(feet),"frozen_intent":_intent_values(frozen),"hp_after":resource.hp,"token_events":tokens,"energy_cost":energy_cost,"expected_impact":_xy(expected.point)})
	_check(rows.size()==2 and resource.hp==0 and game.removed.get(resource.id,false) and game.count("stone")==2 and int(game.skills.mining)==8,"Mine depletion rewards one entity exactly once")
	var empty_guard: Dictionary=await _mine_empty_guard(chosen+_review_size()-Vector2i.ONE,chosen,resource,neighbor)
	for occupied: Vector2i in _cells(chosen): _check(await driver.walk_to(Grid.center(occupied),2.5),"Real input walks through each released mine cell")
	_check(data_digest==JSON.stringify(main.world.data,"",true,true).sha256_text(),"Mine fixture never edits the actual generated terrain/layout")
	mine_depletion={"passed":failed_before==failures.size(),"arena_region":"mine","floor":1,"tile_size":[_review_size().x,_review_size().y],"actual_initial_spawn":_xy(actual_spawn),"origin":[chosen.x,chosen.y],"neighbor_origin":[neighbor_origin.x,neighbor_origin.y],"layout_digest_before_after":data_digest,"rows":rows,"empty_after_break":empty_guard,"hp_after":resource.hp,"neighbor_hp":neighbor.hp,"scope":"Explicit"+_review_label()+" study placement on existing mine1 floor; validates Main/input/AStar/World only. Study IDs are not generated ore ordinals and no save/reload/migration/generatorV2 distribution is certified. Two logical hits plus one subsequent empty guard are separate from artistic two-cycle HP20 cases; no PNG death/empty frames are mixed into those cases."}

func _mine_empty_guard(cell: Vector2i,origin: Vector2i,resource: Dictionary,neighbor: Dictionary) -> Dictionary:
	var feet: Vector2=main.hero;var heading: Vector2=main.facing
	var before_items: int=game.count("stone");var before_xp: int=game.skills.mining
	var sequence: int=main.work_sequence
	var energy_before: float=game.energy
	await driver.tap_key(KEY_SPACE)
	_check(main.active_work_intent.get("cell")==cell and main.active_work_intent.get("origin")==feet and main.work_sequence==sequence+1,"Subsequent empty mine input freezes the newly empty cell without movement")
	var tokens:=0;var regeneration:=0.0
	for tick: int in range(1,30):
		var pending: bool=not main.pending_tool_action.is_empty()
		var before: float=game.energy
		var rest: float=maxf(0,float(game.action_rest)-driver.dt)
		var hunger: float=maxf(0,float(game.hunger)-driver.dt*0.035)
		var expected: float=minf(100.0,before+driver.dt*(6.0 if hunger>=15 else 2.5)) if rest<=0 else before
		regeneration+=expected-before
		driver.step()
		if pending and main.pending_tool_action.is_empty(): tokens+=1
		_check(absf(float(game.energy)-expected)<0.00001 and absf(float(game.action_rest)-rest)<0.000000001,"Empty post-break gesture costs0 and permits independent natural regeneration")
		_check(main.pending_tool_action.is_empty()==(tick>=9) and main.active_mining_contact.is_empty(),"Literal north140ms consumes one empty token without redirecting toward the neighbor")
		_check(main.hero==feet and main.facing==heading and resource.hp==0 and neighbor.hp==7 and game.count("stone")==before_items and game.skills.mining==before_xp,"Empty gesture cannot repeat damage/reward or alter actor/neighbor")
		_check(main.contact_marks.is_empty(),"Empty cell produces no mineral contact marker")
		for occupied: Vector2i in _cells(origin):
			var owner: Dictionary=Grid.resource_at(main.world.resources,occupied,game.removed)
			_check(owner.get("valid",false) and owner.get("status")=="empty" and not main.world.navigation.is_point_solid(occupied),"No occupied HP pool reappears in any released footprint cell")
	_check(tokens==1 and main.tool_action_timer==0 and main.attack_timer==0 and main.work_sequence==sequence+1,"Empty post-break guard completes one action and one token")
	return {"cell":[cell.x,cell.y],"token_events":tokens,"energy_before":energy_before,"energy_after":game.energy,"expected_regeneration":regeneration,"expected_cost":0,"hp_after":resource.hp,"neighbor_hp":neighbor.hp,"items_after":game.count("stone"),"xp_after":game.skills.mining,"captured_as_artistic_cycle":false}

func _open_room(origin: Vector2i,margin: int) -> bool:
	for y: int in range(origin.y-margin,origin.y+_review_size().y+margin):
		for x: int in range(origin.x-margin,origin.x+_review_size().x+margin):
			if y<0 or x<0 or y>=int(main.world.data.height) or x>=int(main.world.data.width) or int(main.world.data.tiles[y][x])!=1: return false
	return true

func _finish_large(before: Dictionary) -> void:
	while not png_tasks.is_empty(): _finish_png()
	if driver!=null:
		for message: String in driver.failures: _check(false,"Input:"+message)
	_check(cases.size()==_review_pairs().size() and contacts.size()==_review_pairs().size()*2,"All"+str(_review_pairs().size())+" accessible real"+_review_label()+" pairs complete two captured contacts")
	_check(pure_queries.size()==_expected_query_count() and mine_depletion.get("passed",false),"Readonly order permutations and independent mine depletion complete")
	_check(Actions.duration("pickaxe")==0.42 and Actions.contact_time("pickaxe")==0.21,"Legacy Actions fallback clock remains intact")
	var after: Dictionary=_hashes();_check(before==after,"Real source/profile/runtime/project bytes stay frozen")
	var event_count: int=driver.event_count if driver!=null else 0
	var update_count: int=driver.frame_count if driver!=null else 0
	if driver!=null: driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.get("released",false),"Release real"+_review_label()+" Main/audio")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	_check(DirAccess.remove_absolute(directory)==OK,"Remove only the isolated review slot")
	var report: Dictionary={"schema_version":1,"capture":capture,"tile_size":[_review_size().x,_review_size().y],"expected_pair_count":_review_pairs().size(),"expected_query_count":_expected_query_count(),"family_id":profile.family_id,"profile_path":profile_path,"family_profile":profile_path,"mineral_kind":"stone","tile_resource_profile_path":tile_resource_profile_path,"tile_resource_profile":tile_resource_profile_path,"tile_resource_definition":tile_resource_definition,"cases":cases,"frames":frames,"contacts":contacts,"branch_counts":branch_counts,"pure_queries":pure_queries,"mine_depletion":mine_depletion,"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"input_events":event_count,"updates":update_count,"teardown":teardown,"scope":"Explicit real stone"+_review_label()+" study, starter60 only:"+str(_review_pairs().size())+" accessible cell/view pairs x2 unbroken HP20 cycles. Whole viewport original PNGs/immutable preencoder hashes, no actor tracking/crop/fit/recentering/retime. Pure"+str(_expected_query_count())+" readonly queries are not walking evidence. Separate mine1 fixture proves opposite-cell HP2 depletion/AStar/collision/walking, without generating new terrain or certifying ordinal saves. Does not approve art by numeric checks, other tiers/materials/sizes, save/load/V2 distribution, or normal publication. No source PNG is generated by this harness."}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/timeline.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write real"+_review_label()+" report")
	print("%s: %d real%s Main checks; %d cases; %d frames; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,_review_label(),cases.size(),frames.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)
