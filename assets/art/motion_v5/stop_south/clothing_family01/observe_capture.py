"""Read root's frozen Main capture; no execution, edits, imports or rendering."""
from pathlib import Path
from PIL import Image,ImageDraw
import json,hashlib,re
B=Path(__file__).resolve().parent;ROOT=B.parents[4]
OUT=ROOT/'docs/evidence/e1_south_clothing_input_20261021/gpu01'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
data=json.loads((OUT/'result.json').read_text(encoding='utf-8'));media=json.loads((OUT/'media_manifest.json').read_text(encoding='utf-8'))
assert data['capture']and not data['failures']and data['sources_stable']
assert data['sources_before']==data['sources_after']
sources=[]
for p,h in data['sources_before'].items():
 snap=OUT/'source_snapshot'/p.removeprefix('res://');assert sha(snap)==h
 sources.append(dict(path=p,sha256=h,snapshot_exact=True))
assert len(data['frames'])==len(media['records'])==117
run=[]
for row,rec in zip(data['frames'],media['records']):
 assert row['frame']==rec['frame']
 src=OUT/'frames'/f"{row['frame']:04}.png";assert sha(src)==rec['sha256']
 if row['motion']['state']=='run':run.append(row)
seen=sorted(set(r['sample']['frame']for r in run));assert seen==list(range(8))
wraps=sum(b['motion']['phase']<a['motion']['phase']for a,b in zip(run,run[1:]))
board=Image.new('RGB',(10*100,((len(run)+9)//10)*116),'#1d3328');draw=ImageDraw.Draw(board)
for i,row in enumerate(run):
 x=i%10*100;y=i//10*116;cx,cy,w,h=map(int,re.findall(r'-?\d+',row['crop']))
 src=Image.open(OUT/'frames'/f"{row['frame']:04}.png").convert('RGB');crop=src.crop((cx,cy,cx+w,cy+h))
 board.paste(crop,(x,y+18));draw.text((x+2,y+2),f"{row['frame']} run{row['sample']['frame']}",fill='#e4d8a5')
board.save(B/'diagnostics/main_run_sequential1x.png')
for m in media['movies']:assert sha(OUT/m['path'])==m['sha256']
record=dict(scope='Author technical reading of root independent Main capture; not a second independent artistic approval of own authored pixels.',checks_reported=data['checks'],failures=data['failures'],frames=len(data['frames']),run_captured_frames=len(run),run_poses=seen,phase_wraps_in_captured_run=wraps,first_run_phase=run[0]['motion']['phase'],last_run_phase=run[-1]['motion']['phase'],snapshot_sources=len(sources),snapshot_sources_exact=True,sources=sources,movies=media['movies'],result_sha256=sha(OUT/'result.json'),manifest_sha256=sha(OUT/'media_manifest.json'),harness_sha256=sha(OUT.parent/'observe.gd'),limits='60Hz keyboard updates/30fps capture, explicit single spawn, emptied farm obstacles/NPC/resources/exits/water; no collision/stop/discovery/save migration/device or other-facing proof. Existing walk and idle unchanged, run paths overridden only in memory.')
(B/'main_capture_review.json').write_text(json.dumps(record,indent=2)+'\n',encoding='utf-8')
print(json.dumps({k:record[k]for k in ['frames','run_captured_frames','run_poses','phase_wraps_in_captured_run','first_run_phase','last_run_phase','snapshot_sources','checks_reported']}))
