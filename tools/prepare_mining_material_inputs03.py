"""Join24 real native material records; metadata only, no pixels or approvals."""
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).resolve().parent.parent
BASE=ROOT/'assets/art/action_v6/mining_lunavale_family02'
SOURCES=[('mining_lunavale_tiers03','tier_pipeline_qa01','638359541b6aa0a063fc48ee5de08b244223c7dbecb39d154101a614ea7747d7'),('mining_lunavale_tiers03_expansion01','expansion_pipeline_QA01','94ce11f9c991a32a54b74ac291312933108a095c335e209ec1ba760545c10d2c')]
def load(p):return json.loads(p.read_text(encoding='utf-8'))
def local(p):return ROOT/p.removeprefix('res://')
def pin(p):return dict(path='res://'+p.relative_to(ROOT).as_posix(),sha256=hashlib.sha256(p.read_bytes()).hexdigest())
def main():
    rows=[]
    for art,qa,digest in SOURCES:
        folder=ROOT/'assets/art/action_v6'/art
        gate=ROOT/'docs/evidence/e1_closure_20261024'/qa/'material_bytes_gate01.json'
        assert pin(gate)['sha256']==digest
        allowed=load(gate)['allowed_sources']
        for source in load(folder/'source_bindings01.json')['sources']:
            fixture=load(local(source['fixture']['path']))
            assert pin(local(source['fixture']['path']))['sha256']==source['fixture']['sha256']
            for material in source['intended_material_sources']:
                exact=[r for r in allowed if r['direction']==fixture['direction'] and r['tier']==material['tier'] and r['native_view_id']==material['native_view_id']]
                assert len(exact)==1 and exact[0]['PNG_sha256']==pin(local(material['expected_source_path']))['sha256']
                rows.append(dict(direction=fixture['direction'],tier=material['tier'],revision=3,native_view_id=material['native_view_id'],equipment_ids=[material['material_dataset_id']+'_'+frame['tool']['view_id'] for frame in fixture['clip']['frames']],bytes_gate=pin(gate),native_contract=pin(folder/source['direction']/'contract01.json')))
    assert len(rows)==24 and len({(r['direction'],r['tier']) for r in rows})==24
    target=BASE/'materials24_03.json'
    with target.open('x',encoding='utf-8',newline='\n')as file:json.dump(rows,file,indent=2);file.write('\n')
    print(json.dumps(dict(records=24,target=pin(target),PNG_files_written=0,publication=False)))
if __name__=='__main__':main()
