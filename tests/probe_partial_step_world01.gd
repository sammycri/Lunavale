extends "res://tests/test_world_geometry.gd"
## World-level displacement simulation, NOT Main input/gameplay/optical proof.
## Root executes. No normal source, artwork, damage, reach or target changes.
const PIntent=preload("res://scripts/work_intent.gd")
const PGrid=preload("res://scripts/world_grid.gd")
const PARTIAL_WORLD="res://scripts/review/world_partial_step01.gd"
const FREEZE="res://docs/evidence/e1_partial_step_motion_20261030/world_source01/freeze01.json"
const PAIRS=[
 ["S_left",Vector2i(0,0),Vector2i(0,1)],["S_right",Vector2i(1,0),Vector2i(0,1)],
 ["N_left",Vector2i(0,1),Vector2i(0,-1)],["N_right",Vector2i(1,1),Vector2i(0,-1)],
 ["E_top",Vector2i(0,0),Vector2i(1,0)],["E_bottom",Vector2i(0,1),Vector2i(1,0)],
 ["W_top",Vector2i(1,0),Vector2i(-1,0)],["W_bottom",Vector2i(1,1),Vector2i(-1,0)],
 ["SE_corner",Vector2i(0,0),Vector2i(1,1)],["SW_corner",Vector2i(1,0),Vector2i(-1,1)],
 ["NE_corner",Vector2i(0,1),Vector2i(1,-1)],["NW_corner",Vector2i(1,1),Vector2i(-1,-1)]
]
const PHASES=[Vector2.ZERO,Vector2(0.375,0.4375),Vector2(-0.4375,0.03125)]
var evidence_root=""
var game: Node
var old_override=""
var old_pack: Dictionary={}
var owns_progress=false
var rows: Array=[]
var sources_before: Dictionary={}
var free_steps=0
var constrained_steps=0
var sampled_updates=0
var save_roundtrip=false
func _read(path: String)->Dictionary:
 var value=JSON.parse_string(FileAccess.get_file_as_string(path))
 return value if value is Dictionary else {}
func _hashes()->Dictionary:
 var result={}
 for row: Dictionary in _read(FREEZE).get("sources",[]):result[str(row.path)]=FileAccess.get_sha256(str(row.path))
 result[FREEZE]=FileAccess.get_sha256(FREEZE)
 # Observe these live normal files before/after; do not freeze a personal config
 # or an unrelated family publication to this World-only probe.
 for path: String in ["res://project.godot","res://scripts/main.gd","res://assets/art/action_v5/manifest.json"]:result[path]=FileAccess.get_sha256(path)
 return result
func _run()->void:
 for argument: String in OS.get_cmdline_user_args():
  if argument.begins_with("--evidence-root=") and evidence_root.is_empty():evidence_root=argument.trim_prefix("--evidence-root=")
  else:push_error("Only one --evidence-root accepted");quit(2);return
 if not evidence_root.begins_with("res://test-results/") or ".." in evidence_root or "\\" in evidence_root or DirAccess.dir_exists_absolute(evidence_root) or FileAccess.file_exists(evidence_root):
  push_error("New bounded test-results directory required");quit(2);return
 sources_before=_hashes()
 _check(_read(FREEZE).get("sources",[]).size()>=4,"Explicit source freeze is present")
 for row: Dictionary in _read(FREEZE).get("sources",[]):_check(sources_before.get(str(row.path))==str(row.sha256),"Frozen source: "+str(row.path))
 if not failures.is_empty():_finish();return
 if DirAccess.make_dir_recursive_absolute(evidence_root)!=OK:quit(2);return
 game=root.get_node("Game");old_override=str(game.save_override)
 if not old_override.is_empty():_check(false,"No competing progress owner");_finish();return
 old_pack=game.pack().duplicate(true)
 var owned="user://partial_step_world_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
 if DirAccess.dir_exists_absolute(owned) or DirAccess.make_dir_recursive_absolute(owned)!=OK:_check(false,"Fresh private progress root");_finish();return
 game.save_override=owned+"/state.json";owns_progress=true;game.new_game()
 world=load(PARTIAL_WORLD).new();root.add_child(world);world.set_process(false)
 # Existing executed real contact-shape, map route and12floor sweeps are reused.
 _test_contact_shapes()
 _blocked_start_controls()
 _test_boundaries()
 _test_mine_sweep()
 _interior_controls()
 _shore_controls()
 _portal_controls()
 _copper_approaches()
 _private_roundtrip()
 _finish()
