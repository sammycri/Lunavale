"""Recover completed free exact Workbench operations; read and audit RGBA only."""
from pathlib import Path
from PIL import Image
import hashlib
import json
import re
import urllib.request

HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[4]
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def save_json(p,v): p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
ledger=json.loads((HERE/'ledger.json').read_text(encoding='utf-8'))
assert ledger['included_generations_spent']==ledger['usd_spent']==0
for receipt_path in sorted((HERE/'body').rglob('receipt.json')):
    receipt=json.loads(receipt_path.read_text(encoding='utf-8'))
    text='\n'.join(c.get('text','')for c in receipt.get('content',[]))
    tool_id=re.search(r'image_id: ([a-f0-9-]+)',text).group(1)
    folder=receipt_path.parent
    key=folder.relative_to(HERE).as_posix()
    record={'kind':'free_exact_body_edit','key':key,'image_id':tool_id,'receipt':receipt_path.relative_to(HERE).as_posix(),'receipt_sha256':sha(receipt_path),'included_generations':0,'usd':0,'recovery':'download existing image_id, never resubmit edit'}
    matching=[r for r in ledger['workbench_operations']if r['key']==key]
    if matching: assert matching==[record]
    else: ledger['workbench_operations'].append(record)
    # Root transferred SW ownership after the already-completed operations.
    # Its receipt is recorded once here; integration recovers/inspects its PNGs.
    if 'down_left' in key: continue
    target=folder/'candidate.png'
    if not target.exists(): urllib.request.urlretrieve('https://api.pixellab.ai/mcp/pixel-tools/'+tool_id+'/image.png',target)
    plan=json.loads((folder/'plan.json').read_text(encoding='utf-8'))
    patches=json.loads((folder/'patch.json').read_text(encoding='utf-8'))[0]['pixels']
    source=PROJECT/plan['source'].removeprefix('res://')
    old=Image.open(source).convert('RGBA');new=Image.open(target).convert('RGBA')
    assert old.size==new.size==(64,64)
    expected=list(old.getdata())
    for x,y,before,after in patches:
        assert old.getpixel((x,y))==tuple(bytes.fromhex(before[1:]))
        expected[y*64+x]=tuple(bytes.fromhex(after[1:]))
    assert list(new.getdata())==expected
    dx,dy=plan['head_translation']
    assert all(new.getpixel((x+dx,y+dy))==old.getpixel((x,y))for x,y in plan['head_source_pixels'])
    assert all(new.getpixel(tuple(p))==old.getpixel(tuple(p))for p in plan['ground_support_pixels'])
    assert new.getpixel(tuple(plan['primary']))==tuple(bytes.fromhex(plan['primary_rgba'][1:]))
    assert new.getpixel(tuple(plan['secondary']))==tuple(bytes.fromhex(plan['secondary_rgba'][1:]))
    assert set(new.getdata())<=set(old.getdata())
    guards={'candidate_sha256':sha(target),'source_sha256':sha(source),'source_hash_expected':plan['source_sha256'],'workbench_image_id':tool_id,'rgba_exact_guarded_patch':True,'head_rigid_rgba_exact':True,'ground_support_rgba_exact':True,'palms_source_rgba_exact':True,'palette_source_only':True,'alpha_values':sorted(set(c[3]for c in new.getdata())),'candidate_opaque':sum(c[3]>0 for c in new.getdata()),'pixel_changes':len(patches),'scope':'Numbers attest transfer/protections only; anatomy and tile contact await independent visual gate.'}
    assert guards['source_sha256']==guards['source_hash_expected']
    save_json(folder/'guards.json',guards)
    print(json.dumps({'key':key,**guards}))
save_json(HERE/'ledger.json',ledger)
