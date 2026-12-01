"""Recover immutable Workbench pixels; make exact subset edit requests only."""
from pathlib import Path
import hashlib
import json
import requests
from PIL import Image

HERE=Path(__file__).resolve().parent
ID='aa07d3e7-c0c8-4a7c-8650-6002f17c6354'
URL='https://api.pixellab.ai/mcp/pixel-tools/'+ID+'/image.png'
path=HERE/'composite.png'
assert not path.exists(),'Preserve existing returned source'
response=requests.get(URL,timeout=60);response.raise_for_status();path.write_bytes(response.content)
image=Image.open(path).convert('RGBA')
assert image.size==(64,64)
request=json.loads((HERE/'request.json').read_text(encoding='utf-8'))
all_arms={(x,y) for x,y,color in request['arm_pixels']}
front=set(map(tuple,request['front_keep_coordinates']))
assert front<=all_arms
for name,keep in [('arms',all_arms),('hands_front',front)]:
    pixels=[]
    for y in range(64):
        for x in range(64):
            rgba=image.getpixel((x,y))
            if rgba[3] and (x,y) not in keep:pixels.append([x,y,'#'+bytes(rgba).hex(),'#00000000'])
    command=[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':pixels,
              'reason':'G0 exact '+name+' subset; retain near chain and literal G1 far pixels, no new drawing.'}]
    (HERE/(name+'_request.json')).write_text(json.dumps({'source_id':ID,'changes':command,'included':0,'usd':0},indent=2)+'\n')
(HERE/'download.json').write_text(json.dumps({'id':ID,'url':URL,'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'canvas':[64,64],'included':0,'usd':0},indent=2)+'\n')
print('G0 source recovered; exact arm/front requests saved')
