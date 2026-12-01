"""Persist exact Workbench-rendered PNG bytes, then verify metadata. No raster editing."""
from pathlib import Path
from urllib.request import urlopen
from PIL import Image
import argparse,json,hashlib,io,re
p=argparse.ArgumentParser();p.add_argument('direction');p.add_argument('name',choices=['body_base','hands_front','source_clean']);a=p.parse_args();here=Path(__file__).resolve().parent/a.direction
receipt=here/('cleanup01_receipt.json' if a.name=='source_clean' else 'layers/'+a.name+'_receipt.json');r=json.loads(receipt.read_text());s='\n'.join(c['text'] for c in r['content'] if c['type']=='text');iid=re.search(r'image_id:\s*([a-f0-9-]{36})',s).group(1)
match=re.search(r'download (https://api\.pixellab\.ai/mcp/pixel-tools/[^\s]+)',s);assert match,s[-600:]
url=match.group(1).rstrip('/:')+'/image.png'
with urlopen(url,timeout=60) as response:data=response.read()
im=Image.open(io.BytesIO(data));assert im.size==(320,64) and im.format=='PNG'
out=here/(a.name+'01.png' if a.name=='source_clean' else 'layers/'+a.name+'.png')
if out.exists():assert out.read_bytes()==data,'Refuse overwriting a different derivative'
else:out.write_bytes(data)
meta={'image_id':iid,'url':url,'path':str(out),'sha256':hashlib.sha256(data).hexdigest(),'canvas':[320,64],'download_unmodified':True}
(out.parent/(out.stem+'_download.json')).write_text(json.dumps(meta,indent=2)+'\n');print(json.dumps(meta))
