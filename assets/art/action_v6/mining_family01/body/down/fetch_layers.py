"""Download literal south layer PNGs and prove exact complementary coverage."""
from pathlib import Path
import hashlib,json,urllib.request
from PIL import Image
HERE=Path(__file__).resolve().parent
report=dict(scope='Alpha partition only; not grip/composition/cycle approval',source_opaque=0,base_opaque=0,front_opaque=0,overlap=0,missing=0,new_pixels=0,recolor=0,files={})
layers={}
for name in ['body_base','hands_front']:
    receipt=json.loads((HERE/'layers01'/(name+'_receipt.json')).read_text(encoding='utf-8'))
    text='\n'.join(c['text'] for c in receipt['content'] if c['type']=='text')
    key=text.split('image_id: ')[1].split()[0]
    path=HERE/'layers01'/(name+'.png')
    if not path.exists():
        data=urllib.request.urlopen('https://api.pixellab.ai/mcp/pixel-tools/'+key+'/image.png',timeout=90).read()
        assert data.startswith(b'\x89PNG\r\n\x1a\n');path.write_bytes(data)
    layers[name]=Image.open(path).convert('RGBA');assert layers[name].size==(320,64)
    report['files'][name]=dict(id=key,sha256=hashlib.sha256(path.read_bytes()).hexdigest())
for i in range(5):
    source=Image.open(HERE/'raw01'/f'{i:02}.png').convert('RGBA')
    for y in range(64):
        for x in range(64):
            a=source.getpixel((x,y));b=layers['body_base'].getpixel((i*64+x,y));f=layers['hands_front'].getpixel((i*64+x,y))
            report['source_opaque']+=bool(a[3]);report['base_opaque']+=bool(b[3]);report['front_opaque']+=bool(f[3])
            report['overlap']+=bool(b[3] and f[3]);report['missing']+=bool(a[3] and not b[3] and not f[3]);report['new_pixels']+=bool(not a[3] and (b[3] or f[3]));report['recolor']+=bool((b[3] and b!=a) or (f[3] and f!=a))
assert all(report[k]==0 for k in ['overlap','missing','new_pixels','recolor']),report
assert report['source_opaque']==5467 and report['base_opaque']==4730 and report['front_opaque']==737,report
(HERE/'layers01/partition.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
print(json.dumps(report))
