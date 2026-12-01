"""Compile one authored orientation revision for Workbench; never draw a PNG."""
from pathlib import Path
import json,hashlib,shutil
from PIL import Image
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
OLD=HERE.parent/'bridge_w0_pilot01';MASK=HERE.parent/'bridge_mask_w0_plan01'
assert not (HERE/'changes.json').exists(),'Never replace a sent recipe'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda n,x:(HERE/n).write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
c=json.loads((MASK/'mask_contract.json').read_text(encoding='utf-8'));allowed={tuple(p) for p in c['allowed_pixels']};palette_set={tuple(v) for v in c['palette_reference_RGBA_union_W0_idle']}
assert sha(OLD/'index.json')=='746fa4197c869c52140c3bab02dfdce0ef445c4801fdf57d01c5cebd7da7c1c1'
for name,path in [('source_retained',OLD/'pilot_original.png'),('source_W0',OLD/'source_W0.png'),('reference_idle',OLD/'reference_idle.png'),('reference_W4',OLD/'reference_W4.png')]:shutil.copyfile(path,HERE/(name+'.png'))
source=Image.open(HERE/'source_retained.png').convert('RGBA')
colors={'ink':'#060303ff','hair':'#5a2e20ff','hair_light':'#99532fff','hair_dark':'#3d1e17ff','hair_shadow':'#331b15ff','crease':'#25110dff',
 'skin':'#fac891ff','skin_light':'#f8d2baff','skin_shade':'#fdb77dff','skin_warm':'#e37a40ff','ear_shadow':'#8c391bff','iris':'#907b42ff','white':'#fcf9f4ff',
 'cloth':'#127076ff','cloth_mid':'#0a5459ff','cloth_dark':'#06414eff','cloth_seam':'#143337ff','gold':'#d5a953ff','strap':'#5a2e20ff','clear':'#00000000'}
