"""Recover known comparison bytes, verify references, freeze own take02. No PNG raster writes."""
from pathlib import Path
from PIL import Image
import base64,hashlib,json,urllib.request,numpy as np
HERE=Path(__file__).resolve().parent;ROOT=HERE.parent;PROJECT=HERE.parents[5]
DOCS=PROJECT/'docs/evidence/e1_tile_alignment_20261022'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else:p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
def fetch(name,identifier,route):
    p=HERE/name;url='https://api.pixellab.ai/mcp/pixel-tools/'+identifier+'/'+route
    if not p.exists():
        staging=p.with_name(p.name+'.download');urllib.request.urlretrieve(url,staging);staging.replace(p)
    return {'path':res(p),'sha256':sha(p),'url':url}
refs=[PROJECT/'assets/art/tile_resources_v1/pilot_stone01/source.png',ROOT/'take01/source.png',HERE/'source.png',PROJECT/'assets/art/motion_v3/hero/idle/down/00.png']
refmeta=[{'path':res(p),'sha256':sha(p)}for p in refs]
uris=['data:image/png;base64,'+base64.b64encode(p.read_bytes()).decode()for p in refs]
save(HERE/'comparison_join_request02.json',{'argv':['join']+uris+['--as','sheet','--columns','4'],'mode':'low','input_hashes':refmeta,'AI':0,'usd':0})
recipe=json.loads((HERE/'comparison_native_recipe02.json').read_text(encoding='utf-8'))
save(HERE/'comparison_native_request02.json',{'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),'--sources',json.dumps({'south':'d9b1bcd5-4948-4403-acc5-227f98fcf0ec'},separators=(',',':'))],'mode':'low','AI':0,'usd':0})
save(HERE/'comparison_inspect_request02.json',{'argv':['inspect','c4cc0b3e-f4c6-498b-87c5-6943b6f1f1a1','--region','0,0,367,127','--scale','4'],'mode':'high','read_only':True,'AI':0,'usd':0})
packet=fetch('comparison_packet02.png','d9b1bcd5-4948-4403-acc5-227f98fcf0ec','image.png')
native=fetch('comparison_native02.png','c4cc0b3e-f4c6-498b-87c5-6943b6f1f1a1','assets/south/full.png')
expected=np.zeros((80,320,4),dtype=np.uint8)
for p,(x,y)in zip(refs,[(20,40),(80,0),(160,0),(248,16)]):
    a=np.asarray(Image.open(p).convert('RGBA'));expected[y:y+a.shape[0],x:x+a.shape[1]]=a
assert np.array_equal(expected,np.asarray(Image.open(HERE/'comparison_packet02.png').convert('RGBA')))
expected=np.zeros((128,368,4),dtype=np.uint8)
positions=[(20,62),(80,43),(180,43),(276,28)]
for p,(x,y)in zip(refs,positions):
    a=np.asarray(Image.open(p).convert('RGBA'));expected[y:y+a.shape[0],x:x+a.shape[1]]=a
normalized=int(np.count_nonzero(np.any(expected[:,:,:3]!=0,axis=2)&(expected[:,:,3]==0)))
expected[expected[:,:,3]==0]=[0,0,0,0]
assert np.array_equal(expected,np.asarray(Image.open(HERE/'comparison_native02.png').convert('RGBA')))
zoom=expected.repeat(4,0).repeat(4,1);inspection=np.asarray(Image.open(HERE/'comparison_4x02.png').convert('RGBA'))
assert inspection.shape==(530,1472,4)
assert np.array_equal(inspection[18:][zoom[:,:,3]>0],zoom[zoom[:,:,3]>0])
variant=json.loads((HERE/'variant_pending02.json').read_text(encoding='utf-8'))
guards=json.loads((HERE/'geometry_guards02.json').read_text(encoding='utf-8'))
def points(poly):return ' '.join(f'{151+x*67/80:.8f},{66+y*67/80:.8f}'for x,y in poly)
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="384" height="192" viewBox="0 0 384 192">','<rect width="384" height="192" fill="#20272c"/>','<g font-family="sans-serif" font-size="9" fill="#e6e7df"><text x="12" y="16">ANÁLISE TAKE02: perfil47/56; PNGs intactos; não é captura Main</text><text x="12" y="30">Grelha32/64 = reserva lógica. Herói nominal; sem prova de contato.</text></g>','<path d="M56 88H88V120H56Z M152 72H216V136H152Z M184 72V136 M152 104H216" fill="none" stroke="#60727e" stroke-width=".5"/>',f'<image href="{uris[0]}" x="55" y="82" width="34" height="34" style="image-rendering:pixelated"/>',f'<image href="{uris[2]}" x="151" y="66" width="67" height="67" style="image-rendering:pixelated"/>',f'<image href="{uris[3]}" x="{284-32*47/56:.9f}" y="{104-60*47/56:.9f}" width="{64*47/56:.9f}" height="{64*47/56:.9f}" style="image-rendering:pixelated"/>',f'<polygon points="{points(variant["support_polygon_native"])}" fill="none" stroke="#f4c95b" stroke-width=".5"/>',f'<polygon points="{points(variant["face_polygon_native"])}" fill="none" stroke="#75d0e2" stroke-width=".5"/>']
for row in guards['cell_feedback_authored_plan']:
    x,y=row['clamped_native'];svg.append(f'<circle cx="{151+x*67/80:.8f}" cy="{66+y*67/80:.8f}" r=".8" fill="#e78067"/>')
svg+=['<g font-family="sans-serif" font-size="9" fill="#e6e7df"><text x="49" y="152">Pedra1×1</text><text x="150" y="152">Pedra2×2 take02</text><text x="253" y="152">Herói nominal47</text><text x="12" y="173">Amarelo: apoio. Azul: face autorada. Coral: pontos por célula.</text><text x="12" y="186">Escala analítica no SVG; os PNGs de produção não foram reamostrados.</text></g></svg>']
svg_path=DOCS/'stone_2x2_world_analysis02.svg';svg_text='\n'.join(svg)+'\n'
if svg_path.exists():assert svg_path.read_text(encoding='utf-8')==svg_text
else:svg_path.write_text(svg_text,encoding='utf-8')
compare={'input_sources_order':['smallstone','heldtake01','newtake02','currenthero'],'input_sources':refmeta,'native_comparison':native,'native_canvas':[368,128],'original_visible_RGBA_and_all_alpha_equal':True,'only_transparent_RGB_normalized_by_Workbench':normalized,'source_files_unchanged':True,'native_top_left_positions':positions,'native_ground_positions':[[40,88],[120,88],[220,88],[308,88]],'server_inspect4x':{'path':res(HERE/'comparison_4x02.png'),'sha256':sha(HERE/'comparison_4x02.png'),'returned_canvas':[1472,530],'server_title_height':18,'server_background_rgba':[31,37,44,255],'visible_source_RGBA_exact_nearest':True,'diagnostic_not_production_RGBA':True},'hero_native_canvas':[64,64],'hero_pivot':[32,60],'hero_scale_height':56,'profile_world_height':47,'native_PNG_is_not_rendered47_capture':True,'world_analysis':{'path':str(svg_path.relative_to(PROJECT)).replace('\\','/'),'sha256':sha(svg_path),'SVG_scaling_overlays_analysis_only':True,'large_draw_rect':[151,66,67,67],'small_draw_rect':[55,82,34,34]},'AI':0,'usd':0}
save(HERE/'comparison_guards02.json',compare)
ledger_path=ROOT/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
for kind,identifier,request,receipt,output in [('free_literal_comparison_join_take02','d9b1bcd5-4948-4403-acc5-227f98fcf0ec','comparison_join_request02.json','comparison_join_receipt02.json',packet),('free_literal_comparison_ground_alignment_take02','c4cc0b3e-f4c6-498b-87c5-6943b6f1f1a1','comparison_native_request02.json','comparison_native_receipt02.json',native),('readonly_native_comparison_inspect4x_take02','3ecc9595-68ba-4ef9-b717-7d44fc97e8e3','comparison_inspect_request02.json','comparison_inspect_receipt02.json',compare['server_inspect4x'])]:
    op={'kind':kind,'id':identifier,'request':res(HERE/request),'request_sha256':sha(HERE/request),'receipt':res(HERE/receipt),'receipt_sha256':sha(HERE/receipt),'output':output,'included_generations':0,'usd':0}
    old=[x for x in ledger['workbench_operations']if x['kind']==kind]
    if old:assert old==[op]
    else:ledger['workbench_operations'].append(op)
ledger['stage']='take02_source_geometry_frozen_pending_nativeQA'
ledger['held_take01']='QA-LARGE-STONE-01; entire01 retained, old sourcehand/ledger snapshot remain historical; noMain'
ledger_path.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
# Verify all immutable source/reference files of the held package, not its mutable ledger path.
held=json.loads((ROOT/'source_handoff01.json').read_text(encoding='utf-8'))
for row in held['files']+[held['authored_recipe']]:assert sha(PROJECT/row['path'][6:])==row['sha256']
for row in json.loads((ROOT/'source_freeze01.json').read_text(encoding='utf-8'))['sources']:assert sha(PROJECT/row['path'][6:])==row['sha256']
names=['source.png','layers.npz','recipe_server.json','recipe_authored02.json','executed_request02.json','receipt.json','measured02.json','variant_pending02.json','geometry_guards02.json','comparison_native02.png','comparison_4x02.png','comparison_guards02.json']
handoff={'kind':'stone2x2_take02_native_source_handoff','stage':'frozen_pending_independent_nativeQA','drawing_id':'199703cc-b32b-45a8-b15b-96c7d6565337','files':[{'path':res(HERE/n),'sha256':sha(HERE/n)}for n in names],'ledger':{'path':res(ledger_path),'sha256':sha(ledger_path),'operations_total':len(ledger['workbench_operations'])},'world_analysis':compare['world_analysis'],'held_take01_all14reference_files_unchanged':True,'take01_art_failure':'Closed lightcentral medallion and concentric frontV. Preserved in nativecompare for actualbeforeafter, not used as pixels in new recipe.','take02_intervention':'New angular unequal connected silhouette and open leftlight crown; no enclosed central bright ring, no nestedV/insetfront. Off-center slabs terminate separately. Entire20nativecommands authored from transparent, same own palette, no scaling/recolor/mirroring/copies.','author_visual_read':'Broad own boulder volume reads more naturally beside smallsource; no central closedpanel. IndependentQA must judge native volume/camera/light and remaining frontfacet angularity. No self-issued artapproval.','geometry_scope':'Real source3565opaque,1component,NPZ4layers exact,1612opaque face samples; supportcentroid40,45; ownheight11.725; face/polygons differ from held01 and are actuallyopaque. Godotcompile/Main/contact/cells/sort/spark not run by author.','AI_included':0,'usd':0,'nativeQA_approved':False,'Main_approved':False,'published':False}
save(ROOT/'source_handoff02.json',handoff)
print(json.dumps({'native':native,'handoff_sha256':sha(ROOT/'source_handoff02.json'),'ledger_sha256':sha(ledger_path),'variant_sha256':sha(HERE/'variant_pending02.json'),'geometry_sha256':sha(HERE/'geometry_guards02.json'),'ops_total':len(ledger['workbench_operations']),'AI':0,'usd':0}))
