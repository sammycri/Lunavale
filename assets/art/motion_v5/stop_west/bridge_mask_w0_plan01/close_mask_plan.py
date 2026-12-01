"""Close a proposed permission map; no sprite/gameplay or runtime inspection."""
from pathlib import Path
import json,hashlib
from PIL import Image
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda name,x:(HERE/name).write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
assert not (HERE/'index.json').exists(),'Preserve closed proposals'
c=json.loads((HERE/'mask_contract.json').read_text(encoding='utf-8'))
allowed={tuple(p) for p in c['allowed_pixels']};allpixels={(x,y) for y in range(64) for x in range(64)}
protected={(x,s['y']) for s in c['protected_scanlines_exact_complement'] for x in range(s['x_inclusive'][0],s['x_inclusive'][1]+1)}
assert allowed|protected==allpixels and not allowed&protected
assert len(allowed)==558 and len(protected)==3538
source=Image.open(HERE/'references/W0.png').convert('RGBA')
digest=hashlib.sha256(bytes(v for p in sorted(protected,key=lambda p:(p[1],p[0])) for v in source.getpixel(p))).hexdigest()
assert digest==c['protected_current_RGBA_sha256']
for info,copy in [(c['source'],'W0'),(c['reference_idle'],'idle'),(c['comparison_W4'],'W4_comparison_only')]:
    assert sha(ROOT/info['path'])==info['sha256']==sha(HERE/f'references/{copy}.png')
guards=[('assets/art/motion_v5/stop_west/diagnostic01','index.json','509182b8101b6f91ddbb1a569ea77e9ba657773f5206f0b322d297f305c2331c'),
        ('docs/evidence/e1_pickaxe_remaining_views_inventory_20261021','index.json','ad0a99a1fbd6184897f97b3b064a22e173501e69250cc4a91ce660340396e7ed'),
        ('assets/art/action_v5/pickaxe_south/rig_plan01','index.json','d8e2da39cc6a7319062a3a9fcad75289c0d3911ca0f3bf856d282526ee4a5e09')]
preserved=[]
for folder,index,expected in guards:
    base=ROOT/folder;p=base/index;assert sha(p)==expected
    rows=json.loads(p.read_text(encoding='utf-8'))['files'];changes=[r['path'] for r in rows if sha(base/r['path'])!=r['sha256']]
    assert not changes
    preserved.append({'path':folder+'/'+index,'sha256':sha(p),'files_checked':len(rows),'changes':changes})
dump('definition_audit.json',{'scope':'permission-set/source/document integrity only; no new pose, anatomical judgment or gameplay tests',
    'allowed':len(allowed),'protected':len(protected),'exact_canvas_partition':True,'protected_original_RGBA_digest_matches':True,
    'source_copies_exact':True,'closed_packets_preserved':preserved,'new_game_pixels':0,'Workbench_jobs_Godot_GPU_imports_runtime_or_catalog_edits':False})
files=[{'path':str(p.relative_to(HERE)).replace('\\','/'),'sha256':sha(p),'bytes':p.stat().st_size} for p in sorted(HERE.rglob('*')) if p.is_file() and p.name!='index.json' and p.suffix!='.pyc' and '__pycache__' not in p.parts]
dump('index.json',{'scope':'Exact proposed W0 edit-mask/acting plan only, no painting authorization','files':files})
print(json.dumps({'files':len(files),'index_sha256':sha(HERE/'index.json'),'allowed':len(allowed),'protected':len(protected),'prior_packets':[(x['files_checked'],len(x['changes'])) for x in preserved]}))
