"""Metadata-only isolated starter fixture. Never edits PNGs or production data."""
import argparse
import copy
import hashlib
import json
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / 'assets/art/action_v6/mining_northeast_lowered_pilot01/integration03/profile_pending01.json'
BASE_SHA = '59858d453d49fc41a59b4ff92dd54a82de9588cc57995f20daac1102683687ec'
VIEWS = {'down_right': 'SE', 'down_left': 'SW', 'up_right': 'NE', 'up_left': 'NW', 'left': 'W', 'right': 'E'}

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def resource(path):
    return 'res://' + path.resolve().relative_to(ROOT).as_posix()

def disk(path):
    if not path.startswith('res://assets/art/') or '..' in path or '\\' in path:
        raise ValueError('Bounded art path required')
    result = (ROOT / path.removeprefix('res://')).resolve()
    result.relative_to(ROOT)
    return result

def build(folder, direction):
    folder = folder.resolve()
    folder.relative_to(ROOT / 'assets/art/action_v6')
    output = folder / 'fixture_pending01.json'
    receipt_output = folder / 'fixture_pending01_build_receipt.json'
    if output.exists() or receipt_output.exists():
        raise FileExistsError('Use a new revision; never overwrite a fixture')
    if digest(BASE) != BASE_SHA:
        raise ValueError('Literal body baseline changed')
    receipt_path = folder / 'tool01/receipt01.json'
    receipt = json.loads(receipt_path.read_text(encoding='utf-8'))
    source = folder / 'tool01/source01.png'
    png = source.read_bytes()
    if png[:16] != b'\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR':
        raise ValueError('Native PNG required')
    width, height, depth, color = struct.unpack('>IIBB', png[16:26])
    if (width, height, depth, color) != (200, 56, 8, 6) or digest(source) != receipt['png_sha256']:
        raise ValueError('Receipt must bind native 5x40x56 RGBA atlas')
    if len(receipt['frames']) != 5 or len(receipt['working_edges']) != 5:
        raise ValueError('Five frames and edges required')
    baseline = json.loads(BASE.read_text(encoding='utf-8'))
    literal = baseline['directions'][direction]
    clip = copy.deepcopy(literal['clip'])
    dataset = f'BL01105_{VIEWS[direction]}_Lunavale_starter01'
    clip.update(dataset_id=dataset, review_status='pending', rigid_trajectory='')
    equipment, sources = {}, {}
    for index, (key, frame) in enumerate(zip(['load', 'advance', 'contact', 'settle', 'recover'], clip['frames'], strict=True)):
        original = literal['clip']['frames'][index]
        view_id = VIEWS[direction].lower() + '_' + key
        view = copy.deepcopy(baseline['equipment']['starter'][original['tool']['view_id']])
        rect = [index * 40, 0, 40, 56]
        if receipt['frames'][index]['rect'] != rect:
            raise ValueError('Source slots differ from receipt')
        view.update(id=dataset+'_'+key, dataset_id=dataset, review_status='pending', path=resource(source), rect=rect,
                    grip_primary=receipt['grip_primary'], grip_secondary=receipt['grip_secondary'], working_edge=receipt['working_edges'][index])
        frame['tool']['view_id'] = view_id
        equipment[view_id] = view
        for field in ['layers', 'sockets', 'palm_provenance', 'start_phase']:
            if frame[field] != original[field]:
                raise ValueError('Literal body metadata changed')
        for layer in frame['layers']:
            path = layer['path']
            actual = digest(disk(path))
            if actual != baseline['source_hashes'][path]:
                raise ValueError('Body source changed')
            sources[path] = actual
    sources[resource(source)] = digest(source)
    idle = 'res://assets/art/motion_v3/hero/idle/' + direction + '.png'
    sources[idle] = digest(disk(idle))
    fixture = dict(schema_version=1, dataset_id=dataset, actor='hero', family='pickaxe', direction=direction,
                   tier='starter', tier_index=0, review_status='pending', duration_seconds=literal['duration_seconds'],
                   contact_seconds=literal['contact_seconds'], idle_path=idle, clip=clip, equipment=equipment, source_hashes=sources,
                   provenance=dict(body_profile_path=resource(BASE), body_profile_sha256=BASE_SHA,
                                   tool_receipt_path=resource(receipt_path), tool_receipt_sha256=digest(receipt_path)),
                   scope='One own starter projection candidate; literal body/rig. No family or production changes.',
                   artistic_cycle_approval=False, rig_approval=False, approved_contact=False,
                   approved_for_isolated_Main_playtest=False, approved_complete_family=False, publication=False)
    with output.open('x', encoding='utf-8', newline='\n') as stream:
        stream.write(json.dumps(fixture, ensure_ascii=False, indent=2)+'\n')
    build_receipt = dict(builder=resource(Path(__file__)), builder_sha256=digest(Path(__file__)),
                         fixture_path=resource(output), fixture_sha256=digest(output), base_sha256=BASE_SHA,
                         source_hashes=sources, PNG_edited=False, engine_executed=False, publication=False)
    with receipt_output.open('x', encoding='utf-8', newline='\n') as stream:
        stream.write(json.dumps(build_receipt, indent=2)+'\n')
    print(json.dumps(build_receipt))

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder', type=Path)
    parser.add_argument('direction', choices=VIEWS)
    args = parser.parse_args()
    build(ROOT / args.folder, args.direction)
