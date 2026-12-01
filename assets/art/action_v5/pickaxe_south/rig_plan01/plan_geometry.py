"""Geometric design goals ONLY: diagrams, not sprite authoring or a game test."""
from pathlib import Path
import hashlib,json,math
from PIL import Image,ImageDraw,ImageFont
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
assert not (HERE/'proposal.json').exists(),'Preserve design iterations'
SCALE=47/56;P=(18.,22.);SECONDARY=(18+2/3,29.);EDGE=(30.,44.);EYE=(20.,43.);BUTT=(16.25,3.625)
ANGLE=math.atan2(12,22)
def rot(v):return (v[0]*math.cos(ANGLE)-v[1]*math.sin(ANGLE),v[0]*math.sin(ANGLE)+v[1]*math.cos(ANGLE))
def add(a,b):return tuple(a[i]+b[i] for i in (0,1))
def sub(a,b):return tuple(a[i]-b[i] for i in (0,1))
def dist(a,b):return math.dist(a,b)
def dump(name,data):(HERE/name).write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
def elbow(shoulder,wrist,u,f,right):
    dx,dy=sub(wrist,shoulder);d=math.hypot(dx,dy)
    if not abs(u-f)<d<u+f:return {'length_feasible':False,'distance':d,'length_limit':u+f}
    a=(u*u-f*f+d*d)/(2*d);h=math.sqrt(max(0,u*u-a*a))
    choices=[(shoulder[0]+a*dx/d+sign*h*(-dy/d),shoulder[1]+a*dy/d+sign*h*(dx/d)) for sign in (1,-1)]
    chosen=(max if right else min)(choices,key=lambda e:e[0])
    angle=math.degrees(math.acos(max(-1,min(1,(u*u+f*f-d*d)/(2*u*f)))))
    return {'length_feasible':True,'shoulder':shoulder,'wrist':wrist,'upper_length':u,'forearm_length':f,
        'distance':d,'length_limit':u+f,'length_margin_native':u+f-d,'elbow_options':choices,'selected_outward_elbow':chosen,'internal_elbow_angle_degrees':angle}
def posture(r):
    if r<=8:return (40.,24.,29.)
    if r<=16:
        t=(r-8)/8;return (40-t,24+t,29+6*t)
    t=(r-16)/9;return (39-t,25+t,35+8*t)
def sample(r):
    tip=(0.,r-12);primary=sub(tip,tuple(x*SCALE for x in rot(sub(EDGE,P))))
    secondary=add(primary,tuple(x*SCALE for x in rot(sub(SECONDARY,P))))
    pn=(32+primary[0]/SCALE,60+primary[1]/SCALE);sn=(32+secondary[0]/SCALE,60+secondary[1]/SCALE)
    px,sx,sy=posture(r)
    return {'radius_illustrative':r,'tip_world_relative_feet':tip,'primary_world':primary,'secondary_world':secondary,'primary_native_body':pn,'secondary_native_body':sn,
        'primary_chain':elbow((px,sy),pn,7.02,8.85,True),'secondary_chain':elbow((sx,sy),sn,8.06,7.29,False)}
refs=['assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png','assets/art/action_v5/pickaxe_east/static_01/geometry_audit.json',
      'assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png','assets/art/action_v5/pickaxe_north/static_01/tool_contract.json',
      'assets/art/motion_v3/hero/idle/down/00.png','docs/evidence/e1_pickaxe_remaining_views_inventory_20261021/index.json']
hashes={p:hashlib.sha256((ROOT/p).read_bytes()).hexdigest() for p in refs}
anchors={'primary':P,'secondary':SECONDARY,'working_edge':EDGE,'eye_nominal':EYE,'butt_nominal':BUTT}
proposal={'scope':'S isolated tool/rig DESIGN GOALS only. No sprite, source alpha, approved anchors, physical path, body, cycle, test execution or runtime profile.',
    'direction':'down','canvas_proposed':[40,56],'scale_height':56,'world_per_native':SCALE,'body_reference':{'source':refs[4],'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,0],
    'boot_contact_reference_native':[[25.5,59],[35.5,58]],'contacts_are_drawn_boot_samples_not_measured_joints':True,'feet_world_fixed':True},
    'planned_anchors_native_not_existing':anchors,'planned_material_zones':{'primary_wood':[17,21,20,24],'secondary_wood':[18,28,21,31],'working_metal':[29,43,31,45]},
    'shaft':{'axis_from_butt_to_eye':[BUTT,EYE],'width_native_goal':3,'projection_ratio_from_literal_E_P_to_eye':dist(P,EYE)/24,
        'grip_ratio_from_literal_E':dist(P,SECONDARY)/8,'butt_to_primary_ratio_from_literal_E':dist(BUTT,P)/21,
        'P_edge_native':dist(P,EDGE),'E_P_edge_native':math.sqrt(629),'description':'Same nominal material positions along shaft: eye24/secondary8/butt21 from E primary, uniformly projected0.87896 along its own S axis. Metal crown is a design projection, not calibrated3D.'},
    'canonical_envelope_rotation_degrees_goal':math.degrees(ANGLE),'rotation_is_one_global_design_goal_not_target_selected':True,
    'planned_opaque_envelope_not_alpha':[8,2,32,49],
    'planned_depth_partition_not_installed':{'rear_source_rect':[0,0,40,21],'front_source_rect':[0,21,40,35],
        'reason':'Butt passes behind head/torso, emerges just above primary grip; own palms/cuffs only in front. Whole PNG remains one transform; all source pixels conserved.'},
    'palette_E_N_exact_goal':{'ink':'#242a2a','wood_dark':'#593b29','wood':'#8b5b34','wood_light':'#bd8a4e','steel_dark':'#49585d','steel':'#788c8f','steel_light':'#b9c8bd'},
    'new_game_pixels':0,'jobs':0,'included_cost':0,'USD':0,'Godot_Workbench_GPU_runtime_edits':False,'source_hashes':hashes}
