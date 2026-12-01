"""Close author handoff/index after reading coordination's separate Main proof."""
from pathlib import Path
import json,hashlib
B=Path(__file__).resolve().parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,d):p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
ledger=json.loads((B/'ledger.json').read_text(encoding='utf-8'))
for d in ledger['decisions']:
 if d['id']=='family01-temporal':
  d['status']='Coordination accepted restricted visual clothing in Main; author technical handoff complete'
  d['scope']='Separate root capture:182 checks/117 frames, all8run poses, idle/walk/run transitions.40source snapshots and media verified by author. Root is independent artistic reviewer; author does not independently approve own pixels. No stop acting/controller approval.'
  d['reference']='main_capture_author_note.md; main_capture_review.json; docs/evidence/e1_south_clothing_input_20261021/gpu01'
 if d['id']=='family01-coordination-static':
  d['scope']='Independent root review accepted clothing candidate only. Does not approve raw2/3 acting, any S stop controller,56remaining release combinations, complete animation family or E1.'
ledger['normal_publication']='Pending coordination decision after author handoff; this folder never modifies normal source/catalog/runtime.'
write(B/'ledger.json',ledger)
readme=(B/'README.md').read_text(encoding='utf-8')
start=readme.index('Falta o parecer temporal')
end=readme.index('\n\nDecisões',start)
readme=readme[:start]+('A coordenação concluiu a captura focal separada de corrida S, walk S e idle em `docs/evidence/e1_south_clothing_input_20261021` e comunicou aceite visual restrito à roupa. O handoff técnico do autor está em `main_capture_author_note.md`: 182 checks reportados, 117 PNGs, todas as oito poses de corrida visíveis e 40 fontes/snapshots conferidos. Isso não é um segundo aceite artístico independente da própria autoria. Nenhum novo Godot/GPU foi executado por este autor. A parada exige seu próprio gate temporal; a atuação dos raw2/3 continua pendente. A publicação normal será uma decisão subsequente da coordenação. A auditoria histórica de 79 fontes permanece intacta e não foi reescrita como baseline desta autoria.')+readme[end:]
(B/'README.md').write_text(readme,encoding='utf-8')
note=(B/'main_capture_author_note.md').read_text(encoding='utf-8')
for a,b in [('em1×/3×','em 1×/3×'),('Os60quadros','Os 60 quadros'),('verifica117PNGs','verifica 117 PNGs'),('e40fontes','e 40 fontes'),('reporta182checks','reporta 182 checks'),('Há60quadros','Há 60 quadros'),('tem384×384,117frames,30fps,3,9s','tem 384×384, 117 frames, 30 fps, 3,9 s'),('crop4×nearest','crop 4× nearest'),('de60Hz','de 60 Hz'),('viewport960×540','viewport 960×540'),('a30fps','a 30 fps'),('em(800,300.25)','em (800,300.25)'),('de64combinações','de 64 combinações')]:note=note.replace(a,b)
(B/'main_capture_author_note.md').write_text(note,encoding='utf-8')
audit=json.loads((B/'audit.json').read_text(encoding='utf-8'))
for r in audit['results']:assert sha(B/r['candidate'])==r['candidate_sha256']
assert sha(B/'candidates/run7.png')==audit['run7']['sha256']
assert sha(B/'candidate_run_down.json')=='6bcc7ff18ba7c7956cd7f43ce98cf07568f68d110d559ed3f386a5510b40764b'
files=[]
for p in sorted(B.rglob('*')):
 if p.is_file()and p!=B/'index.json'and p.suffix!='.import'and'__pycache__'not in p.parts:
  files.append(dict(path=str(p.relative_to(B)).replace('\\','/'),bytes=p.stat().st_size,sha256=sha(p)))
write(B/'index.json',dict(status='Closed authoring handoff; coordination accepts static and Main clothing. Normal publication and stop gates separate.',count=len(files),scope='Exact source/recipe/receipt/candidate/board/doc closure index; source_freeze records20originals/provenance. Godot-generated.import metadata excluded.',files=files))
print(json.dumps(dict(indexed_files=len(files),candidate_clip_unchanged=True,all10_candidate_pngs_unchanged=True,index_sha256=sha(B/'index.json'))))
