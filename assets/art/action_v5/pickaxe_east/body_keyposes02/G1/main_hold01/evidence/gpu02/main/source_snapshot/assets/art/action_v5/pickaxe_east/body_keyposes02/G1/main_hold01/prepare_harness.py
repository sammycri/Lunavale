"""Prepare an isolated G1 observer from the existing L protocol. No execution."""
from pathlib import Path
import difflib
import hashlib
import json

HERE=Path(__file__).resolve().parent
BASE=HERE.parents[1]
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
TEMPLATE=BASE/'late_preparation_main_hold01/capture.gd'
source=TEMPLATE.read_text(encoding='utf-8')
code=source.replace('body_keyposes02/late_preparation_main_hold01/','body_keyposes02/G1/main_hold01/').replace('body_keyposes02/late_preparation01/revision01/','body_keyposes02/G1/revision01/')
code=code.replace('SOURCE+"freeze_index.json"','SOURCE+"handoff_index.json"')
code=code.replace('L_static_context_','G1_static_context_').replace('L_inert_static_','G1_static_endpoint_')
code=code.replace('not an L physical path','not a new G1 physical path')
code=code.replace('E / L / ','E / G1 / ').replace('STATIC INERT SELECTOR phase=.30','STATIC ENDPOINT phase=.451')
code=code.replace('Real Main MiningVisual / native47 / no cadence, clock or contact proof','Real Main capture / canonical endpoint / no clock or contact proof')
start=code.index('func observe(name: String) -> void:')
end=code.index('\nfunc frame(name: String,index: int) -> void:',start)
observe='''func observe(name: String) -> void:
	if main.active_mining_visual==null:return
	var motion: Dictionary=main.motion_snapshot()
	var original: Dictionary=main.original_motion_snapshot.duplicate(true)
	var original_other:=original.duplicate(true);original_other.erase("phase")
	var selected_other:=motion.duplicate(true);selected_other.erase("phase")
	check(selected_other==original_other,"Static probe changes only phase of super.motion_snapshot")
	check(float(motion.phase)==.451,"Probe explicitly selects G1 .451, not timer/cadence")
	check(motion.equipment_kind=="pickaxe" and motion.direction=="right" and int(motion.equipment_tier)==0,"Nonphase motion fields remain the real Main action")
	var pose: Dictionary=main.semantic_action_pose("hero",FEET,Vector2.RIGHT,"pickaxe",.451,47,0,true)
	check(not pose.is_empty(),"Actual Main resolves G1 through committed MiningVisual")
	if pose.is_empty():return
	check(pose.get("source_mode")=="canonical_stroke","Selected endpoint uses canonical active transform")
	check(pose.sample.sockets.primary_hand==Vector2(28,40) and pose.sample.sockets.secondary_hand==Vector2(36,37) and pose.sample.sockets.secondary_active,"Only real measured G1 skin pixels certify the palms")
	check(pose.sample.registration_offset==Vector2.ZERO,"Literal E registration remains0,0")
	var expected: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(HERE+"fixture.json")).actors.hero.families.pickaxe.directions.right.frames[3]
	check(pose.sample.tool.origin==Vector2(expected.tool.origin[0],expected.tool.origin[1]),"Native origin is the one fixed bindZERO value, not a feet-dependent authoring adjustment")
	check(pose.sample.tool.origin!=pose.sample.sockets.primary_hand,"Canonical tool origin is not falsely promoted to the measured palm")
	check(pose.sample.tool.view_id=="canonical_east","G1 resolves the canonical split of the literal E PNG")
	var prepared:=Renderer.prepare(pose.sample,pose.equipment,FEET,47)
	check(prepared.valid,"Existing compositor accepts selected static G1")
	if not prepared.valid:return
	check(prepared.primary_error<=2 and prepared.secondary_error<=2,"Both actual palms satisfy the unchanged2px guard")
	var commands:=Renderer.resolve_commands(prepared.commands,Callable(main.art,"motion_texture"))
	check(commands.size()==prepared.commands.size(),"Native imported Texture2D sources resolve atomically")
	var depths: Array=[]
	for command: Dictionary in commands:
		depths.append(int(command.depth))
		if command.kind=="body" and int(command.depth)>0:check(command.path==SOURCE+"hands_front.png","Only the exact cuff/palm subset has foreground body depth")
	check(depths==[-10,-1,0,10,20],"Tail/core/arms/front-tool/palms preserve the authored hierarchy")
	var partition: Dictionary=main.semantic_mining_layers(motion)
	# Record native preview/world partition only; never inject a contact receipt.
	var resource_rows: Array=[]
	for resource: Dictionary in main.world.resources:
		var sort_y: float=main.ResourceGeometry.sort_position(resource).y
		check((sort_y>FEET.y)==(name=="ore_front"),"Actual resource sort plane matches context")
		resource_rows.append({"id":resource.id,"position":[float(resource.pos.x),float(resource.pos.y)],"sort_y":sort_y,"hp":resource.hp})
	rows.append({"key":"G1","context":name,"original_Main_motion_phase":main.original_motion_phase,"selected_static_phase":motion.phase,
		"original_motion_snapshot":original,"only_phase_replaced":selected_other==original_other,"source_mode":pose.source_mode,"hero":[float(FEET.x),float(FEET.y)],
		"canvas":pose.sample.canvas,"pivot":pose.sample.pivot,"registration":pose.sample.registration_offset,
		"primary_real":[28,40],"secondary_real":[36,37],"secondary_active":true,"primary_error":prepared.primary_error,"secondary_error":prepared.secondary_error,
		"view":pose.sample.tool.view_id,"fixed_native_tool_origin":[float(pose.sample.tool.origin.x),float(pose.sample.tool.origin.y)],"tool_rotation":pose.sample.tool.rotation,
		"visual_edge_diagnostic_only":[float(pose.visual_edge.x),float(pose.visual_edge.y)],"world_split":not partition.is_empty(),"commands":prepared.commands,
		"native_preview_from_Main":main.active_mining_contact.duplicate(true),"synthetic_contact_injected":false,"resources":resource_rows,
		"pending_kind":main.pending_tool_action.get("kind"),"sequence":main.work_sequence,"captured_stroke":main.active_mining_stroke.duplicate(true)})
'''
code=code[:start]+observe+code[end:]
code=code.replace('stills/L_','stills/G1_').replace('"key":"L"','"key":"G1"')
code=code.replace('L inert static .30 selector only through actual Main MiningVisual transaction/native compositor/world ordering. C1 repeated.39/.40 only for capture bridge. No clock, input, contact, transition, animation, interval or publication proof.',
                  'G1 canonical static .451 selector only through actual Main transaction/native compositor/world ordering. C1 sentinel0 and exact bridge.39/.40 are capture-only. No clock/input/contact/transition/animation/interval/cycle/publication proof.')
