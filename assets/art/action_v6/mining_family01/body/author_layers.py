"""Write measured metadata and exact RGBA removal patches; raster edits stay in Workbench."""
from pathlib import Path
from PIL import Image
import math,json,hashlib,argparse
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4]
TOOLS=json.loads((HERE.parent/'equipment/manifest.json').read_text())['views']
T={x['view']:x for x in TOOLS if x['tier']=='starter'}
DESIGN=json.loads((ROOT/'docs/evidence/e1_mining_family_20261021/design_skeletons01.json').read_text())
# primary, secondary(None=inactive), projection, fixed angle(single grip), depth, visible, measured hand/cuff ROIs.
SPECS={
 'up':[
  ([35,9],None,'north_long',0,-10,True,[[31,5,39,18]]),
  ([38,7],None,'north_long',0,-10,True,[[34,3,42,15]]),
  ([33,35],None,'north_short',0,-10,False,[]),
  ([33,36],None,'north_short',0,-10,False,[]),
  ([43,41],None,'north_short',0,-10,False,[])],
 'left':[
  ([21,18],[23,10],'east',None,10,True,[[18,14,29,24],[19,4,27,14]]),
  ([19,17],[17,9],'east',None,10,True,[[13,14,29,24],[13,5,21,13]]),
  ([29,39],[22,37],'north_long',None,10,True,[[26,35,34,44],[19,32,25,40]]),
  ([28,41],[20,41],'north_long',None,10,True,[[24,37,34,45],[17,35,24,45]]),
  ([35,46],None,'north_middle',-90,10,True,[[32,39,40,49]])],
 'up_right':[
  ([44,15],[40,9],'east',None,-10,True,[[38,11,48,22],[37,6,43,12]]),
  ([44,17],[42,10],'east',None,-10,True,[[38,12,48,23],[38,6,45,13]]),
  ([42,25],None,'north_short',35,-10,True,[[40,22,46,30]]),
  ([44,28],None,'north_short',40,-10,True,[[41,24,47,34]]),
  ([42,44],None,'north_short',40,-10,True,[[37,38,46,49]])],
 'up_left':[
  ([20,16],None,'east',32,-10,True,[[16,12,28,23]]),
  ([21,15],[25,8],'east',None,-10,True,[[16,12,28,22],[22,5,29,12]]),
  ([23,26],None,'north_middle',-45,-10,True,[[18,20,29,32]]),
  ([22,30],None,'north_middle',-50,-10,True,[[17,25,28,36]]),
  ([21,44],None,'north_short',-40,-10,True,[[17,38,26,49]])],
 'down_right':[
  ([40,18],[41,10],'east',None,10,True,[[33,13,47,23],[38,5,47,14]]),
  ([42,17],[44,9],'east',None,10,True,[[34,12,48,22],[39,5,48,13]]),
  ([35,33],[43,34],'east',None,10,True,[[31,30,39,37],[39,29,47,38]]),
  ([33,41],[41,42],'east',None,10,True,[[25,36,38,45],[37,37,46,48]]),
  ([22,44],None,'east',75,10,True,[[18,37,28,49]])],
 'down_left':[
  ([25,18],[24,10],'east',None,10,True,[[20,13,32,23],[18,4,27,14]]),
  ([23,17],[20,10],'east',None,10,True,[[17,13,30,22],[16,5,25,14]]),
  ([31,36],[23,38],'north_long',None,10,True,[[27,32,37,39],[19,33,27,42]]),
  ([31,42],[24,45],'north_long',None,10,True,[[28,37,37,46],[18,40,28,49]]),
  ([42,44],None,'north_middle',-125,10,True,[[37,38,47,49]])],
}
VECT={'up':(0,-1),'left':(-1,0),'up_right':(2**-.5,-2**-.5),'up_left':(-2**-.5,-2**-.5),'down_right':(2**-.5,2**-.5),'down_left':(-2**-.5,2**-.5)}
hexrgba=lambda p:'#'+''.join(f'{c:02x}' for c in p)
def rle(points):
 out=[]
 for y in sorted({p[1] for p in points}):
  xs=sorted(x for x,yy in points if yy==y);a=last=xs[0]
  for x in xs[1:]:
   if x==last+1:last=x
   else:out.append([y,a,last]);a=last=x
  out.append([y,a,last])
 return out
