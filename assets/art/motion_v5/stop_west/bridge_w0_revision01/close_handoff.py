"""Close the single W0 revision; source/document checks only, no gameplay."""
from pathlib import Path
import json,hashlib
from PIL import Image
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda n,x:(HERE/n).write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
assert not (HERE/'index.json').exists(),'Preserve closed review packets'
a=json.loads((HERE/'source_audit.json').read_text(encoding='utf-8'));assert not a['issues'] and a['protected3538_RGBA_exact'] and a['delta_to_retained']['RGBA_changed']==91
closed=[]
for folder,h in [('bridge_w0_pilot01','746fa4197c869c52140c3bab02dfdce0ef445c4801fdf57d01c5cebd7da7c1c1'),('bridge_mask_w0_plan01','6f53652ba7d799c6141246c291d0f14ba46c4fef1c64f57e6d7d87b1ba940935'),('bridge_w0_revision_plan02','fa62792ec8164b81c77c20c1dd1cf78e2c32e5002d8fe8aa90ef366600a9aa6d')]:
    base=HERE.parent/folder;p=base/'index.json';assert sha(p)==h
    rows=json.loads(p.read_text(encoding='utf-8'))['files'];changed=[r['path'] for r in rows if sha(base/r['path'])!=r['sha256']];assert not changed
    closed.append({'folder':folder,'index_sha256':sha(p),'files_checked':len(rows),'changed':changed})
e=json.loads((HERE/'exports_manifest.json').read_text(encoding='utf-8'));assert all(sha(HERE/r['local'])==r['sha256'] for r in e['exports'])
project=sha(ROOT/'project.godot');known='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06'
gif=Image.open(HERE/'animation_original.gif')
dump('final_provenance.json',{'scope':'single free orientation revision source delivery only, no static/terminal/controller approval inherited',
    'image_id':'ded926e6-9b4e-495c-a36a-eb35dc806e2b','source_id':'049086ca-5b51-4c2e-8710-823f9b5614b1','original_png_sha256':sha(HERE/'revision_original.png'),
    'closed_packets_preserved':closed,'project_godot_sha256_observed':project,'matches_known_user_project_hash':project==known,'project_not_written':True,
    'note':'One observed project hash, not a new global runtime/import baseline. Only this authoring directory was written.',
    'single_creative_edit_call':True,'delta_to_retained':a['delta_to_retained'],'delta_to_W0':a['delta_to_W0'],'protected3538_exact':True,
    'cost_included':0,'cost_USD':0,'balance_before':841,'balance_after':841,'GIF_preview_frames':getattr(gif,'n_frames',1),'GIF_not_a_cycle':True,
    'Godot_import_GPU_controller_W4_or_normal_edits':False,'no_third_revision':True})
files=[{'path':str(p.relative_to(HERE)).replace('\\','/'),'sha256':sha(p),'bytes':p.stat().st_size} for p in sorted(HERE.rglob('*')) if p.is_file() and p.name!='index.json' and p.suffix!='.pyc' and '__pycache__' not in p.parts]
dump('index.json',{'scope':'one free W0 orientation revision, original exports and static diagnostics; coordination/independent verdict separate','files':files})
print(json.dumps({'files':len(files),'index_sha256':sha(HERE/'index.json'),'closed_preserved':[(r['folder'],r['files_checked']) for r in closed],'project_matches_known':project==known,'cost':0}))
