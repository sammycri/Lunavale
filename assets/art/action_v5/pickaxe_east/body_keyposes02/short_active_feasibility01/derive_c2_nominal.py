"""CPU geometry/raster diagnostics, never a body edit or anatomical certificate."""
import hashlib
import json
import math
from pathlib import Path
from PIL import Image

ROOT = Path.cwd()
OUT = Path(__file__).resolve().parent
TARGET = OUT / 'nominal_c2.json'
assert not TARGET.exists(), 'Preserve previous nominal analysis.'
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
current = json.loads((OUT/'result02.json').read_text(encoding='utf-8-sig'))
prior = json.loads((OUT/'result01.json').read_text(encoding='utf-8-sig'))
assert current['source_stable'] and not current['mismatches']
for path, digest in current['sources_before'].items():
    local = ROOT / path.removeprefix('res://')
    snap = OUT/'bridge02_snapshot/payload'/path.removeprefix('res://')
    assert sha(local) == sha(snap) == digest, path

scale = 47/56
rotation = math.radians(75)
rot = lambda p: (p[0]*math.cos(rotation)-p[1]*math.sin(rotation), p[0]*math.sin(rotation)+p[1]*math.cos(rotation))
edge_from_grip = rot((10,-23))
palm = (32+16/scale-edge_from_grip[0], 60-12/scale-edge_from_grip[1])
delta = rot((0,-8))
second = (palm[0]+delta[0], palm[1]+delta[1])
distance = lambda a,b: math.hypot(a[0]-b[0],a[1]-b[1])
arms = {}
for name,shoulder,elbow,old_hand,new_hand in [
    ('near',(29,33),(27,38.5),(30,37),palm),
    ('far',(36,33),(40.5,36.5),(37.7274066,34.9294476),second),
]:
    upper = distance(shoulder,elbow)
    fore = distance(elbow,old_hand)
    direct = distance(shoulder,new_hand)
    arms[name] = dict(shoulder_visual_center=shoulder, elbow_visual_center=elbow,
        old_hand=old_hand, proposed_hand=new_hand, projected_upper=upper,
        projected_forearm=fore, old_projected_sum=upper+fore,
        new_direct_distance=direct, margin_if_old_projected_lengths_frozen=upper+fore-direct,
        fixed_bone_landmarks=False,
        source='Author message 2026-10-21: centers of raster volumes 5-7px; arms_c in prepare_static_edits.py, not fixed skeletal lengths.')

fixture = json.loads((OUT.parent/'main_holds01/fixture.json').read_text(encoding='utf-8-sig'))
tool_path = ROOT/fixture['equipment']['pickaxe']['starter']['carry_whole']['path'].removeprefix('res://')
tool = Image.open(tool_path).convert('RGBA')
bottom = -math.inf
for y in range(tool.height):
    for x in range(tool.width):
        if tool.getpixel((x,y))[3]:
            for vx,vy in ((x,y),(x+1,y),(x+1,y+1),(x,y+1)):
                q = rot((vx-24,vy-9))
                bottom = max(bottom, -12+q[1]*scale)

prior_cases={(c['kind'],c['rate'],c['lane'],c['case']):c for c in prior['cases']}
recovered=[]
for c in current['cases']:
    p=prior_cases[(c['kind'],c['rate'],c['lane'],c['case'])]
    old_hit = bool(p.get('geometry_hit',p.get('new_geometry_hit',p.get('contact',{}).get('allowed',False))))
    if c['new_geometry_hit'] and not old_hit:
        recovered.append(dict(kind=c['kind'],historical_rate_label=c['rate'],lane=c['lane'],case=c['case'],contact_elapsed=c['contact']['contact_elapsed']))
assert len(recovered)==9, recovered
times=[c['contact']['contact_elapsed'] for c in current['cases'] if c['new_geometry_hit']]
inputs=[OUT/'result01.json',OUT/'result02.json',OUT/'screen_bridge.gd',Path(__file__),OUT.parent/'prepare_static_edits.py',OUT.parent/'C1/arms.png',OUT.parent/'D2/arms.png',tool_path]
result=dict(scope='Nominal CPU diagnostics only; no new body, input, LOS, current-rate or controller acceptance.',
    source_hashes={str(p.relative_to(ROOT)).replace('\\','/'):sha(p) for p in inputs},
    contacts=108,expected_outside_misses=36,disagreements=0,recovered_from_screen01=recovered,
    contact_elapsed_min=min(times),contact_elapsed_max=max(times),
    primary_native=palm,secondary_native=second,scale=scale,rotation_degrees=75,
    arms=arms,tool_opaque_pixel_quad_floor_clearance_world=-bottom,
    floor_clearance_scope='All four corners of every opaque tool pixel, continuous 75deg transform. Raster snapping and body occlusion not tested.',
    anatomical_approval=False,required='Own authored C2 arms/body continuity. Near projected chain exceeds old estimated raster chain by about 0.2px: do not stretch an assumed fixed bone rig or treat socket locations as hands.')
TARGET.write_text(json.dumps(result,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print(json.dumps({k:result[k] for k in ('contacts','expected_outside_misses','disagreements','primary_native','secondary_native','arms','tool_opaque_pixel_quad_floor_clearance_world')},indent=2))
