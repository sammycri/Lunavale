"""Download existing free results, verify literal refs and write technical handoff. No raster writes."""
from pathlib import Path
from PIL import Image
import base64,hashlib,json,urllib.request,numpy as np
HERE=Path(__file__).resolve().parent;ROOT=HERE.parent;PROJECT=HERE.parents[5]
DOCS=PROJECT/'docs/evidence/e1_tile_alignment_20261022'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    s=json.dumps(v,indent=2)+'\n'
    if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else:p.write_text(s,encoding='utf-8')
def fetch(name,identifier,route):
    p=HERE/name;url='https://api.pixellab.ai/mcp/pixel-tools/'+identifier+'/'+route
    if not p.exists():
        staging=p.with_name(p.name+'.download');urllib.request.urlretrieve(url,staging);staging.replace(p)
    return {'path':res(p),'sha256':sha(p),'url':url}
refs=[PROJECT/'assets/art/tile_resources_v1/pilot_stone01/source.png',HERE/'source.png',PROJECT/'assets/art/motion_v3/hero/idle/down/00.png']
reference_inputs=[{'path':res(p),'sha256':sha(p)}for p in refs]
join_request={'argv':['join']+['data:image/png;base64,'+base64.b64encode(p.read_bytes()).decode()for p in refs]+['--as','sheet','--columns','3'],'mode':'low','input_hashes':reference_inputs,'AI':0,'usd':0}
save(HERE/'comparison_join_request01.json',join_request)
recipe=json.loads((HERE/'comparison_native_recipe01.json').read_text(encoding='utf-8'))
save(HERE/'comparison_native_request01.json',{'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),'--sources',json.dumps({'south':'87cc24a5-89c0-48f5-9768-992cf1d43443'},separators=(',',':'))],'mode':'low','AI':0,'usd':0})
save(HERE/'comparison_inspect_request01.json',{'argv':['inspect','de2427d7-d996-454f-8d39-88f268386918','--region','0,0,287,127','--scale','4'],'mode':'high','read_only':True,'AI':0,'usd':0})
join=fetch('comparison_packet01.png','87cc24a5-89c0-48f5-9768-992cf1d43443','image.png')
native=fetch('comparison_native01.png','de2427d7-d996-454f-8d39-88f268386918','assets/south/full.png')
expected=np.zeros((80,240,4),dtype=np.uint8)
for p,(x,y)in zip(refs,[(20,40),(80,0),(168,16)]):
    a=np.asarray(Image.open(p).convert('RGBA'));expected[y:y+a.shape[0],x:x+a.shape[1]]=a
assert np.array_equal(expected,np.asarray(Image.open(HERE/'comparison_packet01.png').convert('RGBA')))
expected=np.zeros((128,288,4),dtype=np.uint8)
for p,(x,y)in zip(refs,[(20,62),(100,43),(196,28)]):
    a=np.asarray(Image.open(p).convert('RGBA'));expected[y:y+a.shape[0],x:x+a.shape[1]]=a
transparent_rgb_normalized=int(np.count_nonzero(np.any(expected[:,:,:3]!=0,axis=2)&(expected[:,:,3]==0)))
# Workbench alpha-compositing normalizes hidden RGB of hero alpha0 pixels.
# Every visible source RGBA and every alpha value must remain byte-exact.
expected[expected[:,:,3]==0]=[0,0,0,0]
assert np.array_equal(expected,np.asarray(Image.open(HERE/'comparison_native01.png').convert('RGBA')))
# Inspect is a server-returned diagnostic enlargement, never an authored source.
enlarged=np.asarray(Image.open(HERE/'comparison_4x01.png').convert('RGBA'))
assert enlarged.shape==(530,1152,4)
expected_zoom=expected.repeat(4,axis=0).repeat(4,axis=1)
assert np.array_equal(enlarged[18:][expected_zoom[:,:,3]>0],expected_zoom[expected_zoom[:,:,3]>0])
small=json.loads((PROJECT/'assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json').read_text(encoding='utf-8'))
large=json.loads((HERE/'variant_pending01.json').read_text(encoding='utf-8'))
cells=json.loads((ROOT/'geometry_design01.json').read_text(encoding='utf-8'))['cell_feedback_planned']
data_uris=['data:image/png;base64,'+base64.b64encode(p.read_bytes()).decode()for p in refs]
def poly(points,origin,scale):return ' '.join(f'{origin[0]+x*scale:.8f},{origin[1]+y*scale:.8f}'for x,y in points)
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="384" height="192" viewBox="0 0 384 192">','<rect width="384" height="192" fill="#20272c"/>','<g font-family="sans-serif" font-size="9" fill="#e6e7df"><text x="12" y="16">ANÁLISE: perfil47/56; imagens-fonte intactas; não é captura Main</text><text x="12" y="30">Grelha32/64 = reserva lógica. Herói nominal; sem prova de contato.</text></g>']
for x,y,size in [(56,88,32),(152,72,64)]:
    svg.append(f'<rect x="{x}" y="{y}" width="{size}" height="{size}" fill="none" stroke="#60727e" stroke-width=".5"/>')
    if size==64:svg.extend(['<path d="M184 72V136 M152 104H216" fill="none" stroke="#60727e" stroke-width=".5"/>'])
svg.extend([f'<image href="{data_uris[0]}" x="55" y="82" width="34" height="34" style="image-rendering:pixelated"/>',f'<image href="{data_uris[1]}" x="151" y="66" width="67" height="67" style="image-rendering:pixelated"/>',f'<image href="{data_uris[2]}" x="{284-32*47/56:.9f}" y="{104-60*47/56:.9f}" width="{64*47/56:.9f}" height="{64*47/56:.9f}" style="image-rendering:pixelated"/>'])
svg.append(f'<polygon points="{poly(large["support_polygon_native"],[151,66],67/80)}" fill="none" stroke="#f4c95b" stroke-width=".5"/>')
svg.append(f'<polygon points="{poly(large["face_polygon_native"],[151,66],67/80)}" fill="none" stroke="#75d0e2" stroke-width=".5"/>')
for cell in cells:
    x,y=cell['clamped_native'];svg.append(f'<circle cx="{151+x*67/80:.8f}" cy="{66+y*67/80:.8f}" r=".8" fill="#e78067"/>')
svg.extend(['<g font-family="sans-serif" font-size="9" fill="#e6e7df"><text x="49" y="152">Pedra1×1</text><text x="150" y="152">Pedra2×2 própria</text><text x="253" y="152">Herói nominal47</text><text x="12" y="173">Amarelo: apoio. Azul: face autorada. Coral: pontos por célula.</text><text x="12" y="186">Escala analítica no SVG; os PNGs de produção não foram reamostrados.</text></g></svg>'])
svg_path=DOCS/'stone_2x2_world_analysis01.svg';svg_text='\n'.join(svg)+'\n'
if svg_path.exists():assert svg_path.read_text(encoding='utf-8')==svg_text
else:svg_path.write_text(svg_text,encoding='utf-8')
compare_guard={'input_sources':reference_inputs,'native_comparison':native,'native_canvas':[288,128],'original_visible_RGBA_all_equal':True,'all_original_alpha_values_equal':True,'transparent_RGB_normalized_by_Workbench_compositing':transparent_rgb_normalized,'transparent_RGB_note':'2878alpha0 hero pixels carried hidden RGB[1,3,7] in the source packet; the draw copy alpha-composites them to[0,0,0,0]. No visible pixel changed. Original hero PNG bytes remain untouched.','sources_unscaled_unrotated':True,'native_top_left_positions':[[20,62],[100,43],[196,28]],'common_ground_line_y':88,'native_ground_positions':[[40,88],[140,88],[228,88]],'server_inspect4x':{'path':res(HERE/'comparison_4x01.png'),'sha256':sha(HERE/'comparison_4x01.png'),'returned_canvas':[1152,530],'server_title_height':18,'server_background_rgba':[31,37,44,255],'visible_RGBA_exact_nearest_enlargement':True,'diagnostic_not_production_RGBA_source':True},'hero_catalog':'res://assets/art/motion_v3/catalog.json','hero_native_canvas':[64,64],'hero_pivot':[32,60],'hero_scale_height':56,'profile_world_height':47,'native_PNG_is_not_rendered47_capture':True,'world_analysis_SVG':str(svg_path.relative_to(PROJECT)).replace('\\','/'),'world_analysis_svg_sha256':sha(svg_path),'SVG_nominal_scaling_is_analysis_only':True,'world_analysis_resource_rects':{'small':[55,82,34,34],'large':[151,66,67,67]},'AI':0,'usd':0}
save(HERE/'comparison_guards01.json',compare_guard)
ledger_path=ROOT/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
newops=[{'kind':'free_literal_comparison_join','image_id':'87cc24a5-89c0-48f5-9768-992cf1d43443','request':res(HERE/'comparison_join_request01.json'),'receipt':res(HERE/'comparison_join_receipt01.json'),'output':join},{'kind':'free_literal_comparison_ground_alignment','drawing_id':'de2427d7-d996-454f-8d39-88f268386918','request':res(HERE/'comparison_native_request01.json'),'receipt':res(HERE/'comparison_native_receipt01.json'),'output':native},{'kind':'readonly_native_comparison_inspect4x','image_id':'570d341e-714e-4bd8-b407-2e18a98c226d','request':res(HERE/'comparison_inspect_request01.json'),'receipt':res(HERE/'comparison_inspect_receipt01.json'),'output':compare_guard['server_inspect4x']}]
for op in newops:
    op['request_sha256']=sha(PROJECT/op['request'][6:]);op['receipt_sha256']=sha(PROJECT/op['receipt'][6:]);op['included_generations']=0;op['usd']=0
    old=[x for x in ledger['workbench_operations']if x['kind']==op['kind']]
    if old:assert old==[op]
    else:ledger['workbench_operations'].append(op)
ledger['stage']='source_and_geometry_frozen_pending_nativeQA'
ledger.setdefault('scope_history_pre_drawing',ledger['scope'])
ledger['scope']='Only original stone2x2 source and exact technical references. Root released material-specific stone branch from accepted stone1x1; no expansion of unaccepted materials, no E2 states, no Main or publication.'
ledger_path.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
for row in json.loads((ROOT/'source_freeze01.json').read_text(encoding='utf-8'))['sources']:assert sha(PROJECT/row['path'][6:])==row['sha256']
package=['source.png','layers.npz','recipe_server.json','measured01.json','variant_pending01.json','geometry_guards01.json','comparison_native01.png','comparison_4x01.png','comparison_guards01.json','receipt.json','executed_request01.json']
handoff={'kind':'stone2x2_native_source_handoff','stage':'frozen_pending_independent_nativeQA','source_id':'e14de411-76da-4514-9363-5f850d7ebc69','files':[{'path':res(HERE/name),'sha256':sha(HERE/name)}for name in package],'authored_recipe':{'path':res(ROOT/'recipe_authored01.json'),'sha256':sha(ROOT/'recipe_authored01.json')},'ledger':{'path':res(ledger_path),'sha256':sha(ledger_path)},'world_analysis':{'path':str(svg_path.relative_to(PROJECT)).replace('\\','/'),'sha256':sha(svg_path)},'material_specific_branch':'Stone1x1 had accepted Main8views4tiers+88RGBAcontrol. Stone2x2 own source is independent of new small material gates. All other large materials remain gated by their own small Main acceptance. Historical prepared blocked plan remains preserved.','source_authorship':'New connected native80 mass with4original layers; no repeated small silhouettes, scaling, mirroring or external pixels. Comparison copies original reference pixels only.','visual_self_review':'Readable connected broad boulder and same muted greenstone light/palette at native density. Central rounded light front facet and repeated inward angled front planes may read as a carved panel; ask independent nativeQA to judge natural rock volume before any integration. No self-issued artistic acceptance.','geometry_limits':'1949opaque face samples and source centering/alpha/quantization prove metadata only. The authored11.725height is not a recovered 3Dmeasurement. Per-cell clamp, metal contact, spark plane and sort still need actual Main proof.','AI_included':0,'usd':0,'Godot_executed':False,'nativeQA_approved':False,'Main_approved':False,'published':False}
save(ROOT/'source_handoff01.json',handoff)
print(json.dumps({'native':native,'handoff_sha256':sha(ROOT/'source_handoff01.json'),'ledger_sha256':sha(ledger_path),'geometry_sha256':sha(HERE/'geometry_guards01.json'),'variant_sha256':sha(HERE/'variant_pending01.json'),'ops':len(ledger['workbench_operations']),'AI':0,'usd':0}))
