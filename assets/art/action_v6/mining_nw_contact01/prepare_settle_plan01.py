"""Read-only native source analysis; write JSON recipes/guards only, never a PNG.

This is a reversible preflight plan. It neither calls PixelLab nor installs a
profile, and must not be interpreted as a body/rig/cycle approval.
"""
from pathlib import Path
from PIL import Image
import hashlib
import json

ROOT = Path(__file__).resolve().parent
PROJECT = ROOT.parents[3]
OUT = ROOT / 'body/up_left/settle03/planning01'
PROFILE = PROJECT / 'assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json'
SOURCE_DIR = PROJECT / 'assets/art/action_v6/mining_family01/body/up_left'

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def res(path):
    return 'res://' + path.relative_to(PROJECT).as_posix()

def encoded_sha(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True, separators=(',', ':'), ensure_ascii=False).encode('utf-8')).hexdigest()

def save(name, value):
    path = OUT / name
    path.parent.mkdir(parents=True, exist_ok=True)
    text = json.dumps(value, indent=2, ensure_ascii=False) + '\n'
    if path.exists():
        assert path.read_text(encoding='utf-8') == text, path
    else:
        path.write_text(text, encoding='utf-8')
    return {'path': res(path), 'sha256': sha(path)}

def regions(points):
    answer = []
    for y in sorted({p[1] for p in points}):
        xs = sorted(x for x, py in points if py == y)
        start = previous = xs[0]
        for x in xs[1:]:
            if x > previous + 1:
                answer.append([start, y, previous, y])
                start = x
            previous = x
        answer.append([start, y, previous, y])
    return answer

profile = json.loads(PROFILE.read_text(encoding='utf-8'))
assert sha(PROFILE) == 'ee1f568d33f54f604706c5166a4db2dd8d72247128293ba2239be197ef598867'
clip = profile['directions']['up_left']['clip']
frame = clip['frames'][3]
source = SOURCE_DIR / 'raw01/03.png'
assert sha(source) == 'd464afd03b191be98c92b21c56775ed0bbdf8768fbb6780037ffa8ffd65be1b9'
raw = Image.open(source).convert('RGBA')
base = Image.open(SOURCE_DIR / 'layers/body_base.png').convert('RGBA')
front = Image.open(SOURCE_DIR / 'layers/hands_front.png').convert('RGBA')
assert raw.size == (64, 64)
visible = {(x, y) for y in range(64) for x in range(64) if raw.getpixel((x, y))[3]}
distal = {(x, y) for x, y in visible if front.getpixel((192 + x, y))[3]}
assert len(visible) == 884 and len(distal) == 84
for y in range(64):
    for x in range(64):
        b, h = base.getpixel((192 + x, y)), front.getpixel((192 + x, y))
        assert not (b[3] and h[3])
        assert (h if h[3] else b) == raw.getpixel((x, y))

# The source itself is authoritative. These are opaque selections, not broad
# rectangles certified as hand/skin. The satchel includes its lower border;
# existing trouser/boot pixels render in front at the compressed overlap.
head = {(x, y) for x, y in visible if y <= 24}
upper = {(x, y) for x, y in visible if 25 <= y <= 41} - distal
bag = {(x, y) for x, y in visible if 42 <= y <= 49 and 22 <= x <= 31}
fixed = visible - head - upper - bag - distal
parts = [('head', head, (0, 1)), ('upper_body', upper, (0, 1)),
         ('satchel_lower', bag, (0, 1)), ('fixed_lower_body', fixed, (0, 0)),
         ('forearms_cuff_palm', distal, (0, 2))]
assert sum(len(points) for _, points, _ in parts) == len(visible)
assert not head & distal
assert all((x, y) in fixed for x, y in visible if y >= 50)

# Coordinate/provenance tables only: this does not create a raster or image.
destinations = {}
for order, (name, points, delta) in enumerate(parts):
    for x, y in sorted(points):
        at = (x + delta[0], y + delta[1])
        assert 0 <= at[0] < 64 and 0 <= at[1] < 64
        destinations.setdefault(at, []).append({'part': name, 'source': [x, y],
            'rgba': '#' + bytes(raw.getpixel((x, y))).hex(), 'draw_order': order})
