"""Explicit Workbench scene authoring. No local raster source drawing/writes.

Each sleeve/cuff/palm and core is drawn as its own native pose. Head landmark
articulation is a declared authoring construction, not a runtime socket warp.
"""
from pathlib import Path
from copy import deepcopy
from hashlib import sha256
import json,math,base64
HERE=Path(__file__).resolve().parent;BASE=HERE.parent
if (HERE/'body_sequence/receipt.json').exists():raise RuntimeError('Existing ID: recover; never resubmit')
old_file=BASE/'cycle_pilot01/prepare_four_recipes.py'
ns={'__file__':str(old_file)}
exec(compile(old_file.read_text().split('entries=[]')[0],str(old_file),'exec'),ns)
core_ref=ns['core_ref'];palette=deepcopy(ns['palette']);arm=ns['arm'];unit=ns['unit']
f=47/56
plan=json.loads((HERE/'coverage_plan.json').read_text());rows=plan['selected']['rows']
proposal=json.loads((BASE/'static_01/view_proposal.json').read_text())['body_hypothesis_only']
hair=json.loads((BASE/'hair_identity_revision01/changes.json').read_text())[0]['pixels']
source=HERE.parents[4]/'assets/art/motion_v3/hero/idle/up/00.png'
def interp(t,controls):
    for (a,av),(b,bv) in zip(controls,controls[1:]):
        if t<=b:
            u=max(0,min(1,(t-a)/(b-a)));return av*(1-u)+bv*u
    return controls[-1][1]
def head_map(x,y,t):
    # Same crown/lock map follows gradual head lean. Top moves8native over
    # preparation; nape5native, which articulates the head rather than pasting
    # the unchanged neutral bitmap on an inclined neck. Body/feet never move.
    w=min(1,t/.08)
    xx=x-(1-w)*(8-3*max(0,min(1,(y-4)/24)))
    nod=interp(t,[(0,0),(.08,-1),(.16,-2),(.20,1),(.28945,0),(.35,1),(.45,0),(.5,1)])
    twist=interp(t,[(0,0),(.2,0),(.28945,1),(.35,0),(.5,0)]) if x>=40 else 0
    return [round(xx),round(y+nod+twist)]
def core_at(t):
    commands=deepcopy(core_ref);w=min(1,t/.08)
    for i,c in enumerate(commands):
        if i==0 or 9<=i<=14:continue # Literal legs, waist/belt/pouch support.
        if i<20:
            # Native shoulder/neck shapes follow torso lean, while waist stays.
            for field in ['points','pixels']:
                for p in c.get(field,[]):
                    p[0]=round(p[0]-(1-w)*6*max(0,min(1,(43-p[1])/16)))
        else:
            for field in ['points','pixels']:
                for p in c.get(field,[]):p[:2]=head_map(p[0],p[1],t)
    # Re-use the accepted protected lock decisions as authored draw pixels,
    # following head articulation. Clear only the five documented outer tufts.
    patch=[]
    for x,y,_old,new in hair:
        xx,yy=head_map(x,y+1,t) # accepted.08 coordinates are base-reference y-1
        patch.append([xx,yy,new])
    commands.append({'op':'pixels','pixels':patch})
    # Compression folds/collar advance with the arm rather than static idle.
    if t>=.16:
        commands.insert(8,ns['line']([[30,35],[32,35],[34,34]],'cloth_shadow'))
    return commands
new_rows=[r for r in rows if not r['original_milestone']]
ids=['north-body','north-base','north-arms','north-primary','north-secondary']
views={}
for name,parts in zip(ids,[['left','right','base'],['base'],['left','right'],['left'],['right']]):
    nodes={}
    if 'left' in parts:nodes['authored_primary']={'layer':'rear_left','draw':[]}
    if 'right' in parts:nodes['authored_secondary']={'layer':'rear_right','draw':[]}
    if 'base' in parts:nodes['acting_core']={'layer':'base','draw':[]}
    views[name]={'parts':{'legs':{'include':[[[0,44],[64,44],[64,64],[0,64]]]}},'nodes':nodes,'poses':{},'frames':[]}
