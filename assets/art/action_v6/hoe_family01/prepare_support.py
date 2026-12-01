"""Read/copy approved own sources; prepare exact free Workbench operations.

Pillow is used only for inspection. This script never renders or writes a PNG.
All new raster joins/edits must be downloaded from the free Workbench receipts.
"""
from pathlib import Path
from PIL import Image
import copy
import hashlib
import json
import shutil

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[3]
OLD = PROJECT / 'assets/art/action_v5'

SOURCES = {
    'right': OLD / 'hoe_east/skeleton_02/sequence/fixture.json',
    'down': OLD / 'hoe_south_north/south/cycle_01/fixture.json',
    'up': OLD / 'hoe_south_north/north/cycle_01/fixture.json',
}
VIEWS = {'right': 'east', 'down': 'south', 'up': 'north'}

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    text = json.dumps(value, ensure_ascii=False, indent=2) + '\n'
    if path.exists():
        assert path.read_text(encoding='utf-8') == text, f'Existing frozen file differs: {path}'
    else:
        path.write_text(text, encoding='utf-8')

def res(path):
    return 'res://' + path.relative_to(PROJECT).as_posix()

def local(path):
    return PROJECT / path.removeprefix('res://')

def copy_exact(src, dst):
    dst.parent.mkdir(parents=True, exist_ok=True)
    if not dst.exists():
        shutil.copyfile(src, dst)
    assert sha(src) == sha(dst)

