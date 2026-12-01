"""Only hair-source path replacement; sockets/rig remain literal and unchanged."""
from pathlib import Path
import json
HERE=Path(__file__).resolve().parent
old=HERE.parent/'cycle_pilot01/poses/phase008/fixture.json'
d=json.loads(old.read_text(encoding='utf-8'))
d['scope']='Only phase.08 hair revision in exact same four-source milestone bench. No new poseinterval/cycle or gesture acceptance.'
clip=d['actors']['hero']['families']['pickaxe']['directions']['up']
for layer in clip['frames'][0]['layers']:
    layer['path']='res://assets/art/action_v5/pickaxe_north/hair_identity_revision01/'+Path(layer['path']).name
(HERE/'fixture.json').write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8')
print('Fixture differs only source paths/scope; no rig or point changes')
