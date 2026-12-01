"""Engineering proposal only: anatomy/masks and literal references, no game pixels."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import base64, hashlib, json, math

HERE = Path(__file__).resolve().parent
BASE = HERE.parent
ROOT = HERE.parents[5]
f = 47/56
HERE.mkdir(exist_ok=True)
refs = HERE / 'literal_references'; refs.mkdir(exist_ok=True)
sources = {
    'idle_north.png': ROOT / 'assets/art/motion_v3/hero/idle/up/00.png',
    'tool_long.png': BASE / 'long/source_original.png',
    'tool_middle.png': BASE / 'middle/source_original.png',
    'tool_short.png': BASE.parent / 'static_01/pickaxe_starter_north.png',
}
files = []
for name, source in sources.items():
    data = source.read_bytes(); (refs/name).write_bytes(data)
    files.append({'name': name, 'source': str(source.relative_to(ROOT)).replace('\\','/'),
                  'sha256': hashlib.sha256(data).hexdigest(), 'canvas': list(Image.open(source).size)})

upper = {'R': 8.06225774829855, 'L': 7.0178344238090995}
fore = {'R': 7.290424921144606, 'L': 8.84956141986211}
def elbows(shoulder, wrist, side):
    a, b = upper[side], fore[side]
    d = math.dist(shoulder, wrist)
    assert abs(a-b) <= d <= a+b
    u = [(wrist[i]-shoulder[i])/d for i in range(2)]
    k = (a*a-b*b+d*d)/(2*d); h = math.sqrt(max(0,a*a-k*k))
    pts = [[shoulder[0]+u[0]*k-sign*u[1]*h,
            shoulder[1]+u[1]*k+sign*u[0]*h] for sign in [-1,1]]
    return pts, {'extension_margin_native': a+b-d, 'fold_margin_native': d-abs(a-b),
                  'upper': a, 'fore': b, 'scope': 'Endpoint hypothesis only, not source anatomy/continuity.'}

def rotate(v, angle):
    r=math.radians(angle);return [v[0]*math.cos(r)-v[1]*math.sin(r),v[0]*math.sin(r)+v[1]*math.cos(r)]
def tool_at(p, primary, secondary, edge, angle):
    sec=rotate([secondary[i]-primary[i] for i in range(2)],angle)
    tip=rotate([edge[i]-primary[i] for i in range(2)],angle)
    return {'primary': p, 'secondary': [p[i]+sec[i] for i in range(2)],
            'edge': [p[i]+tip[i] for i in range(2)], 'rotation_degrees':angle}

old = json.loads((BASE / 'body_three_pose_proposal.json').read_text())
close = old['poses'][2]['joints18_native_proposed']
poses = [
 {'id':'A_load', 'view':'long', 'role':'High inert load, no physical phase chosen',
  'head':[34,14], 'neck':[33,26], 'thorax':[33,33], 'pelvis':[33,45],
  'shoulder_L':[25,29], 'shoulder_R':[41,27], 'hip_L':[29,45], 'hip_R':[37,45],
  'knee_L':[25,50], 'knee_R':[39,50],
  'wrist_R':[32+12/f,58-28/f], 'wrist_L':[20,32], 'secondary_active':False,
  'tool':tool_at([32+12/f,58-28/f],[18,35],[20,28],[18,10],0),
  'body_acting':'Shoulder right rises 4px vs idle; pelvis moves right/down while knees counterbalance on fixed soles. Ribcage opens right; left hand is visibly free beside chest. Head follows neck, not an isolated downward nod.'},
 {'id':'B_bridge_inert', 'view':'middle', 'role':'Intermediate INERT projection study, not active boundary/canonical handoff',
  'head':[33,15], 'neck':[33,27], 'thorax':[34,33], 'pelvis':[32,46],
  'shoulder_L':[27,28], 'shoulder_R':[41,30], 'hip_L':[28,46], 'hip_R':[36,46],
  'knee_L':[24.5,51], 'knee_R':[38,50.5],
  'wrist_R':[38,27], 'wrist_L':tool_at([38,27],[17,29],[20,23],[16,11],-10)['secondary'],
  'secondary_active':True, 'tool':tool_at([38,27],[17,29],[20,23],[16,11],-10),
  'body_acting':'Raised left shoulder and diagonal shoulder line depict the left hand arriving on the shaft. Hips sink before chest rotates, with a lateral elbow silhouette; no oversized palm/volume above canvas.'},
 {'id':'C_drive', 'view':'short', 'role':'Canonical short view, N03 phase.45 static reference only, not a new curve or first-hit guarantee',
  'head':[29,18], 'neck':[29.5,30], 'thorax':[30,38], 'pelvis':[32,47],
  'shoulder_L':[22,34], 'shoulder_R':[38,33], 'hip_L':[28,47], 'hip_R':[36,47],
  'knee_L':[24,52], 'knee_R':[39,51.5],
  'wrist_R':close['wrist_R'], 'wrist_L':close['wrist_L'], 'secondary_active':True,
  'tool':tool_at(close['wrist_R'],[14,22],[17,18],[13,11],-1.6666666666666676),
  'body_acting':'Pelvis drops 3px from idle; both knees flex outside the ankle line. Ribcage pitches forward/left over hips, shoulders descend and head follows as one connected mass. Belt compresses against shirt and elbows finish down, instead of moving only hair.'}
]
for p in poses:
    p.update({'ankle_L':[26,55], 'ankle_R':[36,55], 'sole_L':[26.5,57], 'sole_R':[35.5,57]})
    p['arms']={}
    for side in ['L','R']:
        options,audit=elbows(p['shoulder_'+side],p['wrist_'+side],side)
        # Choose screen-side elbows as drawing guides; still subject to source art review.
        elbow=min(options,key=lambda q:q[0]) if side=='L' else max(options,key=lambda q:q[0])
        p['elbow_'+side]=elbow
        p['arms'][side]={'elbow_branches_native':options,'chosen_elbow_native':elbow,**audit}
    p['tool']['primary_world']=[(p['tool']['primary'][0]-32)*f,(p['tool']['primary'][1]-58)*f]
    p['tool']['edge_world']=[(p['tool']['edge'][0]-32)*f,(p['tool']['edge'][1]-58)*f]

masks={
 'protected_sole_strips':[[[23,56],[30,56],[30,58],[23,58]],[[32,56],[39,56],[39,58],[32,58]]],
 'head_hair_neck_redraw':[[[14,3],[47,3],[48,28],[41,35],[21,35],[14,27]]],
 'torso_shoulder_waist_redraw':[[[18,25],[47,25],[48,44],[42,50],[21,50],[17,39]]],
 'pelvis_knee_bootshaft_redraw':[[[21,42],[42,42],[43,54],[39,56],[32,56],[30,56],[23,56],[20,52]]],
 'old_arm_removal_and_reconstruction':[[[14,27],[26,27],[27,44],[22,48],[14,44]],[[38,25],[50,25],[50,43],[41,47],[37,38]]],
}
plan={'status':'PROPOSAL ONLY, no game art/source pixels authored', 'canvas':[64,64],
      'pivot':[32,60],'registration_offset':[0,2],'scale':f,
      'references':files,'poses':poses,'manual_region_envelopes_native':masks,
      'mask_semantics':'Pixel-corner polygons describe planning envelopes, NOT executed masks. Redraw union excludes protected sole strips. Old arms are removed from core and reconstructed as complete individual layers; no alpha hole in torso/hair. Final pixel masks must follow real segmentation, not these coarse envelopes blindly.',
      'layers_back_to_front':['tool rear (literal full source, own anchors)','left complete arm/palm (rear when forward/N)','right complete arm/palm (rear when forward/N)','body base: soles, legs, pelvis, torso, neck, back head/hair','same-source exposed arm subsets only on true screen-side silhouette, no skin over hair/back to fake contact'],
      'runtime_status':'No new view/pose/curve/profile installed. Intermediate tool cannot be substituted into canonical physical window. Canonical handoff and any view/peg transition remain unproved by three statics.',
      'cost':{'included':0,'usd':0,'jobs':0}, 'artwork_executed':False}
(HERE/'anatomical_plan.json').write_text(json.dumps(plan,indent=2)+'\n')

# Engineering diagram only, with literal sources as labels/references, not a game sprite.
W,H=1440,680
im=Image.new('RGB',(W,H),'#14212a');d=ImageDraw.Draw(im)
fontpath='C:/Windows/Fonts/segoeui.ttf'
font=ImageFont.truetype(fontpath,16);small=ImageFont.truetype(fontpath,13);title=ImageFont.truetype(fontpath,23)
d.text((24,12),'PROPOSTA ANATOMICA / CAMADAS — nao e arte de jogo nem prova Main',font=title,fill='#e9eee6')
scale=5
def pt(q, ox, oy):return (ox+q[0]*scale,oy+q[1]*scale)
for i,p in enumerate(poses):
    ox,oy=24+i*360,86
    d.text((ox,51),p['id']+' / '+p['view'],font=font,fill='#e9eee6')
    for a in range(0,65,8):
        d.line((ox+a*scale,oy,ox+a*scale,oy+64*scale),fill='#22343f')
        d.line((ox,oy+a*scale,ox+64*scale,oy+a*scale),fill='#22343f')
    core=[p['shoulder_L'],p['neck'],p['shoulder_R'],p['hip_R'],p['hip_L']]
    d.polygon([pt(q,ox,oy) for q in core],fill='#284e58',outline='#7cc5c6')
    hx,hy=p['head'];d.ellipse((ox+(hx-11)*scale,oy+(hy-11)*scale,ox+(hx+11)*scale,oy+(hy+12)*scale),outline='#c4a079',width=2)
    d.line([pt(p[k],ox,oy) for k in ['head','neck','thorax','pelvis']],fill='#7cc5c6',width=3)
    for side in ['L','R']:
        arm=[p['shoulder_'+side],p['elbow_'+side],p['wrist_'+side]]
        color='#f2cc67' if side=='L' else '#ef9973'
        d.line([pt(q,ox,oy) for q in arm],fill=color,width=5)
        for q in arm:
            x,y=pt(q,ox,oy);d.ellipse((x-4,y-4,x+4,y+4),fill=color)
        d.line([pt(p[k+'_'+side],ox,oy) for k in ['hip','knee','ankle','sole']],fill='#92aee8',width=4)
        x,y=pt(p['sole_'+side],ox,oy);d.rectangle((x-7,y-3,x+7,y+3),fill='#e8eae4')
    t=p['tool'];d.line([pt(t[k],ox,oy) for k in ['edge','secondary','primary']],fill='#a9bab7',width=2)
    x,y=pt(t['edge'],ox,oy);d.line((x-8,y,x+8,y),fill='#a9bab7',width=4)
    d.text((ox,oy+327),'P/S reais em layers; volumes do corpo por redesenhar',font=small,fill='#c9d0cd')
    d.text((ox,oy+347),'Apoios fixos; linhas sao guias, nao sockets aprovados',font=small,fill='#9aaeb5')

ox,oy=1122,86
d.text((ox,51),'Idle literal + envelope editavel',font=font,fill='#e9eee6')
idle=Image.open(sources['idle_north.png']).convert('RGBA').resize((256,256),Image.Resampling.NEAREST)
im.paste(idle,(ox,oy),idle)
for name,polys in masks.items():
    col='#e8eae4' if name=='protected_sole_strips' else '#e4a789'
    for polygon in polys:
        d.line([(ox+x*4,oy+y*4) for x,y in polygon+[polygon[0]]],fill=col,width=1)
d.text((ox,oy+265),'Somente solas y56..57 protegidas.',font=small,fill='#e1e7dd')
d.text((ox,oy+284),'Cabeca/torso/quadril/joelhos editaveis.',font=small,fill='#e1e7dd')
d.text((24,487),'REFERENCIAS LITERAIS (3x) — sem nova ferramenta, sem pixels de corpo autorados',font=font,fill='#d7e1df')
for i,name in enumerate(['tool_long.png','tool_middle.png','tool_short.png']):
    tex=Image.open(refs/name).convert('RGBA');tex=tex.resize((tex.width*3,tex.height*3),Image.Resampling.NEAREST)
    # source-only display at3x; label is intentionally explicit.
    x=24+i*300;im.paste(tex,(x,511),tex)
    d.text((x+130,525),['longa 40x48','media 40x44','curta 40x40'][i],font=small,fill='#d7e1df')
    d.text((x+130,548),'Fonte literal 3x',font=small,fill='#9aaeb5')
d.text((952,515),'Riscos: ponte nao canonica; pega/oclusao reais;',font=font,fill='#e4c486')
d.text((952,541),'3 estaticos nao provam transicao ou gesto pesado.',font=font,fill='#e4c486')
d.text((952,567),'Sem custo/job/CoreAPI/GPU. Aguardando revisao.',font=font,fill='#e4c486')
im.save(HERE/'anatomical_proposal.png')
print(json.dumps({'poses':len(poses),'artwork_executed':False,'references':len(files),
 'arm_margins':[{p['id']:{s:p['arms'][s]['extension_margin_native'] for s in ['L','R']}} for p in poses]}))