def main():
    provenance = []
    for direction, fixture_path in SOURCES.items():
        fixture = json.loads(fixture_path.read_text(encoding='utf-8'))
        clip = fixture['actors']['hero']['families']['hoe']['directions'][direction]
        tool = fixture['equipment']['hoe']['starter'][VIEWS[direction]]
        out = HERE / 'body' / direction
        out.mkdir(parents=True, exist_ok=True)
        view_id = direction + '_' + VIEWS[direction]
        dataset = 'BL01102_hoe_family01_' + direction + '_support01'
        derived = copy.deepcopy(clip)
        derived['dataset_id'] = dataset
        derived['review_status'] = 'pending'
        derived['registration_offset'] = clip.get('registration_offset', [0, 0])
        derived['source_fixture'] = res(fixture_path)
        derived['source_fixture_sha256'] = sha(fixture_path)
        derived['historical_body_review'] = 'accepted pilot; current Main tile/free-use transfer gate pending'
        paths = []
        if direction == 'right':
            body_src = local(clip['frames'][0]['layers'][0]['path'])
            hands_src = local(clip['frames'][0]['layers'][1]['path'])
            body = Image.open(body_src).convert('RGBA')
            hands = Image.open(hands_src).convert('RGBA')
            assert body.size == hands.size == (320, 192)
            patch = []
            for y in range(hands.height):
                for x in range(hands.width):
                    c = hands.getpixel((x, y))
                    if c[3]:
                        assert c == body.getpixel((x, y))
                        patch.append([x, y, '#' + bytes(c).hex(), '#00000000'])
            copy_exact(hands_src, out / 'layers01/hands_front.png')
            write(out / 'body_base_changes.json', [{'operation': 'patch_pixels', 'layer': 'image', 'frames': [1], 'pixels': patch, 'reason': 'Remove only literal front-hand pixels copied byte-exact to hands_front; complementary layers preserve every composed RGBA pixel.'}])
            paths = [body_src, hands_src]
            for frame in derived['frames']:
                frame['layers'][0]['path'] = res(out / 'layers01/body_base.png')
                frame['layers'][1]['path'] = res(out / 'layers01/hands_front.png')
        else:
            paths = [local(frame['layers'][0]['path']) for frame in clip['frames']]
            assert len(paths) == 15
            assert all(Image.open(p).size == (96, 112) for p in paths)
            write(out / 'join_request.json', {'operation': 'literal_join', 'columns': 4, 'as': 'sheet', 'sources': [res(p) for p in paths], 'expected_canvas': [384, 448], 'cost': {'included': 0, 'usd': 0}})
            if direction == 'down':
                hands_src = local(clip['frames'][0]['layers'][1]['path'])
                hands = Image.open(hands_src).convert('RGBA')
                assert hands.size == (384, 448)
                patch = []
                for i, src in enumerate(paths):
                    body = Image.open(src).convert('RGBA')
                    ox, oy = (i % 4) * 96, (i // 4) * 112
                    for y in range(112):
                        for x in range(96):
                            c = hands.getpixel((ox+x, oy+y))
                            if c[3]:
                                assert c == body.getpixel((x, y)), (i, x, y, c)
                                patch.append([ox+x, oy+y, '#' + bytes(c).hex(), '#00000000'])
                copy_exact(hands_src, out / 'layers01/hands_front.png')
                write(out / 'body_base_changes.json', [{'operation': 'patch_pixels', 'layer': 'image', 'frames': [1], 'pixels': patch, 'reason': 'Exact complementary partition of existing approved cuffs/hands; no pose, anatomy, palette, alpha union, crop or pivot change.'}])
                paths.append(hands_src)
            for i, frame in enumerate(derived['frames']):
                crop_y = 12 if direction == 'down' else 14
                rect = [(i % 4)*96 + 16, (i // 4)*112 + crop_y, 64, 64]
                frame['layers'][0]['path'] = res(out / 'layers01/body_base.png')
                frame['layers'][0]['rect'] = rect
                if direction == 'down':
                    frame['layers'][1]['path'] = res(out / 'layers01/hands_front.png')
                    frame['layers'][1]['rect'] = rect
        for frame in derived['frames']:
            frame['tool']['view_id'] = view_id
        write(out / 'clip.json', derived)
        source_rows = [{'path': res(p), 'sha256': sha(p)} for p in dict.fromkeys([fixture_path] + paths + [local(tool['path'])])]
        write(out / 'sources.json', {'direction': direction, 'immutable_sources': source_rows, 'complementary_partition': direction != 'up', 'new_ai_jobs': 0, 'current_tile_gate': 'pending'})
        tool_meta = copy.deepcopy(tool)
        tool_meta['dataset_id'] = dataset
        tool_meta['review_status'] = 'pending'
        tool_meta['view_name'] = VIEWS[direction]
        write(out / 'tool_source_metadata.json', tool_meta)
        provenance += source_rows
        starter = HERE / 'equipment' / 'starter' / (VIEWS[direction] + '.png')
        copy_exact(local(tool['path']), starter)
    ramps = {}
    for tier in ['copper', 'iron', 'lunar']:
        source = PROJECT / f'assets/art/action_v6/mining_family01/equipment/{tier}/east_receipt.json'
        receipt = json.loads(source.read_text(encoding='utf-8'))
        ramps[tier] = {'source': res(source), 'source_sha256': sha(source), 'colors': receipt['changes'][0]['colors']}
    for direction, view in VIEWS.items():
        src = HERE / 'equipment/starter' / (view + '.png')
        image = Image.open(src).convert('RGBA')
        assert set(image.get_flattened_data()) - {(0, 0, 0, 0)} == {tuple(bytes.fromhex(c)) for c in ['242a2aff','49585dff','788c8fff','b9c8bdff','593b29ff','8b5b34ff','bd8a4eff']}
        for tier, ramp in ramps.items():
            changes = [{'operation': 'map_colors', 'layer': 'image', 'frames': [1], 'region': [0, 0, image.width-1, image.height-1], 'colors': ramp['colors'], 'reason': 'Approved Lunavale canonical '+tier+' metal ramp only. Preserve wood, dark contour, alpha, rigid geometry, both grips, edge, polygon and depth segments.'}]
            write(HERE / 'equipment' / tier / (view + '_changes.json'), changes)
    write(HERE / 'canonical_ramps.json', {'ramps': ramps, 'unmodified_outline': '#242a2aff', 'unmodified_wood': ['#593b29ff','#8b5b34ff','#bd8a4eff']})
    write(HERE / 'source_freeze.json', {'sources': list({r['path']: r for r in provenance}.values()), 'scope': 'Own approved hoe pilot sources only. No foreign bitmap/code, no mining asset changes.'})
    if not (HERE / 'ledger.json').exists():
        write(HERE / 'ledger.json', {'stage': 'hoe_family01_free_support01', 'authorization': 'Root authorized free exact partitions and three rigid hoe projections x four materials. No AI generation authorized in this stage.', 'ai_generation_limit': 0, 'included_generations_spent': 0, 'usd_spent': 0, 'paid_fallback': False, 'old_ledger': {'path': 'res://assets/art/action_v5/ledger.json', 'referenced_only': True, 'spent_not_transferred': 21, 'limit_not_transferred': 24}, 'workbench_operations': [], 'publication_status': 'pending_current_Main_tile_free_use_gate'})
    else:
        ledger = json.loads((HERE / 'ledger.json').read_text(encoding='utf-8'))
        assert ledger['stage'] == 'hoe_family01_free_support01'
        assert ledger['ai_generation_limit'] == ledger['included_generations_spent'] == ledger['usd_spent'] == 0
    print(json.dumps({'directions': list(SOURCES), 'source_files': len({r['path'] for r in provenance}), 'new_ai_jobs': 0, 'usd': 0}))

if __name__ == '__main__':
    main()