def warm(c):
 r,g,b,a=c
 return a and r>=140 and g>=90 and r>g*1.05 and g>b*1.05 and r>b*1.25
def front_pixels(im,regions):
 # Regions were selected visually per hand; color only selects original warm hand/cuff pixels inside those limits.
 bounds={(x,y) for x0,y0,x1,y1 in regions for y in range(y0,y1+1) for x in range(x0,x1+1)}
 seeds={p for p in bounds if warm(im.getpixel(p))};result=set(seeds)
 for x,y in seeds:
  for dx in [-1,0,1]:
   for dy in [-1,0,1]:
    q=(x+dx,y+dy)
    if q not in bounds:continue
    r,g,b,a=im.getpixel(q)
    if a and r<155 and g<112 and b<105 and r>=g*.8:result.add(q)
 return result
parser=argparse.ArgumentParser();parser.add_argument('direction',choices=SPECS);parser.add_argument('--write-clip',action='store_true');parser.add_argument('--metadata-revision',type=int,default=1);args=parser.parse_args();d=args.direction;folder=HERE/d;folder.joinpath('layers').mkdir(exist_ok=True)
frames=[];obs=[];base_remove=[];front_remove=[];all_raw={};raw_records=[]
for i,(p,s,view,fixed,depth,visible,rois) in enumerate(SPECS[d]):
 path=folder/'raw01'/f'{i:02}.png';data=path.read_bytes();im=Image.open(path).convert('RGBA');all_raw[path.relative_to(ROOT).as_posix()]=hashlib.sha256(data).hexdigest()
 opaque={(x,y) for y in range(64) for x in range(64) if im.getpixel((x,y))[3]}
 discarded={(58,35)} if d=='left' and i==3 else set();effective=opaque-discarded
 front=front_pixels(im,rois);front-=discarded;base=effective-front
 assert base|front==effective and not(base&front)
 primary_observed=not(d=='up' and i in [2,3])
 if visible:
  assert tuple(p) in front,(d,i,'primary missing',p,im.getpixel(tuple(p)))
  if s:assert tuple(s) in front,(d,i,'secondary missing',s,im.getpixel(tuple(s)))
 tool=T[view];gv=[tool['grip_secondary'][k]-tool['grip_primary'][k] for k in [0,1]]
 if s:theta=math.atan2(s[1]-p[1],s[0]-p[0])-math.atan2(gv[1],gv[0])
 else:theta=math.radians(fixed)
 theta=(theta+math.pi)%(2*math.pi)-math.pi
 expected_s=[p[0]+gv[0]*math.cos(theta)-gv[1]*math.sin(theta),p[1]+gv[0]*math.sin(theta)+gv[1]*math.cos(theta)]
 source_view='canonical_east' if view=='east' else view
 tool_record={'view_id':d+'_'+source_view,'visible':visible,'origin':p,'rotation':theta,'depth':depth}
 if not visible:tool_record['visibility_reason']='authored_occluded'
 for x,y in sorted(front,key=lambda q:(q[1],q[0])):base_remove.append([i*64+x,y,hexrgba(im.getpixel((x,y))),'#00000000'])
 for x,y in sorted(base,key=lambda q:(q[1],q[0])):front_remove.append([i*64+x,y,hexrgba(im.getpixel((x,y))),'#00000000'])
 if discarded:
  # The source sheet for patches is the QA-authorized one-pixel-clean derivative, so this pixel is already transparent.
  assert hexrgba(im.getpixel((58,35)))=='#8e6f49ff'
 prim={'pixel':p,'rgba':hexrgba(im.getpixel(tuple(p))) if primary_observed else None,'observed':primary_observed,'note':'Visible palm skin, read from source crop.' if primary_observed else 'Occluded projected guide only, never certified as a palm pixel.'}
 sec={'pixel':s,'rgba':hexrgba(im.getpixel(tuple(s))) if s else None,'active':bool(s),'note':'Two distinct visible hand areas.' if s else 'Inactive: opposite hand occluded or released; no extra palm invented.'}
 item={'pose':i,'source':path.relative_to(ROOT).as_posix(),'sha256':all_raw[path.relative_to(ROOT).as_posix()],'primary':prim,'secondary':sec,'hand_regions_xyxy_inclusive':rois,'front_rows_inclusive_y_x0_x1':rle(front),'counts':{'raw_opaque':len(opaque),'discarded_orphan':len(discarded),'body_base':len(base),'hands_front':len(front)},'tool':tool_record,'predicted_secondary':expected_s,'secondary_fit_native':math.dist(expected_s,s) if s else None,'partition_disjoint_exact':True}
 obs.append(item)
 layerpath=lambda name:'res://'+(folder/'layers'/name).relative_to(ROOT).as_posix()
 frames.append({'start_phase':DESIGN['views'][d]['poses'][i]['start_ms']/475,'authored_key':DESIGN['views'][d]['poses'][i]['authored_key'],'layers':[{'path':layerpath('body_base.png'),'rect':[64*i,0,64,64],'depth':0},{'path':layerpath('hands_front.png'),'rect':[64*i,0,64,64],'depth':20}],'sockets':{'primary_hand':p,'secondary_hand':s if s else [0,0],'secondary_active':bool(s)},'tool':tool_record,'palm_provenance':{'primary':prim,'secondary':sec,'hidden_primary':not primary_observed}})
