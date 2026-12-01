"""Author the complete S contact figure through exact PixelLab draw commands.

No local bitmap painting, no generation, no production asset changes. The
existing own hair ramp is used as a reference, then the bowed head, pelvis,
legs, boots, elbows, forearms and palms are manually redrawn as one pose.
"""
from pathlib import Path
from copy import deepcopy
import json
import math

ROOT = Path('C:/Users/Sammy/Documents/ChatGPT/Lunavale Game')
OUT = Path(__file__).resolve().parent
old = json.loads((OUT.parent / 'manual02/workbench_input01.json').read_text())
palette = dict(old['scene']['palette'])
palette.update({
    'skinshade':'#dc6c36ff', 'skinmid':'#ea894fff',
    'skinlight':'#fdb77dff', 'skinhigh':'#f6a164ff',
    'boot':'#3d1e17ff', 'bootlight':'#62321fff',
    'bootshine':'#844424ff', 'sole':'#190a07ff',
})
def poly(points, color):
    return {'op':'polygon','points':points,'color':color}
def node(commands, layer='body'):
    return {'layer':layer,'at':[0,0],'draw':commands}

# Knees and soles are drawn for this bent pose, not old pixels hidden below it.
legs = [
    poly([[26,47],[35,47],[39,50],[40,54],[42,58],[40,61],[36,61],[34,57],[31,54],[28,57],[28,61],[23,61],[22,57],[24,52]],'strapshade'),
    poly([[26,49],[30,49],[31,52],[28,54],[26,57],[24,58],[23,56],[25,52]],'pants'),
    poly([[26,50],[28,50],[28,52],[25,55],[24,55],[25,52]],'pantlight'),
    poly([[30,49],[35,49],[37,51],[38,55],[40,58],[37,59],[35,56],[33,53],[30,52]],'pants'),
    poly([[34,50],[36,51],[36,54],[38,57],[37,58],[35,55],[33,53]],'pantlight'),
    poly([[28,53],[30,52],[31,53],[29,56],[28,59],[26,59],[27,56]],'pantshade'),
    poly([[33,52],[35,53],[36,56],[36,58],[35,58],[33,55],[31,54]],'pantshade'),
    # Left and right boot cuffs, toes and soles; two separate supports.
    poly([[24,54],[27,54],[27,57],[25,59],[23,58],[23,56]],'pantlight'),
    poly([[37,54],[39,55],[40,58],[39,60],[37,59],[36,56]],'pantlight'),
    poly([[23,57],[26,57],[27,60],[27,63],[26,64],[20,64],[20,62],[21,60]],'sole'),
    poly([[23,58],[25,58],[26,60],[26,62],[25,63],[21,63],[21,62],[22,60]],'bootlight'),
    poly([[23,59],[24,59],[24,61],[25,62],[22,62],[22,61]],'bootshine'),
    poly([[25,59],[26,60],[26,62],[25,63],[23,63],[24,62]],'boot'),
    poly([[39,57],[41,57],[42,60],[44,61],[45,63],[44,64],[38,64],[37,62],[38,60]],'sole'),
    poly([[39,58],[40,58],[41,60],[43,62],[44,62],[44,63],[39,63],[38,62],[39,60]],'bootlight'),
    poly([[39,59],[40,60],[40,61],[42,62],[40,62],[39,61]],'bootshine'),
    poly([[42,62],[44,62],[44,63],[41,63]],'boot'),
]
pelvis = [
    poly([[25,47],[35,47],[38,49],[38,52],[35,54],[31,53],[28,54],[25,52],[24,50]],'strapshade'),
    poly([[26,48],[34,48],[36,50],[35,52],[32,52],[29,51],[27,52],[25,50]],'pants'),
    poly([[26,49],[29,49],[30,50],[28,51],[26,51]],'pantlight'),
    poly([[31,50],[34,50],[35,51],[33,52],[31,52]],'pantshade'),
]
bag = [
    poly([[39,44],[42,44],[44,47],[44,52],[41,55],[38,53],[38,48]],'strapshade'),
    poly([[40,45],[42,46],[43,48],[42,52],[40,53],[39,51],[39,48]],'strap'),
    poly([[40,46],[42,47],[42,49],[40,49]],'straplight'),
]
torso = [
    # Visible upper-back/shoulder plane and short front coat plane.
    poly([[23,39],[28,38],[35,39],[40,41],[41,46],[38,50],[33,51],[27,50],[22,47],[21,43]],'ink'),
    poly([[24,40],[28,40],[29,43],[28,47],[26,48],[23,46],[22,43]],'cloth'),
    poly([[24,41],[26,41],[26,44],[24,46],[23,44]],'light'),
    poly([[27,43],[29,43],[29,47],[27,48],[26,47]],'shade'),
    poly([[35,40],[38,41],[40,44],[39,47],[36,49],[33,49],[34,45]],'cloth'),
    poly([[36,41],[38,42],[38,44],[36,46],[35,46]],'light'),
    poly([[38,46],[39,45],[38,48],[35,50],[33,49],[35,47]],'shade'),
    # The small shirt triangle is foreshortened under the bowed chin.
    poly([[29,44],[33,43],[35,45],[33,48],[30,48],[28,46]],'shirtshade'),
    poly([[30,44],[32,44],[33,46],[32,47],[30,46]],'shirt'),
    poly([[26,41],[28,41],[30,44],[34,47],[34,49],[32,49],[29,46],[26,43]],'strapshade'),
    poly([[27,42],[28,42],[30,45],[33,47],[33,48],[31,47],[29,45]],'strap'),
]
near_arm = [
    # Shoulder -> elbow -> forearm -> wrist, with a rolled sleeve break.
    poly([[22,41],[25,43],[25,47],[24,50],[24,53],[22,55],[20,53],[19,50],[20,45]],'ink'),
    poly([[22,43],[24,44],[23,48],[22,50],[23,52],[22,53],[21,52],[20,50],[21,46]],'cloth'),
    poly([[21,44],[22,44],[22,47],[21,49],[20,49],[21,46]],'light'),
    poly([[22,50],[24,52],[24,54],[23,55],[21,53]],'shade'),
    poly([[23,53],[25,54],[26,57],[28,59],[29,62],[27,64],[25,62],[24,58],[22,55]],'strapshade'),
    poly([[23,54],[24,55],[25,58],[27,60],[28,62],[27,63],[26,61],[25,58],[23,56]],'skinmid'),
    poly([[24,55],[25,57],[25,59],[27,61],[27,62],[26,60],[24,57]],'skinlight'),
    poly([[23,56],[24,59],[26,62],[26,63],[25,61],[24,58]],'skinshade'),
]
far_arm = [
    poly([[39,41],[42,43],[44,47],[45,51],[44,55],[41,57],[39,55],[41,51],[41,48],[39,45]],'ink'),
    poly([[40,43],[41,44],[43,48],[44,51],[43,54],[41,55],[40,54],[42,51],[42,48]],'cloth'),
    poly([[40,44],[41,45],[42,48],[42,50],[41,48]],'light'),
    poly([[42,53],[44,53],[43,56],[40,58],[39,56],[40,54]],'shade'),
    poly([[41,55],[43,56],[41,60],[38,63],[36,66],[34,68],[31,68],[31,65],[34,62],[37,59],[39,56]],'strapshade'),
    poly([[41,56],[42,57],[40,60],[37,63],[35,66],[33,67],[32,66],[35,63],[38,59],[40,57]],'skinmid'),
    poly([[40,57],[41,57],[39,60],[36,63],[34,66],[33,66],[35,63],[38,59]],'skinlight'),
    poly([[40,60],[41,59],[39,62],[36,65],[35,67],[34,67],[35,65],[38,62]],'skinshade'),
]
head=deepcopy(old['scene']['views']['composite']['nodes']['head']['draw'][0])
head['at']=[20,22]
# More hair crown, face pointed at the soil: eyes disappear below the fringe.
head['rows']=head['rows'][:14]+[
    '.pddohihdoiiijjmhmijdkdc.',
    '..dfchddhijjjjnhmhqidkp..',
    '..dhhokhiiijjjhmnhqccdp..',
    '...hhiqiiijjjhhhnnccuf...',
    '....hkqiiijjhhnddqxxu....',
    '.....fhqjjhhnnddxCCuf....',
    '......fhhhhdddxCCCuk.....',
    '........ddCCCCCuxk.......',
    '..........xCuxk..........',
]
assert len(set(map(len,head['rows'])))==1, list(map(len,head['rows']))
hands = [
    # Smaller drawn palms expose the supports and still wrap the exact handle.
    poly([[26,58],[28,58],[30,60],[30,62],[28,64],[26,63],[25,61]],'strapshade'),
    poly([[26,59],[28,59],[29,60],[29,62],[28,63],[26,62]],'skinmid'),
    poly([[27,59],[28,60],[28,62],[27,62],[26,61]],'skinlight'),
    poly([[31,64],[33,64],[35,66],[35,68],[33,70],[31,69],[30,67]],'strapshade'),
    poly([[31,65],[33,65],[34,66],[34,68],[33,69],[31,68]],'skinmid'),
    poly([[32,65],[33,66],[33,68],[32,68],[31,67]],'skinlight'),
]
body_nodes = {
    'legs':node(legs), 'pelvis':node(pelvis), 'bag':node(bag),
    'torso':node(torso), 'near_arm':node(near_arm), 'far_arm':node(far_arm),
    'head':node([head]),
}
palms=node(hands,'hands')
gear_nodes={k:deepcopy(v) for k,v in old['scene']['views']['equipped-review']['nodes'].items() if v['layer'] in ('gear_back','gear_front')}
for v in gear_nodes.values():
    # Workbench at is the transformed local origin, not the grip: 14+14,29+32.
    v['at'][1]-=3
