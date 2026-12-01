"""Bind actual independent family decisions to the existing v3 reader schema.

Metadata only. Does not grant a new artistic decision, touch normal publication,
change authority/pixels, or bypass the subsequent release preflight.
"""
from pathlib import Path
import copy
import hashlib
import json

ROOT = Path(__file__).resolve().parent.parent
INPUTS = {
    'review_profile': ('assets/art/action_v6/mining_lunavale_family02/full_review01/profile_pending01.json', 'a634958f236c29af19edfa7b1456ba6e685544bdf5c1a4d6a87419599ca2934e'),
    'independent_visual_rig': ('docs/evidence/e1_closure_20261024/full_family_final_visual_QA01/review_portable01.json', '4bf0acbb0c4de278123b5839d52219ae6af5bae7ac1a37757ddda8bdf324b3af'),
    'independent_technical': ('docs/evidence/e1_closure_20261024/full_family_matrix_QA01/technical_gate02.json', '271bbc8e6e90a63b314ab1b172b2fbe690dd6014638395a7a2538173f841dac9'),
}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def write(path, value):
    with path.open('x', encoding='utf-8', newline='\n') as output:
        json.dump(value, output, indent=2, ensure_ascii=False)
        output.write('\n')


def main():
    values, pins = {}, {}
    for name, (path, expected) in INPUTS.items():
        assert sha(ROOT / path) == expected
        values[name] = json.loads((ROOT / path).read_text(encoding='utf-8-sig'))
        pins[name] = dict(path='res://' + path, sha256=expected)
    profile = values['review_profile']
    visual, technical = values['independent_visual_rig'], values['independent_technical']
    assert profile['schema_version'] == 3 and profile['reader_id'] == 'mining_family_v3'
    assert len(profile['available_pairs']) == len(set(profile['available_pairs'])) == 32
    for key in ['approved_complete_family', 'approved_rig', 'approved_for_publication_preflight', 'publication_ready']:
        assert visual[key] is True
    for key in ['approved_M1_technical', 'approved_M3_technical', 'approved_M4_technical', 'approved_M5_focused_runtime_technical']:
        assert technical[key] is True
    assert not technical['failures'] and technical['family_id'] == visual['family_id'] == profile['family_id']
    assert visual['authority']['sha256'] == technical['authority']['sha256'] == profile['authority']['sha256']
    authority = ROOT / profile['authority']['path'].removeprefix('res://')
    assert sha(authority) == profile['authority']['sha256']
    payload = copy.deepcopy(profile)
    payload.pop('authority'); payload.pop('family_gate')
    assert payload == json.loads(authority.read_text(encoding='utf-8-sig'))
    gate_path = ROOT / 'docs/evidence/e1_closure_20261024/release_transaction01/family_gate01.json'
    folder = ROOT / 'assets/art/action_v6/mining_lunavale_family02/full_approved01'
    assert not folder.exists() and not gate_path.exists()
    gate = dict(schema='mining_family_review_gate_v3', family_id=profile['family_id'], authority_sha256=profile['authority']['sha256'], available_pairs=profile['available_pairs'], approved_for_full_family_review=True, approved_complete_family=visual['approved_complete_family'], publication_ready=visual['publication_ready'], independent_decisions=pins, actual_independent_decisions_required=True, derived_metadata_only=True, normal_publication_performed=False, scope='Exact reader envelope of actual independent32 family/rig/matrix approvals. Eligibility for approved-profile preflight only; RELEASE/selector/helper/atomic transaction and normal regression remain required.')
    write(gate_path, gate)
    approved = copy.deepcopy(profile)
    approved['family_gate'] = dict(path='res://' + gate_path.relative_to(ROOT).as_posix(), sha256=sha(gate_path))
    folder.mkdir()
    target = folder / 'profile_approved01.json'
    write(target, approved)
    write(folder / 'assembly01.json', dict(schema='real_independent_mining_family_approval_binding01', profile=dict(path='res://' + target.relative_to(ROOT).as_posix(), sha256=sha(target)), authority=profile['authority'], family_gate=approved['family_gate'], source_decisions=pins, unchanged_profile_fields_except_family_gate=True, PNG_files_written=0, production_mutations=0))
    print(json.dumps(dict(profile='res://' + target.relative_to(ROOT).as_posix(), sha256=sha(target), family_gate=approved['family_gate'], pairs=32)))


if __name__ == '__main__':
    main()
