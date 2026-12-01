"""Finalize reviewed hoe metadata without changing runtime actors/equipment."""
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).resolve().parent.parent
SOURCE=ROOT/'assets/art/action_v6/hoe_family02/full_review03/profile_prepared03.json'
OUT=ROOT/'assets/art/action_v6/hoe_family02/full_approved04'
DOC=ROOT/'docs/evidence/e1_hoe_publication_20261030'
NORMAL=ROOT/'assets/art/action_v5/manifest.json'
SOURCE_SHA='b10d72df0cb59f8c9498fd7f04c3e524058a3b39d0556a122d70e7776abcf466'
EMPTY_SHA='3d60269f59a20143cda14ea30a4a59d3f4e6edf09124ef0f0b649481e0dbf0f3'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def require(ok,message):
 if not ok:raise RuntimeError(message)
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def ref(p):return 'res://'+p.relative_to(ROOT).as_posix()
def write(p,value):
 require(not p.exists(),'Preserve existing artifact: '+str(p))
 p.parent.mkdir(parents=True,exist_ok=True)
 with p.open('x',encoding='utf-8',newline='\n') as f:json.dump(value,f,ensure_ascii=False,indent=2);f.write('\n')
def run():
 approval_path=DOC/'coordination_acceptance01.json';approval=read(approval_path)
 require(approval.get('approved_for_controlled_normal_activation') is True and approval.get('complete_entries')==32,'Complete coordination acceptance required')
 require(approval.get('profile_sha256')==SOURCE_SHA and sha(SOURCE)==SOURCE_SHA,'Exact reviewed runtime profile required')
 gate=ROOT/approval['independent_gate']['path'];require(sha(gate)==approval['independent_gate']['sha256'],'Independent gate changed')
 require(sha(NORMAL)==EMPTY_SHA,'Normal catalog changed; no overwrite')
 source=read(SOURCE);frozen=read(SOURCE.parent/'source_freeze03.json')
 for entry in frozen['sources']:
  require(sha(ROOT/entry['path'][6:])==entry['sha256'],'Prepared03 input changed: '+entry['path'])
 for path,digest in source['source_hashes'].items():require(sha(ROOT/path[6:])==digest,'Original PNG changed: '+path)
 require(len(source['source_hashes'])==52,'Exact52 PNG family required')
 require(not OUT.exists(),'Approved04 already exists; preserve it')
 runtime_keys=['schema_version','camera_profile_id','pixel_density_profile_id','actors','equipment','source_hashes']
 release={key:source[key] for key in runtime_keys}
 release['hoe_release']={'family_id':source['hoe_release']['family_id'],'entry_count':32,'directions':source['hoe_release']['direction_order'],'tiers':source['hoe_release']['tiers'],'status':'complete_family_validated_for_controlled_activation','prepared_source':{'path':ref(SOURCE),'sha256':SOURCE_SHA},'independent_gate':approval['independent_gate'],'coordination_acceptance':{'path':ref(approval_path),'sha256':sha(approval_path)},'runtime_policy':'All actors,equipment,sourcehashes,camera,density andschema literal prepared03. Only release/provenance metadata finalized; no artwork,poses,clocks,rigs,grips or game rules changed.'}
 profile=OUT/'profile_approved04.json';write(profile,release)
 for key in runtime_keys:require(release[key]==source[key],'Runtime field changed: '+key)
 old=ROOT/'tests/test_hoe_family_integrated03.gd';new=ROOT/'tests/test_hoe_family_integrated04.gd'
 text=old.read_text(encoding='utf-8')
 replacements={'res://assets/art/action_v6/hoe_family02/full_review03/profile_prepared03.json':ref(profile),'res://assets/art/action_v6/hoe_family02/full_review03/source_freeze03.json':ref(OUT/'source_freeze04.json'),'res://tests/test_hoe_family_integrated03.gd':ref(new)}
 for before,after in replacements.items():require(before in text,'Missing literal harness path '+before);text=text.replace(before,after)
 require(not new.exists(),'Preserve existing harness04');new.write_text(text,encoding='utf-8',newline='\n')
 pins={entry['path']:entry['sha256'] for entry in frozen['sources']}
 for path in [SOURCE,SOURCE.parent/'source_freeze03.json',old,profile,new,Path(__file__),approval_path,gate]:pins[ref(path)]=sha(path)
 freeze={'schema':'lv_complete_hoe_release04_source_freeze','scope':'Exact canonical03 runtime with finalized metadata. No normalmanifest pin here: controlled activation is verified before/after each native run. This is an explicit source cohort, not a universal transitive closure.','sources':[{'path':path,'sha256':digest} for path,digest in sorted(pins.items())]};write(OUT/'source_freeze04.json',freeze)
 write(DOC/'release_preparation04.json',{'normal_activated':False,'runtime_keys_literal':runtime_keys,'profile':{'path':ref(profile),'sha256':sha(profile)},'harness':{'path':ref(new),'sha256':sha(new)},'freeze':{'path':ref(OUT/'source_freeze04.json'),'sha256':sha(OUT/'source_freeze04.json')},'normal_before_sha256':sha(NORMAL),'remaining':'Independent metadata bridge review; commit all52sourcePNGs and exactCore; controllednormalactivation; production no-injection matrix; required regressions; final checkpoint.'})
 print(json.dumps({'profile_sha256':sha(profile),'freeze_entries':len(pins),'normal_activated':False}))
if __name__=='__main__':run()
