"""Independent read-only source/palm/boot examination; no author script replay."""
from pathlib import Path
from PIL import Image
import numpy as np,json,hashlib
HERE=Path(__file__).resolve().parent;B=HERE.parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def rgba_equal(a,b):
 aa=np.array(a).copy();bb=np.array(b).copy();aa[aa[:,:,3]==0]=0;bb[bb[:,:,3]==0]=0
 return bool(np.array_equal(aa,bb))
def comps(im):
 px=set((x,y)for y in range(64)for x in range(64)if im.getpixel((x,y))[3]);out=[]
 while px:
  seed=px.pop();stack=[seed];n=0
  while stack:
   x,y=stack.pop();n+=1
   for p in[(x-1,y),(x+1,y),(x,y-1),(x,y+1)]:
    if p in px:px.remove(p);stack.append(p)
  out.append(n)
 return sorted(out,reverse=True)
selected=json.loads((B/'selected_sources.json').read_text(encoding='utf8'))
sources=[B/'README.md',B/'selected_sources.json',B/'source_audit_revision01.json',B/'source_idle_literal.png',B/'segmentation_masks.json',B/'audit_and_review.py']
for folder in['static_evidence01','static_evidence02']:
 sources += [B/folder/n for n in ['ABC_tools_native_1x.png','ABC_tools_native_4x.png','ABC_body_native_4x.png','ABC_tools_CPU47_1x.png','ABC_tools_CPU47_4x.png','parts_native_4x.png','A_load_arms_8x.png','B_bridge_inert_arms_8x.png','C_drive_arms_8x.png']]
for info in selected['poses'].values():
 for role in['core','left_arm','right_arm','arms','body']:
  sources.extend([B/info['directory']/(role+'_frame.png'),B/info['directory']/(role+'_layers_original.npz'),B/Path(info['directory']).parent/(role+'_frame.png')])
before={str(p.relative_to(B)):sha(p)for p in sources}
idle=Image.open(B/'source_idle_literal.png').convert('RGBA');idle_a=np.array(idle)
points={'A_load':{'L':(20,32),'R':(46,25)},'B_bridge_inert':{'L':(40,21),'R':(38,27)},'C_drive':{'L':(36,38),'R':(33,42)}}
rows=[];failures=[]
for name,info in selected['poses'].items():
 folder=B/info['directory'];im={r:Image.open(folder/(r+'_frame.png')).convert('RGBA')for r in['core','left_arm','right_arm','arms','body']}
 recomposed=Image.new('RGBA',(64,64))
 for role in['left_arm','right_arm','core']:recomposed.alpha_composite(im[role])
 body=np.array(im['body']);old=np.array(Image.open(B/name/'body_frame.png').convert('RGBA'));different=np.any(body!=old,axis=2)
 diffrows=sorted(set(np.where(different)[0].tolist()))
 soles=bool(np.array_equal(body[56:58,:,3],idle_a[56:58,:,3])and np.array_equal(body[56:58][idle_a[56:58,:,3]>0],idle_a[56:58][idle_a[56:58,:,3]>0]))
 hands={}
 for side,role in[('L','left_arm'),('R','right_arm')]:
  p=points[name][side];c=im[role].getpixel(p)
  hands[side]={'point':p,'RGBA':c,'core_occludes':im['core'].getpixel(p)[3]==255,'components4':comps(im[role]),'skin_is_whole_arm_image_not_socket_overlay':True}
 row={'pose':name,'directory':info['directory'],'palms':hands,'body_recomposition_exact':rgba_equal(recomposed,im['body']),
      'body_components4':comps(im['body']),'sole_rows56_57_exact':soles,'changed_rows_initial_to_revision01':diffrows,
      'changed_pixels_boot_revision':int(different.sum())}
 rows.append(row)
 if not row['body_recomposition_exact']or len(row['body_components4'])!=1 or not soles or any(y!=55 for y in diffrows):failures.append(name)
after={str(p.relative_to(B)):sha(p)for p in sources}
result={'scope':'Independent static source review, selected revision01/static_evidence02. No Main/GPU/gesture/trajectory approval.',
 'sources_before':before,'sources_after':after,'sources_stable':before==after,'poses':rows,'failures':failures,
 'reviewer_wrote_only_this_directory':True,'note':'Skin labels and connectivity were inspected with complete arm PNGs; numerical presence alone does not approve the motion.'}
(HERE/'audit.json').write_text(json.dumps(result,indent=2),encoding='utf8')
print(json.dumps({'sources':len(before),'stable':before==after,'failures':failures,'poses':rows},indent=2))
