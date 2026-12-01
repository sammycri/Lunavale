"""Freeze authored clothing evidence. Does not edit normal assets or run Godot."""
from pathlib import Path
import json,copy,hashlib,shutil
B=Path(__file__).resolve().parent;ROOT=B.parents[4]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,d):p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
contract=json.loads((ROOT/'assets/art/motion_v5/stop_south/pose7/retake02/contract.json').read_text(encoding='utf-8'))
frames=[]
for n in (2,3):
 frame=copy.deepcopy(contract['endpoint_frame'])
 frame['path']='res://'+str((B/f'candidates/stop_raw{n}.png').relative_to(ROOT)).replace('\\','/')
 frames.append(dict(source_raw=n,frame=frame,source=f'assets/art/motion_v5/stop_south/pose7/retake02/source_frames/{n:02}.png',clothing_only=True))
write(B/'candidate_stop_frames.json',dict(status='Clothing candidates only. No duration/selection/controller approval.',actor_scale_height=56,frames=frames,registration_policy='Raw PNGs derive from once-registered generation reference. Fixed registration0,0, pivot32,60 and64canvas retained; do not apply run0,4 again.'))
ledger=json.loads((B/'ledger.json').read_text(encoding='utf-8'))
for d in ledger['decisions']:
 if d['id']=='family01-authorship':
  d['status']='Complete; coordination accepted static clothing set after reading boards'
  d['scope']='Authoring acceptance only for clothing on all8run poses and2stop derivatives. Raw2/3 acting, timing and controller remain unaccepted.'
 if d['id']=='family01-temporal':
  d['status']='Root focused Main capture in progress; no result certified in this dossier'
  d['scope']='Separate docs/evidence/e1_south_clothing_input_20261021. Root reported native import and25headless checks; final GPU review remains separate. This authoring dossier does not claim temporal/controller approval.'
if not any(d['id']=='family01-coordination-static' for d in ledger['decisions']):
 ledger['decisions'].append(dict(id='family01-coordination-static',status='Accepted as complete clothing candidate by root',scope='Read original/candidate native boards. Does not approve raw2/3 acting, a stop controller,56other release combinations,normal publication or complete animation family.'))
write(B/'ledger.json',ledger)
readme=(B/'README.md').read_text(encoding='utf-8')
readme=readme.replace('**autoria concluída; revisão estática independente pendente**','**autoria e preservação concluídas; conjunto de roupa estático aceito pela coordenação**')
readme=readme.replace('O autor desta extensão não substitui esse próximo parecer independente.','O aceite veio da coordenação após leitura das pranchas; o autor desta extensão não aprovou independentemente a própria arte. A atuação dos raw2/3 permanece sem aceite.')
readme=readme.replace('Faltam revisão estática da coordenação e a tomada focal futura','Falta o parecer temporal da tomada focal separada')
readme=readme.replace('A parada exige seu próprio gate temporal depois.','A coordenação iniciou a captura em `docs/evidence/e1_south_clothing_input_20261021`; seu resultado não é certificado por este dossiê de autoria. A parada exige seu próprio gate temporal depois.')
for before,after in [('compara36.864','compara 36.864'),('confirma495','confirma 495'),('fontes de64px','fontes de 64 px'),('aproximada47/56','aproximada 47/56'),('de79fontes','de 79 fontes')]:readme=readme.replace(before,after)
(B/'README.md').write_text(readme,encoding='utf-8')
sources=json.loads((B/'sources.json').read_text(encoding='utf-8'))
refs=[v['path']for v in sources['sources']]+[sources['accepted_run7'],'assets/art/motion_v3/hero/dash/down/07.png','assets/art/motion_v3/hero/idle/down/00.png','assets/art/motion_v3/catalog.json','assets/art/motion_v3/actions.json','assets/art/motion_v4/catalog.json','assets/art/motion_v5/catalog.json','scripts/actor_motion_catalog.gd','docs/evidence/e1_locomotion_wardrobe_review_20261021/audit.json','docs/evidence/e1_locomotion_wardrobe_review_20261021/index.json','project.godot']
snap=[]
(B/'source_snapshot').mkdir(parents=True,exist_ok=True)
(B/'source_snapshot'/'.gdignore').write_text('\n',encoding='utf-8')
for p in refs:
 src=ROOT/p;dst=B/'source_snapshot'/'payload'/p;dst.parent.mkdir(parents=True,exist_ok=True);before=sha(src);shutil.copyfile(src,dst);after=sha(src)
 assert before==after==sha(dst),(p,'source changed while freezing')
 snap.append(dict(path=p,sha256=before,snapshot=str(dst.relative_to(B)).replace('\\','/')))
for v in sources['sources']:assert sha(ROOT/v['path'])==v['sha256']
assert sha(ROOT/'project.godot')=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06'
write(B/'source_freeze.json',dict(scope='Conclusion snapshot for assigned normal originals/catalog provenance and historical wardrobe files, not invented global before baseline. Source copies in sources/ were taken before Workbench edits and match sources.json. Historical79 audit remains unmodified.',sources=snap,all_snapshot_source_disk_equal=True))
files=[]
for p in sorted(B.rglob('*')):
 if p.is_file()and p!=B/'index.json'and p.suffix!='.import'and'__pycache__'not in p.parts:
  files.append(dict(path=str(p.relative_to(B)).replace('\\','/'),bytes=p.stat().st_size,sha256=sha(p)))
write(B/'index.json',dict(status='Frozen clothing candidate authorship; normal publication/temporal gates separate',count=len(files),scope='Exact source/recipe/receipt/candidate/board/doc closure index. Godot-generated.import metadata excluded.',files=files))
print(json.dumps(dict(indexed_files=len(files),frozen_sources=len(snap),snapshots_equal=True,project_preserved=True)))
