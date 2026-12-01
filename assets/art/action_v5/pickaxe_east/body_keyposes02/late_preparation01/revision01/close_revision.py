"""Compare the four-pixel derivative to its frozen original, preserve all findings."""
from pathlib import Path
import hashlib,json
import numpy as np
from PIL import Image
HERE=Path(__file__).resolve().parent;OLD=HERE.parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
permission=json.loads((HERE/'permission_before_submission.json').read_text())
allowed={tuple(p['xy']) for p in permission['allowed_clear_pixels']}
rows=[]
for name in ('core','near_arm','far_arm','arms','body','primary_front','free_palm'):
    a=np.array(Image.open(OLD/(name+'.png')).convert('RGBA'))
    b=np.array(Image.open(HERE/(name+'.png')).convert('RGBA'))
    ys,xs=np.where(np.any(a!=b,axis=2));changed={(int(x),int(y)) for x,y in zip(xs,ys)}
    expected=allowed if name in ('far_arm','arms','body','free_palm') else set()
    rows.append({'source':name+'.png','changed_pixels':[{'xy':[x,y],'before':a[y,x].tolist(),'after':b[y,x].tolist()} for x,y in sorted(changed)],
                 'exact_expected_mask':changed==expected,'outside_permission':sorted(changed-allowed),
                 'core_RGBA_entire_preserved':np.array_equal(a,b) if name=='core' else None})
z_old=np.load(OLD/'body_layers_original.npz');z_new=np.load(HERE/'body_layers_original.npz')
npz_rows=[]
for key in z_old.files:
    a,b=z_old[key],z_new[key];ys,xs=np.where(np.any(a[0]!=b[0],axis=2))
    changed={(int(x),int(y)) for x,y in zip(xs,ys)}
    expected=allowed if key=='far_arm' else set()
    npz_rows.append({'layer':key,'changed_xy':sorted(changed),'expected_exact':changed==expected})
frozen=json.loads((OLD/'freeze_index.json').read_text())['files']
old_mismatches=[v['path'] for v in frozen if sha(OLD/v['path'])!=v['sha256']]
baseline=json.loads((OLD.parent/'late_preparation_proposal01/preservation_audit.json').read_text())['sources_after']
source_mismatches=[p for p,h in baseline.items() if sha(ROOT/p)!=h]
delta={'PNG_deltas':rows,'NPZ_body_deltas':npz_rows,'original_frozen_files_checked':len(frozen),
       'original_mismatches':old_mismatches,'earlier_sources_checked':len(baseline),'earlier_mismatches':source_mismatches,
       'all_exact_allowed_delta':all(r['exact_expected_mask'] for r in rows) and all(r['expected_exact'] for r in npz_rows),
       'unchanged_cuff_pixel':{'xy':[43,34],'before':list(Image.open(OLD/'far_arm.png').convert('RGBA').getpixel((43,34))),
                               'after':list(Image.open(HERE/'far_arm.png').convert('RGBA').getpixel((43,34))),
                               'now_isolated4adj_but_diagonal8adj_to_main_chain':True},
       'new_generation_jobs':0,'included':0,'usd':0}
(HERE/'delta_audit.json').write_text(json.dumps(delta,indent=2)+'\n',encoding='utf-8')
assert delta['all_exact_allowed_delta'] and not old_mismatches and not source_mismatches
print(json.dumps({'allowed_delta_exact':True,'original_files_preserved':len(frozen),'earlier_sources_preserved':len(baseline),
 'source_audit_findings':json.loads((HERE/'source_audit.json').read_text())['failed']}))
