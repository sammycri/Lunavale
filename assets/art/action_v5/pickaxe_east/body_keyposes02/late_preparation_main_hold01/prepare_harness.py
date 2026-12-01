"""Adapt the frozen N observer into a separate E preparation-only harness.

This script writes only this directory. It never starts Godot or hashes runtime
as a capture baseline. The N reference is read, not changed.
"""
from pathlib import Path
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
reference=ROOT/'assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry_main_hold01/capture.gd'
text=reference.read_text(encoding='utf-8')
text=text.replace('res://assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry_main_hold01/',
                  'res://assets/art/action_v5/pickaxe_east/body_keyposes02/late_preparation_main_hold01/')
text=text.replace('res://assets/art/action_v5/pickaxe_north/projection_keyposes04/canonical_entry01/',
                  'res://assets/art/action_v5/pickaxe_east/body_keyposes02/late_preparation01/revision01/')
text=text.replace('res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd',
                  'res://assets/art/action_v5/pickaxe_east/body_keyposes02/trajectory_proposal02/profile.gd')
text=text.replace('HERE+"endpoint_probe.gd",','HERE+"prepare_harness.py",')
text=text.replace('Profile.DATA','Profile.FIXTURE')
text=text.replace('"D_static_context_"+name','"L_static_context_"+name')
text=text.replace('FEET+Vector2(0,6 if name=="ore_front" else -8)','FEET+Vector2(20,6 if name=="ore_front" else -8)')
text=text.replace('main.facing=Vector2.UP','main.facing=Vector2.RIGHT')
text=text.replace('committed.heading==Vector2.UP','committed.heading==Vector2.RIGHT')
text=text.replace('res://assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png',
                  'res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png')
text=text.replace('Tier0 retains the literal north tool','Tier0 retains the literal east tool')
text=text.replace('Profile.profile().directions["6"].keys','Profile.profile().directions["0"].keys')
text=text.replace('N03 physical keys are literal, not a new D trajectory','E proposal02 physical keys are literal, not an L physical path')
text=text.replace('diagnostic.text="N / D / "+name+" / STATIC ENDPOINT phase=.20\\nMain transactional capture / native47 / no clock or contact proof"',
                  'diagnostic.text="E / L / "+name+" / STATIC INERT SELECTOR phase=.30\\nReal Main MiningVisual / native47 / no cadence, clock or contact proof"')