func _blocked_start_controls()->void:
 world.region="farm";world.resources.clear();world.props.clear();world.obstacles.clear();world.water_polygon=PackedVector2Array();world.decks.clear();world.interior_data.clear();world.portals.clear()
 world.prop("oak",Vector2(800,700),Vector2(200,200),true)
 var base: Rect2=world.obstacles[0];var expanded=base.grow_individual(9,5,9,5)
 for start: Vector2 in [base.get_center(),expanded.position+Vector2(0.25,0.25),expanded.end-Vector2(0.25,0.25)]:
  _check(not world.walkable(start),"Declared initial-overlap fixture really overlaps physical trunk")
  for direction: Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
   var input=direction*2.0
   _check(world.move_actor(start,input)==world.original_move_actor(start,input),"One rejected/recovery step from overlap preserves original behavior")
 rows.append({"kind":"initial_overlap_controls","fixture":"Actual oak contact_geometry isolated in private World","origins":3,"cardinal_steps":4,"recovery_redesigned":false})
func _all_substeps_free(p: Vector2, movement: Vector2)->bool:
 var steps=maxi(1,ceili(movement.length()/4.0));var increment=movement/float(steps);var at=p
 for index: int in range(steps):
  if not world.walkable(at+Vector2(increment.x,0)):return false
  at.x+=increment.x
  if not world.walkable(at+Vector2(0,increment.y)):return false
  at.y+=increment.y
 return true
func _move(p: Vector2, movement: Vector2, label: String)->Vector2:
 var original: Vector2=world.original_move_actor(p,movement)
 var unconstrained=_all_substeps_free(p,movement)
 var actual: Vector2=world.move_actor(p,movement)
 _check(world.walkable(actual),"Real collision predicate valid after movement: "+label)
 _check(actual.distance_to(p)<=movement.length()+0.001,"Movement cannot exceed input distance: "+label)
 if unconstrained:
  free_steps+=1;_check(actual==original,"Unconstrained float result literal normalWorld: "+label)
 else:constrained_steps+=1
 sampled_updates+=1
 return actual
func _r2_observation(feet: Vector2, heading: Vector2)->Dictionary:
 var intent=PIntent.capture(feet,heading,"mine","pickaxe",0,1)
 var cell: Vector2i=intent.cell;var current=PGrid.cell_at(feet)
 var rect=PGrid.rect(cell);var body=Rect2(feet-Vector2(9,5),Vector2(18,10))
 var dx=maxf(0,maxf(rect.position.x-body.end.x,body.position.x-rect.end.x))
 var dy=maxf(0,maxf(rect.position.y-body.end.y,body.position.y-rect.end.y))
 var adjacent=cell!=current and absi(cell.x-current.x)<=1 and absi(cell.y-current.y)<=1
 var query=PGrid.resource_at(world.resources,cell,game.removed)
 var occupant: Dictionary=query.get("resource",{}) if query.get("status","")=="found" else {}
 return {"feet":[feet.x,feet.y],"cell":[cell.x,cell.y],"distance":sqrt(dx*dx+dy*dy),"eligible_R2_hypothesis":adjacent and dx*dx+dy*dy<=4.0,"occupant_id":str(occupant.get("id","")),"native_intent_valid":PIntent.validate(intent),"authority":"diagnostic only; neither new rule installed nor damage executed"}
