from pathlib import Path
import concurrent.futures
import hashlib
import json
import requests

OUT=Path(__file__).resolve().parent/'render02'
OUT.mkdir(exist_ok=True)
BASE='https://api.pixellab.ai/mcp/pixel-tools/1e073109-f384-4e8d-96b5-9b44b2969cc6/'
files={
    'composite.png':'assets/composite/full.png',
    'body_base.png':'assets/body-base/full.png',
    'hands_front.png':'assets/hands-front/full.png',
    'equipped_review.png':'assets/equipped-review/full.png',
    'body_base.layers.npz':'assets/body-base/layers.npz',
    'recipe.json':'recipe.json',
}
def get(pair):
    name,path=pair
    try:
        response=requests.get(BASE+path,timeout=25)
        response.raise_for_status()
        data=response.content
        (OUT/name).write_bytes(data)
        return name,{'source':BASE+path,'bytes':len(data),'sha256':hashlib.sha256(data).hexdigest()}
    except Exception as e:
        return name,{'source':BASE+path,'failure':repr(e)}
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
    result=dict(pool.map(get,files.items()))
(OUT/'download01.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result))
