"""Read-only rigid-rig feasibility; no generation, drawing, runtime or art edits."""
from pathlib import Path
import hashlib,json,math
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[4]
gpath=HERE.parent/'grip_revision_02/geometry_analysis.json'
g=json.loads(gpath.read_text(encoding='utf-8'))
scale=47/56;pivot=(32,60);tip=(24,9);grip=(14,32);second=(14,24)
lengths={side:(g['arm_chain_lengths_native'][side]['upper'],g['arm_chain_lengths_native'][side]['forearm'])for side in ['LEFT','RIGHT']}
def contact(r,y,angle):
 a=math.radians(angle);c=(pivot[0]+r/scale,pivot[1]+y/scale)
 delta=(tip[0]-grip[0],tip[1]-grip[1]);rot=(delta[0]*math.cos(a)-delta[1]*math.sin(a),delta[0]*math.sin(a)+delta[1]*math.cos(a))
 p=(c[0]-rot[0],c[1]-rot[1]);s=(p[0]+8*math.sin(a),p[1]-8*math.cos(a))
 return {'tip_logical':[r,y],'angle_degrees':angle,'primary':p,'secondary':s}
def ik(shoulder,hand,lens):
 a,b=lens;dx=hand[0]-shoulder[0];dy=hand[1]-shoulder[1];d=math.hypot(dx,dy)
 reachable=abs(a-b)<=d<=a+b
 if not reachable:return {'reachable':False,'straight_distance':d,'max_length':a+b}
 along=(a*a-b*b+d*d)/(2*d);height=math.sqrt(max(0,a*a-along*along));ux=dx/d;uy=dy/d
 return {'reachable':True,'straight_distance':d,'upper_length':a,'forearm_length':b,'elbow_solutions':[[shoulder[0]+along*ux-sign*height*uy,shoulder[1]+along*uy+sign*height*ux]for sign in [-1,1]],'note':'Mathematical solution only; no source pose/body/occlusion approval.'}
fixed100=contact(16,-12,100)
near_equal=contact(16,-12,150)
near_descending=contact(16,-13,150)
maximum=contact(25,-12,100)
cases={}
for label,pose,shoulders in [('near_equal_height',near_equal,{'LEFT':(37,31),'RIGHT':(38,32)}),('near_one_pixel_higher',near_descending,{'LEFT':(37.5,30.5),'RIGHT':(38.5,31.5)}),('maximum_current',maximum,{'LEFT':(34,31),'RIGHT':(35,32)})]:
 pose['shoulders']=shoulders
 pose['ik']={side:ik(shoulders[side],pose['primary'if side=='LEFT'else'secondary'],lengths[side])for side in ['LEFT','RIGHT']}
 cases[label]=pose
path=[]
for i in range(9):
 u=i/8;pose=contact(16+9*u,-13+u,150-50*u)
 shoulders={'LEFT':(37.5-3.5*u,30.5+.5*u),'RIGHT':(38.5-3.5*u,31.5+.5*u)}
 pose['fraction']=u;pose['ik']={side:ik(shoulders[side],pose['primary'if side=='LEFT'else'secondary'],lengths[side])for side in ['LEFT','RIGHT']};path.append(pose)
all_reachable=all(p['ik'][s]['reachable']for p in path for s in ['LEFT','RIGHT'])
result={'status':'feasibility_hypothesis_only_no_drawing_or_generation','grips_fixed':[grip,second],'tip_fixed':tip,'scale':scale,'pivot':pivot,'hypothesis_E_only':cases,
 'bad_fixed100_near16':fixed100,'proposed_near_to_far_attack_path':path,'all_sampled_chain_lengths_feasible':all_reachable,
 'active_window':'Before maximum phase0.5; exact starting time not approved. Recovery after0.5 cannot deal damage.',
 'no_claim':'This solves planar joint lengths only. Head clearance, elbow overlap, motion weight, projected tool view and continuous tip collision still require authored guide/body and QA. No16/8 global range matrix is approved.',
 'inputs':{str(gpath.relative_to(ROOT)).replace('\\','/'):hashlib.sha256(gpath.read_bytes()).hexdigest()}}
(HERE/'calculations.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'fixed100_near16':fixed100,'proposed_near':near_descending,'maximum':maximum,'all9sampled_intermediates_reachable':all_reachable}))
