"""Frozen one-pose capture and exact-layer audit. No image authoring."""
from pathlib import Path
import hashlib,json,re
from PIL import Image
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[5]
POSE=ROOT/'assets/art/action_v5/pickaxe_east/near_contact_phase035'

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def main():
    r=json.loads((HERE/'result.json').read_text(encoding='utf-8'))
    assert r['okay'] and r['errors']==[] and r['sources_before']==r['sources_after']
    assert len(r['sources_before'])==26
    for path,h in r['sources_before'].items():assert sha(HERE/'source_snapshot'/path.removeprefix('res://'))==h
    assert r['metrics']['valid'] and r['metrics']['primary_error']<2 and r['metrics']['secondary_error']<2
    assert r['metrics']['dynamic_tip_rounding_error']<.708
    assert r['metrics']['contact_error']>8 and r['metrics']['canonical_M25_error_intentional']
    source=Image.open(POSE/'source_body11.png').convert('RGBA')
    body=Image.open(POSE/'contact_body.png').convert('RGBA');front=Image.open(POSE/'contact_foreground.png').convert('RGBA')
    assert source.size==body.size==front.size==(64,64)
    assert body.crop((0,0,45,28)).tobytes()==source.crop((0,0,45,28)).tobytes()
    assert body.crop((0,41,64,64)).tobytes()==source.crop((0,41,64,64)).tobytes()
    changed=[(x,y)for y in range(64)for x in range(64)if body.getpixel((x,y))!=source.getpixel((x,y))]
    assert len(changed)==218 and not set(body.get_flattened_data())-set(source.get_flattened_data())
    foreground=[(x,y)for y in range(64)for x in range(64)if front.getpixel((x,y))[3]]
    assert len(foreground)==160 and all(body.getpixel(q)==front.getpixel(q)for q in foreground)
    for name in ['contact_clean_1x.png','contact_guided_1x.png']:
        with Image.open(HERE/name)as im:assert im.size==(960,540)
    for log in ['headless_attempt02.log','capture_attempt01.log']:
        assert not re.search(r'(?im)\b(?:SCRIPT ERROR|ERROR|WARNING|FAIL)\b',(HERE/log).read_text(encoding='utf-8-sig'))
    audit={'scope':'One free Ephase.35 static body, not phase.323/full-cycle/first-contact or production proof.',
        'frozen_sources':26,'source_size':[64,64],'changed_pixels':218,'exact_foreground_pixels':160,
        'head_and_legs_exact':True,'new_colors':0,'metrics':r['metrics'],
        'candidate_sha256':sha(POSE/'contact_body.png'),'foreground_sha256':sha(POSE/'contact_foreground.png'),
        'capture_sha256':sha(HERE/'contact_clean_1x.png'),'generation_cost':0,'usd':0,
        'initial_preflight_note':'First preflight emitted res-image export warnings for two already-imported sources. Result retained; candidate loader fixed, second preflight and graphic capture clean. No global editor import or exports.'}
    (HERE/'audit.json').write_text(json.dumps(audit,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(audit,ensure_ascii=False))

if __name__=='__main__':main()
