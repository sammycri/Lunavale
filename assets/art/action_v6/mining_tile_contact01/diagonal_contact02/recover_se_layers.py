"""Recover free SE complementary layers and audit exact union; no raster writes."""
from pathlib import Path
from PIL import Image
import hashlib
import json
import re
import urllib.request
HERE=Path(__file__).resolve().parent
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,v): p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
ledger=json.loads((HERE/'ledger.json').read_text(encoding='utf-8'))
assert ledger['included_generations_spent']==ledger['usd_spent']==0
out=[]
for name in ['contact02','settle03']:
    folder=HERE/'body/down_right'/name
    source=Image.open(folder/'candidate.png').convert('RGBA')
    ids={}
    for layer in ['body_base','hands_front']:
        receipt=folder/(layer+'_receipt.json')
        r=json.loads(receipt.read_text(encoding='utf-8'))
        text='\n'.join(c.get('text','')for c in r.get('content',[]))
        tool_id=re.search(r'image_id: ([a-f0-9-]+)',text).group(1);ids[layer]=tool_id
        target=folder/(layer+'.png')
        if not target.exists(): urllib.request.urlretrieve('https://api.pixellab.ai/mcp/pixel-tools/'+tool_id+'/image.png',target)
        image=Image.open(target).convert('RGBA');assert image.size==source.size==(64,64)
        expected=[source.getpixel((x,y))for y in range(64)for x in range(64)]
        for x,y,before,after in json.loads((folder/(layer+'_changes.json')).read_text(encoding='utf-8'))[0]['pixels']:
            assert expected[y*64+x]==tuple(bytes.fromhex(before[1:]))
            expected[y*64+x]=tuple(bytes.fromhex(after[1:]))
        assert [image.getpixel((x,y))for y in range(64)for x in range(64)]==expected
        key=target.relative_to(HERE).as_posix()
        op={'kind':'free_exact_complementary_layer','key':key,'image_id':tool_id,'receipt':receipt.relative_to(HERE).as_posix(),'receipt_sha256':sha(receipt),'output_sha256':sha(target),'included_generations':0,'usd':0}
        old=[r for r in ledger['workbench_operations']if r['key']==key]
        if old: assert old==[op]
        else: ledger['workbench_operations'].append(op)
    base=Image.open(folder/'body_base.png').convert('RGBA')
    hands=Image.open(folder/'hands_front.png').convert('RGBA')
    counts={'source':0,'body_base':0,'hands_front':0,'overlap':0,'loss_or_recolor':0}
    for y in range(64):
        for x in range(64):
            s=source.getpixel((x,y));b=base.getpixel((x,y));h=hands.getpixel((x,y))
            counts['source']+=bool(s[3]);counts['body_base']+=bool(b[3]);counts['hands_front']+=bool(h[3])
            counts['overlap']+=bool(b[3]and h[3]);counts['loss_or_recolor']+=(h if h[3]else b)!=s
    assert counts['overlap']==counts['loss_or_recolor']==0
    assert counts['source']==counts['body_base']+counts['hands_front']
    row={'pose':name,'source_sha256':sha(folder/'candidate.png'),'body_base_sha256':sha(folder/'body_base.png'),'hands_front_sha256':sha(folder/'hands_front.png'),'workbench_layer_ids':ids,'counts':counts,'scope':'Exact complementary partition only. Held-tool silhouette and tile contact require independent composition/Main review.'}
    write(folder/'partition_guards.json',row);out.append(row)
write(HERE/'ledger.json',ledger)
print(json.dumps(out))