# Decisions are explicit individual clusters. No copied idle cluster, source
# translation, morphological dilation, raster interpolation or head rotation.
groups=[
 {'id':'fringe_forehead_orbital_plane','reason':'Replace high profile eye/fringe relation with a descending forelock and partial frontal orbital plane.',
  'pixels':[(27,15,'hair'),(27,16,'hair_light'),(28,16,'hair_shadow'),(26,16,'skin_shade'),
            (26,17,'skin'),(27,17,'skin_shade'),(28,17,'hair_dark'),(29,17,'hair_shadow'),
            (25,18,'skin_warm'),(26,18,'hair_dark'),(27,18,'hair_dark'),(28,18,'crease'),(29,18,'hair_dark'),
            (25,19,'skin'),(26,19,'skin_shade'),(27,19,'ink'),(28,19,'skin_shade'),(29,19,'skin'),
            (25,20,'skin'),(26,20,'iris'),(27,20,'ink'),(28,20,'white'),(29,20,'skin'),
            (26,21,'skin'),(27,21,'skin_shade'),(28,21,'white'),(29,21,'skin'),(30,21,'skin'),(31,21,'skin')]},
 {'id':'nose_cheek_jaw','reason':'Recess forehead at outer contour, project a short nose and redraw cheek/jaw planes instead of keeping a wider vertical profile wall.',
  'pixels':[(23,18,'clear'),(23,19,'clear'),(24,18,'ink'),(24,19,'ink'),(24,20,'skin'),(24,21,'skin_shade'),
            (24,22,'skin'),(25,22,'skin'),(26,22,'skin_shade'),(27,22,'skin_shade'),(28,22,'skin_shade'),(29,22,'skin'),(30,22,'skin'),(31,22,'skin_shade'),
            (25,23,'skin'),(26,23,'skin'),(27,23,'skin_shade'),(28,23,'skin_warm'),(29,23,'skin_shade'),(30,23,'skin'),(31,23,'skin_warm'),
            (26,24,'skin_warm'),(27,24,'skin'),(28,24,'skin_shade'),(29,24,'skin_shade'),(30,24,'skin_warm'),(31,24,'skin_warm'),(32,24,'ear_shadow')]},
 {'id':'ear_sideburn_connection','reason':'Redraw ear fold/lobe with jaw and fringe, showing an intermediate side plane and a lower lobe, not the untouched W0 ear.',
  'pixels':[(34,19,'hair_shadow'),(35,19,'hair_dark'),(34,20,'skin_warm'),(35,20,'skin_shade'),
            (33,21,'skin_warm'),(34,21,'ear_shadow'),(35,21,'skin'),(36,21,'skin_warm'),
            (34,22,'skin_warm'),(35,22,'ear_shadow'),(36,22,'hair_shadow'),(33,23,'ear_shadow'),(34,23,'hair_dark')]},
 {'id':'neck_collar_shoulders','reason':'Connect new jaw to neck and an oblique collar/shoulder seam, preserving relaxed cuffs and protected arm/strap endpoints.',
  'pixels':[(27,25,'skin_shade'),(28,25,'skin'),(29,25,'skin_warm'),(30,25,'hair_dark'),(31,25,'cloth_dark'),(32,25,'cloth'),(33,25,'cloth_dark'),(34,25,'cloth_dark'),
            (28,26,'skin_shade'),(29,26,'skin'),(30,26,'skin_shade'),(31,26,'cloth_seam'),(32,26,'white'),(33,26,'cloth'),(34,26,'cloth_dark'),(35,26,'cloth_dark'),(37,26,'clear'),
            (28,27,'white'),(29,27,'white'),(30,27,'cloth_seam'),(31,27,'gold'),(32,27,'white'),(33,27,'cloth'),(34,27,'cloth_dark'),(35,27,'cloth_dark'),(36,27,'cloth_dark'),(38,27,'clear'),
            (32,28,'cloth'),(33,28,'white'),(34,28,'cloth_seam'),(35,28,'cloth_dark'),(36,28,'cloth_dark'),
            (32,29,'cloth'),(33,29,'cloth'),(34,29,'cloth'),(35,29,'cloth_seam'),(36,29,'cloth_dark'),
            (29,30,'strap'),(32,30,'cloth'),(33,30,'cloth'),(34,30,'cloth'),(35,30,'cloth_mid'),(36,30,'cloth_seam'),(37,30,'cloth_dark'),
            (30,31,'cloth'),(32,31,'cloth'),(33,31,'cloth'),(34,31,'cloth'),(35,31,'cloth_mid'),(36,31,'cloth_dark'),(37,31,'cloth_seam'),
            (32,32,'cloth'),(33,32,'cloth'),(34,32,'cloth'),(35,32,'cloth_mid'),(36,32,'cloth_dark'),
            (32,33,'cloth_mid'),(33,33,'cloth'),(34,33,'cloth'),(35,33,'cloth_mid'),(36,33,'cloth_dark')]}
]
seen=set();ops=[];count=0
for g in groups:
    pixels=[]
    for x,y,key in g['pixels']:
        p=(x,y);assert p in allowed,(p,'outside exact558 mask');assert p not in seen,(p,'duplicate');seen.add(p)
        rgba=tuple(bytes.fromhex(colors[key][1:]));assert rgba in palette_set
        old=source.getpixel(p)
        if old!=rgba:pixels.append([x,y,'#'+bytes(old).hex(),colors[key]])
    count+=len(pixels)
    if pixels:ops.append({'operation':'patch_pixels','layer':'image','frames':[1],'pixels':pixels,'reason':g['reason']})
dump('manual_recipe.json',{'scope':'one hand-authored partial-orientation revision; Workbench sole game-pixel rasterizer','palette':colors,'groups':groups,
    'planned_assignments':len(seen),'actual_guarded_delta_to_retained':count,'source_image_id':'049086ca-5b51-4c2e-8710-823f9b5614b1',
    'source_png_sha256':sha(HERE/'source_retained.png'),'approved_mask_index_sha256':sha(MASK/'index.json'),'retained_pilot_index_sha256':sha(OLD/'index.json'),
    'same_canvas_pivot_registration':{'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,1]},'no_copied_idle_cluster_or_bitmap_transform':True})
dump('changes.json',ops)
dump('request.json',{'status':'prepared_not_sent','tool':'PixelLab pixelart_workbench edit','source_image_id':'049086ca-5b51-4c2e-8710-823f9b5614b1',
    'changes':'changes.json','included_cap':0,'USD_cap':0,'mask558_unchanged':True,'no_automatic_retry':True})
dump('ledger.json',{'status':'prepared_not_sent','included':0,'USD':0,'scope':'one authorized W0 orientation revision only','no_auto_retry':True,'image_id':None})
print(json.dumps({'manual_assignments':len(seen),'actual_guarded_delta':count,'operations':len(ops),'mask558':True,'PNG_written_by_script':False}))