func _copper_approaches()->void:
 game.new_game()
 _check(game.select_dungeon_generation(2,["copper/1x1","copper/2x2"],[Vector2i.ONE,Vector2i(2,2)],false).get("valid",false),"Private V2 selection")
 world.configure("mine",1,false)
 _check(world.configuration_error.is_empty(),"Real V2 floor configured")
 var target: Dictionary={}
 for resource: Dictionary in world.resources:
  if str(resource.id)=="ore:1:1:false:1":target=resource;break
 _check(not target.is_empty() and PGrid.footprint(target).size==Vector2i(2,2),"Original generated copper2x2 target")
 if target.is_empty():return
 var original_data=world.data.duplicate(true);var original_resources=world.resources.duplicate(true);var original_state=game.dungeon_state.duplicate(true)
 var gameplay={"energy":game.energy,"hp":game.hp,"inventory":game.inventory.duplicate(true),"skills":game.skills.duplicate(true),"removed":game.removed.duplicate(true)}
 for pair: Array in PAIRS:
  var target_cell: Vector2i=target.tile_origin+Vector2i(pair[1]);var outside=target_cell-Vector2i(pair[2]);var heading=Vector2(pair[2]).normalized()
  for phase: Vector2 in PHASES:
   var start=PGrid.center(outside)+phase
   _check(world.walkable(start),"Declared simulation outside-cell phase starts walkable: "+str(pair[0]))
   if not world.walkable(start):continue
   for hz: int in [30,60,144]:
    for speed: float in [112,176,420]:
     var at=start;var movement=heading*speed/float(hz);var first_eligible: Dictionary={};var first_constrained: Dictionary={};var ticks=0
     for tick: int in range(60):
      var constrained=not _all_substeps_free(at,movement)
      at=_move(at,movement,str(pair[0]))
      var observation=_r2_observation(at,heading);ticks=tick+1
      if first_eligible.is_empty() and observation.eligible_R2_hypothesis:first_eligible=observation.duplicate(true)
      if constrained:first_constrained=observation.duplicate(true);break
     _check(not first_constrained.is_empty(),"Bounded approach encounters real blocker: "+str(pair[0]))
     rows.append({"kind":"copper_approach","pair":pair[0],"declared_start":[start.x,start.y],"phase":[phase.x,phase.y],"rate":hz,"speed":speed,"ticks":ticks,"intended_cell":[target_cell.x,target_cell.y],"first_R2_eligible":first_eligible,"first_constrained":first_constrained,"expected_target_id":target.id,"R2_target_still_selected":not first_constrained.is_empty() and first_constrained.eligible_R2_hypothesis and first_constrained.occupant_id==target.id,"scope":"Declared initial world simulation position, then displacement updates; not realInput Main or optical contact"})
 _check(world.data==original_data and world.resources==original_resources and game.dungeon_state==original_state,"Simulation never modifies canonical layout/resources/Save5 ledgers")
 _check(game.energy==gameplay.energy and game.hp==gameplay.hp and game.inventory==gameplay.inventory and game.skills==gameplay.skills and game.removed==gameplay.removed,"No action/effect/reward simulation or mutation")
func _trace_case(label: String, start: Vector2, heading: Vector2, maximum_ticks: int=60)->Vector2:
 _check(world.walkable(start),"Named real geometry start walkable: "+label)
 if not world.walkable(start):return start
 var at=start;var first_blocked: Dictionary={}
 for tick: int in range(maximum_ticks):
  var movement=heading.normalized()*112.0/60.0
  var constrained=not _all_substeps_free(at,movement)
  var previous=at;at=_move(at,movement,label)
  if constrained and first_blocked.is_empty():first_blocked={"tick":tick,"feet":[at.x,at.y]}
  if previous.distance_squared_to(at)<0.00000001:break
 rows.append({"kind":"real_world_geometry_trace","label":label,"region":world.region,"start":[start.x,start.y],"heading":[heading.x,heading.y],"end":[at.x,at.y],"first_constrained":first_blocked,"rate":60,"speed":112})
 return at
func _interior_controls()->void:
 world.configure("farm_house")
 for fixture: Array in [["room_north",Vector2(416,272),Vector2.UP],["room_south",Vector2(416,544),Vector2.DOWN],["room_west",Vector2(224,520),Vector2.LEFT],["room_east",Vector2(608,520),Vector2.RIGHT]]:_trace_case(fixture[0],fixture[1],fixture[2])
 var door=world.interior_data.portals[0]
 _check(world.boundary_transition(door.trigger.get_center()).get("target","")=="farm","Interior portal still reports the unchanged destination")
func _shore_controls()->void:
 world.configure("lake")
 var sampled_shores=0
 for direction: Vector2 in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
  var chosen=Vector2.INF
  for y: int in range(48,1024,16):
   for x: int in range(48,1536,16):
    var point=Vector2(x,y);var wet=point+direction*8
    if world.walkable(point) and world.touches_water(wet) and not world.walkable(wet):
     var obstacle=false
     for rect: Rect2 in world.obstacles:
      if rect.grow_individual(9,5,9,5).has_point(wet):obstacle=true;break
     if not obstacle:chosen=point;break
   if chosen.is_finite():break
  if chosen.is_finite():
   sampled_shores+=1
   var endpoint=_trace_case("lake_shore_"+str(direction),chosen,direction)
   _check(not world.touches_water(endpoint) or _deck_supports(endpoint),"Shore approach remains dry or supported by actual deck")
  else:rows.append({"kind":"shore_discovery","heading":[direction.x,direction.y],"sampled":false,"reason":"No appropriate bank of this orientation inside the bounded actual layout scan; not claimed as covered"})
 _check(sampled_shores>=2,"At least two actual bank orientations sampled without inventing an off-map shore")
