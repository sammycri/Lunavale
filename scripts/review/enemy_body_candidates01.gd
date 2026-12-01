extends RefCounted
## Candidate stable melee bodies, not production publication or pixel masks.
## One authored rectangle per species. Wings, foliage and lifted appendages
## do not change eligibility from frame to frame. No texture queries.
const BODIES := {
    "slime": Rect2(-10, -18, 20, 16),
    "bat": Rect2(-7, -25, 14, 18),
    "machine": Rect2(-12, -24, 24, 18),
    "guardian": Rect2(-29, -56, 58, 54),
}
static func body(kind: String, feet: Vector2) -> Dictionary:
    if not feet.is_finite(): return {"valid": false, "reason": "nonfinite_enemy"}
    if not BODIES.has(kind): return {"valid": false, "reason": "unsupported_body:" + kind}
    var local: Rect2 = BODIES[kind]
    return {"valid": true, "rect": Rect2(feet + local.position, local.size)}
