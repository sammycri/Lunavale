extends SceneTree
## Closed pixels only. Synthetic sources and no gameplay/visibility/art approval.
const Witness=preload("res://scripts/review/contact_fx_witness.gd")
var checks:=0
var failures: Array[String]=[]
var output_root:=""
var textures: Dictionary={}

func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only one --evidence-root");quit(2);return
	if output_root.is_empty():output_root="res://test-results/contact_fx_pure_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("NEW bounded evidence directory required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var before:=_hashes()
	var fixture:=_fixture()
	var original: Dictionary=fixture.duplicate(true)
	var subject= Witness.new()
	var rows: Array[Dictionary]=[]
	for test: Array in [[Vector2(11,11),"overlap",Vector2(11.5,11.5)],[Vector2(12,11),"edge",Vector2(12,11.5)],[Vector2(12,12),"vertex",Vector2(12,12)],[Vector2(13,11),"",Vector2.INF]]:
		var geometry: Dictionary=fixture.geometry.duplicate(true);geometry.draw_rect.position=test[0]
		var result: Dictionary=subject.evaluate(fixture.commands,geometry,Callable(self,"_texture"),fixture.head,fixture.surface,Vector2(11.6,11.6))
		_check(result.witness==(test[1]!=""),"Closed contact distinguishes overlap/edge/vertex from a one-pixel transparent gap:"+str(test[1]))
		if result.witness:
			_check(result.kind==test[1] and result.point==test[2],"Point lies on the actual closed pixel intersection, without snap")
			_check(result.positive_area==(test[1]=="overlap") and not result.logical_hit_authority and not result.publication,"Only overlap claims positive area; no gameplay/publication authority")
		else:_check(not result.valid and result.point==Vector2.INF and "PresentationRefused" in result.reason_code,"No-contact refuses presentation, with no fallback point")
		rows.append(result)
	_check(subject.raster_builds==2,"Four translated conditions reuse exactly one head and one surface raster")
	var moved: Dictionary=fixture.duplicate(true)
	moved.commands[0].origin+=Vector2(100,-100);moved.geometry.draw_rect.position+=Vector2(100,-100)
	var translation: Dictionary=subject.evaluate(moved.commands,moved.geometry,Callable(self,"_texture"),moved.head,moved.surface,Vector2(111.6,-88.4))
	_check(translation.witness and translation.point==Vector2(111.5,-88.5) and subject.raster_builds==2,"Integer world translation changes only final point; no affine raster rebuild")
	for change: String in ["source","hash","variant","rotation","scale","fractional_origin","destination","bad_head_region","source_type","shadow_policy"]:
		var changed: Dictionary=fixture.duplicate(true)
		match change:
			"source":changed.commands[0].path="res://tests/unknown.png"
			"hash":changed.geometry.source_sha256="b".repeat(64)
			"variant":changed.geometry.variant_id="foreign"
			"rotation":changed.commands[0].rotation=.1
			"scale":changed.commands[0].factor=1.1
			"fractional_origin":changed.commands[0].origin.x+=.25
			"destination":changed.commands[0].destination.size=Vector2(5,4)
			"bad_head_region":changed.head.head_region=Rect2(4,4,1,1)
			"source_type":changed.geometry.source=123
			"shadow_policy":changed.surface.shadow_policy="assume_all_world_visible"
		var copy: Dictionary=changed.duplicate(true)
		var result: Dictionary=subject.evaluate(changed.commands,changed.geometry,Callable(self,"_texture"),changed.head,changed.surface,Vector2(11.6,11.6))
		_check(not result.witness,"Refuse foreign source/transform/unsupported visibility:"+change)
		_check(changed==copy,"Refused inputs remain immutable:"+change)
	var shadow: Dictionary=fixture.duplicate(true)
	shadow.surface.shadow_policy="explicit_native_shadow_rects";shadow.surface.excluded_native_rects=[Rect2(0,0,1,1)]
	_check(not subject.evaluate(shadow.commands,shadow.geometry,Callable(self,"_texture"),shadow.head,shadow.surface,Vector2(11.6,11.6)).witness,"An explicitly authored source shadow cannot supply contact")
	var hidden: Dictionary=fixture.duplicate(true)
	hidden.commands.append({"kind":"body","path":"res://tests/fx_hands.png","source":Rect2(0,0,4,4),"destination":Rect2(10,10,4,4),"depth":20})
	_check(not subject.evaluate(hidden.commands,hidden.geometry,Callable(self,"_texture"),hidden.head,hidden.surface,Vector2(11.6,11.6)).witness,"Later opaque hands remove a hidden metal head")
	var transparent:=Image.create(4,4,false,Image.FORMAT_RGBA8)
	textures["res://tests/fx_head.png"]=transparent
	_check(not subject.evaluate(fixture.commands,fixture.geometry,Callable(self,"_texture"),fixture.head,fixture.surface,Vector2(11.6,11.6)).witness,"Transparent head pixels are never repaired by nearest-alpha search")
	_check(fixture==original,"Successful witnesses and caches do not mutate source commands/definitions")
	var after:=_hashes();_check(before==after,"Normal runtime/STILL/R8 sources remain literal")
	var report: Dictionary={"schema":"contact_fx_closed_pixels_pure_test01","is_gate":false,"passed":failures.is_empty(),"checks":checks,"failures":failures,"observations":rows,"cache":subject.cache_snapshot(),"sources_before":before,"sources_after":after,"scope":"Synthetic texture resolver; closed overlap/edge/vertex, one-pixel gap, explicit shadow mask and actor-hands occlusion only. No Game hit, optical or continuous range acceptance."}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("CONTACT FX PURE | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)

func _texture(path: String) -> Image:return textures.get(path) as Image

func _fixture() -> Dictionary:
	var metal:=Image.create(4,4,false,Image.FORMAT_RGBA8);metal.set_pixel(1,1,Color.RED)
	var stone:=Image.create(4,4,false,Image.FORMAT_RGBA8);stone.set_pixel(0,0,Color.GREEN)
	var hands:=Image.create(4,4,false,Image.FORMAT_RGBA8);hands.set_pixel(1,1,Color.WHITE)
	textures={"res://tests/fx_head.png":metal,"res://tests/fx_stone.png":stone,"res://tests/fx_hands.png":hands}
	var commands: Array=[{"kind":"equipment","path":"res://tests/fx_head.png","source":Rect2(0,0,4,4),"destination":Rect2(0,0,4,4),"origin":Vector2(10,10),"rotation":0.0,"factor":1.0,"depth":10}]
	var head: Dictionary={"source":"res://tests/fx_head.png","source_sha256":"a".repeat(64),"command_source":Rect2(0,0,4,4),"command_destination":Rect2(0,0,4,4),"rotation":0.0,"factor":1.0,"head_region":Rect2(1,1,1,1),"metal_rgba32":[0xff0000ff]}
	var surface: Dictionary={"source":"res://tests/fx_stone.png","source_sha256":"a".repeat(64),"variant_id":"synthetic_no_shadow","native_canvas":Vector2(4,4),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}
	var geometry: Dictionary={"valid":true,"source":surface.source,"source_sha256":surface.source_sha256,"variant_id":surface.variant_id,"draw_rect":Rect2(11,11,4,4)}
	return {"commands":commands,"head":head,"surface":surface,"geometry":geometry}

func _check(condition: bool,message: String) -> void:
	checks+=1
	if not condition:failures.append(message)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/review/contact_fx_witness.gd","res://tests/test_contact_fx_witness.gd","res://tests/review_main_contact_fx_witness.gd","res://scripts/main.gd","res://scripts/semantic_renderer.gd","res://scripts/review/authored_contact_pose.gd","res://scripts/review/cell_reach_r8.gd"]:result[path]=FileAccess.get_sha256(path)
	return result