code=code.replace('%d L inert static checks','%d G1 canonical static checks')
code=code.replace('Prepared only: await runtime precision release before any Godot run','Prepared only: await static QA and coordination release before any Godot run')
marker='\tcheck(FileAccess.get_sha256("res://project.godot")'
idx=code.index(marker)
code=code[:idx]+'\tcheck(FileAccess.get_sha256(SOURCE+"handoff_index.json")=="9628b2efbf5f604bec56409ec8f95b2bcd396083fe0d604ed38d9a227c0a419f","Closed G1 source index remains literal")\n'+code[idx:]
# Explicitly verify native import support; one coordinated import happens BEFORE
# the future baseline, never inside this observer or as a raw-PNG cache fallback.
old='''		check(exists and texture!=null,"Native Texture2D source imports: "+path)
		if texture!=null:imports.append({"path":path,"native_resource":texture.resource_path,"size":texture.get_size()})'''
new='''		check(exists and texture!=null,"Native Texture2D source imports: "+path)
		var metadata:=path+".import"
		check(FileAccess.file_exists(metadata),"Native import metadata exists: "+path)
		var config:=ConfigFile.new()
		var imported_path:=""
		if FileAccess.file_exists(metadata) and config.load(metadata)==OK:imported_path=str(config.get_value("remap","path",""))
		check(not imported_path.is_empty() and FileAccess.file_exists(imported_path),"Native imported resource exists: "+path)
		if texture!=null:imports.append({"path":path,"native_resource":texture.resource_path,"size":texture.get_size(),"import_metadata":metadata,"import_metadata_sha256":FileAccess.get_sha256(metadata),"imported_resource":imported_path,"imported_resource_sha256":FileAccess.get_sha256(imported_path) if not imported_path.is_empty() else ""})'''
assert old in code
code=code.replace(old,new)
marker='\tvar unique: Dictionary={}\n'
assert marker in code
code=code.replace(marker,'''\tfor entry: Dictionary in imports:
		paths.append(str(entry.import_metadata));paths.append(str(entry.imported_resource))
'''+marker)
(HERE/'capture.gd').write_text(code,encoding='utf-8')
probe=(BASE/'late_preparation_main_hold01/probe_main.gd').read_text(encoding='utf-8')
probe=probe.replace('const HOLD_PHASE:=0.3','const HOLD_PHASE:=0.451')
probe=probe.replace('var original_motion_phase: float=NAN','var original_motion_phase: float=NAN\nvar original_motion_snapshot: Dictionary={}')
probe=probe.replace('var motion:=super.motion_snapshot()','var motion:=super.motion_snapshot()\n\toriginal_motion_snapshot=motion.duplicate(true)')
(HERE/'probe_main.gd').write_text(probe,encoding='utf-8')
(HERE/'harness_diff.patch').write_text(''.join(difflib.unified_diff(source.splitlines(True),code.splitlines(True),fromfile='existing_L_protocol_READ_ONLY',tofile='new_G1_capture_prepared')),encoding='utf-8')
report={'scope':'Harness text preparation only; GDScript not compiled, Godot/import/GPU not executed',
        'read_only_template':str(TEMPLATE.relative_to(ROOT)),'template_sha256':hashlib.sha256(TEMPLATE.read_bytes()).hexdigest(),
        'capture_sha256':hashlib.sha256((HERE/'capture.gd').read_bytes()).hexdigest(),'selected_phase':.451,'native_transaction':'begin_free_tool_action(3)',
        'only_motion_override':'phase','Godot_executed':False,'GPU_executed':False,'imports_executed':False}
(HERE/'prepared_harness_report.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report))
