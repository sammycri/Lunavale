"""Own arm redraw commands only; no image writes or native calls."""
from copy import deepcopy
from pathlib import Path
import hashlib
import json

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not (HERE/'request04.json').exists()
assert sha(HERE/'candidate_original03.png')=='757d04143da6c2f848685652e523f29479c25c04f3e021721e7a888498f1c4ac'
request=json.loads((HERE/'request03.json').read_text(encoding='utf-8'))
recipe=json.loads(request['argv'][request['argv'].index('--recipe')+1])
manual=json.loads((HERE/'manual_recipe01.json').read_text(encoding='utf-8'))
oldnode=recipe['scene']['views']['west-a']['nodes']['near_arm']
palette=manual['palette']
name_by_rgba={v:k for k,v in recipe['scene']['palette'].items()}
# Explicit own new curve and material planes, not a transform of old pixels.
rows=[
    [27,32,'emK'],[28,32,'mcdK'],[29,32,'mCCdK'],[30,32,'mCcmK'],
    [31,33,'mCcdK'],[32,33,'mCcdK'],[33,33,'eCcdK'],
    [34,33,'mcCdK'],[35,33,'KmCdK'],[36,33,'KmcdK'],
    [37,33,'KcdeK'],[38,33,'KcdK'],[39,32,'KmcdK'],[40,32,'KcdeK'],
    [41,32,'KGGgK'],[42,32,'KGwgK'],[43,32,'KllsK'],
    [44,32,'KlsaK'],[45,32,'KlaK'],[46,33,'KK']]
oldpoints={(x,y):color for x,y,color in oldnode['draw'][0]['pixels']}
newpoints={}
for y,x0,row in rows:
    for dx,key in enumerate(row):
        p=x0+dx,y
        assert p in oldpoints,p
        newpoints[p]=name_by_rgba[palette[key]]
assert all(newpoints[p]==color for p,color in oldpoints.items() if p[1]>=41)
core=recipe['scene']['views']['west-a']['nodes']['body_core']
corepoints={(x,y):color for x,y,color in core['draw'][0]['pixels']}
assert not set(corepoints)&set(newpoints)
newrecipe=deepcopy(recipe)
newrecipe['scene']['views']['west-a']['nodes']['near_arm']['draw']=[{'op':'pixels','pixels':[[x,y,c] for (x,y),c in sorted(newpoints.items())]}]
control_old=deepcopy(recipe);control_new=deepcopy(newrecipe)
control_old['scene']['views']['west-a']['nodes'].pop('near_arm')
control_new['scene']['views']['west-a']['nodes'].pop('near_arm')
assert control_old==control_new
assert newrecipe['scene']['views']['west-a']['nodes']['body_core']==core
newrequest=deepcopy(request)
newrequest['argv'][newrequest['argv'].index('--recipe')+1]=json.dumps(newrecipe,separators=(',',':'))
newrequest['notes']='Root authorizes second and final native render of own W0 poseA only. Rev04 redraws near_arm27..40 with small shoulder cap, bent sleeve/elbowaround35,35, outeredge37 instead ofcape40, oblique light/shadow and returntowardcuff34,42. Every body_core/protectedCOPY/source/face/chest/pelvis/boot command remains literallyunchanged from executed03; cuff/palm41..46 unchanged. Explicit manual new pixels, not sourcePNG transform/compression/translation. Exact1130editable/2966protected plusfive soles/canvas64/pivot32,60/registration0,1. Two complementary Body layers. No B/timing/engine/controller/publication.0AI/USD0. If not improved preserve and stop authoringA; independent artistic review required.100ms transport only.'
for filename,value in [('recipe_authored04.json',newrecipe),('request04.json',newrequest)]:
    (HERE/filename).write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
all_positions=set(oldpoints)|set(newpoints)
delta=[{'xy':list(p),'before':recipe['scene']['palette'][oldpoints[p]] if p in oldpoints else '#00000000',
        'after':recipe['scene']['palette'][newpoints[p]] if p in newpoints else '#00000000'}
       for p in sorted(all_positions) if oldpoints.get(p)!=newpoints.get(p)]
facts={'scope':'Prepared own manual arm redraw for native second render. No raster, execution or approval.',
    'source_native03_sha256':sha(HERE/'candidate_original03.png'),
    'source_request03_sha256':sha(HERE/'request03.json'),
    'request04_sha256':sha(HERE/'request04.json'),'recipe04_sha256':sha(HERE/'recipe_authored04.json'),
    'own_rows_y_x0_symbols':rows,'palette':palette,'near_arm_old_points':len(oldpoints),'near_arm_new_points':len(newpoints),
    'manual_near_arm_delta':delta,'changed_positions':len(delta),
    'core_nodes_and_all_other_recipe_fields_literal':True,'cuff_palm_y41to46_literal':True,
    'new_arm_points_subset_of_prior_explicit_arm_area':True,'core_arm_opaque_overlap':0,
    'revealed_core_pixels_requiring_fill':0,'local_PNG_written':False,'service_operations':0,
    'AI_included':0,'USD':0,'approved_pose_B':False,'approved_timing_controller':False,'publication':False}
(HERE/'manual_revision04.json').write_text(json.dumps(facts,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({k:facts[k] for k in ['request04_sha256','recipe04_sha256','near_arm_old_points','near_arm_new_points','changed_positions','core_nodes_and_all_other_recipe_fields_literal','core_arm_opaque_overlap','local_PNG_written','service_operations']}))
