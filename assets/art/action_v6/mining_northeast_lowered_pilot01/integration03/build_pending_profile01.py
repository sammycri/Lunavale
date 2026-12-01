"""Inert until invoked by root after actual source+atlas QA. JSON-only3pixel cleanup."""
from pathlib import Path
import argparse,copy,hashlib,json
from PIL import Image
if not __debug__:raise RuntimeError('Assertions required')
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser();parser.add_argument('--qa',required=True);parser.add_argument('--qa-sha',required=True);args=parser.parse_args()
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
rgba=lambda p:Image.open(p).convert('RGBA')
pixsha=lambda im:hashlib.sha256(im.tobytes()).hexdigest()
a='assets/art/action_v6/mining_northeast_lowered_pilot01/'
basepath=root/a/'integration02/profile_pending01.json';assert sha(basepath)=='5102b5ee7028853ffccf79a4fb955e0029935b6d070d7cab0ba2247fab2674c1'
base=json.loads(basepath.read_bytes());assert base['review_status']=='pending'
qa=root/args.qa;assert qa.resolve().is_relative_to(root) and sha(qa)==args.qa_sha
q=json.loads(qa.read_bytes());assert q['approved_source_layers_and_experimental_rig'] and q['approved_for_pending_profile_build']
oldatlas='res://'+a+'atlas02/body_full.png';newatlas='res://'+a+'atlas03/body_full.png'
source=root/a/'recover04_native06/candidate01.png';assert sha(source)=='716ab166914ced487c81deb99bdb56ab2bf8a8dc0f259be2ecbefcfd70c4ffde'
old=rgba(root/oldatlas[6:]);new=rgba(root/newatlas[6:]);body=rgba(source)
assert old.size==new.size==(320,64) and body.size==(64,64)
assert pixsha(body)=='55c046cc6987d2c2fa9ba141c6525ad78c8788a8f634ec08630fcf27a1709cc1'
assert body.getbbox()==(20,6,50,60) and sum(body.getpixel((x,y))[3]>0 for y in range(64) for x in range(64))==1032
changed=[(x,y) for y in range(64) for x in range(320) if old.getpixel((x,y))!=new.getpixel((x,y))]
assert changed==[(298,51),(299,51),(300,51)]
assert all(old.getpixel(p)==(6,3,3,255) and new.getpixel(p)==(0,0,0,0) for p in changed)
assert new.crop((256,0,320,64)).tobytes()==body.tobytes()
assert all(new.crop((i*64,0,(i+1)*64,64)).tobytes()==old.crop((i*64,0,(i+1)*64,64)).tobytes() for i in range(4))
assert len({pixsha(new.crop((i*64,0,(i+1)*64,64))) for i in range(5)})==5
assert pixsha(old)==base['source_pixel_hashes'][oldatlas]
frozen={basepath.relative_to(root).as_posix():sha(basepath),args.qa:args.qa_sha,source.relative_to(root).as_posix():sha(source),newatlas[6:]:sha(root/newatlas[6:]),Path(__file__).resolve().relative_to(root).as_posix():sha(Path(__file__).resolve())}
for name,h in base['source_hashes'].items():
 assert sha(root/name[6:])==h;frozen[name[6:]]=h
reviewed={ref['path'].removeprefix('res://'):ref['sha256'] for ref in q['evidence_refs']}
assert reviewed[newatlas[6:]]==sha(root/newatlas[6:]) and reviewed[source.relative_to(root).as_posix()]==sha(source)
for ref in q['evidence_refs']:
 name=ref['path'].removeprefix('res://');p=root/name;assert p.resolve().is_relative_to(root)
 assert sha(p)==ref['sha256'] and (name not in frozen or frozen[name]==ref['sha256']);frozen[name]=ref['sha256']
for name in ['project.godot','assets/art/action_v6/mining_publication.json','scripts/main.gd','scripts/world.gd','scripts/game_state.gd','scripts/dungeon_persistence.gd','scripts/semantic_motion.gd','scripts/semantic_renderer.gd','scripts/review/mining_family.gd']:
 frozen[name]=sha(root/name)