recipe={
    'job':deepcopy(old['job']),
    'scene':{'palette':palette,'layers':deepcopy(old['scene']['layers']),
      'views':{
        'composite':{'nodes':dict(body_nodes,palms=palms)},
        'body-base':{'nodes':body_nodes},
        'hands-front':{'nodes':{'palms':palms}},
        'equipped-review':{'nodes':dict(gear_nodes,**body_nodes,palms=palms)},
      }},
}
for v in recipe['scene']['views'].values():
    for name,n in v['nodes'].items():
        assert '_' in name or '-' not in name
target=OUT/'workbench_input02.json'
assert not target.exists(), target
target.write_text(json.dumps(recipe,indent=2)+'\n')
contract={
    'status':'whole_pose_manual03_pending_body_and_equipped_review',
    'canvas':[64,96], 'pivot':[32,60], 'registration':[0,0],
    'primary':[28,61], 'secondary':[33,67], 'grip_vector':[5,6],
    'contact_native':[33.23114374347187,85.52825177494587],
    'head_origin':[20,22], 'head_policy':'Crown source ramp/reference; bowed lower hair/face authored, no source pixel immutability requirement.',
    'feet_policy':'Redrawn knees, ankles and two separate sole silhouettes near [20..45,57..64]; pivot fixed, feet spread2px more for clear braced support, not source pixel preservation. Collider fit still requires reviewer decision.',
    'anatomy':'Shoulders about42, hip50, knees55, soles63; shortened torso, rounded elbows, short exposed forearms and smaller gripping palms.',
    'reach_limit':'Grip is 3 native pixels closer than manual02. No claim of world contact or region coverage.',
    'equipment':'Own starter south_contact exact crop/grid/rotation; only grip translated with authored hand by -3Y, no scale/stretch/redraw.',
    'normal_publication':False, 'included_generations':0, 'usd':0,
}
(OUT/'source_contract02.json').write_text(json.dumps(contract,indent=2)+'\n')
print(json.dumps({'recipe_bytes':target.stat().st_size,'contract':contract}))
