"""Compile manually authored native Workbench commands; never rasterize/save art locally.

Pillow only reads the protected own source and palette. These explicit drawing
decisions are rendered by PixelLab's native service, not by this compiler.
"""
from pathlib import Path
import base64
import hashlib
import json
from PIL import Image

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
assert not (HERE/'request01.json').exists(), 'Preserve prior prepared request.'
sha=lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
def save(name,value):
    path=HERE/name
    assert not path.exists(),path
    path.write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
def runs(points):
    out=[]
    for y in sorted({y for x,y in points}):
        xs=sorted(x for x,py in points if py==y)
        start=last=xs[0]
        for x in xs[1:]:
            if x>last+1:out.append([start,y,last,y]);start=x
            last=x
        out.append([start,y,last,y])
    return out

plan_path=ROOT/'assets/art/motion_v5/stop_west/whole_body_revision_plan02/drawing_contract02.json'
assert sha(plan_path)=='d3659b00a2131df1d93b3135de1dd6a83c5322fd69b5fedbe68cc3876df6794b'
plan=json.loads(plan_path.read_text(encoding='utf-8'))
source=ROOT/plan['source']['path']
assert sha(source)=='eb110ff7f3d6d0840431f346a0151c8b86b79611bfc185e017121462b081bc76'
source_image=Image.open(source).convert('RGBA')
allowed={(x,row['y']) for row in plan['inherited_mask']['allowed_scanlines'] for lo,hi in row['x_ranges_inclusive'] for x in range(lo,hi+1)}
protected={(x,y) for y in range(64) for x in range(64)}-allowed
assert len(allowed)==1130 and len(protected)==2966
assert all(source_image.getpixel((p['x'],p['y']))==tuple(p['RGBA']) for p in plan['literal_nearsole_patch'])
own_palette=set(source_image.get_flattened_data())

# Source metadata becomes literal copy commands; no bitmap edit occurs here.
base_commands={p:source_image.getpixel(p) for p in allowed if p[1]<25}
face_path=ROOT/'assets/art/motion_v5/stop_west/bridge_w0_revision01/manual_recipe.json'
face=json.loads(face_path.read_text(encoding='utf-8'))
head_decisions=[]
for group in face['groups'][:3]:
    for x,y,key in group['pixels']:
        assert (x,y) in allowed
        color=tuple(bytes.fromhex(face['palette'][key][1:]))
        assert color in own_palette
        base_commands[x,y]=color
        head_decisions.append({'xy':[x,y],'rgba':'#'+bytes(color).hex(),'own_cluster_reference':group['id']})

palette={
    'K':'#060303ff','s':'#fac891ff','l':'#fdb77dff','a':'#e37a40ff',
    'W':'#fcf9f4ff','w':'#f9ecd5ff','G':'#d5b363ff','g':'#b9994cff',
    'C':'#127076ff','c':'#0a5459ff','m':'#1c4949ff','d':'#06414eff',
    'e':'#143337ff','f':'#1b3e3eff','t':'#5a2e20ff','T':'#331b15ff',
    'h':'#3d1e17ff','p':'#3d1e17ff','P':'#6c3620ff','q':'#25110dff',
    'B':'#844424ff','v':'#7c3c20ff','u':'#8f4824ff','r':'#533623ff',
    'R':'#624127ff','F':'#7e572eff'}
assert all(tuple(bytes.fromhex(c[1:])) in own_palette for c in palette.values())

# Own pose A: open chest/collar at x25..32, curved upper arm and elbow on
# x32..40, receiving cuff at x32..36. The pelvis also opens to x25/26;
# the far boot turns its toe while the five source sole pins never move.
# Dots/underscores are not image operations; only native command syntax
# is emitted. No frame, idle, region or head bitmap is transformed/blitted.
core_rows=[
    [25,27,'KlsalhcK'],[26,26,'KlsalWcdK'],[27,26,'KWwlsWCCdeK'],
    [28,25,'KtWwGmCCCmdeK'],[29,25,'KtWwgmCCmdeK'],
    [30,25,'KtWwTmcCmdeK'],[31,25,'KttWtmCCmdeK'],
    [32,25,'KTtwTmcCmdeK'],[33,25,'KTtwmccmdeK'],
    [34,25,'KqTwcmmddeK'],[35,25,'KqtTcmdddeK'],
    [36,25,'KqtTmcdddK'],[37,25,'KqtTKmddK'],
    [38,25,'KttTKcdeK'],[39,25,'KtPtTtddK'],
    [40,25,'KtBPttddeK'],[41,25,'KttBPttqqK'],
    [42,25,'KtpPtttqK'],[43,25,'KppPtqpqK'],
    [44,25,'KppqqKRRrK'],[45,25,'KpppqKFRRrK'],
    [46,24,'KKpppKFRRrK'],[47,23,'KKpppKFRRrK'],
    [48,22,'KBPppKFRRrK'],[49,22,'KBvppKKFRrK'],
    [50,23,'KuvppKKRrpK'],[51,24,'KKqqKKRrppK'],
    [52,26,'KKPppppK'],[53,26,'KqPpqpK'],[54,25,'KKBPppqK'],
    [55,24,'KBBvPPpqK'],[56,24,'KvBvPppqK'],[57,25,'KPPppqKK'],
    [58,25,'KK_____KK']]