observe='''func observe(name: String) -> void:
	if main.active_mining_visual==null:return
	var motion: Dictionary=main.motion_snapshot()
	check(float(motion.phase)==.3,"Probe explicitly selects inert L .30, not a timer/cadence")
	check(motion.equipment_kind=="pickaxe" and motion.direction=="right" and int(motion.equipment_tier)==0,"Nonphase motion fields remain the actual Main action")
	var pose: Dictionary=main.semantic_action_pose("hero",FEET,Vector2.RIGHT,"pickaxe",.3,47,0,true)
	check(not pose.is_empty(),"Actual Main resolves L through its committed MiningVisual")
	if pose.is_empty():return
	check(pose.get("source_mode")=="authored_preparation","L remains authored inert preparation, not canonical active transform")
	check(pose.sample.sockets.primary_hand==Vector2(37,34),"Primary remains actual palm37,34")
	check(pose.sample.sockets.secondary_hand==Vector2(45,35) and not pose.sample.sockets.secondary_active,"Actual free palm45,35 stays inactive, never S=P or the geometric grip")
	check(pose.sample.registration_offset==Vector2.ZERO,"Literal E registration remains0,0")
	check(pose.sample.tool.origin==Vector2(37,34) and pose.sample.tool.rotation==deg_to_rad(60),"Authored origin/angle are fixed, not bound to a mineral")
	check(pose.sample.tool.view_id=="l_inert_east","L resolves the separate complete E tool view")
	var prepared:=Renderer.prepare(pose.sample,pose.equipment,FEET,47)
	check(prepared.valid,"Existing compositor accepts the prepared static L")
	if not prepared.valid:return
	check(prepared.primary_error<=2,"Primary actual palm satisfies existing tolerance")
	var geometric_secondary: Vector2=Vector2(37,34)+(Vector2(14,24)-Vector2(14,32)).rotated(deg_to_rad(60))
	check(geometric_secondary.distance_to(Vector2(45,35))>2,"Free palm is deliberately distinct from the geometric secondary grip")
	var ground_radius: float=(Vector2(prepared.working_edge)-FEET+Vector2(0,12)).length()
	check(ground_radius>25,"Authored L edge is outside active range by intent; inert only")
	var commands:=Renderer.resolve_commands(prepared.commands,Callable(main.art,"motion_texture"))
	check(commands.size()==prepared.commands.size(),"All native Texture2D sources resolve atomically")
	for command: Dictionary in commands:
		if command.kind=="body" and int(command.depth)>0:
			check(command.path==SOURCE+"primary_front.png","Only the exact primary cuff/palm subset has foreground body depth; no whole arm promotion")
	var partition: Dictionary=main.semantic_mining_layers(motion)
	# Do not inject a target/contact plane to manufacture a foreground split.
	# Real begin_free_tool_action computes preview; record the native result.
	var resource_rows: Array=[]
	for resource: Dictionary in main.world.resources:
		var sort_y: float=main.ResourceGeometry.sort_position(resource).y
		check((sort_y>FEET.y)==(name=="ore_front"),"Actual resource sort plane matches the declared context")
		resource_rows.append({"id":resource.id,"position":resource.pos,"sort_y":sort_y,"hp":resource.hp})
	rows.append({"key":"L","context":name,"original_Main_motion_phase":main.original_motion_phase,"selected_static_phase":motion.phase,
		"source_mode":pose.source_mode,"hero":FEET,"canvas":pose.sample.canvas,"pivot":pose.sample.pivot,"registration":pose.sample.registration_offset,
		"primary_real":pose.sample.sockets.primary_hand,"free_palm_real":pose.sample.sockets.secondary_hand,"secondary_active":false,
		"primary_error":prepared.primary_error,"inactive_secondary_error_not_grip":prepared.secondary_error,"geometric_secondary_native":geometric_secondary,
		"view":pose.sample.tool.view_id,"fixed_authored_origin":pose.sample.tool.origin,"fixed_authored_rotation":pose.sample.tool.rotation,
		"visual_edge_diagnostic_only":pose.visual_edge,"authored_ground_radius":ground_radius,"world_split":not partition.is_empty(),"commands":prepared.commands,
		"native_preview_from_Main":main.active_mining_contact.duplicate(true),"synthetic_contact_injected":false,
		"resources":resource_rows,"pending_kind":main.pending_tool_action.get("kind"),"sequence":main.work_sequence,"captured_stroke":main.active_mining_stroke.duplicate(true)})

'''
start=text.index('func observe(name: String) -> void:')
end=text.index('func frame(name: String,index: int) -> void:')
text=text[:start]+observe+text[end:]
text=text.replace('"stills/D_"','"stills/L_"').replace('"key":"D"','"key":"L"')
text=text.replace('"D endpoint .2 only through actual Main transactional capture, native compositor/world ordering. Probe changes only phase of super.motion_snapshot. No elapsed-clock, transition, input, contact, complete cycle or publication approval."',
                  '"L inert static .30 selector only through actual Main MiningVisual transaction/native compositor/world ordering. C1 repeated.39/.40 only for capture bridge. No clock, input, contact, transition, animation, interval or publication proof."')
text=text.replace('%d D endpoint checks;','%d L inert static checks;')
text=text.replace('D_endpoint_static_%d_%d','L_inert_static_%d_%d')
guard='''	if not "--coordination-released" in OS.get_cmdline_user_args():
		push_error("Prepared only: await runtime precision release before any Godot run");quit(1);return
'''
text=text.replace('func _run() -> void:\n','func _run() -> void:\n'+guard)
(HERE/'capture.gd').write_text(text,encoding='utf-8')
print('Prepared capture.gd only. No Godot/GPU or runtime baseline executed; N reference untouched.')
