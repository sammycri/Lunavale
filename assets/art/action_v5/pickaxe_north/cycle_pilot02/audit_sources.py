"""Read source evidence only. Evidence contact sheet, no art editing."""
from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np,json,hashlib,math
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4];BASE=HERE.parent
rows=json.loads((HERE/'body_cells.json').read_text())['rows'];source=Image.open(ROOT/'assets/art/motion_v3/hero/idle/up/00.png').convert('RGBA')
skin={(173,90,44,255),(243,144,80,255),(253,183,125,255),(248,193,125,255),(227,122,64,255)}
records=[];sheet=Image.new('RGBA',(8*80,6*90),(32,54,43,255));draw=ImageDraw.Draw(sheet)
for i,row in enumerate(rows):
    folder=ROOT/row['body_source_dir'];load=lambda n:Image.open(folder/n).convert('RGBA')
    body=load('contact_body.png');core=load('contact_base.png');arms=load('contact_rear_arms.png');left=load('primary_arm.png');right=load('secondary_arm.png');checks=[]
    def check(name,value):checks.append({'name':name,'pass':bool(value)})
    check('fivecanvases64',all(load(n).size==(64,64) for n in ['contact_body.png','contact_base.png','contact_rear_arms.png','primary_arm.png','secondary_arm.png']))
    check('real_arms_then_core',Image.alpha_composite(arms,core).tobytes()==body.tobytes());check('real_two_arm_layers',Image.alpha_composite(left,right).tobytes()==arms.tobytes())
    check('original_palette',set(p for p in body.get_flattened_data() if p[3])<=set(p for p in source.get_flattened_data() if p[3]));check('binary_alpha',set(body.getchannel('A').get_flattened_data())<={0,255})
    a=np.asarray(source)[44:];b=np.asarray(body)[44:];check('literal_lower_alpha',np.array_equal(a[:,:,3],b[:,:,3]));check('literal_lower_visibleRGBA',np.array_equal(a[a[:,:,3]>0],b[a[:,:,3]>0]))
    palms={}
    for name,im,key in [('primary',left,'primary_native'),('secondary',right,'secondary_native')]:
        point=row[key];fl=tuple(math.floor(v) for v in point);rd=tuple(math.floor(v+.5) for v in point)
        count=sum(p in skin for p in im.get_flattened_data());check(name+'_skin_floor_round',im.getpixel(fl) in skin and im.getpixel(rd) in skin);check(name+'_volume',count>=10)
        palms[name]={'socket':point,'floor':list(im.getpixel(fl)),'round':list(im.getpixel(rd)),'skinpixels':count,'core_at_floor':list(core.getpixel(fl))}
    if row['original_milestone'] is None:
        prov=json.loads((folder/'provenance.json').read_text());batch=HERE/Path(prov['cut_exact_without_paint'][0]['sheet']).parent;layers=np.load(batch/'layers_original.npz');k=prov['service_frame_index']
        for layer,im in [('base',core),('rear_left',left),('rear_right',right)]:check('rawNPZ_'+layer,np.array_equal(layers[layer][k],np.asarray(im)))
    sha=hashlib.sha256((folder/'contact_body.png').read_bytes()).hexdigest()
    records.append({'id':row['id'],'phase':row['pose_phase'],'checks':checks,'failed':sum(not c['pass'] for c in checks),'palms':palms,'body_sha256':sha})
    x=i%8*80+8;y=i//8*90;sheet.alpha_composite(body,(x,y+18));draw.text((x,y),row['id']+' '+str(round(row['pose_phase'],4)),fill=(228,211,162,255))
hair=[]
for label in ['phase020','phase028945']:
    folder=HERE/'hair_revisions'/label;old=BASE/'cycle_pilot01/poses'/label
    d=json.loads((folder/'changes.json').read_text())[0]['pixels'];before=np.asarray(Image.open(old/'contact_base.png').convert('RGBA'));after=np.asarray(Image.open(folder/'contact_base.png').convert('RGBA'));expected={(x,y) for x,y,_,_ in d};actual={(x,y) for y,x in np.argwhere(np.any(before!=after,axis=2))}
    checkrow={'label':label,'exact_changed_points':actual==expected,'changed':len(actual),'noncore_parts_exact':all((folder/n).read_bytes()==(old/n).read_bytes() for n in ['contact_rear_arms.png','primary_arm.png','secondary_arm.png'])};hair.append(checkrow)
out={'scope':'Sources and actual palmvolume/layers only. Does not approve anatomy/headcontinuity/temporal/readability.','passed':sum(sum(c['pass'] for c in r['checks']) for r in records),'failed':sum(r['failed'] for r in records)+sum(not r['exact_changed_points'] or not r['noncore_parts_exact'] for r in hair),'source_poses':len(rows),'rows':records,'protected_hair_revisions':hair,'included':0,'usd':0}
(HERE/'source_audit.json').write_text(json.dumps(out,indent=2)+'\n');(HERE/'evidence').mkdir(exist_ok=True);sheet.save(HERE/'evidence/source47_contact_sheet_1x.png');sheet.resize((sheet.width*4,sheet.height*4),Image.Resampling.NEAREST).save(HERE/'evidence/source47_contact_sheet_4x.png')
print(json.dumps({k:out[k] for k in ['source_poses','passed','failed']}));raise SystemExit(1 if out['failed'] else 0)