near_arm_rows=[
    [27,32,'emK'],[28,32,'mCdeK'],[29,32,'mCCmdeK'],
    [30,32,'mCCcmdK'],[31,33,'mCCcdeK'],[32,33,'mCCcmdeK'],
    [33,33,'emCCmdeK'],[34,33,'dmcCmdeK'],[35,33,'dmcCmdeK'],
    [36,33,'KmccdeK'],[37,33,'KmcdeK'],[38,33,'KcdeK'],
    [39,32,'KmcdK'],[40,32,'KcmdeK'],[41,32,'KGGgK'],
    [42,32,'KGwgK'],[43,32,'KllsK'],[44,32,'KlsaK'],
    [45,32,'KlaK'],[46,33,'KK']]

def native_commands(rows):
    commands={}
    for y,x0,row in rows:
        for dx,key in enumerate(row):
            xy=x0+dx,y
            if key=='_':
                assert xy in protected and source_image.getpixel(xy)==(6,3,3,255)
                continue
            assert xy in allowed,xy
            commands[xy]=tuple(bytes.fromhex(palette[key][1:]))
    return commands
core_commands=native_commands(core_rows)
arm_commands=native_commands(near_arm_rows)
all_commands={**base_commands,**core_commands,**arm_commands}
# Native exports only two layers: protected source complement + authored
# allowed body. Core/near-arm command groups stay separate in the recipe
# audit, but do not create a third layer contrary to root's transport request.
assert all(p in allowed for p in all_commands)
assert all(y<=58 for (x,y),c in all_commands.items() if c[3])
colors={c for c in all_commands.values() if c[3]}
names={c:'c_'+bytes(c).hex()[:6] for c in colors}
native_pixels=[[x,y,names[c]] for (x,y),c in sorted(all_commands.items()) if c[3]]
delta=[]
for p in sorted(allowed):
    after=all_commands.get(p,(0,0,0,0))
    if after!=source_image.getpixel(p):
        delta.append({'xy':list(p),'before':'#'+bytes(source_image.getpixel(p)).hex(),'after':'#'+bytes(after).hex()})
assert delta
scene={'palette':{name:'#'+bytes(c).hex() for c,name in names.items()},
    'layers':[{'id':'protected','name':'Literal W0 protected2966 and five ground sole pixels'},
              {'id':'authored','name':'Pose A own opening chest shoulder curved arm pelvis inside1130'}],
    'views':{'west-A':{'selections':{'protected':{'regions':runs(protected)},'editable':{'regions':runs(allowed)}},
        'nodes':{'literal_protected':{'layer':'protected','at':[0,0],'draw':[{'op':'copy','part':'protected','method':'nearest'}]},
                 'pose_A':{'layer':'authored','at':[0,0],'draw':[{'op':'pixels','pixels':native_pixels}]}}}}}
recipe={'job':{'canvas':[64,64],'frame_count':1,'durations_ms':[100],
    'views':[{'id':'west-A','offset':[0,0]}],'source_bookends_exact':False,
    'body_palette_exact':True,'require_clear_border':True,'overview_scale':6},'scene':scene}