collisions = [{'destination': list(at), 'contributors': contributors,
               'visible_contributor': contributors[-1]}
              for at, contributors in sorted(destinations.items()) if len(contributors) > 1]
surviving = {at: contributors[-1] for at, contributors in destinations.items()}

# Explicit joins use copied, existing sleeve pixels; do not extrude hair,
# fingers or a hidden second hand. Native QA decides whether the copied seams
# actually read as elbow/cuff rather than merely forming a connected alpha.
seams = []
for at, contributor in sorted(surviving.items()):
    if contributor['part'] != 'forearms_cuff_palm':
        continue
    for dx, dy in ((1, 0), (0, 1), (0, -1)):
        neighbour = (at[0] + dx, at[1] + dy)
        other = surviving.get(neighbour)
        if other and other['part'] == 'upper_body':
            seams.append({'distal_destination': list(at), 'distal_source': contributor['source'],
                          'distal_rgba': contributor['rgba'], 'cloth_destination': list(neighbour),
                          'cloth_source': other['source'], 'cloth_rgba': other['rgba']})

selections = {name: {'regions': regions(points)} for name, points, _ in parts}
layers = [{'id': name, 'name': name} for name, _, _ in parts]
nodes = {name: {'layer': name, 'at': list(delta), 'draw': [
    {'op': 'copy', 'part': name, 'method': 'nearest'}]} for name, _, delta in parts}
recipe = {
    'job': {'canvas': [64, 64], 'frame_count': 1, 'durations_ms': [100],
            'views': [{'id': 'south', 'offset': [0, 0], 'protected_regions': [
                {'name': 'literalUpperBootOpaqueRow50', 'region': [25, 50, 34, 50], 'mode': 'source_pixels'},
                {'name': 'literalLowerBodyGroundFeet', 'region': [0, 51, 63, 63], 'mode': 'source_pixels'}]}],
            'source_bookends_exact': False, 'body_palette_exact': True,
            'require_clear_border': True, 'overview_scale': 6},
    'scene': {'palette': {}, 'layers': layers,
              'views': {'south': {'selections': selections, 'nodes': nodes}}}}
refs = {}
for path_string, expected in profile['source_hashes'].items():
    p = PROJECT / path_string.removeprefix('res://')
    assert sha(p) == expected, p
    refs[path_string] = expected
for p in [SOURCE_DIR / 'raw01' / f'{i:02d}.png' for i in range(5)]:
    refs[res(p)] = sha(p)
refs[res(PROFILE)] = sha(PROFILE)

observations = []
palms = json.loads((SOURCE_DIR / 'palm_observations.json').read_text(encoding='utf-8'))['observations']
for i in (1, 3, 4):
    obs = palms[i]
    observations.append({'historical_index': i, 'source': res(SOURCE_DIR / 'raw01' / f'{i:02d}.png'),
        'sha256': sha(SOURCE_DIR / 'raw01' / f'{i:02d}.png'),
        'primary': obs['primary'], 'secondary': obs['secondary'],
        'front_rows_inclusive_y_x0_x1': obs['front_rows_inclusive_y_x0_x1'],
        'current_rig': clip['frames'][i]['tool']})
assert raw.getpixel((22, 30)) == (254, 161, 91, 255) and (22, 30) in distal

