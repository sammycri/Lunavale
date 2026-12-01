"""Read own RGBA sources and write a proposed exact Workbench recipe only.

No raster is rendered, saved, uploaded or submitted by this program. Root/QA
must approve this explicit mask/occlusion plan before either free edit is sent.
"""
from pathlib import Path
from PIL import Image
import hashlib
import json

HERE = Path(__file__).resolve().parent
SW = HERE.parent
PROJECT = HERE.parents[7]
RAW = PROJECT / 'assets/art/action_v6/mining_family01/body/down_left/raw01/03.png'
ROWS = {39:(40,44),40:(40,44),41:(40,44),42:(40,44),43:(40,44),44:(38,44),45:(37,44),46:(37,43),47:(39,42),48:(38,41)}
AMBIGUOUS_THIGH_UNDERPAINT = {(38,48),(39,48)}

def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def color(pixel): return '#' + bytes(pixel).hex()
def pixels(path):
    image = Image.open(path).convert('RGBA')
    if image.size != (64,64): raise ValueError(str(path))
    return {(x,y):image.getpixel((x,y)) for y in range(64) for x in range(64)}
def write(path, value):
    path.parent.mkdir(parents=True,exist_ok=True)
    text = json.dumps(value,indent=2) + '\n'
    if path.exists() and path.read_text(encoding='utf-8') != text: raise ValueError('Preserve earlier proposal: '+str(path))
    if not path.exists(): path.write_text(text,encoding='utf-8')