assert frozen['project.godot']=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06'
assert frozen['assets/art/action_v6/mining_publication.json']=='dc0eaa816b06d3cae50b14b24bf61a4e2ad78594cf62672f0a0d6f42c5a74033'
lineage=dict(scope='Only3orphanbodypixels removed; every rig,clock,hand and equipment field literal.',base=dict(path='res://'+basepath.relative_to(root).as_posix(),sha256=sha(basepath)),source=dict(path='res://'+source.relative_to(root).as_posix(),sha256=sha(source)),atlas=dict(path=newatlas,sha256=sha(root/newatlas[6:])),actual_source_atlas_QA=dict(path='res://'+args.qa,sha256=args.qa_sha),removed_native_pixels=[[42,51],[43,51],[44,51]],removed_atlas_pixels=[list(p) for p in changed],unchanged_native_RGBA=4093,rig_and_palms_literal=True,visual_cycle_approved=False,publication=False)
candidate=copy.deepcopy(base);candidate['family_id']='BL01105_mining_northeast_recovery_cleanup01';candidate['review_status']='pending'
clip=candidate['directions']['up_right']['clip']
for frame in clip['frames']:
 assert len(frame['layers'])==1 and frame['layers'][0]['path']==oldatlas
 frame['layers'][0]['path']=newatlas
clip['revision']+=1;clip['provenance']['northeast_orphan_cleanup03']=copy.deepcopy(lineage)
candidate['provenance']['northeast_orphan_cleanup03']=copy.deepcopy(lineage)
candidate['source_hashes'].pop(oldatlas);candidate['source_hashes'][newatlas]=sha(root/newatlas[6:])
candidate['source_pixel_hashes'].pop(oldatlas);candidate['source_pixel_hashes'][newatlas]=pixsha(new)
candidate['source_hashes']=dict(sorted(candidate['source_hashes'].items()));candidate['source_pixel_hashes']=dict(sorted(candidate['source_pixel_hashes'].items()))
assert candidate['equipment']==base['equipment'] and sum(map(len,candidate['equipment'].values()))==68
assert all(v==base['directions'][d] for d,v in candidate['directions'].items() if d!='up_right')
for before,after in zip(base['directions']['up_right']['clip']['frames'],clip['frames']):
 check=copy.deepcopy(after);check['layers'][0]['path']=oldatlas;assert check==before
assert len(candidate['source_hashes'])==len(candidate['source_pixel_hashes'])==45
required={layer['path'] for v in candidate['directions'].values() for frame in v['clip']['frames'] for layer in frame['layers']}
required.update(v['path'] for views in candidate['equipment'].values() for v in views.values());assert required==set(candidate['source_hashes'])
assert all(sha(root/name)==h for name,h in frozen.items())
dest=root/a/'integration03';dest.mkdir(exist_ok=True);p=dest/'profile_pending01.json';audit=dest/'profile_pending01_assembly_audit.json';assert not p.exists() and not audit.exists()
encoded=(json.dumps(candidate,ensure_ascii=False,indent=2)+'\n').encode()
report=dict(scope='Pending metadata only;3pixel body cleanup, no rig/clock/damage changes or visual acceptance.',profile_sha256=hashlib.sha256(encoded).hexdigest(),profile_path='res://'+p.relative_to(root).as_posix(),source_hashes_before=frozen,source_hashes_after={n:sha(root/n) for n in frozen},builder_sha256=sha(Path(__file__).resolve()),source_count=45,equipment_definition_count=68,equipment_entirely_literal=True,other_seven_directions_literal=True,all_NE_frames_literal_except_atlas_path=True,actual_atlas_RGBA_delta=[list(v) for v in changed],lineage=lineage,publication=False)
assert report['source_hashes_before']==report['source_hashes_after']
with audit.open('xb') as f:f.write((json.dumps(report,indent=2)+'\n').encode())
with p.open('xb') as f:f.write(encoded)
print(json.dumps(dict(profile=p.relative_to(root).as_posix(),sha256=report['profile_sha256'],source_count=45,equipment_definitions=68,external_pins=len(frozen),only_visible_delta_pixels=3,publication=False)))
