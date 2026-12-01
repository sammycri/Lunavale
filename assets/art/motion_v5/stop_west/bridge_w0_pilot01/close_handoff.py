"""Close one retained Workbench source and diagnostics, no gameplay execution."""
from pathlib import Path
import hashlib,json
from PIL import Image
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda name,x:(HERE/name).write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
assert not (HERE/'index.json').exists(),'Do not rewrite a closed pilot'
mask=HERE.parent/'bridge_mask_w0_plan01';mp=mask/'index.json'
assert sha(mp)=='6f53652ba7d799c6141246c291d0f14ba46c4fef1c64f57e6d7d87b1ba940935'
m=json.loads(mp.read_text(encoding='utf-8'));changes=[r['path'] for r in m['files'] if sha(mask/r['path'])!=r['sha256']]
assert not changes
audit=json.loads((HERE/'source_audit.json').read_text(encoding='utf-8'));assert not audit['errors'] and audit['changed_pixels']==178 and audit['outside_mask_changed']==0
exports=json.loads((HERE/'exports_manifest.json').read_text(encoding='utf-8'))
assert all(sha(HERE/r['local'])==r['sha256'] for r in exports['exports'])
gif=Image.open(HERE/'animation_original.gif')
dump('final_provenance.json',{'scope':'one retained static Workbench pilot, no temporal or controller acceptance','image_id':'049086ca-5b51-4c2e-8710-823f9b5614b1',
    'original_png_sha256':sha(HERE/'pilot_original.png'),'mask_index_sha256':sha(mp),'mask_files_checked':len(m['files']),'mask_changes':changes,
    'one_creative_operation':True,'guarded_patch_pixels':178,'source_delta':{'alpha_added':49,'alpha_removed':0,'opaque_recolored':129},
    'protected_RGBA_exact':3538,'original_export_hashes_match':True,'preview_gif_frames':getattr(gif,'n_frames',1),'preview_not_a_cycle':True,
    'cost_included':0,'cost_USD':0,'balance_before':841,'balance_after':841,'art_verdict':'RETAINED: profile persists; terminal face/ear/fringe/shoulder change still concentrated at idle',
    'Godot_import_GPU_controller_or_normal_edits':False})
dump('face_reference_crop.json',{'scope':'literal source/reference nearest diagnostic only; no game-pixel editing','source_files':['source_W0.png','pilot_original.png','reference_idle.png'],
    'crop_native_inclusive':[21,14,40,27],'scale_nearest':12,'output':'face_literal_references_12x.png','registration_not_applied_to_this_crop':True})
files=[{'path':str(p.relative_to(HERE)).replace('\\','/'),'sha256':sha(p),'bytes':p.stat().st_size} for p in sorted(HERE.rglob('*')) if p.is_file() and p.name!='index.json' and p.suffix!='.pyc' and '__pycache__' not in p.parts]
dump('index.json',{'scope':'single retained W0 partial-turn pilot with original Workbench exports, not a bridge/route approval','files':files})
print(json.dumps({'files':len(files),'index_sha256':sha(HERE/'index.json'),'mask18_unchanged':True,'status':'retained','included':0,'USD':0}))
