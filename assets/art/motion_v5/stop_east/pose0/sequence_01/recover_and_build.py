from pathlib import Path
from PIL import Image,ImageDraw
import requests,json,hashlib
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[5]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
ids={'pre':'61f23ab9-3b8b-4db4-b9e6-55d9646251c8','post':'15102bd4-8189-4a82-8426-85a9bfe5939d'}
recipe=json.loads((HERE/'recipe.json').read_text(encoding='utf-8'));rows=[]
for row in recipe['frames']:
 name=row['name'];url='https://api.pixellab.ai/mcp/pixel-tools/'+ids[name]+'/image.png';path=HERE/(name+'.png')
 if not path.exists():
  r=requests.get(url,timeout=60);r.raise_for_status();assert r.content.startswith(b'\x89PNG');path.write_bytes(r.content)
 source=Image.open(ROOT/row['source']).convert('RGBA');actual=Image.open(path).convert('RGBA');assert source.size==actual.size==(64,64)
 changes=json.loads((HERE/(name+'_changes.json')).read_text(encoding='utf-8'));allowed={(x,y)for c in changes if c['operation']=='patch_pixels'for x,y,old,new in c['pixels']}
 diff={(x,y)for y in range(64)for x in range(64)if source.getpixel((x,y))!=actual.getpixel((x,y))};assert diff<=allowed
 assert not set(actual.getdata())-set(source.getdata())
 head_front_exact=all(actual.getpixel((x,y))==source.getpixel((x,y))for y in range(28)for x in range(26,64))
 head_top_exact=all(actual.getpixel((x,y))==source.getpixel((x,y))for y in range(23)for x in range(64));assert head_front_exact and head_top_exact
 support=True
 if name=='post':support=all(actual.getpixel((x,y))==source.getpixel((x,y))for y in range(55,59)for x in range(24,37));assert support
 rows.append({'name':name,'workbench_id':ids[name],'url':url,'sha256':sha(path),'source_sha256':sha(ROOT/row['source']),'actual_changed_pixels':len(diff),'outside_allowed_changes':0,'new_colors':0,'head_front_and_core_exact':True,'native_bbox':actual.getbbox(),'near_planted_sole_exact_to_approved02':support if name=='post'else'pre_lift_unweighted','register':[0,1]})
v4=json.loads((ROOT/'assets/art/motion_v4/catalog.json').read_text(encoding='utf-8'));v3=json.loads((ROOT/'assets/art/motion_v3/catalog.json').read_text(encoding='utf-8'))
entry=v4['actors']['hero']['states']['run']['right']['frames'][0]
exit=v3['actors']['hero']['states']['idle']['right']['frames'][0]
accepted=json.loads((HERE.parent.parent/'pose2/candidate.json').read_text(encoding='utf-8'))
rest=accepted['clip']['frames'][3];assert rest['path'].endswith('/07.png')
def local(path):
 result=json.loads(json.dumps(entry));result['path']='res://'+str(path.relative_to(ROOT)).replace('\\','/');return result
approved_path=ROOT/'assets/art/motion_v5/stop_east/pose0/revision02/intermediate_0070.png'
frames=[entry,local(HERE/'pre.png'),local(approved_path),local(HERE/'post.png'),rest,exit]
candidate={'dataset_id':'hero_stop_east_source0_local_sequence01','review_status':'pending_native_temporal_and_shared_rest_review','duration_seconds':.18,
 'clip':{'fps':30,'frames':frames,'phase_starts':[0,.14,.30,.50,.70,.88],'transition_from':{'state':'run','frames':[0]}},
 'scope':'E/source0 only. Exact original entry/idle; local pre/post plus approved02 input. Explicit proposed shared settled E2source7, not its whole recovery. No controller or production publication until temporal compatibility review.',
 'source_policy':'Local derivative frames inherit source0 canvas/pivot/register0,1; shared rest keeps its exact accepted source dictionary0,0, not an alignment adjustment. No per-frame scaling or offset invented.',
 'shared_rest':{'source_candidate':'assets/art/motion_v5/stop_east/pose2/candidate.json','source_frame':7,'status':'proposed_common_settled_pose_compatibility_requires_review_for_E0','original_dictionary_unchanged':True},
 'motion_policy':'One unweighted toe recovery then land at approved02 support; near sole remains exact in post. Far hand lowers behind body rather than vanishing only at idle. No second stride or actor displacement intended.'}
(HERE/'candidate.json').write_text(json.dumps(candidate,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
audit={'derivations':rows,'entry_dictionary_exact':frames[0]==entry,'exit_dictionary_exact':frames[-1]==exit,'approved02_sha256':sha(approved_path),'shared_rest_dictionary_exact':frames[4]==accepted['clip']['frames'][3],'shared_rest_compatibility_approved':False,'included_cost':0,'usd':0}
(HERE/'derivation_audit.json').write_text(json.dumps(audit,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
# Native atlas inspection only; the real Main scene determines registered1x.
strip=Image.new('RGBA',(6*80,88),'#20362b');d=ImageDraw.Draw(strip)
for i,f in enumerate(frames):
 a=Image.open(ROOT/f['path'][6:]).convert('RGBA');x,y,w,h=f['rect'];strip.alpha_composite(a.crop((x,y,x+w,y+h)),(i*80+8,20));d.text((i*80+6,4),['run0','pre','accepted02','post','rest2/7','idle'][i],fill='white')
strip.save(HERE/'source_strip_1x.png');strip.resize((1440,264),Image.Resampling.NEAREST).save(HERE/'source_strip_3x.png')
print(json.dumps({'derivations':rows,'candidate_frames':len(frames),'shared_rest':'proposed not yet reviewed','generation_cost':0}))
