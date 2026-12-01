"""Download existing free Workbench results; inspect RGBA, never paint rasters."""
from pathlib import Path
from PIL import Image
import hashlib,json,re,urllib.request
HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[7]
TOOL=PROJECT/'assets/art/action_v5/equipment/pickaxe_short_tail01/north_long.png'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text(encoding='utf-8'))
def write(p,value):p.write_text(json.dumps(value,indent=2)+'\n',encoding='utf-8')
ledger=read(HERE/'ledger.json');observations=read(HERE/'palm_observations02.json')
for name in ['contact02','settle03']:
    folder=HERE/name;source=Image.open(folder/'candidate.png').convert('RGBA');ids={}
    for stage in ['body_base','hands_front','native_packet','native_rig']:
        receipt=folder/(stage+'_receipt.json')
        if not receipt.exists():continue
        result=read(receipt)
        text='\n'.join(c.get('text','')for c in result.get('content',[]))
        is_draw=stage=='native_rig'
        tool_id=re.search(('drawing_id'if is_draw else'image_id')+r': ([a-f0-9-]+)',text).group(1)
        ids[stage]=tool_id;target=folder/(stage+'.png')
        route='/assets/south/full.png'if is_draw else'/image.png'
        url='https://api.pixellab.ai/mcp/pixel-tools/'+tool_id+route
        if not target.exists():urllib.request.urlretrieve(url,target)
        op={'operation':'free_'+stage,'pose':name,'image_id':tool_id,'path':'res://'+target.relative_to(PROJECT).as_posix(),'sha256':sha(target),'download_url':url,'receipt_sha256':sha(receipt),'included_generations':0,'usd':0}
        old=[v for v in ledger['workbench_operations']if v.get('image_id')==tool_id]
        if old and old!=[op]:raise ValueError('Existing receipt differs')
        if not old:ledger['workbench_operations'].append(op)
    base=Image.open(folder/'body_base.png').convert('RGBA');hands=Image.open(folder/'hands_front.png').convert('RGBA')
    if base.size!=hands.size or base.size!=(64,64):raise ValueError('Wrong layer canvas')
    counts={'source':0,'body_base':0,'hands_front':0,'overlap':0,'loss_or_recolor':0}
    for layer,image in [('body_base',base),('hands_front',hands)]:
        expected=[source.getpixel((x,y))for y in range(64)for x in range(64)]
        for x,y,before,after in read(folder/(layer+'_changes.json'))[0]['pixels']:
            if source.getpixel((x,y))!=tuple(bytes.fromhex(before[1:])):raise ValueError('Layer input mismatch')
            expected[y*64+x]=tuple(bytes.fromhex(after[1:]))
        if [image.getpixel((x,y))for y in range(64)for x in range(64)]!=expected:raise ValueError('Layer differs from guarded patch')
    for y in range(64):
        for x in range(64):
            s,b,h=source.getpixel((x,y)),base.getpixel((x,y)),hands.getpixel((x,y))
            counts['source']+=bool(s[3]);counts['body_base']+=bool(b[3]);counts['hands_front']+=bool(h[3]);counts['overlap']+=bool(b[3]and h[3]);counts['loss_or_recolor']+=(h if h[3]else b)!=s
    if counts['overlap']or counts['loss_or_recolor']or counts['source']!=counts['body_base']+counts['hands_front']:raise ValueError('Noncomplementary layers')
    packet=Image.open(folder/'native_packet.png').convert('RGBA');tool=Image.open(TOOL).convert('RGBA')
    if packet.size!=(192,64)or tool.size!=(40,48):raise ValueError('Packet/tool canvas mismatch')
    for y in range(64):
        for x in range(192):
            expected=base.getpixel((x,y))if x<64 else hands.getpixel((x-128,y))if x>=128 else tool.getpixel((x-76,y-16))if 76<=x<116 and 16<=y<64 else(0,0,0,0)
            if packet.getpixel((x,y))!=expected:raise ValueError('Packet changed RGBA or padding')
    audit={'source_sha256':sha(folder/'candidate.png'),'body_base_sha256':sha(folder/'body_base.png'),'hands_front_sha256':sha(folder/'hands_front.png'),'layer_ids':{k:ids[k]for k in ['body_base','hands_front']},'counts':counts,'packet_exact_rgba':True,'tool_source':'res://'+TOOL.relative_to(PROJECT).as_posix(),'tool_source_sha256':sha(TOOL),'scope':'Exact complementary partitions/source packet only. Native rigid composition and Main tile contact require separate review.'}
    write(folder/'partition_guards.json',audit)
    row=next(r for r in observations['poses']if r['pose']==(2 if name=='contact02'else 3))
    row['layer_sha256']={k:sha(folder/(k+'.png'))for k in ['body_base','hands_front']}
    print(json.dumps({'pose':name,**audit}))
if ledger['included_generations_spent']!=0 or ledger['usd_spent']!=0:raise ValueError('Only free exact operations allowed')
write(HERE/'ledger.json',ledger);write(HERE/'palm_observations02.json',observations)
