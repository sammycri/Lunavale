"""READ-ONLY hypothesis, no profile/PNG/runtime install or contact solver.

Geometric hand reach is NOT anatomy/effort/visibility certification. Four body
moments, fewer conceptual poses before any dense-source schedule.
"""
from pathlib import Path
import math,json,hashlib
HERE=Path(__file__).resolve().parent;BASE=HERE.parent;f=47/56
ref=json.loads((BASE/'static_01/view_proposal.json').read_text())['body_hypothesis_only']
keys=[(0,(2,-26),-15),(.10,(14,-31),-5),(.20,(12,-46),0),(.28,(12,-46),0),(.34,(0,-37),5),(.46,(0,-28.5),5),(.58,(0,-20),-5)]
def interpolate(t,controls):
    for (a,av),(b,bv) in zip(controls,controls[1:]):
        if t<=b:
            u=max(0,min(1,(t-a)/(b-a)))
            return [av[i]*(1-u)+bv[i]*u for i in range(len(av))]
    return controls[-1][1]
def tool(t):
    tip=interpolate(t,[(a,p) for a,p,_ in keys]);angle=math.radians(interpolate(t,[(a,[r]) for a,_,r in keys])[0]);c,s=math.cos(angle),math.sin(angle)
    return tip,angle,[[tip[0]+(x*c-y*s)*f,tip[1]+(x*s+y*c)*f] for x,y in [(1,11),(4,7)]]
def row(t):
    lean,rise=interpolate(t,[(0,[0,0]),(.2,[3,2.5]),(.28,[3,2.5]),(.34,[1,1]),(.58,[0,-1])])
    tip,angle,grips=tool(t)
    # Alternative handedness is declared: near-side RIGHT carries the lower
    # primary grip; LEFT is free during load and grasps only at active entry.
    leftfree=interpolate(t,[(0,[-8,-14]),(.2,[-5,-20]),(.28,[-7,-22]),(.31,[-6,-30]),(.34,tool(.34)[2][1])])
    arms={}
    for side,wrist in [('right',grips[0]),('left',grips[1] if t>=.34 else leftfree)]:
        raw=ref['shoulders_native_nominal_before_articulation'][side]
        shoulder=[(raw[0]-32)*f+lean,(raw[1]-58)*f-rise]
        lengths=ref['chain_lengths_reference_native'][side];upper=lengths['upper']*f;fore=lengths['forearm']*f;d=math.dist(shoulder,wrist)
        lo=abs(upper-fore);hi=upper+fore;elbow=None
        if lo<=d<=hi:
            a=(upper*upper-fore*fore+d*d)/(2*d);h=math.sqrt(max(0,upper*upper-a*a));ux=(wrist[0]-shoulder[0])/d;uy=(wrist[1]-shoulder[1])/d;branch=-1 if side=='right' else 1
            elbow=[shoulder[0]+ux*a-branch*uy*h,shoulder[1]+uy*a+branch*ux*h]
        arms[side]={'shoulder_world':shoulder,'palm_world':wrist,'elbow_world':elbow,'extension_margin_native':(hi-d)/f,'fold_margin_native':(d-lo)/f,'feasible':elbow is not None}
    return {'phase':t,'seconds':t*.42,'tip_world':tip,'rotation_degrees':math.degrees(angle),'primary_right':True,'secondary_left_required':t>=.34,'lean_world':lean,'shoulder_rise_world':rise,'arms':arms}
rows=[row(i/20000) for i in range(11601)]
failures=[{'phase':r['phase'],'side':s,'extension_margin_native':a['extension_margin_native'],'fold_margin_native':a['fold_margin_native']} for r in rows for s,a in r['arms'].items() if not a['feasible']]
mins={s:{kind:min(({'phase':r['phase'],'margin_native':r['arms'][s][kind]} for r in rows),key=lambda v:v['margin_native']) for kind in ['extension_margin_native','fold_margin_native']} for s in ['left','right']}
steps={s:max(math.dist(a['arms'][s]['elbow_world'],b['arms'][s]['elbow_world']) for a,b in zip(rows,rows[1:]) if a['arms'][s]['elbow_world'] is not None and b['arms'][s]['elbow_world'] is not None) for s in ['left','right']}
out={'scope':'N04 READONLY hypothesis only. No new drawn source/tool/profile, MiningStroke.capture or contactsolver/GPU. Four bodymoments before any density.','duration':.42,'active_window_proposed':[.34,.58],'tool_keys_proposed':[{'phase':a,'tip':p,'rotation_degrees':r} for a,p,r in keys],'source_tool_preserved_sha256':hashlib.sha256((BASE/'static_01/pickaxe_starter_north.png').read_bytes()).hexdigest(),'reference_lengths_unchanged':True,'handedness_change_requires_explicit_review':'Right primary lowergrip, left free/reaching then secondary; not silently swapping sockets on existing PNG. New palms/cuffs/elbows would need real artwork.','body_support_proposed':'Boot soles and actor feet stay worldfixed. Allow actually drawn knee/hip/shoulder effort; shoulder rise2.5world and lean3world are ONLY joint-placement hypotheses, not bitmap translation/stretch or anatomyapproval.','samples':len(rows),'failures':failures,'minimum_margins_native':mins,'maximum_elbow_step_world_per_phase00005':steps,'key_rows':[row(t) for t in [0,.2,.28,.34,.46,.525828354358673,.58]],'limits':['Nominal two-link feasibility cannot prove a shoulder can occupy that place naturally; front/back planes and body volume require3–4actual keyposes before intervalsourcecount.','Large head proportions make hands literally above crown impossible with current arm lengths and fixed neutral shoulders: neutral shoulder at-22.66world, crown atabout-45.3, arm total12.89/13.32world. Proposed steel ABOVE and LATERAL, hand near temple, not false overheadpalms.','Current natural mineral face remains behind actor. Temporary contact occlusion legitimate; if entire usefulstroke still unreadable, reject instead of foregroundoverlay/autostep.','Active spatialtip path/angles proposed same asN03 but timingchanged; no physicalinput/workingvolume/raster proof claimed.','Whole-prefix reverse must be audited after profile is authorized, including left hand release and neutral.','Do not start another47posebatch from this math.']}
(HERE/'proposal_n04_rig_study.json').write_text(json.dumps(out,indent=2)+'\n')
print(json.dumps({'failures':len(failures),'margins':mins,'elbowstep':steps,'included':0,'usd':0}))
