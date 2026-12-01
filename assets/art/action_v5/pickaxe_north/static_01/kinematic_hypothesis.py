"""Static north-tool endpoint hypothesis only. No body, stroke or runtime authoring."""
from pathlib import Path
import math
import json
HERE=Path(__file__).resolve().parent
proposal=json.loads((HERE/"view_proposal.json").read_text(encoding="utf-8"))
scale=47/56
edge=proposal["anchors_proposed_native"]["working_edge"]
pivot=proposal["body_hypothesis_only"]["pivot"]
registration=proposal["body_hypothesis_only"]["registration_offset"]
shift=proposal["body_hypothesis_only"]["proposed_upper_body_shift_world"]
joints=proposal["body_hypothesis_only"]["shoulders_native_nominal_before_articulation"]
chains=proposal["body_hypothesis_only"]["chain_lengths_reference_native"]
def dist(a,b):return math.hypot(a[0]-b[0],a[1]-b[1])
def elbows(s,w,upper,fore):
    dx,dy=w[0]-s[0],w[1]-s[1];d=math.hypot(dx,dy)
    if not abs(upper-fore)<=d<=upper+fore:return []
    ux,uy=dx/d,dy/d;a=(upper*upper-fore*fore+d*d)/(2*d);h=math.sqrt(max(0,upper*upper-a*a))
    return [[s[0]+a*ux+h*(-uy),s[1]+a*uy+h*ux],
            [s[0]+a*ux-h*(-uy),s[1]+a*uy-h*ux]]
rows=[]
for sample in proposal["body_hypothesis_only"]["illustrative_tip_world"]:
    tip=sample["tip"];arms={}
    for hand,side in [("grip_primary","left"),("grip_secondary","right")]:
        grip=proposal["anchors_proposed_native"][hand]
        wrist=[tip[k]+(grip[k]-edge[k])*scale for k in (0,1)]
        shoulder_native=[joints[side][k]+shift[k]/scale for k in (0,1)]
        wrist_native=[pivot[k]-registration[k]+wrist[k]/scale for k in (0,1)]
        chain=chains[side];d=dist(shoulder_native,wrist_native)
        candidates=elbows(shoulder_native,wrist_native,chain["upper"],chain["forearm"])
        arms[hand]={"physical_hand_hypothesis":side,"wrist_world":wrist,"wrist_native":wrist_native,
            "proposed_shoulder_native":shoulder_native,"chain_reference_native":chain,
            "shoulder_wrist_distance_native":d,"reach_limit_native":chain["upper"]+chain["forearm"],
            "remaining_length_native":chain["upper"]+chain["forearm"]-d,
            "elbow_circle_candidates_native":candidates,"two_link_length_feasible":bool(candidates)}
    rows.append({"name":sample["name"],"reach_hypothesis":sample["reach"],"tip_world":tip,
                 "tool_rotation_degrees_hypothesis":0,"arms":arms})
axis=[17-14,18-22];eye=[23-14,10-22]
assert abs(axis[0]*eye[1]-axis[1]*eye[0])<1e-9
report={"scope":"Only endpoint2D length feasibility for proposed drawn north torso lean; no accepted body, anatomy, palms, occlusion, connected trajectory or near8production range.",
 "body_registration_preserved":registration,"feet_pivot_fixed":pivot,"proposed_torso_shift_world":shift,
 "uniform_source_scale":scale,"grip_separation_native":dist([14,22],[17,18]),"shaft_grips_eye_collinear":True,
 "east_nominal_grip_separation_native":8,"projection_ratio_hypothesis":0.625,
 "angles_not_chosen_by_target":True,"rows":rows,
 "occlusion_limit":"Mnear(0,-20) overlaps torso; Mfar(0,-37) overlaps hair. Steel head extends laterally, but actual normal-depth body guide must show ingress/contact/egress. No always-visible working point promise."}
(HERE/"kinematic_hypothesis.json").write_text(json.dumps(report,indent=2)+"\n",encoding="utf-8")
print(json.dumps(report,indent=2))