contracts=[]
for frame,row in enumerate(new_rows):
    phase=row['pose_phase'];lean=row['torso_lean_world'];p,s=row['sockets_native'];chains={};draws=[]
    for side,wrist in [('left',p),('right',s)]:
        raw=proposal['shoulders_native_nominal_before_articulation'][side];shoulder=[raw[0]+lean/f,raw[1]]
        lengths=proposal['chain_lengths_reference_native'][side];upper=lengths['upper'];fore=lengths['forearm'];d=math.dist(shoulder,wrist)
        if not abs(upper-fore)<=d<=upper+fore:raise RuntimeError(('chain outside range',phase,side,d))
        along=(upper*upper-fore*fore+d*d)/(2*d);height=math.sqrt(max(0,upper*upper-along*along));v=unit(shoulder,wrist);branch=1 if side=='left' else -1
        elbow=[shoulder[0]+v[0]*along-branch*v[1]*height,shoulder[1]+v[1]*along+branch*v[0]*height]
        chains[side]={'shoulder':shoulder,'elbow':elbow,'wrist':wrist,'upper_margin':upper+fore-d,'lower_margin':d-abs(upper-fore)}
        draws.append(arm(shoulder,elbow,wrist,free=(side=='right' and phase<.2)))
    core=core_at(phase)
    for name,parts in zip(ids,[['left','right','base'],['base'],['left','right'],['left'],['right']]):
        pose={}
        if 'left' in parts:pose['authored_primary']={'draw':draws[0]}
        if 'right' in parts:pose['authored_secondary']={'draw':draws[1]}
        if 'base' in parts:pose['acting_core']={'draw':core}
        views[name]['poses'][row['id']]=pose;views[name]['frames'].append(row['id'])
    contracts.append({**row,'service_frame_index':frame,'primary_native':p,'secondary_native':s,'chains_hypothesis_not_anatomy':chains,'head_body_acting':'Native core shape draw with gradual torso/head lean and shared crown/strand map; lift/nod/fold. No whole bitmap translation, no runtime body/socket interpolation.','protected_lower_y':[44,63]})
jobviews=[{'id':name,'offset':[0,0],**({'protected_regions':[{'name':'fixed_lower','region':[0,44,63,63],'mode':'exact'}]} if name in ids[:2] else {})} for name in ids]
recipe={'job':{'canvas':[64,64],'frame_count':len(new_rows),'columns':8,'durations_ms':[100]*len(new_rows),'views':jobviews,'source_bookends_exact':False,'body_palette_exact':True,'require_clear_border':True,'overview_scale':4},
    'scene':{'version':1,'template':'layered-drawing-v1','palette':palette,'layers':[{'id':'rear_left','name':'Body - real primary sleeve cuff and palm'},{'id':'rear_right','name':'Body - real free reaching or grasped secondary arm'},{'id':'base','name':'Body - acted north core and fixed lower body'}],'views':views}}
out=HERE/'body_sequence';out.mkdir(parents=True,exist_ok=True)
ref='data:image/png;base64,'+base64.b64encode(source.read_bytes()).decode()
(out/'recipe.json').write_text(json.dumps(recipe,separators=(',',':'))+'\n')
(out/'sources.json').write_text(json.dumps({name:ref for name in ids})+'\n')
(out/'contracts.json').write_text(json.dumps({'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,2],'scale_height':56,'total_clip_poses':len(rows),'new_source_poses':len(new_rows),'source_idle_sha256':sha256(source.read_bytes()).hexdigest(),'rows':contracts},indent=2)+'\n')
(out/'request.json').write_text(json.dumps({'tool':'PixelLab Workbench free exact multi-frame drawing','recipe':'recipe.json','sources':'sources.json','new_body_cells':len(new_rows),'total_clip_cells':len(rows),'cost':{'included':0,'usd':0},'service_preview_clock':'100ms percell ONLY for review, NOT runtime; runtimeexplicitphase windows fromcoverageplan andMain.visual_time.','shared_debit':'Sretry846->845 belongs coordination, notN','status':'prepared_not_sent'},indent=2)+'\n')
print(json.dumps({'new_cells':len(new_rows),'total_clip_poses':len(rows),'recipe_bytes':(out/'recipe.json').stat().st_size,'new_pngs':0,'jobs':0}))
