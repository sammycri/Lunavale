"""Download immutable Workbench art, then CPU-only labelled review composition.

Review images are not runtime textures or proof of Main/Godot rasterization.
The authoring is remote; no downloaded working PNG is modified here.
"""
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import requests,hashlib,json,math
ROOT=Path(__file__).resolve().parent
REPO=ROOT.parents[4]
TOOL=ROOT.parent/'static_01/pickaxe_starter_east.png'
BG='#203c31'; FG='#f0e9ce'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
for name,id in [('C1','379ff327-0437-4833-9b58-fbbe86c50fa2'),('D2','7a6d1de0-5d6b-418c-b7f3-99b7a80b00f6')]:
 p=ROOT/name/'composite.png'
 if not p.exists():
  u=f'https://api.pixellab.ai/mcp/pixel-tools/{id}/image.png';r=requests.get(u,timeout=60);r.raise_for_status();p.write_bytes(r.content)
  (ROOT/name/'download.json').write_text(json.dumps({'id':id,'url':u,'sha256':sha(p),'size':Image.open(p).size},indent=2),encoding='utf8')

def xf(im,angle,anchor,at,canvas,factor):
 # One rigid transform, same original anchor for both exact row partitions.
 # Pillow nearest-neighbour inverse sampling, explicitly CPU-only review.
 a=math.radians(angle);c=math.cos(a);s=math.sin(a)
 inv=(c/factor,s/factor,anchor[0]-(c*at[0]+s*at[1])/factor,
      -s/factor,c/factor,anchor[1]+(s*at[0]-c*at[1])/factor)
 return im.transform(canvas,Image.Transform.AFFINE,inv,resample=Image.Resampling.NEAREST)

def layer_source(im,regions,arms=None):
 out=Image.new('RGBA',im.size)
 pts=set((x,y) for a,b,c,d in regions for y in range(b,d+1) for x in range(a,c+1))
 if arms is not None:pts &= set(map(tuple,arms))
 for p in pts:out.putpixel(p,im.getpixel(p))
 return out

KEYS=[
 {'name':'A literal / carry','path':ROOT/'idle_reference.png','P':(29,46),'S':None,'angle':-65,'front':[]},
 {'name':'B raw / one hand','path':ROOT/'source_frames/00.png','P':(41,23),'S':None,'angle':-20,'front':[]},
 {'name':'C1 / 75deg','path':ROOT/'C1/composite.png','P':(30,37),'S':(37.72740661031255,34.929447639179834),'angle':75,'request':ROOT/'C1/request.json'},
 {'name':'D2 / 75deg','path':ROOT/'D2/composite.png','P':(36.982749586879414,41.99570743404176),'S':(44.710156197191964,39.925155073221596),'angle':75,'request':ROOT/'D2/request.json'},
]
tool=Image.open(TOOL).convert('RGBA')
def pose(k,factor=1):
 canvas=(128,128);off=(32,44);body=Image.open(k['path']).convert('RGBA');scene=Image.new('RGBA',canvas)
 bscaled=body.resize((round(64*factor),round(64*factor)),Image.Resampling.NEAREST)
 at=(off[0]+k['P'][0]*factor,off[1]+k['P'][1]*factor)
 whole=xf(tool,k['angle'],(14,32),at,canvas,factor)
 if k.get('request'):
  req=json.loads(k['request'].read_text(encoding='utf8'))
  front=layer_source(body,req['front_regions'],[(x,y)for x,y,_ in req['arm_pixels']])
  ta=tool.copy();fa=tool.copy()
  # Exact nonoverlapping coverage of the original bitmap, no cropped anchor.
  for y in range(56):
   for x in range(40):
    if y<=32:ta.putpixel((x,y),(0,0,0,0))
    else:fa.putpixel((x,y),(0,0,0,0))
  scene.alpha_composite(xf(ta,k['angle'],(14,32),at,canvas,factor))
  scene.alpha_composite(bscaled,off)
  scene.alpha_composite(xf(fa,k['angle'],(14,32),at,canvas,factor))
  scene.alpha_composite(front.resize(bscaled.size,Image.Resampling.NEAREST),off)
 else:
  scene.alpha_composite(whole);scene.alpha_composite(bscaled,off)
 return scene

e=ROOT/'static_evidence01';e.mkdir(exist_ok=True)
font=ImageFont.load_default()
for factor,label in [(1,'native'),(47/56,'CPU47')]:
 board=Image.new('RGB',(128*4,160),BG);dr=ImageDraw.Draw(board)
 for i,k in enumerate(KEYS):
  p=pose(k,factor);board.paste(p,(i*128,0),p)
  dr.text((i*128+4,132),k['name'],fill=FG,font=font)
  dr.text((i*128+4,146),label+' STATIC / no Main',fill=FG,font=font)
 board.save(e/f'ABCD_{label}_1x.png')
 board.resize((board.width*4,board.height*4),Image.Resampling.NEAREST).save(e/f'ABCD_{label}_4x.png')

index={'scope':'CPU static composition only; Pillow nearest-neighbour, no Main/Godot input/collision/continuity proof',
       'native_body_canvas':[64,64],'native_pivot':[32,60],'registration':[0,0],
       'review_common_padding':[32,44], 'CPU47':{'density':47/56,'body_rounded_canvas':[54,54]},
       'tool_sha256':sha(TOOL),'tool_anchors':{'P':[14,32],'S':[14,24],'edge':[24,9]},
       'tool_row_parts':{'tail':[0,33,40,23],'front':[0,0,40,33],'same_png_transform_anchor':True},
       'sources':[{'key':k['name'],'path':str(k['path'].relative_to(ROOT)),'sha256':sha(k['path']),'P':k['P'],'S':k['S'],'angle':k['angle']}for k in KEYS],
       'outputs':{p.name:sha(p)for p in e.glob('*.png')}}
(e/'index.json').write_text(json.dumps(index,indent=2),encoding='utf8')
print(json.dumps(index['outputs'],indent=2))
