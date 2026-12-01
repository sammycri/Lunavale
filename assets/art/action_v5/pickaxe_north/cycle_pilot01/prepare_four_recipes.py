"""Author the four permitted scene recipes. Server draws; no local pixel painting."""
from pathlib import Path
from PIL import Image
from copy import deepcopy
import json,math,hashlib,base64,shutil

HERE=Path(__file__).resolve().parent;BASE=HERE.parent;ROOT=HERE.parents[4]
source=ROOT/'assets/art/motion_v3/hero/idle/up/00.png'
old=json.loads((BASE/'contact_phase045/recipe.json').read_text(encoding='utf-8'))
palette=old['scene']['palette']
core_ref=old['scene']['views']['north-base']['nodes']['leaning_core']['draw']
anchors=json.loads((HERE/'four_art_anchors.json').read_text(encoding='utf-8'))['poses']
proposal=json.loads((BASE/'static_01/view_proposal.json').read_text(encoding='utf-8'))['body_hypothesis_only']
f=47/56
def poly(points,color):return {'op':'polygon','points':[[round(x),round(y)] for x,y in points],'color':color}
def line(points,color):return {'op':'path','points':[[round(x),round(y)] for x,y in points],'color':color,'stroke_width':1}
def pixels(points,color):return {'op':'pixels','pixels':[[round(x),round(y),color] for x,y in points]}
def vec(a,b):return [b[k]-a[k] for k in(0,1)]
def unit(a,b):
    v=vec(a,b);length=math.hypot(*v)
    return [v[0]/length,v[1]/length]
def at(a,b,t):return [a[k]*(1-t)+b[k]*t for k in(0,1)]
def off(p,n,w):return [p[k]+n[k]*w for k in(0,1)]
def band(a,b,wa,wb,color):
    u=unit(a,b);n=[-u[1],u[0]]
    return poly([off(a,n,wa),off(b,n,wb),off(b,n,-wb),off(a,n,-wa)],color)

def arm(shoulder,elbow,wrist,free=False):
    upper=unit(shoulder,elbow);fore=unit(elbow,wrist)
    nu=[-upper[1],upper[0]];nf=[-fore[1],fore[0]]
    cuff=off(wrist,fore,-2.7)
    commands=[band(shoulder,elbow,2.2,2.3,'ink_cloth'),
        band(off(shoulder,upper,.5),elbow,1.25,1.35,'cloth_mid'),
        poly([off(elbow,nu,2),off(elbow,upper,2),off(elbow,nu,-2),off(elbow,upper,-2)],'ink_cloth'),
        band(elbow,cuff,2.2,1.8,'ink_cloth'),
        band(off(elbow,fore,.7),cuff,1.3,1.1,'cloth_blue'),
        line([off(shoulder,nu,-.6),off(elbow,nu,-.6)],'cloth_light'),
        line([off(elbow,nf,-.6),off(cuff,nf,-.6)],'cloth'),
        band(off(cuff,fore,-.6),off(wrist,fore,-1.1),2.,1.7,'cuff_dark'),
        band(cuff,off(wrist,fore,-1.3),1.2,1.2,'cuff'),
        line([off(cuff,nf,-1.2),off(off(wrist,fore,-1.3),nf,-1.2)],'cuff_light')]
    x,y=map(math.floor,wrist)
    # Actual clenched/resting palm volume with knuckles and thumb, not socket dots.
    commands += [poly([[x-1,y-2],[x+1,y-2],[x+2,y-1],[x+2,y+2],[x,y+3],[x-2,y+1],[x-2,y-1]],'hair_shadow'),
        poly([[x-1,y-1],[x+1,y-1],[x+1,y+1],[x,y+2],[x-1,y+1]],'skin_shadow'),
        poly([[x,y-1],[x+1,y],[x+1,y+1],[x,y+2],[x-1,y+1],[x-1,y]],'skin'),
        pixels([[x,y],[x+1,y],[x,y+1],[x+1,y+1]],'skin_light'),
        pixels([[x+1,y-1]],'skin_high'),line([[x-1,y+1],[x,y+2]],'skin_dark')]
    if free:
        commands += [pixels([[x-1,y-1]],'skin'),line([[x+2,y],[x+2,y+1]],'skin_shadow')]
    return commands

