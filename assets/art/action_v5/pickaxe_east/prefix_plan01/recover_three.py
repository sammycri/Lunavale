"""Recover free Workbench outputs and build partial exact-phase metadata.

Working PNGs are downloaded service results, never painted or composited here.
"""
from pathlib import Path
import hashlib,json,re
import requests
from PIL import Image

HERE=Path(__file__).resolve().parent;PICKAXE=HERE.parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def asset(receipt):
    value=json.loads(receipt.read_text(encoding='utf8'))
    text='\n'.join(c.get('text','')for c in value['content'])
    return re.search(r'image_id: ([0-9a-f-]{36})',text)[1]
def download(asset_id,target):
    if not target.exists():
        result=requests.get(f'https://api.pixellab.ai/mcp/pixel-tools/{asset_id}/image.png',timeout=60);result.raise_for_status();target.write_bytes(result.content)
def code(c):return '#'+''.join(f'{n:02x}'for n in c)
audits=[];complete=True
for name in ['phase008','phase016','phase018']:
    folder=HERE/name;arm_id=asset(folder/'rear_arms_receipt.json')
    target=folder/'rear_arms.png';download(arm_id,target)
    image=Image.open(target).convert('RGBA');assert image.size==(64,64)
    decisions=json.loads((folder/'rear_arms_changes.json').read_text(encoding='utf8'))[-1]['pixels']
    pixels={(x,y):tuple(bytes.fromhex(color[1:]))for x,y,old,color in decisions}
    assert all(image.getpixel((x,y))==pixels.get((x,y),(0,0,0,0))for y in range(64)for x in range(64))
    coords={tuple(p)for p in json.loads((folder/'rear_grip_coordinates.json').read_text(encoding='utf8'))['pixels']}
    erase=[[x,y,code(image.getpixel((x,y))),'#00000000']for y in range(64)for x in range(64)if image.getpixel((x,y))[3]and(x,y)not in coords]
    changes=[{'operation':'select_mask','layer':'image','frames':[1],'name':'full','selector':{'kind':'rectangle','region':[0,0,63,63]},'reason':'Exact subset of this authored forearm/cuff/palm source, no repeated body.'},
        {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':erase,'reason':'Retain exact connected forearms/cuffs/palms above the same rigid tool and below literal head.'}]
    (folder/'rear_grips_changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf8')
    recipe=json.loads((folder/'recipe.json').read_text(encoding='utf8'))
    audit={'phase':recipe['phase'],'arm_workbench_id':arm_id,'arm_sha256':sha(target),'actual_arm_pixels':len(pixels),'guarded_decisions_match_all4096':True,
        'grip_subset_pixels':len(coords),'grip_erase_pixels':len(erase),'canvas':[64,64],'pivot':[32,60],'scale':47/56,
        'primary_rgba':image.getpixel(tuple(map(int,recipe['near']['hand']))),'secondary_free_rgba':image.getpixel(tuple(map(int,recipe['far']['hand']))),
        'secondary_active':False,'included_cost':0,'usd':0,'scope':'One partial-phase authored source audit, not inter-frame coverage or temporal approval.'}
    receipt=folder/'rear_grips_receipt.json'
    if receipt.exists():
        grip_id=asset(receipt);grip_path=folder/'rear_grips.png';download(grip_id,grip_path)
        grip=Image.open(grip_path).convert('RGBA')
        assert grip.size==(64,64)and all(grip.getpixel((x,y))==(image.getpixel((x,y))if(x,y)in coords else(0,0,0,0))for y in range(64)for x in range(64))
        audit.update({'grip_workbench_id':grip_id,'grip_sha256':sha(grip_path),'grip_exact_subset_no_recolor':True})
    else:complete=False
    (folder/'source_audit.json').write_text(json.dumps(audit,indent=2)+'\n',encoding='utf8');audits.append(audit)

if complete:
    paths={0:PICKAXE/'preparation_phase0/fixture.json',.2:PICKAXE/'preparation_phase020/revision03/fixture.json',.35:PICKAXE/'near_contact_phase035/fixture.json'}
    old={phase:json.loads(path.read_text(encoding='utf8'))for phase,path in paths.items()}
    dataset='hero_pickaxe_e_h3_partial_prefix_three_free_poses01'
    fixture=old[.2];clip=fixture['actors']['hero']['families']['pickaxe']['directions']['right']
    clip.update({'revision':4,'dataset_id':dataset,'review_status':'partial_exact_phase_holds_pending_review','rigid_trajectory':'pickaxe_e_descending_hypothesis03_preparation30','scope':'Only exact-phase holds0/.08/.16/.18/.20/.35; open grip-coverage gaps, no continuous action.'})
    clip.pop('intended_static_phase',None);frames=[]
    for phase in [0,.08,.16,.18,.2,.35]:
        if phase in old:
            # Read independent fixture again because clip above aliases one
            # local dictionary. Pixels and original files remain untouched.
            base=json.loads(paths[phase].read_text(encoding='utf8'))['actors']['hero']['families']['pickaxe']['directions']['right']['frames'][0]
            base['start_phase']=phase;base['tool']['view_id']='east_split'if phase in [0,.35]else'east_whole'
        else:
            folder=HERE/{.08:'phase008',.16:'phase016',.18:'phase018'}[phase]
            recipe=json.loads((folder/'recipe.json').read_text(encoding='utf8'));prefix='res://'+str(folder.relative_to(ROOT)).replace('\\','/')+'/'
            protected='res://assets/art/action_v5/pickaxe_east/preparation_phase020/revision02/'
            base={'start_phase':phase,'layers':[{'path':protected+'torso_legs.png','rect':[0,0,64,64],'depth':-40},
                {'path':prefix+'rear_arms.png','rect':[0,0,64,64],'depth':-30},{'path':prefix+'rear_grips.png','rect':[0,0,64,64],'depth':-10},
                {'path':protected+'head.png','rect':[0,0,64,64],'depth':0}],
                'sockets':{'primary_hand':recipe['near']['hand'],'secondary_hand':recipe['far']['hand'],'secondary_active':False},
                'tool':{'view_id':'east_whole','visible':True,'origin':recipe['near']['hand'],'rotation':recipe['rotation_degrees']*3.141592653589793/180,'depth':-20}}
        frames.append(base)
    clip['frames']=frames;clip['contact_frame']=5
    views={}
    for name,phase in [('east_split',0),('east_whole',.2)]:
        equipment=json.loads(paths[phase].read_text(encoding='utf8'))['equipment']['pickaxe']['starter']['east']
        equipment['dataset_id']=dataset;views[name]=equipment
    fixture['equipment']={'pickaxe':{'starter':views}}
    fixture['scope']='Partial exact-phase authored holds with real Main/MiningPose binder; never a complete prefix/cycle. Sources unchanged, holes explicitly unfilled.'
    (HERE/'fixture.json').write_text(json.dumps(fixture,indent=2)+'\n',encoding='utf8')
print(json.dumps({'sources':audits,'all_subsets_recovered':complete},indent=2))