manual={'scope':'ONLY poseA; concrete own body turn. No poseB, timing, controller or approval.',
    'source_path':source.relative_to(ROOT).as_posix(),'source_sha256':sha(source),
    'plan_path':plan_path.relative_to(ROOT).as_posix(),'plan_sha256':sha(plan_path),
    'own_face_cluster_reference':face_path.relative_to(ROOT).as_posix(),'own_face_cluster_sha256':sha(face_path),
    'head_decisions':head_decisions,'palette':palette,'core_rows_y_x0_symbols':core_rows,
    'near_arm_rows_y_x0_symbols':near_arm_rows,'near_arm_overlays_core_explicitly':True,
    'native_command_groups':{'body_core':[[x,y,'#'+bytes(c).hex()] for (x,y),c in sorted(core_commands.items())],
                             'near_arm':[[x,y,'#'+bytes(c).hex()] for (x,y),c in sorted(arm_commands.items())]},
    'source_delta_if_native_commands_render_literally':delta,'planned_changed_pixels':len(delta),
    'allowed_count':1130,'protected_count':2966,'literal_soles':plan['literal_nearsole_patch'],
    'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,1],'scale_height':56,
    'transport_duration_ms_not_clip_duration':100,
    'intent':'Chest opens left into collar/undershirt/leather/teal planes; shoulder dome grows on the right with a visibly curved sleeve from x32 to40 and back to cuff32..36; pelvis/front thigh planes open with toe rotation and all five sole pins literal.',
    'legitimate_limits':['This has not been rendered or visually approved. Row/point integrity does not approve anatomy.',
        'Manual whole-body pixel clusters may still look stiff, too broad at the upper arm, or alter body density. Reject if observed.',
        'Head cluster reference is own earlier authored data only; it is not a new face/body motion acceptance.',
        'Five sole pins constrain drawing but do not prove3D weight, physical contact or future run-stop continuity.'],
    'no_PNG_locally_written':True,'no_service_call_performed':True,'AI_included':0,'USD':0}
request={'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),
    '--sources',json.dumps({'west-A':'data:image/png;base64,'+base64.b64encode(source.read_bytes()).decode()},separators=(',',':'))],
    'mode':'low','notes':'User requests polished own Lunavale motion and PixelLab. Root authorizes ONLY W0 whole-body bridge poseA in plan02, max2 FREE native passes0AI/USD0. These are explicit own authored pixel decisions, not AI prompt generation: chest two planes with oblique collar/strap, curved shoulder/elbow/cuff/palm chain, opening pelvis/boot planes. Exact1130editable and2966protectedRGBA including five sole pixels; sourceW0 eb11, canvas64/pivot32,60/registration0,1 unchanged, no opacity below58. Two layers protected/authored as previous executed native template. No bitmap transform, mirror, source fitting, idle/dash change, poseB, timing, W4, runtime or controller.100ms is static transport only. Needs native image review; never treat planned delta counts as art approval.'}
save('manual_recipe01.json',manual)
save('recipe_authored01.json',recipe)
save('request01.json',request)
inputs=[source,plan_path,face_path,ROOT/'assets/art/motion_v3/hero/idle/left/00.png',
    ROOT/'assets/art/motion_v5/stop_west/whole_body_bridge_pilot01/candidate_original.png',
    ROOT/'assets/art/motion_v5/stop_west/whole_body_bridge_pilot01/executed_request01.json']
save('source_preflight01.json',{'scope':'Only command preparation, not native rendering or visual approval.',
    'inputs_before_after':[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in inputs],
    'allowed_count':1130,'protected_count':2966,'sole_pins':5,'all_authored_points_in_mask':True,
    'planned_changed_pixels':len(delta),'native_opaque_commands':len(native_pixels),
    'request_sha256':sha(HERE/'request01.json'),'recipe_sha256':sha(HERE/'recipe_authored01.json'),
    'new_PNGs':0,'engine_calls':0,'service_operations':0})
save('ledger01.json',{'scope':'Root authorized ONLY poseA, max2 free native service passes, noB/timing/controller',
    'max_service_passes':2,'operations_used':0,'AI_included':0,'USD':0,
    'stage':'ready_for_root_native_execution; agent session lacks Workbench capability; global service remains available to root',
    'request_sha256':sha(HERE/'request01.json'),'artistic_approval':False,'publication':False})
print(json.dumps({'request_sha256':sha(HERE/'request01.json'),'recipe_sha256':sha(HERE/'recipe_authored01.json'),
    'planned_changes':len(delta),'allowed':1130,'protected':2966,'sole_pins':5,'native_opaque_commands':len(native_pixels),
    'layers':2,'PNG_written':False,'operations_used':0}))
