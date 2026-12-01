"""Close literal CPU proposals, never a runtime or artistic PASS."""
from pathlib import Path
from PIL import Image
import hashlib,json
ROOT=Path.cwd();B=Path(__file__).resolve().parent
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
d=json.loads((B/'resolved.json').read_text(encoding='utf-8'))
for p,digest in d['resolution_source_hashes'].items():assert sha(ROOT/p)==digest,p
for row in d['inventory']:assert sha(ROOT/row['path'].removeprefix('res://'))==row['sha256']
historic=ROOT/'docs/evidence/e1_locomotion_wardrobe_review_20261021/attempt01/catalog.json'
old=json.loads(historic.read_text(encoding='utf-8'));north=next(r for r in old['rows']if r['direction']=='up')
compared=0
for state,records in [('run',north['run']),('idle',[north['idle_endpoint']])]:
    for row in records:
        current=d['states'][state]['frames'][row['frame']]
        assert current['path']==row['path']and current['rect']==row['rect']and current['pivot']==row['pivot']and current['registration_offset']==row['registration']
        compared+=1
metrics=[]
for row in d['inventory']:
    im=Image.open(ROOT/row['path'].removeprefix('res://')).convert('RGBA');r=row['rect'];im=im.crop((r[0],r[1],r[0]+r[2],r[1]+r[3]))
    boots=[]
    for x0,x1 in [(16,32),(32,47)]:
        boots.append(max(y+row['registration_offset'][1]for y in range(42,im.height)for x in range(x0,x1)if im.getpixel((x,y))[3]))
    metrics.append(dict(state=row['state'],index=row['index'],rect_applied_before_measurement=True,registered_alpha_bottom_halves=boots,not_physical_sole_landmarks=True))
for source,adjacent in[(3,4),(7,0)]:
    candidate=json.loads((B/f'source{source}_proposal01/candidate.json').read_text(encoding='utf-8'))
    frames=candidate['clip']['frames']
    assert frames==[d['states']['run']['frames'][source],d['states']['run']['frames'][adjacent],d['states']['walk']['frames'][4],d['states']['idle']['frames'][0]]
    assert candidate['selection']['holds_ms']==[40,40,80,60]
    assert candidate['duration_seconds']==.22
audit=B/'audit.json';assert not audit.exists()
audit.write_text(json.dumps(dict(scope='CPU/read-only literal selection audit. No Godot/controller/artistic acceptance or normal publication.',unique_pngs=len({r['path']for r in d['inventory']}),resolved_frame_records=len(d['inventory']),normal_resolution_inputs=list(d['resolution_source_hashes']),source_bytes_unchanged_during_read=True,historical_actual_runtime_N_metadata_matches=compared,historical_export=dict(path=historic.relative_to(ROOT).as_posix(),sha256=sha(historic)),metrics=metrics,new_pixels=0,new_jobs=0,usd=0,proposals=[3,7]),indent=2)+'\n',encoding='utf-8')
target=B/'index.json';assert not target.exists()
files=[dict(path=p.relative_to(B).as_posix(),bytes=p.stat().st_size,sha256=sha(p))for p in sorted(B.rglob('*'))if p.is_file()and p!=target]
target.write_text(json.dumps(dict(scope='Conclusion index of CPU proposal outputs; no global runtime freeze or execution baseline.',count=len(files),files=files),indent=2)+'\n',encoding='utf-8')
print(json.dumps(dict(files=len(files),frame_records=len(d['inventory']),unique_pngs=23,historical_metadata_matches=compared,index_sha256=sha(target))))
