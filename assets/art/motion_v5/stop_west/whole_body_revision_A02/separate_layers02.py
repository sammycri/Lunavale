"""Export two authored groups as complementary native layers; no image writes."""
from copy import deepcopy
from pathlib import Path
import hashlib
import json

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not (HERE/'request02.json').exists()
before={p.name:sha(p) for p in HERE.glob('*01.json')}
request=json.loads((HERE/'request01.json').read_text(encoding='utf-8'))
assert sha(HERE/'request01.json')=='598bcc5da51da7ccf8d98107c74a1062ed32aa6e924aec7b385f39d84f4323d1'
recipe=json.loads(request['argv'][request['argv'].index('--recipe')+1])
manual=json.loads((HERE/'manual_recipe01.json').read_text(encoding='utf-8'))
scene=recipe['scene'];view=scene['views']['west-A']
original=view['nodes']['pose_A']['draw'][0]['pixels']
by_point={(x,y):color for x,y,color in original}
assert len(by_point)==len(original)
arm_authored=manual['native_command_groups']['near_arm']
arm_points={(x,y):rgba for x,y,rgba in arm_authored}
assert len(arm_points)==len(arm_authored)
for point,rgba in arm_points.items():
    assert point in by_point and scene['palette'][by_point[point]]==rgba
arm_pixels=[[x,y,by_point[x,y]] for x,y in sorted(arm_points)]
core_pixels=[[x,y,color] for (x,y),color in sorted(by_point.items()) if (x,y) not in arm_points]
core_map={(x,y):color for x,y,color in core_pixels}
arm_map={(x,y):color for x,y,color in arm_pixels}
assert not set(core_map)&set(arm_map)
assert {**core_map,**arm_map}==by_point
new_recipe=deepcopy(recipe)
new_scene=new_recipe['scene'];new_view=new_scene['views']['west-A']
new_scene['layers']=[{'id':'body_core','name':'Own pose A core and far body, including literal protected W0 complement'},
                     {'id':'near_arm','name':'Own complete curved near shoulder arm cuff palm, explicit authored group'}]
protected_node=deepcopy(view['nodes']['literal_protected'])
protected_node['layer']='body_core'
new_view['nodes']={
    'literal_protected':protected_node,
    'body_core':{'layer':'body_core','at':[0,0],'draw':[{'op':'pixels','pixels':core_pixels}]},
    'near_arm':{'layer':'near_arm','at':[0,0],'draw':[{'op':'pixels','pixels':arm_pixels}]}}
new_request=deepcopy(request)
new_request['argv'][new_request['argv'].index('--recipe')+1]=json.dumps(new_recipe,separators=(',',':'))
new_request['notes']='User asks for polished own Lunavale motion and PixelLab. Root authorizes ONLY poseA, maximum2 free native passes0AI/USD0. Request02 preserves every rendered pixel command from request01 but exports exactly two complementary layers body_core and near_arm. The near_arm set is the explicit hand-authored group in manual_recipe01, not classification by colour/bodybox. Its points are removed from core. Body_core first copies the literal2966protected source complement including five soles, then draws only allowed own core/head commands. New own curved shoulder/elbow/cuff/palm, two-plane chest/collar/strap and opening pelvis/boot planes; exact1130editable, sourceW0 eb11, canvas64/pivot32,60/registration0,1. No PNG locally painted, no opacity below58, no B/timing/W4/idle/dash/runtime/controller/publication.100ms transport static only, artistic review still required.'
for filename,value in [('recipe_authored02.json',new_recipe),('request02.json',new_request)]:
    (HERE/filename).write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
assert all(sha(HERE/name)==digest for name,digest in before.items())
receipt={'scope':'Native layer export correction only, prepared not executed. Same composition as request01.',
    'source_request01_sha256':sha(HERE/'request01.json'),
    'request02_sha256':sha(HERE/'request02.json'),'recipe02_sha256':sha(HERE/'recipe_authored02.json'),
    'layers':['body_core','near_arm'],'core_opaque_point_count':len(core_pixels),'near_arm_opaque_point_count':len(arm_pixels),
    'composite_opaque_point_count':len(original),'duplicate_core_arm_points':0,
    'composition_per_coordinate_palette_token_identical':True,
    'manual_membership_source':'manual_recipe01.json / native_command_groups.near_arm',
    'manual_membership_sha256':sha(HERE/'manual_recipe01.json'),
    'near_arm_explicit_native_group_xy':[list(p) for p in sorted(arm_points)],
    'classification_by_colour_alpha_bbox_or_geometry':False,
    'protected_copy_node_unchanged_except_target_layer':True,
    'sources_argument_byte_identical':new_request['argv'][-1]==request['argv'][-1],
    'earlier_JSON_inputs_before_after':before,'earlier_inputs_preserved':True,
    'new_PNGs':0,'service_operations':0,'engine_calls':0,'artistic_approval':False}
(HERE/'layer_export02_receipt.json').write_text(json.dumps(receipt,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({k:receipt[k] for k in ['request02_sha256','recipe02_sha256','core_opaque_point_count','near_arm_opaque_point_count','duplicate_core_arm_points','composition_per_coordinate_palette_token_identical','new_PNGs','service_operations']}))