mask_document = {
    'status': 'plan_only_not_submitted_not_anatomy_approved',
    'scope': 'Only future new NW K3. Contact candidate K2 is separate literal oldK3 static trial owned by integration.',
    'source': {'path': res(source), 'sha256': sha(source), 'canvas': [64, 64], 'opaque': 884,
               'existing_exact_partition': {'body_base': 800, 'hands_front': 84}},
    'parts': [{'name': name, 'source_opaque_pixels': len(points), 'native_delta': list(delta),
               'regions_xyxy_inclusive': regions(points)} for name, points, delta in parts],
    'anatomical_intention': {
        'head_neck': 'Rigid existing face/hair/head+1Y; upper-body neck/shoulders also+1Y. No repainted face or disconnected neck.',
        'arm': 'Actual 84px distal forearm/cuff/palm+2Y. Existing contiguous source cloth connects the proximal cuff; exact seam witnesses listed. No hair/skin extrusion.',
        'torso_hip': 'Whole shirt/back/shoulders/strap through y41+1Y. Waist compresses above literal legs.',
        'satchel': 'Conservative actual orange satchel/border x22..31,y42..49+1Y, connected to moving strap. Literal trouser/leg layer in front at collisions; inspect lower border, do not certify it from mask counts.',
        'support': 'All source opaque pixels y>=50 literal, plus right-leg pixels excluded from satchel. No actor/pivot/boot translation; lower canvas remains clear.'},
    'draw_order': [name for name, _, _ in parts],
    'coordinate_only_overlap_table': collisions,
    'copied_cloth_cuff_seam_witnesses_not_anatomical_certification': seams,
    'manual_palette_patch_pixels': [],
    'primary_predicted_only': {'source': [22, 30], 'source_rgba': '#fea15bff', 'destination': [22, 32],
                               'must_reobserve_actual_result': True},
    'secondary': {'active': False, 'reason': 'Existing far hand occluded; no inferred visible palm is added.'},
    'predicted_rig_only': {'view_id': 'up_left_north_middle', 'origin': [22, 32],
        'rotation': frame['tool']['rotation'], 'depth': frame['tool']['depth'],
        'tool_pixels_anchors_segments_tiers_unchanged': True},
    'review_risks': ['Satchel bottom overlap with literal left trouser may read as a cut/hook; reject if so.',
        'Copied shoulder/cuff joins must read anatomically, not only alpha-connected.',
        'One pixel head/trunk and two pixel cuff must read as impact settling rather than body teleport.',
        'Actual new K3 must be distinct from newK2 and K4; no blank/duplicate pose.',
        'Static K2 trial does not approve newK3, full cycle, hidden hand or publication.'],
    'operations_sent': 0, 'AI_included': 0, 'usd': 0}
guards = {'stage': 'preflight_source_only', 'source_references': refs,
          'profile_file_sha256': sha(PROFILE), 'profile_equipment_canonical_sha256': encoded_sha(profile['equipment']),
          'other_seven_direction_canonical_sha256': {d: encoded_sha(v) for d, v in profile['directions'].items() if d != 'up_left'},
          'nw_frames_0_1_4_canonical_sha256': {str(i): encoded_sha(clip['frames'][i]) for i in (0, 1, 4)},
          'nw_current_K3_canonical_sha256': encoded_sha(frame),
          'contract': {'canvas': [64, 64], 'pivot': [32, 60], 'registration_offset': [0, 0], 'scale_height': 56,
              'duration_ms': 475, 'contact_ms': 140, 'pose_durations_ms': [100, 40, 40, 220, 75],
              'legacy_contact_native_unchanged': clip['contact_native']},
          'predicted_guard_conditions_after_future_draw': [
              'Exact original RGBA for all exposed source y>=50 and no opaque new pixels outside canvas64.',
              'Source head colors and shape copied rigid+1Y, without repaint/recolor.',
              'Whole new front mask copies the original 84px+2Y; actual palm22,32 must be real visible skin.',
              'No tool pixels in body; exact complementary base/front partition after native body gate.',
              'No runtime target fitting or world-position dependent changes; no source mineral change.',
              'Source/currentprofile48hashes and other7clips/frames0/1/4 remain literal.'],
          'no_png_written': True, 'no_service_call': True, 'no_profile_installed': True}

files = [save('recipe_draft01.json', recipe), save('anatomy_masks_draft01.json', mask_document),
         save('source_guards01.json', guards), save('source_pose_observations01.json', observations)]
manifest = {'status': 'planning_only_waiting_static_K2_gate_and_root_draw_authorization',
            'scope': 'NW newK3 only', 'files': files, 'operation_count': 0, 'AI_included': 0, 'usd': 0,
            'request_not_built_or_sent': True, 'no_png_or_profile_written': True,
            'fallback': 'Stop and revise the masks if native anatomy fails; no automatic retry, AI or paid fallback.'}
print(json.dumps({'manifest': save('plan_manifest01.json', manifest), 'parts': mask_document['parts'],
    'overlaps': len(collisions), 'seam_witnesses': len(seams), 'files': files}, ensure_ascii=False))