func _deck_supports(point: Vector2)->bool:
 for deck: Rect2 in world.decks:
  if deck.grow_individual(-9,-5,-9,-5).has_point(point):return true
 return false
func _portal_controls()->void:
 game.flags.erase("talk_rony");world.configure("stone")
 var portal: Dictionary={}
 for entry: Dictionary in world.portals:
  if str(entry.id)=="enter_mine":portal=entry;break
 _check(not portal.is_empty(),"Actual locked mine portal exists")
 if portal.is_empty():return
 var end=_trace_case("locked_mine_barrier",Vector2(1184,310),Vector2.UP)
 _check(end.y>=float(portal.barrier.end.y)+5.0,"Locked mine barrier not crossed")
 game.flags["talk_rony"]=true;world.configure("stone")
 var at=Vector2(1184,310);var entered=false
 for tick: int in range(90):
  at=_move(at,Vector2.UP*112.0/60.0,"unlocked_mine_portal")
  if world.boundary_transition(at).get("id","")=="enter_mine":entered=true;break
 _check(entered,"Unlocked mine trigger remains reachable by movement simulation")
 rows.append({"kind":"unlocked_portal","trigger_reached":entered,"feet":[at.x,at.y],"scope":"World trigger query only; no Main transition invoked"})
func _numeric_equal(a: Variant,b: Variant)->bool:
 if typeof(a) in [TYPE_INT,TYPE_FLOAT] and typeof(b) in [TYPE_INT,TYPE_FLOAT]:return a==b
 if typeof(a)!=typeof(b):return false
 if a is Dictionary:
  if a.size()!=b.size():return false
  for key: Variant in a:
   if not b.has(key) or not _numeric_equal(a[key],b[key]):return false
  return true
 if a is Array:
  if a.size()!=b.size():return false
  for i: int in range(a.size()):
   if not _numeric_equal(a[i],b[i]):return false
  return true
 return a==b
func _private_roundtrip()->void:
 game.region="mine";game.player_pos=PGrid.center(Vector2i(world.data.spawn));game.flags["current_floor"]=1;game.flags["endless_run"]=false
 var before=game.pack().duplicate(true)
 var saved=game.save_game();var loaded=game.load_game() if saved else false
 save_roundtrip=saved and loaded and _numeric_equal(before,game.pack())
 _check(saved and loaded and save_roundtrip,"Private Save5 exact numeric-domain roundtrip after simulation")
func _finish()->void:
 if is_instance_valid(world):world.free()
 if owns_progress:
  _check(game.unpack(old_pack),"Restore initial autoload values without personal file access")
  game.save_override=old_override
 var after=_hashes();_check(after==sources_before,"Explicit source cohort unchanged during native probe")
 var copper_samples=0;var same_selected_target=0
 for row: Dictionary in rows:
  if row.get("kind","")=="copper_approach":
   copper_samples+=1
   if row.get("R2_target_still_selected",false):same_selected_target+=1
 var report={"copper_selection_measurement":{"samples":copper_samples,"first_constrained_R2_same_target":same_selected_target,"unfavorable_or_changed_selection":copper_samples-same_selected_target,"does_not_approve_range":true},"schema":"partial_step_realWorld_simulation01","scope":"DerivedWorld opt-in with unchanged actual walkable/geometry. Existing world contact/route/12floor sweeps plus bounded approach simulations. No Main scene, realInput, art approval, hit/FX, retarget, normal publication or renderer changes.","checks":checks,"failures":failures,"sources_before":sources_before,"sources_after":after,"rows":rows,"free_steps_literal":free_steps,"constrained_steps":constrained_steps,"sampled_updates":sampled_updates,"private_progress":owns_progress,"private_Save5_roundtrip":save_roundtrip,"personal_save_accessed":false,"save_override_restored":not owns_progress or game.save_override==old_override,"R2_observations_are_not_logical_authority":true,"production_changed":false}
 if not evidence_root.is_empty() and DirAccess.dir_exists_absolute(evidence_root):
  var file=FileAccess.open(evidence_root+"/report01.json",FileAccess.WRITE)
  if file!=null:file.store_string(JSON.stringify(report,"\t"));file.close()
 for failure: String in failures:push_error(failure)
 print("%s: %d partial-step realWorld simulation checks; Main/optical gates remain"%["PASS" if failures.is_empty() else "FAIL",checks])
 quit(0 if failures.is_empty() else 1)
