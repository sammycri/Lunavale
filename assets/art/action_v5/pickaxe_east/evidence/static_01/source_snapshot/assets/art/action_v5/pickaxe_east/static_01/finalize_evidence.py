"""Preserve exact inputs and read-only image crops; never author source pixels."""
from pathlib import Path
from PIL import Image
import hashlib,json,shutil
ROOT=Path(__file__).resolve().parents[5]
HERE=Path(__file__).resolve().parent
OUT=HERE.parent/'evidence/static_01'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
result=json.loads((OUT/'result.json').read_text(encoding='utf-8'))
assert result['sources_stable'] and result['sources_before']==result['sources_after'] and not result['errors']
rows=[]
for res_path,expected in result['sources_before'].items():
 source=ROOT/res_path[6:];target=OUT/'source_snapshot'/res_path[6:]
 assert sha(source)==expected, res_path
 target.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(source,target)
 assert sha(target)==expected
 rows.append({'path':res_path,'sha256':expected,'snapshot':str(target.relative_to(OUT)).replace('\\','/'),'byte_equal':True})
for supporting in ['prepare_fixture.py','finalize_evidence.py']:
 source=HERE/supporting;target=OUT/'source_snapshot'/source.relative_to(ROOT)
 target.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(source,target)
 rows.append({'path':'res://'+str(source.relative_to(ROOT)).replace('\\','/'),'sha256':sha(source),'snapshot':str(target.relative_to(OUT)).replace('\\','/'),'byte_equal':True,'role':'supporting recipe; hash collected after capture'})
image=Image.open(OUT/'contact_clean_1x.png').convert('RGBA')
image.crop((236,278,316,356)).save(OUT/'composition_crop_1x.png')
image.crop((421,278,501,356)).save(OUT/'stone_crop_1x.png')
audit={'source_files':len(rows),'all_snapshots_byte_equal':True,'capture_sources':len(result['sources_before']),'sources':rows,
 'evidence':{p.name:sha(p) for p in OUT.glob('*.png')},'result_sha256':sha(OUT/'result.json'),'generation_count':0,'included_cost':0,'usd':0}
(OUT/'snapshot_report.json').write_text(json.dumps(audit,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'snapshot_files':len(rows),'capture_sources':len(result['sources_before']),'source_matches':True,'included_generations':0}))
