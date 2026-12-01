"""Metadata-only rejected-probe diagnostic; no image edits or grip correction."""
from pathlib import Path
from PIL import Image
import json,math,hashlib
HERE=Path(__file__).resolve().parent
guide=json.loads((HERE/'guide.json').read_text(encoding='utf-8'))
fixture=json.loads((HERE.parent/'static_01/fixture.json').read_text(encoding='utf-8'))
clip=fixture['actors']['hero']['families']['pickaxe']['directions']['right']
clip.update({'dataset_id':'hero_pickaxe_e_probe01_REJECTED_diagnostic','review_status':'rejected_missing_actual_grips','canvas':[96,112],'pivot':[48,84],'contact_native':guide['contact_native'],'contact_frame':1})
frames=[];observations=[]
actual=[{'secondary':{'position':[40.5,38.5],'confidence':'visible raised fist and cuff'},'primary':{'position':None,'confidence':'not separately readable from face/near-head skin'}},
 {'secondary':{'position':None,'confidence':'no separate fist at accepted reach'},'primary':{'position':None,'confidence':'skin merges with face; no unambiguous cuff-linked fist center; face/skin blob roughly(51,50) is not a valid socket'}},
 {'secondary':{'position':[59,53.5],'confidence':'visible forward fist and cuff'},'primary':{'position':None,'confidence':'accepted socket lies in jacket; no separately readable cuff-linked primary fist'}}]
for i,g in enumerate(guide['poses']):
 path='res://assets/art/action_v5/pickaxe_east/probe_01/source_frames/%02d.png'%i
 frames.append({'start_phase':[0,.5,.75][i],'layers':[{'path':path,'rect':[0,0,96,112],'depth':0}],
 'sockets':{'primary_hand':g['primary_hand_native'],'secondary_hand':g['secondary_hand_native'],'secondary_active':True},
 'tool':{'view_id':'east','visible':True,'origin':g['primary_hand_native'],'rotation':math.radians(g['tool_rotation_degrees']),'depth':10}})
 image=Image.open(HERE/'source_frames'/f'{i:02d}.png').convert('RGBA')
 observations.append({'frame':i,'name':g['name'],'manual_observation':actual[i],
 'accepted_or_authored_sockets':{name:{'xy':g[name+'_hand_native'],'floor_rgba':image.getpixel(tuple(math.floor(v)for v in g[name+'_hand_native'])),'round_rgba':image.getpixel(tuple(round(v)for v in g[name+'_hand_native']))}for name in ['primary','secondary']},
 'notes':'Opaque pixels alone do not prove a fist; source contact primary is cloth and secondary is transparent. No tool/Q/pivot/socket alignment changed after return.'})
clip['frames']=frames
fixture['equipment']['pickaxe']['starter']['east']['dataset_id']=clip['dataset_id']
fixture['scope']='Rejected-source visual diagnostic. Tool/grips/M/pivot unchanged; sources not repaired. No family publication, approval or heavy_strike cycle claim.'
(HERE/'diagnostic_fixture.json').write_text(json.dumps(fixture,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
(HERE/'anatomy_observations.json').write_text(json.dumps({'verdict':'REJECTED','status':'manual source observation for root review, not automated hand recognition','poses':observations,'source_pixels_changed':0,'new_jobs_authorized':False},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
ledger_path=HERE.parent/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
ledger['jobs'][0]['status']='completed_rejected_missing_actual_grips'
ledger['jobs'][0]['decision']='Primary and secondary hands not anatomically present at accepted impact sockets. Source preserved; no cycle authorization.'
ledger['current_gate']='probe01_rejected_diagnostic_and_guide_correction_pending_root_review_cycle4_blocked'
ledger_path.write_text(json.dumps(ledger,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('Rejected sources preserved; diagnostic uses original tool/grips/Q/pivot without repair')
