"""Emit own-source data URLs for free Workbench only; no raster writes."""
from pathlib import Path
import base64
import json
import sys

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[3]

def data(path):
    return 'data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode('ascii')

mode, *args = sys.argv[1:]
if mode == 'equipment':
    tier, view = args
    src = HERE / 'equipment/starter' / (view + '.png')
    changes = json.loads((HERE / 'equipment' / tier / (view + '_changes.json')).read_text(encoding='utf-8'))
    print(json.dumps({'source': data(src), 'changes': changes}))
elif mode == 'right':
    fixture = json.loads((PROJECT / 'assets/art/action_v5/hoe_east/skeleton_02/sequence/fixture.json').read_text(encoding='utf-8'))
    path = fixture['actors']['hero']['families']['hoe']['directions']['right']['frames'][0]['layers'][0]['path']
    changes = json.loads((HERE / 'body/right/body_base_changes.json').read_text(encoding='utf-8'))
    print(json.dumps({'source': data(PROJECT / path.removeprefix('res://')), 'changes': changes}))
elif mode == 'join':
    direction = args[0]
    req = json.loads((HERE / 'body' / direction / 'join_request.json').read_text(encoding='utf-8'))
    print(json.dumps({'sources': [data(PROJECT / p.removeprefix('res://')) for p in req['sources']]}))
elif mode == 'down_changes':
    print((HERE / 'body/down/body_base_changes.json').read_text(encoding='utf-8'))
else:
    raise ValueError(mode)
