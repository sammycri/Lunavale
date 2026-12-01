"""Recover immutable remote pixels; prepare exact subset commands, no painting."""
from pathlib import Path
import hashlib
import json
import requests
from PIL import Image

HERE=Path(__file__).resolve().parent
IMAGE_ID='6b113175-1da5-41ce-ad8c-6ad87fb6d4e0'
URL='https://api.pixellab.ai/mcp/pixel-tools/'+IMAGE_ID+'/image.png'
destination=HERE/'composite.png'
assert not destination.exists(),'Do not overwrite source'
response=requests.get(URL,timeout=60)
response.raise_for_status()
destination.write_bytes(response.content)
image=Image.open(destination).convert('RGBA')
assert image.size==(64,64)
request=json.loads((HERE/'request.json').read_text())
arm_points={(x,y) for x,y,color in request['arm_pixels']}
front=arm_points & {(x,y) for l,t,r,b in request['front_regions_inclusive'] for y in range(t,b+1) for x in range(l,r+1)}
parts={name:{(x,y) for x,y,color in points} for name,points in request['part_pixels'].items()}
for name,keep in [('arms',arm_points),('hands_front',front)]:
    changes=[]
    for y in range(64):
        for x in range(64):
            rgba=image.getpixel((x,y))
            if rgba[3] and (x,y) not in keep:
                changes.append([x,y,'#'+bytes(rgba).hex(),'#00000000'])
    command=[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':changes,
              'reason':'Exact G1 anatomical '+name+' subset; retain original RGBA, no new pixels.'}]
    (HERE/(name+'_request.json')).write_text(json.dumps({'source_id':IMAGE_ID,'changes':command,'included':0,'usd':0},indent=2)+'\n')
download={'source_id':IMAGE_ID,'url':URL,'sha256':hashlib.sha256(destination.read_bytes()).hexdigest(),'canvas':[64,64],
          'included':0,'usd':0,'part_requests':['arms_request.json','hands_front_request.json']}
(HERE/'download.json').write_text(json.dumps(download,indent=2)+'\n')
print(json.dumps(download))
