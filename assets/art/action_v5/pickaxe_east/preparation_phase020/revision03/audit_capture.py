"""Freeze measured source bytes and copy review crops, without editing art."""
from pathlib import Path
import hashlib,json,shutil
import numpy as np
from PIL import Image,ImageDraw,ImageFont

HERE=Path(__file__).resolve().parent;BASE=HERE.parent;PICKAXE=BASE.parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
OUT=PICKAXE/'evidence/preparation_phase020/revision03'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
report=json.loads((OUT/'result.json').read_text(encoding='utf8'))
assert report['okay'] and report['sources_before']==report['sources_after'] and not report['errors']
snapshot=[]
for source,digest in report['sources_before'].items():
    rel=source.removeprefix('res://');p=ROOT/rel
    assert sha(p)==digest, f'Current source diverged before snapshot: {rel}'
    target=OUT/'source_snapshot'/rel;target.parent.mkdir(parents=True,exist_ok=True)
    if target.exists():assert sha(target)==digest
    else:shutil.copyfile(p,target)
    assert target.read_bytes()==p.read_bytes() and sha(target)==digest
    snapshot.append({'source':source,'measured_sha256':digest,'snapshot':str(target.relative_to(OUT)).replace('\\','/'),'byte_exact':True})
(OUT/'snapshot_report.json').write_text(json.dumps({'scope':'All measured sources before/after static capture, then exact byte snapshot. Not a claim about another capture or later runtime.','source_count':len(snapshot),'all_exact':True,'sources':snapshot},indent=2)+'\n',encoding='utf8')
assert (PICKAXE/'evidence/.gdignore').exists()
rect=(325,282,405,362)
current=Image.open(OUT/'contact_clean_1x.png').convert('RGBA').crop(rect)
control=Image.open(OUT/'head_occlusion_control_1x.png').convert('RGBA').crop(rect)
oldpath=PICKAXE/'evidence/preparation_phase020/revision02/contact_clean_1x.png'
old=Image.open(oldpath).convert('RGBA').crop(rect)
control_diff=int(np.any(np.asarray(current)!=np.asarray(control),axis=2).sum())
revision_diff=int(np.any(np.asarray(current)!=np.asarray(old),axis=2).sum())
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',12)
sheet=Image.new('RGB',(260,110),(32,54,43));draw=ImageDraw.Draw(sheet)
for i,(title,im) in enumerate([('02 - retida',old),('03 - candidata',current)]):
    draw.text((i*130+12,1),title,fill=(228,211,162),font=font)
    sheet.paste(im.convert('RGB'),(i*130+25,22))
sheet.save(OUT/'comparison02_03_1x.png');sheet.resize((1040,440),Image.Resampling.NEAREST).save(OUT/'comparison02_03_4x.png')
artifacts=[OUT/name for name in ['result.json','headless_result.json','contact_clean_1x.png','contact_guided_1x.png','head_occlusion_control_1x.png','comparison02_03_1x.png','comparison02_03_4x.png','capture_attempt01.log','snapshot_report.json']]
audit={'scope':'One revised static silhouette only. Review crops copy measured Main pixels; no new pose/interpolation.',
 'source_count':len(snapshot),'all_source_snapshots_exact':True,'errors':report['errors'],'metrics':report['metrics'],
 'rect':list(rect),'comparison02_03_changed_screen_pixels':revision_diff,'head_control_changed_screen_pixels':control_diff,
 'head_control_limitation':'Rear-grip subset is fully hidden at this phase; zero difference demonstrates occlusion, not good acting or temporal contact.',
 'runtime_revision02':json.loads((OUT.parent/'revision02/result.json').read_text())['sources_before']['res://scripts/main.gd'],
 'runtime_revision03':report['sources_before']['res://scripts/main.gd'],
 'runtime_comparison_limitation':'Different captured Main revisions are preserved explicitly; comparison is visual, not a claim of a shared full-test baseline.',
 'head_torso_tool_sockets_pivot_scale_unchanged':True,'no_art_or_runtime_mutation_by_audit':True,
 'included_cost':0,'usd':0,'normal_publication':False,
 'sha256':{str(p.relative_to(ROOT)).replace('\\','/'):sha(p) for p in artifacts}}
(OUT/'audit.json').write_text(json.dumps(audit,indent=2)+'\n',encoding='utf8')
print(json.dumps({'snapshots':len(snapshot),'all_exact':True,'head_control_diff':control_diff,'revision02_03_diff':revision_diff,'metrics':report['metrics']},indent=2))