rows=[sample(r) for r in (8,16,25)]
dense=[sample(8+17*i/170) for i in range(171)]
arms=[v[k] for v in dense for k in ('primary_chain','secondary_chain')]
estimate={'scope':'Geometric two-link design estimates, not anatomy/physical-contact tests. No time/phases adopted; interpolation only explores shoulder envelopes between three design goals.',
    'three_design_envelopes':rows,'additional_near_stress_not_approved':[sample(0),sample(4)],
    'not_adopted_minimum_radius':True,'reference_arm_lengths_from_E_not_measured_S_3D':True,
    'ideal_chain_length_feasible_all_171_envelopes':all(a['length_feasible'] for a in arms),
    'minimum_length_margin_native':min(a['length_margin_native'] for a in arms),
    'minimum_elbow_internal_degrees':min(a['internal_elbow_angle_degrees'] for a in arms),'maximum_elbow_internal_degrees':max(a['internal_elbow_angle_degrees'] for a in arms),
    'far_body_cost':'Shoulders move29→43 native in real flexion, hips/knees/head must act; no whole-bitmap displacement or unchanged idle claim.',
    'near_r0_r4_risk':'Primary hand projects into/at lower head envelope of idle; cannot certify those radii with current posture. No production minimum selected to hide this.'}
dump('proposal.json',proposal);dump('feasibility_estimates.json',estimate)
try:font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',16);small=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',13)
except OSError:font=small=ImageFont.load_default()
palette={'P':'#b85c2e','S':'#267c9d','edge':'#9b3f83','ink':'#23302a','grey':'#89948b'}
# These diagrams contain geometric outlines/labels only, never a game sprite.
im=Image.new('RGB',(1080,590),'#f4f0df');d=ImageDraw.Draw(im)
d.text((16,10),'DIAGNÓSTICO DE PROJEÇÃO S — NÃO É SPRITE / NÃO É PERFIL',font=font,fill=palette['ink'])
ox,oy,z=35,70,8
cv=lambda p:(ox+p[0]*z,oy+p[1]*z)
for x in range(0,41,4):d.line((cv((x,0)),cv((x,56))),fill='#d7d9cb')
for y in range(0,57,4):d.line((cv((0,y)),cv((40,y))),fill='#d7d9cb')
d.rectangle((cv((0,0)),cv((40,56))),outline=palette['ink'],width=2)
d.line((cv(BUTT),cv(EYE)),fill='#8b5b34',width=3)
# Open wire outline is a plane/envelope target, not opaque metal or authored pixels.
d.line([cv(p) for p in [(9,46),(13,42),(20,39),(27,41),(30,44)]],fill='#49585d',width=2)
d.line([cv(p) for p in [(9,46),(15,44),(20,43),(25,43),(30,44)]],fill='#49585d',width=2)
for name,p,c in [('P',P,palette['P']),('S',SECONDARY,palette['S']),('aresta',EDGE,palette['edge'])]:
    x,y=cv(p);d.ellipse((x-5,y-5,x+5,y+5),outline=c,width=2);d.text((x+8,y-6),name,font=small,fill=c)
d.line((cv((0,21)),cv((40,21))),fill='#9b3f83',width=1)
notes=['Canvas proposto:40×56; escala47/56',f'P18,22 / S18,667;29 / aresta30,44',f'Eixo butt16,25;3,625 → olhal20,43',f'Razão da haste E→S:{dist(P,EYE)/24:.6f}',f'P→aresta S:{dist(P,EDGE):.3f}n; E:{math.sqrt(629):.3f}n',
       'Sem extensão de cabo para ganhar alcance.', 'Linha y21: partição de profundidade PROPOSTA.', 'Cauda atrás; parte útil e palmas próprias à frente.', 'Arco de metal = plano projetado, NÃO alpha.', 'Pontos serão confirmados sobre a fonte real.',
       'Cabeça com duas pontas e olhal; não lâmina de enxada.', 'Frente/espessura do aço exigem autoria S própria.', 'Paleta literal E/N:',
       'Nenhum sprite, Workbench, corpo ou curva criado.']
