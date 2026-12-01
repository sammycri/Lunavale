"""Hash-link current own small sources/receipts, no image edits or engine."""
from pathlib import Path
from PIL import Image
import hashlib,json,re
HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[3]
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p): return 'res://'+p.relative_to(PROJECT).as_posix()
def entry(p): return {'path':res(p),'sha256':sha(p)}
def save(p,v): p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
ledger_path=HERE/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
for revision in ['01','02']:
    for name,kind in [('family_comparison','free_literal_four_material_join'),('family_6x','readonly_literal_sixfold_inspection')]:
        rp=HERE/(name+revision+'_receipt.json')
        rr=json.loads(rp.read_text(encoding='utf-8'))
        text='\n'.join(c.get('text','')for c in rr['content'])
        image_id=re.search(r'image_id: ([a-f0-9-]+)',text).group(1)
        output=HERE/(('family_native'if name=='family_comparison'else'family_6x')+revision+'.png')
        op={'kind':kind,'revision':revision,'image_id':image_id,'receipt':res(rp),'receipt_sha256':sha(rp),'output':res(output),'output_sha256':sha(output),'included_generations':0,'usd':0}
        old=[o for o in ledger['workbench_operations']if o['kind']==kind and o.get('revision')==revision]
        if old: assert old==[op]
        else: ledger['workbench_operations'].append(op)
assert ledger['included_generations_spent']==ledger['usd_spent']==0 and not ledger['paid_fallback']
selected=[PROJECT/'assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json',HERE/'copper/take01/variant_pending01.json',HERE/'iron/take01/variant_pending01.json',HERE/'crystal/take02/variant_pending02.json']
definitions=[json.loads(p.read_text(encoding='utf-8'))for p in selected]
sources=[PROJECT/v['path'].removeprefix('res://')for v in definitions]
group=Image.open(HERE/'family_native02.png').convert('RGBA');assert group.size==(160,40)
for i,p in enumerate(sources):
    im=Image.open(p).convert('RGBA');assert im.size==(40,40)
    assert all(im.getpixel((x,y))==group.getpixel((i*40+x,y))for y in range(40)for x in range(40))
for row in json.loads((HERE/'source_freeze01.json').read_text(encoding='utf-8'))['sources']:
    assert sha(PROJECT/row['path'].removeprefix('res://'))==row['sha256']
artifacts=[]
for kind,take in [('copper','take01'),('iron','take01'),('crystal','take02')]:
    folder=HERE/kind/take
    for name in ['source.png','layers.npz','recipe_server.json','receipt.json']:
        artifacts.append(entry(folder/name))
    authored=folder/'recipe_authored02.json'if take=='take02'else HERE/kind/'recipe_authored01.json'
    artifacts.append(entry(authored))
bundle={'kind':'nonruntime_small_resource_family_handoff','scope':'Four1x1 candidate definitions for root opt-in compiler/Main review only. Copper/iron sources favorable natively; crystal02 awaiting nativeQA at freeze. No large resources, generator/save, normalcatalog or automatic approval.','review_status':'pending actualMain metal/spark/contact/cycle','order':['stone','copper','iron','crystal'],'variant_paths':[res(p)for p in selected],'variant_file_hashes':{res(p):sha(p)for p in selected},'definitions':definitions,'source_hashes':{res(p):sha(p)for p in sources},'technical_native_sheet':entry(HERE/'family_native02.png'),'native_sheet_all_four_RGBA_exact':True,'literal6x':entry(HERE/'family_6x02.png'),'selected_artifacts':artifacts,'retained_history':{'crystal_take01':res(HERE/'crystal/take01/source.png'),'reason':'NativeQA retained shared-root vertical pillar/container reading; no source overwrite.','prior_comparison':res(HERE/'family_native01.png')},'included_AI_generations':0,'usd':0,'engine_executed':False}
save(HERE/'technical_bundle02.json',bundle)
ledger['stage']='small_family02_sources_frozen_pending_nativeQA_and_Main'
ledger['retained_materials']=[{'kind':'crystal','take':1,'reason':'NativeQA rejected nearlyvertical pillars/sharedroot band/hostcontainer; original PNG/NPZ/recipes retained.'}]
ledger['selected_source_metadata']=[entry(p)for p in selected[1:]]
ledger['selected_handoff']=entry(HERE/'technical_bundle02.json')
save(ledger_path,ledger)
print(json.dumps({'technical_bundle_sha256':sha(HERE/'technical_bundle02.json'),'ledger_sha256':sha(ledger_path),'operations':len(ledger['workbench_operations']),'four_material_sheet_RGBA_exact':True,'source_hashes':bundle['source_hashes'],'included_AI_generations':0,'usd':0}))
