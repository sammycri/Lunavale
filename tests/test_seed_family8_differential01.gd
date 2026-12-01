extends SceneTree
## Candidate source-only differential. No Main/input/terrain/cost/save mutation.
const Family=preload("res://scripts/review/body_action_family02.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const PROFILE="res://assets/art/action_v6/seed_family_envelope01/profile_candidate02.json"
const PROFILE_SHA="683cedc2910aacd48a4b3984a1762095607fe65ddcba89199b6ae052463b7fb6"
const FREEZE="res://docs/evidence/e1_seed_family8_20261030/envelope01/source_freeze01.json"
const OLD={"down":preload("res://scripts/review/seed_south_body02.gd"),"down_right":preload("res://scripts/review/seed_southeast_body01.gd"),"right":preload("res://scripts/review/seed_east_body01.gd"),"up_right":preload("res://scripts/review/seed_northeast_body01.gd"),"up":preload("res://scripts/review/seed_north_body01.gd"),"up_left":preload("res://scripts/review/seed_northwest_body01.gd"),"left":preload("res://scripts/review/seed_west_body01.gd"),"down_left":preload("res://scripts/review/seed_southwest_body01.gd")}
const START=[0,20,50,80,120,160,190,220,250,280,300]
const CORE_FIELDS=["valid","equipment_mode","frame","phase","body_origin","body_size","primary_hand","commands","grains_available","held_grain_visible"]
var output_root: String=""
var rgba: bool=false
var checks: int=0
var failure_count: int=0
var failures: Array[String]=[]
var first_mismatches: Array[Dictionary]=[]
var source_textures: Dictionary={}
var decode_count: int=0
var sample_count: int=0
var semantic_extras: Dictionary={}
var rgba_rows: Array[Dictionary]=[]
var corruption_rows: Array[Dictionary]=[]
func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failure_count+=1
		if failures.size()<64:failures.append(label)
		if failures.size()<=16:push_error(label)
func texture(path: String) -> Texture2D:
	if not source_textures.has(path):
		var image: Image=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
		source_textures[path]=ImageTexture.create_from_image(image);decode_count+=1
	return source_textures[path]
func no_texture(_path: String) -> Texture2D:return null
func hashes(freeze: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in freeze.pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE)
	return result
func exact(a: Variant,b: Variant) -> bool:
	if typeof(a)!=typeof(b):return false
	if a is float:return is_finite(a) and is_finite(b) and a==b
	if a is Dictionary:
		if a.size()!=b.size():return false
		for key: Variant in a:
			if not b.has(key) or not exact(a[key],b[key]):return false
		return true
	if a is Array:
		if a.size()!=b.size():return false
		for i: int in range(a.size()):
			if not exact(a[i],b[i]):return false
		return true
	return a==b
func sample_ms() -> Array[float]:
	var unique: Dictionary={}
	for key: int in START+[320]:
		for offset: float in [-.001,0.0,.001]:unique[float(key)+offset]=true
	for key: int in [10,35,65,100,140,175,205,235,265,290,310]:unique[float(key)]=true
	var result: Array[float]=[]
	for value: float in unique:result.append(value)
	result.sort();return result
func compare_pose(direction: String,ms: float,feet: Vector2,height: float,available: bool,legacy: Dictionary,candidate: Dictionary) -> void:
	var difference: Array[String]=[]
	var old_keys: Array=legacy.keys();old_keys.erase("diagnostic_only");old_keys.sort()
	var new_keys: Array=candidate.keys();new_keys.sort()
	if not exact(old_keys,new_keys):difference.append("unknown_top_level_key_difference")
	for field: String in CORE_FIELDS:
		if not legacy.has(field) or not candidate.has(field) or not exact(legacy[field],candidate[field]):difference.append(field)
	var old_grain: Dictionary=legacy.get("grain",{}).duplicate(true)
	var new_grain: Dictionary=candidate.get("grain",{}).duplicate(true)
	# Only declared semantic annotations may differ. Commands and every numeric
	# field remain exact, with no tolerance or transform fitting.
	if old_grain.has("plane"):
		semantic_extras[direction+":grain.plane:"+str(old_grain.plane)]=true;old_grain.erase("plane")
	if legacy.has("diagnostic_only"):semantic_extras[direction+":diagnostic_only:"+str(legacy.diagnostic_only)]=true
	if not exact(old_grain,new_grain):difference.append("grain_numeric_or_keys")
	check(difference.is_empty(),"Exact legacy/candidate prepare "+direction+" "+str(ms)+"ms "+str(height)+" "+str(available)+" "+str(difference))
	if not difference.is_empty() and first_mismatches.size()<32:
		first_mismatches.append({"direction":direction,"ms":ms,"feet":[feet.x,feet.y],"height":height,"available":available,"fields":difference,"legacy":str(legacy),"candidate":str(candidate)})
func abort_setup(reason: String) -> void:
	check(false,reason)
	var file: FileAccess=FileAccess.open(output_root+"/setup_abort01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify({"scope":"Source-only setup refusal, no Main/family/publication approval","reason":reason,"checks":checks,"failures":failures},"\t"));file.close()
	quit(2)
func corruption(profile: Dictionary,id: String) -> Dictionary:
	var p: Dictionary=profile.duplicate(true)
	match id:
		"schema":p["schema"]="invalid"
		"empty_sources":p["source_hashes"]={}
		"hash_mismatch":p["source_hashes"][str(p.source_hashes.keys()[0])]="0".repeat(64)
		"unsafe_source":p["source_hashes"]["res://../not_a_source.png"]="0".repeat(64)
		"empty_directions":p["directions"]={}
		"unknown_direction":p["directions"]["invalid"]=p.directions.down.duplicate(true)
		"dummy_gear":p["directions"]["down"]["clip"]["equipment_mode"]="equipment"
		"duplicate_clock":p["directions"]["down"]["clip"]["frames"][1]["start_phase"]=0.0;p["directions"]["down"]["clip"]["frames"][1]["start_ms"]=0.0
		"fractional_body_origin":p["directions"]["down"]["clip"]["frames"][0]["layers"][0]["rect"][0]=.5
		"fractional_body_size":p["directions"]["down"]["clip"]["frames"][0]["layers"][0]["rect"][2]=63.5
		"fractional_body_depth":p["directions"]["down"]["clip"]["frames"][0]["layers"][0]["depth"]=.5
		"unregistered_body_source":p["directions"]["down"]["clip"]["frames"][0]["layers"][0]["path"]="res://not_registered.png"
		"held_missing_depth":p["directions"]["down"]["clip"]["frames"][3]["held_grain_layer"].erase("depth")
		"held_presence_not_bool":p["directions"]["down"]["clip"]["frames"][3]["held_grain_visible"]="true"
		"invalid_hand":p["directions"]["down"]["clip"]["frames"][3]["primary_hand"]=["invalid",1]
		"unregistered_flight_source":p["directions"]["down"]["flight"]["path"]="res://not_registered.png"
		"fractional_grain_origin":p["directions"]["down"]["flight"]["rect"][0]=.5;p["directions"]["down"]["flight"]["rect"][2]=7
		"fractional_grain_size":p["directions"]["down"]["flight"]["rect"][2]=7.5
		"fractional_grain_depth":p["directions"]["down"]["flight"]["depth"]=4.5
		"zero_heading":p["directions"]["down"]["flight"]["heading"]=[0,0]
		"nonpositive_interval":p["directions"]["down"]["flight"]["landing_ms"]=160
		"invalid_arc_type":p["directions"]["down"]["flight"]["arc_height"]="4"
	return p
func digest(bytes: PackedByteArray) -> String:
	var context: HashingContext=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(bytes)
	return context.finish().hex_encode()
class Raster extends Node2D:
	var commands: Array[Dictionary]=[]
	var draw_ok: bool=false
	func _draw() -> void:draw_ok=Render.draw_commands(self,commands,Color.WHITE)
func rgba_compare(family: RefCounted,legacy: Dictionary) -> void:
	var va: SubViewport=SubViewport.new();var vb: SubViewport=SubViewport.new()
	var ra: Raster=Raster.new();var rb: Raster=Raster.new()
	for viewport: SubViewport in [va,vb]:
		viewport.size=Vector2i(256,256);viewport.transparent_bg=true;viewport.world_2d=World2D.new();viewport.gui_disable_input=true
		viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
	ra.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;rb.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;va.add_child(ra);vb.add_child(rb)
	for direction: String in Family.DIRECTIONS:
		for height: float in [47.0,56.0,94.0]:
			for available: bool in [false,true]:
				for ms: int in START:
					var feet: Vector2=Vector2(140.25,180.375)
					var a: Dictionary=legacy[direction].prepare(ms/320.0,feet,height,available)
					var b: Dictionary=family.prepare(direction,ms/320.0,feet,height,available)
					ra.commands=Render.resolve_commands(a.commands,texture);rb.commands=Render.resolve_commands(b.commands,Callable(family,"texture"));ra.draw_ok=false;rb.draw_ok=false
					ra.queue_redraw();rb.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
					var ia: Image=va.get_texture().get_image();var ib: Image=vb.get_texture().get_image()
					var ba: PackedByteArray=ia.get_data();var bb: PackedByteArray=ib.get_data()
					var equal: bool=ra.draw_ok and rb.draw_ok and ia.get_size()==Vector2i(256,256) and ib.get_size()==Vector2i(256,256) and ia.get_format()==ib.get_format() and ba==bb
					check(equal,"Exact GPU RGBA pair "+direction+" "+str(ms)+" "+str(height)+" "+str(available))
					var row: Dictionary={"direction":direction,"ms":ms,"height":height,"available":available,"legacy_RGBA_sha256":digest(ba),"candidate_RGBA_sha256":digest(bb),"equal":equal,"legacy_draw_ok":ra.draw_ok,"candidate_draw_ok":rb.draw_ok}
					if (ms==160 and height==47 and available) or not equal:
						var folder: String=output_root+"/rgba/"+direction;DirAccess.make_dir_recursive_absolute(folder)
						var stem: String=str(ms)+"_"+str(height)+"_"+str(available)
						row.legacy_png=folder+"/"+stem+"_legacy.png";row.candidate_png=folder+"/"+stem+"_candidate.png"
						check(ia.save_png(row.legacy_png)==OK and ib.save_png(row.candidate_png)==OK,"Save original source-only paired viewport evidence")
					rgba_rows.append(row)
	va.queue_free();vb.queue_free();await process_frame
	check(rgba_rows.size()==528,"Eight directions x11keys x3heights x2availability =528 literal RGBA pairs")
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--rgba" and not rgba:rgba=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if rgba and DisplayServer.get_name()=="headless":quit(2);return
	if output_root.is_empty():output_root="res://test-results/seed8_differential_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".."in output_root or "\\"in output_root or DirAccess.dir_exists_absolute(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not frozen is Dictionary or not frozen.get("pins") is Dictionary:abort_setup("Closed source freeze required");return
	var before: Dictionary=hashes(frozen)
	for path: String in frozen.pins:check(before[path]==frozen.pins[path],"Exact frozen source "+path)
	if failure_count>0:abort_setup("Source freeze mismatch before any configure");return
	if FileAccess.get_sha256(PROFILE)!=PROFILE_SHA:abort_setup("Exact candidate02 profile required");return
	var value: Variant=JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	if not value is Dictionary:abort_setup("Profile JSON dictionary required");return
	var profile: Dictionary=value;var untouched: Dictionary=profile.duplicate(true)
	var family: RefCounted=Family.new()
	if not family.configure(profile,texture):abort_setup("Family02 configure "+str(family.error));return
	var legacy: Dictionary={}
	for direction: String in Family.DIRECTIONS:
		var script: Script=OLD[direction];var old: RefCounted=script.new()
		if not old.configure(texture):abort_setup("Legacy configure "+direction+" "+str(old.error));return
		legacy[direction]=old
		for available: bool in [false,true]:check(not family.draw(null,direction,0.0,Vector2.ZERO,47,Color.WHITE,available),"Null canvas draw false "+direction+" "+str(available))
	check(family.clips.size()==8 and family.textures.size()==profile.source_hashes.size() and source_textures.size()==profile.source_hashes.size(),"Complete eight directions and45strong unique PNG sources")
	var times: Array[float]=sample_ms();var per_direction: Dictionary={}
	var missing_resolutions: int=0
	for direction: String in Family.DIRECTIONS:
		var count: int=0
		for feet: Vector2 in [Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
			for height: float in [47.0,56.0,94.0]:
				for available: bool in [false,true]:
					for ms: float in times:
						var a: Dictionary=legacy[direction].prepare(ms/320.0,feet,height,available)
						var b: Dictionary=family.prepare(direction,ms/320.0,feet,height,available)
						compare_pose(direction,ms,feet,height,available,a,b)
						var ca: Array[Dictionary]=Render.resolve_commands(a.commands,texture);var cb: Array[Dictionary]=Render.resolve_commands(b.commands,Callable(family,"texture"))
						var complete: bool=not ca.is_empty() and ca.size()==a.commands.size() and cb.size()==b.commands.size()
						if not complete:missing_resolutions+=1
						check(complete,"Zero unresolved source commands "+direction)
						check(exact(ca,cb),"Resolved commands/textures exact "+direction)
						count+=1;sample_count+=1
						if sample_count%256==0:await process_frame
		per_direction[direction]=count
	check(times.size()==47 and sample_count==6768 and sample_count>=3240,"6768 exact prepares:8x47times x3origins x3heights x2availability")
	var negative_ids: Array[String]=["schema","empty_sources","hash_mismatch","unsafe_source","empty_directions","unknown_direction","dummy_gear","duplicate_clock","fractional_body_origin","fractional_body_size","fractional_body_depth","unregistered_body_source","held_missing_depth","held_presence_not_bool","invalid_hand","unregistered_flight_source","fractional_grain_origin","fractional_grain_size","fractional_grain_depth","zero_heading","nonpositive_interval","invalid_arc_type"]
	for id: String in negative_ids:
		var rejected: RefCounted=Family.new();var accepted: bool=rejected.configure(corruption(profile,id),texture)
		check(not accepted and rejected.clips.is_empty() and rejected.textures.is_empty(),"Schema/source corruption refused cleanly "+id)
		corruption_rows.append({"id":id,"accepted":accepted,"error":str(rejected.error),"empty_after_refusal":rejected.clips.is_empty() and rejected.textures.is_empty()})
	var missing: RefCounted=Family.new();var missing_accepted: bool=missing.configure(profile,no_texture)
	check(not missing_accepted and missing.clips.is_empty() and missing.textures.is_empty(),"Missing Texture2D resolver refused without partial source")
	corruption_rows.append({"id":"missing_texture","accepted":missing_accepted,"error":str(missing.error)})
	check(not family.prepare("invalid",0,Vector2.ZERO,47,true).get("valid",false),"Unknown direction prepare refused")
	check(not family.prepare("down",NAN,Vector2.ZERO,47,true).get("valid",false),"Nonfinite phase refused")
	check(not family.prepare("down",0,Vector2.INF,47,true).get("valid",false),"Nonfinite feet refused")
	check(not family.prepare("down",0,Vector2.ZERO,0,true).get("valid",false),"Nonpositive height refused")
	if rgba:await rgba_compare(family,legacy)
	check(exact(profile,untouched),"Configure/prepare/draw/negative copies never mutate candidate profile")
	check(decode_count==profile.source_hashes.size() and source_textures.size()==45,"All prepares/resolution/RGBA reuse45strong decoded PNGs without repeated decode")
	var after: Dictionary=hashes(frozen);check(exact(before,after),"Every frozen source/core/helper/fixture byte unchanged")
	var report: Dictionary={"scope":"Candidate family02 source-only differential vs eight legacy source helpers. No Main/input/cost/plot/save/publication/E1 gate.","checks":checks,"failure_count":failure_count,"failures":failures,"sample_count":sample_count,"time_ms":times,"per_direction_samples":per_direction,"first_mismatches":first_mismatches,"allowed_semantic_annotations_only":semantic_extras.keys(),"missing_resolutions":missing_resolutions,"source_PNGs":source_textures.size(),"PNG_decodes":decode_count,"corruptions":corruption_rows,"rgba_requested":rgba,"RGBA_pairs":rgba_rows,"sources_before":before,"sources_after":after,"Main_executed":false,"Game_called_by_harness":false,"normal_publication":false}
	var file: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("SEED8 ENVELOPE DIFF01 | samples="+str(sample_count)+" | RGBA="+str(rgba_rows.size())+" | failures="+str(failure_count))
	quit(0 if failure_count==0 else 1)
