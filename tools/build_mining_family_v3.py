"""Assemble metadata and hashes from real sources; never write raster artwork."""
from pathlib import Path
from hashlib import sha256
import argparse,copy,json
import numpy as np
from PIL import Image
ROOT=Path(__file__).resolve().parent.parent
MANIFEST='docs/evidence/e1_closure_20261023/starter_family_review02/manifest_ready04.json'
MASTER='docs/evidence/e1_closure_20261023/starter_family_review02/GPU_QA01/review01.json'
ORDER=['right','down_right','down','down_left','left','up_left','up','up_right'];TIERS=['starter','copper','iron','lunar']
def local(p):return ROOT/p.removeprefix('res://')
def res(p):return 'res://'+p.relative_to(ROOT).as_posix()
def sha(p):return sha256(p.read_bytes()).hexdigest()
def load(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def pin(p):return {'path':res(p),'sha256':sha(p)}
def write(p,v):
    with p.open('x',encoding='utf-8',newline='\n')as f:json.dump(v,f,indent=2,ensure_ascii=False);f.write('\n')
def pixel(p):
    with Image.open(p)as im:a=np.array(im.convert('RGBA'))
    a[a[:,:,3]==0,:3]=0
    return sha256(a.tobytes()).hexdigest()
def build(out,materials=None,family_gate=None):
    assert out.resolve().is_relative_to((ROOT/'assets/art/action_v6/mining_lunavale_family02').resolve()),'Output must stay in the new family workspace'
    assert not out.exists(),'Fresh output directory required'
    m=load(ROOT/MANIFEST);g=load(ROOT/MASTER)
    assert sha(ROOT/MANIFEST)=='daabdfde1a589dffe203ef642609ad2ba5427140da2f87c9d151ef3fb0c0aa1a'
    assert sha(ROOT/MASTER)=='17b7fe418395c182c7e3cc7a90ca833c14b6594b6fd759e822b467616554a66c'
    assert g['approved_starter_master_visual']is True and g['manifest_sha256']==sha(ROOT/MANIFEST)
    data={'schema_version':3,'schema':'mining_family_sources_v3','reader_id':'mining_family_v3','family_id':'Lunavale_family_review03','starter_pins':{'manifest':pin(ROOT/MANIFEST),'master_gate':pin(ROOT/MASTER)},'fixture_refs':copy.deepcopy(m['entries']),'directions':{},'equipment':{'starter':{}},'available_pairs':[],'materials':{},'source_hashes':{},'source_pixel_hashes':{},'complete_four_tiers':False,'publication':False}
    fixtures={};ids=set()
    def index(p,h):
        assert sha(local(p))==h,(p,'byte mismatch')
        assert p not in data['source_hashes']or data['source_hashes'][p]==h,'hash collision'
        data['source_hashes'][p]=h;data['source_pixel_hashes'][p]=pixel(local(p))
    for row in m['entries']:
        f=load(local(row['fixture']));assert sha(local(row['fixture']))==row['fixture_sha256'];d=row['direction'];fixtures[d]=f
        data['directions'][d]={k:copy.deepcopy(f[k])for k in ['duration_seconds','contact_seconds','clip']}
        data['available_pairs'].append(d+'/starter')
        for frame in f['clip']['frames']:
            v=frame['tool']['view_id'];assert v not in data['equipment']['starter'],'view collision'
            eq=copy.deepcopy(f['equipment'][v]);assert eq['id']not in ids;ids.add(eq['id']);data['equipment']['starter'][v]=eq
            for layer in frame['layers']:index(layer['path'],f['source_hashes'][layer['path']])
            index(eq['path'],f['source_hashes'][eq['path']])
    if materials:
        material_list=load(materials);assert isinstance(material_list,list)
        for mat in material_list:
            d=mat['direction'];tier=mat['tier'];assert d in ORDER and tier in TIERS[1:]
            pair=d+'/'+tier;assert pair not in data['materials'];f=fixtures[d]
            gate=load(local(mat['bytes_gate']['path']));assert sha(local(mat['bytes_gate']['path']))==mat['bytes_gate']['sha256']
            assert gate['schema']=='mining_material_bytes_QA01'and gate['approved_for_diagnostic_body_composition']is True
            native=load(local(mat['native_contract']['path']));assert sha(local(mat['native_contract']['path']))==mat['native_contract']['sha256']
            candidates=[s for s in gate['allowed_sources']if s['direction']==d and s['tier']==tier and s['native_view_id']==mat['native_view_id']and s['revision']==mat['revision']]
            assert len(candidates)==1;source=candidates[0]
            assert source['body_fixture_sha256']==next(r['fixture_sha256']for r in m['entries']if r['direction']==d)
            assert source['body_dataset_id']==source['compositor_dataset_id']==f['clip']['dataset_id']
            assert native['direction']==d and native['fixture_sha256']==source['body_fixture_sha256']
            assert source['PNG_sha256']!=f['source_hashes'][f['equipment'][f['clip']['frames'][0]['tool']['view_id']]['path']],'starter alias'
            assert len(mat['equipment_ids'])==5
            record=copy.deepcopy(mat);record['source']=copy.deepcopy(source);data['materials'][pair]=record
            target=data['equipment'].setdefault(tier,{})
            for k,frame in enumerate(f['clip']['frames']):
                vid=frame['tool']['view_id'];assert vid not in target
                eq=copy.deepcopy(f['equipment'][vid]);eq['path']=source['PNG_path'];eq['id']=mat['equipment_ids'][k]
                assert eq['id']not in ids,'equipment id collision';ids.add(eq['id'])
                key=source['keys'][k];assert key['key']==k and key['view_id']==vid and key['rect']==eq['rect']
                target[vid]=eq
            index(source['PNG_path'],source['PNG_sha256']);data['available_pairs'].append(pair)
    data['available_pairs']=sorted(data['available_pairs'],key=lambda p:(ORDER.index(p.split('/')[0]),TIERS.index(p.split('/')[1])))
    data['complete_four_tiers']=len(data['available_pairs'])==32
    out.mkdir(parents=True);write(out/'authority01.json',data)
    profile=copy.deepcopy(data);profile['authority']=pin(out/'authority01.json');profile['family_gate']=None
    if family_gate:profile['family_gate']=pin(family_gate)
    write(out/'profile_pending01.json',profile)
    write(out/'assembly01.json',{'scope':'Metadata-only real source assembly, no runtime/art/family acceptance','authority':pin(out/'authority01.json'),'profile':pin(out/'profile_pending01.json'),'pairs':len(data['available_pairs']),'complete_four_tiers':data['complete_four_tiers'],'PNG_files_written':0,'publication':False})
    print(json.dumps({'profile':pin(out/'profile_pending01.json'),'authority':pin(out/'authority01.json'),'pairs':len(data['available_pairs'])},indent=2))
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--output',required=True);p.add_argument('--materials');p.add_argument('--family-gate');a=p.parse_args();build(local(a.output),local(a.materials)if a.materials else None,local(a.family_gate)if a.family_gate else None)
