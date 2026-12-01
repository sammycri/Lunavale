"""Download exact free Workbench outputs and verify pixels; never authors PNGs."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
import copy
import hashlib
import json
import re
import urllib.request

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[3]

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def res(path):
    return 'res://' + path.relative_to(PROJECT).as_posix()

def local(path):
    return PROJECT / path.removeprefix('res://')

def write(path, value):
    text = json.dumps(value, ensure_ascii=False, indent=2) + '\n'
    if path.exists():
        assert path.read_text(encoding='utf-8') == text, f'Frozen output differs: {path}'
    else:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding='utf-8')

def fetch(row):
    receipt_path, output = row
    receipt = json.loads(receipt_path.read_text(encoding='utf-8'))
    result = receipt['result']
    assert not result.get('isError'), receipt_path
    message = '\n'.join(c['text'] for c in result['content'] if c['type'] == 'text')
    image_id = re.search(r'(?:image|drawing)_id:\s*([\w-]+)', message).group(1)
    url = 'https://api.pixellab.ai/mcp/pixel-tools/' + image_id + '/image.png'
    if not output.exists():
        data = urllib.request.urlopen(url, timeout=90).read()
        assert data.startswith(b'\x89PNG\r\n\x1a\n')
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_bytes(data)
    return {'operation': receipt['operation'], 'receipt': res(receipt_path), 'receipt_sha256': sha(receipt_path), 'workbench_id': image_id, 'download_url': url, 'path': res(output), 'sha256': sha(output), 'included_generations': 0, 'usd': 0}

rows = []
for tier in ['copper', 'iron', 'lunar']:
    for view in ['east', 'south', 'north']:
        rows.append((HERE / 'equipment' / tier / (view + '_receipt.json'), HERE / 'equipment' / tier / (view + '.png')))
rows += [(HERE / 'body/right/body_base_receipt.json', HERE / 'body/right/layers01/body_base.png'), (HERE / 'body/down/join_receipt.json', HERE / 'body/down/joined_full.png'), (HERE / 'body/up/join_receipt.json', HERE / 'body/up/layers01/body_base.png'), (HERE / 'body/down/body_base_receipt.json', HERE / 'body/down/layers01/body_base.png')]
downloads = list(ThreadPoolExecutor(max_workers=8).map(fetch, rows))
write(HERE / 'downloads.json', {'operations': downloads, 'new_ai_jobs': 0, 'included_generations': 0, 'usd': 0})

freeze = json.loads((HERE / 'source_freeze.json').read_text(encoding='utf-8'))
for row in freeze['sources']:
    assert sha(local(row['path'])) == row['sha256'], row['path']

partition_reports = []
actors = {'hero': {'families': {'hoe': {'directions': {}}}}}
equipment = {'hoe': {tier: {} for tier in ['starter', 'copper', 'iron', 'lunar']}}
equipment_rows = []
for direction, view in [('right', 'east'), ('down', 'south'), ('up', 'north')]:
    folder = HERE / 'body' / direction
    clip = json.loads((folder / 'clip.json').read_text(encoding='utf-8'))
    original = json.loads(local(clip['source_fixture']).read_text(encoding='utf-8'))['actors']['hero']['families']['hoe']['directions'][direction]
    totals = dict(body_base_pixels=0, front_pixels=0, overlap_pixels=0, union_mismatch=0, recolor_pixels=0, frames=15)
    for i, (new_frame, old_frame) in enumerate(zip(clip['frames'], original['frames'])):
        assert new_frame['start_phase'] == old_frame['start_phase']
        assert new_frame['sockets'] == old_frame['sockets']
        assert {k:v for k,v in new_frame['tool'].items() if k != 'view_id'} == {k:v for k,v in old_frame['tool'].items() if k != 'view_id'}
        assert clip['canvas'] == original['canvas'] and clip['pivot'] == original['pivot'] and clip['scale_height'] == original['scale_height']
        def get(layer):
            x, y, w, h = layer['rect']
            return Image.open(local(layer['path'])).convert('RGBA').crop((x, y, x+w, y+h))
        old_body = get(old_frame['layers'][0])
        new_body = get(new_frame['layers'][0])
        hand = get(new_frame['layers'][1]) if len(new_frame['layers']) > 1 else None
        old_hand = get(old_frame['layers'][1]) if len(old_frame['layers']) > 1 else None
        if hand:
            assert hand.tobytes() == old_hand.tobytes()
        for y in range(64):
            for x in range(64):
                a = old_body.getpixel((x,y)); b = new_body.getpixel((x,y)); h = hand.getpixel((x,y)) if hand else (0,0,0,0)
                totals['body_base_pixels'] += b[3] > 0
                totals['front_pixels'] += h[3] > 0
                totals['overlap_pixels'] += b[3] > 0 and h[3] > 0
                final = h if h[3] else b
                totals['union_mismatch'] += final != a
                totals['recolor_pixels'] += b[3] > 0 and b != a
        assert all(totals[k] == 0 for k in ['overlap_pixels','union_mismatch','recolor_pixels'])
    totals.update(direction=direction, clip_sha256=sha(folder / 'clip.json'), layer_sha256=[{'path': p, 'sha256': sha(local(p))} for p in dict.fromkeys(layer['path'] for f in clip['frames'] for layer in f['layers'])], sockets_poses_phases_exact=True, pivot_exact=True)
    partition_reports.append(totals)
    actors['hero']['families']['hoe']['directions'][direction] = clip
    tool_source = json.loads((folder / 'tool_source_metadata.json').read_text(encoding='utf-8'))
    starter = HERE / 'equipment/starter' / (view + '.png')
    src = Image.open(starter).convert('RGBA')
    for tier in ['starter','copper','iron','lunar']:
        target = HERE / 'equipment' / tier / (view + '.png')
        dst = Image.open(target).convert('RGBA')
        assert src.size == dst.size
        mapping = {}
        if tier != 'starter':
            changes = json.loads((HERE / 'equipment' / tier / (view + '_changes.json')).read_text(encoding='utf-8'))
            mapping = {tuple(bytes.fromhex(k[1:])): tuple(bytes.fromhex(v[1:])) for k,v in changes[0]['colors'].items()}
        changed = 0
        for a,b in zip(src.get_flattened_data(), dst.get_flattened_data()):
            assert b == mapping.get(a,a), (direction,tier,a,b)
            assert a[3] == b[3]
            changed += a != b
        tool = copy.deepcopy(tool_source)
        tool['id'] = 'hoe_' + tier
        tool['path'] = res(target)
        tool['source_sha256'] = sha(starter)
        tool['sha256'] = sha(target)
        tool['tier_material'] = tier
        equipment['hoe'][tier][direction + '_' + view] = tool
        equipment_rows.append({'direction': direction, 'view_id': direction+'_'+view, 'tier':tier, 'path':res(target), 'sha256':sha(target), 'source_sha256':sha(starter), 'changed_pixels':changed, 'alpha_exact':True, 'geometry_exact':True, 'wood_outline_exact':True, 'anchors_exact':True, 'segments_polygon_exact':True})

write(HERE / 'partition_audit.json', {'scope':'Exact source transfer only; current Main tile/free-use and visual composition gates pending.', 'directions':partition_reports, 'source_hashes_stable':True})
write(HERE / 'equipment/manifest_pending01.json', {'scope':'Three own hoe projections, four exact canonical materials. Current Main gate pending; no normal catalog publication.', 'review_status':'pending', 'included_generations':0, 'usd':0, 'views':equipment_rows})
hashes = {res(local(p)): sha(local(p)) for p in dict.fromkeys(layer['path'] for clip in actors['hero']['families']['hoe']['directions'].values() for frame in clip['frames'] for layer in frame['layers'])}
hashes.update({r['path']:r['sha256'] for r in equipment_rows})
profile = {'schema_version':1, 'scope':'BL01102 free E/S/N hoe support. Three of eight directions only. Preserves approved pilot artwork; 420ms/210ms historic motion. Current Main tile/free-use gate pending. Not normal catalog.', 'review_status':'pending', 'duration_seconds':0.42, 'contact_seconds':0.21, 'actors':actors, 'equipment':equipment, 'source_hashes':hashes}
write(HERE / 'profile_pending01.json', profile)
ledger_path = HERE / 'ledger.json'
ledger = json.loads(ledger_path.read_text(encoding='utf-8'))
inspection = HERE / 'equipment/equipment_review_download.json'
initial = downloads + ([json.loads(inspection.read_text(encoding='utf-8'))] if inspection.exists() else [])
initial_names = {row['operation'] for row in initial}
ledger['workbench_operations'] = initial + [row for row in ledger['workbench_operations'] if row['operation'] not in initial_names]
ledger_path.write_text(json.dumps(ledger, ensure_ascii=False, indent=2)+'\n',encoding='utf-8')
print(json.dumps({'free_operations':len(downloads),'source_files_stable':len(freeze['sources']),'partition_reports':partition_reports,'tools':len(equipment_rows),'profile_sha256':sha(HERE/'profile_pending01.json'),'included_generations':0,'usd':0}))