def neutral_core():
    return [{'op':'copy','part':'legs','region':[0,44,63,63]},
        poly([[23,27],[28,25],[36,25],[40,27],[42,31],[40,36],[39,40],[39,43],[23,43],[22,38],[22,33]],'ink'),
        poly([[24,28],[29,27],[36,27],[39,29],[40,32],[38,37],[37,41],[24,42],[24,37],[23,33]],'cloth_deep'),
        poly([[25,29],[30,28],[35,28],[37,30],[38,33],[36,38],[33,40],[25,40],[25,35]],'cloth'),
        poly([[26,29],[29,29],[30,32],[28,36],[25,38],[24,35]],'cloth_light'),
        poly([[36,29],[39,31],[39,34],[37,39],[34,41],[33,39],[35,35]],'cloth_mid'),
        line([[26,31],[25,34],[25,36]],'cloth_blue'),
        poly([[23,40],[31,41],[39,40],[40,42],[38,43],[23,43]],'cuff_dark'),line([[25,41],[31,42],[38,41]],'cuff'),pixels([[28,41],[29,41],[36,41]],'cuff_light'),
        poly([[18,39],[22,38],[26,40],[26,43],[18,43]],'leather_deep'),poly([[19,40],[22,39],[25,41],[24,43],[19,43]],'leather'),line([[20,40],[22,40],[24,41]],'leather_light'),
        poly([[37,26],[41,28],[37,33],[33,37],[28,42],[25,40],[29,35],[34,30]],'leather_shadow'),
        poly([[37,27],[39,28],[35,33],[31,37],[27,40],[26,39],[30,34],[34,30]],'leather'),line([[37,28],[34,32],[29,37]],'leather_light'),
        poly([[27,25],[34,25],[38,28],[36,31],[29,31],[25,29]],'cloth_deep'),line([[28,28],[32,29],[35,28]],'cloth_mid'),
        {'op':'copy','part':'head','region':[0,0,63,27]}]

def posed_core(phase):
    core=deepcopy(core_ref)
    # Only head/ears are articulated within the newly drawn core. No actor,
    # lower body, whole bitmap, pivot or registration transform occurs.
    for command in core[20:]:
        for p in command.get('points',[]):
            if phase==.08:p[1]-=1
            elif phase==.20:p[1]+=1
            elif phase==.28945:p[1]+=1 if p[0]>=40 else 0
        for p in command.get('pixels',[]):
            if phase==.08:p[1]-=1
            elif phase==.20:p[1]+=1
            elif phase==.28945:p[1]+=1 if p[0]>=40 else 0
    if phase==.08:
        core[18]=poly([[33,24],[40,24],[44,27],[42,31],[35,32],[30,29]],'cloth_deep')
        core[19]=line([[33,28],[37,29],[41,28]],'cloth_mid')
        core.insert(8,line([[30,32],[32,33],[34,33]],'cloth_blue'))
    elif phase==.20:
        core[4]=poly([[30,29],[34,29],[37,31],[34,35],[28,39],[26,39],[28,34]],'cloth_light')
        core[19]=line([[33,30],[37,31],[41,30]],'cloth_mid')
        core.insert(8,line([[30,35],[32,35],[34,34]],'cloth_shadow'))
    elif phase==.28945:
        core[3]=poly([[29,29],[35,28],[41,29],[43,32],[41,35],[37,40],[25,40],[27,35]],'cloth')
        core[19]=line([[33,29],[37,31],[41,30]],'cloth_mid')
        core.insert(8,line([[29,34],[31,33],[34,34]],'cloth_shadow'))
    return core