source = pixels(RAW)
mask = {(x,y) for y,(left,right) in ROWS.items() for x in range(left,right+1) if source[x,y][3]}
if len(mask) != 55: raise ValueError('Unexpected source assembly pixel count')
summary = []
for pose,dy in [('contact02',7),('settle03',8)]:
    original = SW/pose/'candidate.png'
    old = pixels(original)
    previous_plan = json.loads((SW/pose/'plan.json').read_text(encoding='utf-8'))
    if sha(RAW) != previous_plan['source_sha256']: raise ValueError('Raw identity source changed')
    # Only literal retained old assembly pixels are erased. Already authored
    # forward torso/forearm pixels within the source mask are protected.
    erased = {p for p in mask if old[p] == source[p] and p not in AMBIGUOUS_THIGH_UNDERPAINT}
    preserved_current = mask-erased
    proposed = dict(old) # Proposed color ledger, never an output raster.
    for p in erased: proposed[p] = (0,0,0,0)
    visible,occluded = [],[]
    for x,y in sorted(mask,key=lambda p:(p[1],p[0])):
        target = (x-3,y+dy)
        row = {'source':[x,y],'destination':list(target),'source_rgba':color(source[x,y]),'current_foreground_rgba':color(proposed[target])}
        if proposed[target][3]:
            row['reason'] = 'Current forward torso/arm/hip/leg silhouette occludes moved back assembly; retain current RGBA literally.'
            occluded.append(row)
        else:
            proposed[target] = source[x,y]
            visible.append(row)
    hdx,hdy = previous_plan['head_translation']
    protected_head = {(x+hdx,y+hdy) for x,y in previous_plan['head_source_pixels']}
    protected_ground = {tuple(p) for p in previous_plan['ground_support_pixels']}
    protected_hands = set()
    for part in ['near','far']:
        dx,hy = previous_plan[part+'_hand_translation']
        for sy,span in previous_plan[part+'_rows'].items():
            for sx in range(span[0],span[1]+1):
                if source[sx,int(sy)][3]: protected_hands.add((sx+dx,int(sy)+hy))
    protected = protected_head|protected_ground|protected_hands|AMBIGUOUS_THIGH_UNDERPAINT
    if any(proposed[p] != old[p] for p in protected): raise ValueError('Protected identity, palms/cuffs, support or thigh altered')
    # This mask deliberately preserves all current opaque foreground at the
    # new position. No leg is reconstructed by guessing its brown material.
    if any(proposed[p] != old[p] for p in preserved_current): raise ValueError('Current authored foreground at old assembly mask changed')
    changes = [[x,y,color(old[x,y]),color(proposed[x,y])] for y in range(64) for x in range(64) if old[x,y] != proposed[x,y]]
    allowed = erased|{tuple(row['destination']) for row in visible}
    if any((x,y) not in allowed for x,y,_,_ in changes): raise ValueError('Change outside the explicit old/new assembly mask')
    # Check connectivity as a diagnostic; source anatomy still requires eyes.
    opaque = {p for p,c in proposed.items() if c[3]}
    components = []
    pending = set(opaque)
    while pending:
        seed = min(pending);pending.remove(seed);component={seed};queue=[seed]
        while queue:
            x,y = queue.pop()
            for yy in range(y-1,y+2):
                for xx in range(x-1,x+2):
                    q=(xx,yy)
                    if q in pending: pending.remove(q);component.add(q);queue.append(q)
        components.append(component)
    largest = max(components,key=len)
    new_pixels = {tuple(row['destination']) for row in visible}
    if not new_pixels<=largest: raise ValueError('Proposed back assembly creates a detached component')
    lower = min(p[1] for p in allowed);upper = max(p[1] for p in allowed)
    left = min(p[0] for p in allowed);right = max(p[0] for p in allowed)
    plan = {'review_status':'PROPOSAL_ONLY_ROOT_AND_QA_MASK_REVIEW_BEFORE_ANY_WORKBENCH_EDIT','direction':'down_left','pose':2 if pose=='contact02' else 3,
        'input':'res://'+original.relative_to(PROJECT).as_posix(),'input_sha256':sha(original),'raw_identity_source':'res://'+RAW.relative_to(PROJECT).as_posix(),'raw_source_sha256':sha(RAW),
        'raw_assembly_rows_inclusive':ROWS,'raw_assembly_pixels':[[x,y,color(source[x,y])]for x,y in sorted(mask,key=lambda p:(p[1],p[0]))],
        'interpretation':'Source back-coat/satchel assembly, upper fixed_satchel green/brown stem and curved brown base. Lower row48x38/39 shadow is ambiguous over thigh and retained as explicit underpaint, not erased by color classification.',
        'translation':[-3,dy],'old_literal_assembly_pixels_erased':[[x,y,color(old[x,y])]for x,y in sorted(erased,key=lambda p:(p[1],p[0]))],
        'current_authored_foreground_in_old_mask_preserved':[[x,y,color(old[x,y])]for x,y in sorted(preserved_current,key=lambda p:(p[1],p[0]))],
        'ambiguous_thigh_underpaint_preserved':[[x,y,color(old[x,y])]for x,y in sorted(AMBIGUOUS_THIGH_UNDERPAINT)],
        'moved_source_pixels_visible':visible,'moved_source_pixels_occluded_by_current_foreground':occluded,
        'body_front_occlusion_order':'Moved original back assembly behind literal current torso/arms/hip/leg. Existing opaque foreground always wins; no upper boot/cloth is recolored for exposure.',
        'local_roi_inclusive':[left,lower,right,upper],'head_pixels_preserved':len(protected_head),'hands_cuffs_pixels_preserved':len(protected_hands),'ground_pixels_preserved':len(protected_ground),
        'outside_remanage_rgba_exact':True,'head_palms_cuffs_ground_exact':True,'current_foreground_at_new_position_exact':True,'stitches':[],
        'opaque8_components_sizes':sorted([len(c)for c in components],reverse=True),'new_back_pixels_in_main8_component':True,'pixel_changes':len(changes),'new_opaque_pixels':len(opaque),
        'unchanged':['tool metadata','pivots','canvas','palms','head identity','feet/support','current front cloth and legs','timing','all other poses/views','original rejected candidates and receipts'],
        'scope':'Read RGBA and propose exact Workbench pixel operations only. No local raster, AI generation, tool call, Main/profile edit or visual acceptance. Root/QA must approve before submitting.'}
    folder = HERE/pose
    write(folder/'plan.json',plan)
    write(folder/'patch.json',[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':changes,'reason':'Local complete own back-coat/satchel assembly follows bowed torso by fixed−3,+7/8. Preserve source identity/head, true palms/cuffs, foreground cloth/legs, support and all other pixels. Old unflexed hook and curved base are removed only by exact ownership mask, not brown color matching. Moved assembly occluded naturally behind current forward silhouette.'}])
    summary.append({'pose':pose,'input_sha256':sha(original),'mask_source_pixels':len(mask),'erased':len(erased),'visible_moved':len(visible),'occluded_moved':len(occluded),'pixel_changes':len(changes),'local_roi_inclusive':[left,lower,right,upper],'new_opaque_pixels':len(opaque)})
write(HERE/'proposal_summary.json',{'status':'awaiting root/QA exact mask review, no submitted operation','source_sha256':sha(RAW),'poses':summary,'ai_generations':0,'usd':0})
print(json.dumps(summary))
