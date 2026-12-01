"""Download completed original own PixelLab frames. Never resize, recolor or redraw."""
from pathlib import Path
from urllib.request import urlopen
from PIL import Image
import io,json,hashlib,argparse
p=argparse.ArgumentParser();p.add_argument('direction');p.add_argument('--take',default='01');args=p.parse_args()
folder=Path(__file__).resolve().parent/args.direction
result=json.loads((folder/f'completion{args.take}.json').read_text(encoding='utf-8'))['structuredContent']
assert result['status']=='completed' and result['frames']==5
target=folder/f'raw{args.take}';target.mkdir(exist_ok=True);records=[]
for index,url in enumerate(result['download_urls']):
 with urlopen(url,timeout=60) as response:data=response.read()
 path=target/f'{index:02}.png'
 if path.exists():assert path.read_bytes()==data,'Never replace a different source'
 else:path.write_bytes(data)
 im=Image.open(io.BytesIO(data));assert im.format=='PNG' and im.size==(64,64)
 rgba=im.convert('RGBA');records.append({'index':index,'path':str(path),'sha256':hashlib.sha256(data).hexdigest(),'bbox':rgba.getbbox(),'alpha_values':sorted(set(rgba.getchannel('A').tobytes())),'opaque_colors':len({c for c in rgba.getdata() if c[3]}),'raw_unmodified':True})
manifest={'job_id':result['job_id'],'asset':result.get('asset'),'charged_included':result.get('charged_generations'),'frames':records,'status':'raw_unreviewed_no_masks'}
(target/'downloads.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'direction':args.direction,'job_id':result['job_id'],'frames':len(records),'charged':result.get('charged_generations')}))
