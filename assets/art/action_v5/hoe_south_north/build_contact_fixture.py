"""Prepare one native contact fixture, never a production animation.

Bitmap operations here are audits only. Existing source pixels, fixed canvas,
tool anchors and authored socket coordinates are never modified to fit.
"""
import argparse
import hashlib
import json
import math
from pathlib import Path
from PIL import Image

parser = argparse.ArgumentParser()
parser.add_argument('direction', choices=['south', 'north'])
args = parser.parse_args()
root = Path(__file__).parent
plan = json.loads((root/'plan/plan.json').read_text('utf-8'))
definition = plan['views'][args.direction]
probe = root/args.direction/'contact_probe_01'
body_path = probe/'source_frames/01.png'
overlay_path = probe/'contact_hands.png'
tool_path = root/'tools'/f'{args.direction}_starter.png'
body = Image.open(body_path).convert('RGBA')
tool = Image.open(tool_path).convert('RGBA')
assert body.size == (96, 112)
assert tool.size == tuple(definition['tool']['canvas'])
tool_definition = definition['tool']
polygons = {
    'south': [[18,71],[30,71],[29,73],[19,73]],
    'north': [[13,15],[19,15],[20,17],[15,18],[13,17]],
}
for point in [tool_definition['grip_primary'], tool_definition['grip_secondary'],
              tool_definition['working_edge'], *polygons[args.direction]]:
    assert tool.getpixel(tuple(point))[3] == 255, ('nonopaque tool anchor', point)
primary = definition['contact_primary_hand']
secondary = definition['contact_secondary_hand']
edge = [primary[i]+tool_definition['working_edge'][i]-tool_definition['grip_primary'][i] for i in (0,1)]
assert math.dist(edge, definition['work_point_native']) < 1e-9
assert math.dist([primary[i]+tool_definition['grip_secondary'][i]-tool_definition['grip_primary'][i] for i in (0,1)], secondary) < 1e-9

def resource(path):
    return 'res://'+path.resolve().relative_to(Path.cwd().resolve()).as_posix()

layers = [{'path':resource(body_path), 'rect':[0,0,96,112], 'depth':0}]
audit = {'source_body_unchanged':True, 'source_body_sha256':hashlib.sha256(body_path.read_bytes()).hexdigest(),
         'canvas':[96,112], 'pivot':[48,72], 'scale_height':56,
         'hand_overlay_present':overlay_path.exists(), 'actual_anatomy_requires_independent_review':True}
if overlay_path.exists():
    overlay = Image.open(overlay_path).convert('RGBA')
    assert overlay.size == body.size
    count = 0
    for y in range(body.height):
        for x in range(body.width):
            pixel = overlay.getpixel((x,y))
            if pixel[3]:
                assert pixel == body.getpixel((x,y)), ('overlay changed source pixel', x,y)
                count += 1
    assert 0 < count < 250, count
    layers.append({'path':resource(overlay_path), 'rect':[0,0,96,112], 'depth':20})
    audit.update({'overlay_exact_subset':True, 'overlay_opaque_pixels':count,
                  'overlay_sha256':hashlib.sha256(overlay_path.read_bytes()).hexdigest()})
direction = 'down' if args.direction == 'south' else 'up'
dataset = f'hoe_{args.direction}_contact_probe_01'
clip = {'revision':1, 'dataset_id':dataset, 'review_status':'authoring_contact_probe_only',
        'contact_phase':0.5, 'contact_frame':0, 'canvas':[96,112], 'pivot':[48,72],
        'scale_height':56, 'contact_native':definition['work_point_native'],
        'frames':[{'start_phase':0, 'layers':layers,
                   'sockets':{'primary_hand':primary,'secondary_hand':secondary,'secondary_active':True},
                   'tool':{'view_id':args.direction,'visible':True,'origin':primary,'rotation':0,
                           'depth':definition['contact_tool_depth']}}]}
equipment = {'id':'hoe_starter', 'dataset_id':dataset, 'path':resource(tool_path),
             'rect':[0,0,*tool.size], 'scale_height':56, 'working_polygon':polygons[args.direction]}
equipment.update({key:tool_definition[key] for key in ['grip_primary','grip_secondary','working_edge','segments']})
fixture = {'schema_version':1,
           'scope':'One contact probe only, no cycle, gameplay or production publication. Main renderer is exercised with an in-memory authoring manifest.',
           'actors':{'hero':{'families':{'hoe':{'directions':{direction:clip}}}}},
           'equipment':{'hoe':{'starter':{args.direction:equipment}}}}
(probe/'fixture.json').write_text(json.dumps(fixture,indent=2)+'\n','utf-8')
(probe/'derivation_audit.json').write_text(json.dumps(audit,indent=2)+'\n','utf-8')
print(json.dumps({'fixture':str(probe/'fixture.json'),'direction':direction,'audit':audit}))
