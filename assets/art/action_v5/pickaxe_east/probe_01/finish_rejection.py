from pathlib import Path
import json,hashlib,shutil
ROOT=Path(__file__).resolve().parents[5];HERE=Path(__file__).resolve().parent;OUT=HERE.parent/'evidence/probe_01_rejected'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
result=json.loads((OUT/'result.json').read_text(encoding='utf-8'));assert result['sources_stable']
rows=[]
for res,expected in result['sources_before'].items():
 source=ROOT/res[6:];assert sha(source)==expected,res
 target=OUT/'source_snapshot'/res[6:];target.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(source,target);assert sha(target)==expected
 rows.append({'source':res,'sha256':expected,'snapshot':str(target.relative_to(OUT)).replace('\\','/'),'byte_equal':True})
(OUT/'snapshot_report.json').write_text(json.dumps({'captured_sources':len(rows),'all_byte_equal':True,'sources':rows,'diagnostic_sha256':sha(OUT/'diagnostic_1x.png'),'result_sha256':sha(OUT/'result.json')},indent=2)+'\n',encoding='utf-8')
print('Rejected probe diagnostic frozen;'+str(len(rows))+' exact snapshots')
