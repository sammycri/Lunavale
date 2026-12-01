"""Recover native Workbench source packets/drawings and receipt ledger only."""
from pathlib import Path
import hashlib
import json
import re
import urllib.request
HERE=Path(__file__).resolve().parent
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
ledger=json.loads((HERE/'ledger.json').read_text(encoding='utf-8'))
for name in ['contact02','settle03']:
    folder=HERE/'body/down_right'/name
    for stage in ['native_packet','native_rig']:
        receipt=folder/(stage+'_receipt.json')
        raw=json.loads(receipt.read_text(encoding='utf-8'))
        text='\n'.join(c.get('text','')for c in raw.get('content',[]))
        is_draw=stage=='native_rig'
        tool_id=re.search(('drawing_id'if is_draw else'image_id')+r': ([a-f0-9-]+)',text).group(1)
        target=folder/(stage+'.png')
        route='/assets/south/full.png'if is_draw else'/image.png'
        if not target.exists(): urllib.request.urlretrieve('https://api.pixellab.ai/mcp/pixel-tools/'+tool_id+route,target)
        op={'kind':'free_native_rigid_draw'if is_draw else'free_literal_packet_join','key':target.relative_to(HERE).as_posix(),'image_id':tool_id,'receipt':receipt.relative_to(HERE).as_posix(),'receipt_sha256':sha(receipt),'output_sha256':sha(target),'included_generations':0,'usd':0}
        old=[r for r in ledger['workbench_operations']if r['key']==op['key']]
        if old: assert old==[op]
        else: ledger['workbench_operations'].append(op)
        print(json.dumps(op))
assert ledger['included_generations_spent']==ledger['usd_spent']==0
(HERE/'ledger.json').write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
