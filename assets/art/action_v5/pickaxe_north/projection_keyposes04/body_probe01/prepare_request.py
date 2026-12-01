"""Prepare the one authorized N04 skeleton request; no raster edits or runtime."""
from pathlib import Path
import base64, hashlib, json, math

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
SOURCE = ROOT / 'assets/art/motion_v3/hero/idle/up/00.png'
proposal = json.loads((HERE.parent / 'body_three_pose_proposal.json').read_text())
assert hashlib.sha256(SOURCE.read_bytes()).hexdigest() == proposal['idle_sha256']
LABELS = ['NOSE', 'NECK', 'RIGHT SHOULDER', 'RIGHT ELBOW', 'RIGHT ARM',
          'LEFT SHOULDER', 'LEFT ELBOW', 'LEFT ARM', 'RIGHT HIP', 'RIGHT KNEE',
          'RIGHT LEG', 'LEFT HIP', 'LEFT KNEE', 'LEFT LEG', 'RIGHT EYE',
          'LEFT EYE', 'RIGHT EAR', 'LEFT EAR']
MAP = {'NECK': 'neck', 'RIGHT SHOULDER': 'shoulder_R', 'RIGHT ELBOW': 'elbow_R',
       'RIGHT ARM': 'wrist_R', 'LEFT SHOULDER': 'shoulder_L', 'LEFT ELBOW': 'elbow_L',
       'LEFT ARM': 'wrist_L', 'RIGHT HIP': 'hip_R', 'RIGHT KNEE': 'knee_R',
       'RIGHT LEG': 'ankle_R', 'LEFT HIP': 'hip_L', 'LEFT KNEE': 'knee_L',
       'LEFT LEG': 'ankle_L'}

def api_frame(joints, reference=False):
    # These five points are inferred beneath the back hair, never visible face pixels.
    cx, cy = joints['head_center']
    points = {label: joints[joint] for label, joint in MAP.items()}
    points.update({'NOSE': [cx, cy + 4], 'RIGHT EYE': [cx + 3, cy + 1],
                   'LEFT EYE': [cx - 3, cy + 1], 'RIGHT EAR': [cx + 10, cy + 5],
                   'LEFT EAR': [cx - 10, cy + 5]})
    out = []
    for label in LABELS:
        x, y = points[label]
        if label in ['NOSE', 'RIGHT EYE', 'LEFT EYE']:
            z, depth = -12, 48  # Far/front face is hidden behind the north/back head.
        elif label.endswith('EAR'):
            z, depth = 7, 144
        elif label == 'NECK':
            z, depth = -2, 112
        elif label.endswith('ELBOW') or label.endswith('ARM'):
            z, depth = (5, 144) if reference else (-3, 100)
        elif label.endswith('LEG'):
            z, depth = 4, 148
        elif label.endswith('KNEE'):
            z, depth = 3, 136
        else:
            z, depth = 2, 128
        out.append({'label': label, 'x': x / 64, 'y': y / 64,
                    'z_index': z, 'depth': depth})
    return out

reference = api_frame(proposal['joints18_reference_native'], True)
frames = [api_frame(p['joints18_native_proposed']) for p in proposal['poses']]
for frame in [reference] + frames:
    assert len(frame) == 18 and {v['label'] for v in frame} == set(LABELS)
    for point in frame:
        assert all(math.isfinite(point[k]) and 0 <= point[k] <= 1 for k in ['x', 'y'])
        assert isinstance(point['z_index'], int) and 0 <= point['depth'] <= 255
for frame in frames:
    for foot in ['LEFT LEG', 'RIGHT LEG']:
        actual = next(p for p in frame if p['label'] == foot)
        original = next(p for p in reference if p['label'] == foot)
        assert (actual['x'], actual['y']) == (original['x'], original['y'])

request = {
    'action': 'heavy mining',
    'description': 'Young chibi male adventurer seen strictly from behind, messy brown hair with an irregular tufted crown and curved broken warm highlight, teal blue-green shirt with ochre cuffs and waist belt, diagonal brown leather strap and small side pouch, brown trousers and brown boots, warm medium skin, two empty bare hands, no held object, no weapon, no tool; back of head only, face and eyes occluded on the far side of the head, no visible face on the back; same pixel art identity and proportions as reference',
    'direction': 'north',
    'first_frame_url': 'data:image/png;base64,' + base64.b64encode(SOURCE.read_bytes()).decode(),
    'first_frame_keypoints': reference,
    'keypoints': frames,
    'no_background': True,
    'template_id': 'mannequin',
    'view': 'low top-down',
    'seed': 21042026,
}
(HERE / 'request.json').write_text(json.dumps(request, indent=2) + '\n')
(HERE / 'skeleton_derivation.json').write_text(json.dumps({
    'source': str(SOURCE.relative_to(ROOT)).replace('\\', '/'),
    'source_sha256': proposal['idle_sha256'], 'canvas': [64, 64],
    'api_labels': LABELS, 'guide_to_api': MAP,
    'mapping': 'RIGHT/LEFT follow the actor seen from behind, right is screen-right. ARM is wrist/palm and LEG is ankle, not the study thorax/pelvis/sole guides. Normalize native coordinates by 64.',
    'face': 'NOSE/EYES are inferred far-side anatomical points, not visible source pixels. They are behind neck/ears/torso in z and depth. No face is requested or allowed on the back of head. Ears use head-relative observed side positions.',
    'reference_observed': {'left_palm': [18, 42], 'right_palm': [44, 40],
                           'left_ankle': [26, 55], 'right_ankle': [36, 55],
                           'sole_left': [26.5, 57], 'sole_right': [35.5, 57]},
    'depth': 'Reference palms are visible on outer silhouette. Raised/forward hands in proposed north mining poses are in front of torso in world depth, hence behind it on screen; generation must preserve actual full arms/palms even if composition occludes them. Depth tags are artist hypotheses, not source segmentation.',
    'frame_order': [p['id'] for p in proposal['poses']],
    'proposal': '../body_three_pose_proposal.json',
    'limits': ['Exactly three independent raw body samples, not a timing/cycle/transition proof.',
               'Source reference skeleton matches literal idle, not high-load output skeleton.',
               'Target ankles fixed but output foot pixels, identity, effort and real palms need visual review; model compliance is not assumed.',
               'No held tools in generated body, no retouch, no curve/profile/clip/runtime/CoreAPI or GPU/Main.'],
}, indent=2) + '\n')
(HERE / 'preflight.json').write_text(json.dumps({
    'success': True, 'source_sha256': proposal['idle_sha256'],
    'frames': 3, 'reference_labels': 18, 'output_labels_each': [18, 18, 18],
    'source_literal': True, 'normalized_finite': True, 'target_ankles_fixed': True,
    'labels_exact_and_unique': True,
    'cost_expected': {'included': 2, 'usd': 0},
    'artistic_approval': False,
}, indent=2) + '\n')
print(json.dumps({'success': True, 'source': str(SOURCE), 'request': str(HERE / 'request.json'), 'frames': len(frames), 'labels': 18, 'cost_included': 2, 'usd': 0}))
