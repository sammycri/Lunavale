"""Allowed pixel coordinates only. No pixels are painted or exported."""
from pathlib import Path
import hashlib
import json

HERE=Path(__file__).resolve().parent
spans={31:[27,31],32:[26,32],33:[25,32],34:[24,32],35:[24,32],36:[23,32],
       37:[23,33],38:[24,33],39:[25,33],40:[26,33],41:[27,33],42:[27,32],43:[28,31]}
points=[[x,y] for y,(left,right) in spans.items() for x in range(left,right+1)]
assert all(22<=x<=33 and 31<=y<=44 for x,y in points)
observation=json.loads((HERE/'source_observation.json').read_text())
far={(x,y) for x,y,rgba in observation['far_arm_G1_literal_4adj_pixels']}
assert not (set(map(tuple,points)) & far)
mask={'scope':'Proposed explicit authorization mask only; no drawing performed and no authoring authorized by geometry alone.',
      'canvas':[64,64],'source_core':'../../C1/body_base.png','source_core_sha256':observation['C1_literal_core_sha256'],
      'near_arm_allowed_row_spans_inclusive':{str(y):v for y,v in spans.items()},'near_arm_allowed_coordinates':points,
      'near_arm_point_count':len(points),'maximum_approved_box_inclusive':[22,30,33,45],
      'head_y0_30_protected':True,'body_y45_63_protected':True,'far_arm_new_editing_forbidden':True,
      'far_arm_exact_copy_from_G1_coordinates':sorted([list(p) for p in far]),'far_arm_exact_copy_count':58,
      'far_RGBA_and_front_subset_provenance':'source_observation.json','front_subset_must_be_exact_RGBA_from_complete_arms':True,
      'planned_primary_region':[27,37,32,41],'planned_primary_skin_point_NOT_painted':[29,39],
      'accepted_secondary_stays_literal':[36,37],
      'on_mask_insufficiency':'Retain and explain before expanding; do not move core, tool or accepted sockets.'}
(HERE/'near_mask.json').write_text(json.dumps(mask,indent=2)+'\n')
print(json.dumps({'allowed_near_coordinates':len(points),'far_locked':58,'mask_expanded':False,'new_pixels':0}))
