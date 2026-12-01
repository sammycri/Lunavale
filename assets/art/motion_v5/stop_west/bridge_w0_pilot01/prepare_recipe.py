"""Compile hand-authored guarded Workbench pixels. Does NOT write artwork."""
from pathlib import Path
import json,hashlib,shutil
from PIL import Image
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
MASK=HERE.parent/'bridge_mask_w0_plan01'
assert not (HERE/'changes.json').exists(),'Do not replace a sent recipe'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda n,x:(HERE/n).write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
c=json.loads((MASK/'mask_contract.json').read_text(encoding='utf-8'));allowed={tuple(p) for p in c['allowed_pixels']}
source=ROOT/c['source']['path'];im=Image.open(source).convert('RGBA')
assert sha(source)==c['source']['sha256']
for name,src in [('source_W0',c['source']['path']),('reference_idle',c['reference_idle']['path']),('reference_W4',c['comparison_W4']['path'])]:shutil.copyfile(ROOT/src,HERE/(name+'.png'))
palette={'I':'#060303ff','D':'#3d1e17ff','H':'#5a2e20ff','h':'#99532fff','w':'#6c3620ff','r':'#46231bff','d':'#331b15ff',
 'f':'#fac891ff','l':'#f8d2baff','s':'#fdb77dff','a':'#e37a40ff','j':'#edb39dff',
 'T':'#127076ff','m':'#0a5459ff','t':'#06414eff','g':'#143337ff','v':'#1c4949ff',
 'G':'#d5a953ff','b':'#b9994cff','B':'#7e572eff','W':'#f9ecd5ff','c':'#ddd6d5ff','n':'#b7b9b6ff','K':'#141e1fff','0':'#00000000'}
# Explicit individual clusters/rows, authored here. No idle-head copying,
# interpolation, block movement, scale, mirror, source-colour inference or PNG
# drawing is performed by this compiler. Workbench is the sole raster writer.
rows=[
 (4,30,'IdI'),(5,29,'IHhDI'),(6,25,'IDHh'),(6,35,'DI'),
 (7,24,'IHh'),(7,36,'DI'),(8,23,'IHh'),(8,39,'DI'),
 (9,21,'IDH'),(9,39,'DI'),(10,20,'IDH'),(10,39,'DI'),
 (11,21,'ID'),(11,40,'DI'),(12,20,'ID'),(12,40,'DI'),
 (13,19,'IDh'),(13,41,'DI'),(14,19,'IHhDI'),(14,41,'DI'),
 (15,20,'ID'),(15,41,'DI'),(16,22,'IHD'),(17,22,'IDaf'),
 (18,23,'IaffI'),
 (19,23,'Iflf'),(20,23,'Iflf'),(21,23,'Iaflf'),
 (22,23,'Iaffl'),(23,24,'Iafffj'),(24,25,'Isffas'),
 (25,26,'IafsaI'),
 (26,27,'IsfsWtttmII'),
 (27,27,'IWWKGTTtttII'),
 (28,26,'IncgGBmTTttmI'),
 (29,26,'IctbgTTTTtttI'),
 (30,26,'ItmbTTTTTtttI'),
 (31,26,'ItTHBTTTTttttI'),
 (32,26,'ItTHTTTTTttttI'),
 (33,32,'tTTTttI0'),
 (34,32,'tTTmttI0'),
 (35,32,'tTTmtII0'),
 (36,32,'mTTm'),(37,32,'mTTm'),(38,32,'mTTm'),(39,32,'tTTm'),(40,32,'tTTm')]
assign={};art_palette=set(c['palette_reference_RGBA_union_W0_idle'][i] and tuple(c['palette_reference_RGBA_union_W0_idle'][i]) for i in range(len(c['palette_reference_RGBA_union_W0_idle'])))
for y,x0,row in rows:
    for j,key in enumerate(row):
        p=(x0+j,y);assert p in allowed,(p,'outside approved mask')
        assert p not in assign,(p,'duplicate authored assignment')
        color=palette[key];rgba=tuple(bytes.fromhex(color[1:]));assert rgba in art_palette,(key,color)
        assign[p]=(color,key)
patch=[]
for p,(color,key) in sorted(assign.items(),key=lambda item:(item[0][1],item[0][0])):
    old=im.getpixel(p);new=tuple(bytes.fromhex(color[1:]))
    if old!=new:patch.append([p[0],p[1],'#'+bytes(old).hex(),color])
changes=[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':patch,
 'reason':'One partial west head/neck/collar/upperchest turn inside approved558 mask; relaxed hands/cuffs/lowerbody and all3538 exterior pixels exact.'}]
dump('manual_recipe.json',{'scope':'hand-authored palette/rows for one W0 partial-turn; not an automated morph or idle-head paste',
 'palette':palette,'authored_rows_y_x0_symbols':rows,'approved_mask_index_sha256':sha(MASK/'index.json'),
 'workbench_only_raster_writer':True,'script_writes_game_image':False,'assigned_points':len(assign),'actual_delta_count':len(patch),
 'registration_offset':[0,1],'protected_complement_RGBA_exact':True,'no_W4_variant':True})
dump('changes.json',changes)
dump('request.json',{'tool':'PixelLab pixelart_workbench edit','source_image_id':'cccb840c-581a-402d-be33-3a299bf8b931','source_sha256':sha(source),
 'changes':'changes.json','mask':'../bridge_mask_w0_plan01/mask_contract.json','included_cap':0,'USD_cap':0,'status':'prepared_not_sent'})
dump('ledger.json',{'scope':'one free Workbench W0 partial-turn pilot, no normal publication','status':'prepared_not_sent','included':0,'USD':0,
 'approved_mask_index_sha256':sha(MASK/'index.json'),'source_image_id':'cccb840c-581a-402d-be33-3a299bf8b931','drawing_id':None,'no_automatic_retry':True})
print(json.dumps({'assigned_manual_points':len(assign),'actual_guarded_changes':len(patch),'mask_approved_points':len(allowed),'writes_game_image':False}))
