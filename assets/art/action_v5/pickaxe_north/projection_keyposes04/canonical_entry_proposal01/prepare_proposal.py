"""Math/masks/technical diagram only. No fourth game body or engine/PixelLab."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import math,json,hashlib
HERE=Path(__file__).resolve().parent;BASE=HERE.parent;NORTH=BASE.parent;ROOT=HERE.parents[5]
core_path=BASE/'layered_keyposes01/B_bridge_inert/revision01/core_frame.png'
short_path=NORTH/'static_01/pickaxe_starter_north.png'
trajectory_path=NORTH/'rig_candidate03/trajectory.json'
trajectory=json.loads(trajectory_path.read_text())
first=next(k for k in trajectory['keys'] if k['phase']==trajectory['active_from_phase'])
assert first['tip']==[0.0,-37.0] and first['rotation_degrees']==5.0
old=json.loads((BASE/'layered_keypose_proposal01/anatomical_plan.json').read_text())['poses'][1]
f=47/56;pivot=[32,60];reg=[0,2];q=first['tip'];angle=math.radians(first['rotation_degrees'])
toolP=[14,22];toolS=[17,18];edge=[13,11]
def rot(v):return [v[0]*math.cos(angle)-v[1]*math.sin(angle),v[0]*math.sin(angle)+v[1]*math.cos(angle)]
rp=rot([edge[i]-toolP[i] for i in range(2)])
P=[pivot[i]-reg[i]+q[i]/f-rp[i] for i in range(2)]
rs=rot([toolS[i]-toolP[i] for i in range(2)])
S=[P[i]+rs[i] for i in range(2)]
Qn=[pivot[i]-reg[i]+q[i]/f for i in range(2)]
Pw=[(P[i]-pivot[i]+reg[i])*f for i in range(2)]
Sw=[(S[i]-pivot[i]+reg[i])*f for i in range(2)]
assert math.dist([Pw[i]+rp[i]*f for i in range(2)],q)<1e-12
core=Image.open(core_path).convert('RGBA')
arms={}
for side,wrist,sign in [('R',P,1),('L',S,-1)]:
    shoulder=old['shoulder_'+side];a=old['arms'][side]['upper'];b=old['arms'][side]['fore']
    distance=math.dist(shoulder,wrist);u=[(wrist[i]-shoulder[i])/distance for i in range(2)]
    assert abs(a-b)<=distance<=a+b
    along=(a*a-b*b+distance*distance)/(2*distance);h=math.sqrt(a*a-along*along)
    branches=[[shoulder[0]+u[0]*along-s*u[1]*h,shoulder[1]+u[1]*along+s*u[0]*h] for s in [-1,1]]
    elbow=branches[0 if sign==-1 else 1];pixel=[round(v) for v in wrist]
    arms[side]={'shoulder_inferred_from_B':shoulder,'target_palm_native':wrist,
      'proposed_raster_centre_not_drawn':pixel,'rounded_centre_error_native':math.dist(pixel,wrist),
      'core_rgba_at_centre':core.getpixel(tuple(pixel)),'core_occludes_centre':core.getpixel(tuple(pixel))[3]==255,
      'upper_nominal':a,'fore_nominal':b,'distance_shoulder_to_palm':distance,
      'extension_margin_native':a+b-distance,'fold_margin_native':distance-abs(a-b),
      'elbow_branches_native':branches,'chosen_same_branch_as_B':elbow,'chosen_branch_sign':sign,
      'elbow_delta_from_B':[elbow[i]-old['elbow_'+side][i] for i in range(2)],
      'limits':'2D endpoint hypothesis from manually inferred shoulders, not measured bones, actual new pixels or temporal IK.'}
masks={
 'core':{'source':str(core_path.relative_to(ROOT)).replace('\\','/'),'mode':'exact_entire_RGBA64x64',
         'no_edits':'Head/hair/neck/torso/pelvis/knees/boots/soles and alpha all literal. No hole, moved head, torso lean or actor displacement.'},
 'new_left_arm':{'allowed_polygon_corners_native':[[24,30],[30,30],[30,26],[32,25],[35,25],[38,24],[39,22],[38,19],[35,18],[32,19],[29,19],[28,18],[25,18],[23,20],[24,24]],
         'parts_required':['shoulder sleeve','elbow','cuff','forearm','whole palm/thumb at S'],'empty_outside':True},
 'new_right_arm':{'allowed_polygon_corners_native':[[38,33],[44,32],[44,28],[43,25],[42,21],[40,19],[37,19],[35,21],[34,22],[31,22],[29,24],[29,27],[32,29],[35,28],[37,27],[38,29]],
         'parts_required':['shoulder sleeve','elbow','cuff','forearm','whole palm/thumb at P'],'empty_outside':True},
 'composition':{'order_back_to_front':['short literal whole tool','full left arm','full right arm','literal B core'],
     'front_overlay':False,'source_alpha_window':False,
     'mask_status':'Proposed per-part permission polygons, not rendered/segmented final pixels. Report any fit failure before expanding scope.'}}
gap={'medium_to_short_degrees':first['rotation_degrees']-old['tool']['rotation_degrees'],
 'P_native_delta':[P[i]-old['wrist_R'][i] for i in range(2)],
 'S_native_delta':[S[i]-old['wrist_L'][i] for i in range(2)],
 'edge_native_delta':[Qn[i]-old['tool']['edge'][i] for i in range(2)],
 'edge_world_delta':[q[i]-old['tool']['edge_world'][i] for i in range(2)],
 'medium_primary_to_edge_native':math.hypot(-1,-18),'short_primary_to_edge_native':math.hypot(-1,-11),
 'medium_hand_spacing_native':math.hypot(3,-6),'short_hand_spacing_native':5,
 'meaning':'New endpoint does NOT prove perspective/mass/regrip/velocity/continuity. No scaling, target input or hidden active geometry swap.'}
def record(path):return {'path':str(path.relative_to(ROOT)).replace('\\','/'),'sha256':hashlib.sha256(path.read_bytes()).hexdigest()}
data={'status':'PROPOSAL ONLY: fourth key not drawn','name':'D_canonical_entry',
 'proposed_order_only':'A_load -> B_bridge_inert -> D_canonical_entry -> C_drive; no timing/curve adopted',
 'source_node':{'trajectory':record(trajectory_path),'revision':trajectory['revision'],
   'phase_historical':first['phase'],'duration_historical':trajectory['duration_seconds'],'tip_world':q,'rotation_degrees':first['rotation_degrees'],
   'timing_note':'Current transform only; cadence/windup under coordination, no schedule adopted.'},
 'source_core':record(core_path),'source_tool':record(short_path),
 'registration':{'pivot':pivot,'offset':reg,'factor':f,'native_registered_base':[32,58],
   'formula':'P_native=pivot-registration+Q_world/factor-R5(edge-Ptool); S_native=P_native+R5(Stool-Ptool). Once.'},
 'tool_anchors':{'P':toolP,'S':toolS,'edge':edge,'source_canvas':[40,40]},
 'derived':{'primary_native':P,'secondary_native':S,'edge_native':Qn,'primary_world':Pw,'secondary_world':Sw,
   'ground_Q_world':[q[0],q[1]+12],'world_Q_reconstruction_error':math.dist([Pw[i]+rp[i]*f for i in range(2)],q)},
 'arms':arms,'proposed_masks':masks,'gap_from_B_middle':gap,
 'scope':{'PixelLab_calls':0,'generation_jobs':0,'included':0,'usd':0,'new_game_pixels':0,'GPU':False,'engine':False,'normal_runtime_or_API_edits':False,'new_profile_or_reach':False},
 'next_gate':'Coordination review before any fourth-body drawing. Whole new arms under frozen B core; source1x/4x first, no temporal acceptance.'}
HERE.mkdir(exist_ok=True);(HERE/'proposal.json').write_text(json.dumps(data,indent=2)+'\n')

# Technical drawing, not a new sprite or fourth-body composition.
W,H=1280,640;im=Image.new('RGB',(W,H),'#14212a');d=ImageDraw.Draw(im)
font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',16);small=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',13);title=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',22)
d.text((20,12),'D CANONICAL ENTRY — proposta geométrica; nenhum quarto corpo/pixel de jogo',font=title,fill='#e7ebe6')
scale=5;oy=90
def pt(v,ox):return (ox+v[0]*scale,oy+v[1]*scale)
for ox,label,show_core in [(24,'B core literal + novas cadeias propostas',True),(405,'Mesmos ombros / ramos / P e S, sem core',False)]:
    d.text((ox,55),label,font=font,fill='#d7e3db')
    if show_core:
        tex=core.resize((320,320),Image.Resampling.NEAREST);im.paste(tex,(ox,oy),tex)
    for x in range(0,65,8):d.line((ox+x*scale,oy,ox+x*scale,oy+320),fill='#223640')
    for y in range(0,65,8):d.line((ox,oy+y*scale,ox+320,oy+y*scale),fill='#223640')
    for side,col,key in [('L','#f3d068','new_left_arm'),('R','#ef9770','new_right_arm')]:
        poly=masks[key]['allowed_polygon_corners_native'];d.line([pt(v,ox) for v in poly+[poly[0]]],fill=col,width=1)
        a=arms[side];chain=[a['shoulder_inferred_from_B'],a['chosen_same_branch_as_B'],a['target_palm_native']]
        d.line([pt(v,ox) for v in chain],fill=col,width=3)
        for v in chain:
            x,y=pt(v,ox);d.ellipse((x-4,y-4,x+4,y+4),fill=col)
    d.line([pt(Qn,ox),pt(S,ox),pt(P,ox)],fill='#a9c6c4',width=2)
    for name,v in [('Q',Qn),('P',P),('S',S)]:
        x,y=pt(v,ox);d.text((x+6,y-7),name,font=small,fill='#f3f0d8')
    d.text((ox,423),'Linhas/máscaras são estudo, não palmas desenhadas.',font=small,fill='#c7cfc9')
    d.text((ox,444),'Core inteiro intocado; braços completos por trás.',font=small,fill='#c7cfc9')
tx=790
d.text((tx,62),'DERIVAÇÃO FIXA',font=font,fill='#f0e6ce')
lines=['Q mundo = (0, -37), rotação = 5°',f'P = ({P[0]:.6f}, {P[1]:.6f}) nativo',f'S = ({S[0]:.6f}, {S[1]:.6f}) nativo',
 'Pivô (32,60), reg (0,2) UMA vez',f'Margem extensão: R {arms["R"]["extension_margin_native"]:.3f} / L {arms["L"]["extension_margin_native"]:.3f}px',
 'P e S sob alpha opaco do B core.','Braços ocultos exigem fontes reais.','Gap B média → D curta NÃO resolvido:',
 f'ΔP {gap["P_native_delta"][0]:.3f}, {gap["P_native_delta"][1]:.3f} nativo',
 f'ΔS {gap["S_native_delta"][0]:.3f}, {gap["S_native_delta"][1]:.3f} nativo','15° + mudança de projeção/pegada.']
for i,line in enumerate(lines):d.text((tx,95+i*26),line,font=font,fill='#d6dfd8')
d.text((20,496),'Curta literal: 40×40; P14,22 / S17,18 / aresta13,11. Sem alongar ou mover alvos.',font=font,fill='#d9ddcf')
d.text((20,526),'Viabilidade de endpoint 2D não comprova anatomia final, golpe visível, emenda ou velocidade.',font=font,fill='#e3c686')
d.text((20,556),'Cadência não adotada. .20/.42 são referências históricas atuais, sob revisão da coordenação.',font=small,fill='#b9c6c5')
d.text((20,582),'Só proposta e referência literal. Zero PixelLab/jobs/custo; sem GPU, engine, API ou pixels de jogo.',font=small,fill='#b9c6c5')
im.save(HERE/'anatomical_diagram.png')
print(json.dumps({'proposal_only':True,'P':P,'S':S,'arms':{side:{k:a[k] for k in ['extension_margin_native','fold_margin_native','core_occludes_centre']} for side,a in arms.items()},'new_game_pixels':0}))