entries=[]
for spec in anchors:
    phase=spec['phase'];label={0.0:'phase000',.08:'phase008',.20:'phase020',.28945:'phase028945'}[phase]
    folder=HERE/'poses'/label;folder.mkdir(parents=True,exist_ok=True)
    if (folder/'receipt.json').exists():raise RuntimeError('Existing receipt: do not regenerate '+label)
    shutil.copyfile(source,folder/'source_idle.png')
    lean=min(5,5*phase/.08)
    p=spec['primary_native'];shaft=spec['secondary_shaft_native']
    u=max(0,min(1,(phase-.02)/.14));w=u*u*(3-2*u)
    rest=[44+lean/f,40]
    s=[rest[k]*(1-w)+shaft[k]*w for k in(0,1)]
    s[0]+=6*16*u*u*(1-u)*(1-u)
    chains={};draws=[]
    for side,wrist in [('left',p),('right',s)]:
        sh=proposal['shoulders_native_nominal_before_articulation'][side];shoulder=[sh[0]+lean/f,sh[1]]
        lengths=proposal['chain_lengths_reference_native'][side];upper=lengths['upper'];fore=lengths['forearm'];d=math.dist(shoulder,wrist)
        assert abs(upper-fore)<=d<=upper+fore
        along=(upper*upper-fore*fore+d*d)/(2*d);height=math.sqrt(max(0,upper*upper-along*along));v=unit(shoulder,wrist);branch=1 if side=='left' else -1
        elbow=[shoulder[0]+v[0]*along-branch*v[1]*height,shoulder[1]+v[1]*along+branch*v[0]*height]
        chains[side]={'shoulder_hypothesis':shoulder,'elbow_hypothesis':elbow,'wrist_actual_draw_target':wrist,'chain_upper_margin':upper+fore-d,'chain_lower_margin':d-abs(upper-fore)}
        draws.append(arm(shoulder,elbow,wrist,free=(side=='right' and phase<.2)))
    core=neutral_core() if phase==0 else posed_core(phase)
    ids=[label+'-body',label+'-base',label+'-arms',label+'-primary',label+'-secondary']
    views={}
    for name,parts in zip(ids,[['left','right','base'],['base'],['left','right'],['left'],['right']]):
        nodes={}
        if 'left' in parts:nodes['authored_primary']={'layer':'rear_left','draw':draws[0]}
        if 'right' in parts:nodes['authored_secondary']={'layer':'rear_right','draw':draws[1]}
        if 'base' in parts:nodes['acting_core']={'layer':'base','draw':core}
        views[name]={'parts':{'legs':{'include':[[[0,44],[64,44],[64,64],[0,64]]]},'head':{'include':[[[0,0],[64,0],[64,28],[0,28]]]}},'nodes':nodes}
    jobviews=[]
    for i,name in enumerate(ids):
        row={'id':name,'offset':[0,0]}
        if i<2:row['protected_regions']=[{'name':'literal_lower_body','region':[0,44,63,63],'mode':'exact'}]
        jobviews.append(row)
    recipe={'job':{'canvas':[64,64],'frame_count':1,'durations_ms':[100],'views':jobviews,'source_bookends_exact':False,'body_palette_exact':True,'require_clear_border':True,'overview_scale':8},'scene':{'version':1,'template':'layered-drawing-v1','palette':palette,'layers':[{'id':'rear_left','name':'Body - real primary sleeve cuff and palm'},{'id':'rear_right','name':'Body - real free reaching or grasped secondary arm'},{'id':'base','name':'Body - acted north core and fixed lower body'}],'views':views}}
    ref='data:image/png;base64,'+base64.b64encode(source.read_bytes()).decode()
    sources={name:ref for name in ids}
    (folder/'recipe.json').write_text(json.dumps(recipe,indent=2)+'\n',encoding='utf-8')
    (folder/'sources.json').write_text(json.dumps(sources)+'\n',encoding='utf-8')
    contract={'phase':phase,'source_original_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,2],'primary_native':p,'secondary_native':s,'secondary_active':phase>=.20,'secondary_shaft_native':shaft,'tool_rotation':spec['rotation'],'tip':spec['tip'],'drawn_torso_lean_world':lean,'chains_hypothesis_not_anatomy':chains,'source_body_top':'Neutral copies literal original head with newly drawn straight torso; othercores reconstruct N45 head/neck/torso with distinct preparation/effort/nod, never wholebody translation.','protected_lower_body_y':[44,63],'rigid_tool_unchanged':True,'scope':'One of four authorized static milestones only, no cycle/timing/pose interval coverage/gesture approval.','cost':{'included':0,'usd':0}}
    (folder/'contract.json').write_text(json.dumps(contract,indent=2)+'\n',encoding='utf-8')
    (folder/'request.json').write_text(json.dumps({'tool':'PixelLab Workbench free exact draw','recipe':'recipe.json','sources':'sources.json','phase':phase,'included':0,'usd':0,'status':'prepared_not_sent'},indent=2)+'\n',encoding='utf-8')
    entries.append({'phase':phase,'path':label,'status':'prepared_not_sent','included':0,'usd':0,'drawing_id':None})
(HERE/'poses/ledger.json').write_text(json.dumps({'scope':'Only four authorized milestone drawings, not51/cycle/otherdirections.','included_charged':0,'usd_spent':0,'entries':entries},indent=2)+'\n',encoding='utf-8')
print(json.dumps({'prepared':len(entries),'new_pixel_images':0,'jobs_submitted':0,'phases':[e['phase'] for e in entries]}))