for i,note in enumerate(notes):d.text((410,76+i*27),note,font=font,fill=palette['ink'])
for i,(name,c) in enumerate(proposal['palette_E_N_exact_goal'].items()):d.rectangle((410+i*65,470,455+i*65,490),fill=c)
im.save(HERE/'tool_projection_diagnostic.png')
im=Image.new('RGB',(1080,560),'#f4f0df');d=ImageDraw.Draw(im)
d.text((16,10),'ENVELOPES DE PROJETO — RIG ESQUEMÁTICO; NÃO CORPO DESENHADO',font=font,fill=palette['ink'])
for col,row in enumerate(rows):
    r=row['radius_illustrative'];ox=col*355+34;oy=78;z=4.2
    xy=lambda p:(ox+p[0]*z,oy+p[1]*z)
    sy=row['primary_chain']['shoulder'][1];head=(32,{8:16,16:21,25:28}[r]);hips=[(27,44),(36,44)] if r==8 else ([(27,46),(36,46)] if r==16 else [(27.5,48),(35.5,48)])
    knees=[(25,52),(37,52)] if r==8 else [(23,53),(39,53)]
    feet=[(25.5,59),(35.5,58)]
    d.text((col*355+18,45),f'r{r}: SOMENTE referência de envelope',font=font,fill=palette['ink'])
    d.rectangle((xy((0,0)),xy((64,78))),outline='#b7bdb1')
    d.line((xy((2,60)),xy((62,60))),fill='#89948b')
    d.ellipse((xy((head[0]-10,head[1]-10)),xy((head[0]+10,head[1]+10))),outline=palette['grey'],width=2)
    d.line((xy((32,head[1]+10)),xy((32,sy))),fill=palette['grey'],width=2)
    d.line((xy(row['secondary_chain']['shoulder']),xy(row['primary_chain']['shoulder'])),fill=palette['grey'],width=2)
    d.line((xy((32,sy)),xy(((hips[0][0]+hips[1][0])/2,hips[0][1]))),fill=palette['grey'],width=2)
    d.line((xy(hips[0]),xy(hips[1])),fill=palette['grey'],width=2)
    for h,k,f in zip(hips,knees,feet):
        d.line((xy(h),xy(k),xy(f)),fill=palette['grey'],width=2);x,y=xy(f);d.rectangle((x-5,y-2,x+5,y+2),outline=palette['ink'],width=2)
    for name,color in [('primary_chain',palette['P']),('secondary_chain',palette['S'])]:
        a=row[name];d.line([xy(p) for p in [a['shoulder'],a['selected_outward_elbow'],a['wrist']]],fill=color,width=3)
        for p in (a['shoulder'],a['selected_outward_elbow'],a['wrist']):x,y=xy(p);d.ellipse((x-3,y-3,x+3,y+3),outline=color,width=2)
    # Same rigid vector at each envelope; one global angle, no target choice.
    pn=row['primary_native_body'];edge_n=(32,60+(r-12)/SCALE)
    butt_n=add(pn,rot(sub(BUTT,P)));eye_n=add(pn,rot(sub(EYE,P)))
    d.line((xy(butt_n),xy(eye_n)),fill='#8b5b34',width=2);d.line((xy(eye_n),xy(edge_n)),fill=palette['edge'],width=2)
    x,y=xy(edge_n);d.ellipse((x-4,y-4,x+4,y+4),outline=palette['edge'],width=2)
    d.text((col*355+18,425),f'P{pn[0]:.2f},{pn[1]:.2f}',font=small,fill=palette['P'])
    sn=row['secondary_native_body'];d.text((col*355+18,445),f'S{sn[0]:.2f},{sn[1]:.2f}',font=small,fill=palette['S'])
    d.text((col*355+18,465),f'Folga ideal secundária:{row["secondary_chain"]["length_margin_native"]:.2f}n',font=small,fill=palette['ink'])
    d.text((col*355+18,485),'Solas/pivô fixos. Joelho/torso são metas.',font=small,fill=palette['ink'])
d.text((16,525),'r8 não é mínimo adotado. Em r0/r4 a mão primária cruza a região da cabeça; far exige flexão real, não idle.',font=small,fill='#8a3e36')
im.save(HERE/'S_envelopes_diagnostic.png')
print(json.dumps({'three_envelopes':[(x['radius_illustrative'],x['primary_chain']['length_margin_native'],x['secondary_chain']['length_margin_native']) for x in rows],
 'minimum_ideal_margin_native':estimate['minimum_length_margin_native'],'new_game_pixels':0,'no_runtime':True}))
