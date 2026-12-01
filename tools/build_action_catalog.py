"""Build non-destructive body/socket clips. All materials share these frames.

PNG files are only measured, never edited. Every direction keeps its native
canvas and its own contact key. Pour reuses low arm reach/recovery key poses.
"""
from pathlib import Path
import json
import os
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
ART=ROOT/'assets/art/motion_v3'
tracks={}; contacts={}
for name in ['sockets_reviewed.json','sockets_root.json']:
    if not (ART/name).exists(): continue
    doc=json.loads((ART/name).read_text(encoding='utf-8'))
    tracks.update(doc.get('tracks',{})); contacts.update(doc.get('contact',{}))
actor={'states':{'swing':{},'pour':{}}}
for direction, sockets in tracks.items():
    frames=[]; canvas=None
    folder=ART/'hero/swing_v3'/direction
    for index,socket in enumerate(sockets):
        source=folder/f'{index:02d}.png'
        with Image.open(source) as image:
            width,height=image.size
            if canvas is None: canvas=(width,height)
            if canvas!=(width,height): raise ValueError('Changing source canvas in '+direction)
            bottom=image.getchannel('A').point(lambda v:255 if v>128 else 0).getbbox()[3]
        pivot=[width/2,height/2+28]
        frame=dict(socket,path='res://'+source.relative_to(ROOT).as_posix(),rect=[0,0,width,height],pivot=pivot,registration_offset=[0,pivot[1]-bottom],hand_authored=True)
        assert 0<=frame['hand'][0]<width and 0<=frame['hand'][1]<height
        frames.append(frame)
    actor['states']['swing'][direction]={'frames':frames,'fps':24,'contact_frame':contacts.get(direction,{}).get('frame',5)}
    actor['states']['pour'][direction]={'frames':[frames[i].copy() for i in [0,7,6,6,6,6,7,8]],'fps':20}
manifest={'version':3,'actors':{'hero':actor}}
target=ART/'actions.json'; temp=target.with_suffix('.json.tmp')
temp.write_text(json.dumps(manifest,indent=2),encoding='utf-8'); os.replace(temp,target)
print('Authored hand tracks/action directions: '+', '.join(tracks))