for name,pixels in [('body_base',base_remove),('hands_front',front_remove)]:
 record=[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':pixels,'reason':'Exact source partition by manually chosen hand/cuff regions and original RGBA. No new pixels, body movement or recolor. Apply independently to the same original sheet (W uses one-pixel-clean derivative).'}]
 (folder/'layers'/f'{name}_changes.json').write_text(json.dumps(record,separators=(',',':'))+'\n',encoding='utf-8')
out={'metadata_revision':args.metadata_revision,'scope':'Measured real palms and exact literal partition for experimental rigid-tool assembly, not cycle approval.','direction':d,'dataset_id':'BL01105_family01_'+d+'_raw01','source_sheet_layout':'320x64, five native64 frames in one row','source_sheet':'cleanup01 derivative' if d=='left' else 'raw01 originals','observations':obs,'sources_before':all_raw,'sources_after':{p:hashlib.sha256((ROOT/p).read_bytes()).hexdigest() for p in all_raw},'selection_rule':'Per-hand visually chosen ROI; original warm skin/cuff colors and adjacent original dark contours only. Every effective opaque pixel goes to one layer. ROIs deliberately exclude face and unrelated shirt/strap.','cleanup':{'pose':3,'pixel':[58,35],'from':'#8e6f49ff','to':'#00000000','reason':'QA-confirmed lone disconnected pixel','receipt':'cleanup01_receipt.json'} if d=='left' else None,'no_normal_publication':True}
assert out['sources_before']==out['sources_after'];(folder/'palm_observations.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8')
if args.write_clip:
 for name in ['body_base.png','hands_front.png']:assert (folder/'layers'/name).is_file()
 vx,vy=VECT[d];contact=DESIGN['views'][d]['contact_ms']/1000
 clip={'revision':args.metadata_revision,'dataset_id':out['dataset_id'],'review_status':'pending','rigid_trajectory':'','contact_phase':contact/.475,'contact_frame':2,'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,0],'scale_height':56,'contact_native':[32+vx*25*56/47,60+(vy*25-12)*56/47],'frames':frames,'provenance':{'raw_sources':all_raw,'palm_observations':'palm_observations.json','body_QA':'docs/evidence/e1_mining_family_20261021/qa_raw01.md','phase':'experimental assembly, awaiting composition and Main gates'}}
 (folder/'clip.json').write_text(json.dumps(clip,indent=2)+'\n',encoding='utf-8')
for ob in obs:print(d,ob['pose'],ob['primary'],ob['secondary'],'counts',ob['counts'],'fit',ob['secondary_fit_native'])
